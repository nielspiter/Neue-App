# Lizenz der Bibeltexte · Bibel & Glaube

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

Noch ohne eigenen Text (Voreinstellung dort: Berean Standard Bible):
- **Niederländisch:** „De Heilige Schrift 1917“ (`nld`, Leidse Vertaling, gemeinfrei) steht in den Metadaten, die Datei fehlt im Spiegel.
- **Polnisch:** im Spiegel nur geschützte Texte (Uwspółcześniona Biblia Gdańska © 2018 Fundacja Wrota Nadziei, Słowo Życia © Biblica).
  Gemeinfreie Kandidaten (Biblia Gdańska 1632, Biblia Warszawska ist geschützt!) später aus anderer Quelle mit Beleg.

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
