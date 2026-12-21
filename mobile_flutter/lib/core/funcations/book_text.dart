/// Words in [text] (anything between spaces).
int countWords(String text) => RegExp(r'\S+').allMatches(text).length;

final _chapterWords = RegExp(
    r'^(chapter|book|part|volume|act|scene|prologue|epilogue|preface|'
    r'introduction|contents|kapitel|teil|chapitre|livre|partie|cap[íi]tulo|'
    r'libro|parte)\b',
    caseSensitive: false);

/// Whether a paragraph looks like a heading ("CHAPTER IV", "Part Two",
/// "I.") rather than running text: short, no sentence ending, and either
/// a chapter word, a roman/arabic number, or all capitals.
bool isHeading(String p) {
  final t = p.trim();
  if (t.isEmpty || t.length > 70) return false;
  if (RegExp(r'[,;:!?"”’]$').hasMatch(t)) return false;
  if (_chapterWords.hasMatch(t)) return true;
  if (RegExp(r'^[IVXLC]+\.?$|^\d+\.?$').hasMatch(t)) return true;
  final letters = t.replaceAll(RegExp(r'[^A-Za-zÀ-ÿ]'), '');
  return letters.length >= 3 &&
      letters == letters.toUpperCase() &&
      !RegExp(r'[.!?]["”’]?$').hasMatch(t);
}
