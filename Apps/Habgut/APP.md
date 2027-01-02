# Habgut

**Zweck:** Hausrat Raum für Raum per Foto erfassen, Vorschläge abhaken, Belege dazulegen. Im Ernstfall in Minuten
die Liste haben, die der Versicherer sehen will. Ob die Versicherungssumme reicht, sagt Habgut bewusst nicht.

**Zielgruppe:** Mieter und Eigentümer in Ländern mit Euro (die App rechnet nur in Euro) mit Hausratversicherung, die nie
eine Inventarliste angelegt haben, weil Abtippen zu mühsam ist.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.habgut` |
| Proxy-ID | `inventory` (`proxy/src/recipes/inventory.ts`) |
| Abos | `habgut.premium.yearly` **35,99 €** (7 Tage gratis), `habgut.premium.monthly` **4,99 €**. **Kein Wochenabo, kein Einmalkauf** (Entscheidung Niels 28.11.: 7 Tage gratis, dann Abo, etwa 10 % unter der Konkurrenz). Bezug: Retinelle 39,90 €/Jahr und 5,69 €/Monat, Under My Roof 39,99 €/Jahr und 5,99 €/Monat (Store DE, Stand 2026-11-28, `docs/branche/funktionen/Habgut.md`) |
| Gratis | 5 Raumfotos. Immer gratis und unbegrenzt: Eintragen von Hand, Ändern, Abgleich mit der Versicherungssumme, Schadensliste, PDF, Tabelle, Sicherung |
| Aufbau | Leitbild **Das Modell deiner Wohnung** (`LEITBILD.md`, 25.12.2026): Die Wohnung ist ein Modell schräg von oben mit wiedererkennbaren Möbeln. Leere Räume tragen ein Plus, im Schadensfall bleibt von fehlenden Sachen nur die rote Form. Eigene Begrüßung → eine Frage (Räume, überspringbar) → leerer Grundriss → erstes Raumfoto → Raum erfasst. Eigene Bezahlseite, klassische Leiste ohne schwebenden Kamera-Knopf, Systemschrift |
| Farben | Weiß `#FFFFFF`, Blau `#1F4E8C`, dunkel `#0B0F15` mit `#8FB6EA`; Rot `#C22F25` nur für „weg oder beschädigt“ |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL; Umschalter unter „Ich“; Texte aus `tools/texte.py` |
| Bereiche | Zuhause · Liste · Versicherung · Ich |

## Eigener Nutzen
- **Raumfoto → Liste zum Abhaken:** bis zu 25 Gegenstände mit heutigem Neuwert als Spanne, Sicherheitsstufe,
  „warum dieser Wert“, Wertsachen-Kennzeichen, Ort der Seriennummer. Marke nur, wenn lesbar. Gleiches wird
  zusammengefasst (4 Stühle). Was schon im Raum steht, bekommt die KI mit, damit nichts doppelt kommt.
- **Ein Foto genügt:** Die Auswertung startet nach dem ersten Raumfoto sofort. Andere Raumseite und Typenschild nimmt man auf,
  wenn man in der Kamera vorher „Weitere Fotos“ einschaltet (Tipp in der Kamera). Dunkle oder unscharfe Fotos hält schon das iPhone an, ohne sie zu senden.
- **Eintrag wie der Versicherer ihn will:** Bezeichnung, Marke/Modell, Seriennummer, Anzahl, Zustand, Kaufdatum,
  Kaufpreis, Neuwert heute, Foto, Belegfoto, Notiz, Raum. Der heutige Wert trägt sein Etikett („eigene Angabe“,
  „KI-Schätzung“ oder „nur Kaufpreis“); Kaufpreis und Beleg werden getrennt davon als Nachweis geführt.
- **Liste neben der Versicherungssumme:** Liste (Spanne) und Summe aus dem Vertrag nebeneinander, Anteil in Prozent,
  Wertsachen gesondert. Bewusst ohne Urteil („reicht“/„unterversichert“) und ohne Faustregel: Das entscheidet der Vertrag.
