import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../calendar_forecast/application/forecast_providers.dart';
import '../../couple_sync/application/ledger_providers.dart';
import '../domain/reminder_engine.dart';

part 'reminder_providers.g.dart';

@riverpod
ReminderEngine? reminderEngine(Ref ref) {
  final data = ref.watch(financeDataOrNullProvider);
  final forecast = ref.watch(forecastEngineProvider);
  final ledger = ref.watch(ledgerProvider);
  if (data == null || forecast == null || ledger == null) return null;
  return ReminderEngine(data, forecast: forecast, ledger: ledger);
}

/// Promemoria intelligenti attuali (Home).
@riverpod
List<SmartReminder> smartReminders(Ref ref) {
  final engine = ref.watch(reminderEngineProvider);
  final horizon = ref.watch(
    settingsControllerProvider.select((s) => s.liquidityHorizonDays),
  );
  return engine?.current(liquidityHorizon: horizon) ?? const [];
}
