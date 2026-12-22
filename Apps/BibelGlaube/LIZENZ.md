# Lizenz der Bibeltexte · Lucevia

## Gültiger Stand seit 22.12.2026 (ersetzt die Dateien und Verszahlen in den älteren Abschnitten unten)

**Anlass:** Die bisherigen Dateien (Spiegel BibleNLP/ebible) waren unvollständig: In sechs von acht Texten fehlten 136 Verse, darunter
Maleachi 4, Joel 2,28–32 und 3,6–21, 4. Mose 16,36–50. Dazu standen fremde Marken im Text („[32:2]“, „(H9-5)“), und die „Bíblia
Portuguesa Mundial“ ist erkennbar maschinell übersetzt. Alle acht Texte sind aus vollständigen Quellen neu erzeugt.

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

Quelle, wo nicht anders genannt: github.com/seven1m/open-bibles (Sammlung gemeinfreier Bibeln, jede Datei dort als „Public Domain“
geführt), geladen über raw.githubusercontent.com am 22.12.2026. Begründung „gemeinfrei“ je Ausgabe: siehe unten. **Almeida 1911:** João Ferreira de Almeida
† 1691, Revision vor über 110 Jahren; nicht verwechseln mit den geschützten Fassungen von 1969, 1995, 2009 (Sociedade Bíblica do Brasil).

**Was bearbeitet wurde (der Wortlaut bleibt):**
- Zählung vereinheitlicht: Der Schlüssel ist in allen Texten derselbe (englische Zählung), damit Markierungen, Tagesvers und Vergleich denselben Vers
  treffen. Die gedruckte Nummer der Ausgabe steht in `stellen.txt` und wird in der App angezeigt (Luther: Psalm 51,12; Joel 3,1; Maleachi 3,20).
- Psalm-Überschriften stehen getrennt (Vers 0 in der Datei), nicht mehr im ersten Vers. 116 Überschriften je Text.
- Zusammengezogene Verse der Quelle sind an der Satzgrenze geteilt (z. B. Psalm 13, Apostelgeschichte 19,40–41).
- Bereinigt: fehlende Leerzeichen nach Satzzeichen, Zeichenfehler der Quelle, GROSS gedruckte Anfangswörter (Spanisch), Anführungszeichen
  (Deutsch), ein Druckfehler der Quelle in Psalm 119,105 („meine Fußes“ → „meines Fußes“). Fußnoten und fremde Überschriften entfallen.
- Erzeuger: `werkzeuge/bibel_vollstaendig/` (`fertig.py` mit den Hilfen `lib.py`, `titel.py`, `de2.py`, `bau.py`; danach `stellen.py` und `spanisch_anfang.py`). Prüfung:
  `BibelGlaubeTests` zählt Bücher, Kapitel und jeden Vers und prüft bekannte Stellen in allen acht Texten.

Offen: Eine Prüfung Wort für Wort gegen eine gedruckte Ausgabe hat niemand gemacht; Druckfehler der Quellen bleiben möglich.

---

# Ältere Abschnitte (Herkunft und Rechtslage; Dateien und Verszahlen überholt)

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
