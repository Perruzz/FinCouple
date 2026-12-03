import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/common.dart';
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

  @override
  Widget build(BuildContext context) {
    final month = ref.watch(analyticsMonthProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analisi & Report'),
        actions: [
          FinanceDataBuilder(
            builder: (context, data) => IconButton(
              tooltip: 'Esporta',
              icon: const Icon(AppIcons.share),
              onPressed: () => showExportSheet(context, data, _scope),
            ),
          ),
        ],
      ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final report = ref.watch(monthlyReportProvider(month, _scope));
          final trend = ref.watch(monthTrendProvider(month, _scope));
          final deltas = ref.watch(macroareaDeltasProvider(month, _scope));
          if (report == null) return const LoadingView();
          final brightness = Theme.of(context).brightness;
          final fin = context.fin;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            children: [
              ScopeSwitcher(
                data: data,
                value: _scope,
                onChanged: (s) => setState(() => _scope = s),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () =>
                        ref.read(analyticsMonthProvider.notifier).previous(),
                    icon: const Icon(AppIcons.chevronLeft),
                  ),
                  Expanded(
                    child: Text(
                      Dates.month(month),
                      textAlign: TextAlign.center,
                      style: context.text.titleLarge,
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: Dates.isSameMonth(month, data.today)
                        ? null
                        : () =>
                              ref.read(analyticsMonthProvider.notifier).next(),
                    icon: const Icon(AppIcons.chevronRight),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GridView.count(
                padding: EdgeInsets.zero,
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.7,
                children: [
                  _Kpi(
                    label: 'Entrate',
                    icon: AppIcons.arrowDownLeft,
                    color: fin.positive,
                    child: MoneyText(
                      report.income,
                      decimals: false,
                      style: context.text.titleLarge,
                    ),
                  ),
                  _Kpi(
                    label: 'Uscite',
                    icon: AppIcons.arrowUpRight,
                    color: fin.negative,
                    child: MoneyText(
                      report.expenses,
                      decimals: false,
                      style: context.text.titleLarge,
                    ),
                  ),
                  _Kpi(
                    label: 'Risparmio',
                    icon: AppIcons.duoSavings,
                    color: context.colors.primary,
                    child: MoneyText(
                      report.net,
                      decimals: false,
                      colored: true,
                      style: context.text.titleLarge,
                    ),
                  ),
                  _Kpi(
                    label: 'Tasso di risparmio',
                    icon: AppIcons.percent,
                    color: fin.info,
                    child: Text(
                      report.income == 0
                          ? '—'
                          : Money.percent(report.savingsRate, decimals: 1),
                      style: context.text.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Spese fisse vs variabili',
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
                              'Fisse ${Money.formatRounded(report.fixedExpenses)} (${Money.percent(report.fixedRatio)})',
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
                              'Variabili ${Money.formatRounded(report.variableExpenses)}',
                              style: context.text.labelMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (report.invested > 0) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Investiti e accantonati: ${Money.formatRounded(report.invested)}',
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
                      'Dove finiscono i soldi',
                      style: context.text.titleSmall,
                    ),
                    Text(
                      'Quota di ogni macroarea sulle uscite e sul reddito del mese',
                      style: context.text.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    if (report.byMacroarea.isEmpty)
                      const EmptyState(
                        icon: AppIcons.duoLeaf,
                        title: 'Nessuna spesa in questo mese',
                        compact: true,
                      )
                    else ...[
                      SizedBox(
                        height: 220,
                        child: ChartReveal(
                          builder: (context, revealed) => PieChart(
                            PieChartData(
                              sectionsSpace: 3,
                              centerSpaceRadius: 58,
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
                                for (final (i, t) in report.byMacroarea.indexed)
                                  PieChartSectionData(
                                    value: t.amountCents.toDouble(),
                                    color: t.macroarea.colorFor(brightness),
                                    radius: revealed
                                        ? (i == _touched ? 46 : 36)
                                        : 4,
                                    title: t.shareOfExpenses >= 0.08
                                        ? Money.percent(t.shareOfExpenses)
                                        : '',
                                    titleStyle: context.text.labelSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black87,
                                        ),
                                  ),
                              ],
                            ),
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final (i, t) in report.byMacroarea.indexed)
                        _MacroRow(total: t, highlighted: i == _touched),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ultimi 6 mesi', style: context.text.titleSmall),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        LegendDot(color: fin.positive),
                        const SizedBox(width: 4),
                        Text('Entrate', style: context.text.labelSmall),
                        const SizedBox(width: 12),
                        LegendDot(color: fin.negative),
                        const SizedBox(width: 4),
                        Text('Uscite', style: context.text.labelSmall),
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
                        'Confronto con il mese precedente',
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
                        'Esercenti principali',
                        style: context.text.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      for (final m in report.topMerchants)
                        InfoRow(
                          label: '${m.name} (${m.count})',
                          value: Text(Money.format(m.amountCents)),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton.tonalIcon(
                onPressed: () => showExportSheet(context, data, _scope),
                icon: const Icon(AppIcons.download),
                label: const Text('Esporta CSV, Excel o PDF'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.label,
    required this.icon,
    required this.color,
    required this.child,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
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
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: child,
          ),
        ],
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  const _MacroRow({required this.total, required this.highlighted});

  final MacroareaTotal total;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color = total.macroarea.colorFor(Theme.of(context).brightness);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
      decoration: BoxDecoration(
        color: highlighted ? color.withValues(alpha: 0.15) : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              MacroareaIcon(macroarea: total.macroarea, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  total.macroarea.label,
                  style: context.text.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                Money.format(total.amountCents),
                style: context.text.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const SizedBox(width: 40),
              Expanded(
                child: AnimatedProgressBar(
                  value: total.shareOfExpenses,
                  color: color,
                  height: 6,
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 112,
                child: Text(
                  '${Money.percent(total.shareOfExpenses)} uscite · ${Money.percent(total.shareOfIncome)} reddito',
                  style: context.text.labelSmall,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ],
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
          Icon(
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
            Money.formatRounded(delta.current),
            style: context.text.labelLarge,
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 78,
            child: Align(
              alignment: Alignment.centerRight,
              child: pct == null
                  ? Text('nuova', style: context.text.labelMedium)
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

/// Bottom sheet di esportazione.
Future<void> showExportSheet(
  BuildContext context,
  FinanceData data,
  BudgetScope scope,
) {
  return showAppSheet<void>(
    context,
    builder: (_) => _ExportSheet(data: data, scope: scope),
  );
}

class _ExportSheet extends StatefulWidget {
  const _ExportSheet({required this.data, required this.scope});

  final FinanceData data;
  final BudgetScope scope;

  @override
  State<_ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends State<_ExportSheet> {
  ExportPeriod _period = ExportPeriod.lastThreeMonths;
  ExportFormat? _busy;

  Future<void> _print() async {
    try {
      await ExportService(
        widget.data,
        period: _period,
        scope: widget.scope,
      ).printPdf();
    } catch (e) {
      if (mounted) showSnack(context, 'Stampa non disponibile: $e');
    }
  }

  Future<void> _export(ExportFormat format) async {
    setState(() => _busy = format);
    try {
      await ExportService(
        widget.data,
        period: _period,
        scope: widget.scope,
      ).share(format);
      await Haptics.success();
    } catch (e) {
      if (mounted) showSnack(context, 'Esportazione non riuscita: $e');
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Esporta i dati', style: context.text.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Ambito: ${widget.data.scopeLabel(widget.scope)} · solo i dati che puoi vedere',
              style: context.text.bodySmall,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in ExportPeriod.values)
                  ChoiceChip(
                    label: Text(p.label),
                    selected: _period == p,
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
                onTap: _busy == null ? _print : null,
                child: Row(
                  children: [
                    Icon(AppIcons.print, color: context.colors.primary),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Anteprima e stampa PDF',
                            style: context.text.titleSmall,
                          ),
                          Text(
                            'Dialogo di stampa nativo (AirPrint / Android)',
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(AppIcons.chevronRight),
                  ],
                ),
              ),
            ),
            for (final (format, icon, description) in [
              (
                ExportFormat.csv,
                AppIcons.exportCsv,
                'Separatore ";" compatibile con Excel e Numbers',
              ),
              (
                ExportFormat.xlsx,
                AppIcons.exportExcel,
                'Fogli: Movimenti, Mensile, Macroaree, Obiettivi, Conti',
              ),
              (
                ExportFormat.pdf,
                AppIcons.exportPdf,
                'Report impaginato con KPI, macroaree e movimenti',
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  onTap: _busy == null ? () => _export(format) : null,
                  child: Row(
                    children: [
                      Icon(icon, color: context.colors.primary),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(format.label, style: context.text.titleSmall),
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
          ],
        ),
      ),
    );
  }
}
