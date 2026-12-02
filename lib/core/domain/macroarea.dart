import 'package:material_ui/material_ui.dart';

/// Sistema di macroaree strutturato con sottocategorie.
///
/// Il valore salvato su database è [name] (es. `alimentari`).
enum Macroarea {
  casa(
    'Casa & Utenze',
    Icons.home_rounded,
    Color(0xFF8FB8A8),
    Color(0xFFA9D4C3),
    [
      'Affitto / Mutuo',
      'Luce',
      'Gas',
      'Acqua',
      'Internet',
      'Condominio',
      'Manutenzione',
      'Arredamento',
      'Tasse casa',
    ],
  ),
  alimentari(
    'Alimentari & Supermercato',
    Icons.shopping_cart_rounded,
    Color(0xFF9CC58A),
    Color(0xFFB8DDA8),
    [
      'Supermercato',
      'Mercato',
      'Panetteria',
      'Macelleria',
      'Discount',
      'Spesa online',
    ],
  ),
  ristoranti(
    'Ristoranti & Svago',
    Icons.restaurant_rounded,
    Color(0xFFE8A27C),
    Color(0xFFF5BE9F),
    [
      'Ristorante',
      'Pizzeria',
      'Bar & Caffè',
      'Delivery',
      'Cinema & Eventi',
      'Hobby',
      'Uscite',
    ],
  ),
  trasporti(
    'Trasporti & Auto',
    Icons.directions_car_rounded,
    Color(0xFF7FA7C9),
    Color(0xFFA3C3DF),
    [
      'Carburante',
      'Assicurazione',
      'Bollo',
      'Manutenzione auto',
      'Parcheggi',
      'Pedaggi',
      'Mezzi pubblici',
      'Treni',
      'Taxi & Sharing',
    ],
  ),
  viaggi(
    'Viaggi & Vacanze',
    Icons.flight_takeoff_rounded,
    Color(0xFF6FBFC4),
    Color(0xFF97D7DB),
    ['Voli', 'Hotel & Alloggi', 'Esperienze', 'Pasti in viaggio', 'Souvenir'],
  ),
  salute(
    'Salute & Benessere',
    Icons.favorite_rounded,
    Color(0xFFE59AA8),
    Color(0xFFF2B8C2),
    [
      'Farmacia',
      'Visite mediche',
      'Dentista',
      'Palestra',
      'Cura personale',
      'Assicurazione sanitaria',
    ],
  ),
  abbonamenti(
    'Abbonamenti & Servizi',
    Icons.subscriptions_rounded,
    Color(0xFFA996D6),
    Color(0xFFC3B4EA),
    [
      'Streaming',
      'Musica',
      'Telefonia',
      'Cloud & Software',
      'Riviste',
      'Servizi bancari',
    ],
  ),
  shopping(
    'Shopping & Personale',
    Icons.shopping_bag_rounded,
    Color(0xFFD9B26F),
    Color(0xFFEBCB92),
    [
      'Abbigliamento',
      'Elettronica',
      'Elettrodomestici',
      'Regali',
      'Libri',
      'Animali',
      'Varie',
    ],
  ),
  risparmio(
    'Risparmio & Investimenti (PAC)',
    Icons.trending_up_rounded,
    Color(0xFF6FAF8C),
    Color(0xFF94CBAD),
    ['PAC / ETF', 'Fondo pensione', 'Conto deposito', 'Obiettivi'],
  );

  const Macroarea(
    this.label,
    this.icon,
    this.lightColor,
    this.darkColor,
    this.subcategories,
  );

  final String label;
  final IconData icon;
  final Color lightColor;
  final Color darkColor;
  final List<String> subcategories;

  /// Etichetta compatta per chip e legende.
  String get shortLabel => label.split(' ').first;

  Color colorFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkColor : lightColor;

  static Macroarea? tryParse(String? raw) {
    if (raw == null) return null;
    for (final m in Macroarea.values) {
      if (m.name == raw) return m;
    }
    return null;
  }
}
