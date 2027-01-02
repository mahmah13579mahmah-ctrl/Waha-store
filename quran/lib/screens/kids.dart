import 'package:flutter/material.dart';

import '../arabic.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import 'home.dart' show ModeSwitch;
import 'tasmee.dart';

const kidsSurahs = [1, 114, 113, 112, 111, 110, 109, 108, 107, 106, 105, 103];

/// The children's home: memorise a short surah ayah by ayah, three listens each.
class KidsScreen extends StatefulWidget {
  const KidsScreen({super.key});
  @override
  State<KidsScreen> createState() => _KidsScreenState();
}

class _KidsScreenState extends State<KidsScreen> {
  int listens = 0;
  final player = Player.I;

  Reciter get _kidsReciter => Reciter.all.firstWhere((r) => r.id == 'husary_muallim', orElse: () => Player.I.reciter);

  @override
  void initState() {
    super.initState();
    player.addListener(_redraw);
  }

  @override
  void dispose() {
    player.removeListener(_redraw);
    super.dispose();
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  void _heard() {
    if (mounted) setState(() => listens = (listens + 1).clamp(0, 3));
  }

  void _listen(Ref r) {
    player.play(r, reps: 1, continuous: false, reciter: _kidsReciter, onListen: _heard);
  }

  void _next() {
    final st = AppState.I;
    final len = Quran.I.surah(st.kidsSurah).length;
    player.stop();
    if (st.kidsAyah < len) {
      st.update(() => st.kidsAyah++);
      setState(() => listens = 0);
      return;
    }
    // finished the surah: a star (up to three per surah), then start again
    final name = Quran.I.surah(st.kidsSurah).name;
    st.update(() {
      st.kidsStars[st.kidsSurah] = ((st.kidsStars[st.kidsSurah] ?? 0) + 1).clamp(0, 3);
      st.kidsAyah = 1;
    });
    setState(() => listens = 0);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: C.bg,
        icon: const Icon(Icons.star_rounded, color: C.gold, size: 48),
        title: Text('أحسنت! أتممت سورة $name', textAlign: TextAlign.center),
        content: const Text('حصلت على نجمة. كرّرها مرة أخرى لتثبت في حفظك.', textAlign: TextAlign.center),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسنًا'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final st = AppState.I;
        final q = Quran.I;
        final s = q.surah(st.kidsSurah);
        final a = st.kidsAyah.clamp(1, s.length);
        final r = Ref(s.n, a);
        final playingThis = player.playing && player.current == r;
        final left = 3 - listens;
        final hint = switch (left) {
          3 => 'اسمع الآية وردّدها ثلاث مرات',
          2 => 'اسمعها وردّدها مرتين بعد',
          1 => 'مرة أخيرة',
          _ => 'أحسنت! انتقل إلى الآية التالية',
        };
        return ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 24), children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('أهلًا يا بطل', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: C.green)),
                const SizedBox(height: 2),
                Text(starsLabel(st.totalStars), style: const TextStyle(fontSize: 13, color: C.goldDark, fontWeight: FontWeight.w700)),
              ]),
            ),
            const ModeSwitch(kids: true),
          ]),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: C.green, borderRadius: BorderRadius.circular(24)),
            child: Column(children: [
              Row(children: [
                Expanded(
                  child: Text('احفظ معي: سورة ${s.name}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: C.bg)),
                ),
                Text('الآية ${ar(a)} من ${ar(s.length)}', style: const TextStyle(fontSize: 12, color: C.goldSoft)),
              ]),
              const SizedBox(height: 14),
              if (a == 1 && s.n != 1 && s.n != 9)
                Text(q.text(const Ref(1, 1)), style: const TextStyle(fontFamily: quranFont, fontSize: 18, color: C.onGreenSoft)),
              Text(q.text(r),
                  textAlign: TextAlign.center, style: const TextStyle(fontFamily: quranFont, fontSize: 30, height: 2, color: C.bg)),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var k = 0; k < 3; k++)
                  Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: k < listens ? C.gold : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(color: C.gold, width: 1.6),
                    ),
                  ),
              ]),
              const SizedBox(height: 8),
              Text(hint, style: const TextStyle(fontSize: 13, color: C.onGreenSoft)),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 50,
                    child: Material(
                      color: C.gold,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => playingThis ? player.stop() : _listen(r),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          if (playingThis && player.loading)
                            const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: C.ink))
                          else
                            Icon(playingThis ? Icons.stop_rounded : Icons.play_arrow_rounded, color: C.ink),
                          const SizedBox(width: 6),
                          Text(playingThis ? 'إيقاف' : 'استمع وردّد', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: C.ink)),
                        ]),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: C.bg,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: _next,
                      child: Text(a == s.length ? 'أنهيت السورة' : 'التالية', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              ]),
              if (player.error != null) ...[
                const SizedBox(height: 10),
                Text(player.error!, style: const TextStyle(fontSize: 12, color: C.goldSoft)),
              ],
            ]),
          ),
          const SizedBox(height: 20),
          const Text('سوري القصيرة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: C.green)),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.2,
            children: [
              for (final n in kidsSurahs) _SurahCard(n: n, stars: st.kidsStars[n] ?? 0, on: n == st.kidsSurah, onTap: () {
                player.stop();
                st.update(() {
                  st.kidsSurah = n;
                  st.kidsAyah = 1;
                });
                setState(() => listens = 0);
              }),
            ],
          ),
          const SizedBox(height: 16),
          Panel(
            color: C.sandSoft,
            border: null,
            radius: 18,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TasmeeScreen(kids: true, standalone: true))),
            child: const Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('سمّع لأبيك أو أمك', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  SizedBox(height: 2),
                  Text('يظهر أول الآية، وأنت تكمل', style: TextStyle(fontSize: 12.5, color: C.muted)),
                ]),
              ),
              Icon(Icons.chevron_left, color: C.goldDark),
            ]),
          ),
        ]);
      },
    );
  }
}

class _SurahCard extends StatelessWidget {
  const _SurahCard({required this.n, required this.stars, required this.on, required this.onTap});
  final int n, stars;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final s = Quran.I.surah(n);
    final note = stars == 0 ? 'ابدأ الحفظ' : (stars == 1 ? 'نجمة واحدة' : (stars == 2 ? 'نجمتان' : 'ثلاث نجوم، ما شاء الله'));
    return Panel(
      radius: 16,
      border: on ? C.gold : C.line,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      onTap: onTap,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(s.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: C.green))),
          Icon(stars > 0 ? Icons.star_rounded : Icons.star_outline_rounded, color: C.gold, size: 22),
        ]),
        Text(note, style: const TextStyle(fontSize: 11.5, color: C.muted)),
      ]),
    );
  }
}
