import 'package:flutter_test/flutter_test.dart';
import 'package:lingua_play/core/repository/gutenberg_catalog.dart';

void main() {
  test('parses quoted, multi-line CSV rows and skips non-text', () {
    const csv =
        'Text#,Type,Issued,Title,Language,Authors,Subjects,LoCC,Bookshelves\n'
        '1342,Text,1998-06-01,"Pride and Prejudice\nA novel",en,"Austen, Jane, 1775-1817","Courtship -- Fiction",PR,"Category: Novels; Category: Romance"\n'
        '99,Sound,2000-01-01,Audio,en,"Someone, A.",,,\n'
        '5,Text,1975-12-01,"Say ""hi""",en; fr,,"Business",HF,"Category: Business/Management"\n';
    final books = parseCatalog(csv);
    expect(books.length, 2);
    expect(books.first.title, 'Pride and Prejudice');
    expect(books.first.author, 'Jane Austen');
    expect(books.first.tags, contains('category: novels'));
    expect(books.last.title, 'Say "hi"');
    expect(books.last.langs, ['en', 'fr']);
    expect(books.last.author, isNull);
    expect(
        books.last.textUrl, 'https://www.gutenberg.org/cache/epub/5/pg5.txt');
  });

  test('prettyAuthor drops years and roles', () {
    expect(prettyAuthor('Smiles, Samuel, 1812-1904'), 'Samuel Smiles');
    expect(prettyAuthor('Denslow, W. W. [Illustrator]; X'), 'W. W. Denslow');
    expect(prettyAuthor(''), isNull);
  });
}
