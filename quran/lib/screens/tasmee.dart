import 'package:flutter/material.dart';

import '../arabic.dart';
import '../data.dart';
import '../state.dart';
import '../tasmee_logic.dart';
import '../theme.dart';

/// Self-recitation test: the app shows the start of an ayah, the user recites
/// the rest to themselves, reveals the answer and marks it right or wrong.
class TasmeeScreen extends StatefulWidget {
  const TasmeeScreen({super.key, this.kids = false, this.standalone = false});
  final bool kids;
  final bool standalone; // opened as its own page (from the kids' screen)
  @override
  State<TasmeeScreen> createState() => _TasmeeScreenState();
}

enum _Step { setup, quiz, done }

class _TasmeeScreenState extends State<TasmeeScreen> {
  late QuizConfig cfg;
  _Step step = _Step.setup;
  List<Question> quiz = [];
  int i = 0;
  bool shown = false;
  int right = 0;
  final List<Question> mistakes = [];

  @override
  void initState() {
    super.initState();
    cfg = widget.kids ? QuizConfig(scope: Scope.amma, kind: Kind.surahStarts, count: 1, words: 3, questions: 5) : QuizConfig();
  }

  void _start(List<Question> qs) {
    if (qs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا توجد أسئلة بهذه الاختيارات، جرّب نطاقًا أوسع')));
      return;
    }
    setState(() {
      quiz = qs;
      i = 0;
      shown = false;
      right = 0;
      mistakes.clear();
      step = _Step.quiz;
    });
  }

