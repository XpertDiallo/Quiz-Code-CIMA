import 'package:flutter/material.dart';

class AppThemeDefinition {
  const AppThemeDefinition({
    required this.key,
    required this.name,
    required this.seed,
    required this.accent,
    required this.price,
    required this.icon,
  });

  final String key;
  final String name;
  final Color seed;
  final Color accent;
  final int price;
  final IconData icon;
}

const appThemes = <AppThemeDefinition>[
  AppThemeDefinition(
    key: 'ocean',
    name: 'Océan CIMA',
    seed: Color(0xFF006C67),
    accent: Color(0xFFFFB703),
    price: 0,
    icon: Icons.water_drop_rounded,
  ),
  AppThemeDefinition(
    key: 'violet',
    name: 'Jackpot',
    seed: Color(0xFF6A1B9A),
    accent: Color(0xFFFFC400),
    price: 250,
    icon: Icons.emoji_events_rounded,
  ),
  AppThemeDefinition(
    key: 'sunset',
    name: 'Soleil',
    seed: Color(0xFFEF6C00),
    accent: Color(0xFFFFD166),
    price: 400,
    icon: Icons.wb_sunny_rounded,
  ),
  AppThemeDefinition(
    key: 'emerald',
    name: 'Émeraude',
    seed: Color(0xFF087F5B),
    accent: Color(0xFF74C69D),
    price: 600,
    icon: Icons.diamond_rounded,
  ),
];

ThemeData buildAppTheme(String key, {required bool dark}) {
  final definition = appThemes.firstWhere(
    (theme) => theme.key == key,
    orElse: () => appThemes.first,
  );
  final scheme = ColorScheme.fromSeed(
    seedColor: definition.seed,
    brightness: dark ? Brightness.dark : Brightness.light,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark
        ? const Color(0xFF101416)
        : const Color(0xFFF5F8F7),
    fontFamily: 'sans-serif',
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      color: scheme.surface,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 70,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w600,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      side: BorderSide(color: scheme.outlineVariant),
    ),
  );
}

String formatNumber(int value) {
  final raw = value.toString();
  final buffer = StringBuffer();
  for (var index = 0; index < raw.length; index++) {
    if (index > 0 && (raw.length - index) % 3 == 0) buffer.write(' ');
    buffer.write(raw[index]);
  }
  return buffer.toString();
}
