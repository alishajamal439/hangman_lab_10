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

    final matchingTier =
        pack.puzzles.where((p) => p.tier == difficulty).toList();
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
    _solvedByPack
        .putIfAbsent(pack.id, () => <String>{})
        .add(answer.toUpperCase());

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

List<PuzzleItem> _build100WordPuzzles(
  List<List<String>> basePairs,
  String tag,
) {
  final List<PuzzleItem> items = [];
  final Set<String> used = {};

  void addPair(String rawAns, String rawClue) {
    if (items.length >= 100) return;
    final ans = rawAns.trim().toUpperCase();
    if (ans.isEmpty || ans.length > 9 || !used.add(ans)) return;
    final tier = items.length < 34
        ? Difficulty.easy
        : (items.length < 67 ? Difficulty.medium : Difficulty.hard);
    items.add(PuzzleItem(answer: ans, clue: rawClue, tier: tier));
  }

  for (final pair in basePairs) {
    addPair(pair[0], pair[1]);
  }

  const fallbackBank = [
    ['HORIZON', 'Line where Earth and sky appear to meet'],
    ['ECLIPSE', 'Astronomical event when light is blocked'],
    ['COMPASS', 'Navigation tool pointing toward magnetic north'],
    ['VOLCANO', 'Mountain opening through which magma erupts'],
    ['GLACIER', 'Slow-moving mass of dense ice over land'],
    ['CANYON', 'Deep gorge carved by a river over time'],
    ['MONSOON', 'Seasonal wind bringing heavy rain'],
    ['PENDULUM', 'Weight swinging rhythmically under gravity'],
    ['PRISM', 'Optical element that refracts light'],
    ['VELOCITY', 'Rate of change of position with direction'],
    ['CATALYST', 'Substance that speeds up a reaction'],
    ['FOSSIL', 'Preserved remains or trace of ancient life'],
    ['NEBULA', 'Interstellar cloud of dust and gas'],
    ['ASTEROID', 'Rocky body orbiting the Sun'],
    ['SOLSTICE', 'Longest or shortest daylight of the year'],
    ['EQUINOX', 'Day and night nearly equal in length'],
    ['TSUNAMI', 'Large ocean waves from underwater shifts'],
    ['AURORA', 'Natural polar light display in the sky'],
    ['LABYRINTH', 'Intricate winding maze of passages'],
    ['CHRONICLE', 'Written account of historical events'],
    ['PARADOX', 'Self-contradictory yet possibly true idea'],
    ['SYMMETRY', 'Balanced correspondence across an axis'],
    ['MOMENTUM', 'Product of mass and velocity'],
    ['ISOTOPE', 'Element variant with different neutrons'],
    ['TUNDRA', 'Cold treeless biome with frozen subsoil'],
    ['SAVANNA', 'Grassland ecosystem with scattered trees'],
    ['ESTUARY', 'Tidal mouth where a river meets sea'],
    ['FJORD', 'Narrow sea inlet bordered by steep cliffs'],
    ['MONOLITH', 'Large single upright stone block'],
    ['CITADEL', 'Fortress protecting a city'],
    ['AQUEDUCT', 'Channel or bridge built to convey water'],
    ['CARAVAN', 'Group of travelers journeying together'],
    ['OASIS', 'Fertile green spot with water in desert'],
    ['DELTA', 'Landform at a river mouth'],
    ['PLATEAU', 'Elevated flat-topped highland area'],
    ['SPECTRUM', 'Continuous band of colors or waves'],
    ['ZENITH', 'Point in the sky directly overhead'],
    ['NADIR', 'Point directly below on celestial sphere'],
    ['APOGEE', 'Orbit point farthest from Earth'],
    ['PERIGEE', 'Orbit point closest to Earth'],
    ['GRAVITY', 'Attractive force between masses'],
    ['FRICTION', 'Force resisting surface motion'],
    ['INERTIA', 'Resistance to change in motion'],
    ['RESONANCE', 'Amplified vibration at natural frequency'],
    ['REFRACTION', 'Bending of light between media'],
    ['RADIATION', 'Energy emission as waves or particles'],
    ['ALLOY', 'Mixture of metals or metal and element'],
    ['POLYMER', 'Large molecule of repeating units'],
    ['ELECTRON', 'Negatively charged subatomic particle'],
    ['PROTON', 'Positively charged atomic particle'],
    ['NEUTRON', 'Uncharged particle in atomic nucleus'],
    ['MOLECULE', 'Group of atoms bonded together'],
    ['ENZYME', 'Protein speeding up biochemical reactions'],
    ['GENOME', 'Complete set of genetic material'],
    ['HABITAT', 'Natural home environment of a species'],
    ['PREDATOR', 'Animal that hunts other animals'],
    ['MIGRATION', 'Seasonal movement between regions'],
    ['ECOSYSTEM', 'Living organisms and their environment'],
    ['BIOSPHERE', 'Global ecological system of life'],
    ['BAROMETER', 'Measures atmospheric pressure'],
    ['HYGROMETER', 'Measures air humidity'],
    ['ANEMOMETER', 'Measures wind speed'],
    ['TELESCOPE', 'Instrument for distant objects'],
    ['MICROSCOPE', 'Instrument for tiny objects'],
    ['CALIPER', 'Precision tool for dimensions'],
    ['SEXTANT', 'Navigation angle measuring tool'],
    ['GYROSCOPE', 'Device maintaining orientation'],
    ['TURBINE', 'Rotary engine driven by fluid flow'],
    ['PISTON', 'Moving cylinder inside an engine'],
    ['VALVE', 'Device regulating fluid or gas flow'],
    ['CAPACITOR', 'Stores electrical energy in a field'],
    ['INDUCTOR', 'Stores energy in a magnetic field'],
    ['CIRCUIT', 'Closed path for electric current'],
    ['VOLTAGE', 'Electric potential difference'],
    ['CURRENT', 'Flow rate of electric charge'],
    ['FREQUENCY', 'Wave cycles per second'],
    ['AMPLITUDE', 'Maximum extent of a vibration'],
    ['WAVELENGTH', 'Distance between wave peaks'],
  ];

  for (final pair in fallbackBank) {
    if (items.length >= 100) break;
    addPair(pair[0], '${pair[1]} • $tag');
  }

  int counter = 1;
  while (items.length < 100) {
    final code = 'CODE${counter.toString().padLeft(2, '0')}';
    counter++;
    addPair(code, '$tag challenge puzzle #$counter');
  }

  return items;
}

