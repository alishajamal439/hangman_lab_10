import 'package:flutter/material.dart';
import '../main.dart';
import '../models/game_models.dart';
import '../widgets/hangman_painter.dart';
import 'topic_screen.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GameMode _selectedMode = GameMode.word;
  Difficulty _selectedDifficulty = Difficulty.easy;
  TopicPack _selectedPack = allTopicPacks[1];

  void _onModeChanged(GameMode mode) {
    setState(() {
      _selectedMode = mode;
      _selectedPack = allTopicPacks.firstWhere((p) => p.mode == mode);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors(Theme.of(context).brightness == Brightness.dark);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _showRulesDialog(c),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: c.border),
                        color: c.cardBg,
                      ),
                      child: Icon(Icons.question_mark, size: 15, color: c.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: c.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: c.border),
                    ),
                    child: Text(
                      'ARCADE',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: c.textPrimary),
                    ),
                  ),
                  const Spacer(),
                  buildThemeToggleButton(c),
                ],
              ),
              const SizedBox(height: 14),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const HangmanBrandLogo(),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HANGMAN',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        'WORD & NUMBER GUESSING',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: c.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: c.cardBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: c.border),
                        ),
                        child: Text(
                          'Neon Edition • Classic',
                          style: TextStyle(fontSize: 10, color: c.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: c.cardBg,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    _modePill('WORD GUESS', GameMode.word, c),
                    _modePill('NUMBER GUESS', GameMode.number, c),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CHOOSE CATEGORY',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: c.textSecondary, letterSpacing: 0.8),
                  ),
                  GestureDetector(
                    onTap: () async {
                      final picked = await Navigator.push<TopicPack>(
                        context,
                        MaterialPageRoute(builder: (_) => TopicScreen(initialPack: _selectedPack)),
                      );
                      if (picked != null) {
                        setState(() {
                          _selectedPack = picked;
                          _selectedMode = picked.mode;
                        });
                      }
                    },
                    child: Text(
                      'View All',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.cyan),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.48,
                  children: allTopicPacks.map((pack) {
                    final selected = pack.id == _selectedPack.id;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedPack = pack;
                          _selectedMode = pack.mode;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: c.cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? c.cyan : c.border,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: c.cardAlt,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(pack.iconEmoji, style: const TextStyle(fontSize: 16)),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              pack.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: c.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${pack.difficultyLabel} • ${pack.countLabel}',
                              style: TextStyle(fontSize: 10.5, color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              Text(
                'DIFFICULTY LEVEL',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: c.textSecondary, letterSpacing: 0.8),
              ),
              const SizedBox(height: 8),
              Row(
                children: Difficulty.values.map((diff) {
                  final active = _selectedDifficulty == diff;
                  final label = diff == Difficulty.medium ? 'Medium' : diff.name[0].toUpperCase() + diff.name.substring(1);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedDifficulty = diff),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: active ? c.green.withValues(alpha: 0.15) : c.cardBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: active ? c.green : c.border, width: active ? 1.6 : 1),
                          ),
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: active ? c.green : c.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                decoration: BoxDecoration(
                  color: c.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text('🔥 Streak: ${GameStats.streak}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textPrimary)),
                    Container(width: 1, height: 16, color: c.border),
                    Text('🏆 Best Score: ${GameStats.bestScore}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textPrimary)),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GameScreen(
                        pack: _selectedPack,
                        difficulty: _selectedDifficulty,
                      ),
                    ),
                  );
                  setState(() {});
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [c.cyan, c.blue]),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: c.cyan.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text('START GAME', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1)),
                      const SizedBox(height: 2),
                      Text(
                        '6 attempts • ${GameStats.hintsForDifficulty(_selectedDifficulty)} hints on ${_selectedDifficulty.name}',
                        style: const TextStyle(fontSize: 10.5, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modePill(String label, GameMode mode, AppColors c) {
    final active = _selectedMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => _onModeChanged(mode),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            gradient: active ? LinearGradient(colors: [c.cyan, c.blue]) : null,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: active ? Colors.white : c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  void _showRulesDialog(AppColors c) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: c.cardBg,
        title: Text('How to Play', style: TextStyle(color: c.textPrimary)),
        content: Text(
          '• Easy: 2 hints • Medium: 1 hint • Hard: 0 hints (Bonus XP).\n'
          '• Read the Clue Banner to deduce letters or digits.\n'
          '• 6 wrong attempts complete the Hangman and end the round.',
          style: TextStyle(color: c.textSecondary, height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Got It')),
        ],
      ),
    );
  }
}