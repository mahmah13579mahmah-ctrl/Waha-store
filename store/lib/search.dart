import 'catalog.dart';

/// يوحّد الكتابة العربية حتى يجد البحث «الكذاب» و«الكذّاب» معًا.
String norm(String s) {
  var t = s.toLowerCase().replaceAll(RegExp('[\u064B-\u0652\u0640\u0670]'), '');
  t = t
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll(RegExp(r'[؟?!.,،«»"()\-]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (t.startsWith('ال') && t.length > 3) t = t.substring(2);
  return t;
}

bool appMatches(AppEntry a, String query) {
  final q = norm(query);
  if (q.isEmpty) return true;
  final hay = norm('${a.name} ${a.tagline} ${a.category} ${a.description}');
  final words = hay.split(' ').map((w) => w.startsWith('ال') && w.length > 3 ? w.substring(2) : w).join(' ');
  return q.split(' ').every((w) => hay.contains(w) || words.contains(w));
}
