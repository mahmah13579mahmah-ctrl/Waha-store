import 'package:flutter/material.dart';

import '../brand.dart';
import '../catalog.dart';
import '../widgets.dart';

class DetailScreen extends StatelessWidget {
  final AppEntry app;
  const DetailScreen({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final apk = store.apkFor(app);
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            decoration: const BoxDecoration(gradient: B.barGradient),
            padding: EdgeInsets.fromLTRB(8, top + 8, 8, 60),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                tooltip: 'رجوع',
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 14, offset: Offset(0, 6))],
                        ),
                        child: Hero(tag: 'icon-${app.id}', child: AppIcon(app, size: 92)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              app.name,
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, height: 1.2),
                            ),
                            const Text(
                              'واحة ستوديو',
                              style: TextStyle(color: B.brand, fontWeight: FontWeight.w700, fontSize: 14),
                            ),
                            Text(app.tagline, style: const TextStyle(color: B.muted, fontSize: 13)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          _stat(app.versionName, 'الإصدار'),
                          const VerticalDivider(color: B.line, width: 1),
                          _stat(apk != null && apk.size > 0 ? mb(apk.size) : '—', 'الحجم'),
                          const VerticalDivider(color: B.line, width: 1),
                          _stat(app.category.isEmpty ? '—' : app.category, 'الفئة'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppAction(app, big: true),
                  if (app.apks.length > 1) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.phone_android_rounded, size: 18, color: B.muted),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Text(
                            'يختار المتجر النسخة المناسبة لجوالك تلقائيًا، حتى للجوالات القديمة.',
                            style: TextStyle(color: B.muted, fontSize: 13, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (app.screenshots.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 300,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: app.screenshots.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (_, i) => ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: NetImg(app.screenshots[i], width: 144, height: 300),
                        ),
                      ),
                    ),
                  ],
                  if (app.description.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    const Text('عن التطبيق', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(app.description, style: const TextStyle(fontSize: 15, height: 1.7)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) => Expanded(
    child: Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(color: B.muted, fontSize: 12)),
      ],
    ),
  );
}
