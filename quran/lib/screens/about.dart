import 'package:flutter/material.dart';

import '../arabic.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';

/// Settings (daily portion, reciter) and the sources the app relies on.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: AppState.I,
          builder: (context, _) {
            final st = AppState.I;
            return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 28), children: [
              const Row(children: [
                BackButtonSquare(),
                SizedBox(width: 12),
                Text('الإعدادات والمصادر', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: C.green)),
              ]),
              const SizedBox(height: 16),
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('ورد اليوم', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  const Text('كم صفحة تريد أن تقرأ كل يوم؟', style: TextStyle(fontSize: 12.5, color: C.muted)),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final n in const [2, 5, 10, 20])
                      Choice(label: '${ar(n)} صفحات', on: st.goalPages == n, onTap: () => st.update(() => st.goalPages = n)),
                  ]),
                ]),
              ),
              const SizedBox(height: 12),
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('القارئ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final r in Reciter.all)
                      Choice(label: r.name, on: Player.I.reciter.id == r.id, onTap: () => st.update(() => st.reciter = r.id)),
                  ]),
                  const SizedBox(height: 8),
                  const Text('في وضع الصغار يُستعمل صوت الحصري المعلّم لأنه أبطأ وأوضح للحفظ.', style: TextStyle(fontSize: 12, color: C.muted)),
                ]),
              ),
              const SizedBox(height: 20),
              const Text('المصادر', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: C.green)),
              const SizedBox(height: 10),
              const _Source(
                title: 'نص القرآن الكريم',
                body: 'نص المصحف بالرسم العثماني من مشروع تنزيل (Tanzil Quran Text)، منقول كما هو دون أي تغيير.\ntanzil.net',
              ),
              const _Source(
                title: 'الأحاديث وشرحها',
                body: 'من موسوعة الأحاديث النبوية، مع الشرح المبسط والفوائد كما وردت فيها.\nHadeethEnc.com',
              ),
              const _Source(
                title: 'التلاوات',
                body: 'تُشغَّل من موقع EveryAyah.com آيةً آية، وحقوق كل تلاوة محفوظة لقارئها.',
              ),
              const _Source(
                title: 'الخطوط',
                body: 'خط Amiri Quran وخط Tajawal، وكلاهما برخصة SIL Open Font License.',
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => _showLicense(context),
                child: const Text('اقرأ شروط استخدام نص تنزيل', style: TextStyle(color: C.goldDark, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 8),
              const Text('واحة القرآن ٠٫١ · واحة ستوديو\nبلا إعلانات', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: C.muted, height: 1.7)),
            ]);
          },
        ),
      ),
    );
  }

  Future<void> _showLicense(BuildContext context) async {
    final text = await loadTanzilLicense();
    if (!context.mounted) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (context, sc) => ListView(controller: sc, padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
          Directionality(textDirection: TextDirection.ltr, child: Text(text, style: const TextStyle(fontSize: 12.5, height: 1.6))),
        ]),
      ),
    );
  }
}

class _Source extends StatelessWidget {
  const _Source({required this.title, required this.body});
  final String title, body;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(body, style: const TextStyle(fontSize: 13, color: C.muted, height: 1.6)),
          ]),
        ),
      );
}
