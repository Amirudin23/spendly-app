import 'package:material_ui/material_ui.dart';

class FinanceColors extends ThemeExtension<FinanceColors> {
  const FinanceColors({required this.income, required this.expense});

  final Color income;
  final Color expense;

  @override
  FinanceColors copyWith({Color? income, Color? expense}) {
    return FinanceColors(
      income: income ?? this.income,
      expense: expense ?? this.expense,
    );
  }

  @override
  FinanceColors lerp(covariant FinanceColors? other, double t) {
    if (other == null) return this;
    return FinanceColors(
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
    );
  }
}

class AppTheme {
  AppTheme._();

  static const _primary = Color(0xFF00357A);
  static const _secondary = Color(0xFFF88A1A);

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _primary,
      brightness: brightness,
    ).copyWith(primary: _primary, secondary: _secondary);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: const [
        FinanceColors(income: Color(0xFF2E7D32), expense: Color(0xFFC62828)),
      ],
    );
  }
}
