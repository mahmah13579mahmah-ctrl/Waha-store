import 'package:flutter/material.dart';

import '../brand.dart';
import '../config.dart';
import '../widgets.dart';

class AboutTab extends StatelessWidget {
  const AboutTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final top = MediaQuery.paddingOf(context).top;
    Widget point(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: B.brand, size: 22),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15, height: 1.6))),
        ],
      ),
    );
    return ListView(
      padding: EdgeInsets.fromLTRB(20, top + 28, 20, 24),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Image.asset('assets/img/store.png', width: 96, height: 96),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'واحة ستور',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
        Text(
          'الإصدار $storeVersionName',
          textAlign: TextAlign.center,
          style: const TextStyle(color: B.muted, fontSize: 14),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Column(
            children: [
              point(Icons.verified_rounded, 'كل التطبيقات هنا من واحة ستوديو فقط.'),
              point(Icons.fingerprint_rounded, 'قبل أي تثبيت يتأكد المتجر أن الملف سليم ولم يتغيّر.'),
              point(Icons.lock_outline_rounded, 'سؤال للوالدين قبل كل تثبيت أو تحديث، ويمكن إيقافه من ركن الوالدين.'),
              point(Icons.phone_android_rounded, 'يختار المتجر النسخة المناسبة لجوالك، حتى للجوالات القديمة.'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          store.catalog?.fresh == true ? 'قائمة التطبيقات محدّثة الآن.' : 'قائمة التطبيقات محفوظة من آخر اتصال.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: B.muted, fontSize: 13),
        ),
      ],
    );
  }
}
