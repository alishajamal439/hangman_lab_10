import 'package:flutter/material.dart';
import '../main.dart';
import '../models/game_models.dart';
import '../widgets/hangman_painter.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  final TopicPack pack;
  final Difficulty difficulty;

  const GameScreen({
    super.key,
    required this.pack,
    this.difficulty = Difficulty.easy,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late PuzzleItem _currentPuzzle;
  final Set<String> _guessed = {};
  final int _maxWrong = 6;
  late int _hintsLeft;
  late DateTime _startTime;

  @override
  void initState() {
    super.initState();
    _hintsLeft = GameStats.hintsForDifficulty(widget.difficulty);
    _currentPuzzle = GameStats.nextPuzzle(widget.pack, widget.difficulty);
    _startTime = DateTime.now();
  }

  String get _target => _currentPuzzle.answer.toUpperCase();

  int get _wrongCount => _guessed.where((ch) => !_target.contains(ch)).length;

  bool get _isWon => _target.split('').every((ch) => ch == ' ' || _guessed.contains(ch));

  bool get _isLost => _wrongCount >= _maxWrong;

  void _onGuess(String char) {
    if (_guessed.contains(char) || _isWon || _isLost) return;
    setState(() => _guessed.add(char));

    if (_isWon || _isLost) {
      final elapsed = DateTime.now().difference(_startTime);
      final timeStr = '${elapsed.inMinutes}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')} min';

      int gainedXp = 0;
      if (_isWon) {
        gainedXp = GameStats.recordWin(
          pack: widget.pack,
          difficulty: widget.difficulty,
          answer: _target,
          wrongUsed: _wrongCount,
          maxWrong: _maxWrong,
        );
      } else {
        GameStats.recordLoss();
      }

      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              isWin: _isWon,
              answer: _target,
              categoryTitle: widget.pack.title,
              wrongUsed: _wrongCount,
              maxWrong: _maxWrong,
              timeTaken: timeStr,
              gainedXp: gainedXp,
              pack: widget.pack,
              difficulty: widget.difficulty,
            ),
          ),
        );
      });
    }
  }

  void _useHint() {
    if (_hintsLeft <= 0 || _isWon || _isLost) return;
    final remaining = _target.split('').where((ch) => ch != ' ' && !_guessed.contains(ch)).toList();
    if (remaining.isEmpty) return;
    setState(() => _hintsLeft--);
    _onGuess(remaining.first);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c = AppColors(isDark);
    final isWord = widget.pack.mode == GameMode.word;
    final livesLeft = (_maxWrong - _wrongCount).clamp(0, _maxWrong);
    final canUseHint = _hintsLeft > 0 && !_isWon && !_isLost;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            children: [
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
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: c.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: c.border),
                    ),
                    child: Text(
                      '${widget.pack.iconEmoji} ${widget.pack.title.toUpperCase()}',
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: c.textPrimary),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: canUseHint ? _useHint : null,
                    child: Opacity(
                      opacity: canUseHint ? 1.0 : 0.45,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
                        ),
                        child: Text(
                          '💡 Hint ($_hintsLeft)',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  buildThemeToggleButton(c),
                ],
              ),
              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('⭐ Score: ${GameStats.score}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.textPrimary)),
                  Text('🔥 Streak: ${GameStats.streak}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.textPrimary)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Text('Lives: ', style: TextStyle(fontSize: 11, color: c.textSecondary)),
                          ...List.generate(
                            _maxWrong,
                            (i) => Icon(
                              Icons.favorite,
                              size: 13,
                              color: i < livesLeft ? c.red : c.border,
                            ),
                          ),
                        ],
                      ),
                      Text('$livesLeft/$_maxWrong Attempts left', style: TextStyle(fontSize: 9.5, color: c.textSecondary)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                decoration: BoxDecoration(
                  color: c.cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  children: [
                    HangmanCanvas(wrongCount: _wrongCount, isDark: isDark),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: c.cardAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: c.border),
                      ),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(fontSize: 11.5, color: c.textPrimary),
                          children: [
                            TextSpan(text: 'CLUE: ', style: TextStyle(fontWeight: FontWeight.bold, color: c.cyan)),
                            TextSpan(text: _currentPuzzle.clue),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              Wrap(
                spacing: isWord ? 6 : 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _target.split('').map((ch) {
                  final revealed = _guessed.contains(ch);
                  return Container(
                    width: isWord ? 38 : 62,
                    height: isWord ? 46 : 68,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: revealed ? c.cyan : c.purple,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (revealed ? c.cyan : c.purple).withValues(alpha: 0.2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Text(
                      revealed ? ch : '_',
                      style: TextStyle(
                        fontSize: isWord ? 22 : 30,
                        fontWeight: FontWeight.w900,
                        color: c.textPrimary,
                      ),
                    ),
                  );
                }).toList(),
              ),

              const Spacer(),

              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  children: [
                    isWord ? _buildQwertyKeyboard(c) : _buildNumberGridKeypad(c),
                    const SizedBox(height: 6),
                    Text(
                      isWord ? 'Tap a letter to guess the secret word' : 'Tap a digit to guess the secret number',
                      style: TextStyle(fontSize: 11, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQwertyKeyboard(AppColors c) {
    const rows = [
      ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
      ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
      ['Z', 'X', 'C', 'V', 'B', 'N', 'M'],
    ];

    return Column(
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: row.map((letter) => _letterTile(letter, c)).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _letterTile(String letter, AppColors c) {
    final used = _guessed.contains(letter);
    final isHit = used && _target.contains(letter);

    Color bg = c.cardAlt;
    Color border = c.border;
    Color fg = c.textPrimary;

    if (used) {
      bg = isHit ? const Color(0xFF16A34A) : const Color(0xFF991B1B);
      border = isHit ? const Color(0xFF4ADE80) : const Color(0xFFF87171);
      fg = Colors.white;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: GestureDetector(
        onTap: used ? null : () => _onGuess(letter),
        child: Container(
          width: 31,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border),
          ),
          child: Stack(
            children: [
              Center(child: Text(letter, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: fg))),
              if (used)
                Positioned(
                  right: 2,
                  bottom: 1,
                  child: Text(isHit ? '✓' : '×', style: const TextStyle(fontSize: 8, color: Colors.white)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberGridKeypad(AppColors c) {
    return Column(
      children: [
        for (final row in [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: row.map((d) => Expanded(child: _digitTile(d, c))).toList(),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: _actionTile('Hint', c, onTap: _hintsLeft > 0 ? _useHint : null),
            ),
            Expanded(child: _digitTile('0', c)),
            Expanded(
              child: _actionTile('Clear', c, onTap: () => setState(() => _guessed.clear())),
            ),
          ],
        ),
      ],
    );
  }

  Widget _digitTile(String digit, AppColors c) {
    final used = _guessed.contains(digit);
    final isHit = used && _target.contains(digit);

    Color bg = c.cardAlt;
    Color border = c.border;
    Color fg = c.textPrimary;

    if (used) {
      bg = isHit ? const Color(0xFF16A34A) : const Color(0xFF991B1B);
      border = isHit ? const Color(0xFF4ADE80) : const Color(0xFFF87171);
      fg = Colors.white;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: used ? null : () => _onGuess(digit),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border),
          ),
          child: Text(digit, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: fg)),
        ),
      ),
    );
  }

  Widget _actionTile(String label, AppColors c, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.cardAlt,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: c.border),
          ),
          child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: c.textSecondary)),
        ),
      ),
    );
  }
}