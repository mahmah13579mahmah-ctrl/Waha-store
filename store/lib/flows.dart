import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'brand.dart';
import 'catalog.dart';
import 'native.dart';
import 'screens/permission.dart';
import 'widgets.dart';

/// تثبيت أو تحديث تطبيق: سؤال الوالدين، ثم إذن التثبيت، ثم التنزيل.
Future<void> startInstall(BuildContext context, AppEntry app) async {
  final store = StoreScope.of(context);
  if (store.parentGate && !await askParent(context)) return;
  if (!context.mounted) return;
  if (!await ensureInstallPermission(context)) return;
  await store.installApp(app);
}

Future<void> startStoreUpdate(BuildContext context) async {
  final store = StoreScope.of(context);
  if (store.parentGate && !await askParent(context)) return;
  if (!context.mounted) return;
  if (!await ensureInstallPermission(context)) return;
  await store.installStoreUpdate();
}

Future<bool> ensureInstallPermission(BuildContext context) async {
  if (await Native.canInstall()) return true;
  if (!context.mounted) return false;
  final ok = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const PermissionScreen()));
  return ok ?? false;
}

Future<void> openApp(BuildContext context, AppEntry app) async {
  final ok = await Native.openApp(app.package);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذّر فتح ${app.name}')));
  }
}

/// سؤال حسابي بسيط يجيب عنه الوالد، حتى لا يثبّت الطفل شيئًا وحده.
Future<bool> askParent(BuildContext context) async {
  final r = Random();
  final a = 3 + r.nextInt(7), b = 4 + r.nextInt(6);
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => _ParentGate(a: a, b: b),
  );
  return ok ?? false;
}

class _ParentGate extends StatefulWidget {
  final int a, b;
  const _ParentGate({required this.a, required this.b});

  @override
  State<_ParentGate> createState() => _ParentGateState();
}

class _ParentGateState extends State<_ParentGate> {
  final _ctl = TextEditingController();
  bool _wrong = false;

  int? _parse(String s) {
    const east = '٠١٢٣٤٥٦٧٨٩';
    final w = s.trim().split('').map((c) {
      final i = east.indexOf(c);
      return i >= 0 ? '$i' : c;
    }).join();
    return int.tryParse(w);
  }

  void _check() {
    if (_parse(_ctl.text) == widget.a * widget.b) {
      Navigator.pop(context, true);
    } else {
      setState(() => _wrong = true);
      _ctl.clear();
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Row(
        children: [
          Icon(Icons.lock_rounded, color: B.brand),
          SizedBox(width: 8),
          Text('سؤال للوالدين', style: TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'كم ناتج ${ar(widget.a)} × ${ar(widget.b)}؟',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctl,
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            decoration: InputDecoration(
              filled: true,
              fillColor: B.cream,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              errorText: _wrong ? 'الإجابة غير صحيحة' : null,
            ),
            onSubmitted: (_) => _check(),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
        FilledButton(onPressed: _check, child: const Text('تأكيد')),
      ],
    );
  }
}

/// ركن الوالدين: تشغيل أو إيقاف السؤال قبل التثبيت.
Future<void> openParentsCorner(BuildContext context) async {
  if (!await askParent(context)) return;
  if (!context.mounted) return;
  await showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) {
      final store = StoreScope.of(ctx);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('ركن الوالدين', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: store.parentGate,
                onChanged: store.setParentGate,
                title: const Text('اسألني قبل أي تثبيت أو تحديث', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('يظهر سؤال حسابي بسيط، فلا يثبّت الطفل شيئًا وحده.'),
              ),
              const SizedBox(height: 4),
              const Text(
                'كل التطبيقات هنا من واحة ستوديو فقط، ويتأكد المتجر من بصمة كل ملف قبل تثبيته.',
                style: TextStyle(color: B.muted, fontSize: 13, height: 1.6),
              ),
            ],
          ),
        ),
      );
    },
  );
}
