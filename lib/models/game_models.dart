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
  final String countLabel;
  final String completedLabel;
  final String iconEmoji;
  final List<PuzzleItem> puzzles;

  const TopicPack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.mode,
    required this.difficulty,
    required this.difficultyLabel,
    required this.countLabel,
    required this.completedLabel,
    required this.iconEmoji,
    required this.puzzles,
  });
}

class GameStats {
  static int score = 240;
  static int streak = 3;
  static int bestScore = 1240;
  static int level = 4;
  static double levelProgress = 0.72;
}

const List<TopicPack> allTopicPacks = [
  TopicPack(
    id: 'animals',
    title: 'Animals',
    subtitle: 'Mammals, birds, and sea creatures',
    mode: GameMode.word,
    difficulty: Difficulty.easy,
    difficultyLabel: 'Easy',
    countLabel: '120 Words',
    completedLabel: 'Completed: 42/120',
    iconEmoji: '🐶',
    puzzles: [
      PuzzleItem(answer: 'DOLPHIN', clue: 'Intelligent ocean mammal using echolocation'),
      PuzzleItem(answer: 'CHEETAH', clue: 'Fastest land animal on Earth'),
      PuzzleItem(answer: 'PENGUIN', clue: 'Flightless bird from the Southern Hemisphere'),
    ],
  ),
  TopicPack(
    id: 'tech',
    title: 'Tech & Coding',
    subtitle: 'Words about Programming & IT',
    mode: GameMode.word,
    difficulty: Difficulty.medium,
    difficultyLabel: 'Medium',
    countLabel: '85 Words',
    completedLabel: 'Completed: 24/85',
    iconEmoji: '💻',
    puzzles: [
      PuzzleItem(answer: 'FLUTTER', clue: 'Cross-platform mobile UI framework by Google'),
      PuzzleItem(answer: 'PYTHON', clue: 'Popular snake-named programming language'),
      PuzzleItem(answer: 'WIDGET', clue: 'Core UI building block in Flutter'),
    ],
  ),
  TopicPack(
    id: 'math',
    title: 'Math & Logic',
    subtitle: 'Math range 100 - 999 with logic clues',
    mode: GameMode.number,
    difficulty: Difficulty.medium,
    difficultyLabel: 'Numbers',
    countLabel: '90 Levels',
    completedLabel: 'Completed: 31/90',
    iconEmoji: '🔢',
    puzzles: [
      PuzzleItem(answer: '357', clue: '3-Digit Odd Number between 300 and 400 • Sum of digits = 15'),
      PuzzleItem(answer: '482', clue: '3-Digit Even Number • First digit is half of second digit'),
      PuzzleItem(answer: '719', clue: '3-Digit Prime Number • Starts with 7, ends with 9'),
    ],
  ),
  TopicPack(
    id: 'movies',
    title: 'Movies & GK',
    subtitle: 'World nations, cinema & general trivia',
    mode: GameMode.word,
    difficulty: Difficulty.hard,
    difficultyLabel: 'Hard',
    countLabel: '110 Words',
    completedLabel: 'Completed: 18/110',
    iconEmoji: '🎬',
    puzzles: [
      PuzzleItem(answer: 'INCEPTION', clue: 'Sci-fi dream heist movie directed by Christopher Nolan'),
      PuzzleItem(answer: 'PAKISTAN', clue: 'Home to K2 and the Indus River'),
      PuzzleItem(answer: 'AVATAR', clue: 'Highest-grossing sci-fi film set on Pandora'),
    ],
  ),
];