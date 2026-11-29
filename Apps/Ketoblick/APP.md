# Ketoblick (Arbeitsname)

**Zweck:** Mahlzeit fotografieren und sofort sehen, wie viele **Netto-Kohlenhydrate** darauf sind, ob sie ins
Tagesbudget passen und wie man sie mit einem **Low-Carb-Tausch** senkt. Für Menschen, die Keto oder Low-Carb essen.

**Zielgruppe:** Erwachsene (18+) in Deutschland, Österreich und weltweit, die Keto, sanftes Keto oder Low-Carb
ausprobieren oder durchhalten wollen und keine Lust auf Nährwert-Tabellen haben.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.ketoblick` |
| Proxy-ID | `keto` (`proxy/src/recipes/keto.ts`) |
| Abos | `ketoblick.premium.yearly` (Vorschlag 39,99 €, 7 Tage gratis, dann Abo), `ketoblick.premium.monthly` (7,99 €) |
| Gratis | 3 Foto-Analysen; Eintragen ohne Foto, Ampel, Woche und Etappen bleiben frei |
| Aufbau (Zeile „Ketoblick“ in `docs/VARIANTEN.md`, Welle 2) | Menü mit großem Mittelknopf, Fragebogen in Abschnitten, Zeilen, mittig, Fragen → Plan → App (Bezahlseite erst nach den Gratis-Analysen), Bezahlseite mit Zeitleiste, Analyse als Abhak-Liste, Kamerarahmen mit Ecken, Fahrplan als Punkte-Leiste, gefüllte Karten, Kapsel-Knöpfe mit Verlauf, getönter Hintergrund, Standard-Schrift extra fett |
| Farben | Kakao `#8A4B2A`, Butter `#E0A33A`; Ampel grün `#22A35A`, gelb `#F2B705`, rot `#E5484D` |
| Datenschutz | `docs/ketoblick/privacy.html`, `docs/ketoblick/support.html` |

## Eigener Nutzen (anders als die anderen Apps)
- **Tagesbudget Netto-Kohlenhydrate** aus dem Fragebogen: streng 20 g, Keto 30 g, sanft 50 g, Low-Carb 100 g
  (jederzeit im Profil änderbar). Eiweiß und Fett als Richtwert dazu.
- **Budget-Ampel für den Tag:** grün im Budget, gelb bis 50 % darüber, rot darüber. Ehrlich beschriftet:
  Die Ampel bezieht sich nur auf das Budget, nie auf den Körper (kein „Ketose“ als Zustand). Kein Wochenabo.
- **Ergebnis:** Netto-Kohlenhydrate groß, Anteil am Tagesbudget, Ampel *nach* dieser Mahlzeit, Bestandteile mit
  Hauptquelle markiert, versteckte Kohlenhydrate (Soßen, Getränke), Energie-Aufteilung Fett/Eiweiß/Kohlenhydrate,
  Portion ½ bis 2×.
- **Low-Carb-Tausch zum Foto:** bis zu drei Vorschläge (z. B. Reis → Blumenkohlreis, −45 g). Antippen rechnet den
  Tausch sofort ein; gespeichert wird das getauschte Gericht, die Ersparnis wird gezählt.
- **Wochenverlauf:** Balken je Tag in Ampelfarbe mit Budget-Linie, Durchschnitt, grüne Tage, grüne Serie,
  gesparte Gramm; Tagebuch der letzten zwei Wochen.
- **Weg:** Etappen 1, 3, 7, 14, 30 grüne Tage, Tipp passend zur Phase (erste Tage, Umstellung, Routine), Abzeichen.
- Eintragen ohne Foto (Kaffee mit Sahne, Packungen).

## Datenblatt (jedes Feld, das das Gerät verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto und die hier genannten Angaben übertragen,
und zwar nur, wenn der Nutzer eine Mahlzeit auswerten lässt (nach der Zustimmung im Kern), an den Vermittler
(Cloudflare Worker `proxy/`) und von dort an den KI-Dienst (derzeit OpenAI).

| Feld | Inhalt | Quelle |
| --- | --- | --- |
| Foto(s) | verkleinertes JPEG ohne Ort/Kameradaten | `ImagePrep.uploadJPEG` (Kern) |
| `description` | freiwillige Beschreibung aus dem Textfeld | Kamera-Ablauf |
| `meal_text` | nur bei „Beschreiben statt fotografieren“: der eingegebene Satz (max. 280 Zeichen); statt Foto geht ein leeres weißes Bild mit | Beschreiben-Blatt |
| `user_correction` | nur nach „Korrigieren“: was der Nutzer ergänzt (Was, Menge, Soße) | Korrigieren-Blatt |
| `style` | `strict`, `keto` oder `lowcarb` | Fragebogen |
| `remaining_net_carbs` | Rest des Tagesbudgets in ganzen Gramm | auf dem Gerät gerechnet |
| `avoid` | was der Nutzer nicht isst (z. B. „pork, nuts“) | Fragebogen |
| `locale`, `region`, App-Kennung, zufällige Geräte-Kennung | Sprache, Land, Missbrauchsschutz | Kern |

**Nicht** übertragen: Gewicht, Größe, Alter, Geschlecht, Medikamenten-, Schwangerschafts- und Essstörungs-Angaben,
Tagebuch. Geprüft am gebauten Stand durch den Abfang-Test `Tests/DataSheetTests.swift` (jede Anfrage Feld für Feld gegen diese Liste).

## Schutz
- Ab 18 (Geburtsjahr im Fragebogen). Hinweis „keine medizinische Beratung“, eigener Text mit „kein Rat zu Medikamenten“.
- **Diabetes- oder Blutdruck-Medikamente** (Ja oder „weiß nicht“): Hinweis, Keto vorher ärztlich zu besprechen.
  Die KI-Anleitung verbietet jeden Rat zu Medikamenten, Insulin, Fasten und extremem Verzicht.
- **Schwanger oder stillend:** Budget automatisch mindestens 100 g (kein strenges Keto) plus Hinweis.
- **Essstörung** (jetzt/früher oder keine Angabe): keine Kalorien in der App, kein Kaloriendefizit,
  Hilfe-Adressen (Kern-Baustein `HelpResourcesView`) auf der Startseite und im Profil.
- Niedriger BMI: kein Defizit, Hinweis auf ärztliche Beratung.

## Offene Punkte (Niels)
- Name prüfen (Markenrecht, App Store). „Ketoblick“ ist ein Arbeitsname.
- Datenschutz- und Hilfeseite: Name, Anschrift, E-Mail eintragen (gelb markiert).
- App-ID, App in App Store Connect und die zwei Abos (Jahr, Monat; bewusst kein Wochenabo) anlegen (wie in `docs/EINRICHTUNG.md`).
- App-Store-Kategorie „Gesundheit und Fitness“, Altersfreigabe 18+ wie bei GainPlate.

## Wünsche an den Kern
- `CountUp` zählt nur beim ersten Erscheinen; für live geänderte Zahlen (Tausch, Portion) wird die Ansicht über
  `.id(...)` neu erzeugt. Schöner wäre ein Kern-Baustein, der von altem zu neuem Wert zählt.
- Schließen-Knopf in `HelpResourcesView` (die App legt ihn selbst in die Werkzeugleiste).
- Beispielpreise der Bezahlseite (`PlanOffer.samples`) zeigen fest „3 Tage gratis“; mit `trialDays: 7` sollte das Foto 7 Tage zeigen (`config.trialDays` statt 3).
