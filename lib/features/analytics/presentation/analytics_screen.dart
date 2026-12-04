import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/services/app_lock.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/progress.dart';
import '../../../core/widgets/sheets.dart';
import '../application/analytics_providers.dart';
import '../data/export_service.dart';
import '../domain/analytics_engine.dart';

/// Report: KPI del mese, spese per macroarea (% sul reddito), confronto mese
/// su mese, rapporto fisse/variabili, tasso di risparmio ed export.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  BudgetScope _scope = BudgetScope.couple;
  int _touched = -1;

  void _openCategoryTransactions(Macroarea macro, DateTime month) {
    Haptics.light();
    final ym = '${month.year}-${month.month.toString().padLeft(2, '0')}';
    context.go('/transactions?macroarea=${macro.name}&month=$ym');
  }

  @override
  Widget build(BuildContext context) {
    final month = ref.watch(analyticsMonthProvider);
    final headerData = ref.watch(financeDataOrNullProvider);
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.analyticsScreenTitle),
        actions: [
          const PrivacyEyeButton(),
          if (headerData != null)
            IconButton(
              tooltip: l10n.exportTitle,
              icon: const Icon(AppIcons.share),
              onPressed: () => showExportSheet(
                context,
                headerData,
                _scope,
                focusMonth: month,
              ),
            ),
        ],
      ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final report = ref.watch(monthlyReportProvider(month, _scope));
          final comparison = ref.watch(
            monthlyComparisonProvider(month, _scope),
          );
          final insights = ref.watch(monthlyInsightsProvider(month, _scope));
          final budgets = ref.watch(
            categoryBudgetStatusesProvider(month, _scope),
          );
          final trend = ref.watch(monthTrendProvider(month, _scope));
          final deltas = ref.watch(macroareaDeltasProvider(month, _scope));
          if (report == null) return const LoadingView();
          final brightness = Theme.of(context).brightness;
          final fin = context.fin;
          final touchedTotal =
              _touched >= 0 && _touched < report.byMacroarea.length
              ? report.byMacroarea[_touched]
              : null;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            children: [
              ScopeSwitcher(
                data: data,
                value: _scope,
                onChanged: (s) => setState(() {
                  _scope = s;
                  _touched = -1;
                }),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton.filledTonal(
                    tooltip: l10n.calendarPrevMonth,
                    onPressed: () {
                      Haptics.selection();
                      setState(() => _touched = -1);
                      ref.read(analyticsMonthProvider.notifier).previous();
                    },
                    icon: const Icon(AppIcons.chevronLeft),
                  ),
                  Expanded(
                    child: Center(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          final picked = await pickMonth(
                            context,
                            initial: month,
                          );
                          if (picked != null && mounted) {
                            setState(() => _touched = -1);
                            ref
                                .read(analyticsMonthProvider.notifier)
                                .setMonth(picked);
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  Dates.month(month),
                                  textAlign: TextAlign.center,
                                  style: context.text.titleLarge,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                AppIcons.expand,
                                size: 16,
                                color: fin.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: l10n.calendarNextMonth,
                    onPressed: Dates.isSameMonth(month, data.today)
                        ? null
                        : () {
                            Haptics.selection();
                            setState(() => _touched = -1);
                            ref.read(analyticsMonthProvider.notifier).next();
                          },
                    icon: const Icon(AppIcons.chevronRight),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _Kpi(
                        label: l10n.chartIncome,
                        icon: AppIcons.arrowDownLeft,
                        color: fin.positive,
                        deltaText: _formatRatioDelta(
                          comparison?.incomeDeltaRatio,
                        ),
                        deltaColor: _ratioDeltaColor(
                          comparison?.incomeDeltaRatio,
                          higherIsGood: true,
                          fin: fin,
                        ),
                        child: MoneyText(
                          report.income,
                          decimals: false,
                          style: context.text.titleLarge,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Kpi(
                        label: l10n.chartExpenses,
                        icon: AppIcons.arrowUpRight,
                        color: fin.negative,
                        deltaText: _formatRatioDelta(
                          comparison?.expensesDeltaRatio,
                        ),
                        deltaColor: _ratioDeltaColor(
                          comparison?.expensesDeltaRatio,
                          higherIsGood: false,
                          fin: fin,
                        ),
                        child: MoneyText(
                          report.expenses,
                          decimals: false,
                          style: context.text.titleLarge,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _Kpi(
                        label: l10n.exportColSavings,
                        icon: AppIcons.duoSavings,
                        color: context.colors.primary,
                        deltaText: _formatRatioDelta(comparison?.netDeltaRatio),
                        deltaColor: _ratioDeltaColor(
                          comparison?.netDeltaRatio,
                          higherIsGood: true,
                          fin: fin,
                        ),
                        child: MoneyText(
                          report.net,
                          decimals: false,
                          colored: true,
                          style: context.text.titleLarge,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Kpi(
                        label: l10n.exportColSavingsRate,
                        icon: AppIcons.percent,
                        color: fin.info,
                        deltaText: _formatPpDelta(
                          comparison?.savingsRateDeltaPp,
                        ),
                        deltaColor: _ratioDeltaColor(
                          comparison?.savingsRateDeltaPp,
                          higherIsGood: true,
                          fin: fin,
                        ),
                        child: Text(
                          report.income == 0
                              ? '—'
                              : Money.percent(report.savingsRate, decimals: 1),
                          style: context.text.titleLarge,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (insights.isNotEmpty) ...[
                const SizedBox(height: 14),
                _InsightsCard(
                  insights: insights,
                  onTapMacroarea: (m) => _openCategoryTransactions(m, month),
                ),
              ],
              const SizedBox(height: 14),
              _CategoryBudgetsCard(
                data: data,
                scope: _scope,
                statuses: budgets,
                onTapMacroarea: (m) => _openCategoryTransactions(m, month),
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.analyticsFixedVsVariable,
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(height: 12),
                    SegmentedBar(
                      segments: [
                        (
                          report.fixedExpenses.toDouble(),
                          fin.negative.withValues(alpha: 0.8),
                        ),
                        (report.variableExpenses.toDouble(), fin.warning),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            LegendDot(
                              color: fin.negative.withValues(alpha: 0.8),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.analyticsFixedAmount(
                                context.moneyRounded(report.fixedExpenses),
                                Money.percent(report.fixedRatio),
                              ),
                              style: context.text.labelMedium,
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            LegendDot(color: fin.warning),
                            const SizedBox(width: 6),
                            Text(
                              l10n.analyticsVariableAmount(
                                context.moneyRounded(report.variableExpenses),
                              ),
                              style: context.text.labelMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (report.invested > 0) ...[
                      const SizedBox(height: 10),
                      Text(
                        l10n.analyticsInvested(
                          context.moneyRounded(report.invested),
                        ),
                        style: context.text.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.analyticsWhereMoneyGoes,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      l10n.analyticsWhereMoneyGoesHint,
                      style: context.text.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    if (report.byMacroarea.isEmpty)
                      EmptyState(
                        icon: AppIcons.duoLeaf,
                        title: l10n.analyticsNoExpenses,
                        compact: true,
                      )
                    else ...[
                      SizedBox(
                        height: 230,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            ChartReveal(
                              builder: (context, revealed) => PieChart(
                                PieChartData(
                                  sectionsSpace: 3,
                                  centerSpaceRadius: 64,
                                  startDegreeOffset: revealed ? -90 : -200,
                                  pieTouchData: PieTouchData(
                                    touchCallback: (event, response) {
                                      final index =
                                          response
                                              ?.touchedSection
                                              ?.touchedSectionIndex ??
                                          -1;
                                      if (event.isInterestedForInteractions &&
                                          index != _touched) {
                                        Haptics.selection();
                                        setState(() => _touched = index);
                                      }
                                    },
                                  ),
                                  sections: [
                                    for (final (i, t)
                                        in report.byMacroarea.indexed)
                                      () {
                                        final color = t.macroarea.colorFor(
                                          brightness,
                                        );
                                        final onSlice =
                                            color.computeLuminance() > 0.42
                                            ? const Color(0xFF1A1A1A)
                                            : Colors.white;
                                        return PieChartSectionData(
                                          value: t.amountCents.toDouble(),
                                          color: color,
                                          radius: revealed
                                              ? (i == _touched ? 44 : 35)
                                              : 4,
                                          title: t.shareOfExpenses >= 0.09
                                              ? Money.percent(t.shareOfExpenses)
                                              : '',
                                          titleStyle: context.text.labelSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: onSlice,
                                              ),
                                        );
                                      }(),
                                  ],
                                ),
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeOutCubic,
                              ),
                            ),
                            SizedBox(
                              width: 112,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    touchedTotal?.macroarea.shortLabel ??
                                        l10n.analyticsTotalSpent,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: context.text.labelSmall?.copyWith(
                                      color: fin.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: MoneyText(
                                      touchedTotal?.amountCents ??
                                          report.expenses,
                                      decimals: false,
                                      style: context.text.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (touchedTotal != null)
                                    Text(
                                      Money.percent(
                                        touchedTotal.shareOfExpenses,
                                      ),
                                      style: context.text.labelSmall?.copyWith(
                                        color: touchedTotal.macroarea.colorFor(
                                          brightness,
                                        ),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.analyticsTapCategoryHint,
                        style: context.text.labelSmall?.copyWith(
                          color: fin.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final (i, t) in report.byMacroarea.indexed)
                        _MacroRow(
                          total: t,
                          highlighted: i == _touched,
                          onSelect: () {
                            Haptics.selection();
                            setState(() => _touched = _touched == i ? -1 : i);
                          },
                          onDrillDown: () =>
                              _openCategoryTransactions(t.macroarea, month),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.analyticsLastSixMonths,
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        LegendDot(color: fin.positive),
                        const SizedBox(width: 4),
                        Text(l10n.chartIncome, style: context.text.labelSmall),
                        const SizedBox(width: 12),
                        LegendDot(color: fin.negative),
                        const SizedBox(width: 4),
                        Text(
                          l10n.chartExpenses,
                          style: context.text.labelSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    IncomeExpenseBarChart(
                      months: [for (final t in trend) t.month],
                      incomes: [for (final t in trend) t.income],
                      expenses: [for (final t in trend) t.expenses],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (deltas.isNotEmpty)
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.analyticsVsPrevious,
                        style: context.text.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      for (final d in deltas) _DeltaRow(delta: d),
                    ],
                  ),
                ),
              if (report.topMerchants.isNotEmpty) ...[
                const SizedBox(height: 14),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.analyticsTopMerchants,
                        style: context.text.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      for (final m in report.topMerchants)
                        InfoRow(
                          label: '${m.name} (${m.count})',
                          value: Text(context.money(m.amountCents)),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton.tonalIcon(
                onPressed: () =>
                    showExportSheet(context, data, _scope, focusMonth: month),
                icon: const Icon(AppIcons.download),
                label: Text(l10n.dataExportTitle),
              ),
            ],
          );
        },
      ),
    );
  }

  String? _formatRatioDelta(double? ratio) {
    if (ratio == null || ratio.abs() < 0.005) return null;
    final sign = ratio > 0 ? '+' : '−';
    final pct = Money.percent(ratio.abs());
    return context.l10n.insightVsPrevMonth('$sign$pct');
  }

  String? _formatPpDelta(double? pp) {
    if (pp == null || pp.abs() < 0.005) return null;
    final sign = pp > 0 ? '+' : '−';
    final val = (pp.abs() * 100).toStringAsFixed(1);
    return context.l10n.insightVsPrevMonth('$sign$val pp');
  }

  Color? _ratioDeltaColor(
    double? delta, {
    required bool higherIsGood,
    required FinColors fin,
  }) {
    if (delta == null || delta.abs() < 0.005) return null;
    final good = higherIsGood ? delta > 0 : delta < 0;
    return good ? fin.positive : fin.negative;
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.label,
    required this.icon,
    required this.color,
    required this.child,
    this.deltaText,
    this.deltaColor,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Widget child;
  final String? deltaText;
  final Color? deltaColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon(icon, size: 17, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelMedium?.copyWith(
                    color: context.fin.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: child,
          ),
          if (deltaText != null) ...[
            const SizedBox(height: 4),
            Text(
              deltaText!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall?.copyWith(
                color: deltaColor ?? context.fin.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InsightsCard extends StatelessWidget {
  const _InsightsCard({
    required this.insights,
    required this.onTapMacroarea,
  });

  final List<SmartInsight> insights;
  final ValueChanged<Macroarea> onTapMacroarea;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.insightsSectionTitle, style: context.text.titleSmall),
          const SizedBox(height: 8),
          for (final (i, insight) in insights.indexed) ...[
            if (i > 0) const Divider(height: 16),
            _InsightRow(
              insight: insight,
              onTap: insight.macroarea == null
                  ? null
                  : () => onTapMacroarea(insight.macroarea!),
            ),
          ],
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({required this.insight, this.onTap});

  final SmartInsight insight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fin = context.fin;
    final m = insight.macroarea;
    final (title, body, tint, icon) = switch (insight.kind) {
      InsightKind.budgetExceeded => (
        l10n.reminderBudgetExceededTitle(m?.shortLabel ?? ''),
        l10n.reminderBudgetMessage(
          context.moneyRounded(insight.amountCents),
          context.moneyRounded(insight.baselineCents),
        ),
        fin.negative,
        m?.icon ?? AppIcons.duoWarning,
      ),
      InsightKind.budgetNear => (
        l10n.reminderBudgetNearTitle(m?.shortLabel ?? ''),
        l10n.reminderBudgetMessage(
          context.moneyRounded(insight.amountCents),
          context.moneyRounded(insight.baselineCents),
        ),
        fin.warning,
        m?.icon ?? AppIcons.duoWarning,
      ),
      InsightKind.categorySpike => (
        l10n.insightCategorySpikeTitle(m?.shortLabel ?? ''),
        l10n.insightCategorySpikeBody(
          context.moneyRounded(insight.amountCents - insight.baselineCents),
          context.moneyRounded(insight.baselineCents),
        ),
        fin.negative,
        m?.icon ?? AppIcons.duoWarning,
      ),
      InsightKind.categorySaved => (
        l10n.insightCategorySavedTitle(m?.shortLabel ?? ''),
        l10n.insightCategorySavedBody(
          context.moneyRounded(insight.baselineCents - insight.amountCents),
          context.moneyRounded(insight.baselineCents),
        ),
        fin.positive,
        m?.icon ?? AppIcons.duoLeaf,
      ),
      InsightKind.savingsRateUp => (
        l10n.insightSavingsUpTitle,
        l10n.insightSavingsUpBody((insight.ratio * 100).toStringAsFixed(1)),
        fin.positive,
        AppIcons.duoTrendUp,
      ),
      InsightKind.savingsRateDown => (
        l10n.insightSavingsDownTitle,
        l10n.insightSavingsDownBody((insight.ratio * 100).toStringAsFixed(1)),
        fin.warning,
        AppIcons.duoWarning,
      ),
    };

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            IconBadge(icon: icon, tint: tint, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleSmall),
                  Text(
                    body,
                    style: context.text.bodySmall?.copyWith(
                      color: fin.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(AppIcons.chevronRight, size: 18, color: fin.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _CategoryBudgetsCard extends StatelessWidget {
  const _CategoryBudgetsCard({
    required this.data,
    required this.scope,
    required this.statuses,
    required this.onTapMacroarea,
  });

  final FinanceData data;
  final BudgetScope scope;
  final List<CategoryBudgetStatus> statuses;
  final ValueChanged<Macroarea> onTapMacroarea;

  bool get _canEdit {
    if (scope == BudgetScope.couple) return true;
    return data.partnerForScope(scope)?.id == data.me.id;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fin = context.fin;
    final brightness = Theme.of(context).brightness;
    final overCount = statuses.where((s) => s.isExceeded).length;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.budgetsSectionTitle,
                      style: context.text.titleSmall,
                    ),
                    if (statuses.isNotEmpty)
                      Text(
                        overCount > 0
                            ? l10n.budgetsSummaryOver(overCount)
                            : l10n.budgetsSummaryOnTrack,
                        style: context.text.labelSmall?.copyWith(
                          color: overCount > 0 ? fin.negative : fin.positive,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                if (_canEdit)
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                    ),
                    onPressed: () =>
                        _showCategoryBudgetSheet(context, data, scope: scope),
                    child: FittedIconLabel(
                      icon: AppIcons.add,
                      label: l10n.budgetsAdd,
                      iconSize: 16,
                    ),
                  ),
              ],
            ),
          ),
          if (statuses.isEmpty) ...[
            const SizedBox(height: 8),
            MutedBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.budgetsEmptyTitle, style: context.text.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    l10n.budgetsEmptyMessage,
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 10),
            for (final (i, status) in statuses.indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Haptics.light();
                  if (_canEdit) {
                    _showCategoryBudgetSheet(
                      context,
                      data,
                      scope: scope,
                      existing: status.budget,
                    );
                  } else {
                    onTapMacroarea(status.macroarea);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          MacroareaIcon(macroarea: status.macroarea, size: 30),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    status.macroarea.shortLabel,
                                    style: context.text.titleSmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (status.budget.isPrivate) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    AppIcons.lock,
                                    size: 13,
                                    color: fin.textSecondary,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.budgetsOfLimit(
                              context.moneyRounded(status.spentCents),
                              context.moneyRounded(status.limitCents),
                            ),
                            style: context.text.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      AnimatedProgressBar(
                        value: status.ratio.clamp(0.0, 1.0),
                        color: status.isExceeded
                            ? fin.negative
                            : status.isWarning
                            ? fin.warning
                            : status.macroarea.colorFor(brightness),
                        height: 6,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        status.isExceeded
                            ? l10n.budgetsOver(
                                context.moneyRounded(-status.remainingCents),
                              )
                            : l10n.budgetsRemaining(
                                context.moneyRounded(status.remainingCents),
                              ),
                        style: context.text.labelSmall?.copyWith(
                          color: status.isExceeded
                              ? fin.negative
                              : status.isWarning
                              ? fin.warning
                              : fin.textSecondary,
                          fontWeight: status.isExceeded || status.isWarning
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

Future<void> _showCategoryBudgetSheet(
  BuildContext context,
  FinanceData data, {
  required BudgetScope scope,
  CategoryBudget? existing,
}) {
  return showAppSheet<void>(
    context,
    builder: (_) =>
        _CategoryBudgetSheet(data: data, scope: scope, existing: existing),
  );
}

class _CategoryBudgetSheet extends ConsumerStatefulWidget {
  const _CategoryBudgetSheet({
    required this.data,
    required this.scope,
    this.existing,
  });

  final FinanceData data;
  final BudgetScope scope;
  final CategoryBudget? existing;

  @override
  ConsumerState<_CategoryBudgetSheet> createState() =>
      _CategoryBudgetSheetState();
}

class _CategoryBudgetSheetState extends ConsumerState<_CategoryBudgetSheet> {
  late Macroarea? _selected;
  late int _limitCents = widget.existing?.monthlyLimitCents ?? 30000;
  late bool _isPrivate = widget.existing?.isPrivate ?? false;
  bool _saving = false;

  bool get _isCouple => widget.scope == BudgetScope.couple;
  String? get _ownerId => _isCouple ? null : widget.data.me.id;

  late final List<Macroarea> _available = () {
    if (widget.existing != null) {
      final m = widget.existing!.macroarea;
      return m == null ? const <Macroarea>[] : [m];
    }
    final used = {
      for (final b in widget.data.categoryBudgetsForScope(widget.scope))
        if (b.macroarea != null) b.macroarea!,
    };
    return Macroarea.values.where((m) => !used.contains(m)).toList();
  }();

  @override
  void initState() {
    super.initState();
    _selected = widget.existing?.macroarea ?? _available.firstOrNull;
  }

  Future<void> _save() async {
    final macro = _selected;
    if (macro == null || _limitCents <= 0) {
      await Haptics.error();
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    final id =
        widget.existing?.id ??
        Ids.categoryBudget(widget.data.couple.id, macro.name, ownerId: _ownerId);
    final budget = CategoryBudget(
      id: id,
      coupleId: widget.data.couple.id,
      ownerId: _ownerId,
      category: macro.name,
      monthlyLimitCents: _limitCents,
      isPrivate: _isCouple ? false : _isPrivate,
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );
    await ref.read(financeRepositoryProvider).saveCategoryBudget(budget);
    await Haptics.success();
    if (!mounted) return;
    Navigator.of(context).pop();
    showSnack(context, context.l10n.budgetsSaved);
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    setState(() => _saving = true);
    await Haptics.medium();
    await ref.read(financeRepositoryProvider).deleteCategoryBudget(existing);
    if (!mounted) return;
    Navigator.of(context).pop();
    showSnack(context, context.l10n.budgetsDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brightness = Theme.of(context).brightness;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              title: widget.existing == null
                  ? l10n.budgetsAdd
                  : l10n.budgetsEdit,
              subtitle: _isCouple
                  ? l10n.budgetsScopeCouple
                  : l10n.budgetsScopePersonal,
            ),
            if (_available.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(l10n.budgetsAllUsed, style: context.text.bodyMedium),
              )
            else ...[
              if (widget.existing == null) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in _available)
                      ChoiceChip(
                        avatar: AppIcon(
                          m.icon,
                          size: 16,
                          color: m.colorFor(brightness),
                        ),
                        label: Text(m.shortLabel),
                        selected: _selected == m,
                        onSelected: (_) {
                          Haptics.selection();
                          setState(() => _selected = m);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ] else if (_selected != null) ...[
                Row(
                  children: [
                    MacroareaIcon(macroarea: _selected, size: 36),
                    const SizedBox(width: 10),
                    Text(_selected!.label, style: context.text.titleMedium),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              EuroField(
                label: l10n.budgetsMonthlyLimit,
                initialCents: _limitCents,
                onChanged: (c) => setState(() => _limitCents = c ?? 0),
              ),
              if (!_isCouple) ...[
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _isPrivate,
                  title: Text(l10n.budgetsPrivateTitle),
                  subtitle: Text(l10n.budgetsPrivateSubtitle),
                  onChanged: (v) {
                    Haptics.selection();
                    setState(() => _isPrivate = v);
                  },
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  if (widget.existing != null) ...[
                    OutlinedButton(
                      onPressed: _saving ? null : _delete,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.fin.negative,
                      ),
                      child: FittedIconLabel(
                        icon: AppIcons.delete,
                        label: l10n.commonDelete,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving || _limitCents <= 0 ? null : _save,
                      child: Text(l10n.commonSave),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  const _MacroRow({
    required this.total,
    required this.highlighted,
    required this.onSelect,
    required this.onDrillDown,
  });

  final MacroareaTotal total;
  final bool highlighted;
  final VoidCallback onSelect;
  final VoidCallback onDrillDown;

  @override
  Widget build(BuildContext context) {
    final color = total.macroarea.colorFor(Theme.of(context).brightness);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onSelect,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: highlighted ? color.withValues(alpha: 0.14) : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              children: [
                MacroareaIcon(macroarea: total.macroarea, size: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        total.macroarea.label,
                        style: context.text.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        context.l10n.analyticsShares(
                          Money.percent(total.shareOfExpenses),
                          Money.percent(total.shareOfIncome),
                        ),
                        style: context.text.labelSmall?.copyWith(
                          color: context.fin.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  context.money(total.amountCents),
                  style: context.text.titleSmall,
                ),
                IconButton(
                  tooltip: context.l10n.analyticsTapCategoryHint,
                  visualDensity: VisualDensity.compact,
                  onPressed: onDrillDown,
                  icon: Icon(
                    AppIcons.chevronRight,
                    size: 18,
                    color: context.fin.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 42, right: 8),
              child: AnimatedProgressBar(
                value: total.shareOfExpenses,
                color: color,
                height: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeltaRow extends StatelessWidget {
  const _DeltaRow({required this.delta});

  final MacroareaDelta delta;

  @override
  Widget build(BuildContext context) {
    final up = delta.delta > 0;
    final color = up ? context.fin.negative : context.fin.positive;
    final pct = delta.percent;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          AppIcon(
            delta.macroarea.icon,
            size: 18,
            color: delta.macroarea.colorFor(Theme.of(context).brightness),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              delta.macroarea.shortLabel,
              style: context.text.bodyMedium,
            ),
          ),
          Text(
            context.moneyRounded(delta.current),
            style: context.text.labelLarge,
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 78,
            child: Align(
              alignment: Alignment.centerRight,
              child: pct == null
                  ? Text(
                      context.l10n.analyticsNew,
                      style: context.text.labelMedium,
                    )
                  : TrendText(
                      up: up,
                      text: Money.percent(pct.abs()),
                      color: delta.delta == 0
                          ? context.colors.onSurface
                          : color,
                      style: context.text.labelMedium,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet di esportazione e Report PDF mensile di coppia (100% locale).
Future<void> showExportSheet(
  BuildContext context,
  FinanceData data,
  BudgetScope scope, {
  DateTime? focusMonth,
}) {
  return showAppSheet<void>(
    context,
    builder: (_) =>
        _ExportSheet(data: data, scope: scope, focusMonth: focusMonth),
  );
}

class _ExportSheet extends StatefulWidget {
  const _ExportSheet({
    required this.data,
    required this.scope,
    this.focusMonth,
  });

  final FinanceData data;
  final BudgetScope scope;
  final DateTime? focusMonth;

  @override
  State<_ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends State<_ExportSheet> {
  late ExportPeriod _period = widget.focusMonth != null
      ? ExportPeriod.selectedMonth
      : ExportPeriod.lastThreeMonths;
  ExportFormat? _busy;
  bool _printing = false;

  bool get _isBusy => _busy != null || _printing;

  DateTime get _reportMonth =>
      Dates.startOfMonth(widget.focusMonth ?? widget.data.today);

  /// Dialoghi di stampa e condivisione possono mettere l'app in pausa: al
  /// ritorno il blocco biometrico non deve scattare.
  AppLock get _lock =>
      ProviderScope.containerOf(context).read(appLockProvider.notifier);

  Future<void> _print({ExportPeriod? periodOverride}) async {
    setState(() => _printing = true);
    try {
      await _lock.suspendWhile(
        () => ExportService(
          widget.data,
          period: periodOverride ?? _period,
          scope: widget.scope,
          focusMonth: _reportMonth,
        ).printPdf(),
      );
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.exportPrintFailed('$e'));
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  Future<void> _export(
    ExportFormat format,
    BuildContext tileContext, {
    ExportPeriod? periodOverride,
  }) async {
    // Su iPad il foglio di condivisione va ancorato al pulsante premuto.
    final box = tileContext.findRenderObject() as RenderBox?;
    final origin = box == null || !box.hasSize
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    setState(() => _busy = format);
    try {
      await _lock.suspendWhile(
        () => ExportService(
          widget.data,
          period: periodOverride ?? _period,
          scope: widget.scope,
          focusMonth: _reportMonth,
        ).share(format, origin: origin),
      );
      await Haptics.success();
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.exportFailed('$e'));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final periods = [
      if (widget.focusMonth != null &&
          !Dates.isSameMonth(widget.focusMonth!, widget.data.today))
        ExportPeriod.selectedMonth,
      ExportPeriod.currentMonth,
      ExportPeriod.lastThreeMonths,
      ExportPeriod.currentYear,
      ExportPeriod.all,
    ];
    final activePeriod = periods.contains(_period)
        ? _period
        : ExportPeriod.currentMonth;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              title: l10n.exportTitle,
              subtitle: l10n.exportScope(
                widget.data.scopeLabel(widget.scope),
              ),
            ),
            HeroCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const IconBadge(icon: AppIcons.exportPdf, size: 38),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.pdfMonthlyTitle,
                              style: context.text.titleSmall,
                            ),
                            Text(
                              l10n.pdfMonthlySubtitle(
                                Dates.month(_reportMonth),
                              ),
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isBusy
                              ? null
                              : () => _print(
                                  periodOverride: ExportPeriod.selectedMonth,
                                ),
                          child: FittedIconLabel(
                            icon: AppIcons.print,
                            label: l10n.pdfMonthlyPreview,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Builder(
                          builder: (btnCtx) => FilledButton(
                            onPressed: _isBusy
                                ? null
                                : () => _export(
                                    ExportFormat.pdf,
                                    btnCtx,
                                    periodOverride: ExportPeriod.selectedMonth,
                                  ),
                            child: FittedIconLabel(
                              icon: AppIcons.share,
                              label: l10n.pdfMonthlyShare,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in periods)
                  ChoiceChip(
                    label: Text(p.labelFor(_reportMonth)),
                    selected: activePeriod == p,
                    onSelected: (_) {
                      Haptics.selection();
                      setState(() => _period = p);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: _isBusy ? null : _print,
                child: Row(
                  children: [
                    Icon(AppIcons.print, color: context.colors.primary),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.exportPrint,
                            style: context.text.titleSmall,
                          ),
                          Text(
                            context.l10n.exportPrintHint,
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (_printing)
                      const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      const Icon(AppIcons.chevronRight),
                  ],
                ),
              ),
            ),
            for (final (format, icon, description) in [
              (
                ExportFormat.csv,
                AppIcons.exportCsv,
                context.l10n.exportCsvHint,
              ),
              (
                ExportFormat.xlsx,
                AppIcons.exportExcel,
                context.l10n.exportXlsxHint,
              ),
              (
                ExportFormat.pdf,
                AppIcons.exportPdf,
                context.l10n.exportPdfHint,
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Builder(
                  builder: (tileContext) => AppCard(
                    onTap: _isBusy ? null : () => _export(format, tileContext),
                    child: Row(
                      children: [
                        Icon(icon, color: context.colors.primary),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                format.label,
                                style: context.text.titleSmall,
                              ),
                              Text(description, style: context.text.bodySmall),
                            ],
                          ),
                        ),
                        if (_busy == format)
                          const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          const Icon(AppIcons.share),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
