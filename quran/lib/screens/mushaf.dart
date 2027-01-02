import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../arabic.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';

void openReader(BuildContext context, {required int page, Ref? select, bool listen = false}) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => Reader(page: page, select: select, listen: listen)));
}

// ------------------------------------------------------------------ index

class MushafIndex extends StatefulWidget {
  const MushafIndex({super.key});
  @override
  State<MushafIndex> createState() => _MushafIndexState();
}

class _MushafIndexState extends State<MushafIndex> {
  int view = 0; // 0 surahs, 1 juz, 2 bookmarks
  String query = '';

  @override
  Widget build(BuildContext context) {
    final q = Quran.I;
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final st = AppState.I;
        final surahs = q.surahs.where((s) => query.isEmpty || s.name.contains(query) || '${s.n}' == query).toList();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Row(children: [
                const Expanded(child: Text('المصحف', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: C.green))),
                TextButton(
                  onPressed: () => openReader(context, page: st.lastPage, select: st.last),
                  child: Text('الصفحة ${ar(st.lastPage)}', style: const TextStyle(color: C.goldDark, fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                for (final (i, t) in const [(0, 'السور'), (1, 'الأجزاء'), (2, 'العلامات')]) ...[
                  Choice(label: t, on: view == i, onTap: () => setState(() => view = i)),
                  const SizedBox(width: 8),
                ],
              ]),
            ),
            if (view == 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: TextField(
                  onChanged: (v) => setState(() => query = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم السورة',
                    prefixIcon: const Icon(Icons.search, color: C.muted),
                    filled: true,
                    fillColor: Colors.white,
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.line)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.line)),
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Expanded(
              child: switch (view) {
                0 => ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: surahs.length,
                    itemBuilder: (context, i) {
                      final s = surahs[i];
                      final r = Ref(s.n, 1);
                      return _Row(
                        badge: ar(s.n),
                        title: 'سورة ${s.name}',
                        sub: '${s.type} · ${ayatLabel(s.length)}',
                        trail: ar(q.pageOf(r)),
                        onTap: () => openReader(context, page: q.pageOf(r), select: r),
                      );
                    },
                  ),
                1 => ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: 30,
                    itemBuilder: (context, i) {
                      final r = q.juz[i];
                      return _Row(
                        badge: ar(i + 1),
                        title: 'الجزء ${ar(i + 1)}',
                        sub: 'يبدأ من سورة ${q.surah(r.s).name}، الآية ${ar(r.a)}',
                        trail: ar(q.pageOf(r)),
                        onTap: () => openReader(context, page: q.pageOf(r), select: r),
                      );
                    },
                  ),
                _ => st.bookmarks.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text('لا توجد علامات بعد.\nاضغط على أي آية في المصحف ثم اختر «علامة».',
                              textAlign: TextAlign.center, style: TextStyle(color: C.muted, height: 1.7)),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                        children: [
                          for (final r in st.bookmarks)
                            _Row(
                              badge: ar(r.a),
                              title: 'سورة ${q.surah(r.s).name}، الآية ${ar(r.a)}',
                              sub: firstWords(q.text(r), 6),
                              trail: ar(q.pageOf(r)),
                              onTap: () => openReader(context, page: q.pageOf(r), select: r),
                            ),
                        ],
                      ),
              },
            ),
          ],
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.badge, required this.title, required this.sub, required this.trail, required this.onTap});
  final String badge, title, sub, trail;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Panel(
          radius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          onTap: onTap,
          child: Row(children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: C.sandSoft, borderRadius: BorderRadius.circular(12)),
              child: Text(badge, style: const TextStyle(fontWeight: FontWeight.w700, color: C.goldDark)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(sub, style: const TextStyle(fontSize: 12, color: C.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
            Text('ص $trail', style: const TextStyle(fontSize: 12, color: C.muted)),
          ]),
        ),
      );
}

// ------------------------------------------------------------------ reader

class Reader extends StatefulWidget {
  const Reader({super.key, required this.page, this.select, this.listen = false});
  final int page;
  final Ref? select;
  final bool listen;
  @override
  State<Reader> createState() => _ReaderState();
}

class _ReaderState extends State<Reader> {
  late final PageController ctrl;
  late int page;
  Ref? selected;
  final player = Player.I;
  Ref? _lastPlayed;

