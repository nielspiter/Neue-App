# Belego – Vorstellung

**Belego erklärt das eigene Depot anhand der eigenen Bank-Belege.** Abrechnung, Depotauszug oder Dividenden-Gutschrift fotografieren
oder als PDF teilen – die App liest Wertpapier, Stück, Kurs, Gebühren und Steuern direkt auf dem iPhone heraus und zeigt in einfachen Worten:

- **was das Depot laut letztem Auszug wert ist und was Sie dafür bezahlt haben** (ein ganzer Satz statt Kennzahlen-Kacheln),
- **wie viel steuerfrei noch übrig ist** (Deutschland: Freibetrag 1.000 €/2.000 €; Österreich: einbehaltene KESt; Schweiz: Verrechnungssteuer),
- **was das Depot im Jahr kostet** (Depotgebühr + laufende Fondskosten, Ordergebühren getrennt),
- **wann wie viel Ausschüttung kam** (Monatsliste, netto und Steuer),
- **wo viel Gewicht liegt** („Von je 100 € liegen … in den USA“) – als Feststellung, nie als Rat,
- **was die Wörter auf dem Beleg bedeuten** – erklärt am eigenen Beleg mit den eigenen Zahlen.

Für wen: Einsteiger und Ältere in Deutschland, Österreich und der Schweiz mit einem Depot bei Bank oder Neobroker.

## Was Belego anders macht als die Großen (TradingView, getquin, Parqet)
- Kein Konto, keine Bank-Anbindung, keine Cloud: **alles bleibt auf dem iPhone**. Die Texterkennung läuft auf dem Gerät.
- Keine Kurven, keine Kauf-/Verkaufsknöpfe, keine Gemeinschaft, keine Prognosen – **keine Anlageberatung**.
- Prüfen statt Abtippen: jede gelesene Zeile mit Haken oder „bitte prüfen“, unsichere Werte einzeln bestätigen, Rechenprobe Stück × Kurs.
- Viel günstiger: Plus 19,99 €/Jahr (7 Tage gratis) oder 2,99 €/Monat; gratis bleiben Handeingabe, Wörterbuch, 10 Positionen, 3 gelesene Dokumente.
- 8 Sprachen mit eigener Sprachauswahl, dunkler Modus, App-Sperre mit Face ID, Beträge ausblenden, Export als CSV.

## Wichtigste Entscheidungen (alle mit Alternativen in BEGRUENDUNG.md)
| Punkt | Entscheidung |
|---|---|
| Name | Belego (Ersatz: Notavo) |
| Aussehen | Grundstil „Lagune“: Weiß, Petrol als einziger Akzent, Sora + Figtree; Ersatz „Weißraum“ und „Grafit“ fertig umschaltbar |
| Start | Depot als Satz, Freibetrag + Kosten in einer Karte, ruhige Positionsliste |
| Erfassen | gelesene Zeilen prüfen, Originalausschnitt sichtbar, Speichern erst nach Bestätigung |
| Daten | nur auf dem iPhone, keine laufenden Kurse (Stand-Datum immer sichtbar) |

- Begründung je Bildschirm mit Bildern und Alternativen: [`BEGRUENDUNG.md`](BEGRUENDUNG.md)
- Entscheidungsweg (Kurzliste): `koordination/entscheidungen/boerse.md` (Zweig `claude/project-thread-cznay1`)
- Bildschirmfotos: `docs/screenshots/Boerse-*.jpg`

## Stand
- Gebaut und geprüft: alle Bildschirme, 8 Sprachen, Tests grün in der CI, App-Store-Texte in 8 Sprachen (`STORE.md`).
- **Testversion (TestFlight):** Apple kennt die App-ID schon; es fehlt nur der App-Eintrag in App Store Connect (ca. 3 Minuten für Niels,
  Anleitung in `koordination/FUER_NIELS_AM_ENDE.md`, Abschnitt boerse). Danach lädt der Chat die Testversion sofort hoch.
- Vor der Veröffentlichung (bei Niels): Abo-Preise anlegen, Rechtsprüfung „keine Anlage-/Steuerberatung“, Markenprüfung „Belego“, Anbieterangaben auf der Datenschutzseite, Einreichen.
