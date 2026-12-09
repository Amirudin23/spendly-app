import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

class DialogActions extends StatelessWidget {
  const DialogActions({
    required this.onCancel,
    required this.onConfirm,
    required this.confirmLabel,
    this.cancelLabel = 'Batal',
    this.isConfirmLoading = false,
    this.confirmLabelBold = false,
    super.key,
  });

  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;
  final String cancelLabel;
  final String confirmLabel;
  final bool isConfirmLoading;
  final bool confirmLabelBold;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final confirmTextStyle = confirmLabelBold
        ? Theme.of(context).textTheme.labelLarge?.copyWith(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.w700,
          )
        : null;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(onPressed: onCancel, child: Text(cancelLabel)),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
            ),
            onPressed: isConfirmLoading ? null : onConfirm,
            child: isConfirmLoading
                ? SizedBox.square(
                    dimension: AppSpacing.md + AppSpacing.xs,
                    child: CircularProgressIndicator(
                      color: colorScheme.onPrimary,
                      strokeWidth: 2,
                    ),
                  )
                : Text(confirmLabel, style: confirmTextStyle),
          ),
        ),
      ],
    );
  }
}
