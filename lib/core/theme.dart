import 'package:material_ui/material_ui.dart';

const emerald = Color(0xFF145C46);
const emeraldDeep = Color(0xFF0D3F30);
const sage = Color(0xFFA8BFA3);
const cream = Color(0xFFF7F4EB);
const gold = Color(0xFFC6A66A);
const darkBg = Color(0xFF121C18);

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: emerald, brightness: b).copyWith(
    primary: dark ? sage : emerald,
    onPrimary: dark ? darkBg : Colors.white,
    primaryContainer: dark ? const Color(0xFF1F3A30) : const Color(0xFFDDE8DA),
    onPrimaryContainer: dark ? const Color(0xFFDDE8DA) : emeraldDeep,
    secondary: gold,
    onSecondary: darkBg,
    surface: dark ? darkBg : cream,
    onSurface: dark ? const Color(0xFFE8E4D8) : const Color(0xFF1E2A25),
    surfaceContainerLow: dark ? const Color(0xFF18241F) : const Color(0xFFFFFDF8),
    surfaceContainer: dark ? const Color(0xFF1C2A24) : const Color(0xFFF2EEE2),
    surfaceContainerHigh: dark ? const Color(0xFF22322B) : const Color(0xFFEDE8DA),
    outlineVariant: dark ? const Color(0xFF2E3F37) : const Color(0xFFE4DECD),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
    ),
    appBarTheme: AppBarTheme(backgroundColor: scheme.surface, scrolledUnderElevation: 0, centerTitle: false),
    listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: 20)),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? (dark ? const Color(0xFF3D7A63) : emerald) : null),
    ),
  );
}

/// Arabic text style (bundled Amiri font, works offline).
TextStyle arabicStyle(BuildContext context, {double size = 24}) => TextStyle(
      fontFamily: 'Amiri',
      fontSize: size,
      height: 1.9,
      color: Theme.of(context).colorScheme.onSurface,
    );
