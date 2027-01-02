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
| Sprachen | DE, EN, FR, ES, IT, PT (Portugal), NL, PL: App-Texte, Wortlisten der Logik, Store-Texte, Hilfe- und Datenschutzseite. Übersetzungen nicht von Muttersprachlern gegengelesen |
| Datenschutz | `docs/ketoblick/privacy.html`, `docs/ketoblick/support.html` |
| Store-Texte | `docs/store-texte-entwurf.md` (DE, EN), `docs/store-texte-sprachen.md` (sechs weitere), Entwurf |

## Eigener Nutzen (anders als die anderen Apps)
- **Tagesbudget Netto-Kohlenhydrate** aus dem Fragebogen: streng 20 g, Keto 30 g, sanft 50 g, Low-Carb 100 g
  (jederzeit unter „Ich“ änderbar). Eiweiß und Fett als Richtwert dazu, sobald die freiwilligen Angaben zum Körper unter „Ich“ da sind.
- **Die Dose für den Tag:** Innenbreite = Budget, jede Mahlzeit ein Foto mit der Fläche ihrer Netto-Kohlenhydrate, in der Leere steht der Rest.
  Über dem Budget ragt das Essen heraus („mehr als geplant“, ab 50 % darüber „deutlich mehr“). Bezieht sich nur auf das Budget, nie auf den Körper.
- **Ergebnis:** passt, passt wahrscheinlich, knapp zu viel oder passt nicht rein, dazu der eine Schritt, mit dem es passt (Tausch, Beilage weglassen,
  halbe Portion). „Das passt rein“ steht nur da, wenn Zahl, Menge und offene Fragen geklärt sind; sonst „Noch unklar“ mit der einen Frage, die es klärt.
  Widersprechen sich zwei gelesene Etikett-Werte, steht „Bitte prüfen“ mit beiden da, nie 0 g. Ohne Bestandteile gibt es keine Angabe. Spanne auf dem Foto, Soße und Portion verändern das Fach sofort. Beim Rollen: weitere Tausche, Bestandteile zum Abwählen,
  versteckte Kohlenhydrate, Nährwerte, Name, Herkunft der Werte, Korrigieren.
- **Low-Carb-Tausch zum Foto:** bis zu drei Vorschläge; gespeichert wird das getauschte Gericht mit eigenem Namen ohne das alte Foto; das Fach zeigt seine Bestandteile als beschriftete Farbfelder, die Ersparnis wird gezählt.
- **Neue Fassung (Test, `LookVariant.bold`):** In schmalen Fächern bleiben vier Fünftel des Gerichts sichtbar (`TilePhoto`), der Rest des Fachs ist dasselbe Foto unscharf. Im Verlauf stehen „gegessen“ und „frei“ einmal in den Balken selbst (`WeekWords`), „≈ 19 g drüber“ hinter der Linie.
- **Verlauf:** sieben kleine Dosen im selben Maßstab, „5 von 6 Tagen“ (der laufende Tag zählt noch nicht), Etappen 1, 3, 7, 14, 30 Tage im Budget
  (zusammengezählt), fünf Wochen als Kalender mit Wochentagen und Monaten, Durchschnitt, Serie, Ersparnis, Tagebuch der letzten zwei Wochen, Export als Tabelle.
- **Etiketten richtig gerechnet:** In Europa sind Ballaststoffe bei „Kohlenhydrate“ schon abgezogen, in den USA und Kanada nicht. Der Vermittler
  rechnet je Etikett-Art nach (`labelNetCarbs` in `keto.ts`), „Selbst eintragen“ bietet dieselbe Rechnung, je Portion (mit Zahl der Portionen) oder je 100 g. Mehrwertige Alkohole: Erythrit ganz abgezogen,
  alle anderen (Maltit, Xylit, Sorbit, Isomalt, Laktit, Mannit, unbekannte) zur Hälfte, Allulose nur beim US-Etikett ganz. Der Rechenweg steht beim Bestandteil.
  Quellen (alle nur Suchauszug): UCSF Diabetes Teaching Center (Hälfte-Regel), WebMD (Erythrit), VO (EU) 1169/2011 Anhang XIV, FDA-Leitlinie 2020 (Allulose).
