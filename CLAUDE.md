# FinCoupleV2 — Project Instructions

## Panoramica e Obiettivo
- **Progetto:** FinCouple, app mobile cross-platform (Android + iOS) in Flutter per la gestione completa delle finanze personali e di coppia.
- **Destinazione:** Uso privato della coppia (un dispositivo Android + un dispositivo iOS) e repository portfolio su GitHub (no pubblicazione sugli store).
- **Lingua e Formati:** Tutta la UI, i messaggi, le macroaree e la documentazione (`README.md`) devono essere in **Italiano**. Valuta in **Euro (€)** con formattazione italiana (es. `€ 1.250,50`).

## Stack Tecnologico e Vincoli di Codice
- **Flutter 3.50+:** Il progetto usa `material_ui` al posto del vecchio `flutter/material.dart`. Rispetta sempre gli import e le API già presenti nel codebase.
- **Architettura:** Clean Architecture feature-first (`lib/core/`, `lib/features/onboarding/`, `dashboard/`, `transactions/`, `ocr_scanner/`, `calendar_forecast/`, `goals_pac/`, `couple_sync/`, `analytics/`, `app_update/`, `settings/`).
- **Pacchetti principali:** `flutter_riverpod` (con code generation), `go_router`, `drift` (database locale offline-first), `firebase_core` / `firebase_auth` / `cloud_firestore` / `firebase_storage`, `google_mlkit_text_recognition` (OCR scontrini on-device), `fl_chart`, `table_calendar`, `flutter_animate`, `local_auth`, `printing` / `pdf` / `excel` / `csv`.
- **Backend attuale:** Firebase (progetto `fincouple-bdb66`, app `com.fincouple.app` su Android e `com.perruzz.fincouple` su iOS, perché `com.fincouple.app` non è disponibile sul portale Apple): Authentication Email/Password, Cloud Firestore con persistenza offline nativa, Cloud Storage per le foto compresse degli scontrini. La Modalità Demo locale ("Esplora la demo") e la modalità Locale funzionano senza Firebase.
- **Config Firebase non versionata:** `android/app/google-services.json` e `ios/Runner/GoogleService-Info.plist` sono esclusi da Git (repo pubblico) e restano solo in locale. Non committarli; se cambia il package/bundle ID va registrata una nuova app in Firebase.
- **Icone (zero emoji):** tutte le icone passano da `AppIcons` (`lib/core/theme/app_icons.dart`), set Phosphor con font in `assets/fonts/phosphor` e glifi `const` in `phosphor_glyphs.dart` (il pacchetto `phosphor_flutter` non compila con Flutter 3.50: `IconData` è `final`). Niente `Icons.*` Material né emoji in `lib/` (lo verifica `test/core/icons_and_emoji_test.dart`); avatar e obiettivi salvano chiavi di `IconKeys` nel campo storico `emoji`.
- **Aggiornamenti (`lib/features/app_update/`):** l'app confronta la propria versione (`pubspec.yaml`) con `releases/latest` di `Perruzz/FinCouple`. Per una nuova versione: incrementa `version` in `pubspec.yaml`, crea il tag `vX.Y.Z` e la GitHub Release (vedi README).
- **Sync (`lib/core/sync/`):** Drift resta la fonte di verità della UI; `SyncEngine` pubblica l'outbox su Firestore e ascolta le collezioni in tempo reale. I movimenti vivono in `couples/{id}/accounts/{accountId}/transactions`, quelli visibili a entrambi anche in `shared_transactions` (regole in `SyncVisibility`); il saldo attuale (`balance_cache_cents`) lo pubblica il telefono del proprietario.

## Regole di Dominio da Preservare Sempre
1. **Privacy "Mio / Tuo / Nostro":** Ogni conto individuale supporta 3 livelli di visibilità verso il partner (`Privato`, `Solo Saldo`, `Trasparente`). Qualsiasi modifica al layer dati o alla UI deve rispettare rigorosamente questa matrice e il toggle "vista partner" nella demo. Lato server la matrice è applicata da `firestore.rules` e `storage.rules` (da incollare in Firebase Console): ogni modifica al modello dati Firestore va riportata nelle regole e nei loro test.
2. **Motori di Calcolo:** Mantieni intatta la coerenza matematica tra Reverse Budgeting (*Safe-to-Spend*), Capacità PAC, Ledger dare/avere di coppia ("Chi deve cosa"), Liquidità Reale (`Saldo - Spese Programmate`) e spese future a importo incerto (range Min–Max).
3. **UI/UX e Temi:** Preserva i 5 temi pastello (variante Light e Soft Dark), le animazioni fluide e la responsività su schermi smartphone piccoli (evita sempre overflow nei bottom sheet e nelle liste).

## Workflow e Controlli Obbligatori
- Non scrivere mai codice incompleto o segnaposto (`// TODO`).
- Se modifichi modelli Riverpod o tabelle Drift, rilancia sempre `dart run build_runner build --delete-conflicting-outputs`.
- Prima di dichiarare completato qualsiasi task, esegui sempre `flutter analyze` (deve restituire 0 warning/errori) e `flutter test` (tutti i test unitari e i 3 flussi end-to-end devono passare).
- Se modifichi `firestore.rules`, `storage.rules` o la forma dei documenti Firestore, esegui anche i test delle regole sugli emulatori (richiedono JDK 21): `npm --prefix firebase install` poi `firebase emulators:exec --project demo-fincouple --only firestore,storage "npm --prefix firebase test"`.
- Mantieni il `README.md` allineato a ogni nuova funzionalità o cambio di configurazione.
