# GainPlate (Kalorama), Runde 3: N1 bis N4 und K1 bis K11

**Stand:** Zweig `claude/gp-0356-auswahl`, Commit `890fcb84ab2989e508443d3114a3db315292db3a` (vorher `24227ff5141266c2c4cba55d240de62382510f2c`).
Nicht am Gerät und nicht auf einem Mac gebaut; Bau und Tests laufen auf GitHub.

## Prüflauf
- Prüfzweig `claude/pruef-gainplate3`, Commit `94d2d7c7e76debfad6816dd869deffa16bab3afb`, macos-26-intel, nur GainPlate.
- **Bau und Tests: Lauf 52216920228.** Angelaufen, Ergebnis offen.
- **Voller Fotosatz: Lauf 52216919630** (fünf Teile, dazu 18 Hauptseiten auf einem kleinen iPhone, hell und dunkel, Namen `klein-…`). Angelaufen, Fotos nicht angesehen.
- Hier gelaufen: Übersetzungsprüfung in Ordnung; 109 Gerichte ohne Abweichung; Wochenplan-Rechnung auf Linux (43.008 Tage, alle 128 Ausschluss-Kombinationen, eigene Ziele 1.300 bis 4.500 kcal): kein Tag verfehlt, größte Abweichung 5,9 %, kein leerer Platz. Alle geänderten Swift-Dateien nur auf Schreibfehler geprüft, nicht übersetzt.

## Punkte
| Punkt | Änderung | Test |
|---|---|---|
| N1 | Ohne KI-Adresse ehrliche Meldung auf allen Wegen (Foto, Text, Speisekarte, Rezept, Reste, eigenes Lebensmittel); nichts wird eingetragen oder gezählt. Beispiel nur für automatische Fotos | `Nachpruefung28KIAdresseTests`, `Z2ErrorStatesTests` |
| N2 | Aufnahmezeit und Zeitzone bleiben an der Karte, auch über Mitternacht und Reisen; „Eintrag für: …“ steht auf der Karte und ist änderbar | `Nachpruefung28AufnahmezeitTests` |
| N3 | Portionen 0,25 bis 2; Wochenplan und „Passt zu mir“ höchstens 10 % daneben, sonst wird es gesagt (nur Beerenquark ab 3.300 kcal) | `Nachpruefung28WochenplanTests`, `GainPlanTests` |
| N4 | Kern-Commit `b2a1e7da493301b7054d673380ddd4ca245e895a` von Ketoblick unverändert übernommen (hier `04d222c4635cd112f978c96def47df0fe1a63e7c`) | `HelpResourcesTests` (Kern) |
| K1 | Geräte-Kennung in `PrivacyInfo.xcprivacy`, Datenschutzseite Englisch, Store-Angaben | `testDeviceIDIsDeclaredEverywhere` |
| K2 | „Löschen“ nennt, was bleibt: Schlüsselbund, Apple Health, Sicherungen (Seite und App) | `testDeletingSaysWhatStays` |
| K3 | Gesundheitsfrage bei jedem Ziel; „trifft zu“ gibt auf dem Plan den Hinweis, vorher ärztlich zu klären | `testHealthQuestionIsAskedForEveryGoal`, `RecompGoalTests` |
| K4 | Fehlender Nährwert heißt „keine Angabe“ in Suche, Strichcode, Etikett, Eintrag | fünf Tests in `Nachpruefung28KleineTests` |
| K5 | Ausschluss Soja, dazu ein neues Frühstück (Kokosreis), damit kein Platz leer bleibt | `Nachpruefung28WochenplanTests` |
| K6 | Plan-Seite nennt den Grund, wenn die Untergrenze das Ziel hebt | `testPlanSaysWhyTheTargetIsRaised` |
| K7 | Eiweiß rechnet höchstens mit dem Gewicht bei BMI 30 (142 kg bei 180 cm: 175 g statt rund 256 g) | `testProteinHasAnUpperReferenceWeight` |
| K8 | „(ODbL)“ beim Strichcode, acht Sprachen | `testPackageSourceNamesTheLicence` |
| K9 | Einträge merken sich die Zeitzone und behalten nach einer Reise Tag und Uhrzeit | zwei Tests in `Nachpruefung28KleineTests` |
| K10 | STORE.md: Abnehmen aus, 29,99 / 8,99 €, Name Kalorama | `testStoreTextMatchesTheApp` |
| K11 | Pausen-Text ohne „sobald du die App öffnest“ | `testPauseTextDoesNotAskToOpenTheApp` |
| Schutz-Prüfung | `testGroupHeaderSpokenTexts` wieder da: Die vorgelesene Überschrift nennt im Schutzfall keine Kalorien | `Z2Da0027A11yTests` |

Bestehende Erwartungen geändert, weil sich die Regel geändert hat: Portionsgrenzen (`GainPlanTests`), Sichtbarkeit der Gesundheitsfrage (`RecompGoalTests`), Zahl der Gerichte 108 auf 109, eigener Fehlerfall (`Z2ErrorStatesTests`). Kein Test entfernt.

## Entscheidungen
- K6: Untergrenze bleibt (Schutz), dafür steht der Grund da.
- K3: „Trifft zu“ sperrt nichts, sondern weist auf ärztliche Klärung hin.
- K4: Gerechnet wird weiter mit 0, ein Satz sagt, dass es nicht mitzählt.
- K9: Einträge ohne gemerkte Zeitzone (alle bisherigen) werden nur gestempelt, nicht verschoben.
- Abnehmen bleibt aus.

## Offen
- Ergebnis beider Läufe, Fotos ansehen. Belege: P8 `kalorama-25`, P10 `kalorama-26`, P17 `kalorama-11`, `-26`, `-27`, P9 nur die Widget-Seite in der App (`62`, `64`, `66`). Das Widget auf dem Startbildschirm lässt sich nicht automatisch fotografieren, das bleibt ein Gerätetest.
- K9 gilt nur für Mahlzeiten; Wiegungen, Körpermaße und Wasser noch nicht.
- K4: Tagessumme und Tabelle führen den fehlenden Wert als 0; als eigenes Lebensmittel gespeichert steht dort 0 zum Nachtragen.
- Hilfe-Nummern: laut Kern-Commit nur aus Suchauszügen belegt, vor dem Hochladen auf den Seiten nachsehen. Spanien und Niederlande zeigen nur das Verzeichnis.
- Gesundheitsangaben in STORE.md („nein“) und `docs/gainplate/store-vorbereitung-block-2.md` („angeben“, wegen offener Kalorien) widersprechen sich weiter; nicht im Auftrag.
- Neue Übersetzungen nicht von Muttersprachlern gelesen.
- Name, Anschrift und E-Mail auf der Datenschutzseite: Inhaber. Testmodus ist noch an.

## Vor dem Hochladen zu veröffentlichen
- In dieser Runde kein KI-Rezept geändert (`proxy/` unverändert). Ob der veröffentlichte Vermittler den Stand dieses Zweigs hat, ist nicht geprüft. Die Datenschutzseite `docs/gainplate/privacy.html` muss neu veröffentlicht werden.
