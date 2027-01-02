/// Small Arabic text helpers.

const _digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// 123 -> ١٢٣
String ar(int n) => n.toString().split('').map((c) => _digits[int.parse(c)]).join();

final _letter = RegExp(r'[\u0621-\u064A\u0671-\u06D3\u06FA-\u06FC]');

/// True when a space-separated token holds at least one Arabic letter
/// (pause marks and the rub' sign are separate tokens in the Uthmani text).
bool isWord(String token) => _letter.hasMatch(token);

/// Number of real words in an ayah.
int wordCount(String ayah) => ayah.split(' ').where(isWord).length;

/// The first [n] words of an ayah, keeping any marks that sit between them.
String firstWords(String ayah, int n) {
  final out = <String>[];
  var seen = 0;
  for (final t in ayah.split(' ')) {
    if (t.isEmpty) continue;
    if (isWord(t)) {
      if (seen == n) break;
      seen++;
    } else if (seen == 0) {
      continue; // drop a leading ۞ or mark
    }
    out.add(t);
  }
  return out.join(' ');
}

/// Arabic count of stars for the kids' screen.
String starsLabel(int n) {
  if (n == 0) return 'ابدأ لتجمع أول نجمة';
  if (n == 1) return 'لديك نجمة واحدة';
  if (n == 2) return 'لديك نجمتان';
  if (n <= 10) return 'لديك ${ar(n)} نجوم';
  return 'لديك ${ar(n)} نجمة';
}

/// "٣ آيات" style counting for ayat.
String ayatLabel(int n) {
  if (n == 1) return 'آية واحدة';
  if (n == 2) return 'آيتان';
  if (n <= 10) return '${ar(n)} آيات';
  return '${ar(n)} آية';
}
