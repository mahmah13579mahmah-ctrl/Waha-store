import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waha_quran/arabic.dart';
import 'package:waha_quran/data.dart';
import 'package:waha_quran/main.dart';
import 'package:waha_quran/state.dart';
import 'package:waha_quran/tasmee_logic.dart';

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(File('assets/fonts/$f').readAsBytes().then((b) => ByteData.view(b.buffer)));
  }
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Future.wait([Quran.load(), Hadiths.load(), Reciter.load()]);
    await _font('Tajawal', ['Tajawal-Regular.ttf', 'Tajawal-Medium.ttf', 'Tajawal-Bold.ttf', 'Tajawal-ExtraBold.ttf']);
    await _font('AmiriQuran', ['AmiriQuran-Regular.ttf']);
  });

  test('Quran text and structure', () {
    final q = Quran.I;
    expect(q.surahs.length, 114);
    expect(q.total, 6236);
    expect(q.pages.length, 604);
    expect(q.quarters.length, 240);
    expect(q.pageOf(const Ref(1, 1)), 1);
    expect(q.pageOf(const Ref(2, 1)), 2);
    expect(q.pageOf(const Ref(114, 6)), 604);
    expect(q.juzOf(const Ref(67, 1)), 29);
    expect(q.juzOf(const Ref(78, 1)), 30);
    expect(q.ayatOfPage(1).length, 7);
    expect(q.surah(112).length, 4);
    // the basmala is shown on its own line, not inside ayah 1
    expect(q.text(const Ref(112, 1)).startsWith(q.text(const Ref(1, 1))), isFalse);
    var n = 0;
    for (var p = 1; p <= 604; p++) {
      n += q.ayatOfPage(p).length;
    }
    expect(n, 6236);
    expect(q.next(const Ref(1, 7)), const Ref(2, 1));
    expect(q.prev(const Ref(2, 1)), const Ref(1, 7));
  });

  test('words helpers', () {
    expect(ar(604), '٦٠٤');
    final t = Quran.I.text(const Ref(2, 142)); // starts with the rub' sign
    expect(firstWords(t, 2).startsWith('۞'), isFalse);
    expect(wordCount(Quran.I.text(const Ref(112, 2))), 2);
  });

  test('self-recitation quiz', () {
    final q = Quran.I;
    final starts = candidates(q, QuizConfig(scope: Scope.amma, kind: Kind.surahStarts, count: 1));
    expect(starts.length, 37);
    final quiz = makeQuiz(q, QuizConfig(scope: Scope.tabarak, count: 3, questions: 10), rnd: Random(1));
    expect(quiz.length, 10);
    for (final qu in quiz) {
      expect(q.juzOf(qu.start), 29);
      expect(qu.answer(q).length, 3);
      expect(qu.prompt(q, 3).isNotEmpty, isTrue);
    }
    final ends = makeQuiz(q, QuizConfig(scope: Scope.amma, kind: Kind.surahEnds, count: 2, questions: 50));
    for (final qu in ends) {
      expect(qu.answer(q).last, q.last(qu.start.s));
    }
    final quarters = candidates(q, QuizConfig(scope: Scope.all, kind: Kind.quarterStarts, count: 1));
    expect(quarters.length, 240);
    final custom = candidates(q, QuizConfig(scope: Scope.custom, fromSurah: 112, toSurah: 114, count: 1));
    expect(custom.length, 4 + 5 + 6);
  });

  test('hadiths and reciters', () {
    expect(Hadiths.I.items.length, greaterThanOrEqualTo(20));
    expect(Hadiths.I.items.every((h) => h.text.isNotEmpty), isTrue);
    expect(Reciter.all, isNotEmpty);
    expect(Reciter.all.first.url(const Ref(2, 255)).endsWith('002255.mp3'), isTrue);
  });

  testWidgets('all main screens open on a phone-sized screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const WahaQuranApp());
    await tester.pumpAndSettle();
    expect(find.text('واحة القرآن'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'الملك');
    await tester.pumpAndSettle();
    await tester.tap(find.text('سورة الملك'));
    await tester.pumpAndSettle();
    expect(find.text('سورة الملك'), findsWidgets);
    await tester.tap(find.byIcon(Icons.chevron_right).first);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ الاختبار'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أظهر الإجابة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أصبت'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav-3')));
    await tester.pumpAndSettle();
    expect(find.text('الحديث التالي'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('صغار'));
    await tester.pumpAndSettle();
    expect(find.text('أهلًا يا بطل'), findsOneWidget);
    AppState.I.update(() => AppState.I.kids = false);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2)); // let the delayed save finish
  });
}
