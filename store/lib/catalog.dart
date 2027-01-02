import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;

import 'config.dart';

class ApkFile {
  final List<String> abis;
  final int minSdk;
  final int versionCode;
  final String url;
  final int size;
  final String sha256;

  const ApkFile({
    required this.abis,
    required this.minSdk,
    required this.versionCode,
    required this.url,
    required this.size,
    required this.sha256,
  });

  factory ApkFile.fromJson(Map<String, dynamic> j) => ApkFile(
    abis: List<String>.from(j['abis'] as List? ?? const []),
    minSdk: (j['minSdk'] as num?)?.toInt() ?? 21,
    versionCode: (j['versionCode'] as num?)?.toInt() ?? 0,
    url: j['url'] as String? ?? '',
    size: (j['size'] as num?)?.toInt() ?? 0,
    sha256: (j['sha256'] as String? ?? '').toLowerCase(),
  );
}

class AppEntry {
  final String id;
  final String package;
  final String name;
  final String tagline;
  final String category;
  final String description;
  final String icon;
  final List<String> screenshots;
  /// صور عرضية (الجوال بالعرض)، تُعرض بعد الصور الطولية.
  final List<String> screenshotsWide;
  final String versionName;
  final List<ApkFile> apks;
  final bool comingSoon;

  /// صفحة التطبيق على الموقع، وهي الرابط الذي يُشارك.
  final String page;

  const AppEntry({
    required this.id,
    required this.package,
    required this.name,
    required this.tagline,
    required this.category,
    required this.description,
    required this.icon,
    required this.screenshots,
    this.screenshotsWide = const [],
    required this.versionName,
    required this.apks,
    required this.comingSoon,
    this.page = '',
  });

  String get shareUrl => page.isNotEmpty ? page : '$siteUrl/app/$id/';

  factory AppEntry.fromJson(Map<String, dynamic> j) => AppEntry(
    id: j['id'] as String,
    package: j['package'] as String,
    name: j['name'] as String? ?? '',
    tagline: j['tagline'] as String? ?? '',
    category: j['category'] as String? ?? '',
    description: j['description'] as String? ?? '',
    icon: j['icon'] as String? ?? '',
    screenshots: List<String>.from(j['screenshots'] as List? ?? const []),
    screenshotsWide: List<String>.from(j['screenshotsWide'] as List? ?? const []),
    versionName: j['versionName'] as String? ?? '',
    apks: [for (final a in (j['apks'] as List? ?? const [])) ApkFile.fromJson(Map<String, dynamic>.from(a as Map))],
    comingSoon: j['comingSoon'] as bool? ?? false,
    page: j['page'] as String? ?? '',
  );

  /// يختار ملف APK المناسب للجوال: حسب نوع المعالج وإصدار أندرويد.
  ApkFile? pick(List<String> deviceAbis, int sdk) {
    final fits = apks.where((a) => a.minSdk <= sdk).toList();
    // الترتيب في deviceAbis من الأفضل إلى الأقل (مثلًا arm64-v8a ثم armeabi-v7a).
    for (final abi in deviceAbis) {
      for (final a in fits) {
        if (a.abis.contains(abi)) return a;
      }
    }
    for (final a in fits) {
      if (a.abis.isEmpty) return a; // نسخة تعمل على كل الجوالات
    }
    return null;
  }
}

class StoreSelf {
  final int versionCode;
  final String versionName;
  final String url;
  final int size;
  final String sha256;
  const StoreSelf(this.versionCode, this.versionName, this.url, this.size, this.sha256);

  factory StoreSelf.fromJson(Map<String, dynamic>? j) => StoreSelf(
    (j?['versionCode'] as num?)?.toInt() ?? 0,
    j?['versionName'] as String? ?? '',
    j?['url'] as String? ?? '',
    (j?['size'] as num?)?.toInt() ?? 0,
    (j?['sha256'] as String? ?? '').toLowerCase(),
  );
}

class Catalog {
  final List<AppEntry> apps;
  final StoreSelf store;

  /// true إذا جاءت القائمة من الإنترنت الآن، false إذا كانت محفوظة من قبل.
  final bool fresh;

  /// التصنيفات بالترتيب المكتوب في القائمة، ثم أي تصنيف جديد في التطبيقات.
  final List<String> categories;
  const Catalog(this.apps, this.store, this.fresh, [this.categories = const []]);

  static Catalog parse(String text, {required bool fresh}) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    final apps = <AppEntry>[];
    for (final a in (j['apps'] as List? ?? const [])) {
      try {
        apps.add(AppEntry.fromJson(Map<String, dynamic>.from(a as Map)));
      } catch (_) {
        // تطبيق مكتوب بشكل خاطئ في القائمة: نتخطاه ولا نوقف المتجر.
      }
    }
    final used = {for (final a in apps) if (a.category.isNotEmpty) a.category};
    final cats = <String>[
      for (final c in (j['categories'] as List? ?? const []))
        if (c is String && used.contains(c)) c,
    ];
    for (final a in apps) {
      if (a.category.isNotEmpty && !cats.contains(a.category)) cats.add(a.category);
    }
    return Catalog(apps, StoreSelf.fromJson(j['store'] as Map<String, dynamic>?), fresh, cats);
  }

  /// يقرأ القائمة من GitHub، وإن لم يوجد إنترنت يستعمل آخر نسخة محفوظة،
  /// ثم النسخة المدمجة داخل التطبيق.
  static Future<Catalog> load(String filesDir) async {
    final saved = File('$filesDir/catalog.json');
    try {
      final text = await _get('$catalogUrl?t=${DateTime.now().millisecondsSinceEpoch ~/ 60000}');
      final c = parse(text, fresh: true);
      await saved.writeAsString(text);
      return c;
    } catch (_) {
      try {
        if (await saved.exists()) return parse(await saved.readAsString(), fresh: false);
      } catch (_) {}
      return parse(await rootBundle.loadString('assets/catalog.json'), fresh: false);
    }
  }

  static Future<String> _get(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await client.getUrl(Uri.parse(url));
      final res = await req.close().timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}');
      return await res.transform(utf8.decoder).join();
    } finally {
      client.close();
    }
  }
}
