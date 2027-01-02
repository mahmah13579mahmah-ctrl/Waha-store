import 'package:flutter/material.dart';

import '../brand.dart';
import '../catalog.dart';
import '../flows.dart';
import '../search.dart';
import '../widgets.dart';
import 'detail.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _search = TextEditingController();
  String _query = '';
  String? _cat;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _count(int n) => n == 1
      ? 'تطبيق واحد'
      : n == 2
      ? 'تطبيقان'
      : n <= 10
      ? '${ar(n)} تطبيقات'
      : '${ar(n)} تطبيقًا';

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cats = store.catalog?.categories ?? const <String>[];
    final cat = cats.contains(_cat) ? _cat : null;
    final shown = store.apps.where((a) => (cat == null || a.category == cat) && appMatches(a, _query)).toList();
    final searching = _query.trim().isNotEmpty;
    final title = searching ? 'نتائج البحث' : (cat ?? 'كل التطبيقات');
    return RefreshIndicator(
      color: B.brand,
      onRefresh: store.refresh,
      child: ListView(
        padding: EdgeInsets.zero,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          _Header(
            search: _search,
            onChanged: (v) => setState(() => _query = v),
          ),
          if (cats.length > 1)
            SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                children: [
                  _CatChip(label: 'الكل', selected: cat == null, onTap: () => setState(() => _cat = null)),
                  for (final c in cats) ...[
                    const SizedBox(width: 8),
                    _CatChip(label: c, selected: cat == c, onTap: () => setState(() => _cat = c)),
                  ],
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    ),
                    if (shown.isNotEmpty)
                      Text(_count(shown.length), style: const TextStyle(fontSize: 13, color: B.muted)),
                  ],
                ),
                const SizedBox(height: 12),
                if (store.loading && store.apps.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator(color: B.brand)),
                  )
                else if (shown.isEmpty)
                  _NoResults(query: _query.trim(), inCategory: cat != null, onShowAll: () => setState(() => _cat = null)),
                for (final a in shown) ...[AppCard(a), const SizedBox(height: 12)],
                if (!searching && cat == null && store.apps.isNotEmpty) const _Soon(),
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
        ],
      ),
    );
  }
}

class _CatChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CatChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? B.deep : Colors.white,
      shape: StadiumBorder(side: BorderSide(color: selected ? B.deep : B.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : B.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  final String query;
  final bool inCategory;
  final VoidCallback onShowAll;
  const _NoResults({required this.query, required this.inCategory, required this.onShowAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 44, color: B.dash),
          const SizedBox(height: 10),
          Text(
            query.isEmpty ? 'لا توجد تطبيقات في هذا التصنيف بعد' : 'لم أجد تطبيقًا باسم «$query»',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          if (inCategory && query.isNotEmpty) ...[
            const SizedBox(height: 6),
            TextButton(onPressed: onShowAll, child: const Text('ابحث في كل التصنيفات')),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final TextEditingController search;
  final ValueChanged<String> onChanged;
  const _Header({required this.search, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      decoration: const BoxDecoration(
        gradient: B.barGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      padding: EdgeInsets.fromLTRB(18, top + 16, 18, 18),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: const [BoxShadow(color: Color(0x2E000000), blurRadius: 12, offset: Offset(0, 4))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Image.asset('assets/img/store.png', width: 44, height: 44),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'واحة ستور',
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.2),
                    ),
                    Text('تطبيقات وألعاب واحة ستوديو', style: TextStyle(color: Color(0xEBFFFFFF), fontSize: 13)),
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
          const SizedBox(height: 16),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: search,
            builder: (context, v, _) => TextField(
              controller: search,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontSize: 15, color: B.ink),
              decoration: InputDecoration(
                hintText: 'ابحث عن تطبيق أو لعبة',
                hintStyle: const TextStyle(color: B.muted, fontSize: 15),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
                prefixIcon: const Icon(Icons.search_rounded, color: B.muted),
                suffixIcon: v.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, color: B.muted),
                        tooltip: 'مسح البحث',
                        onPressed: () {
                          search.clear();
                          onChanged('');
                        },
                      ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  final AppEntry app;

  /// أيقونة تتحرك إلى صفحة التطبيق. تُطفأ في تبويب التحديثات حتى لا تتكرر.
  final bool hero;
  const AppCard(this.app, {super.key, this.hero = true});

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
                hero ? Hero(tag: 'icon-${app.id}', child: AppIcon(app)) : AppIcon(app),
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
