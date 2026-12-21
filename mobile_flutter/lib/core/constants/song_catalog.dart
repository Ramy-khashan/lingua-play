import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/repository/models/song.dart';

/// Well-known songs with clear diction and clean lyrics, by language and
/// CEFR level. Lyrics and karaoke videos are looked up when one is opened.
const Map<String, List<SongRef>> songCatalog = {
  'en': [
    SongRef(artist: 'Pharrell Williams', title: 'Happy', level: 'A1'),
    SongRef(artist: 'The Beatles', title: 'Yellow Submarine', level: 'A1'),
    SongRef(artist: 'Bob Marley & The Wailers', title: 'Three Little Birds', level: 'A1'),
    SongRef(artist: 'Louis Armstrong', title: 'What a Wonderful World', level: 'A1'),
    SongRef(artist: 'Bill Withers', title: 'Lean on Me', level: 'A1'),
    SongRef(artist: 'Coldplay', title: 'Yellow', level: 'A2'),
    SongRef(artist: 'The Beatles', title: 'Let It Be', level: 'A2'),
    SongRef(artist: 'Ed Sheeran', title: 'Perfect', level: 'A2'),
    SongRef(artist: 'John Legend', title: 'All of Me', level: 'A2'),
    SongRef(artist: 'Bruno Mars', title: 'Just the Way You Are', level: 'A2'),
    SongRef(artist: 'Adele', title: 'Hello', level: 'B1'),
    SongRef(artist: 'Adele', title: 'Someone Like You', level: 'B1'),
    SongRef(artist: 'Coldplay', title: 'Viva la Vida', level: 'B1'),
    SongRef(artist: 'Queen', title: 'Don\'t Stop Me Now', level: 'B1'),
    SongRef(artist: 'Lewis Capaldi', title: 'Someone You Loved', level: 'B1'),
    SongRef(artist: 'Taylor Swift', title: 'Love Story', level: 'B1'),
    SongRef(artist: 'Queen', title: 'Bohemian Rhapsody', level: 'B2'),
    SongRef(artist: 'Billy Joel', title: 'Piano Man', level: 'B2'),
    SongRef(artist: 'Simon & Garfunkel', title: 'The Sound of Silence', level: 'B2'),
    SongRef(artist: 'Ed Sheeran', title: 'Castle on the Hill', level: 'B2'),
    SongRef(artist: 'Fleetwood Mac', title: 'Dreams', level: 'B2'),
    SongRef(artist: 'Bob Dylan', title: 'Like a Rolling Stone', level: 'C1'),
    SongRef(artist: 'Don McLean', title: 'American Pie', level: 'C1'),
    SongRef(artist: 'Leonard Cohen', title: 'Hallelujah', level: 'C1'),
    SongRef(artist: 'Simon & Garfunkel', title: 'The Boxer', level: 'C1'),
    SongRef(artist: 'Paul Simon', title: 'Graceland', level: 'C1'),
    SongRef(artist: 'Billy Joel', title: 'We Didn\'t Start the Fire', level: 'C2'),
    SongRef(artist: 'R.E.M.', title: 'It\'s the End of the World as We Know It (And I Feel Fine)', level: 'C2'),
    SongRef(artist: 'Bob Dylan', title: 'Subterranean Homesick Blues', level: 'C2'),
    SongRef(artist: 'Leonard Cohen', title: 'Suzanne', level: 'C2'),
    SongRef(artist: 'Don McLean', title: 'Vincent', level: 'C2'),
  ],
  'es': [
    SongRef(artist: 'Ritchie Valens', title: 'La Bamba', level: 'A1'),
    SongRef(artist: 'Juanes', title: 'La Camisa Negra', level: 'A1'),
    SongRef(artist: 'Enrique Iglesias', title: 'Bailando', level: 'A2'),
    SongRef(artist: 'Juanes', title: 'A Dios le Pido', level: 'A2'),
    SongRef(artist: 'Maná', title: 'Rayando el Sol', level: 'B1'),
    SongRef(artist: 'Jesse & Joy', title: '¡Corre!', level: 'B1'),
    SongRef(artist: 'Mecano', title: 'Hijo de la Luna', level: 'B2'),
    SongRef(artist: 'Julieta Venegas', title: 'Me Voy', level: 'B2'),
    SongRef(artist: 'Mercedes Sosa', title: 'Gracias a la Vida', level: 'C1'),
    SongRef(artist: 'Joan Manuel Serrat', title: 'Mediterráneo', level: 'C1'),
    SongRef(artist: 'Jorge Drexler', title: 'Todo Se Transforma', level: 'C2'),
    SongRef(artist: 'Calle 13', title: 'Latinoamérica', level: 'C2'),
  ],
  'de': [
    SongRef(artist: 'Andreas Bourani', title: 'Auf uns', level: 'A1'),
    SongRef(artist: 'Mark Forster', title: 'Chöre', level: 'A1'),
    SongRef(artist: 'Nena', title: '99 Luftballons', level: 'A2'),
    SongRef(artist: 'Tim Bendzko', title: 'Nur noch kurz die Welt retten', level: 'A2'),
    SongRef(artist: 'Peter Fox', title: 'Haus am See', level: 'B1'),
    SongRef(artist: 'Helene Fischer', title: 'Atemlos durch die Nacht', level: 'B1'),
    SongRef(artist: 'Silbermond', title: 'Symphonie', level: 'B2'),
    SongRef(artist: 'Herbert Grönemeyer', title: 'Mensch', level: 'B2'),
    SongRef(artist: 'Reinhard Mey', title: 'Über den Wolken', level: 'C1'),
    SongRef(artist: 'Element of Crime', title: 'Delmenhorst', level: 'C1'),
    SongRef(artist: 'Die Fantastischen Vier', title: 'MfG', level: 'C2'),
    SongRef(artist: 'Die Fantastischen Vier', title: 'Die da!?!', level: 'C2'),
  ],
  'fr': [
    SongRef(artist: 'Louane', title: 'Jour 1', level: 'A1'),
    SongRef(artist: 'Joe Dassin', title: 'Les Champs-Élysées', level: 'A1'),
    SongRef(artist: 'Indila', title: 'Dernière danse', level: 'A2'),
    SongRef(artist: 'Zaz', title: 'Je veux', level: 'A2'),
    SongRef(artist: 'Stromae', title: 'Papaoutai', level: 'B1'),
    SongRef(artist: 'Édith Piaf', title: 'La Vie en rose', level: 'B1'),
    SongRef(artist: 'Kendji Girac', title: 'Andalouse', level: 'B1'),
    SongRef(artist: 'Charles Aznavour', title: 'La Bohème', level: 'B2'),
    SongRef(artist: 'Francis Cabrel', title: 'Je l\'aime à mourir', level: 'B2'),
    SongRef(artist: 'Jacques Brel', title: 'Ne me quitte pas', level: 'C1'),
    SongRef(artist: 'Georges Brassens', title: 'Les copains d\'abord', level: 'C1'),
    SongRef(artist: 'Serge Gainsbourg', title: 'La Javanaise', level: 'C2'),
    SongRef(artist: 'MC Solaar', title: 'Caroline', level: 'C2'),
  ],
};

/// The catalogue for [lang]: [level] first, then the nearest levels
/// (easier before harder at the same distance).
List<SongRef> catalogFor(String lang, String level) {
  final target = cefrIndex(level);
  int rank(SongRef s) {
    final d = cefrIndex(s.level ?? level) - target;
    return d.abs() * 2 + (d > 0 ? 1 : 0);
  }

  final list = [...?songCatalog[lang]];
  final order = {for (var i = 0; i < list.length; i++) list[i]: i};
  // Stable: same rank keeps the catalogue order.
  list.sort((a, b) {
    final r = rank(a).compareTo(rank(b));
    return r != 0 ? r : order[a]!.compareTo(order[b]!);
  });
  return list;
}