  void _mark(bool ok) {
    setState(() {
      if (ok) {
        right++;
      } else {
        mistakes.add(quiz[i]);
      }
      if (i + 1 < quiz.length) {
        i++;
        shown = false;
      } else {
        step = _Step.done;
        AppState.I.update(() => AppState.I.lastTest = (right: right, total: quiz.length, mistakes: [for (final m in mistakes) m.start]));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
        child: Row(children: [
          if (widget.standalone || step != _Step.setup) ...[
            SquareButton(
              onTap: () {
                if (step != _Step.setup) {
                  setState(() => step = _Step.setup);
                } else {
                  Navigator.of(context).maybePop();
                }
              },
              child: const Icon(Icons.chevron_right, color: C.green, size: 24),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.kids ? 'سمّع لأبيك أو أمك' : 'اختبار التسميع',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: C.green)),
              const SizedBox(height: 2),
              Text(widget.kids ? 'يظهر أول الآية، وأنت تكمل' : 'سمّع على نفسك، ثم قارن بالمصحف',
                  style: const TextStyle(fontSize: 12.5, color: C.muted)),
            ]),
          ),
        ]),
      ),
      Expanded(
        child: switch (step) {
          _Step.setup => _setup(),
          _Step.quiz => _quiz(),
          _Step.done => _done(),
        },
      ),
    ]);
    if (!widget.standalone) return body;
    return Scaffold(backgroundColor: C.bg, body: SafeArea(child: body));
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
      );

  Widget _chips<T>(Map<T, String> opts, T value, ValueChanged<T> onPick) => Wrap(spacing: 8, runSpacing: 8, children: [
        for (final e in opts.entries) Choice(label: e.value, on: e.key == value, onTap: () => setState(() => onPick(e.key))),
      ]);

  Widget _setup() {
    final q = Quran.I;
    final pool = candidates(q, cfg).length;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), children: [
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _label('من أين تُختبر؟'),
          _chips(scopeLabels, cfg.scope, (v) => cfg.scope = v),
          if (cfg.scope == Scope.custom) ...[
            const SizedBox(height: 12),
            Row(children: [
              const Text('من  ', style: TextStyle(color: C.muted)),
              Expanded(child: _surahPick(cfg.fromSurah, (v) => cfg.fromSurah = v)),
              const Text('  إلى  ', style: TextStyle(color: C.muted)),
              Expanded(child: _surahPick(cfg.toSurah, (v) => cfg.toSurah = v)),
            ]),
          ],
        ]),
      ),
      const SizedBox(height: 12),
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _label('نوع الأسئلة'),
          _chips(kindLabels, cfg.kind, (v) => cfg.kind = v),
        ]),
      ),
      const SizedBox(height: 12),
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (cfg.kind != Kind.surahEnds) ...[
            _label('كم آية تسمّع في كل سؤال؟'),
            _chips({1: 'آية', 2: 'آيتان', 3: '٣ آيات'}, cfg.count, (v) => cfg.count = v),
            const SizedBox(height: 14),
          ],
          _label('كم كلمة تظهر لك من بداية الآية؟'),
          _chips({2: 'كلمتان', 3: '٣ كلمات', 5: '٥ كلمات'}, cfg.words, (v) => cfg.words = v),
          const SizedBox(height: 14),
          _label('عدد الأسئلة'),
          _chips({5: '٥', 10: '١٠', 20: '٢٠'}, cfg.questions, (v) => cfg.questions = v),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: cfg.hideSurah,
            activeThumbColor: C.gold,
            onChanged: (v) => setState(() => cfg.hideSurah = v),
            title: const Text('إخفاء اسم السورة', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            subtitle: const Text('أصعب قليلًا: تعرف السورة من أول الآية', style: TextStyle(fontSize: 12, color: C.muted)),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      BigButton(label: 'ابدأ الاختبار', onTap: () => _start(makeQuiz(q, cfg))),
      const SizedBox(height: 8),
      Text(pool == 0 ? 'لا توجد مواضع بهذه الاختيارات' : 'المواضع المتاحة: ${ar(pool)}',
          textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: C.muted)),
    ]);
  }

  Widget _surahPick(int value, ValueChanged<int> onPick) => DropdownButtonFormField<int>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: C.bg,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: C.line)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: C.line)),
        ),
        items: [for (final s in Quran.I.surahs) DropdownMenuItem(value: s.n, child: Text(s.name, overflow: TextOverflow.ellipsis))],
        onChanged: (v) => setState(() => onPick(v ?? value)),
      );

  Widget _quiz() {
    final q = Quran.I;
    final qu = quiz[i];
    final answer = qu.answer(q);
    final wrong = mistakes.length;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), children: [
      Row(children: [
        Expanded(child: Text('السؤال ${ar(i + 1)} من ${ar(quiz.length)}', style: const TextStyle(fontSize: 13, color: C.muted))),
        Text('صحيحة ${ar(right)} · أخطاء ${ar(wrong)}', style: const TextStyle(fontSize: 13, color: C.muted)),
      ]),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: LinearProgressIndicator(value: i / quiz.length, minHeight: 5, backgroundColor: C.sand, color: C.gold),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: C.paper, borderRadius: BorderRadius.circular(22), border: Border.all(color: C.paperLine)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(
            cfg.hideSurah && !shown ? 'السورة مخفية' : 'سورة ${q.surah(qu.start.s).name}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: C.goldDark),
          ),
          const SizedBox(height: 12),
          Text('${qu.prompt(q, cfg.words)} …',
              textAlign: TextAlign.center, style: const TextStyle(fontFamily: quranFont, fontSize: 28, height: 2, color: C.green)),
          const SizedBox(height: 8),
          Text('أكمل من هنا: ${ayatLabel(qu.count)}${qu.start.a + qu.count - 1 >= q.surah(qu.start.s).length ? ' حتى آخر السورة' : ''}',
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: C.muted)),
          if (shown) ...[
            const Divider(height: 28, color: C.paperLine),
            Text.rich(
              TextSpan(children: [
                for (final r in answer) ...[
                  TextSpan(text: '${q.text(r)} '),
                  TextSpan(text: '﴿${ar(r.a)}﴾ ', style: const TextStyle(color: C.goldDark)),
                ],
                const TextSpan(text: ' توقّف', style: TextStyle(fontFamily: 'Tajawal', fontSize: 13, color: C.muted)),
              ]),
              textAlign: TextAlign.justify,
              style: const TextStyle(fontFamily: quranFont, fontSize: 22, height: 2.1, color: C.ink),
            ),
          ],
        ]),
      ),
      const SizedBox(height: 16),
      if (!shown)
        BigButton(label: 'أظهر الإجابة', onTap: () => setState(() => shown = true))
      else
        Row(children: [
          Expanded(child: BigButton(label: 'أصبت', onTap: () => _mark(true))),
          const SizedBox(width: 12),
          Expanded(child: BigButton(label: 'أخطأت', color: C.red, onTap: () => _mark(false))),
        ]),
      const SizedBox(height: 12),
      const Text('لا يسمعك التطبيق، أنت تحكم على نفسك بأمانة', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: C.muted)),
    ]);
  }

  Widget _done() {
    final q = Quran.I;
    final total = quiz.length;
    final pct = total == 0 ? 0 : (right * 100 / total).round();
    Widget stat(String v, String l) => Column(children: [
          Text(v, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: C.bg)),
          Text(l, style: const TextStyle(fontSize: 12, color: C.onGreenSoft)),
        ]);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: C.green, borderRadius: BorderRadius.circular(22)),
        child: Column(children: [
          Text(pct >= 90 ? 'ما شاء الله، حفظ متقن' : 'انتهى الاختبار',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: C.bg)),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            stat(ar(right), 'صحيحة'),
            stat(ar(mistakes.length), 'أخطاء'),
            stat('${ar(pct)}٪', 'الإتقان'),
          ]),
        ]),
      ),
      const SizedBox(height: 14),
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('مواضع تحتاج مراجعة', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (mistakes.isEmpty)
            const Text('لا يوجد، أحسنت', style: TextStyle(color: C.muted))
          else
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final m in mistakes)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: C.redSoft, borderRadius: BorderRadius.circular(99)),
                  child: Text('${q.surah(m.start.s).name} ${ar(m.start.a)}', style: const TextStyle(fontSize: 13, color: C.red)),
                ),
            ]),
        ]),
      ),
      const SizedBox(height: 16),
      if (mistakes.isNotEmpty) ...[
        BigButton(label: 'اختبرني في مواضع أخطائي', onTap: () => _start(List.of(mistakes)..shuffle())),
        const SizedBox(height: 10),
      ],
      BigButton(label: 'اختبار جديد', outline: true, onTap: () => setState(() => step = _Step.setup)),
    ]);
  }
}
