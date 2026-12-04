import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/utils/dates.dart';
import '../domain/forecast_engine.dart';

part 'forecast_providers.g.dart';

@riverpod
ForecastEngine? forecastEngine(Ref ref) {
  final data = ref.watch(financeDataOrNullProvider);
  return data == null ? null : ForecastEngine(data);
}

/// Indicatori "Liquidità reale disponibile" (io, partner, cointestato).
@riverpod
List<LiquidityIndicator> liquidityIndicators(Ref ref) {
  final engine = ref.watch(forecastEngineProvider);
  final horizon = ref.watch(
    settingsControllerProvider.select((s) => s.liquidityHorizonDays),
  );
  return engine?.liquidityIndicators(horizonDays: horizon) ?? const [];
}

/// Eventi del calendario raggruppati per giorno per il mese visibile
/// (con una settimana di margine per le celle dei mesi adiacenti).
@riverpod
Map<DateTime, List<CalendarEvent>> calendarEvents(Ref ref, DateTime month) {
  final engine = ref.watch(forecastEngineProvider);
  if (engine == null) return const {};
  final from = Dates.addDays(Dates.startOfMonth(month), -7);
  final to = Dates.addDays(Dates.endOfMonth(month), 7);
  return engine.eventsByDay(from, to);
}

/// Prossimi eventi per la timeline (90 giorni).
@riverpod
List<CalendarEvent> upcomingEvents(Ref ref, {int days = 90}) {
  final engine = ref.watch(forecastEngineProvider);
  if (engine == null) return const [];
  final today = engine.data.today;
  return engine.eventsBetween(today, Dates.addDays(today, days));
}

@riverpod
List<ProjectionPoint> liquidityProjection(
  Ref ref,
  LiquidityScopeKind kind, {
  int days = 60,
}) {
  final engine = ref.watch(forecastEngineProvider);
  return engine?.projection(kind, days: days) ?? const [];
}
