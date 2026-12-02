// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(reminderEngine)
final reminderEngineProvider = ReminderEngineProvider._();

final class ReminderEngineProvider
    extends
        $FunctionalProvider<ReminderEngine?, ReminderEngine?, ReminderEngine?>
    with $Provider<ReminderEngine?> {
  ReminderEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderEngineProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderEngineHash();

  @$internal
  @override
  $ProviderElement<ReminderEngine?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReminderEngine? create(Ref ref) {
    return reminderEngine(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReminderEngine? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReminderEngine?>(value),
    );
  }
}

String _$reminderEngineHash() => r'6012e51b8e77ec84bd9ce2d6a5de0536eb984db8';

/// Promemoria intelligenti attuali (Home).

@ProviderFor(smartReminders)
final smartRemindersProvider = SmartRemindersProvider._();

/// Promemoria intelligenti attuali (Home).

final class SmartRemindersProvider
    extends
        $FunctionalProvider<
          List<SmartReminder>,
          List<SmartReminder>,
          List<SmartReminder>
        >
    with $Provider<List<SmartReminder>> {
  /// Promemoria intelligenti attuali (Home).
  SmartRemindersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'smartRemindersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$smartRemindersHash();

  @$internal
  @override
  $ProviderElement<List<SmartReminder>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<SmartReminder> create(Ref ref) {
    return smartReminders(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<SmartReminder> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<SmartReminder>>(value),
    );
  }
}

String _$smartRemindersHash() => r'c991f951e225616d124bc3e4fd0ae68679aa4491';
