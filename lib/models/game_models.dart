import 'dart:math';

enum GameMode { word, number }

enum Difficulty { easy, medium, hard }

class PuzzleItem {
  final String answer;
  final String clue;
  final Difficulty tier;

  const PuzzleItem({
    required this.answer,
    required this.clue,
    required this.tier,
  });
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

  static int hintsForDifficulty(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.easy:
        return 2;
      case Difficulty.medium:
        return 1;
      case Difficulty.hard:
        return 0;
    }
  }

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

  static PuzzleItem nextPuzzle(TopicPack pack, Difficulty difficulty) {
    final solved = _solvedByPack[pack.id] ?? {};

    final matchingTier = pack.puzzles.where((p) => p.tier == difficulty).toList();
    final sourceList = matchingTier.isNotEmpty ? matchingTier : pack.puzzles;

    final unsolved = sourceList
        .where((p) => !solved.contains(p.answer.toUpperCase()))
        .toList();

    final pool = unsolved.isNotEmpty ? unsolved : sourceList;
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
    required Difficulty difficulty,
    required String answer,
    required int wrongUsed,
    required int maxWrong,
  }) {
    _solvedByPack.putIfAbsent(pack.id, () => <String>{}).add(answer.toUpperCase());

    streak += 1;
    if (streak > bestStreak) {
      bestStreak = streak;
    }

    final diffMultiplier = difficulty == Difficulty.hard
        ? 1.5
        : (difficulty == Difficulty.medium ? 1.2 : 1.0);
    final livesBonus = (maxWrong - wrongUsed) * 25;
    final streakBonus = streak * 20;
    final gained = ((100 + livesBonus + streakBonus) * diffMultiplier).round();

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
      PuzzleItem(answer: 'DOLPHIN', clue: 'Intelligent ocean mammal using echolocation', tier: Difficulty.easy),
      PuzzleItem(answer: 'CHEETAH', clue: 'Fastest land animal on Earth', tier: Difficulty.easy),
      PuzzleItem(answer: 'PENGUIN', clue: 'Flightless bird from the Southern Hemisphere', tier: Difficulty.easy),
      PuzzleItem(answer: 'ELEPHANT', clue: 'Largest living land mammal with a trunk', tier: Difficulty.easy),
      PuzzleItem(answer: 'GIRAFFE', clue: 'Tallest land animal with a long neck', tier: Difficulty.easy),
      PuzzleItem(answer: 'PANDA', clue: 'Black-and-white bear that eats bamboo', tier: Difficulty.easy),
      PuzzleItem(answer: 'CAMEL', clue: 'Desert animal adapted to long journeys with little water', tier: Difficulty.easy),
      PuzzleItem(answer: 'KANGAROO', clue: 'Australian marsupial that hops in leaps', tier: Difficulty.medium),
      PuzzleItem(answer: 'OCTOPUS', clue: 'Eight-armed marine creature with three hearts', tier: Difficulty.medium),
      PuzzleItem(answer: 'FALCON', clue: 'Swift bird of prey known for diving speed', tier: Difficulty.medium),
      PuzzleItem(answer: 'LEOPARD', clue: 'Spotted big cat skilled at climbing trees', tier: Difficulty.medium),
      PuzzleItem(answer: 'WHALE', clue: 'Giant marine mammal that sings underwater', tier: Difficulty.medium),
      PuzzleItem(answer: 'FLAMINGO', clue: 'Pink wading bird that often stands on one leg', tier: Difficulty.medium),
      PuzzleItem(answer: 'HEDGEHOG', clue: 'Small nocturnal mammal covered in protective spines', tier: Difficulty.medium),
      PuzzleItem(answer: 'CHAMELEON', clue: 'Reptile famous for color-shifting skin and independent eyes', tier: Difficulty.hard),
      PuzzleItem(answer: 'ARMADILLO', clue: 'Armored mammal native to the Americas with leathery plates', tier: Difficulty.hard),
      PuzzleItem(answer: 'PLATYPUS', clue: 'Egg-laying mammal with a duck-like bill', tier: Difficulty.hard),
      PuzzleItem(answer: 'ALBATROSS', clue: ' Seabird with one of the widest wingspans in the world', tier: Difficulty.hard),
      PuzzleItem(answer: 'NARWHAL', clue: 'Arctic whale known for its long spiral tusk', tier: Difficulty.hard),
      PuzzleItem(answer: 'WOLVERINE', clue: 'Fierce, muscular member of the weasel family in northern forests', tier: Difficulty.hard),
      PuzzleItem(answer: 'BARRACUDA', clue: 'Predatory ray-finned fish with sharp teeth and a sleek body', tier: Difficulty.hard),
      PuzzleItem(answer: 'AXOLOTL', clue: 'Mexican salamander that retains larval gills into adulthood', tier: Difficulty.hard),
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
      PuzzleItem(answer: 'FLUTTER', clue: 'Cross-platform mobile UI framework by Google', tier: Difficulty.easy),
      PuzzleItem(answer: 'PYTHON', clue: 'Popular snake-named programming language', tier: Difficulty.easy),
      PuzzleItem(answer: 'WIDGET', clue: 'Core UI building block in Flutter', tier: Difficulty.easy),
      PuzzleItem(answer: 'BROWSER', clue: 'Software used to view websites like Chrome', tier: Difficulty.easy),
      PuzzleItem(answer: 'ROUTER', clue: 'Device that forwards data packets across networks', tier: Difficulty.easy),
      PuzzleItem(answer: 'SYNTAX', clue: 'Set of rules defining valid code structure', tier: Difficulty.easy),
      PuzzleItem(answer: 'CACHE', clue: 'High-speed temporary storage for frequently used data', tier: Difficulty.easy),
      PuzzleItem(answer: 'COMPILER', clue: 'Translates source code into machine code', tier: Difficulty.medium),
      PuzzleItem(answer: 'DATABASE', clue: 'Organized collection of structured data', tier: Difficulty.medium),
      PuzzleItem(answer: 'ALGORITHM', clue: 'Step-by-step procedure for solving a problem', tier: Difficulty.medium),
      PuzzleItem(answer: 'VARIABLE', clue: 'Named storage location holding a value in code', tier: Difficulty.medium),
      PuzzleItem(answer: 'FIREWALL', clue: 'Network security system monitoring traffic', tier: Difficulty.medium),
      PuzzleItem(answer: 'KERNEL', clue: 'Core component of an operating system', tier: Difficulty.medium),
      PuzzleItem(answer: 'DEBUGGER', clue: 'Tool used to inspect execution and find software bugs', tier: Difficulty.medium),
      PuzzleItem(answer: 'POLYMORPHISM', clue: 'OOP concept where objects take many forms through a shared interface', tier: Difficulty.hard),
      PuzzleItem(answer: 'ASYNCHRONOUS', clue: 'Execution model where tasks run without blocking the main thread', tier: Difficulty.hard),
      PuzzleItem(answer: 'VIRTUALIZATION', clue: 'Creating simulated hardware or OS instances on physical machines', tier: Difficulty.hard),
      PuzzleItem(answer: 'SERIALIZATION', clue: 'Converting data structures into a storable or transmittable format', tier: Difficulty.hard),
      PuzzleItem(answer: 'CRYPTOGRAPHY', clue: 'Science of securing communication using ciphers and keys', tier: Difficulty.hard),
      PuzzleItem(answer: 'RECURSION', clue: 'Function calling itself with a smaller subproblem until base case', tier: Difficulty.hard),
      PuzzleItem(answer: 'MICROSERVICE', clue: 'Architectural style splitting apps into small independent services', tier: Difficulty.hard),
      PuzzleItem(answer: 'LOADBALANCER', clue: 'Distributes incoming network traffic across multiple servers', tier: Difficulty.hard),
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
      PuzzleItem(answer: '144', clue: 'Square of 12 • 12 x 12', tier: Difficulty.easy),
      PuzzleItem(answer: '225', clue: 'Square of 15 • Ends with 25', tier: Difficulty.easy),
      PuzzleItem(answer: '125', clue: 'Cube of 5 • 5 x 5 x 5', tier: Difficulty.easy),
      PuzzleItem(answer: '216', clue: 'Cube of 6 • 6 x 6 x 6', tier: Difficulty.easy),
      PuzzleItem(answer: '900', clue: 'Square of 30 • Largest 3-digit exact square', tier: Difficulty.easy),
      PuzzleItem(answer: '400', clue: 'Square of 20 • 20 x 20', tier: Difficulty.easy),
      PuzzleItem(answer: '100', clue: 'Smallest 3-digit number and square of 10', tier: Difficulty.easy),
      PuzzleItem(answer: '357', clue: 'Odd number between 300 and 400 • Sum of digits = 15', tier: Difficulty.medium),
      PuzzleItem(answer: '482', clue: 'Even number • First digit is half of second digit', tier: Difficulty.medium),
      PuzzleItem(answer: '256', clue: 'Power of 2 • Equal to 2 raised to 8', tier: Difficulty.medium),
      PuzzleItem(answer: '512', clue: 'Power of 2 • Equal to 2 raised to 9', tier: Difficulty.medium),
      PuzzleItem(answer: '343', clue: 'Cube of 7 • 7 x 7 x 7', tier: Difficulty.medium),
      PuzzleItem(answer: '729', clue: 'Cube of 9 and also square of 27', tier: Difficulty.medium),
      PuzzleItem(answer: '625', clue: 'Square of 25 and 5 raised to power 4', tier: Difficulty.medium),
      PuzzleItem(answer: '719', clue: '3-digit prime number • Starts with 7, ends with 9', tier: Difficulty.hard),
      PuzzleItem(answer: '997', clue: 'Largest 3-digit prime number', tier: Difficulty.hard),
      PuzzleItem(answer: '829', clue: 'Prime number • Digits in strictly decreasing/odd-even logic: 8, 2, 9', tier: Difficulty.hard),
      PuzzleItem(answer: '617', clue: 'Prime number between 600 and 620 • Sum of digits = 14', tier: Difficulty.hard),
      PuzzleItem(answer: '521', clue: 'Prime number • 500 + 21', tier: Difficulty.hard),
      PuzzleItem(answer: '389', clue: 'Prime number • Sum of digits = 20', tier: Difficulty.hard),
      PuzzleItem(answer: '461', clue: 'Prime number • Middle digit is 6, last digit is 1', tier: Difficulty.hard),
      PuzzleItem(answer: '853', clue: 'Prime number • 800 + 53', tier: Difficulty.hard),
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
      PuzzleItem(answer: 'AVATAR', clue: 'Highest-grossing sci-fi film set on Pandora', tier: Difficulty.easy),
      PuzzleItem(answer: 'SATURN', clue: 'Gas giant famous for its bright ring system', tier: Difficulty.easy),
      PuzzleItem(answer: 'EVEREST', clue: 'Highest mountain peak above sea level', tier: Difficulty.easy),
      PuzzleItem(answer: 'SAHARA', clue: 'Largest hot desert in the world', tier: Difficulty.easy),
      PuzzleItem(answer: 'TITANIC', clue: 'Famous 1912 ship and 1997 romance film', tier: Difficulty.easy),
      PuzzleItem(answer: 'JUPITER', clue: 'Largest planet in our solar system', tier: Difficulty.easy),
      PuzzleItem(answer: 'OSCAR', clue: 'Prestigious Academy Award statuette in cinema', tier: Difficulty.easy),
      PuzzleItem(answer: 'PAKISTAN', clue: 'Home to K2 and the Indus River', tier: Difficulty.medium),
      PuzzleItem(answer: 'INCEPTION', clue: 'Sci-fi dream heist movie directed by Christopher Nolan', tier: Difficulty.medium),
      PuzzleItem(answer: 'GLADIATOR', clue: 'Roman arena epic starring Maximus', tier: Difficulty.medium),
      PuzzleItem(answer: 'ATLANTIC', clue: 'Second-largest ocean separating Americas from Europe', tier: Difficulty.medium),
      PuzzleItem(answer: 'AMAZON', clue: 'South American river basin with vast rainforest', tier: Difficulty.medium),
      PuzzleItem(answer: 'INTERSTELLAR', clue: 'Space exploration and black-hole time-dilation film', tier: Difficulty.medium),
      PuzzleItem(answer: 'KILIMANJARO', clue: 'Highest mountain in Africa', tier: Difficulty.medium),
      PuzzleItem(answer: 'MEMENTO', clue: 'Non-linear thriller about anterograde memory loss', tier: Difficulty.hard),
      PuzzleItem(answer: 'CASABLANCA', clue: 'Classic 1942 film set in Morocco during WWII', tier: Difficulty.hard),
      PuzzleItem(answer: 'ANTARCTICA', clue: 'Coldest continent surrounding the South Pole', tier: Difficulty.hard),
      PuzzleItem(answer: 'MEDITERRANEAN', clue: 'Sea bordered by Southern Europe, North Africa, and West Asia', tier: Difficulty.hard),
      PuzzleItem(answer: 'SCHINDLER', clue: 'Historical drama directed by Steven Spielberg about saving lives', tier: Difficulty.hard),
      PuzzleItem(answer: 'MESOPOTAMIA', clue: 'Ancient cradle of civilization between Tigris and Euphrates', tier: Difficulty.hard),
      PuzzleItem(answer: 'KRAKATOA', clue: 'Volcanic island whose 1883 eruption was heard thousands of miles away', tier: Difficulty.hard),
      PuzzleItem(answer: 'BYZANTIUM', clue: 'Ancient Greek city later renamed Constantinople', tier: Difficulty.hard),
    ],
  ),
];