import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_icons.dart';

/// Sistema di macroaree strutturato con sottocategorie.
///
/// Il valore salvato su database è [name] (es. `alimentari`); le
/// sottocategorie predefinite si salvano con il loro nome italiano, che fa da
/// chiave stabile e viene tradotto solo in visualizzazione
/// ([subcategoryLabel]).
enum Macroarea {
  casa(
    AppIcons.duoHouse,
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
    AppIcons.duoCart,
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
    AppIcons.duoRestaurant,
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
    AppIcons.duoCar,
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
    AppIcons.duoTravel,
    Color(0xFF6FBFC4),
    Color(0xFF97D7DB),
    ['Voli', 'Hotel & Alloggi', 'Esperienze', 'Pasti in viaggio', 'Souvenir'],
  ),
  salute(
    AppIcons.duoHealth,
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
    AppIcons.duoSubscriptions,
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
    AppIcons.duoShopping,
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
    AppIcons.duoInvestment,
    Color(0xFF6FAF8C),
    Color(0xFF94CBAD),
    ['PAC / ETF', 'Fondo pensione', 'Conto deposito', 'Obiettivi'],
  );

  const Macroarea(
    this.icon,
    this.lightColor,
    this.darkColor,
    this.subcategories,
  );

  final IconData icon;
  final Color lightColor;
  final Color darkColor;

  /// Sottocategorie predefinite (chiavi italiane salvate nei movimenti).
  final List<String> subcategories;

  /// Nome della macroarea nella lingua attiva.
  String get label {
    final l10n = L10n.current;
    return switch (this) {
      casa => l10n.macroCasa,
      alimentari => l10n.macroAlimentari,
      ristoranti => l10n.macroRistoranti,
      trasporti => l10n.macroTrasporti,
      viaggi => l10n.macroViaggi,
      salute => l10n.macroSalute,
      abbonamenti => l10n.macroAbbonamenti,
      shopping => l10n.macroShopping,
      risparmio => l10n.macroRisparmio,
    };
  }

  /// Etichetta compatta per chip e legende.
  String get shortLabel => label.split(' ').first;

  Color colorFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkColor : lightColor;

  /// Etichetta tradotta di una sottocategoria salvata; quelle personalizzate
  /// (testo libero) restano come le ha scritte l'utente.
  static String subcategoryLabel(String raw) {
    final l10n = L10n.current;
    return switch (raw) {
      'Affitto / Mutuo' => l10n.subRentMortgage,
      'Luce' => l10n.subElectricity,
      'Gas' => l10n.subGas,
      'Acqua' => l10n.subWater,
      'Internet' => l10n.subInternet,
      'Condominio' => l10n.subCondoFees,
      'Manutenzione' => l10n.subMaintenance,
      'Arredamento' => l10n.subFurniture,
      'Tasse casa' => l10n.subPropertyTaxes,
      'Supermercato' => l10n.subSupermarket,
      'Mercato' => l10n.subMarket,
      'Panetteria' => l10n.subBakery,
      'Macelleria' => l10n.subButcher,
      'Discount' => l10n.subDiscount,
      'Spesa online' => l10n.subOnlineGroceries,
      'Ristorante' => l10n.subRestaurant,
      'Pizzeria' => l10n.subPizzeria,
      'Bar & Caffè' => l10n.subBarCafe,
      'Delivery' => l10n.subDelivery,
      'Cinema & Eventi' => l10n.subCinemaEvents,
      'Hobby' => l10n.subHobbies,
      'Uscite' => l10n.subNightsOut,
      'Carburante' => l10n.subFuel,
      'Assicurazione' => l10n.subInsurance,
      'Bollo' => l10n.subCarTax,
      'Manutenzione auto' => l10n.subCarMaintenance,
      'Parcheggi' => l10n.subParking,
      'Pedaggi' => l10n.subTolls,
      'Mezzi pubblici' => l10n.subPublicTransport,
      'Treni' => l10n.subTrains,
      'Taxi & Sharing' => l10n.subTaxiSharing,
      'Voli' => l10n.subFlights,
      'Hotel & Alloggi' => l10n.subHotels,
      'Esperienze' => l10n.subExperiences,
      'Pasti in viaggio' => l10n.subTravelMeals,
      'Souvenir' => l10n.subSouvenirs,
      'Farmacia' => l10n.subPharmacy,
      'Visite mediche' => l10n.subDoctor,
      'Dentista' => l10n.subDentist,
      'Palestra' => l10n.subGym,
      'Cura personale' => l10n.subPersonalCare,
      'Assicurazione sanitaria' => l10n.subHealthInsurance,
      'Streaming' => l10n.subStreaming,
      'Musica' => l10n.subMusic,
      'Telefonia' => l10n.subPhone,
      'Cloud & Software' => l10n.subCloudSoftware,
      'Riviste' => l10n.subMagazines,
      'Servizi bancari' => l10n.subBankFees,
      'Abbigliamento' => l10n.subClothing,
      'Elettronica' => l10n.subElectronics,
      'Elettrodomestici' => l10n.subAppliances,
      'Regali' => l10n.subGifts,
      'Libri' => l10n.subBooks,
      'Animali' => l10n.subPets,
      'Varie' => l10n.subMisc,
      'PAC / ETF' => l10n.subEtf,
      'Fondo pensione' => l10n.subPensionFund,
      'Conto deposito' => l10n.subSavingsAccount,
      'Obiettivi' => l10n.subGoals,
      _ => raw,
    };
  }

  static Macroarea? tryParse(String? raw) {
    if (raw == null) return null;
    for (final m in Macroarea.values) {
      if (m.name == raw) return m;
    }
    return null;
  }
}
