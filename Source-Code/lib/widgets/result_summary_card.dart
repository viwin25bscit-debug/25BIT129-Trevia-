import 'package:material_ui/material_ui.dart';

import '../models/calculation_record.dart';
import '../utils/formatters.dart';

/// Highlighted summary card presenting rainwater harvest calculation results.
class ResultSummaryCard extends StatelessWidget {
  const ResultSummaryCard({
    super.key,
    required this.result,
    this.onSave,
    this.saveLabel = 'Save to history',
  });

  final CalculationResult result;
  final VoidCallback? onSave;
  final String saveLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ANNUAL HARVEST POTENTIAL',
              style: textTheme.labelSmall?.copyWith(
                color: colors.onPrimaryContainer.withValues(alpha: 0.78),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              Formatters.litersExact(result.annualHarvestLiters),
              style: textTheme.headlineMedium?.copyWith(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                _StatItem(
                  label: 'Monthly avg',
                  value: Formatters.liters(result.monthlyAverageLiters),
                  color: colors.onPrimaryContainer,
                ),
                _StatItem(
                  label: 'Suggested tank',
                  value: Formatters.liters(result.recommendedTankLiters),
                  color: colors.onPrimaryContainer,
                ),
                _StatItem(
                  label: 'Runoff factor',
                  value: Formatters.coefficient(result.effectiveCoefficient),
                  color: colors.onPrimaryContainer,
                ),
                if (result.daysOfSupply != null)
                  _StatItem(
                    label: 'Est. supply',
                    value: '${result.daysOfSupply!.round()} days',
                    color: colors.onPrimaryContainer,
                  ),
              ],
            ),
            if (onSave != null) ...[
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onSave,
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: Text(saveLabel),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: color.withValues(alpha: 0.72),
          ),
        ),
        Text(
          value,
          style: textTheme.titleSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
