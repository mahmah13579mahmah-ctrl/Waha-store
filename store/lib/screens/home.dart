import 'package:flutter/material.dart';

import '../brand.dart';
import '../catalog.dart';
import '../flows.dart';
import '../widgets.dart';
import 'detail.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final apps = store.apps;
    return RefreshIndicator(
      color: B.brand,
      onRefresh: store.refresh,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const _Header(),
          Transform.translate(
            offset: const Offset(0, -38),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Hero(),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(
                        child: Text('تطبيقاتنا', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                      ),
                      if (apps.isNotEmpty)
                        Text(
                          '${ar(apps.length)} ${apps.length == 2 ? 'تطبيق' : 'تطبيقات'}',
                          style: const TextStyle(fontSize: 13, color: B.muted),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (store.loading && apps.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator(color: B.brand)),
                    ),
                  for (final a in apps) ...[AppCard(a), const SizedBox(height: 14)],
                  const _Soon(),
                  if (store.catalog != null && !store.catalog!.fresh) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'لا يوجد إنترنت الآن، هذه آخر قائمة محفوظة.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: B.muted, fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      decoration: const BoxDecoration(gradient: B.barGradient),
      padding: EdgeInsets.fromLTRB(18, top + 18, 18, 56),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [BoxShadow(color: Color(0x2E000000), blurRadius: 12, offset: Offset(0, 4))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset('assets/img/store.png', width: 48, height: 48),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'واحة ستور',
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, height: 1.2),
                ),
                Text('تطبيقات واحة ستوديو', style: TextStyle(color: Color(0xEBFFFFFF), fontSize: 13)),
              ],
            ),
          ),
          Material(
            color: const Color(0x2EFFFFFF),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => openParentsCorner(context),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(Icons.lock_outline_rounded, color: Colors.white, semanticLabel: 'ركن الوالدين'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 118),
      decoration: BoxDecoration(
        color: B.deep,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x400B5F6B), blurRadius: 20, offset: Offset(0, 8))],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            end: 6,
            bottom: -6,
            child: Image.asset('assets/img/fahim.png', width: 118, height: 118),
          ),
          const Padding(
            padding: EdgeInsetsDirectional.fromSTEB(18, 18, 120, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'كل تطبيقاتنا في مكان واحد',
                  style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800, height: 1.35),
                ),
                SizedBox(height: 6),
                Text('تنزيل سهل، وتحديثات تصلك أولًا بأول', style: TextStyle(color: B.mint, fontSize: 13, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  final AppEntry app;
  const AppCard(this.app, {super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final apk = store.apkFor(app);
    final meta = <String>[
      if (app.versionName.isNotEmpty) ...['الإصدار', app.versionName],
      if (apk != null && apk.size > 0) mb(apk.size),
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: B.sand, offset: Offset(0, 3))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(app: app))),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Hero(tag: 'icon-${app.id}', child: AppIcon(app)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(app.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      Text(app.tagline, style: const TextStyle(fontSize: 13, color: B.muted)),
                      if (meta.isNotEmpty)
                        Wrap(
                          spacing: 6,
                          children: [
                            for (var i = 0; i < meta.length; i++) ...[
                              if (i > 0 && meta[i].endsWith('م.ب'))
                                const Text('·', style: TextStyle(fontSize: 12, color: B.muted)),
                              Text(meta[i], style: const TextStyle(fontSize: 12, color: B.muted)),
                            ],
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AppAction(app),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Soon extends StatelessWidget {
  const _Soon();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashPainter(),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(Icons.add_rounded, color: Color(0xFF2F5960), size: 26),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'تطبيقات جديدة من واحة ستوديو تظهر هنا تلقائيًا',
                style: TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF2F5960)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(20));
    final path = Path()..addRRect(rr.deflate(1));
    final paint = Paint()
      ..color = B.dash
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 7), paint);
        d += 12;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
