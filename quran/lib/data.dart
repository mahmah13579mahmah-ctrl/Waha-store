import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// A position in the Quran: surah [s] and ayah [a], both counted from 1.
class Ref {
  const Ref(this.s, this.a);
  final int s, a;

  @override
  bool operator ==(Object other) => other is Ref && other.s == s && other.a == a;
  @override
  int get hashCode => s * 1000 + a;
  @override
  String toString() => '$s:$a';

  static Ref? parse(String? v) {
    if (v == null) return null;
    final p = v.split(':');
    if (p.length != 2) return null;
    final s = int.tryParse(p[0]), a = int.tryParse(p[1]);
    return (s == null || a == null) ? null : Ref(s, a);
  }
}

class Surah {
  Surah(this.n, this.name, this.type, this.ayahs);
  final int n;
  final String name, type;
  final List<String> ayahs;
  int get length => ayahs.length;
}

/// The whole Quran text (Tanzil, Uthmani) with juz, quarter and page starts.
class Quran {
  Quran._(this.surahs, this.juz, this.quarters, this.pages) {
    var acc = 0;
    for (final s in surahs) {
      _start.add(acc);
      acc += s.length;
    }
    total = acc;
    _pageIdx = [for (final r in pages) index(r)];
    _juzIdx = [for (final r in juz) index(r)];
  }

  static late Quran I;

  final List<Surah> surahs;
  final List<Ref> juz, quarters, pages;
  final List<int> _start = [];
  late final List<int> _pageIdx, _juzIdx;
  late final int total;

  static Quran fromJson(Map<String, dynamic> j) {
    List<Ref> refs(String k) => [for (final p in (j[k] as List)) Ref(p[0] as int, p[1] as int)];
    return Quran._(
      [for (final s in (j['surahs'] as List)) Surah(s['n'] as int, s['name'] as String, s['type'] as String, List<String>.from(s['ayahs'] as List))],
      refs('juz'),
      refs('quarters'),
      refs('pages'),
    );
  }

  static Future<Quran> load() async {
    I = fromJson(jsonDecode(await rootBundle.loadString('assets/data/quran.json')) as Map<String, dynamic>);
    return I;
  }

  Surah surah(int n) => surahs[n - 1];
  String text(Ref r) => surahs[r.s - 1].ayahs[r.a - 1];

  /// Position of [r] counted over the whole Quran from 0.
  int index(Ref r) => _start[r.s - 1] + r.a - 1;

  Ref at(int i) {
    var lo = 0, hi = surahs.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (_start[mid] <= i) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return Ref(lo + 1, i - _start[lo] + 1);
  }

  static int _floor(List<int> starts, int i) {
    var lo = 0, hi = starts.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (starts[mid] <= i) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  /// Madani page (1..604) that holds [r].
  int pageOf(Ref r) => _floor(_pageIdx, index(r)) + 1;

  /// Juz (1..30) that holds [r].
  int juzOf(Ref r) => _floor(_juzIdx, index(r)) + 1;

  List<Ref> ayatOfPage(int page) {
    final from = _pageIdx[page - 1];
    final to = page < pages.length ? _pageIdx[page] : total;
    return [for (var i = from; i < to; i++) at(i)];
  }

  Ref? next(Ref r) => index(r) + 1 < total ? at(index(r) + 1) : null;
  Ref? prev(Ref r) => index(r) > 0 ? at(index(r) - 1) : null;
  Ref last(int s) => Ref(s, surah(s).length);

  /// Every ayah from [from] to [to], both included.
  Iterable<Ref> range(Ref from, Ref to) sync* {
    for (var i = index(from); i <= index(to); i++) {
      yield at(i);
    }
  }
}

class Hadith {
  Hadith.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        cat = j['cat'] as String,
        intro = j['intro'] as String? ?? '',
        text = j['text'] as String,
        attribution = j['attribution'] as String? ?? '',
        grade = j['grade'] as String? ?? '',
        explanation = j['explanation'] as String? ?? '',
        hints = List<String>.from(j['hints'] as List? ?? const []);
  final int id;
  final String cat, intro, text, attribution, grade, explanation;
  final List<String> hints;
}

class Hadiths {
  Hadiths._(this.categories, this.items, this.source);
  static late Hadiths I;
  final List<({String key, String title})> categories;
  final List<Hadith> items;
  final String source;

  static Hadiths fromJson(Map<String, dynamic> j) => Hadiths._(
        [for (final c in (j['categories'] as List)) (key: c['key'] as String, title: c['title'] as String)],
        [for (final h in (j['items'] as List)) Hadith.fromJson(h as Map<String, dynamic>)],
        j['source'] as String? ?? 'HadeethEnc.com',
      );

  static Future<Hadiths> load() async {
    I = fromJson(jsonDecode(await rootBundle.loadString('assets/data/hadiths.json')) as Map<String, dynamic>);
    return I;
  }

  /// The same hadith for everyone on a given day.
  Hadith ofDay(DateTime d) => items[DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(2027)).inDays.abs() % items.length];
}

class Reciter {
  Reciter(this.id, this.name, this.base);
  final String id, name, base;
  String url(Ref r) => '$base${r.s.toString().padLeft(3, '0')}${r.a.toString().padLeft(3, '0')}.mp3';

  static late List<Reciter> all;
  static Future<void> load() async {
    final l = jsonDecode(await rootBundle.loadString('assets/data/reciters.json')) as List;
    all = [for (final r in l) Reciter(r['id'] as String, r['name'] as String, r['base'] as String)];
  }

  static Reciter byId(String? id) => all.firstWhere((r) => r.id == id, orElse: () => all.first);
}

Future<String> loadTanzilLicense() => rootBundle.loadString('assets/data/tanzil-license.txt');