- **Ohne KI-Adresse** (Vermittler nicht eingerichtet) sagt die App das ehrlich, zeigt kein Beispiel als eigenes Ergebnis und zählt nichts. Beispiele gibt es nur für Bildschirmfotos.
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
| `style` | `strict`, `keto` oder `lowcarb` | Fragebogen; fehlt ohne Grenze (Schwangerschaft, Stillzeit, SGLT2-Hemmer, Insulin) und mit einem Wert der Praxis |
| `remaining_net_carbs` | Rest des Tagesbudgets in ganzen Gramm | auf dem Gerät gerechnet; fehlt ohne Grenze |
| `avoid` | was der Nutzer nicht isst (z. B. „meat and fish“, „any animal product“, „gluten (wheat, rye, barley, spelt)“) | Fragebogen |
| `locale`, `region`, App-Kennung, zufällige Geräte-Kennung | Sprache, Land, Missbrauchsschutz | Kern |

**Nicht** übertragen: Gewicht, Größe, Alter, Geschlecht, Angaben zu Medikamenten, SGLT2-Hemmern, Nieren, Schwangerschaft und Essstörung,
Tagebuch. Geprüft am gebauten Stand durch den Abfang-Test `Tests/DataSheetTests.swift` (jede Anfrage Feld für Feld gegen diese Liste).

## Schutz
- **Angaben zum Körper freiwillig** (`BodySheet` unter „Ich“): Der Fragebogen fragt Größe und Gewicht nur beim Ziel „Abnehmen“, Geschlecht und Aktivität gar nicht.
  Fehlt eine Angabe, gibt es keine Richtwerte und kein Defizit; es wird nie ein Wert angenommen. Ohne Größe oder Gewicht lässt sich Untergewicht nicht ausschließen:
  kein Rat zum Weglassen, dafür der Hinweis auf die Arztpraxis im Plan und auf „Heute“. Die Schwangerschaftsfrage geht an alle; ein „Ja“ gilt immer.
- **Wann ärztliche Hilfe nötig ist** (Übelkeit, Erbrechen, schnelles Atmen) steht im Plan und in den ersten Tagen unter „Etappen“ bei jeder Tagesgrenze (`FirstDays`).
  „Viel trinken“ fehlt nur bei Nierenkrankheit, Blutdruckmitteln und Essstörung; „Müdigkeit ist häufig“ steht nur ohne Schutz-Hinweis und bei bekanntem Gewicht.
- Ab 18 (Geburtsjahr im Fragebogen). Hinweis „keine medizinische Beratung“, eigener Text mit „kein Rat zu Medikamenten“.
- **SGLT2-Hemmer** (Wirkstoffe auf „-gliflozin“): eigene Frage, unabhängig vom Grund der Einnahme. „Ja“ und „weiß nicht“ führen zum selben Hinweis:
  Ketoazidose ist auch bei normalem Blutzucker möglich, Warnzeichen, dann sofort Notruf, nichts eigenmächtig absetzen.
  Nur Tagebuch: keine Grenze, kein Urteil, keine Tausche, keine Richtwerte, kein Defizit, keine Serien und Abzeichen. Handelsnamen je Land, auch Kombi-Mittel mit Metformin (Xigduo, Synjardy, Schweiz Jardiance Met, Polen Diaflix Combo): `MedNames`.
- **Insulin oder andere Mittel, die Unterzucker auslösen können** (Ja oder „weiß nicht“): ebenso nur Tagebuch. Eine Grenze gibt es nur, wenn die Person
  den mit ihrer Praxis vereinbarten Wert unter „Ich“ selbst einträgt (20 bis 400 g, kein Vorschlag). Unter 50 g fragt die App nach, ob die Praxis genau diesen Wert vereinbart hat.
  Auch dann keine Tausche, kein Defizit, keine Serien. Dass niemand aus den Werten eine Insulin-Dosis
  berechnen soll, steht im Hinweis („Heute“, Plan), beim Ergebnis, bei „Selbst eintragen“, im Verlauf, im Kalender und in jeder Zeile der Tabelle.
  Spritzen mit Insulin und GLP-1 zugleich (Suliqua, in USA und Kanada Soliqua, dazu Xultophy) zählen als „Ja“ und sind genannt.
