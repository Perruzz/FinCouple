import 'enums.dart';

/// Quote di una spesa di coppia tra partner A e partner B (in centesimi).
class ShareSplit {
  const ShareSplit(this.a, this.b);

  final int a;
  final int b;

  int forRole(PartnerRole role) => role == PartnerRole.a ? a : b;

  int get total => a + b;

  @override
  String toString() => 'ShareSplit(a: $a, b: $b)';
}

/// Regole di ripartizione: 50/50, proporzionale allo stipendio, percentuale
/// personalizzata, importi esatti o 100% a carico di uno dei due.
abstract final class SplitCalculator {
  static const int fullBp = 10000;

  /// Quota proporzionale di A in basis point (es. 1.850 € vs 2.200 € → 4568).
  static int proportionalRatioABp(int incomeA, int incomeB) {
    final total = incomeA + incomeB;
    if (total <= 0) return 5000;
    return (incomeA * fullBp / total).round().clamp(0, fullBp);
  }

  /// Quota di A da applicare per una data modalità.
  static int ratioABp(
    SplitMode mode, {
    required int proportionalBp,
    required int coupleCustomBp,
    int? overrideBp,
  }) {
    switch (mode) {
      case SplitMode.equal:
        return 5000;
      case SplitMode.proportional:
        return proportionalBp;
      case SplitMode.custom:
        return overrideBp ?? coupleCustomBp;
      case SplitMode.exact:
        return overrideBp ?? 5000;
      case SplitMode.fullA:
        return fullBp;
      case SplitMode.fullB:
        return 0;
    }
  }

  /// Divide [amount] secondo [ratioABp] (clamped a 0–10000); la quota di B
  /// è il complemento, così la somma delle quote coincide sempre con l'importo.
  static ShareSplit split(int amount, int ratioABp) {
    final clamped = ratioABp.clamp(0, fullBp);
    final a = (amount * clamped / fullBp).round();
    return ShareSplit(a, amount - a);
  }

  /// Quote con importi esatti: la quota di B è il complemento di quella di A.
  static ShareSplit exact(int amount, int shareA) {
    if (amount <= 0) return const ShareSplit(0, 0);
    final a = shareA.clamp(0, amount);
    return ShareSplit(a, amount - a);
  }

  /// Etichetta leggibile della percentuale (`46 / 54`).
  static String ratioLabel(int ratioABp) {
    final a = (ratioABp / 100).round();
    return '$a / ${100 - a}';
  }
}
