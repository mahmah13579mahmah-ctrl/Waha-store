import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../brand.dart';
import '../catalog.dart';
import '../native.dart';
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
                  const SizedBox(height: 12),
                  _ShareRow(app),
                  if (app.screenshots.isNotEmpty || app.screenshotsWide.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    const Text('صور من التطبيق', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 10),
                    Builder(builder: (context) {
                      final shots = [...app.screenshots, ...app.screenshotsWide];
                      final tall = app.screenshots.length;
                      return SizedBox(
                        height: tall > 0 ? 340 : 200,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: shots.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, i) {
                            final wide = i >= tall;
                            return Center(
                              child: GestureDetector(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => _Gallery(shots, i)),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: B.line),
                                    boxShadow: const [BoxShadow(color: Color(0x1A0B5F6B), blurRadius: 10, offset: Offset(0, 4))],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(19),
                                    child: wide
                                        ? NetImg(shots[i], width: 296, height: 195)
                                        : NetImg(shots[i], width: 156, height: 338),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }),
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

class _ShareRow extends StatelessWidget {
  final AppEntry app;
  const _ShareRow(this.app);

  @override
  Widget build(BuildContext context) {
    final url = app.shareUrl;
    Widget btn(IconData icon, String label, VoidCallback onTap) => Expanded(
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        style: OutlinedButton.styleFrom(
          foregroundColor: B.deep,
          side: const BorderSide(color: B.line, width: 1.5),
          backgroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
    return Row(
      children: [
        btn(Icons.share_rounded, 'مشاركة', () {
          Native.share('«${app.name}» من واحة ستوديو: ${app.tagline}\n$url', title: 'شارك ${app.name}');
        }),
        const SizedBox(width: 10),
        btn(Icons.link_rounded, 'نسخ الرابط', () async {
          await Clipboard.setData(ClipboardData(text: url));
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('نسختُ رابط التطبيق، ألصقه لمن تريد')),
          );
        }),
      ],
    );
  }
}

class _Gallery extends StatefulWidget {
  final List<String> images;
  final int start;
  const _Gallery(this.images, this.start);

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  late final _pc = PageController(initialPage: widget.start);
  late int _i = widget.start;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF071E22),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text('${ar(_i + 1)} من ${ar(widget.images.length)}', style: const TextStyle(fontSize: 16)),
      ),
      body: PageView.builder(
        controller: _pc,
        itemCount: widget.images.length,
        onPageChanged: (i) => setState(() => _i = i),
        itemBuilder: (_, i) => InteractiveViewer(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: ClipRRect(borderRadius: BorderRadius.circular(18), child: NetImg(widget.images[i], fit: BoxFit.contain)),
            ),
          ),
        ),
      ),
    );
  }
}
