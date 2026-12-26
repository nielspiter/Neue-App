# Lizenz der Bibeltexte · Lucevia

## Gültiger Stand seit 22.12.2026, zweite Fassung (ersetzt alles, was unten unter „Ältere Abschnitte“ steht)

**Anlass:** In der ersten Neufassung vom 22.12. hatte unsere eigene Umwandlung Texte beschädigt: Sie verglich mehrere Abschriften und
„verbesserte“ dabei Wörter (Luther, Segond), teilte Verse an falscher Stelle und ordnete einige Verse dem Nachbarn zu. Die Quellen waren
sauber. Alle acht Texte sind jetzt neu erzeugt, je Ausgabe aus genau einer Datei, ohne Vergleich mit früheren Fassungen.

| Text | Datei der Quelle (SHA-256) | Datei in der App | Verse |
| --- | --- | --- | --- |
| Lutherbibel 1912 | deu-luther1912.osis.xml (`5df33f4bf3e086b6490b467cf8ddbf4cf95126b2826efaddf17b223ddd07f92b`) | `luther1912.txt` | 31.102 |
| Berean Standard Bible | eng-bsb.usfx.xml (`7bf75004ecbc8901f179bd36078cf48fa4eb34cb2894791342ac840bcbf586fb`) | `bsb.txt` | 31.086 (16 textkritische Verse lässt die Ausgabe selbst weg) |
| Louis Segond 1910 | French.xml, github.com/christos-c/bible-corpus (`6910aa9541efcf27b5a1b34fd5d6ce5dc58037ed766351f2b069ed8141f72d77`) | `segond1910.txt` | 31.102 |
| Reina-Valera 1909 | spa-rv1909.usfx.xml (`b59592def67de45f223da447ea376627e586c6568531171019084117df503151`) | `rv1909.txt` | 31.102 |
| Riveduta 1927 (Luzzi) | ita-riveduta.osis.xml (`bdf01bc8e3d7b6a14b4f013e070a2b42e3689ba1febf1bce236290965e08472e`) | `riveduta1927.txt` | 31.102 |
| **Almeida Revista e Corrigida 1911** (neu, statt Bíblia Portuguesa Mundial) | por-arc1911.usfx.xml (`5b0aa2ed605a467e24c09855d46652478f537d31cbcf3fbae0db29c7f91af02e`) | `arc1911.txt` | 31.102 |
| Statenvertaling (Rechtschreibung 1888) | dut-statenvertaling.zefania.xml (`d2d2359a88179e308103b9cfca8b9cce101fcc321747700baa494672a562e752`) | `statenvertaling.txt` | 31.102 |
| Biblia Gdańska (1881) | pol-gdanska.osis.xml (`d1d44b3c1dec732897c7043865530958f60f04f471e147bbe0525981c301b9ae`) | `gdanska1881.txt` | 31.102 |

Quelle, wo nicht anders genannt: github.com/seven1m/open-bibles (Sammlung gemeinfreier Bibeln, dort als „Public Domain“ geführt), geladen
über raw.githubusercontent.com am 22.12.2026. Begründung „gemeinfrei“ je Ausgabe: siehe unten. **Almeida 1911:** João Ferreira de Almeida
† 1691, Revision vor über 110 Jahren; nicht verwechseln mit den geschützten Fassungen von 1969, 1995, 2009 (Sociedade Bíblica do Brasil).

**Ausnahme Haggai, niederländisch:** In der Quelldatei steht im ganzen Buch 38-mal derselbe Vers (Zefanja 2,15). Haggai kommt deshalb aus
`DutSVV.json` (github.com/scrollmapper/bible_databases, dieselbe gemeinfreie Statenvertaling, SHA-256 `3e26f268bfceb22ac99863f369351fc6c9c5fec3132a5d456fc005f705e73f4f`).

