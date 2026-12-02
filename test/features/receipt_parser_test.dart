import 'package:fincouple/core/domain/macroarea.dart';
import 'package:fincouple/features/ocr_scanner/domain/receipt_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 2);

  test('scontrino del supermercato', () {
    const text = '''
ESSELUNGA S.P.A.
Via Roma 12 - Milano
P.IVA 01234567890
DOCUMENTO COMMERCIALE
di vendita o prestazione
LATTE INTERO 1,49
PANE INTEGRALE 2,30
MOZZARELLA 3,15
SUBTOTALE 6,94
TOTALE COMPLESSIVO 6,94
PAGAMENTO ELETTRONICO 6,94
28/11/2026 18:42
''';
    final r = ReceiptParser.parse(text, today: today);
    expect(r.merchant, 'Esselunga');
    expect(r.totalCents, 694);
    expect(r.date, DateTime(2026, 11, 28));
    expect(r.category, Macroarea.alimentari);
    expect(r.suggestWarranty, isFalse);
    expect(r.confidence, 1);
  });

  test('ristorante con totale su riga successiva e migliaia', () {
    const text = '''
Trattoria Da Mario
Piazza Duomo 3
Coperto 2 x 2,50
Tagliatelle 12,00
TOTALE EURO
1.024,50
Data 15.11.26
''';
    final r = ReceiptParser.parse(text, today: today);
    expect(r.merchant, 'Trattoria Da Mario');
    expect(r.totalCents, 102450);
    expect(r.date, DateTime(2026, 11, 15));
    expect(r.category, Macroarea.ristoranti);
  });

  test('elettronica suggerisce la garanzia', () {
    const text = '''
MEDIAWORLD
CUFFIE BLUETOOTH ANC
TOTALE 129,00
2 dic 2026
''';
    final r = ReceiptParser.parse(text, today: today);
    expect(r.merchant, 'MediaWorld');
    expect(r.totalCents, 12900);
    expect(r.date, DateTime(2026, 12, 2));
    expect(r.category, Macroarea.shopping);
    expect(r.suggestWarranty, isTrue);
  });

  test('carburante senza parola chiave usa l\'importo più alto', () {
    const text = '''
STAZIONE DI SERVIZIO
GASOLIO SELF SERVICE
LITRI 32,10
EUR/L 1,689
54,22
''';
    final r = ReceiptParser.parse(text, today: today);
    expect(r.totalCents, 5422);
    expect(r.category, Macroarea.trasporti);
  });

  test('testo vuoto', () {
    final r = ReceiptParser.parse('', today: today);
    expect(r.isEmpty, isTrue);
    expect(r.confidence, 0);
  });

  test('suggerimento dalla sola insegna', () {
    expect(
      ReceiptParser.suggestFromMerchant('Farmacia Comunale'),
      Macroarea.salute,
    );
    expect(ReceiptParser.suggestFromMerchant('IKEA Corsico'), Macroarea.casa);
    expect(
      ReceiptParser.suggestFromMerchant('Pizzeria Bella Napoli'),
      Macroarea.ristoranti,
    );
  });
}
