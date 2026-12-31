import 'package:material_ui/material_ui.dart';

import '../models/calculation_record.dart';
import '../utils/formatters.dart';

/// Modal bottom sheet displaying full inputs and outputs for a saved estimate.
class CalculationDetailSheet extends StatelessWidget {
  const CalculationDetailSheet({
    super.key,
    required this.record,
    this.onReload,
    this.onDelete,
  });

  final CalculationRecord record;
  final VoidCallback? onReload;
  final VoidCallback? onDelete;

  static Future<void> show(
    BuildContext context, {
    required CalculationRecord record,
    VoidCallback? onReload,
    VoidCallback? onDelete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => CalculationDetailSheet(
        record: record,
        onReload: onReload,
        onDelete: onDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final input = record.input;
    final result = record.result;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              input.label,
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Saved ${Formatters.shortDate(record.createdAt)} • ${input.roofType.label}',
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _DetailRow(
              label: 'Roof area',
              value: Formatters.area(input.areaValue, input.areaUnit.symbol),
            ),
            _DetailRow(
              label: 'Annual rainfall',
              value: '${input.annualRainfallMm.round()} mm',
            ),
            _DetailRow(
              label: 'Runoff coefficient',
              value: Formatters.coefficient(result.effectiveCoefficient),
            ),
            const Divider(height: 24),
            _DetailRow(
              label: 'Annual harvest',
              value: Formatters.litersExact(result.annualHarvestLiters),
              highlight: true,
            ),
            _DetailRow(
              label: 'Monthly average',
              value: Formatters.litersExact(result.monthlyAverageLiters),
            ),
            _DetailRow(
              label: 'Recommended tank',
              value: Formatters.litersExact(result.recommendedTankLiters),
            ),
            if (result.daysOfSupply != null)
              _DetailRow(
                label: 'Estimated supply',
                value: '${result.daysOfSupply!.round()} days',
              ),
            const SizedBox(height: 20),
            Row(
              children: [
                if (onReload != null)
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onReload!();
                      },
                      icon: const Icon(Icons.replay),
                      label: const Text('Reload'),
                    ),
                  ),
                if (onReload != null && onDelete != null)
                  const SizedBox(width: 12),
                if (onDelete != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onDelete!();
                      },
                      icon: Icon(Icons.delete_outline, color: colors.error),
                      label: Text(
                        'Delete',
                        style: TextStyle(color: colors.error),
                      ),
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
              color: highlight ? colors.primary : colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
