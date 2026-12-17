import 'package:flutter/material.dart';
import '../main.dart';
import '../models/game_models.dart';

class TopicScreen extends StatefulWidget {
  final TopicPack initialPack;
  const TopicScreen({super.key, required this.initialPack});

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  late TopicPack _selected;
  GameMode? _filterMode;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialPack;
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors(Theme.of(context).brightness == Brightness.dark);
    final visiblePacks = _filterMode == null
        ? allTopicPacks
        : allTopicPacks.where((p) => p.mode == _filterMode).toList();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Row(
                      children: [
                        Icon(Icons.arrow_back_ios_new, size: 16, color: c.cyan),
                        const SizedBox(width: 4),
                        Text('Back', style: TextStyle(color: c.cyan, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text('SELECT TOPIC', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: c.textPrimary)),
                  const Spacer(),
                  buildThemeToggleButton(c),
                ],
              ),
              const SizedBox(height: 16),

              // Words vs Numbers Filter Tabs (Real Counts)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: c.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    _filterTab('ALL PACKS', '${allTopicPacks.length} topics', null, c),
                    _filterTab('WORDS', '${GameStats.totalWordPuzzles()} words', GameMode.word, c),
                    _filterTab('NUMBERS', '${GameStats.totalNumberPuzzles()} levels', GameMode.number, c),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Text('CHOOSE A PACK TO GUESS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: c.textSecondary)),
              const SizedBox(height: 10),

              // Pack Cards List
              Expanded(
                child: ListView.separated(
                  itemCount: visiblePacks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final pack = visiblePacks[index];
                    final active = pack.id == _selected.id;

                    return GestureDetector(
                      onTap: () => setState(() => _selected = pack),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: c.cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: active ? c.cyan : c.border, width: active ? 2 : 1),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: c.cardAlt,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(pack.iconEmoji, style: const TextStyle(fontSize: 24)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(pack.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: c.textPrimary)),
                                      const SizedBox(height: 2),
                                      Text(pack.subtitle, style: TextStyle(fontSize: 11.5, color: c.textSecondary)),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          _chip('${pack.difficultyLabel} • ${pack.countLabel}', Colors.amber, c),
                                          const SizedBox(width: 6),
                                          _chip(GameStats.completedLabelFor(pack), c.cyan, c),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (active)
                            Positioned(
                              top: -6,
                              right: -4,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(color: c.green, shape: BoxShape.circle),
                                child: const Icon(Icons.check, size: 14, color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),
              Text(
                'Selected: ${_selected.title} • ${_selected.countLabel}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
              const SizedBox(height: 10),

              // Confirm & Play Button
              GestureDetector(
                onTap: () => Navigator.pop(context, _selected),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [c.cyan, c.blue]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'CONFIRM & PLAY',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Colors.white, letterSpacing: 0.8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterTab(String title, String sub, GameMode? mode, AppColors c) {
    final active = _filterMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filterMode = mode),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            gradient: active ? LinearGradient(colors: [c.cyan, c.blue]) : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: active ? Colors.white : c.textPrimary)),
              Text(sub, style: TextStyle(fontSize: 9.5, color: active ? Colors.white70 : c.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String text, Color accent, AppColors c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: accent)),
    );
  }
}