import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'brand.dart';
import 'screens/about.dart';
import 'screens/home.dart';
import 'screens/updates.dart';
import 'store.dart';
import 'widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
  final model = StoreModel();
  runApp(WahaStoreApp(model: model));
  model.init();
}

class WahaStoreApp extends StatelessWidget {
  final StoreModel model;
  const WahaStoreApp({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      model: model,
      child: MaterialApp(
        title: 'واحة ستور',
        debugShowCheckedModeBanner: false,
        theme: wahaTheme(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const Shell(),
      ),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // بعد الرجوع من مثبّت أندرويد: نحدّث الأزرار (تثبيت ← فتح).
    if (state == AppLifecycleState.resumed) {
      final store = StoreScope.of(context);
      if (store.device != null) store.refreshInstalled();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final n = store.updates.length + (store.storeUpdateAvailable ? 1 : 0);
    return Scaffold(
      body: IndexedStack(index: _tab, children: const [HomeTab(), UpdatesTab(), AboutTab()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: Colors.white,
        indicatorColor: B.soft,
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(
            icon: Badge(isLabelVisible: n > 0, label: Text(ar(n)), child: const Icon(Icons.sync_rounded)),
            label: 'التحديثات',
          ),
          const NavigationDestination(icon: Icon(Icons.info_outline_rounded), label: 'عن المتجر'),
        ],
      ),
    );
  }
}
