import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import 'money_text.dart';

/// Ingresso animato dei grafici fl_chart: il primo frame disegna i dati "a
/// zero" (linee sulla base, barre e spicchi vuoti), il successivo quelli reali
/// e fl_chart interpola i due stati con la propria animazione implicita.
class ChartReveal extends StatefulWidget {
  const ChartReveal({super.key, required this.builder});

  final Widget Function(BuildContext context, bool revealed) builder;

  @override
  State<ChartReveal> createState() => _ChartRevealState();
}

class _ChartRevealState extends State<ChartReveal> {
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _revealed = true);
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _revealed || MediaQuery.disableAnimationsOf(context),
  );
}

/// Punto di una serie temporale in centesimi.
class SeriesPoint {
  const SeriesPoint(this.date, this.cents);

  final DateTime date;
  final int cents;
}

/// Grafico a linea con riempimento sfumato e tooltip in euro.
/// Con [secondary] disegna una seconda linea (es. scenario ottimistico).
class EuroLineChart extends StatelessWidget {
  const EuroLineChart({
    super.key,
    required this.points,
    this.secondary,
    this.primaryLabel,
    this.secondaryLabel,
    this.color,
    this.secondaryColor,
    this.height = 220,
    this.monthlyLabels = true,
    this.showZeroLine = false,
  });

  final List<SeriesPoint> points;
  final List<SeriesPoint>? secondary;
  final String? primaryLabel;
  final String? secondaryLabel;
  final Color? color;
  final Color? secondaryColor;
  final double height;
  final bool monthlyLabels;
  final bool showZeroLine;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return SizedBox(height: height);
    final c = color ?? context.colors.primary;
    final c2 = secondaryColor ?? context.fin.positive;
    final all = [...points, ...?secondary].map((p) => p.cents / 100).toList();
    var minY = all.reduce(math.min);
    var maxY = all.reduce(math.max);
    if (showZeroLine) {
      minY = math.min(minY, 0);
      maxY = math.max(maxY, 0);
    }
    final pad = math.max((maxY - minY) * 0.12, 50);
    minY -= pad;
    maxY += pad;
    final step = math.max(1, (points.length / 5).ceil());

    LineChartBarData line(
      List<SeriesPoint> series,
      Color col, {
      required bool revealed,
      bool fill = true,
      bool dashed = false,
    }) => LineChartBarData(
      spots: [
        for (var i = 0; i < series.length; i++)
          FlSpot(i.toDouble(), revealed ? series[i].cents / 100 : minY),
      ],
      isCurved: true,
      curveSmoothness: 0.22,
      preventCurveOverShooting: true,
      color: col,
      barWidth: 3,
      isStrokeCapRound: true,
      dashArray: dashed ? [6, 5] : null,
      dotData: FlDotData(show: series.length == 1),
      belowBarData: BarAreaData(
        show: fill,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [col.withValues(alpha: 0.28), col.withValues(alpha: 0.0)],
        ),
      ),
    );

    return SizedBox(
      height: height,
      child: ChartReveal(
        builder: (context, revealed) => LineChart(
          LineChartData(
            minY: minY,
            maxY: maxY,
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: (maxY - minY) / 4,
              getDrawingHorizontalLine: (_) => FlLine(
                color: context.colors.outline.withValues(alpha: 0.5),
                strokeWidth: 1,
                dashArray: [4, 4],
              ),
            ),
            borderData: FlBorderData(show: false),
            extraLinesData: showZeroLine
                ? ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: 0,
                        color: context.fin.negative.withValues(alpha: 0.6),
                        strokeWidth: 1.2,
                      ),
                    ],
                  )
                : const ExtraLinesData(),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 54,
                  interval: (maxY - minY) / 4,
                  getTitlesWidget: (value, meta) {
                    if (value == meta.min || value == meta.max) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      meta: meta,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          context.moneyCompact((value * 100).round()),
                          style: context.text.labelSmall,
                        ),
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 26,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final i = value.round();
                    if (i < 0 || i >= points.length || i % step != 0) {
                      return const SizedBox.shrink();
                    }
                    final d = points[i].date;
                    return SideTitleWidget(
                      meta: meta,
                      child: Text(
                        monthlyLabels ? Dates.monthOnly(d) : Dates.day(d),
                        style: context.text.labelSmall,
                      ),
                    );
                  },
                ),
              ),
            ),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => context.colors.inverseSurface,
                tooltipBorderRadius: BorderRadius.circular(12),
                getTooltipItems: (spots) {
                  final hasSecondary = secondary != null;
                  return [
                    for (var i = 0; i < spots.length; i++)
                      () {
                        final s = spots[i];
                        final idx = s.x.round().clamp(0, points.length - 1);
                        final dateStr = monthlyLabels
                            ? Dates.month(points[idx].date)
                            : Dates.day(points[idx].date);
                        final seriesLabel = hasSecondary
                            ? (s.barIndex == 0
                                  ? secondaryLabel
                                  : primaryLabel)
                            : primaryLabel;
                        final amount = context.money((s.y * 100).round());
                        final header = i == 0 ? '$dateStr\n' : '';
                        final body = seriesLabel != null
                            ? '$seriesLabel: $amount'
                            : amount;
                        return LineTooltipItem(
                          '$header$body',
                          context.text.labelMedium!.copyWith(
                            color: context.colors.onInverseSurface,
                          ),
                        );
                      }(),
                  ];
                },
              ),
            ),
            lineBarsData: [
              if (secondary != null)
                line(
                  secondary!,
                  c2,
                  revealed: revealed,
                  fill: false,
                  dashed: true,
                ),
              line(points, c, revealed: revealed),
            ],
          ),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
        ),
      ),
    );
  }
}

