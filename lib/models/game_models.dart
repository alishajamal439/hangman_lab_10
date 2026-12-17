import 'dart:math';

enum GameMode { word, number }

enum Difficulty { easy, medium, hard }

class PuzzleItem {
  final String answer;
  final String clue;

  const PuzzleItem({required this.answer, required this.clue});
}

class TopicPack {
  final String id;
  final String title;
  final String subtitle;
  final GameMode mode;
  final Difficulty difficulty;
  final String difficultyLabel;
  final String iconEmoji;
  final List<PuzzleItem> puzzles;

  const TopicPack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.mode,
    required this.difficulty,
    required this.difficultyLabel,
    required this.iconEmoji,
    required this.puzzles,
  });

  int get totalCount => puzzles.length;
  String get countLabel =>
      mode == GameMode.number ? '$totalCount Levels' : '$totalCount Words';
}

class GameStats {
  static final Random _random = Random();

  static int score = 0;
  static int streak = 0;
  static int bestStreak = 0;
  static int bestScore = 0;
  static int xp = 0;
  static int level = 1;
  static String? _lastAnswer;

  static final Map<String, Set<String>> _solvedByPack = {};

  static double get levelProgress => (xp % 300) / 300.0;

  static int solvedCountFor(TopicPack pack) {
    return _solvedByPack[pack.id]?.length ?? 0;
  }

  static String completedLabelFor(TopicPack pack) {
    return 'Completed: ${solvedCountFor(pack)}/${pack.totalCount}';
  }

  static int totalWordPuzzles() {
    return allTopicPacks
        .where((p) => p.mode == GameMode.word)
        .fold(0, (sum, p) => sum + p.totalCount);
  }

  static int totalNumberPuzzles() {
    return allTopicPacks
        .where((p) => p.mode == GameMode.number)
        .fold(0, (sum, p) => sum + p.totalCount);
  }

  static PuzzleItem nextPuzzle(TopicPack pack) {
    final solved = _solvedByPack[pack.id] ?? {};
    final unsolved = pack.puzzles
        .where((p) => !solved.contains(p.answer.toUpperCase()))
        .toList();

    final pool = unsolved.isNotEmpty ? unsolved : pack.puzzles;
    if (pool.length == 1) {
      _lastAnswer = pool.first.answer;
      return pool.first;
    }

    final candidates = pool.where((p) => p.answer != _lastAnswer).toList();
    final finalPool = candidates.isNotEmpty ? candidates : pool;
    final picked = finalPool[_random.nextInt(finalPool.length)];
    _lastAnswer = picked.answer;
    return picked;
  }

  static int recordWin({
    required TopicPack pack,
    required String answer,
    required int wrongUsed,
    required int maxWrong,
  }) {
    _solvedByPack.putIfAbsent(pack.id, () => <String>{}).add(answer.toUpperCase());

    streak += 1;
    if (streak > bestStreak) {
      bestStreak = streak;
    }

    final livesBonus = (maxWrong - wrongUsed) * 25;
    final streakBonus = streak * 20;
    final gained = 100 + livesBonus + streakBonus;

    score += gained;
    xp += gained;
    level = (xp ~/ 300) + 1;

    if (score > bestScore) {
      bestScore = score;
    }
    return gained;
  }

  static void recordLoss() {
    streak = 0;
  }
}

