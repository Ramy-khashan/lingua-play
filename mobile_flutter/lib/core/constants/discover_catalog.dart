import 'package:flutter/widgets.dart';

import 'package:lingua_play/core/constants/app_icons.dart';

/// A ready-made shelf of videos: several YouTube searches, merged.
class DiscoverCategory {
  const DiscoverCategory(this.id, this.icon, this.queries);
  final String id;
  final IconData icon;
  final List<String> queries;

  /// Translation key of the shelf's name.
  String get labelKey => 'discover_cat_$id';
}

/// "For your level": what to watch at each CEFR level, per language.
const levelQueries = <String, Map<String, List<String>>>{
  'en': {
    'A1': [
      'English listening practice for absolute beginners A1',
      'very slow easy English conversation beginners',
      'learn English with simple stories level 1',
      'English vocabulary for beginners with pictures',
    ],
    'A2': [
      'A2 English listening practice',
      'easy English daily life conversation slow',
      'learn English through story level 2 graded reader',
      'Easy English street interviews',
    ],
    'B1': [
      'B1 intermediate English listening practice',
      'BBC Learning English 6 Minute English',
      'intermediate English podcast for learners',
      'learn English with TV series scenes explained',
    ],
    'B2': [
      'B2 upper intermediate English listening',
      'TED-Ed lesson',
      'English vlog native speaker daily life',
      'BBC Learning English The English We Speak',
    ],
    'C1': [
      'TED talk',
      'long form interview podcast English',
      'documentary full English',
      'Vox explained',
    ],
    'C2': [
      'university lecture full',
      'Oxford Union debate',
      'BBC documentary',
      'The Economist explains',
    ],
  },
  'es': {
    'A1': ['Spanish comprehensible input absolute beginner'],
    'A2': ['Spanish comprehensible input beginner A2'],
    'B1': ['español intermedio escucha B1'],
    'B2': ['español avanzado podcast B2'],
    'C1': ['documental en español'],
    'C2': ['conferencia universidad español'],
  },
  'de': {
    'A1': ['Deutsch lernen A1 Hörverstehen'],
    'A2': ['Deutsch lernen A2 Dialoge'],
    'B1': ['Easy German B1'],
    'B2': ['Deutsch B2 Hörverstehen Nachrichten'],
    'C1': ['Dokumentation Deutsch'],
    'C2': ['Vorlesung Universität Deutsch'],
  },
  'fr': {
    'A1': [
      'français facile débutant A1 compréhension orale',
      'learn French absolute beginner slow'
    ],
    'A2': ['français facile A2 dialogue', 'Easy French street interviews'],
    'B1': ['InnerFrench', 'français authentique podcast B1'],
    'B2': ['français B2 compréhension orale', 'Hugo Décrypte'],
    'C1': ['documentaire en français', 'Arte reportage'],
    'C2': ['conférence en français', 'France Culture'],
  },
};

