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
