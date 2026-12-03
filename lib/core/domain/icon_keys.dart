/// Chiavi testuali delle icone scelte dall'utente (avatar dei partner e
/// obiettivi di risparmio), salvate su database e su Firestore.
///
/// Fino alla v0.x l'app salvava direttamente un'emoji nel campo `emoji`: dalla
/// v1.0 il campo contiene una chiave stabile (es. `flower`) che la UI traduce
/// in un'icona vettoriale Phosphor. I valori storici vengono convertiti al volo
/// da [normalizeAvatar] e [normalizeGoal], così i dati già sincronizzati (o
/// inviati da un telefono non ancora aggiornato) restano leggibili senza
/// migrazioni del database.
abstract final class IconKeys {
  // ------------------------------------------------------------------ avatar

  static const flower = 'flower';
  static const smiley = 'smiley';
  static const dog = 'dog';
  static const paw = 'paw';
  static const tulip = 'tulip';
  static const cat = 'cat';
  static const crown = 'crown';
  static const moon = 'moon';
  static const star = 'star';
  static const clover = 'clover';
  static const rabbit = 'rabbit';
  static const headphones = 'headphones';

  /// Avatar proposti nei selettori (onboarding, profilo, pairing).
  static const avatarOptions = [
    flower,
    smiley,
    dog,
    paw,
    tulip,
    cat,
    crown,
    moon,
    star,
    clover,
    rabbit,
    headphones,
  ];

  /// Avatar predefiniti dei due partner nell'onboarding.
  static const defaultAvatarA = flower;
  static const defaultAvatarB = smiley;

  // ---------------------------------------------------------------- obiettivi

  static const target = 'target';
  static const lifebuoy = 'lifebuoy';
  static const house = 'house';
  static const car = 'car';
  static const airplane = 'airplane';
  static const laptop = 'laptop';
  static const graduation = 'graduation';
  static const champagne = 'champagne';
  static const camera = 'camera';
  static const bicycle = 'bicycle';
  static const gift = 'gift';
  static const piggy = 'piggy';
  static const baby = 'baby';
  static const couch = 'couch';
  static const game = 'game';
  static const heart = 'heart';

  /// Icone proposte nel modulo degli obiettivi.
  static const goalOptions = [
    target,
    lifebuoy,
    house,
    car,
    airplane,
    laptop,
    graduation,
    champagne,
    camera,
    bicycle,
    gift,
    piggy,
    paw,
    baby,
    couch,
    game,
  ];

  static const _avatarSet = {...avatarOptions};
  static const _goalSet = {...goalOptions, heart};

  /// Emoji salvate dalle versioni precedenti → chiave equivalente.
  ///
  /// Le emoji sono scritte come escape Unicode: il sorgente resta privo di
  /// caratteri emoji e la tabella serve solo a decodificare dati esistenti.
  static const Map<String, String> _legacy = {
    // Avatar.
    '\u{1F338}': flower,
    '\u{1F9D4}': smiley,
    '\u{1F642}': smiley,
    '\u{1F98A}': dog,
    '\u{1F43B}': paw,
    '\u{1F33B}': tulip,
    '\u{1F431}': cat,
    '\u{1F981}': crown,
    '\u{1F319}': moon,
    '\u{2B50}': star,
    '\u{1F340}': clover,
    '\u{1F43C}': rabbit,
    '\u{1F3A7}': headphones,
    // Obiettivi.
    '\u{1F3AF}': target,
    '\u{1F6DF}': lifebuoy,
    '\u{1F697}': car,
    '\u{1F3E1}': house,
    '\u{1F3E0}': house,
    '\u{2708}': airplane,
    '\u{1F4BB}': laptop,
    '\u{1F393}': graduation,
    '\u{1F48D}': champagne,
    '\u{1F4F8}': camera,
    '\u{1F6B4}': bicycle,
    '\u{1F381}': gift,
    '\u{1F437}': piggy,
  };

  /// Converte un valore salvato (chiave o emoji storica) nella chiave
  /// dell'avatar; i valori sconosciuti diventano [smiley].
  static String normalizeAvatar(String? raw) {
    final key = _decode(raw);
    return key != null && _avatarSet.contains(key) ? key : smiley;
  }

  /// Converte un valore salvato nella chiave dell'icona di un obiettivo; se
  /// sconosciuto usa [fallback] (di solito l'icona della tipologia).
  static String normalizeGoal(String? raw, {String fallback = target}) {
    final key = _decode(raw);
    return key != null && _goalSet.contains(key) ? key : fallback;
  }

  static String? _decode(String? raw) {
    if (raw == null) return null;
    // Toglie il selettore di variante (U+FE0F) che accompagna alcune emoji.
    final value = raw.replaceAll('\u{FE0F}', '').trim();
    if (value.isEmpty) return null;
    return _legacy[value] ?? value;
  }
}