  @override
  void initState() {
    super.initState();
    page = widget.page.clamp(1, 604);
    selected = widget.select ?? Quran.I.ayatOfPage(page).first;
    ctrl = PageController(initialPage: page - 1);
    player.addListener(_onPlayer);
    WidgetsBinding.instance.addPostFrameCallback((_) => AppState.I.pageSeen(page));
    if (widget.listen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اضغط على أي آية، ثم زر التشغيل لتسمعها وتكررها')));
        }
      });
    }
  }

  void _onPlayer() {
    final cur = player.current;
    if (player.playing && cur != null && cur != _lastPlayed) {
      _lastPlayed = cur;
      setState(() => selected = cur);
      AppState.I.update(() => AppState.I.last = cur);
      final p = Quran.I.pageOf(cur);
      if (p != page && ctrl.hasClients) {
        ctrl.animateToPage(p - 1, duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
      }
    }
    if (player.error != null && mounted) {
      final msg = player.error!;
      player.error = null;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    player.removeListener(_onPlayer);
    player.stop();
    ctrl.dispose();
    super.dispose();
  }

  void _select(Ref r) {
    setState(() => selected = r);
    AppState.I.update(() => AppState.I.last = r);
  }

  @override
  Widget build(BuildContext context) {
    final q = Quran.I;
    final st = AppState.I;
    final first = q.ayatOfPage(page).first;
    final focus = (selected != null && q.pageOf(selected!) == page) ? selected! : first;
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(children: [
              const BackButtonSquare(),
              Expanded(
                child: Column(children: [
                  Text('سورة ${q.surah(focus.s).name}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: C.green)),
                  const SizedBox(height: 2),
                  Text('الجزء ${ar(q.juzOf(first))} · الصفحة ${ar(page)}', style: const TextStyle(fontSize: 12, color: C.muted)),
                ]),
              ),
              SquareButton(
                width: 34,
                onTap: () => st.update(() => st.fontSize = (st.fontSize - 2).clamp(18.0, 40.0)),
                child: const Text('أ-', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: C.green)),
              ),
              const SizedBox(width: 6),
              SquareButton(
                width: 34,
                onTap: () => st.update(() => st.fontSize = (st.fontSize + 2).clamp(18.0, 40.0)),
                child: const Text('أ+', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.green)),
              ),
            ]),
          ),
          Expanded(
            child: PageView.builder(
              controller: ctrl,
              itemCount: 604,
              onPageChanged: (i) {
                setState(() => page = i + 1);
                st.pageSeen(i + 1);
              },
              itemBuilder: (context, i) => _PageBody(
                page: i + 1,
                fontSize: st.fontSize,
                selected: selected,
                playing: player.playing ? player.current : null,
                onPick: _select,
              ),
            ),
          ),
          if (selected != null) _AyahBar(ref: selected!, onListen: () => player.play(selected!)),
          _PlayerBar(
            current: selected ?? first,
            onPrev: () {
              final p = q.prev(selected ?? first);
              if (p == null) return;
              _select(p);
              if (q.pageOf(p) != page) ctrl.jumpToPage(q.pageOf(p) - 1);
              if (player.playing) player.play(p);
            },
            onNext: () {
              final n = q.next(selected ?? first);
              if (n == null) return;
              _select(n);
              if (q.pageOf(n) != page) ctrl.jumpToPage(q.pageOf(n) - 1);
              if (player.playing) player.play(n);
            },
          ),
        ]),
      ),
    );
  }
}

class _PageBody extends StatefulWidget {
  const _PageBody({required this.page, required this.fontSize, required this.selected, required this.playing, required this.onPick});
  final int page;
  final double fontSize;
  final Ref? selected, playing;
  final ValueChanged<Ref> onPick;
  @override
  State<_PageBody> createState() => _PageBodyState();
}

class _PageBodyState extends State<_PageBody> {
  final List<TapGestureRecognizer> _taps = [];

  void _clear() {
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _clear();
    final q = Quran.I;
    final ayat = q.ayatOfPage(widget.page);
    final blocks = <Widget>[];
    var spans = <InlineSpan>[];
    final base = TextStyle(fontFamily: quranFont, fontSize: widget.fontSize, height: 2.2, color: C.ink);

    void flush() {
      if (spans.isEmpty) return;
      blocks.add(Text.rich(TextSpan(children: spans), textAlign: TextAlign.justify, style: base));
      spans = [];
    }

    for (final r in ayat) {
      if (r.a == 1) {
        flush();
        blocks.add(SurahTitle(name: q.surah(r.s).name));
        if (r.s != 1 && r.s != 9) {
          blocks.add(Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(q.text(const Ref(1, 1)), textAlign: TextAlign.center, style: base.copyWith(color: C.green)),
          ));
        }
      }
      final tap = TapGestureRecognizer()..onTap = () => widget.onPick(r);
      _taps.add(tap);
      final on = r == widget.playing || r == widget.selected;
      spans.add(TextSpan(
        style: on ? TextStyle(backgroundColor: r == widget.playing ? C.pick : C.pick.withValues(alpha: 0.6)) : null,
        children: [
          TextSpan(text: '${q.text(r)} ', recognizer: tap),
          TextSpan(text: '﴿${ar(r.a)}﴾', style: const TextStyle(color: C.goldDark), recognizer: tap),
          const TextSpan(text: ' '),
        ],
      ));
    }
    flush();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 22),
        decoration: BoxDecoration(
          color: C.paper,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: C.paperLine),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: blocks),
      ),
    );
  }
}

