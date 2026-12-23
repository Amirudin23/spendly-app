import 'package:material_ui/material_ui.dart';

import 'app_spacing.dart';

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.income,
    required this.expense,
    required this.incomeContainer,
    required this.expenseContainer,
  });

  final Color income;
  final Color expense;
  final Color incomeContainer;
  final Color expenseContainer;

  @override
  AppColors copyWith({
    Color? income,
    Color? expense,
    Color? incomeContainer,
    Color? expenseContainer,
  }) {
    return AppColors(
      income: income ?? this.income,
      expense: expense ?? this.expense,
      incomeContainer: incomeContainer ?? this.incomeContainer,
      expenseContainer: expenseContainer ?? this.expenseContainer,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      incomeContainer: Color.lerp(incomeContainer, other.incomeContainer, t)!,
      expenseContainer: Color.lerp(
        expenseContainer,
        other.expenseContainer,
        t,
      )!,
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
    final isDark = brightness == Brightness.dark;
    final scaffoldBackgroundColor = isDark
        ? const Color(0xFF0F1623)
        : const Color(0xFFF7F9FC);
    final textTheme = _textTheme(isDark);
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: _primary,
          brightness: brightness,
        ).copyWith(
          primary: _primary,
          onPrimary: const Color(0xFFFFFFFF),
          secondary: _secondary,
          onSecondary: const Color(0xFF1A1100),
          surface: isDark ? const Color(0xFF182131) : const Color(0xFFFFFFFF),
          outline: isDark ? const Color(0xFF2C3A52) : const Color(0xFFD5DCE8),
        );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      actionIconTheme: const ActionIconThemeData(
        backButtonIconBuilder: _buildBackButtonIcon,
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        height: 72,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.12),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? (isDark ? colorScheme.onSurface : colorScheme.primary)
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark
              ? const Color(0xFFFFFFFF)
              : colorScheme.primary,
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: AppSpacing.cardShape.copyWith(
          side: BorderSide(color: colorScheme.outline),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.dialogRadius),
        ),
        titleTextStyle: textTheme.titleMedium?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        rangePickerBackgroundColor: colorScheme.surface,
        rangePickerShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.dialogRadius),
        ),
        rangePickerHeaderBackgroundColor: colorScheme.primary,
        rangePickerHeaderForegroundColor: colorScheme.onPrimary,
        rangePickerHeaderHeadlineStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onPrimary,
        ),
        rangePickerHeaderHelpStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onPrimary,
        ),
        rangeSelectionBackgroundColor: colorScheme.primary.withValues(
          alpha: isDark ? 0.45 : 0.12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.dialogRadius),
        ),
        cancelButtonStyle: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
        ),
        confirmButtonStyle: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.bottomSheetRadius),
          ),
        ),
        showDragHandle: true,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.secondary,
        foregroundColor: colorScheme.onSecondary,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size.fromHeight(AppSpacing.touchTarget),
          ),
          side: WidgetStatePropertyAll(BorderSide(color: colorScheme.outline)),
        ),
      ),
      listTileTheme: const ListTileThemeData(minTileHeight: 64),
      extensions: [
        AppColors(
          income: isDark ? const Color(0xFF5AD19A) : const Color(0xFF1B7F4F),
          expense: isDark ? const Color(0xFFFF8A80) : const Color(0xFFC62828),
          incomeContainer:
              (isDark ? const Color(0xFF5AD19A) : const Color(0xFF1B7F4F))
                  .withValues(alpha: 0.12),
          expenseContainer:
              (isDark ? const Color(0xFFFF8A80) : const Color(0xFFC62828))
                  .withValues(alpha: 0.12),
        ),
      ],
    );
  }

  static Widget _buildBackButtonIcon(BuildContext context) =>
      const Icon(Icons.chevron_left);

  static TextTheme _textTheme(bool isDark) {
    final base = ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      fontFamily: 'Poppins',
    ).textTheme;
    return base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.35,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.35,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.35,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
      ),
    );
  }
}
