import 'package:flutter/material.dart';
import '../main.dart';
import '../models/game_models.dart';
import '../widgets/hangman_painter.dart';
import 'game_screen.dart';

class ResultScreen extends StatelessWidget {
  final bool isWin;
  final String answer;
  final String categoryTitle;
  final int wrongUsed;
  final int maxWrong;
  final String timeTaken;
  final TopicPack pack;

  const ResultScreen({
    super.key,
    required this.isWin,
    required this.answer,
    required this.categoryTitle,
    required this.wrongUsed,
    required this.maxWrong,
    required this.timeTaken,
    required this.pack,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c = AppColors(isDark);
    final accent = isWin ? c.green : c.red;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Bar
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: c.cardBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: c.border),
                            ),
                            child: Icon(Icons.arrow_back_ios_new, size: 16, color: c.textPrimary),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          isWin ? 'MATCH COMPLETE' : 'GAME OVER',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            color: c.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        buildThemeToggleButton(c),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Center Trophy (Victory) or Full Red Hangman (Game Over)
                    if (isWin)
                      Column(
                        children: [
                          const Text('🏆', style: TextStyle(fontSize: 58)),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: c.green,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'VICTORY!',
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Colors.black),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'YOU SOLVED IT!',
                            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: c.green),
                          ),
                          Text(
                            'You guessed the secret answer correctly!',
                            style: TextStyle(fontSize: 12, color: c.textSecondary),
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          HangmanCanvas(wrongCount: 6, isGameOver: true, isDark: isDark),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                            decoration: BoxDecoration(
                              color: c.red.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '💀 DEFEAT',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: c.red),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'OUT OF ATTEMPTS!',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: c.red),
                          ),
                          Text(
                            'You ran out of guesses.',
                            style: TextStyle(fontSize: 12, color: c.textSecondary),
                          ),
                        ],
                      ),
                    const SizedBox(height: 12),

                    // Revealed Answer Box
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: c.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: accent.withValues(alpha: 0.7)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            isWin ? 'SOLVED ANSWER:' : 'THE SECRET WORD WAS:',
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: c.textSecondary),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            alignment: WrapAlignment.center,
                            children: answer.split('').map((ch) {
                              return Container(
                                width: 34,
                                height: 42,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: accent, width: 1.5),
                                ),
                                child: Text(
                                  ch,
                                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: c.textPrimary),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Category: $categoryTitle • ${maxWrong - wrongUsed}/$maxWrong Lives Left',
                            style: TextStyle(fontSize: 11, color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 2x2 Stats Cards
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.5,
                      children: [
                        _statTile('🔥 Streak', isWin ? '${GameStats.streak} Wins in a Row' : 'Streak Ended', c),
                        _statTile('⭐ Score', isWin ? '+150 XP' : '${GameStats.score} pts', c),
                        _statTile('❤️ Lives Left', '${maxWrong - wrongUsed} / $maxWrong Remaining', c),
                        _statTile('⏱️ Time', timeTaken, c),
                      ],
                    ),

                    if (isWin) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: c.cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.border),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Level ${GameStats.level}',
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.textPrimary),
                                ),
                                Text(
                                  '+150 XP',
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.green),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: GameStats.levelProgress,
                                minHeight: 7,
                                backgroundColor: c.cardAlt,
                                valueColor: AlwaysStoppedAnimation<Color>(c.green),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),

                    // Primary & Secondary Buttons
                    Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => GameScreen(pack: pack)),
                            );
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isWin ? [c.cyan, c.green] : [c.red, const Color(0xFFDC2626)],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              isWin ? '🔄 PLAY AGAIN' : '🔄 TRY AGAIN',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5, color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: c.cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: c.border),
                            ),
                            child: Text(
                              isWin ? '🏠 BACK TO HOME' : '🏠 MAIN MENU',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: c.textPrimary),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _statTile(String title, String value, AppColors c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: TextStyle(fontSize: 10.5, color: c.textSecondary)),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.textPrimary),
          ),
        ],
      ),
    );
  }
}