List<PuzzleItem> _build100NumberPuzzles(List<List<String>> basePairs) {
  final List<PuzzleItem> items = [];
  final Set<String> used = {};

  void addNum(String rawAns, String rawClue) {
    if (items.length >= 100) return;
    final ans = rawAns.trim();
    if (ans.length != 3 || !used.add(ans)) return;
    final tier = items.length < 34
        ? Difficulty.easy
        : (items.length < 67 ? Difficulty.medium : Difficulty.hard);
    items.add(PuzzleItem(answer: ans, clue: rawClue, tier: tier));
  }

  for (final pair in basePairs) {
    addNum(pair[0], pair[1]);
  }

  for (int n = 101; n <= 999 && items.length < 100; n += 7) {
    final h = n ~/ 100;
    final t = (n ~/ 10) % 10;
    final o = n % 10;
    final sum = h + t + o;
    final parity = n.isEven ? 'Even' : 'Odd';
    final tier = items.length < 34
        ? Difficulty.easy
        : (items.length < 67 ? Difficulty.medium : Difficulty.hard);
    final clue = tier == Difficulty.easy
        ? '3-Digit $parity Number • Starts with $h, ends with $o'
        : (tier == Difficulty.medium
            ? '3-Digit $parity Number • Sum of digits = $sum'
            : 'Logic Number • Hundreds=$h, Tens=$t, Sum=$sum');
    addNum(n.toString(), clue);
  }

  for (int n = 102; n <= 998 && items.length < 100; n += 3) {
    final h = n ~/ 100;
    final o = n % 10;
    addNum(n.toString(), '3-Digit Number • First=$h, Last=$o');
  }

  return items;
}

