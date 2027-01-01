import 'package:flutter/material.dart';

import 'brand.dart';
import 'catalog.dart';
import 'flows.dart';
import 'store.dart';

/// يوصل نموذج المتجر إلى كل الشاشات.
class StoreScope extends InheritedNotifier<StoreModel> {
  const StoreScope({super.key, required StoreModel model, required super.child}) : super(notifier: model);

  static StoreModel of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}

/// صورة من GitHub، وتُعرض النسخة المدمجة في التطبيق أولًا إن وُجدت (تعمل بلا إنترنت).
class NetImg extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  const NetImg(this.url, {super.key, this.width, this.height, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final name = url.split('/').last.split('?').first;
    Widget placeholder(BuildContext c, Object e, StackTrace? s) => Container(
      width: width,
      height: height,
      color: B.soft,
      child: const Icon(Icons.apps_rounded, color: B.brand),
    );
    return Image.asset(
      'assets/remote/$name',
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (c, e, s) => url.startsWith('http')
          ? Image.network(url, width: width, height: height, fit: fit, errorBuilder: placeholder)
          : placeholder(c, e, s),
    );
  }
}

class AppIcon extends StatelessWidget {
  final AppEntry app;
  final double size;
  const AppIcon(this.app, {super.key, this.size = 68});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.26),
    child: NetImg(app.icon, width: size, height: size),
  );
}

/// زر التطبيق: تثبيت، تحديث، فتح، أو شريط التنزيل.
class AppAction extends StatelessWidget {
  final AppEntry app;
  final bool big;
  const AppAction(this.app, {super.key, this.big = false});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final job = store.jobs[app.id];
    if (job != null) return _JobView(app: app, job: job, big: big);
    switch (store.statusOf(app)) {
      case AppStatus.notInstalled:
        return _Btn('تثبيت', big: big, onTap: () => startInstall(context, app));
      case AppStatus.updateAvailable:
        return _Btn('تحديث', big: big, color: B.sun, textColor: B.ink, onTap: () => startInstall(context, app));
      case AppStatus.installed:
        return _Btn('فتح', big: big, soft: true, onTap: () => openApp(context, app));
      case AppStatus.unsupported:
        return _Tag('غير متاح لجوالك', big: big);
      case AppStatus.comingSoon:
        return _Tag('قريبًا', big: big);
    }
  }
}

class _Btn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool big;
  final bool soft;
  final Color color;
  final Color textColor;
  const _Btn(
    this.label, {
    required this.onTap,
    this.big = false,
    this.soft = false,
    this.color = B.brand,
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    final bg = soft ? B.soft : color;
    final fg = soft ? B.brandDark : textColor;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(big ? 18 : 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(big ? 18 : 14),
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: big ? 56 : 44, minWidth: big ? double.infinity : 0),
          padding: EdgeInsets.symmetric(horizontal: big ? 24 : 18),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: big ? 19 : 15),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final bool big;
  const _Tag(this.label, {this.big = false});

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: big ? 56 : 44, minWidth: big ? double.infinity : 0),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    alignment: Alignment.center,
    decoration: BoxDecoration(color: B.line, borderRadius: BorderRadius.circular(14)),
    child: Text(
      label,
      style: const TextStyle(color: B.muted, fontWeight: FontWeight.w700, fontSize: 14),
    ),
  );
}

class _JobView extends StatelessWidget {
  final AppEntry app;
  final Job job;
  final bool big;
  const _JobView({required this.app, required this.job, required this.big});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    if (job.phase == JobPhase.failed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (big) Text(job.error ?? '', style: const TextStyle(color: B.coral, fontSize: 14)),
          if (big) const SizedBox(height: 8),
          _Btn(
            'أعد المحاولة',
            big: big,
            color: B.coral,
            onTap: () {
              store.clearError(app.id);
              startInstall(context, app);
            },
          ),
        ],
      );
    }
    final label = switch (job.phase) {
      JobPhase.downloading => 'جارٍ التنزيل…',
      JobPhase.verifying => 'أتأكد من سلامة الملف…',
      _ => 'يفتح المثبّت…',
    };
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: job.phase == JobPhase.downloading && job.total > 0 ? job.progress : null,
        minHeight: big ? 10 : 6,
        backgroundColor: B.soft,
        color: B.brand,
      ),
    );
    if (!big) return SizedBox(width: 88, child: bar);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
            if (job.phase == JobPhase.downloading)
              Text(
                '${mb(job.received).replaceAll(' م.ب', '')} من ${mb(job.total)}',
                style: const TextStyle(color: B.muted, fontSize: 13),
              ),
          ],
        ),
        const SizedBox(height: 8),
        bar,
      ],
    );
  }
}
