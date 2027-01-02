import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'data.dart';

const native = MethodChannel('waha_quran/native');

Future<void> shareText(String title, String text) async {
  try {
    await native.invokeMethod('share', {'title': title, 'text': text});
  } catch (_) {}
}

String _today() {
  final d = DateTime.now();
  return '${d.year}-${d.month}-${d.day}';
}

/// Everything the app remembers between visits, saved as one small JSON file.
class AppState extends ChangeNotifier {
  AppState._();
  static final I = AppState._();

  File? _file;
  Timer? _saveTimer;

  bool kids = false;
  Ref last = const Ref(1, 1);
  int lastPage = 1;
  double fontSize = 26;
  String? reciter;
  int repeat = 1;
  double speed = 1.0;
  int goalPages = 10;
  String wardDate = '';
  Set<int> wardPages = {};
  List<Ref> bookmarks = [];
  ({int right, int total, List<Ref> mistakes})? lastTest;
  Set<int> favHadith = {};
  Map<int, int> kidsStars = {};
  int kidsSurah = 112;
  int kidsAyah = 1;

  Future<void> load() async {
    try {
      final dir = await native.invokeMethod<String>('filesDir');
      if (dir == null) return;
      _file = File('$dir/state.json');
      if (!await _file!.exists()) return;
      final j = jsonDecode(await _file!.readAsString()) as Map<String, dynamic>;
      kids = j['kids'] as bool? ?? false;
      last = Ref.parse(j['last'] as String?) ?? last;
      lastPage = j['lastPage'] as int? ?? 1;
      fontSize = (j['fontSize'] as num?)?.toDouble() ?? 26;
      reciter = j['reciter'] as String?;
      repeat = j['repeat'] as int? ?? 1;
      speed = (j['speed'] as num?)?.toDouble() ?? 1.0;
      goalPages = j['goalPages'] as int? ?? 10;
      wardDate = j['wardDate'] as String? ?? '';
      wardPages = {...(j['wardPages'] as List? ?? const []).cast<int>()};
      bookmarks = [for (final b in (j['bookmarks'] as List? ?? const [])) ?Ref.parse(b as String)];
      final t = j['lastTest'] as Map<String, dynamic>?;
      if (t != null) {
        lastTest = (
          right: t['right'] as int,
          total: t['total'] as int,
          mistakes: [for (final m in (t['mistakes'] as List)) ?Ref.parse(m as String)],
        );
      }
      favHadith = {...(j['favHadith'] as List? ?? const []).cast<int>()};
      kidsStars = {for (final e in (j['kidsStars'] as Map? ?? const {}).entries) int.parse(e.key as String): e.value as int};
      kidsSurah = j['kidsSurah'] as int? ?? 112;
      kidsAyah = j['kidsAyah'] as int? ?? 1;
    } catch (e) {
      debugPrint('state load: $e');
    }
  }

  Map<String, dynamic> _toJson() => {
        'kids': kids,
        'last': '$last',
        'lastPage': lastPage,
        'fontSize': fontSize,
        'reciter': reciter,
        'repeat': repeat,
        'speed': speed,
        'goalPages': goalPages,
        'wardDate': wardDate,
        'wardPages': wardPages.toList(),
        'bookmarks': [for (final b in bookmarks) '$b'],
        if (lastTest != null)
          'lastTest': {
            'right': lastTest!.right,
            'total': lastTest!.total,
            'mistakes': [for (final m in lastTest!.mistakes) '$m'],
          },
        'favHadith': favHadith.toList(),
        'kidsStars': {for (final e in kidsStars.entries) '${e.key}': e.value},
        'kidsSurah': kidsSurah,
        'kidsAyah': kidsAyah,
      };

  /// Apply a change, redraw, and save shortly after.
  void update(void Function() change) {
    change();
    notifyListeners();
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), () async {
      try {
        await _file?.writeAsString(jsonEncode(_toJson()));
      } catch (e) {
        debugPrint('state save: $e');
      }
    });
  }

  /// Pages read today, for the daily portion (ورد اليوم).
  int get pagesToday => wardDate == _today() ? wardPages.length : 0;

  void pageSeen(int page) => update(() {
        if (wardDate != _today()) {
          wardDate = _today();
          wardPages = {};
        }
        wardPages.add(page);
        lastPage = page;
      });

  bool isBookmarked(Ref r) => bookmarks.contains(r);
  void toggleBookmark(Ref r) => update(() => isBookmarked(r) ? bookmarks.remove(r) : bookmarks.insert(0, r));

  int get totalStars => kidsStars.values.fold(0, (a, b) => a + b);
}

/// Plays one ayah at a time from the chosen reciter, repeats it, and moves on.
class Player extends ChangeNotifier {
  Player._() {
    native.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'audioStarted':
          loading = false;
          notifyListeners();
        case 'audioDone':
          _done();
        case 'audioError':
          _fail();
      }
    });
  }
  static final I = Player._();

  Ref? current;
  bool playing = false;
  bool loading = false;
  String? error;
  bool _paused = false;
  int _played = 0;
  int _reps = 1;
  bool _continuous = true;
  Ref? _stopAfter;
  Reciter? _reciterOverride;

  /// Called after each finished listen (used by the kids' repeat dots).
  VoidCallback? onListenDone;

  Reciter get reciter => _reciterOverride ?? Reciter.byId(AppState.I.reciter);

  Future<void> play(Ref r, {int? reps, bool continuous = true, Ref? stopAfter, Reciter? reciter, VoidCallback? onListen}) async {
    onListenDone = onListen;
    current = r;
    _played = 0;
    _reps = reps ?? AppState.I.repeat;
    _continuous = continuous;
    _stopAfter = stopAfter;
    _reciterOverride = reciter;
    await _start();
  }

  Future<void> _start() async {
    final r = current;
    if (r == null) return;
    playing = true;
    loading = true;
    _paused = false;
    error = null;
    notifyListeners();
    try {
      await native.invokeMethod('speed', {'value': AppState.I.speed});
      await native.invokeMethod('play', {'url': reciter.url(r)});
    } catch (_) {
      _fail();
    }
  }

  void _done() {
    _played++;
    onListenDone?.call();
    final r = current;
    if (r == null || !playing) return;
    if (_played < _reps) {
      _start();
      return;
    }
    final nxt = Quran.I.next(r);
    if (!_continuous || nxt == null || r == _stopAfter) {
      playing = false;
      loading = false;
      notifyListeners();
      return;
    }
    current = nxt;
    _played = 0;
    _start();
  }

  void _fail() {
    playing = false;
    loading = false;
    error = 'تعذّر تشغيل التلاوة، تأكد من اتصالك بالإنترنت';
    notifyListeners();
  }

  Future<void> toggle(Ref fallback) async {
    if (playing) {
      playing = false;
      final wasLoading = loading;
      _paused = !wasLoading;
      loading = false;
      notifyListeners();
      try {
        await native.invokeMethod(wasLoading ? 'stop' : 'pause');
      } catch (_) {}
    } else if (_paused && current == fallback) {
      playing = true;
      _paused = false;
      notifyListeners();
      try {
        await native.invokeMethod('resume');
      } catch (_) {}
    } else {
      await play(fallback);
    }
  }

  Future<void> stop() async {
    playing = false;
    _paused = false;
    loading = false;
    notifyListeners();
    try {
      await native.invokeMethod('stop');
    } catch (_) {}
  }

  Future<void> setSpeed(double v) async {
    AppState.I.update(() => AppState.I.speed = v);
    try {
      await native.invokeMethod('speed', {'value': v});
    } catch (_) {}
  }
}