### Beweis
`tools/bibel/erzeugen.py` schreibt die Texte, `tools/bibel/pruefen.py` rechnet unabhängig davon nach (eigene Leseroutinen, kein gemeinsamer
Code): Quelle und App-Datei laufen Zeichen für Zeichen nebeneinander, jede Abweichung muss auf der Liste stehen und wird gezählt; eine
nicht gelistete bricht die Prüfung ab. Zugleich muss jede gedruckte Versnummer die der Quelle sein.

    python3 -I tools/bibel/pruefen.py <Ordner mit den Quelldateien>

Ergebnis 22.12.2026: alle acht Ausgaben bestanden, 7 × 31.102 und Berean 31.086 Verse, je 116 Überschriften. Prüfsummen (SHA-256) der App-Dateien
(`Resources/Bibel/`), auch im Test `testFilesAreTheProvenOnes`:

| Datei | SHA-256 |
| --- | --- |
| `luther1912.txt` | `22f9d7da0244c71d68a7a801004b5e7a6030ebef184b677f14c826f70cbf9b99` |
| `bsb.txt` | `b15dfbc75a643a4d4d5f4f9ea3ba9a0ce77694d17ae4c273d113942fa71b0202` |
| `segond1910.txt` | `ad70cfd49a89bdafb7ca3f9cd32bc71b267150354b42a4692e9c2ccbbc0c537b` |
| `rv1909.txt` | `29700e0eba2acf8cd6bedd4a7c7e7319142da20f0b761991c2cedbd214b86dca` |
| `riveduta1927.txt` | `c1d328fa910009178a08702fd5a1c1fc1b810fb6a439f21a54df20d10d33f0be` |
| `arc1911.txt` | `197b4061cdd81bcd213a3d25882cde74b6a142e7f9c41f893ddd552ffb8c039e` |
| `statenvertaling.txt` | `43dc5c8a47db427e2f46c7a7b3fb125db55c0edf669e6e15f179b67d6346dae5` |
| `gdanska1881.txt` | `21b7336ad908fe56ac624ad6b26c9ab1e5798c8000fa7a4382e03d8251dcd05c` |
| `stellen.txt` | `69cdf60b310d0b1f581e47ad807dd7a2389c80f8a5e6a4d4fc412da3d5fafc2d` |
| `umrechnung.txt` | `9d58faf226ba6cd8b2c26246e8a25c3c5842258cb587c01a9e83ff268734014e` |

### Jede Abweichung von der Quelle, gezählt