/// Barre affiancate entrate/uscite per mese.
class IncomeExpenseBarChart extends StatelessWidget {
  const IncomeExpenseBarChart({
    super.key,
    required this.months,
    required this.incomes,
    required this.expenses,
    this.height = 220,
  });

  final List<DateTime> months;
  final List<int> incomes;
  final List<int> expenses;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (months.isEmpty) return SizedBox(height: height);
    final maxCents = [...incomes, ...expenses].fold<int>(0, math.max);
    final maxValue = math.max(maxCents / 100, 10.0);
    final step = months.length > 6 ? 2 : 1;
    final fin = context.fin;
    return SizedBox(
      height: height,
      child: ChartReveal(
        builder: (context, revealed) => BarChart(
          BarChartData(
            maxY: maxValue * 1.15,
            alignment: BarChartAlignment.spaceAround,
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: maxValue / 3,
              getDrawingHorizontalLine: (_) => FlLine(
                color: context.colors.outline.withValues(alpha: 0.5),
                strokeWidth: 1,
                dashArray: [4, 4],
              ),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 54,
                  interval: maxValue / 3,
                  getTitlesWidget: (value, meta) => value == meta.max
                      ? const SizedBox.shrink()
                      : SideTitleWidget(
                          meta: meta,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              context.moneyCompact((value * 100).round()),
                              style: context.text.labelSmall,
                            ),
                          ),
                        ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= months.length || i % step != 0) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      meta: meta,
                      child: Text(
                        Dates.monthOnly(months[i]),
                        style: context.text.labelSmall,
                      ),
                    );
                  },
                ),
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => context.colors.inverseSurface,
                tooltipBorderRadius: BorderRadius.circular(12),
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  final monthLabel =
                      groupIndex >= 0 && groupIndex < months.length
                      ? '${Dates.month(months[groupIndex])}\n'
                      : '';
                  return BarTooltipItem(
                    '$monthLabel${rodIndex == 0 ? context.l10n.chartIncome : context.l10n.chartExpenses}: ${context.money((rod.toY * 100).round())}',
                    context.text.labelMedium!.copyWith(
                      color: context.colors.onInverseSurface,
                    ),
                  );
                },
              ),
            ),
            barGroups: [
              for (var i = 0; i < months.length; i++)
                BarChartGroupData(
                  x: i,
                  barsSpace: 4,
                  barRods: [
                    BarChartRodData(
                      toY: revealed ? incomes[i] / 100 : 0,
                      color: fin.positive,
                      width: 10,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    BarChartRodData(
                      toY: revealed ? expenses[i] / 100 : 0,
                      color: fin.negative.withValues(alpha: 0.8),
                      width: 10,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ],
                ),
            ],
          ),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
        ),
      ),
    );
  }
}
