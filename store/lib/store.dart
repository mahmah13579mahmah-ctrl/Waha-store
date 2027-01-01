import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'catalog.dart';
import 'native.dart';

enum JobPhase { idle, downloading, verifying, installing, failed }

class Job {
  JobPhase phase;
  int received;
  int total;
  String? error;
  Job(this.phase, {this.received = 0, this.total = 0, this.error});
  double get progress => total > 0 ? received / total : 0;
}

/// حالة تطبيق واحد من وجهة نظر الجوال.
enum AppStatus { notInstalled, installed, updateAvailable, unsupported, comingSoon }

/// كل ما يعرفه المتجر: القائمة، الجوال، ما هو مثبت، والتنزيلات الجارية.
class StoreModel extends ChangeNotifier {
  DeviceInfo? device;
  Catalog? catalog;
  bool loading = true;
  final Map<String, int?> installed = {};
  final Map<String, Job> jobs = {};

  /// سؤال الوالدين قبل أي تثبيت أو تحديث (يمكن إيقافه من ركن الوالدين).
  bool parentGate = true;

  /// تطبيق ينتظر أن يفعّل الوالد إذن التثبيت ثم يرجع إلى المتجر.
  String? waitingForPermission;

  List<AppEntry> get apps => catalog?.apps ?? const [];

  Future<void> init() async {
    device = await Native.deviceInfo();
    await _loadSettings();
    await refresh();
  }

  Future<void> refresh() async {
    loading = true;
    notifyListeners();
    catalog = await Catalog.load(device!.filesDir);
    await refreshInstalled();
    loading = false;
    notifyListeners();
  }

  Future<void> refreshInstalled() async {
    for (final a in apps) {
      installed[a.package] = await Native.installedVersion(a.package);
    }
    notifyListeners();
  }

  ApkFile? apkFor(AppEntry a) => a.pick(device?.abis ?? const [], device?.sdk ?? 0);

  AppStatus statusOf(AppEntry a) {
    if (a.comingSoon) return AppStatus.comingSoon;
    final v = installed[a.package];
    final apk = apkFor(a);
    if (v == null) return apk == null ? AppStatus.unsupported : AppStatus.notInstalled;
    if (apk != null && apk.versionCode > v) return AppStatus.updateAvailable;
    return AppStatus.installed;
  }

  List<AppEntry> get updates => apps.where((a) => statusOf(a) == AppStatus.updateAvailable).toList();

  bool get storeUpdateAvailable {
    final s = catalog?.store;
    return s != null && s.url.isNotEmpty && s.versionCode > (device?.storeVersionCode ?? 0);
  }

  /// ينزّل الملف، يتأكد من بصمته، ثم يسلّمه لأندرويد ليثبّته.
  Future<void> install(String key, String url, int size, String sha) async {
    final job = Job(JobPhase.downloading, total: size);
    jobs[key] = job;
    notifyListeners();
    final dir = Directory('${device!.cacheDir}/apks');
    await dir.create(recursive: true);
    final file = File('${dir.path}/$key.apk');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      // إن كان الملف منزّلًا من قبل وبصمته صحيحة فلا داعي لتنزيله مرة ثانية.
      if (!(await file.exists() && sha.isNotEmpty && await Native.sha256(file.path) == sha)) {
        final req = await client.getUrl(Uri.parse(url));
        final res = await req.close();
        if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}');
        if (res.contentLength > 0) job.total = res.contentLength;
        final sink = file.openWrite();
        var last = DateTime.now();
        await for (final chunk in res) {
          sink.add(chunk);
          job.received += chunk.length;
          if (DateTime.now().difference(last).inMilliseconds > 120) {
            last = DateTime.now();
            notifyListeners();
          }
        }
        await sink.close();
        job.phase = JobPhase.verifying;
        notifyListeners();
        if (sha.isNotEmpty && await Native.sha256(file.path) != sha) {
          await file.delete();
          throw const FormatException('bad-hash');
        }
      }
      job.phase = JobPhase.installing;
      notifyListeners();
      await Native.installApk(file.path);
      jobs.remove(key);
    } catch (e) {
      job.phase = JobPhase.failed;
      job.error = e is FormatException && e.message == 'bad-hash'
          ? 'الملف الذي وصل غير سليم، جرّب مرة أخرى'
          : 'تعذّر التنزيل، تأكد من الإنترنت وجرّب مرة أخرى';
    } finally {
      client.close();
      notifyListeners();
    }
  }

  Future<void> installApp(AppEntry a) async {
    final apk = apkFor(a);
    if (apk == null) return;
    await install(a.id, apk.url, apk.size, apk.sha256);
  }

  Future<void> installStoreUpdate() async {
    final s = catalog!.store;
    await install('waha-store', s.url, s.size, s.sha256);
  }

  void clearError(String key) {
    jobs.remove(key);
    notifyListeners();
  }

  File get _settingsFile => File('${device!.filesDir}/settings.json');

  Future<void> _loadSettings() async {
    try {
      final j = jsonDecode(await _settingsFile.readAsString()) as Map<String, dynamic>;
      parentGate = j['parentGate'] as bool? ?? true;
    } catch (_) {}
  }

  Future<void> setParentGate(bool v) async {
    parentGate = v;
    notifyListeners();
    await _settingsFile.writeAsString(jsonEncode({'parentGate': v}));
  }
}
