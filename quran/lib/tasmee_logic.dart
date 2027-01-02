import 'dart:math';

import 'arabic.dart';
import 'data.dart';

/// Where the questions come from.
enum Scope { amma, tabarak, all, custom }

/// What kind of starting points are asked.
enum Kind { anyAyah, surahStarts, quarterStarts, surahEnds }

const scopeLabels = {Scope.amma: 'جزء عمّ', Scope.tabarak: 'جزء تبارك', Scope.all: 'كل المصحف', Scope.custom: 'من سورة إلى سورة'};
const kindLabels = {Kind.anyAyah: 'كل الآيات', Kind.surahStarts: 'بدايات السور', Kind.quarterStarts: 'بدايات الأرباع', Kind.surahEnds: 'نهايات السور'};

class QuizConfig {
  QuizConfig({
    this.scope = Scope.amma,
    this.kind = Kind.anyAyah,
    this.count = 2,
    this.words = 3,
    this.questions = 10,
    this.hideSurah = false,
    this.fromSurah = 78,
    this.toSurah = 114,
  });
  Scope scope;
  Kind kind;
  int count; // ayat recited per question
  int words; // words shown from the start of the ayah
  int questions;
  bool hideSurah;
  int fromSurah, toSurah;

  (Ref, Ref) bounds(Quran q) {
    switch (scope) {
      case Scope.amma:
        return (q.juz[29], q.last(114));
      case Scope.tabarak:
        return (q.juz[28], q.prev(q.juz[29])!);
      case Scope.all:
        return (const Ref(1, 1), q.last(114));
      case Scope.custom:
        final a = min(fromSurah, toSurah), b = max(fromSurah, toSurah);
        return (Ref(a, 1), q.last(b));
    }
  }
}

/// One question: recite [count] ayat starting at [start].
class Question {
  Question(this.start, this.count);
  final Ref start;
  final int count;

  List<Ref> answer(Quran q) => [for (var a = start.a; a < start.a + count && a <= q.surah(start.s).length; a++) Ref(start.s, a)];

  /// The words shown to start from: enough to know the place, never the whole ayah.
  String prompt(Quran q, int words) {
    final t = q.text(start);
    final n = wordCount(t);
    final show = max(1, min(words, n - 1));
    return firstWords(t, show);
  }
}

/// Every starting point that fits the settings.
List<Ref> candidates(Quran q, QuizConfig c) {
  final (from, to) = c.bounds(q);
  final lo = q.index(from), hi = q.index(to);
  bool inside(Ref r) => q.index(r) >= lo && q.index(r) <= hi;
  // the answer must stay inside one surah and inside the chosen range
  bool fits(Ref r) => r.a + c.count - 1 <= q.surah(r.s).length && q.index(r) + c.count - 1 <= hi;
  switch (c.kind) {
    case Kind.anyAyah:
      return [for (final r in q.range(from, to)) if (fits(r)) r];
    case Kind.surahStarts:
      return [for (var s = from.s; s <= to.s; s++) if (inside(Ref(s, 1)) && fits(Ref(s, 1))) Ref(s, 1)];
    case Kind.quarterStarts:
      return [for (final r in q.quarters) if (inside(r) && fits(r)) r];
    case Kind.surahEnds:
      final out = <Ref>[];
      for (var s = from.s; s <= to.s; s++) {
        final len = q.surah(s).length;
        final r = Ref(s, max(1, len - c.count + 1));
        if (inside(r) && inside(q.last(s))) out.add(r);
      }
      return out;
  }
}

/// A shuffled set of questions for the settings.
List<Question> makeQuiz(Quran q, QuizConfig c, {Random? rnd}) {
  final pool = candidates(q, c)..shuffle(rnd ?? Random());
  return [for (final r in pool.take(c.questions)) Question(r, c.kind == Kind.surahEnds ? q.surah(r.s).length - r.a + 1 : c.count)];
}

/// A quiz made only of the places the user got wrong.
List<Question> quizFromMistakes(List<Ref> mistakes, int count, {Random? rnd}) =>
    [for (final r in ([...mistakes]..shuffle(rnd ?? Random()))) Question(r, count)];