class SurahTitle extends StatelessWidget {
  const SurahTitle({super.key, required this.name});
  final String name;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 4, bottom: 10),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: C.titleBox, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.titleLine)),
        child: Text('سُورَةُ $name', textAlign: TextAlign.center, style: const TextStyle(fontFamily: quranFont, fontSize: 20, color: C.green)),
      );
}

class _AyahBar extends StatelessWidget {
  const _AyahBar({required this.ref, required this.onListen});
  final Ref ref;
  final VoidCallback onListen;
  @override
  Widget build(BuildContext context) {
    final q = Quran.I;
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final marked = AppState.I.isBookmarked(ref);
        Widget act(IconData icon, String label, VoidCallback onTap) => InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(icon, size: 17, color: C.goldDark),
                  const SizedBox(width: 4),
                  Text(label, style: const TextStyle(fontSize: 12.5, color: C.ink)),
                ]),
              ),
            );
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
          child: Panel(
            radius: 16,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(children: [
              Expanded(
                child: Text('الآية ${ar(ref.a)} · ${q.surah(ref.s).name}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: C.green)),
              ),
              act(Icons.play_arrow_rounded, 'استمع', onListen),
              act(marked ? Icons.bookmark : Icons.bookmark_border, 'علامة', () => AppState.I.toggleBookmark(ref)),
              act(Icons.ios_share_rounded, 'مشاركة', () => shareText('مشاركة الآية', '${q.text(ref)} ﴿${ar(ref.a)}﴾\n[سورة ${q.surah(ref.s).name}]')),
            ]),
          ),
        );
      },
    );
  }
}

class _PlayerBar extends StatelessWidget {
  const _PlayerBar({required this.current, required this.onPrev, required this.onNext});
  final Ref current;
  final VoidCallback onPrev, onNext;

  @override
  Widget build(BuildContext context) {
    final p = Player.I;
    final st = AppState.I;
    final q = Quran.I;
    const soft = TextStyle(fontSize: 12, color: C.onGreenSoft);
    Widget pill(String text, VoidCallback onTap) => InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Text(text, style: const TextStyle(fontSize: 12, color: C.bg)),
          ),
        );
    final speeds = [0.75, 1.0, 1.25];
    final speedLabel = {0.75: '٠٫٧٥x', 1.0: '١x', 1.25: '١٫٢٥x'}[st.speed] ?? '١x';
    return ListenableBuilder(
      listenable: Listenable.merge([p, st]),
      builder: (context, _) => Container(
        decoration: const BoxDecoration(color: C.green, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Expanded(
              child: InkWell(
                onTap: () => _pickReciter(context),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('القارئ', style: soft),
                  const SizedBox(height: 2),
                  Text('${p.reciter.name} ▾', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: C.bg)),
                ]),
              ),
            ),
            pill('تكرار الآية ×${ar(st.repeat)}', () => st.update(() => st.repeat = st.repeat % 5 + 1)),
            const SizedBox(width: 8),
            pill('السرعة $speedLabel', () => p.setSpeed(speeds[(speeds.indexOf(st.speed) + 1) % speeds.length])),
          ]),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: current.a / q.surah(current.s).length,
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.15),
              color: C.gold,
            ),
          ),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(onPressed: onPrev, icon: const Icon(Icons.skip_next_rounded, color: C.bg, size: 30), tooltip: 'الآية السابقة'),
            const SizedBox(width: 24),
            SizedBox(
              width: 58,
              height: 58,
              child: Material(
                color: C.gold,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => p.toggle(current),
                  child: Center(
                    child: p.loading
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: C.ink))
                        : Icon(p.playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: C.ink, size: 30),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 24),
            IconButton(onPressed: onNext, icon: const Icon(Icons.skip_previous_rounded, color: C.bg, size: 30), tooltip: 'الآية التالية'),
          ]),
        ]),
      ),
    );
  }

  void _pickReciter(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('اختر القارئ', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: C.green)),
          ),
          for (final r in Reciter.all)
            ListTile(
              title: Text(r.name),
              trailing: r.id == Player.I.reciter.id ? const Icon(Icons.check_rounded, color: C.gold) : null,
              onTap: () {
                AppState.I.update(() => AppState.I.reciter = r.id);
                Navigator.pop(context);
              },
            ),
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text('التلاوة تحتاج اتصالًا بالإنترنت، أما المصحف فيعمل دونه.', style: TextStyle(fontSize: 12, color: C.muted)),
          ),
        ]),
      ),
    );
  }
}