- **Schadensakte:** bleibt offen, bis der Nutzer sie schließt. Ursache, Tag, Raum im Grundriss antippen,
  einzelne Sachen oder den ganzen Raum markieren, je Sache gestohlen/beschädigt/zerstört, Schritte je Ursache abhaken, Schadennummer und
  Aktenzeichen, PDF (bei Einbruch mit Liste für die Polizei). Schritte nach
  [Verbraucherzentrale](https://www.verbraucherzentrale.de/wissen/geld-versicherungen/weitere-versicherungen/wohnungseinbruch-wann-zahlt-die-hausratversicherung-20254) und
  [Finanztip](https://www.finanztip.de/hausratversicherung/schadensfall/); keine pauschale Frist.
- **Nummern auf dem Foto:** Jede gefundene Sache hat eine Nummer auf dem Foto, auf dem sie steht, und bekommt daraus ihren eigenen
  Bildausschnitt; alle Raumfotos bleiben beim Raum, ein Foto vom Typenschild kommt zu seiner Sache.
- **Nichts doppelt:** Steht etwas vielleicht schon in der Liste, zeigt Habgut beide im Vergleich und fragt „Ist das dieselbe Sache?“.
- **Belege** aus Kamera, Mediathek oder als PDF (bis 5 Seiten). Beträge in fremder Währung bleiben in dieser Währung stehen,
  werden nicht umgerechnet und zählen in keiner Summe; ist die Währung unklar, fragt Habgut nach.
- **Belegbetrag bleibt fest:** Er gilt für alle Stücke zusammen und verteilt sich neu, wenn sich die Anzahl ändert. „Laut Beleg“ steht
  nur an diesem Betrag, bei einem Teil der Stücke steht der ganze Betrag dazu.
- **Teilmengen im Schadensfall:** „2 von 4 Stühlen“, gleich in App, PDF und Liste für die Polizei.
- **Export und Sicherung immer frei:** Inventarliste als PDF nach Räumen mit Summen, Tabelle (CSV für Excel),
  Sicherungsdatei mit allem (Format versioniert und getestet), auf einem zweiten Gerät vollständig einlesbar, ohne Doppelte, Berichtigungen kommen mit.
- **Ein nächster Schritt** auf der Übersicht: nächster Raum → Belege der teuersten Stücke → Sicherung → Summe. Ist viel Neues
  ungesichert (10 Sachen, ein neuer Raum) oder die Sicherung bei Änderungen älter als 7 Tage, geht die Sicherung vor.
- **Neue Gestaltung zum Testen (`LookVariant.bold`):** „Zuhause“ als aufgeschnittenes Haus vor Blau, nur in Testversionen unter „Ich“ umschaltbar (`-lookVariant bold`); bei größter Schrift gilt die bisherige Seite. Vor dem Einreichen `LookVariant.inThisBuild` auf `false` stellen.
  Dazu die Schadensakte am Anfang (`ClaimStart.swift`: erst die Ursache, dann je Seite ein dringender Schritt, bis etwas markiert ist) und
  „kein Hausrat zu erkennen“ mit drei Schritten und „Von Hand eintragen“ (`NothingFoundPage.swift`).
  Nach dem Foto kommt zuerst jede offene Frage „Ist das zweimal dieselbe Sache?“ auf einer eigenen Seite (`TwinQuestionPage.swift`): Raum klein, Frage groß, beide Aufnahmen
  untereinander über die ganze Breite mit Schild („Neues Foto“/„Schon in der Liste“ oder „Foto 1“/„Foto 2“), Name und Wert, „Ja, dieselbe“/„Nein, zwei Stück“ gleichwertig im
  Daumenbereich, darunter „Danach: 7 Sachen auswählen“ oder „Danach noch 1 Frage“. Keine Summe, kein Raumfoto, kein Übernehmen. Ab der zweiten Frage nimmt „Rückgängig“ die vorige
  Antwort zurück; über der Liste steht zu jeder Antwort eine Zeile zum Ändern.
  Dann die Liste (`ResultPickPage.swift`): im Kopf nur Raum, „Alle auswählen“ und Schließen; das Foto mit gleich großen Marken zum Antippen (blau mit Haken = ausgewählt,
  weißer Ring mit Plus auf dunklem Grund = nicht, „=“ = schon in der Liste), keine Nummern. Je Zeile ein Bild 56 × 42 aus dem Foto, Name, Spanne (bei mehreren Stücken „zusammen“),
  rechts der Haken-Kreis; Tippen auf Marke oder Zeile hebt beide kurz hervor. Erst bei einer ausgewählten Sache steht blau hinter dem Preis „Anzahl stimmt?“ oder
  „Größe 160 × 230 cm?“ und öffnet das Blatt dazu. Passt nicht alles ins erste Bild, steht unten „Noch 2 Sachen“ (Tippen rollt weiter). Fest am Fuß der Hinweis zur Schätzung und
  der Hauptknopf „2 Sachen übernehmen · 1.060–1.680 €“, in zwei Zeilen, wo eine nicht reicht. Beispieldaten tragen auf beiden Seiten das Schild „Beispiel, nicht aus deinem Foto“,
  immer als ganzen Satz und ohne eine Marke zu verdecken. Voller Name, Begründung, Seriennummer und Wertsachen-Hinweis stehen unter „Anzahl und Einzelheiten“.
- **Sperre mit Face ID oder Code**, jährliche Erinnerung „Neues dazugekommen?“.

**Abgrenzung:** Hausakte ordnet Papiere und Fristen (ohne Hausrat, ohne KI-Fund). Fundwert fragt nach Alter und
Sammlerwert und teilt Erbstücke auf. Wiederwert schreibt Verkaufsanzeigen. Habgut fragt nur: Was steht wo, was kostet
es heute neu, und was davon ist betroffen, wenn etwas passiert?

## Sicherheit und Ehrlichkeit
- KI-Werte heißen überall „geschätzt“, nie „Versicherungswert“ oder „Gutachten“. Satz im PDF: „Schätzung aus einem
  Foto, kein Nachweis. Als Beleg zählen Foto, Rechnung und Kaufdatum.“
- Ohne eingerichteten Dienst sagt die App, dass die Auswertung nicht möglich ist, und bietet das Eintragen von Hand an; das
  Beispiel-Ergebnis gibt es nur für Bildschirmfotos.
- Die Gesamtsumme bleibt eine Spanne, solange geschätzte Werte darin sind.
- Raumfotos gehen zur Auswertung an den KI-Dienst (Satz auf Begrüßung und Plan). Belege werden nie übertragen.
  Die KI ist angewiesen, Personen und Unterlagen nicht auszuwerten; Tipp vor dem Foto.
- Versicherungs-Check als Hinweis mit Quelle, nie als Urteil.

## Datenblatt (was das Gerät verlässt)

Gespeichert wird nur auf dem iPhone. Bei jeder Foto-Erfassung, erst nach der Zustimmung im Kern, geht an den
Vermittler (Cloudflare Worker) und von dort an den KI-Dienst (OpenAI):

| Feld | Wann | Inhalt |
| --- | --- | --- |
| Fotos | jede Erfassung | 1 bis 3 verkleinerte Fotos (Raum, andere Raumseite, Typenschild), ohne Ort und Kameradaten |
| `room` | wenn für einen Raum fotografiert wird | Raumart auf Englisch, z. B. „living room“ (nicht der eigene Raumname) |
| `known_items` | wenn der Raum schon Einträge hat | Namen von bis zu 20 Einträgen, höchstens 280 Zeichen |
| `description` | nur wenn eingetippt | freiwillige Beschreibung |
| `region`, Sprache | immer (Kern) | Land und Sprache des iPhones |
| Gerätekennung | immer (Kern) | zufällige Kennung zur Begrenzung der Anfragen, nicht gespeichert |

**Zurück kommt** je Sache auch ihre Stelle im Foto (`spot_photo`, `spot_x`, `spot_y`, 0 bis 1000), ein mögliches
Foto vom Typenschild (`label_photo`) und ihre Form im Modell der
Wohnung (`shape`, z. B. `sofa`). `shape` ist nur für das Bild; fehlt es, nimmt die App die übliche Form nach Art und Raum.

**Nie übertragen:** Belege (Foto und PDF), Schadensakte, Kaufpreise, Kaufdaten, Seriennummern, Notizen, Versicherungssumme,
Sicherungsdateien. PDFs, Tabellen und Sicherungen gehen nur dorthin, wohin der Nutzer sie selbst teilt.
Urteilsfärbende Angaben: keine (die frühere Frage nach der Ausstattungsklasse wurde entfernt).
Noch nicht am gebauten Stand geprüft (kein Aufruf vor Zustimmung, keine Ortsdaten): deshalb A17 höchstens teilweise.

## Bedarfsblatt

| Frage | Antwort (Annahmen gekennzeichnet) |
| --- | --- |
| Wer zahlt? | Haushalte mit Hausratversicherung, die einmal ordentlich erfassen wollen; Anlass oft Umzug, neuer Vertrag, Einbruch in der Nachbarschaft, Schaden |
| Wie oft? | Einmal groß (ein Abend), danach selten (Neukauf, jährliche Erinnerung). Schadensfall selten, dann dringend |
| Heutige Alternative | Kostenlos: Raumvideo mit dem Handy, Rechnungsordner. Handarbeits-Apps einmalig ca. 24 $ (Home Inventory) oder gratis bis 200 Einträge (HouseBook) |
| Abo oder Einmalkauf? | Entschieden (Niels, 28.11.): 7 Tage gratis, dann Abo; Jahr 35,99 €, Monat 4,99 €, etwa 10 % unter Retinelle/Under My Roof. Preis und Tag der ersten Abbuchung stehen auf der Bezahlseite. Export und Sicherung bleiben ohne Abo frei, damit seltene Nutzung nicht bestraft wird |
| Zurückstellen, wenn | der Freigabetest den Zielwert verfehlt oder Nutzer im Vergleich mit dem Raumvideo keine Zeit sparen; dann Versprechen verkleinern auf „Liste und Belege ordnen“ ohne Wertschätzung |

Preise werden in App Store Connect eingetragen (nicht im Code); die Bezahlseite zeigt die Preise aus dem Store.

## Fotos vor dem Store
- **Es gibt noch kein echtes Foto.** Das Beispielzimmer (`demo-scan.jpg`) und alle Möbel sind selbst berechnete Bilder
  (`tools/bilder`), keine fremden Vorlagen. In der App steht am Beispiel-Ergebnis „Beispiel“; auf Store-Bildern nicht als echtes Foto ausgeben.
- Gebraucht: ein echtes Querformat-Foto (mindestens 2.400 × 1.920) eines Wohnzimmers von vorn mit grauem Stoffsofa, zwei weißen
  Regalen mit etwa 60 Büchern, Fernseher an der Wand, Stehlampe, Couchtisch und Teppich; ohne Personen, Briefe und Marken.
  Danach `spot_x`/`spot_y` in `DemoInventory.json` neu setzen.

## Offen für Niels
- Name und Anschrift in `docs/habgut/privacy.html`, Support-E-Mail in `docs/habgut/support.html`.

## Wünsche an den Kern
- **A21:** Zustimmungs-Bildschirm vor dem ersten Foto mit Namen des KI-Dienstes (Kern-Runde 1, noch nicht im Sammelzweig).
- „Neu schätzen“ für einen einzelnen Eintrag mit geänderter Marke (Text-Modus ohne Foto, Kern-Runde 2).
