import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data.dart';
import 'screens/hadith.dart';
import 'screens/home.dart';
import 'screens/kids.dart';
import 'screens/mushaf.dart';
import 'screens/tasmee.dart';
import 'state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  await Future.wait([Quran.load(), Hadiths.load(), Reciter.load(), AppState.I.load()]);
  Player.I; // listens for the native audio events from the start
  runApp(const WahaQuranApp());
}

class WahaQuranApp extends StatelessWidget {
  const WahaQuranApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'واحة القرآن',
        debugShowCheckedModeBanner: false,
        theme: appTheme(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const Shell(),
      );
}

/// The four main tabs with the bottom bar from the design.
class Shell extends StatefulWidget {
  const Shell({super.key});
  static ShellState of(BuildContext context) => context.findAncestorStateOfType<ShellState>()!;

  @override
  State<Shell> createState() => ShellState();
}

class ShellState extends State<Shell> {
  int tab = 0;

  void go(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final kids = AppState.I.kids;
        final pages = [
          kids ? const KidsScreen() : const HomeScreen(),
          const MushafIndex(),
          TasmeeScreen(key: ValueKey('tasmee-$kids'), kids: kids),
          const HadithScreen(),
        ];
        return Scaffold(
          backgroundColor: kids && tab == 0 ? C.kidsBg : C.bg,
          body: SafeArea(bottom: false, child: IndexedStack(index: tab, children: pages)),
          bottomNavigationBar: _NavBar(tab: tab, onTap: go),
        );
      },
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.tab, required this.onTap});
  final int tab;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.home_outlined, 'الرئيسية'),
    (Icons.menu_book_outlined, 'المصحف'),
    (Icons.mic_none_rounded, 'التسميع'),
    (Icons.description_outlined, 'الأحاديث'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: C.line))),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    key: ValueKey('nav-$i'),
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_items[i].$1, size: 24, color: i == tab ? C.green : C.navOff),
                        const SizedBox(height: 4),
                        Text(_items[i].$2,
                            style: TextStyle(fontSize: 11.5, color: i == tab ? C.green : C.navOff, fontWeight: i == tab ? FontWeight.w700 : FontWeight.w400)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
