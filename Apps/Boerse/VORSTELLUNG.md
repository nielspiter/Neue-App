# Belego – Vorstellung

**Belego erklärt das eigene Depot anhand der eigenen Bank-Belege.** Abrechnung oder Dividenden-Gutschrift fotografieren
oder als PDF aus einer anderen App teilen – die App liest Wertpapier, Stück, Kurs, Gebühren und Steuern direkt auf dem iPhone heraus und zeigt in einfachen Worten:

- **was das Depot laut letztem Beleg wert ist und was Sie dafür bezahlt haben** (eine große Zahl; ein Tipp zeigt die Rechnung dahinter),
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
| Start | Depotwert als eine große Zahl mit Band, Freibetrag + Kosten in einer Karte, ruhige Positionsliste |
| Erfassen | gelesene Zeilen prüfen, Originalausschnitt sichtbar, Speichern erst nach Bestätigung |
| Daten | nur auf dem iPhone, keine laufenden Kurse (Stand-Datum immer sichtbar) |

- Begründung je Bildschirm mit Bildern und Alternativen: [`BEGRUENDUNG.md`](BEGRUENDUNG.md)
- Entscheidungsweg (Kurzliste): `koordination/entscheidungen/boerse.md` (Zweig `claude/project-thread-cznay1`)
- Bildschirmfotos: `docs/screenshots/Boerse-*.jpg`

## Stand
- Gebaut und geprüft: alle Bildschirme, 8 Sprachen, Tests grün in der CI, App-Store-Texte in 8 Sprachen (`STORE.md`).
- **Testversion (TestFlight): hochgeladen am 18.12.2026** (Build 248, Lauf 50267276843). Nach der Apple-Verarbeitung erscheint sie in der TestFlight-App auf dem iPhone.
- Vor der Veröffentlichung (bei Niels): Abo-Preise anlegen, Rechtsprüfung „keine Anlage-/Steuerberatung“, Markenprüfung „Belego“, Anbieterangaben auf der Datenschutzseite, Einreichen.
