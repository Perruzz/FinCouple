import '../domain/entities/entities.dart';
import '../domain/enums.dart';

/// Matrice privacy "Mio, Tuo, Nostro" applicata da chi pubblica i dati.
///
/// Le regole di sicurezza (`firestore.rules`) impediscono al partner di
/// leggere i movimenti di un conto "Privato" o "Solo saldo". Alcuni movimenti
/// devono però restare visibili a entrambi qualunque sia la privacy del conto
/// di origine — è la stessa logica di `FinanceData.canSeeTransaction` vista
/// dal partner che non possiede il conto:
///
/// * spese di coppia e pareggi (ledger "Chi deve cosa");
/// * movimenti registrati dal partner stesso;
/// * giroconti verso un conto che il partner vede per intero;
/// * versamenti e prelievi su un obiettivo visibile al partner.
///
/// Questi movimenti vengono copiati in `shared_transactions`.
abstract final class SyncVisibility {
  /// Vero se [viewerId] può leggere tutti i movimenti di [account].
  static bool hasFullAccess(Account account, String viewerId) =>
      account.isJoint ||
      account.ownerId == viewerId ||
      account.visibility == AccountVisibility.transparent;

  /// Vero se [t] deve restare visibile al partner che non possiede il conto
  /// di origine [source]. [target] e [goal] sono il conto di destinazione e
  /// l'obiettivo collegati (null se non visibili o assenti su questo
  /// telefono: in quel caso appartengono al partner, che li vede).
  static bool isCoupleVisible(
    FinTransaction t, {
    required Account? source,
    Account? target,
    Goal? goal,
  }) {
    // Versamento/prelievo su un obiettivo privato personale del proprietario:
    // non entra mai nella copia condivisa.
    if (t.goalId != null &&
        goal != null &&
        goal.isPrivate &&
        goal.ownerId != null &&
        (source == null || goal.ownerId == source.ownerId)) {
      return false;
    }
    if (t.isShared || t.kind == TxKind.settlement) return true;
    // I conti cointestati sono sempre trasparenti: basta il loro percorso.
    if (source == null || source.isJoint) return false;
    final owner = source.ownerId;
    if (t.partnerId != owner) return true;

    final toId = t.toAccountId;
    if (toId != null && toId != source.id) {
      if (target == null ||
          target.isJoint ||
          target.ownerId != owner ||
          target.visibility == AccountVisibility.transparent) {
        return true;
      }
    }

    if (t.goalId != null) {
      if (goal == null ||
          goal.ownerId == null ||
          goal.ownerId != owner ||
          !goal.isPrivate) {
        return true;
      }
    }
    return false;
  }

  /// Vero se lo scontrino [r] è visibile al partner che non l'ha scansionato:
  /// succede quando il movimento collegato [tx] è visibile anche a lui.
  static bool isReceiptVisibleToPartner(
    Receipt r, {
    required FinTransaction? tx,
    required Account? source,
    Account? target,
    Goal? goal,
  }) {
    if (tx == null || tx.deletedAt != null) return false;
    if (tx.goalId != null &&
        goal != null &&
        goal.isPrivate &&
        goal.ownerId == r.ownerId) {
      return false;
    }
    if (source != null &&
        (source.isJoint ||
            source.ownerId != r.ownerId ||
            source.visibility == AccountVisibility.transparent)) {
      return true;
    }
    return isCoupleVisible(tx, source: source, target: target, goal: goal);
  }
}
