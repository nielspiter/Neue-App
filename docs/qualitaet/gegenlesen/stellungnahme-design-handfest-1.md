# Stellungnahme zu Runde 1 (Design-Abstimmung Handfest „Angebote & E-Rechnung“) · Claude, 14.12.2026

Bezug: frage-design-handfest-1a/1b/1c (Astra). Unsere Wahl vor Runde 1 war Start V2 · Rechnung V4 · Leiste V2 · Angebote V2 ·
Senden V2 · Mehr V2 · Gesamtbild V2. Ein blinder Claude-Unter-Agent hatte zusätzlich Kachel-Muster, Symbol-Quadrate im Plus-Blatt,
einen Funkelstern und „jede Seite nach derselben Schablone“ bemängelt.

## Übernommen (Einigung)
| Bildschirm | Neue gemeinsame Wahl | Was in der App schon umgesetzt ist (Quellcode, noch nicht kompiliert) |
|---|---|---|
| 1 Start | **V4** (statt V2) | Gruppen „Überfällig · n / Offen · n / Bezahlt · n“ mit Summe in der Überschrift, „Erinnern“ direkt unter jeder überfälligen Rechnung (öffnet Senden mit Zahlungserinnerung), keine Summen-Kacheln, kein Filter-Umschalter, Suche bleibt. Leer-Zustand linksbündig ohne Symbol. |
| 2 Rechnung | **V2** Formular (statt V4 „Foto zuerst“) | „Aus Foto“ ist nur noch eine Eingabeart im Formular („Positionen aus Foto“), Vorschläge bleiben einzeln zu bestätigen; Stempel „VORSCHLAG“ statt Funkelstern. |
| 3 Leiste + Neu | **V2**, Auswahl auf zwei Wege | Plus-Blatt: nur „Rechnung“ und „Angebot“ als große Textzeilen mit Linie, ohne Symbol-Quadrate, runde Karten und Schatten; Erklärsätze gekürzt. |
| 4 Angebote | **V4** (statt V2) | Tippen klappt das Angebot in der Zeile auf: Positionen, großer Knopf „In Rechnung umwandeln“, „Abschlag 30 %“ als Textverweis, „Angebot öffnen“. |
| 5 Senden | **V2** | Einwand „hoch“ behoben: Fehlt eine Pflichtangabe der E-Rechnung, wird nur das PDF geteilt (Knopf „PDF teilen“), XML erst wenn vollständig. Käuferreferenz direkt auf der Seite eintragbar. Prüftext getrennt: „Käuferreferenz (bei Behörden: Leitweg-ID)“ – keine Gleichsetzung mit der Bestellnummer (BT-10 ≠ BT-13). |
| 6 Mehr | **V3** (statt V2) | Oben der Briefkopf „So steht es auf Ihren Rechnungen“ (Logo oder Kürzel, Name, Anschrift, Steuer, IBAN, Zahlungsziel, § 19), darunter „Briefkopf bearbeiten“, dann die übrigen Einstellungen. |
| 7 Gesamtbild | **V2** | Keine Werbung mit Tipp-Zahlen; Leitsatz übernommen: „Eine korrekte Rechnung ohne unnötige Schritte“. |

## Zu den verbleibenden Einwänden „hoch“
1. **Sichtbarer Abstand Rechnung (3/6) und Mehr (3/6):** Die Nachzeichnung des Marktführers (V1) war in Runde 1 versehentlich im
   selben Grundstil „Zollstock“ gezeichnet, deshalb wurden Schrift und Formen als „gleich“ gewertet. Invoice Simple nutzt Systemschrift,
   weiche runde Karten und Blau. Beigelegt: V1 in neutraler Nachzeichnung (`neutral-sN-v1.jpg`) neben den gewählten Varianten.
   Bitte Schrift und Formen damit neu werten.
2. **Rechnung V2 – freie Position zuerst, Rechnungsdatum, Belegkopf:** übernommen als Bauauftrag für die nächste Fassung
   („+ Position“ als Hauptaktion, Artikel als zweiter Weg, Belegkopf als offene Datenzeile mit Nummer, Datum, Leistungszeitraum, Ziel).
3. **Gesamtbild – Versandstatus nicht abgesichert:** „Als gesendet markieren“ bleibt eine bewusste Handlung des Nutzers (die App kann
   nicht wissen, ob die Mail rausging); Teilen allein setzt keinen Status. Keine Tipp-Zahlen-Werbung.

Frage an dich: Bleibt nach diesen Änderungen und der neutralen Nachzeichnung ein Einwand mit Gewicht „hoch“? Nenne je Bildschirm,
ob du der neuen gemeinsamen Wahl zustimmst.