/// Topic shelves per language being learned.
const discoverShelves = <String, List<DiscoverCategory>>{
  'en': [
    DiscoverCategory('beginners', AppIcons.baby, [
      'easy English listening practice for beginners',
      'English conversation for beginners slow'
    ]),
    DiscoverCategory('conversations', AppIcons.chatsCircle, [
      'daily English conversation practice',
      'English conversation at the restaurant shop hotel',
      'real English conversations with native speakers'
    ]),
    DiscoverCategory('six_minute', AppIcons.timer, [
      'BBC Learning English 6 Minute English',
      'BBC Learning English News Review'
    ]),
    DiscoverCategory('movies', AppIcons.filmSlate, [
      'learn English with movies scene',
      'learn English with Friends TV series',
      'movie scene English subtitles'
    ]),
    DiscoverCategory('podcasts', AppIcons.headphones, [
      'English learning podcast',
      'podcast episode English conversation',
      'Luke\'s English Podcast'
    ]),
    DiscoverCategory('interviews', AppIcons.microphoneStage, [
      'celebrity interview English',
      'job interview English example answers',
      'street interview English'
    ]),
    DiscoverCategory('documentary', AppIcons.globe, [
      'documentary English',
      'nature documentary narrated',
      'history documentary English'
    ]),
    DiscoverCategory(
        'ted', AppIcons.microphoneStage, ['TED talk', 'TEDx talk']),
    DiscoverCategory(
        'ted_ed', AppIcons.graduationCap, ['TED-Ed lesson', 'TED-Ed riddle']),
    DiscoverCategory('business', AppIcons.briefcase, [
      'Business English conversation meetings',
      'Business English phrases presentation negotiation',
      'Harvard Business Review video'
    ]),
    DiscoverCategory('startups', AppIcons.rocket, [
      'Y Combinator startup school advice',
      'founder interview startup story',
      'how to start a business explained'
    ]),
    DiscoverCategory('tech', AppIcons.cpu,
        ['technology explained', 'AI explained simply', 'tech review English']),
    DiscoverCategory('science', AppIcons.flask,
        ['Kurzgesagt In a Nutshell', 'science explained', 'SciShow']),
    DiscoverCategory('sports', AppIcons.soccerBall, [
      'football analysis explained',
      'sports documentary English',
      'athlete interview'
    ]),
    DiscoverCategory('travel', AppIcons.airplaneTilt, [
      'travel vlog English',
      'English for travel airport hotel',
      'travel guide city'
    ]),
    DiscoverCategory('cooking', AppIcons.cookingPot, [
      'cooking recipe English',
      'easy recipe step by step',
      'chef cooking show'
    ]),
    DiscoverCategory('history', AppIcons.bank, [
      'history explained',
      'history of the world animated',
      'ancient history documentary'
    ]),
    DiscoverCategory('motivation', AppIcons.fire, [
      'motivational speech English subtitles',
      'commencement speech',
      'self improvement talk'
    ]),
    DiscoverCategory('kids', AppIcons.puzzlePiece, [
      'English stories for kids',
      'Peppa Pig English episodes',
      'kids songs English learning'
    ]),
    DiscoverCategory('songs', AppIcons.musicNotes, [
      'learn English with songs lyrics',
      'song lyrics explained English',
      'acoustic song lyrics'
    ]),
    DiscoverCategory('news', AppIcons.newspaper,
        ['BBC News explained', 'news in slow English', 'CNN 10']),
    DiscoverCategory('comedy', AppIcons.smiley, [
      'clean stand up comedy',
      'funny sketch English',
      'sitcom funniest scenes'
    ]),
    DiscoverCategory('stories', AppIcons.bookOpenText, [
      'English stories for learning English with subtitles',
      'short story English audiobook',
      'bedtime story English'
    ]),
    DiscoverCategory('pronunciation', AppIcons.ear, [
      "Rachel's English pronunciation",
      'British vs American pronunciation',
      'English pronunciation practice minimal pairs'
    ]),
    DiscoverCategory('grammar', AppIcons.treeStructure, [
      'English grammar lesson',
      'English tenses explained',
      'common grammar mistakes English'
    ]),
    DiscoverCategory('exams', AppIcons.certificate, [
      'IELTS speaking test band 9 example',
      'IELTS listening practice test',
      'TOEFL lecture practice'
    ]),
  ],
  'es': [
    DiscoverCategory('beginners', AppIcons.baby, [
      'Spanish comprehensible input beginner',
      'Dreaming Spanish superbeginner'
    ]),
    DiscoverCategory('conversations', AppIcons.chatsCircle,
        ['conversación en español fácil', 'Easy Spanish street interviews']),
    DiscoverCategory('podcasts', AppIcons.headphones,
        ['podcast en español para aprender', 'Españolistos podcast']),
    DiscoverCategory('movies', AppIcons.filmSlate,
        ['aprender español con películas', 'escena de película en español']),
    DiscoverCategory('business', AppIcons.briefcase,
        ['español para los negocios', 'emprendimiento consejos español']),
    DiscoverCategory('documentary', AppIcons.globe,
        ['documental en español', 'historia documental español']),
    DiscoverCategory(
        'songs', AppIcons.musicNotes, ['canciones en español con letra']),
    DiscoverCategory('stories', AppIcons.bookOpenText,
        ['cuentos en español para aprender', 'audiolibro español corto']),
    DiscoverCategory(
        'news', AppIcons.newspaper, ['noticias en español lento', 'BBC Mundo']),
    DiscoverCategory(
        'grammar', AppIcons.treeStructure, ['gramática española explicada']),
  ],
  'de': [
    DiscoverCategory('beginners', AppIcons.baby,
        ['Easy German', 'Deutsch lernen A1 langsam']),
    DiscoverCategory('conversations', AppIcons.chatsCircle,
        ['Deutsch lernen Dialoge A1 A2', 'Alltagsdeutsch Gespräch']),
    DiscoverCategory('podcasts', AppIcons.headphones,
        ['Deutsch Podcast für Lernende', 'Easy German Podcast']),
    DiscoverCategory('movies', AppIcons.filmSlate,
        ['Deutsch lernen mit Filmen', 'Nicos Weg']),
    DiscoverCategory('business', AppIcons.briefcase,
        ['Business Deutsch', 'Deutsch im Beruf']),
    DiscoverCategory(
        'documentary', AppIcons.globe, ['Dokumentation Deutsch', 'Terra X']),
    DiscoverCategory(
        'science', AppIcons.flask, ['Kurzgesagt Deutsch', 'MaiLab']),
    DiscoverCategory('news', AppIcons.newspaper,
        ['Langsam gesprochene Nachrichten DW', 'Tagesschau in 100 Sekunden']),
    DiscoverCategory(
        'grammar', AppIcons.treeStructure, ['deutsche Grammatik erklärt']),
  ],
  'fr': [
    DiscoverCategory('beginners', AppIcons.baby,
        ['français facile pour débutants', 'Easy French']),
    DiscoverCategory('conversations', AppIcons.chatsCircle,
        ['conversation en français facile', 'dialogue français quotidien']),
    DiscoverCategory('podcasts', AppIcons.headphones,
        ['InnerFrench podcast', 'podcast français pour apprendre']),
    DiscoverCategory('movies', AppIcons.filmSlate,
        ['apprendre le français avec des films', 'scène de film français']),
    DiscoverCategory('business', AppIcons.briefcase,
        ['français des affaires', 'entrepreneuriat conseils français']),
    DiscoverCategory('documentary', AppIcons.globe,
        ['documentaire en français', 'Arte documentaire']),
    DiscoverCategory('science', AppIcons.flask,
        ['Dirtybiology', 'science vulgarisation français']),
    DiscoverCategory('history', AppIcons.bank,
        ['Nota Bene histoire', 'histoire de France expliquée']),
    DiscoverCategory('songs', AppIcons.musicNotes, [
      'chanson française paroles',
      'apprendre le français avec des chansons'
    ]),
    DiscoverCategory('stories', AppIcons.bookOpenText,
        ['histoire en français facile', 'livre audio français court']),
    DiscoverCategory('news', AppIcons.newspaper,
        ['journal en français facile RFI', 'TV5Monde apprendre']),
    DiscoverCategory(
        'grammar', AppIcons.treeStructure, ['grammaire française expliquée']),
  ],
};
