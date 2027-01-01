import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waha_store/catalog.dart';
import 'package:waha_store/main.dart';
import 'package:waha_store/screens/detail.dart';
import 'package:waha_store/screens/permission.dart';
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
    expect(waha.pick(['arm64-v8a', 'armeabi-v7a', 'armeabi'], 33)!.url, endsWith('waha-0.20.0.apk'));
    expect(waha.pick(['armeabi-v7a', 'armeabi'], 26)!.url, endsWith('old-phones.apk'));
    expect(waha.pick(['x86_64'], 30), isNull);
    final bb = c.apps.firstWhere((a) => a.id == 'baghbagh');
    expect(bb.pick(['x86_64'], 30)!.url, endsWith('baghbagh-2.0.apk'));
    expect(bb.pick(['arm64-v8a'], 21), isNull);
  });

  Future<StoreModel> pump(WidgetTester tester, Widget Function(StoreModel) page) async {
    await loadFonts();
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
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
    expect(find.text('تثبيت'), findsOneWidget);
    expect(find.text('فتح'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/home.png'));
  });

  testWidgets('detail', tags: ['golden'], (tester) async {
    await pump(tester, (m) => DetailScreen(app: m.apps.first));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/detail.png'));
  });

  testWidgets('permission', tags: ['golden'], (tester) async {
    await pump(tester, (_) => const PermissionScreen());
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/permission.png'));
  });
}
