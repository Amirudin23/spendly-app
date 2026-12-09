import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

class AppSegmentedOption<T> {
  const AppSegmentedOption({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final Widget? icon;
}

class AppSegmentedToggle<T> extends StatelessWidget {
  const AppSegmentedToggle({
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    this.enabled = true,
    this.minimumHeight,
    super.key,
  });

  final List<AppSegmentedOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelectionChanged;
  final bool enabled;
  final double? minimumHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final requestedHeight = minimumHeight;
    final WidgetStateProperty<Size?>? minimumSize = requestedHeight == null
        ? null
        : WidgetStatePropertyAll<Size?>(Size.fromHeight(requestedHeight));

    return SegmentedButton<T>(
      expandedInsets: EdgeInsets.zero,
      segments: options
          .map(
            (option) => ButtonSegment<T>(
              value: option.value,
              label: Text(option.label),
              icon: option.icon,
            ),
          )
          .toList(growable: false),
      selected: {selected},
      showSelectedIcon: false,
      onSelectionChanged: enabled
          ? (selection) {
              if (selection.isNotEmpty) onSelectionChanged(selection.first);
            }
          : null,
      style: ButtonStyle(
        minimumSize: minimumSize,
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? colorScheme.primary
              : Colors.transparent;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? colorScheme.onPrimary
              : colorScheme.onSurfaceVariant;
        }),
        side: WidgetStateProperty.resolveWith((states) {
          return BorderSide(
            color: states.contains(WidgetState.selected)
                ? colorScheme.primary
                : colorScheme.outline,
          );
        }),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          ),
        ),
        textStyle: WidgetStatePropertyAll(theme.textTheme.labelLarge),
      ),
    );
  }
}
