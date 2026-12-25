# Ketoblick (Arbeitsname)

**Zweck:** Mahlzeit fotografieren und sofort sehen, wie viele **Netto-Kohlenhydrate** darauf sind, ob sie ins
Tagesbudget passen und wie man sie mit einem **Low-Carb-Tausch** senkt. Für Menschen, die Keto oder Low-Carb essen.

**Zielgruppe:** Erwachsene (18+) in Deutschland, Österreich und weltweit, die Keto, sanftes Keto oder Low-Carb
ausprobieren oder durchhalten wollen und keine Lust auf Nährwert-Tabellen haben.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.ketoblick` |
| Proxy-ID | `keto` (`proxy/src/recipes/keto.ts`) |
| Abos | `ketoblick.premium.yearly` (Vorschlag 39,99 €, 7 Tage gratis, dann Abo; die Beispielpreise für Bildschirmfotos im Kern sind 29,99 € und 4,99 €, die App zeigt immer den Preis von Apple), `ketoblick.premium.monthly` (7,99 €) |
| Gratis | 3 Foto-Analysen; selbst eintragen, Dose, Verlauf und Etappen bleiben frei |
| Aufbau | Leitidee „Die Dose“ (`LEITBILD.md`). Reiter Heute, Verlauf, Ich; Fotografieren und „Ohne Foto“ fest unter der Dose. Eigene Begrüßung → Größe der Dose (Budget) → Fragebogen → Plan → App (Bezahlseite erst nach den Gratis-Analysen, eigene Seite `KetoPaywall`), ruhiger Analyse-Moment, Kamerarahmen mit Ecken |
| Farben | Aubergine `#5B2350` / dunkel `#8C4A80`, Schrift-Akzent dunkel `#D9A0CF`, Flieder `#CFC4D0`; keine Ampelfarben |
| Datenschutz | `docs/ketoblick/privacy.html`, `docs/ketoblick/support.html` |

## Eigener Nutzen (anders als die anderen Apps)
- **Tagesbudget Netto-Kohlenhydrate** aus dem Fragebogen: streng 20 g, Keto 30 g, sanft 50 g, Low-Carb 100 g
  (jederzeit unter „Ich“ änderbar). Eiweiß und Fett als Richtwert dazu.
- **Die Dose für den Tag:** Innenbreite = Budget, jede Mahlzeit ein Foto mit der Fläche ihrer Netto-Kohlenhydrate, in der Leere steht der Rest.
  Über dem Budget ragt das Essen heraus („mehr als geplant“, ab 50 % darüber „deutlich mehr“). Bezieht sich nur auf das Budget, nie auf den Körper.
- **Ergebnis:** passt, passt wahrscheinlich, knapp zu viel oder passt nicht rein, dazu der eine Schritt, mit dem es passt (Tausch, Beilage weglassen,
  halbe Portion). Spanne auf dem Foto, Soße und Portion verändern das Fach sofort. Beim Rollen: weitere Tausche, Bestandteile zum Abwählen,
  versteckte Kohlenhydrate, Nährwerte, Name, Herkunft der Werte, Korrigieren.
- **Low-Carb-Tausch zum Foto:** bis zu drei Vorschläge; gespeichert wird das getauschte Gericht mit eigenem Namen als helles Fach ohne das alte Foto, die Ersparnis wird gezählt.
- **Verlauf:** sieben kleine Dosen im selben Maßstab, „5 von 6 Tagen“ (der laufende Tag zählt noch nicht), Etappen 1, 3, 7, 14, 30 Tage im Budget
  (zusammengezählt), fünf Wochen als Kalender mit Wochentagen und Monaten, Durchschnitt, Serie, Ersparnis, Tagebuch der letzten zwei Wochen, Export als Tabelle.
- **Etiketten richtig gerechnet:** In Europa sind Ballaststoffe bei „Kohlenhydrate“ schon abgezogen, in den USA und Kanada nicht. Der Vermittler
  rechnet je Etikett-Art nach (`labelNetCarbs` in `keto.ts`), „Selbst eintragen“ bietet dieselbe Rechnung (`LabelCarbs`).
- Eintragen ohne Foto: beschreiben (zählt als Auswertung) oder selbst eintragen (immer frei).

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
  Hilfe-Adressen (Kern-Baustein `HelpResourcesView`) auf der Startseite direkt unter der Dose und unter „Ich“.
- Niedriger BMI: kein Defizit, Hinweis auf ärztliche Beratung.

## Fotos vor dem Store
Alle Beispielfotos sind CC0 (`Resources/DemoPhotos/LIZENZEN.md`). Besser wären eigene oder freie Fotos ab 1200 px, von oben, neutrales Licht:
- Spiegeleier auf einem Teller ohne Toast (das jetzige ist ein Ausschnitt von einem Toast).
- Hähnchen ohne Glasur (die Glasur passt schlecht zu 4 g).
- Ein kohlenhydratreiches Gericht für den Tag über dem Budget.
- Dieselbe Bowl mit echtem Halloumi für die Bezahlseite.

## Offene Punkte (Niels)
- Name prüfen (Markenrecht, App Store). „Ketoblick“ ist ein Arbeitsname.
- Datenschutz- und Hilfeseite: Name, Anschrift, E-Mail eintragen (gelb markiert).
- App-ID, App in App Store Connect und die zwei Abos (Jahr, Monat; bewusst kein Wochenabo) anlegen (wie in `docs/EINRICHTUNG.md`).
- App-Store-Kategorie „Gesundheit und Fitness“, Altersfreigabe 18+ wie bei GainPlate.

## Wünsche an den Kern
- Schließen-Knopf in `HelpResourcesView` (die App legt ihn selbst in die Werkzeugleiste).
