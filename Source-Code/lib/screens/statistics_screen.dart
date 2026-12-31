import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/plantation_record.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/plantation_analytics.dart';
import '../widgets/app_state_views.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/metric_card.dart';
import 'plantation_records_screen.dart';

/// Displays live planting totals, tree health breakdown donut chart,
/// 6-month planting progress bar chart, and top species ranking from
/// locally saved TREVIA data.
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key, this.storage, this.referenceDate});

  final LocalStorageService? storage;
  final DateTime? referenceDate;

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late PlantationAnalytics _analytics;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  void _loadAnalytics() {
    final storage = widget.storage;
    final records = storage?.loadPlantationRecords() ?? const [];
    final quantities = storage?.loadPlantingQuantities() ?? const {};
    final favourites = storage?.loadFavouriteTreeIds() ?? const {};
    final registrations = storage?.loadEventRegistrations() ?? const [];
    final registeredEventIds = registrations.map((r) => r.eventId).toSet();

    _analytics = PlantationAnalytics.compute(
      records: records,
      plantingQuantities: quantities,
      favouriteTreeIds: favourites,
      registeredEventIds: registeredEventIds,
      referenceDate: widget.referenceDate,
    );
  }

  void _refresh() {
    setState(_loadAnalytics);
  }

  Future<void> _openPlantationRecords() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlantationRecordsScreen(storage: widget.storage),
      ),
    );
    if (mounted) {
      _refresh();
    }
  }

  String _formatCo2(int kg) {
    if (kg >= 1000) {
      return '${(kg / 1000).toStringAsFixed(1)} t';
    }
    return '$kg kg';
  }

  Color _colorForStatus(GrowthStatus status, ColorScheme colors) {
    return switch (status) {
      GrowthStatus.planned => colors.outline,
      GrowthStatus.newlyPlanted => AppTheme.softLeafGreen,
      GrowthStatus.growing => AppTheme.leafGreen,
      GrowthStatus.healthy => colors.primary,
      GrowthStatus.needsAttention => colors.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final stats = _analytics;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics & Charts'),
        actions: [
          IconButton(
            tooltip: 'Refresh statistics',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const _SectionTitle(
            title: 'Planting Totals',
            subtitle: 'Computed live from your saved local records',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: 'Trees Planted',
                  value: '${stats.totalTreesPlanted}',
                  subtitle: '${stats.uniqueSpeciesCount} species logged',
                  icon: Icons.park_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  label: 'Healthy Rate',
                  value: '${stats.healthyRatePercent.round()}%',
                  subtitle: '${stats.healthyCount} healthy trees',
                  icon: Icons.verified_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: 'Est. CO₂ / year',
                  value: _formatCo2(stats.estimatedCo2Kg),
                  subtitle: 'Annual offset',
                  icon: Icons.cloud_done_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  label: 'Planned Saplings',
                  value: '${stats.plannedSaplings}',
                  subtitle: '${stats.favouriteCount} favourites',
                  icon: Icons.playlist_add_check_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: _CompactCounter(
                      label: 'Saved Records',
                      value: '${stats.totalRecords}',
                    ),
                  ),
                  const SizedBox(
                    height: 28,
                    child: VerticalDivider(width: 1),
                  ),
                  Expanded(
                    child: _CompactCounter(
                      label: 'Registered Events',
                      value: '${stats.registeredEventsCount}',
                    ),
                  ),
                  const SizedBox(
                    height: 28,
                    child: VerticalDivider(width: 1),
                  ),
                  Expanded(
                    child: _CompactCounter(
                      label: 'Need Attention',
                      value: '${stats.attentionCount}',
                      valueColor:
                          stats.attentionCount > 0 ? colors.error : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (!stats.hasRecords)
            Card(
              child: EmptyStateView(
                icon: Icons.bar_chart_rounded,
                title: 'No saved plantation records yet',
                message:
                    'Add plantation records to unlock live tree health and monthly progress charts.',
                actionLabel: 'Add Plantation Record',
                onAction: _openPlantationRecords,
              ),
            )
          else ...[
            const _SectionTitle(
              title: 'Tree Health Breakdown',
              subtitle: 'Distribution across all 5 growth statuses',
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    SizedBox(
                      height: 168,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(168, 168),
                            painter: _HealthDonutPainter(
                              segments: GrowthStatus.values
                                  .map(
                                    (status) => _DonutSegment(
                                      value: (stats.statusBreakdown[status] ??
                                              0)
                                          .toDouble(),
                                      color: _colorForStatus(status, colors),
                                    ),
                                  )
                                  .toList(),
                              trackColor: colors.surfaceContainer,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${stats.totalTreesPlanted}',
                                style: textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                'trees',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    ...GrowthStatus.values.map((status) {
                      final count = stats.statusBreakdown[status] ?? 0;
                      final pct = stats.totalTreesPlanted == 0
                          ? 0
                          : ((count / stats.totalTreesPlanted) * 100).round();
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: _colorForStatus(status, colors),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                status.label,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '$count ($pct%)',
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const _SectionTitle(
              title: 'Monthly Progress',
              subtitle: 'Trees logged across the last 6 months',
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  children: [
                    SizedBox(
                      height: 170,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _MonthlyBarChartPainter(
                          points: stats.monthlyTotals,
                          peakColor: colors.primary,
                          barColor: colors.tertiary,
                          trackColor: colors.surfaceContainer,
                          labelColor: colors.onSurfaceVariant,
                          valueColor: colors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: stats.monthlyTotals
                          .map(
                            (point) => Expanded(
                              child: Text(
                                point.label,
                                textAlign: TextAlign.center,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            if (stats.topSpecies.isNotEmpty) ...[
              const SizedBox(height: 24),
              const _SectionTitle(
                title: 'Top Species',
                subtitle: 'Most planted tree species in your records',
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: stats.topSpecies.map((entry) {
                      final ratio = stats.totalTreesPlanted == 0
                          ? 0.0
                          : entry.value / stats.totalTreesPlanted;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${entry.value} trees',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 8,
                                backgroundColor: colors.surfaceContainer,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(
          subtitle,
          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _CompactCounter extends StatelessWidget {
  const _CompactCounter({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: valueColor ?? colors.onSurface,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _DonutSegment {
  const _DonutSegment({required this.value, required this.color});

  final double value;
  final Color color;
}

class _HealthDonutPainter extends CustomPainter {
  const _HealthDonutPainter({
    required this.segments,
    required this.trackColor,
  });

  final List<_DonutSegment> segments;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final total = segments.fold<double>(0, (sum, seg) => sum + seg.value);
    final strokeWidth = 22.0;
    final rect = Offset(strokeWidth / 2, strokeWidth / 2) &
        Size(size.width - strokeWidth, size.height - strokeWidth);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawOval(rect, trackPaint);

    if (total <= 0) {
      return;
    }

    var startAngle = -math.pi / 2;
    const gap = 0.04;
    final activeCount = segments.where((s) => s.value > 0).length;

    for (final segment in segments) {
      if (segment.value <= 0) {
        continue;
      }
      final rawSweep = (segment.value / total) * math.pi * 2;
      final sweep = activeCount > 1 ? math.max(0.02, rawSweep - gap) : rawSweep;
      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += rawSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _HealthDonutPainter oldDelegate) {
    return oldDelegate.segments != segments ||
        oldDelegate.trackColor != trackColor;
  }
}

class _MonthlyBarChartPainter extends CustomPainter {
  const _MonthlyBarChartPainter({
    required this.points,
    required this.peakColor,
    required this.barColor,
    required this.trackColor,
    required this.labelColor,
    required this.valueColor,
  });

  final List<MonthlyPlantingPoint> points;
  final Color peakColor;
  final Color barColor;
  final Color trackColor;
  final Color labelColor;
  final Color valueColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) {
      return;
    }
    const topLabelPadding = 22.0;
    const bottomBaselinePadding = 6.0;
    final chartHeight = size.height - topLabelPadding - bottomBaselinePadding;
    final baselineY = size.height - bottomBaselinePadding;
    final maxValue = points.fold<int>(
      0,
      (prev, item) => math.max(prev, item.treesCount),
    );

    final axisPaint = Paint()
      ..color = labelColor.withValues(alpha: 0.3)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, baselineY),
      Offset(size.width, baselineY),
      axisPaint,
    );

    final slotWidth = size.width / points.length;
    final barWidth = math.min(34.0, slotWidth * 0.56);

    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      final centerX = slotWidth * i + slotWidth / 2;
      final left = centerX - barWidth / 2;

      // Background column track.
      final trackRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, topLabelPadding, barWidth, chartHeight),
        const Radius.circular(8),
      );
      canvas.drawRRect(trackRect, Paint()..color = trackColor);

      if (point.treesCount > 0 && maxValue > 0) {
        final fraction = point.treesCount / maxValue;
        final barHeight = math.max(10.0, chartHeight * fraction);
        final topY = baselineY - barHeight;
        final isPeak = point.treesCount == maxValue;
        final barRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(left, topY, barWidth, barHeight),
          const Radius.circular(8),
        );
        canvas.drawRRect(
          barRect,
          Paint()..color = isPeak ? peakColor : barColor,
        );

        final textPainter = TextPainter(
          text: TextSpan(
            text: '${point.treesCount}',
            style: TextStyle(
              color: valueColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        textPainter.paint(
          canvas,
          Offset(centerX - textPainter.width / 2, topY - textPainter.height - 4),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MonthlyBarChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.peakColor != peakColor ||
        oldDelegate.barColor != barColor ||
        oldDelegate.trackColor != trackColor;
  }
}