| Ausgabe | Anzahl | Art | Erklärung |
| --- | --- | --- | --- |
| `luther1912` | 2.060 | Apostroph | gerades oder verkehrtes Zeichen (' ` und ein Windows-Sonderzeichen) → ’ bzw. ‘ |
| `luther1912` | 1.075 | Anführungszeichen | gerade " → Zeichen der jeweiligen Sprache („ “, “ ”) |
| `luther1912` | 85 | Fußnote des Bearbeiters | nicht Teil des Bibeltexts, weggelassen |
| `luther1912` | 27 | Gedankenstrich | - als Gedankenstrich → – |
| `luther1912` | 25 | Leerzeichen vor Satzzeichen entfernt | nur Leerraum |
| `luther1912` | 13 | Leerzeichen an Satzzeichen ergänzt | nur Leerraum (Quelle: „Dieu,et“) |
| `luther1912` | 2 | Korrektur: Zeichenfehler der Quelldatei | jede Stelle einzeln in `pruefen.py` (`WOERTER`) |
| `luther1912` | 1 | doppeltes Satzzeichen | „,,“ oder „..“ → eines |
| `bsb` | 4.846 | Fußnote des Bearbeiters | nicht Teil des Bibeltexts, weggelassen |
| `bsb` | 3.097 | Zwischenüberschrift des Bearbeiters | nicht Teil des Bibeltexts, weggelassen (Psalm-Überschriften bleiben) |
| `bsb` | 27 | Leerzeichen vor Satzzeichen entfernt | nur Leerraum |
| `segond1910` | 47.890 | Apostroph | gerades oder verkehrtes Zeichen (' ` und ein Windows-Sonderzeichen) → ’ bzw. ‘ |
| `segond1910` | 1.806 | œ | „oe“ → „œ“ (coeur → cœur) |
| `segond1910` | 1.475 | Versnummer im Text | zweite Nummer in Klammern; steht jetzt in `stellen.txt` |
| `segond1910` | 1.135 | Korrektur: Bindestrich | Liste `segond_korrekturen.tsv` |
| `segond1910` | 440 | Absatzstrich | „-“ als Absatzmarke der Datei |
| `segond1910` | 325 | Korrektur: Wort | Liste `segond_korrekturen.tsv` |
| `segond1910` | 256 | Leerzeichen an Satzzeichen ergänzt | nur Leerraum (Quelle: „Dieu,et“) |
| `segond1910` | 99 | Gedankenstrich | - als Gedankenstrich → – |
| `segond1910` | 11 | Korrektur: Gedankenstrich | Liste `segond_korrekturen.tsv` |
| `segond1910` | 4 | Anführungszeichen | gerade " → Zeichen der jeweiligen Sprache („ “, “ ”) |
| `segond1910` | 2 | Korrektur: Apostroph | Liste `segond_korrekturen.tsv` |
| `segond1910` | 1 | doppeltes Satzzeichen | „,,“ oder „..“ → eines |
| `segond1910` | 1 | Leerzeichen vor Satzzeichen entfernt | nur Leerraum |
| `rv1909` | 5.486 | Zierbuchstabe am Anfang klein gesetzt | „EN el principio“ → „En el principio“ |
| `rv1909` | 16 | Versnummer erschlossen (in der Quelldatei an den vorigen Vers angehängt) | siehe unten |
| `rv1909` | 1 | doppeltes Satzzeichen | „,,“ oder „..“ → eines |
| `riveduta1927` | 33.992 | Apostroph | gerades oder verkehrtes Zeichen (' ` und ein Windows-Sonderzeichen) → ’ bzw. ‘ |
| `riveduta1927` | 7.825 | Anführungszeichen | gerade " → Zeichen der jeweiligen Sprache („ “, “ ”) |
| `riveduta1927` | 229 | Verweis auf hebräische/griechische Zählung | „(H9-5)“, „(G…)“ sind Verweise der Datei; daraus stammt die gedruckte Nummer |
| `riveduta1927` | 26 | Trennzeichen nach Psalm-Überschrift | „}“ |
| `riveduta1927` | 3 | Kapitelüberschrift im Text | „Matteo Capitolo N“ |
| `riveduta1927` | 1 | doppeltes Satzzeichen | „,,“ oder „..“ → eines |
| `arc1911` | 21.359 | Fußnote des Bearbeiters | nicht Teil des Bibeltexts, weggelassen |
| `arc1911` | 2.635 | Zwischenüberschrift des Bearbeiters | nicht Teil des Bibeltexts, weggelassen (Psalm-Überschriften bleiben) |
| `arc1911` | 1 | Korrektur: Zeichenfehler der Quelldatei | jede Stelle einzeln in `pruefen.py` (`WOERTER`) |
| `arc1911` | 1 | Versnummer erschlossen (in der Quelldatei an den vorigen Vers angehängt) | siehe unten |
| `statenvertaling` | 119 | Apostroph | gerades oder verkehrtes Zeichen (' ` und ein Windows-Sonderzeichen) → ’ bzw. ‘ |
| `statenvertaling` | 94 | Versnummer im Text | zweite Nummer in Klammern; steht jetzt in `stellen.txt` |
| `statenvertaling` | 94 | Klammer um den Vers | „[ … ]“ um Verse mit zweiter Nummer |
| `statenvertaling` | 10 | doppeltes Satzzeichen | „,,“ oder „..“ → eines |
| `gdanska1881` | 1.335 | Versnummer im Text | zweite Nummer in Klammern; steht jetzt in `stellen.txt` |
| `gdanska1881` | 105 | Leerzeichen an Satzzeichen ergänzt | nur Leerraum (Quelle: „Dieu,et“) |
| `gdanska1881` | 28 | Korrektur: Zeichenfehler der Quelldatei | jede Stelle einzeln in `pruefen.py` (`WOERTER`) |
| `gdanska1881` | 8 | Anführungszeichen | gerade " → Zeichen der jeweiligen Sprache („ “, “ ”) |
| `gdanska1881` | 6 | Leerzeichen vor Satzzeichen entfernt | nur Leerraum |
| `gdanska1881` | 3 | doppeltes Satzzeichen | „,,“ oder „..“ → eines |

### Einzelheiten
- **Verszählung:** Der Schlüssel ist in allen Texten derselbe (englische Zählung, 31.102 Verse), damit Markierungen, Tagesvers und Vergleich
  denselben Vers treffen. Die gedruckte Nummer der Ausgabe steht in `stellen.txt`; trägt ein Vers zwei Nummern, zeigt die App beide
  („1. Samuel 20,42–21,1“). Wo eine Ausgabe zwei Verse unter einer Nummer führt, ist der Text an der Satzgrenze geteilt.
- **Französisch, 1.473 Korrekturen:** Die Abschrift `French.xml` hat Tippfehler (fehlende Bindestriche, falsche Endungen). Berichtigt ist nur, was
  eine zweite Abschrift derselben Ausgabe (eBible `fraLSG`, SHA-256 `238a9d145d1ffcc7b4aed63d27dd351c2ff0b7a31a7f2b2514507d094af4a271`) so
  schreibt; jede Stelle steht mit vorher und nachher in `tools/bibel/segond_korrekturen.tsv`.
- **Erschlossene Nummern:** In der spanischen Datei hängen 16 Verse, in der portugiesischen einer (1. Könige 22,54) ohne eigene Nummer am vorigen Vers. Ihre
  gedruckte Nummer ist weitergezählt (4. Mose 13,34 und 30,17; Richter 14,21; 1. Samuel 24,23; 1. Könige 22,54; 1. Chronik 21,31; Hosea 12,15;
  Jona 2,11; Hiob 39,31–38). Am gedruckten Buch nicht nachgesehen.
- **Philipper 1,16/17:** Spanisch, Niederländisch und Polnisch haben die beiden Verse in anderer Reihenfolge (so in der Vorlage). Nicht vertauscht.
- **Berean Standard Bible:** 16 Verse, die in den ältesten Handschriften fehlen, lässt die Ausgabe selbst weg.
- `umrechnung.txt` ist kein Bibeltext: Sie nennt alte und neue Verszählung für Markierungen aus früheren Fassungen der App.

**Offen:** Einen Vergleich mit einem gedruckten Buch hat niemand gemacht; Druckfehler der Quelldateien bleiben möglich.

---

# Ältere Abschnitte (nur noch für Herkunft und Rechtslage)

Überholt sind hier alle Dateinamen, Verszahlen, Werkzeuge (`werkzeuge/bibel_*.py`, gelöscht) und die Aussage „Wortlaut unverändert“.

Stand 14.12.2026 · Recherche, keine Rechtsberatung. Vorgabe der Steuerung: nur gemeinfreie oder frei lizenzierte Texte.

## Gewählt für die erste Version

| Text | Status | Beleg (Abruf 14.12.2026) | Datei in der App | Quelle der Datei |
| --- | --- | --- | --- | --- |
| **Lutherbibel 1912** (ebible `deu1912`) | gemeinfrei | ebible-Metadaten `translations.csv`: Copyright „public domain“, Redistributable „True“ (Spiegel github.com/BibleNLP/ebible, `metadata/translations.csv`); ebible.org/bible/details.php?id=deu1912 (Suchauszug). Bearbeiter der Kirchenrevision 1912 seit über 70 Jahren tot (§ 64 UrhG); die Deutsche Bibelgesellschaft beansprucht in ihren Rechtehinweisen nur neuere Fassungen (Luther 1984/2017). | `Resources/Bibel/luther1912.tsv` (30.966 Verse, 66 Bücher) | raw.githubusercontent.com/BibleNLP/ebible/main/corpus/deu-deu1912.txt, SHA-256 c3304d76…a9f60bd2 |
| **Berean Standard Bible** (ebible `engbsb`) | gemeinfrei (CC0 seit 30.4.2023) | berean.bible/terms.htm (Suchauszug); README HelloAOLab/bible-api (CC0); ebible-Metadaten „public domain“ | `Resources/Bibel/bsb.tsv` (30.950 Verse, 66 Bücher) | raw.githubusercontent.com/BibleNLP/ebible/main/corpus/eng-engbsb.txt, SHA-256 27feb880…de7bca9545 |

Versangaben: `metadata/vref.txt` desselben Spiegels (SHA-256 a7575f55…2dba845). Umwandlung: `werkzeuge/bibel_umwandeln.py`
(nur die 66 Bücher, leere Verse weggelassen, Wortlaut unverändert). Die Versnummern folgen der englischen Zählung des Spiegels
(z. B. 1. Mose 32 endet bei Vers 32); das ist bei beiden Texten gleich und erlaubt den Vergleich nebeneinander.

**Sicherheitsregeln für die App**
- Luther 1912 nur in dieser Fassung (alte Schreibweise „daß“, ohne Überschriften). Keine Überschriften, Fußnoten oder
  Rechtschreib-Überarbeitungen von Verlagen übernehmen (neuere Bearbeitungen können als eigenes Werk geschützt sein, § 3 und
  § 70 UrhG). Eigene Überschriften schreiben wir selbst oder lassen sie weg.
- Quellenangabe in der App (Profil › Über die Texte): „Lutherbibel 1912 – gemeinfrei, Text: eBible.org“ und „Berean Standard
  Bible – gemeinfrei (CC0), berean.bible“. Den Wortlaut nicht verändern, sonst nicht mehr unter diesem Namen anbieten.

## Ergänzt 14.12.2026 (Konto 1): Texte für FR, ES, IT, PT

Quelle wie oben: raw.githubusercontent.com/BibleNLP/ebible/main/corpus/<datei>.txt, Metadaten `metadata/translations.csv`
(Copyright „public domain“, Redistributable „True“ bei allen vier), Umwandlung mit `werkzeuge/bibel_umwandeln.py`, Wortlaut unverändert.

| Text | Datei der Quelle (SHA-256) | Datei in der App | Begründung gemeinfrei |
| --- | --- | --- | --- |
| **Louis Segond 1910** (`fraLSG`) | fra-fraLSG.txt (`238a9d145d1ffcc7b4aed63d27dd351c2ff0b7a31a7f2b2514507d094af4a271`) | `Resources/Bibel/segond1910.txt` (31.060 Verse) | Segond † 1885, Revision 1910; über 70 Jahre |
| **Reina-Valera 1909** (`spaRV1909`) | spa-spaRV1909.txt (`2c4f25159dec840dbb733331bf671b6c200a2e251d410fb5d09fc65aae3fb2e1`) | `Resources/Bibel/rv1909.txt` (30.954 Verse) | Revision 1909, Bearbeiter seit über 70 Jahren tot. Nicht verwechseln mit RVR 1960 (geschützt). |
| **Riveduta 1927** (`ita1927`, Giovanni Luzzi) | ita-ita1927.txt (`0bfeaf66910875630b5952f57b8c9f253f9fe7bc14b60bb0ad98783799372364`) | `Resources/Bibel/riveduta1927.txt` (30.966 Verse) | Luzzi † 1948 → seit 1.1.2019 gemeinfrei |
| **Bíblia Portuguesa Mundial** (`porbrbsl`) | por-porbrbsl.txt (`fa897649da4ead430f6c5f905bf58e965863b6c73c08420ddb85370b1fa08ecf`) | `Resources/Bibel/bpm.txt` (30.959 Verse) | vom Herausgeber als gemeinfrei veröffentlicht (eBible). Brasilianisches Portugiesisch. Name nur mit unverändertem Wortlaut verwenden. |

Stand 14.12. (überholt 16.12., siehe unten: NL und PL haben jetzt eigene Texte):
- **Niederländisch:** „De Heilige Schrift 1917“ (`nld`, Leidse Vertaling, gemeinfrei) steht in den Metadaten, die Datei fehlt im Spiegel.
- **Polnisch:** im Spiegel nur geschützte Texte (Uwspółcześniona Biblia Gdańska © 2018 Fundacja Wrota Nadziei, Słowo Życia © Biblica).
  Gemeinfreie Kandidaten (Biblia Gdańska 1632, Biblia Warszawska ist geschützt!) später aus anderer Quelle mit Beleg.

## Ergänzt 16.12.2026 (Konto 1): Texte für NL und PL

Quelle: github.com/scrollmapper/bible_databases (Sammlung von CrossWire-/eBible-Modulen, Code unter MIT), Dateien `formats/json/<Modul>.json`,
umgewandelt mit einem einmaligen Skript (66 Bücher, Spätschriften weggelassen, Leerraum vereinheitlicht, Wortlaut unverändert;
Maleachi 4,1–6 auf 3,19–24 umgezählt wie bei Luther 1912 und den übrigen Texten).

| Text | Datei der Quelle (SHA-256) | Datei in der App | Begründung gemeinfrei |
| --- | --- | --- | --- |
| **Statenvertaling** (CrossWire `DutSVV`, Rechtschreibung 1888) | DutSVV.json (`3e26f268bfceb22ac99863f369351fc6c9c5fec3132a5d456fc005f705e73f4f`) | `Resources/Bibel/statenvertaling.txt` (31.100 Verse) | Übersetzung 1637, Textfassung 1888; alle Beteiligten seit weit über 70 Jahren tot; CrossWire führt das Modul als Public Domain. Nicht verwechseln mit der geschützten Jongbloed-Ausgabe 2018 oder der Herziene Statenvertaling (2010). |
| **Biblia Gdańska** (CrossWire `PolGdanska`, Ausgabe 1881) | PolGdanska.json (`fd5e97a1cdb856944bffff1a31fc755b124e7bc7c23a2a31bac36831cf5577b6`) | `Resources/Bibel/gdanska1881.txt` (31.073 Verse) | Übersetzung 1632, Ausgabe 1881; gemeinfrei. Nicht verwechseln mit der geschützten Uwspółcześniona Biblia Gdańska (2017/2018). |
Offen: CrossWire-Lizenzseiten der beiden Module einmal direkt lesen (crosswire.org ist in der Arbeitsumgebung gesperrt).

## Nicht verwenden

| Text | Grund |
| --- | --- |
| Schlachter 1951 | ebible-Metadaten: „Copyright © 1951 Genfer Bibelgesellschaft“; widersprüchliche Angaben anderswo. Ohne schriftliche Erlaubnis nicht. |
| King James Version | In Großbritannien Kronrecht (Cambridge University Press). Nur mit Ausschluss des britischen Stores oder mit Erlaubnis. |
| Elberfelder `deuelbbk` | „© 2019 Verbreitung des christlichen Glaubens e.V.“ |
| Luther 1984/2017, Elberfelder 2006, Schlachter 2000, Hoffnung für alle, Einheitsübersetzung | lizenzpflichtige Verlagstexte |

## Später möglich (gemeinfrei laut ebible, vor Aufnahme einzeln belegen)
Elberfelder 1905 unrevidiert (`deuelo`), Textbibel 1906 (`deutkw`), Menge 1939 (Herkunft der Datei prüfen), World English Bible
(`engwebp`, Name geschützt), American Standard Version 1901.

## Offen
- ebible.org war in der Arbeitsumgebung gesperrt; die Seiten `copyright.htm` einmal direkt lesen, sobald erreichbar
  (nur Nachweis, die Lage ist durch die Metadaten belegt).
- Restrisiko für `APP.md`: keine Aussage „von einer Bibelgesellschaft geprüft“; Druckfehler der Vorlage bleiben möglich.

## Bilder

`Resources/Buch/bild-*.webp` (acht Themenbilder auf „Entdecken“: Trost, Angst, Hoffnung, Frieden, Dank, Liebe, Vergebung, Vertrauen, dazu je ein Ausschnitt `-klein`): Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026. Alle übrigen Buchbilder sind selbst gerechnet (siehe APP.md).
