import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

final ValueNotifier<ThemeMode> appThemeMode = ValueNotifier(ThemeMode.dark);

void main() {
  runApp(const HangmanLabApp());
}

class AppColors {
  final bool isDark;
  const AppColors(this.isDark);

  Color get outerBg => isDark ? const Color(0xFF060913) : const Color(0xFFE2E8F0);
  Color get scaffoldBg => isDark ? const Color(0xFF0D1321) : const Color(0xFFF8FAFC);
  Color get cardBg => isDark ? const Color(0xFF172033) : Colors.white;
  Color get cardAlt => isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
  Color get border => isDark ? const Color(0xFF2B3852) : const Color(0xFFCBD5E1);
  Color get textPrimary => isDark ? Colors.white : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
  Color get cyan => const Color(0xFF06B6D4);
  Color get blue => const Color(0xFF3B82F6);
  Color get purple => const Color(0xFFA855F7);
  Color get green => const Color(0xFF22C55E);
  Color get red => const Color(0xFFEF4444);
}

class HangmanLabApp extends StatelessWidget {
  const HangmanLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, mode, _) {
        final isDark = mode == ThemeMode.dark;
        final c = AppColors(isDark);

        return MaterialApp(
          title: 'Hangman Lab #10',
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: ThemeData.light().copyWith(
            scaffoldBackgroundColor: c.scaffoldBg,
          ),
          darkTheme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: c.scaffoldBg,
          ),
          builder: (context, child) {
            return Container(
              color: c.outerBg,
              alignment: Alignment.center,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 412, maxHeight: 860),
                child: Container(
                  decoration: BoxDecoration(
                    color: c.scaffoldBg,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: c.border, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.15),
                        blurRadius: 30,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: child,
                ),
              ),
            );
          },
          home: const HomeScreen(),
        );
      },
    );
  }
}

Widget buildThemeToggleButton(AppColors c) {
  return GestureDetector(
    onTap: () {
      appThemeMode.value =
          appThemeMode.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    },
    child: Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border),
      ),
      child: Icon(
        c.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
        size: 18,
        color: c.isDark ? Colors.amber : const Color(0xFF334155),
      ),
    ),
  );
}