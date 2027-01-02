import 'package:flutter/material.dart';

import '../brand.dart';
import '../flows.dart';
import '../widgets.dart';
import 'home.dart';

class UpdatesTab extends StatelessWidget {
  const UpdatesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final ups = store.updates;
    final top = MediaQuery.paddingOf(context).top;
    return RefreshIndicator(
      color: B.brand,
      onRefresh: store.refresh,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, top + 20, 16, 24),
        children: [
          const Text('التحديثات', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          if (store.storeUpdateAvailable) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: B.sand, borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset('assets/img/store.png', width: 52, height: 52),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'إصدار جديد من واحة ستور (${store.catalog!.store.versionName})',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                  ),
                  if (store.jobs['waha-store'] == null)
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: B.brand, minimumSize: const Size(0, 44)),
                      onPressed: () => startStoreUpdate(context),
                      child: const Text('تحديث', style: TextStyle(fontWeight: FontWeight.w800)),
                    )
                  else
                    const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3)),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (ups.isEmpty && !store.storeUpdateAvailable)
            Padding(
              padding: const EdgeInsets.only(top: 30),
              child: Column(
                children: [
                  Image.asset('assets/img/nour.png', height: 150),
                  const SizedBox(height: 12),
                  const Text('كل تطبيقاتك محدّثة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text('اسحب للأسفل لتتحقق من جديد', style: TextStyle(color: B.muted, fontSize: 14)),
                ],
              ),
            ),
          for (final a in ups) ...[AppCard(a, hero: false), const SizedBox(height: 14)],
        ],
      ),
    );
  }
}
