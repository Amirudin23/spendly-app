import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'app_svg_icon.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.iconAsset,
    this.description,
    this.action,
    this.showPanel = false,
    super.key,
  });

  final String message;
  final IconData icon;
  final String? iconAsset;
  final String? description;
  final Widget? action;
  final bool showPanel;

  @override
  Widget build(BuildContext context) {
    if (!showPanel) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: _EmptyStateContent(
            message: message,
            icon: icon,
            iconAsset: iconAsset,
            description: description,
            action: action,
            compact: false,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < AppSpacing.emptyStateCompactBreakpoint;
        final baseHeight = constraints.maxWidth >= 600
            ? AppSpacing.emptyStateWideHeight
            : compact
            ? AppSpacing.emptyStateNarrowHeight
            : AppSpacing.emptyStateCompactHeight;
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final actionSpace = action == null
            ? 0.0
            : AppSpacing.buttonHeight +
                  (compact ? AppSpacing.md : AppSpacing.lg);
        final scaledHeight = baseHeight * textScale + actionSpace;
        final outerPadding = compact ? AppSpacing.md : AppSpacing.lg;
        final maxPanelHeight = constraints.maxHeight - (outerPadding * 2);
        final panelHeight =
            action == null &&
                constraints.maxHeight.isFinite &&
                maxPanelHeight < scaledHeight
            ? maxPanelHeight.clamp(0.0, scaledHeight).toDouble()
            : scaledHeight;
        final panelPadding = compact || action != null
            ? AppSpacing.lg
            : AppSpacing.xl;
        final contentHeight = (panelHeight - (panelPadding * 2) - AppSpacing.sm)
            .clamp(0.0, panelHeight)
            .toDouble();
        final content = ConstrainedBox(
          constraints: BoxConstraints(minHeight: contentHeight),
          child: _EmptyStateContent(
            message: message,
            icon: icon,
            iconAsset: iconAsset,
            description: description,
            action: action,
            compact: compact,
          ),
        );

        final panel = Padding(
          padding: EdgeInsets.all(outerPadding),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.emptyStateMaxWidth,
            ),
            child: SizedBox(
              width: double.infinity,
              height: action == null ? panelHeight : null,
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(panelPadding),
                  child: action == null
                      ? SingleChildScrollView(child: content)
                      : content,
                ),
              ),
            ),
          ),
        );
        return Center(
          child: action == null
              ? panel
              : SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: panel,
                ),
        );
      },
    );
  }
}

class _EmptyStateContent extends StatelessWidget {
  const _EmptyStateContent({
    required this.message,
    required this.icon,
    required this.iconAsset,
    required this.description,
    required this.action,
    required this.compact,
  });

  final String message;
  final IconData icon;
  final String? iconAsset;
  final String? description;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconSize = compact
        ? AppSpacing.emptyStateCompactIconSize
        : AppSpacing.emptyStateIconSize;

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (iconAsset case final asset?)
          AppSvgIcon(
            asset: asset,
            size: iconSize,
            color: theme.colorScheme.outline,
            semanticsLabel: 'Belum ada transaksi',
          )
        else
          Icon(icon, size: compact ? 40 : 48, color: theme.colorScheme.outline),
        SizedBox(height: compact ? AppSpacing.sm : AppSpacing.lg),
        Text(
          message,
          style: compact
              ? theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                )
              : theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
          textAlign: TextAlign.center,
        ),
        if (description case final supportingText?) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            supportingText,
            style:
                (compact
                        ? theme.textTheme.bodyMedium
                        : theme.textTheme.bodyLarge)
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
        if (action case final actionWidget?) ...[
          SizedBox(height: compact ? AppSpacing.md : AppSpacing.lg),
          actionWidget,
        ],
      ],
    );
  }
}
