import 'package:flutter/material.dart';

import '../brand.dart';
import '../native.dart';

/// شرح بسيط لإذن «تثبيت التطبيقات غير المعروفة». يرجع true عندما يُفعَّل الإذن.
class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> with WidgetsBindingObserver {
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
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    // عندما يرجع الوالد من الإعدادات ويكون قد فعّل الإذن، نكمل التثبيت وحدنا.
    if (state == AppLifecycleState.resumed && await Native.canInstall() && mounted) {
      Navigator.pop(context, true);
    }
  }

  Widget _step(String n, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: B.soft, shape: BoxShape.circle),
          child: Text(
            n,
            style: const TextStyle(color: B.brandDark, fontWeight: FontWeight.w800, fontSize: 17),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: B.cream,
      appBar: AppBar(backgroundColor: B.cream, elevation: 0, foregroundColor: B.ink),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // الشرح يتمرّر إذا ضاقت الشاشة أو كبر الخط، والزر يبقى ظاهرًا في الأسفل دائمًا.
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(child: Image.asset('assets/img/nour.png', height: box.maxHeight < 520 ? 90 : 150)),
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(color: B.sand, borderRadius: BorderRadius.circular(20)),
                          child: const Text('للوالدين', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text('خطوة واحدة قبل أول تثبيت', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      const Text(
                        'أندرويد يطلب أن تسمح لـ«واحة ستور» بتثبيت التطبيقات. تفعلها مرة واحدة فقط.',
                        style: TextStyle(fontSize: 15, color: B.muted, height: 1.6),
                      ),
                      const SizedBox(height: 20),
                      _step(ar(1), 'اضغط «فتح الإعدادات»'),
                      _step(ar(2), 'فعّل «السماح من هذا المصدر»'),
                      _step(ar(3), 'ارجع هنا، ويكمل التثبيت وحده'),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      backgroundColor: B.brand,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    onPressed: Native.openInstallSettings,
                    child: const Text('فتح الإعدادات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('ليس الآن', style: TextStyle(fontSize: 16, color: B.muted)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
