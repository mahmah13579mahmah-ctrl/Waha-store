import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waha_store/catalog.dart';
import 'package:waha_store/main.dart';
import 'package:waha_store/screens/detail.dart';
import 'package:waha_store/screens/permission.dart';
import 'package:waha_store/search.dart';
import 'package:waha_store/store.dart';

Future<void> loadFonts() async {
  final loader = FontLoader('Baloo');
  for (final w in [400, 700, 800]) {
    loader.addFont(rootBundle.load('assets/fonts/BalooBhaijaan2-$w.ttf'));
  }
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const ch = MethodChannel('waha_store/native');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(ch, (call) async {
      switch (call.method) {
        case 'deviceInfo':
          return {
            'sdk': 33,
            'abis': ['arm64-v8a', 'armeabi-v7a'],
            'cacheDir': Directory.systemTemp.path,
            'filesDir': Directory.systemTemp.createTempSync('ws').path,
            'storeVersionCode': 1,
          };
        case 'installedVersion':
          return call.arguments['package'] == 'app.baghbagh.game' ? 2 : null;
        case 'canInstall':
          return false;
      }
      return null;
    });
  });

  test('picks the right Waha file for each phone', () async {
    final c = Catalog.parse(File('assets/catalog.json').readAsStringSync(), fresh: true);
    final waha = c.apps.firstWhere((a) => a.id == 'waha');
    expect(waha.pick(['arm64-v8a', 'armeabi-v7a', 'armeabi'], 33)!.url, allOf(contains('/apps/waha/waha-'), isNot(endsWith('old-phones.apk'))));
    expect(waha.pick(['armeabi-v7a', 'armeabi'], 26)!.url, endsWith('old-phones.apk'));
    expect(waha.pick(['x86_64'], 30), isNull);
    final bb = c.apps.firstWhere((a) => a.id == 'baghbagh');
    expect(bb.pick(['x86_64'], 30)!.url, contains('/apps/baghbagh/baghbagh-'));
    expect(bb.pick(['arm64-v8a'], 21), isNull);
  });

  test('search and categories', () {
    final c = Catalog.parse(File('assets/catalog.json').readAsStringSync(), fresh: true);
    expect(c.categories, ['للأطفال', 'ألعاب', 'مسابقات عائلية']);
    List<String> hits(String q) => c.apps.where((a) => appMatches(a, q)).map((a) => a.id).toList();
    expect(hits('الكذاب'), ['menalkathab']);
    expect(hits('كذّاب'), ['menalkathab']);
    expect(hits('ببغاء'), ['baghbagh']);
    expect(hits('اطفال'), contains('waha'));
    expect(hits('زززز'), isEmpty);
    expect(hits(''), hasLength(c.apps.length));
  });

  Future<StoreModel> pump(WidgetTester tester, Widget Function(StoreModel) page,
      {Size size = const Size(390, 844), double textScale = 1}) async {
    await loadFonts();
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    if (textScale != 1) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    final model = StoreModel();
    await tester.runAsync(() async {
      model.device = null;
      await model.init();
    });
    await tester.pumpWidget(WahaStoreApp(model: model));
    if (page(model) is! Shell) {
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(MaterialPageRoute(builder: (_) => page(model)));
    }
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    // أعطِ الصور وقتًا لتُفكّ.
    await tester.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        final img = e.widget as Image;
        await precacheImage(img.image, e);
      }
    });
    await tester.pump(const Duration(seconds: 1));
    return model;
  }

  testWidgets('home', tags: ['golden'], (tester) async {
    await pump(tester, (_) => const Shell());
    expect(find.text('واحة ستور'), findsOneWidget);
    expect(find.text('تثبيت'), findsWidgets);
    expect(find.text('تحديث'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/home.png'));
  });

  testWidgets('detail', tags: ['golden'], (tester) async {
    await pump(tester, (m) => DetailScreen(app: m.apps.first));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/detail.png'));
  });

  testWidgets('detail-menalkathab', tags: ['golden'], (tester) async {
    await pump(tester, (m) => DetailScreen(app: m.apps.firstWhere((a) => a.id == 'menalkathab')));
    expect(find.text('نسخ الرابط'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/detail-menalkathab.png'));
  });

  testWidgets('detail-qafila', tags: ['golden'], (tester) async {
    await pump(tester, (m) => DetailScreen(app: m.apps.firstWhere((a) => a.id == 'qafila')));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/detail-qafila.png'));
  });

  testWidgets('permission-small-phone', tags: ['golden'], (tester) async {
    // جوال صغير مع خط مكبّر: الزر يجب أن يبقى ظاهرًا.
    await pump(tester, (_) => const PermissionScreen(), size: const Size(320, 560), textScale: 1.3);
    expect(find.text('فتح الإعدادات').hitTestable(), findsOneWidget);
    expect(find.text('ليس الآن').hitTestable(), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/permission-small.png'));
  });

  testWidgets('permission', tags: ['golden'], (tester) async {
    await pump(tester, (_) => const PermissionScreen());
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/permission.png'));
  });

  testWidgets('home-category', tags: ['golden'], (tester) async {
    await pump(tester, (_) => const Shell());
    await tester.tap(find.text('مسابقات عائلية').first);
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/home-category.png'));
  });

  testWidgets('home-search', tags: ['golden'], (tester) async {
    await pump(tester, (_) => const Shell());
    await tester.enterText(find.byType(TextField), 'ببغاء');
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/home-search.png'));
  });
}
