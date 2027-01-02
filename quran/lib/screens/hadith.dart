import 'package:flutter/material.dart';

import '../arabic.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import 'home.dart' show GradeChip;

class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key, this.startId, this.standalone = false});
  final int? startId;
  final bool standalone;
  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  String? cat; // null = all, 'fav' = saved
  int pos = 0;
  final scroll = ScrollController();

  List<Hadith> get list {
    final all = Hadiths.I.items;
    if (cat == null) return all;
    if (cat == 'fav') return all.where((h) => AppState.I.favHadith.contains(h.id)).toList();
    return all.where((h) => h.cat == cat).toList();
  }

  @override
  void initState() {
    super.initState();
    final id = widget.startId ?? Hadiths.I.ofDay(DateTime.now()).id;
    pos = Hadiths.I.items.indexWhere((h) => h.id == id).clamp(0, Hadiths.I.items.length - 1);
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void _pick(String? c) => setState(() {
        cat = c;
        pos = 0;
      });

  void _next() {
    setState(() => pos = (pos + 1) % list.length);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final body = ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final l = list;
        final h = l.isEmpty ? null : l[pos % l.length];
        final today = Hadiths.I.ofDay(DateTime.now()).id;
        final fav = h != null && AppState.I.favHadith.contains(h.id);
        return Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Row(children: [
              if (widget.standalone) ...[const BackButtonSquare(), const SizedBox(width: 12)],
              Expanded(
                child: Text(h != null && h.id == today ? 'حديث اليوم' : 'الأحاديث',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: C.green)),
              ),
              if (h != null)
                SquareButton(
                  onTap: () => AppState.I.update(() => fav ? AppState.I.favHadith.remove(h.id) : AppState.I.favHadith.add(h.id)),
                  child: Icon(fav ? Icons.bookmark : Icons.bookmark_border, color: C.goldDark, size: 21),
                ),
            ]),
          ),
          SizedBox(
            height: 40,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
              _chip('الكل', cat == null, () => _pick(null)),
              for (final c in Hadiths.I.categories) _chip(c.title, cat == c.key, () => _pick(c.key)),
              _chip('المحفوظة', cat == 'fav', () => _pick('fav')),
            ]),
          ),
          Expanded(
            child: h == null
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('لم تحفظ أحاديث بعد.\nاضغط على علامة الحفظ أعلى أي حديث.',
                          textAlign: TextAlign.center, style: TextStyle(color: C.muted, height: 1.7)),
                    ),
                  )
                : ListView(controller: scroll, padding: const EdgeInsets.fromLTRB(20, 10, 20, 24), children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(color: C.paper, borderRadius: BorderRadius.circular(22), border: Border.all(color: C.paperLine)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (h.intro.isNotEmpty) Text(h.intro, style: const TextStyle(fontSize: 13, color: C.muted, height: 1.6)),
                        const SizedBox(height: 8),
                        Text('«${h.text}»', style: const TextStyle(fontFamily: quranFont, fontSize: 23, height: 1.95, color: C.green)),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, runSpacing: 6, children: [
                          if (h.grade.isNotEmpty) GradeChip(h.grade),
                          if (h.attribution.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(color: C.sandSoft, borderRadius: BorderRadius.circular(99)),
                              child: Text(h.attribution, style: const TextStyle(fontSize: 11, color: C.goldDark)),
                            ),
                        ]),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    if (h.explanation.isNotEmpty)
                      Panel(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('الشرح المبسّط', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: C.green)),
                          const SizedBox(height: 8),
                          Text(h.explanation, style: const TextStyle(fontSize: 14.5, height: 1.8)),
                        ]),
                      ),
                    if (h.hints.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Panel(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('من فوائد الحديث', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: C.green)),
                          const SizedBox(height: 8),
                          for (var k = 0; k < h.hints.length; k++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  alignment: Alignment.center,
                                  margin: const EdgeInsets.only(top: 2, left: 10),
                                  decoration: const BoxDecoration(color: C.sandSoft, shape: BoxShape.circle),
                                  child: Text(ar(k + 1), style: const TextStyle(fontSize: 12, color: C.goldDark, fontWeight: FontWeight.w700)),
                                ),
                                Expanded(child: Text(h.hints[k], style: const TextStyle(fontSize: 14, height: 1.7))),
                              ]),
                            ),
                        ]),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                        child: BigButton(
                          label: 'مشاركة الحديث',
                          outline: true,
                          onTap: () => shareText('مشاركة الحديث', '«${h.text}»\n${h.attribution}\n\nالمصدر: ${Hadiths.I.source}'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: BigButton(label: 'الحديث التالي', onTap: l.length > 1 ? _next : null)),
                    ]),
                    const SizedBox(height: 14),
                    Text('المصدر: ${Hadiths.I.source}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, color: C.muted)),
                  ]),
          ),
        ]);
      },
    );
    if (!widget.standalone) return body;
    return Scaffold(backgroundColor: C.bg, body: SafeArea(child: body));
  }

  Widget _chip(String label, bool on, VoidCallback onTap) =>
      Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: Choice(label: label, on: on, onTap: onTap));
}