- **Anderes Mittel gegen Diabetes** (z. B. Metformin oder GLP-1-Spritze, eigene Antwort bei der Insulin-Frage): Hinweis, vor Keto mit der Praxis zu sprechen,
  und kein Rat zum Weglassen; Grenze, Tausche und Abzeichen bleiben.
- Die Antworten zu Medikamenten sind unter „Ich“ jederzeit änderbar (`MedsSheet`).
- **Bezahlseite und Analyse-Schritte je Plan** (`PaywallText`, `ScanSteps`): Ohne Tausche verspricht die Seite nur das Tagebuch, ohne Tausch-Beispiel und ohne „passt es“.
- **Blutdruckmittel allein** (Ja oder „weiß nicht“): Hinweis; Grenze, Defizit und Abzeichen wie bei anderen, kein Rat zum Weglassen.
- Wer nur die alte Sammelfrage „Diabetes oder Bluthochdruck“ mit Ja beantwortet hat, wird neu gefragt; bis dahin nur Tagebuch.
- Die KI-Anleitung verbietet jeden Rat zu Medikamenten, Insulin, Fasten und extremem Verzicht.
- **Nierenkrankheit** (Ja oder „weiß nicht“): kein Eiweiß-Ziel, Hinweis auf die Praxis.
- **Schwanger oder stillend:** keine Keto-Grenze, kein Rest und kein Urteil, nur Tagebuch, Hinweis auf die Praxis.
- **Essstörung** (jetzt, früher oder keine Angabe): keine Kalorien, keine Serien, Abzeichen und Etappen, kein Kaloriendefizit,
  Hilfe-Adressen des eigenen Landes (Kern-Baustein `HelpResourcesView`) direkt unter der Dose und unter „Ich“.
- **Fachlich gegenzulesen:** die drei Fragen zu Medikamenten und ihre Folgen, ob ein selbst eingetragener Praxis-Wert bei Insulin erlaubt ist, ob bei
  anderen Diabetes-Mitteln (z. B. Metformin allein) ein Hinweis ohne Sperre reicht, die Rückfrage unter 50 g, der Satz zur Insulin-Dosis, die Handelsnamen je Land, ob Defizit und Abzeichen bei Blutdruckmitteln vertretbar sind.
- Mit einem dieser Hinweise: kein Rat zum Weglassen, keine Tipps zu den ersten Tagen, neutrale Überschriften. Keine Belohnungssprache für Verzicht.
- Niedriger BMI: kein Defizit, Hinweis auf ärztliche Beratung.
- Quellen, alle nur Suchauszug und vor dem Einreichen fachlich gegenzulesen: EMA (Ketoazidose unter SGLT2-Hemmern), PMC8325382 und PMC7924151 (Fälle unter Keto),
  National Academies DRI (175 g Schwangerschaft, 210 g Stillzeit), PMC4591635 und PMC10634626 (Ketoazidose in der Stillzeit), KDIGO 2024 (Eiweiß bei Nierenkrankheit).

## Fotos vor dem Store
Herkunft und Lizenz: `Resources/DemoPhotos/LIZENZEN.md`. Ein Foto steht überall für dieselbe Zahl: Spaghetti 46 g, Halloumi-Salat 11 g (Datei `demo-tofu.jpg`),
Grünkohlsalat mit Ei 9 g, Hähnchen mit Grünkohl 4 g, Spiegeleier 3 g. Das Beispiel zum Tausch ist Spaghetti gegen Grünkohlsalat.

## Offene Punkte (Niels)
- Name prüfen (Markenrecht, App Store). „Ketoblick“ ist ein Arbeitsname.
- Datenschutz- und Hilfeseite: Name, Anschrift, E-Mail eintragen (gelb markiert).
- App-ID, App in App Store Connect und die zwei Abos (Jahr, Monat; bewusst kein Wochenabo) anlegen (wie in `docs/EINRICHTUNG.md`).
- App-Store-Kategorie „Gesundheit und Fitness“, Altersfreigabe 18+ wie bei GainPlate.

## Wünsche an den Kern
- Schließen-Knopf in `HelpResourcesView` (die App legt ihn selbst in die Werkzeugleiste).
