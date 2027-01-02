import 'package:flutter/material.dart';

import '../arabic.dart';
import '../data.dart';
import '../main.dart';
import '../state.dart';
import '../theme.dart';
import 'about.dart';
import 'hadith.dart';
import 'mushaf.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: AppState.I, builder: (context, _) => _body(context));

  Widget _body(BuildContext context) {
    final st = AppState.I;
    final q = Quran.I;
    final h = Hadiths.I.ofDay(DateTime.now());
    final done = st.pagesToday;
    final goal = st.goalPages;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('السلام عليكم', style: TextStyle(fontSize: 13, color: C.muted)),
                    SizedBox(height: 2),
                    Text('واحة القرآن', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: C.green)),
                  ],
                ),
              ),
              const ModeSwitch(kids: false),
              const SizedBox(width: 8),
              SquareButton(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen())),
                child: const Icon(Icons.tune_rounded, size: 20, color: C.green),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              _ContinueCard(
                title: 'سورة ${q.surah(st.last.s).name}، الآية ${ar(st.last.a)}',
                juz: q.juzOf(st.last),
                done: done,
                goal: goal,
                onTap: () => openReader(context, page: st.lastPage, select: st.last),
              ),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.12,
                children: [
                  _Tile(icon: Icons.menu_book_outlined, title: 'المصحف', sub: 'اقرأ بخط واضح وكبّر النص', onTap: () => Shell.of(context).go(1)),
                  _Tile(
                      icon: Icons.headphones_outlined,
                      title: 'الاستماع',
                      sub: 'كرّر الآية حتى تحفظها',
                      onTap: () => openReader(context, page: st.lastPage, select: st.last, listen: true)),
                  _Tile(icon: Icons.mic_none_rounded, title: 'التسميع', sub: 'اختبر حفظك بنفسك', onTap: () => Shell.of(context).go(2)),
                  _Tile(icon: Icons.description_outlined, title: 'الأحاديث', sub: 'حديث قصير وشرح مبسط', onTap: () => Shell.of(context).go(3)),
                ],
              ),
              const SizedBox(height: 14),
              Panel(
                radius: 20,
                padding: const EdgeInsets.all(18),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => HadithScreen(startId: h.id, standalone: true))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(child: Text('حديث اليوم', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: C.goldDark))),
                        GradeChip(h.grade),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('«${h.text}»', style: const TextStyle(fontFamily: quranFont, fontSize: 20, height: 1.9, color: C.green)),
                    const SizedBox(height: 4),
                    Text('${h.attribution} · اقرأ الشرح المبسط', style: const TextStyle(fontSize: 12, color: C.muted)),
                  ],
                ),
              ),
              if (st.lastTest != null) ...[
                const SizedBox(height: 14),
                _LastTest(test: st.lastTest!, onTap: () => Shell.of(context).go(2)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// كبار / صغار switch.
class ModeSwitch extends StatelessWidget {
  const ModeSwitch({super.key, required this.kids});
  final bool kids;

  @override
  Widget build(BuildContext context) {
    Widget seg(String label, bool on, bool value) => GestureDetector(
          onTap: on ? null : () => AppState.I.update(() => AppState.I.kids = value),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(color: on ? C.green : Colors.transparent, borderRadius: BorderRadius.circular(999)),
            child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: on ? C.bg : C.green)),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: C.sand, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [seg('كبار', !kids, false), seg('صغار', kids, true)]),
    );
  }
}

class GradeChip extends StatelessWidget {
  const GradeChip(this.grade, {super.key});
  final String grade;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: C.mint, borderRadius: BorderRadius.circular(99)),
        child: Text(grade, style: const TextStyle(fontSize: 11, color: C.mintInk)),
      );
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.title, required this.juz, required this.done, required this.goal, required this.onTap});
  final String title;
  final int juz, done, goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = goal == 0 ? 0.0 : (done / goal).clamp(0.0, 1.0);
    return Panel(
      color: C.green,
      border: null,
      radius: 20,
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Expanded(child: Text('تابع من حيث توقفت', style: TextStyle(fontSize: 13, color: C.onGreenSoft))),
            Text('الجزء ${ar(juz)}', style: const TextStyle(fontSize: 12, color: C.goldSoft)),
          ]),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: C.bg)),
          const SizedBox(height: 12),
          Row(children: [
            const Expanded(child: Text('ورد اليوم', style: TextStyle(fontSize: 12, color: C.onGreenSoft))),
            Text(done >= goal ? 'أتممت وردك، بارك الله فيك' : '${ar(done)} من ${ar(goal)} صفحات',
                style: const TextStyle(fontSize: 12, color: C.onGreenSoft)),
          ]),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(value: p, minHeight: 6, backgroundColor: Colors.white.withValues(alpha: 0.15), color: C.gold),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
            decoration: BoxDecoration(color: C.gold, borderRadius: BorderRadius.circular(12)),
            child: const Text('أكمل القراءة', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: C.ink)),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.sub, required this.onTap});
  final IconData icon;
  final String title, sub;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Panel(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: C.green),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(sub, style: const TextStyle(fontSize: 12, color: C.muted), maxLines: 2),
          ],
        ),
      );
}

class _LastTest extends StatelessWidget {
  const _LastTest({required this.test, required this.onTap});
  final ({int right, int total, List<Ref> mistakes}) test;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final m = test.mistakes;
    final String sub;
    if (m.isEmpty) {
      sub = 'لا مواضع تحتاج مراجعة، أحسنت';
    } else {
      final names = {for (final r in m) Quran.I.surah(r.s).name}.toList();
      final where = names.length == 1 ? 'في سورة ${names.first}' : 'في ${ar(names.length)} سور';
      sub = m.length == 1 ? 'موضع واحد يحتاج مراجعة $where' : '${ar(m.length)} مواضع تحتاج مراجعة $where';
    }
    return Panel(
      color: C.sandSoft,
      border: null,
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Row(children: [
        const Icon(Icons.schedule_rounded, size: 22, color: C.goldDark),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('آخر تسميع: ${ar(test.right)} صحيحة من ${ar(test.total)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(sub, style: const TextStyle(fontSize: 12, color: C.muted)),
          ]),
        ),
      ]),
    );
  }
}
