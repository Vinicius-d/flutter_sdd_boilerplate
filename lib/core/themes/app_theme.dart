import 'package:material_ui/material_ui.dart';

/// Cores do design system. Widgets usam `Theme.of(context).colorScheme`, não
/// estas constantes diretamente.
abstract final class AppColors {
  // TODO(bootstrap): cor primária da marca.
  static const Color seed = Color(0xFF6750A4);
}

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.seed),
    useMaterial3: true,
  );

  static ThemeData get dark => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: Brightness.dark,
    ),
    useMaterial3: true,
  );
}