final List<TopicPack> allTopicPacks = [
  TopicPack(
    id: 'animals',
    title: 'Animals',
    subtitle: 'Mammals, birds, and sea creatures',
    mode: GameMode.word,
    difficulty: Difficulty.easy,
    difficultyLabel: 'Easy',
    iconEmoji: '🐶',
    puzzles: _build100WordPuzzles([
      ['DOLPHIN', 'Intelligent ocean mammal using echolocation'],
      ['CHEETAH', 'Fastest land animal on Earth'],
      ['PENGUIN', 'Flightless bird from the Southern Hemisphere'],
      ['ELEPHANT', 'Largest living land mammal with a trunk'],
      ['GIRAFFE', 'Tallest land animal with a long neck'],
      ['PANDA', 'Black-and-white bear that eats bamboo'],
      ['CAMEL', 'Desert animal adapted to long journeys'],
      ['KANGAROO', 'Australian marsupial that hops in leaps'],
      ['OCTOPUS', 'Eight-armed marine creature'],
      ['FALCON', 'Swift bird of prey known for speed'],
      ['LEOPARD', 'Spotted big cat skilled at climbing'],
      ['WHALE', 'Giant marine mammal'],
      ['FLAMINGO', 'Pink wading bird'],
      ['HEDGEHOG', 'Small nocturnal mammal with spines'],
      ['CHAMELEON', 'Reptile famous for color shifting'],
      ['ARMADILLO', 'Armored mammal with leathery plates'],
      ['PLATYPUS', 'Egg-laying mammal with duck bill'],
      ['ALBATROSS', 'Seabird with wide wingspan'],
      ['NARWHAL', 'Arctic whale with spiral tusk'],
      ['WOLVERINE', 'Fierce northern weasel relative'],
      ['BARRACUDA', 'Predatory fish with sharp teeth'],
      ['AXOLOTL', 'Salamander keeping larval gills'],
    ], 'Animals'),
  ),
  TopicPack(
    id: 'tech',
    title: 'Tech & Coding',
    subtitle: 'Words about Programming & IT',
    mode: GameMode.word,
    difficulty: Difficulty.medium,
    difficultyLabel: 'Medium',
    iconEmoji: '💻',
    puzzles: _build100WordPuzzles([
      ['FLUTTER', 'Cross-platform mobile UI framework by Google'],
      ['PYTHON', 'Popular snake-named programming language'],
      ['WIDGET', 'Core UI building block in Flutter'],
      ['BROWSER', 'Software used to view websites'],
      ['ROUTER', 'Forwards data packets across networks'],
      ['SYNTAX', 'Rules defining valid code structure'],
      ['CACHE', 'High-speed temporary storage'],
      ['COMPILER', 'Translates source code to machine code'],
      ['DATABASE', 'Organized collection of structured data'],
      ['ALGORITHM', 'Step-by-step problem solving procedure'],
      ['VARIABLE', 'Named storage holding a value in code'],
      ['FIREWALL', 'Network security monitoring system'],
      ['KERNEL', 'Core component of an operating system'],
      ['DEBUGGER', 'Tool used to inspect and fix bugs'],
      ['RECURSION', 'Function calling itself until base case'],
      ['BINARY', 'Base-2 number system of 0 and 1'],
      ['PACKET', 'Formatted unit of network data'],
      ['PROTOCOL', 'Set of rules for data communication'],
      ['ENDPOINT', 'URL or communication channel node'],
      ['LATENCY', 'Time delay in data transfer'],
      ['THREADS', 'Separate paths of code execution'],
      ['DOCKER', 'Containerization platform for apps'],
    ], 'Tech & Coding'),
  ),
  TopicPack(
    id: 'math',
    title: 'Math & Logic',
    subtitle: 'Math range 100 - 999 with logic clues',
    mode: GameMode.number,
    difficulty: Difficulty.medium,
    difficultyLabel: 'Numbers',
    iconEmoji: '🔢',
    puzzles: _build100NumberPuzzles([
      ['144', 'Square of 12 • 12 x 12'],
      ['225', 'Square of 15 • Ends with 25'],
      ['125', 'Cube of 5 • 5 x 5 x 5'],
      ['216', 'Cube of 6 • 6 x 6 x 6'],
      ['900', 'Square of 30 • Largest 3-digit square'],
      ['400', 'Square of 20 • 20 x 20'],
      ['100', 'Smallest 3-digit number and square of 10'],
      ['357', 'Odd number between 300 and 400 • Digit sum = 15'],
      ['482', 'Even number • First digit half of second'],
      ['256', 'Power of 2 • Equal to 2^8'],
      ['512', 'Power of 2 • Equal to 2^9'],
      ['343', 'Cube of 7 • 7 x 7 x 7'],
      ['729', 'Cube of 9 and square of 27'],
      ['625', 'Square of 25 and 5^4'],
      ['719', '3-digit prime number • Starts 7, ends 9'],
      ['997', 'Largest 3-digit prime number'],
      ['829', 'Prime number • Digits: 8, 2, 9'],
      ['617', 'Prime number between 600 and 620'],
      ['521', 'Prime number • 500 + 21'],
      ['389', 'Prime number • Digit sum = 20'],
      ['461', 'Prime number • Middle 6, last 1'],
      ['853', 'Prime number • 800 + 53'],
    ]),
  ),
  TopicPack(
    id: 'movies',
    title: 'Movies & GK',
    subtitle: 'World nations, cinema & general trivia',
    mode: GameMode.word,
    difficulty: Difficulty.hard,
    difficultyLabel: 'Hard',
    iconEmoji: '🎬',
    puzzles: _build100WordPuzzles([
      ['AVATAR', 'Sci-fi film set on Pandora'],
      ['SATURN', 'Gas giant famous for its rings'],
      ['EVEREST', 'Highest mountain peak above sea level'],
      ['SAHARA', 'Largest hot desert in the world'],
      ['TITANIC', 'Famous 1912 ship and 1997 film'],
      ['JUPITER', 'Largest planet in our solar system'],
      ['OSCAR', 'Prestigious cinema award statuette'],
      ['PAKISTAN', 'Home to K2 and the Indus River'],
      ['INCEPTION', 'Sci-fi dream heist movie by Nolan'],
      ['GLADIATOR', 'Roman arena epic starring Maximus'],
      ['ATLANTIC', 'Second-largest ocean on Earth'],
      ['AMAZON', 'South American river and rainforest'],
      ['KILIMANJARO', 'Highest mountain in Africa'],
      ['MEMENTO', 'Non-linear thriller about memory loss'],
      ['CASABLANCA', 'Classic 1942 film set in Morocco'],
      ['ANTARCTICA', 'Coldest continent around South Pole'],
      ['SCHINDLER', 'Historical drama by Steven Spielberg'],
      ['KRAKATOA', 'Volcanic island with 1883 eruption'],
      ['BYZANTIUM', 'Ancient Greek city renamed Constantinople'],
      ['COLOSSEUM', 'Ancient oval amphitheater in Rome'],
      ['PANTHEON', 'Ancient Roman temple with dome'],
      ['ACROPOLIS', 'Ancient citadel above Athens'],
    ], 'Movies & GK'),
  ),
];