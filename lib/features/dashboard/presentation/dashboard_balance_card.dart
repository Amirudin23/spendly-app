import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';

class DashboardBalanceCard extends StatelessWidget {
  const DashboardBalanceCard({
    required this.totalExpense,
    required this.totalIncome,
    super.key,
  });

  final int totalExpense;
  final int totalIncome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final combinedTotal = totalExpense + totalIncome;
    final expenseShare = combinedTotal == 0
        ? 0.0
        : totalExpense / combinedTotal;
    final incomeShare = combinedTotal == 0 ? 0.0 : totalIncome / combinedTotal;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _BalanceAmount(
                    label: 'Pengeluaran',
                    amount: totalExpense,
                    color: colors.expense,
                    alignment: CrossAxisAlignment.start,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _BalanceAmount(
                    label: 'Pemasukan',
                    amount: totalIncome,
                    color: colors.income,
                    alignment: CrossAxisAlignment.end,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _BalanceDirection(
                    percentage: _formatPercentage(expenseShare),
                    color: theme.colorScheme.secondary,
                    icon: Icons.north_east_rounded,
                  ),
                ),
                _DonutChart(
                  size: AppSpacing.dashboardChartSize,
                  expenseShare: expenseShare,
                  expenseColor: theme.colorScheme.secondary,
                  incomeColor: theme.colorScheme.primary,
                ),
                Expanded(
                  child: _BalanceDirection(
                    percentage: _formatPercentage(incomeShare),
                    color: theme.colorScheme.primary,
                    icon: Icons.south_west_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceDirection extends StatelessWidget {
  const _BalanceDirection({
    required this.percentage,
    required this.color,
    required this.icon,
  });

  final String percentage;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: color,
          child: Icon(icon, color: theme.colorScheme.onPrimary, size: 28),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          percentage,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _BalanceAmount extends StatelessWidget {
  const _BalanceAmount({
    required this.label,
    required this.amount,
    required this.color,
    required this.alignment,
  });

  final String label;
  final int amount;
  final Color color;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatRupiah(amount),
            style: theme.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _DonutChart extends StatelessWidget {
  const _DonutChart({
    required this.size,
    required this.expenseShare,
    required this.expenseColor,
    required this.incomeColor,
  });

  final double size;
  final double expenseShare;
  final Color expenseColor;
  final Color incomeColor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _BalanceDonutPainter(
            expenseShare: expenseShare,
            expenseColor: expenseColor,
            incomeColor: incomeColor,
          ),
        ),
      ),
    );
  }
}

class _BalanceDonutPainter extends CustomPainter {
  const _BalanceDonutPainter({
    required this.expenseShare,
    required this.expenseColor,
    required this.incomeColor,
  });

  final double expenseShare;
  final Color expenseColor;
  final Color incomeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.shortestSide * 0.15;
    final bounds = Offset.zero & size;
    final diameter = size.shortestSide - strokeWidth;
    final radius = diameter / 2;
    final circle = Rect.fromCenter(
      center: bounds.center,
      width: diameter,
      height: diameter,
    );
    final capRadius = AppSpacing.dashboardChartCapRadius;
    final gapAngle = 2 * math.asin(capRadius / radius) + 0.05;
    final expensePaint = Paint()
      ..color = expenseColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt
      ..isAntiAlias = true;
    final incomePaint = Paint()
      ..color = incomeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt
      ..isAntiAlias = true;

    if (expenseShare > 0 && expenseShare < 1) {
      final expenseSweep = (2 * math.pi * expenseShare - gapAngle)
          .clamp(0.0, 2 * math.pi)
          .toDouble();
      final incomeSweep = (2 * math.pi * (1 - expenseShare) - gapAngle)
          .clamp(0.0, 2 * math.pi)
          .toDouble();
      final expenseStart = -math.pi / 2 - gapAngle / 2;
      final incomeStart =
          -math.pi / 2 - 2 * math.pi * expenseShare - gapAngle / 2;
      _drawSegment(
        canvas,
        circle,
        expenseStart,
        -expenseSweep,
        expensePaint,
        strokeWidth,
        capRadius,
      );
      _drawSegment(
        canvas,
        circle,
        incomeStart,
        -incomeSweep,
        incomePaint,
        strokeWidth,
        capRadius,
      );
    } else {
      canvas.drawArc(
        circle,
        -math.pi / 2,
        2 * math.pi,
        false,
        expenseShare == 1 ? expensePaint : incomePaint,
      );
    }
  }

  void _drawSegment(
    Canvas canvas,
    Rect circle,
    double startAngle,
    double sweepAngle,
    Paint paint,
    double strokeWidth,
    double capRadius,
  ) {
    canvas.drawArc(circle, startAngle, sweepAngle, false, paint);
    final radius = circle.width / 2;
    for (final angle in [startAngle, startAngle + sweepAngle]) {
      final endpoint = Offset(
        circle.center.dx + radius * math.cos(angle),
        circle.center.dy + radius * math.sin(angle),
      );
      canvas.save();
      canvas.translate(endpoint.dx, endpoint.dy);
      canvas.rotate(angle + math.pi / 2);
      final capRect = Rect.fromCenter(
        center: Offset.zero,
        width: capRadius * 2,
        height: strokeWidth,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(capRect, Radius.circular(capRadius)),
        Paint()
          ..color = paint.color
          ..isAntiAlias = true,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _BalanceDonutPainter oldDelegate) =>
      expenseShare != oldDelegate.expenseShare ||
      expenseColor != oldDelegate.expenseColor ||
      incomeColor != oldDelegate.incomeColor;
}

String _formatPercentage(double share) => '${(share * 100).round()}%';