const List<TopicPack> allTopicPacks = [
  TopicPack(
    id: 'animals',
    title: 'Animals',
    subtitle: 'Mammals, birds, and sea creatures',
    mode: GameMode.word,
    difficulty: Difficulty.easy,
    difficultyLabel: 'Easy',
    iconEmoji: '🐶',
    puzzles: [
      PuzzleItem(answer: 'DOLPHIN', clue: 'Intelligent ocean mammal using echolocation'),
      PuzzleItem(answer: 'CHEETAH', clue: 'Fastest land animal on Earth'),
      PuzzleItem(answer: 'PENGUIN', clue: 'Flightless bird from the Southern Hemisphere'),
      PuzzleItem(answer: 'ELEPHANT', clue: 'Largest living land mammal with a trunk'),
      PuzzleItem(answer: 'GIRAFFE', clue: 'Tallest land animal with a long neck'),
      PuzzleItem(answer: 'KANGAROO', clue: 'Australian marsupial that hops in leaps'),
      PuzzleItem(answer: 'OCTOPUS', clue: 'Eight-armed marine creature with three hearts'),
      PuzzleItem(answer: 'FALCON', clue: 'Swift bird of prey known for diving speed'),
      PuzzleItem(answer: 'PANDA', clue: 'Black-and-white bear that eats bamboo'),
      PuzzleItem(answer: 'LEOPARD', clue: 'Spotted big cat skilled at climbing trees'),
      PuzzleItem(answer: 'WHALE', clue: 'Giant marine mammal that sings underwater'),
      PuzzleItem(answer: 'CAMEL', clue: 'Desert animal adapted to long journeys with little water'),
    ],
  ),
  TopicPack(
    id: 'tech',
    title: 'Tech & Coding',
    subtitle: 'Words about Programming & IT',
    mode: GameMode.word,
    difficulty: Difficulty.medium,
    difficultyLabel: 'Medium',
    iconEmoji: '💻',
    puzzles: [
      PuzzleItem(answer: 'FLUTTER', clue: 'Cross-platform mobile UI framework by Google'),
      PuzzleItem(answer: 'PYTHON', clue: 'Popular snake-named programming language'),
      PuzzleItem(answer: 'WIDGET', clue: 'Core UI building block in Flutter'),
      PuzzleItem(answer: 'COMPILER', clue: 'Translates source code into machine code'),
      PuzzleItem(answer: 'DATABASE', clue: 'Organized collection of structured data'),
      PuzzleItem(answer: 'ALGORITHM', clue: 'Step-by-step procedure for solving a problem'),
      PuzzleItem(answer: 'VARIABLE', clue: 'Named storage location holding a value in code'),
      PuzzleItem(answer: 'FIREWALL', clue: 'Network security system monitoring traffic'),
      PuzzleItem(answer: 'BROWSER', clue: 'Software used to view websites like Chrome'),
      PuzzleItem(answer: 'KERNEL', clue: 'Core component of an operating system'),
      PuzzleItem(answer: 'ROUTER', clue: 'Device that forwards data packets across networks'),
      PuzzleItem(answer: 'SYNTAX', clue: 'Set of rules defining valid code structure'),
    ],
  ),
  TopicPack(
    id: 'math',
    title: 'Math & Logic',
    subtitle: 'Math range 100 - 999 with logic clues',
    mode: GameMode.number,
    difficulty: Difficulty.medium,
    difficultyLabel: 'Numbers',
    iconEmoji: '🔢',
    puzzles: [
      PuzzleItem(answer: '357', clue: '3-Digit Odd Number between 300 and 400 • Sum of digits = 15'),
      PuzzleItem(answer: '482', clue: '3-Digit Even Number • First digit is half of second digit'),
      PuzzleItem(answer: '719', clue: '3-Digit Prime Number • Starts with 7, ends with 9'),
      PuzzleItem(answer: '256', clue: '3-Digit Power of 2 • Equal to 2 raised to 8'),
      PuzzleItem(answer: '144', clue: 'Square of 12 • 12 x 12'),
      PuzzleItem(answer: '625', clue: 'Square of 25 • Ends with 25'),
      PuzzleItem(answer: '512', clue: '2 raised to the power of 9 • 2^9'),
      PuzzleItem(answer: '900', clue: 'Square of 30 • Largest 3-digit exact square'),
      PuzzleItem(answer: '125', clue: 'Cube of 5 • 5 x 5 x 5'),
      PuzzleItem(answer: '216', clue: 'Cube of 6 • 6 x 6 x 6'),
      PuzzleItem(answer: '343', clue: 'Cube of 7 • 7 x 7 x 7'),
      PuzzleItem(answer: '729', clue: 'Cube of 9 and square of 27'),
    ],
  ),
  TopicPack(
    id: 'movies',
    title: 'Movies & GK',
    subtitle: 'World nations, cinema & general trivia',
    mode: GameMode.word,
    difficulty: Difficulty.hard,
    difficultyLabel: 'Hard',
    iconEmoji: '🎬',
    puzzles: [
      PuzzleItem(answer: 'INCEPTION', clue: 'Sci-fi dream heist movie directed by Christopher Nolan'),
      PuzzleItem(answer: 'PAKISTAN', clue: 'Home to K2 and the Indus River'),
      PuzzleItem(answer: 'AVATAR', clue: 'Highest-grossing sci-fi film set on Pandora'),
      PuzzleItem(answer: 'SATURN', clue: 'Gas giant famous for its bright ring system'),
      PuzzleItem(answer: 'GLADIATOR', clue: 'Roman arena epic starring Maximus'),
      PuzzleItem(answer: 'EVEREST', clue: 'Highest mountain peak above sea level'),
      PuzzleItem(answer: 'SAHARA', clue: 'Largest hot desert in the world'),
      PuzzleItem(answer: 'TITANIC', clue: 'Famous 1912 ship and 1997 romance film'),
      PuzzleItem(answer: 'ATLANTIC', clue: 'Second-largest ocean separating Americas from Europe'),
      PuzzleItem(answer: 'JUPITER', clue: 'Largest planet in our solar system'),
      PuzzleItem(answer: 'AMAZON', clue: 'South American river basin with vast rainforest'),
      PuzzleItem(answer: 'OSCAR', clue: 'Prestigious Academy Award statuette in cinema'),
    ],
  ),
];