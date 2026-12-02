# FinCoupleV2 — Project Instructions

## Panoramica e Obiettivo
- **Progetto:** FinCouple, app mobile cross-platform (Android + iOS) in Flutter per la gestione completa delle finanze personali e di coppia.
- **Destinazione:** Uso privato della coppia (un dispositivo Android + un dispositivo iOS) e repository portfolio su GitHub (no pubblicazione sugli store).
- **Lingua e Formati:** Tutta la UI, i messaggi, le macroaree e la documentazione (`README.md`) devono essere in **Italiano**. Valuta in **Euro (€)** con formattazione italiana (es. `€ 1.250,50`).

## Stack Tecnologico e Vincoli di Codice
- **Flutter 3.50+:** Il progetto usa `material_ui` al posto del vecchio `flutter/material.dart`. Rispetta sempre gli import e le API già presenti nel codebase.
- **Architettura:** Clean Architecture feature-first (`lib/core/`, `lib/features/onboarding/`, `dashboard/`, `transactions/`, `ocr_scanner/`, `calendar_forecast/`, `goals_pac/`, `couple_sync/`, `settings/`).
- **Pacchetti principali:** `flutter_riverpod` (con code generation), `go_router`, `drift` (database locale offline-first), `google_mlkit_text_recognition` (OCR scontrini on-device), `fl_chart`, `table_calendar`, `flutter_animate`, `local_auth`, `printing` / `pdf` / `excel` / `csv`.
- **Backend attuale:** Supabase + Modalità Demo locale ("Esplora la demo"). *(Se migriamo a Firebase, aggiorna questa sezione).*

## Regole di Dominio da Preservare Sempre
1. **Privacy "Mio / Tuo / Nostro":** Ogni conto individuale supporta 3 livelli di visibilità verso il partner (`Privato`, `Solo Saldo`, `Trasparente`). Qualsiasi modifica al layer dati o alla UI deve rispettare rigorosamente questa matrice e il toggle "vista partner" nella demo.
2. **Motori di Calcolo:** Mantieni intatta la coerenza matematica tra Reverse Budgeting (*Safe-to-Spend*), Capacità PAC, Ledger dare/avere di coppia ("Chi deve cosa"), Liquidità Reale (`Saldo - Spese Programmate`) e spese future a importo incerto (range Min–Max).
3. **UI/UX e Temi:** Preserva i 5 temi pastello (variante Light e Soft Dark), le animazioni fluide e la responsività su schermi smartphone piccoli (evita sempre overflow nei bottom sheet e nelle liste).

## Workflow e Controlli Obbligatori
- Non scrivere mai codice incompleto o segnaposto (`// TODO`).
- Se modifichi modelli Riverpod o tabelle Drift, rilancia sempre `dart run build_runner build --delete-conflicting-outputs`.
- Prima di dichiarare completato qualsiasi task, esegui sempre `flutter analyze` (deve restituire 0 warning/errori) e `flutter test` (tutti i test unitari e i 3 flussi end-to-end devono passare).
- Mantieni il `README.md` allineato a ogni nuova funzionalità o cambio di configurazione.
