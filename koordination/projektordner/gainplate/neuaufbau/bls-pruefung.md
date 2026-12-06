# Bundeslebensmittelschlüssel (BLS) 4.0: frei nutzbar? (geprüft 4.12.2026, nichts eingebaut)

## Ergebnis in einem Satz
Ja, nach den Angaben des Herausgebers ist die Nutzung frei. Der BLS 4.0 ist seit Dezember 2025 kostenlos und darf ausdrücklich auch für die Entwicklung von Apps verwendet werden. Ein förmlicher Lizenztext (etwa CC BY) und eine Aussage dazu, ob die Daten in eine App mitgegeben werden dürfen, fehlen aber.

## Belege
- **Nutzung in Apps:** Die FAQ Nr. 17 auf https://blsdb.de/faq sagt: „kostenfrei und ohne Lizenzbarrieren … frei genutzt werden … App- und Softwareentwicklung sowie in der Lebensmittelindustrie“.
- **Herausgeber:** Max Rubner-Institut (MRI) im Auftrag des Bundesministeriums. Laut MRI wird der BLS „auf Open Data“ umgestellt (https://blsdb.de/bls).
- **Zeitpunkt:** Version 4.0 hat den Stand Dezember 2025. Lebensmittelpraxis nennt den 15.12.2025 (https://lebensmittelpraxis.de/handel-aktuell/47047-nationale-naehrstoffdatenbank-bundeslebensmittelschluessel-wird-kostenfrei-zugaenglich.html), Heise nennt keinen Tag (https://heise.de/-11123877).
- **Umfang:** 7 140 Lebensmittel und Gerichte mit bis zu 138 Nährstoffen, alle Werte je 100 g essbarer Anteil. Für jeden Wert ist angegeben, woher er stammt. Fehlende Werte bedeuten „unbekannt“, nicht 0, das passt zu unserer bestehenden Regel „nicht bekannt ≠ 0 g“.
- **Neu in 4.0:** Pflanzendrinks, Pseudogetreide und viele zusammengesetzte Gerichte. Der Vorgänger 3.02 hatte 14 814 Einträge, 4.0 ist ausgedünnt.
- **Format:** Eine Excel-Datei `BLS_4_0_Daten_2025_DE.xlsx` mit Code, deutschem und englischem Namen, je Nährstoff Wert, Herkunft und Quelle. Dazu kommen eine Dokumentation (PDF), Errata und eine Zuordnung der Codes von 3.02 zu 4.0.
- **Anmeldung:** Laut Herausgeber ist keine nötig („ohne Zugangsbarrieren“). Die Links enthalten einen Sitzungs-Token, deshalb lieber einmal von Hand laden als automatisch.
- **Zitiervorschlag (nur für Fachveröffentlichungen):** „Max Rubner-Institut (2025): Bundeslebensmittelschlüssel (BLS), Version 4.0 — Deutsche Nährstoffdatenbank. Karlsruhe. DOI: 10.25826/Data20251217-134202-0“.

## Offen, bevor es eingebaut wird
1. **Mitgabe in der App:** Ob man die Daten weitergeben darf (Datenbank im App-Paket), steht nirgends ausdrücklich. „Frei genutzt … App-Entwicklung“ und „Open Data“ sprechen klar dafür. Sicher ist es erst mit einer kurzen Anfrage über https://blsdb.de/contact. Die Anfrage wäre kostenlos, liefe aber in Niels' Namen, also nur mit seinem Ja.
2. **Nennung:** Eine Pflicht zur Quellenangabe ist nicht genannt. Trotzdem empfohlen, unter Über › Quellen: „Nährwerte: Max Rubner-Institut, Bundeslebensmittelschlüssel 4.0“ (passt zu Messlatte Nr. 38).
3. **Nicht gelesen:** die Seiten /search (Daten-Download), /imprint und die alte Seite /license (Bestellformular für 3.02, vermutlich veraltet).

## Einordnung für den Neuaufbau
- Als deutsche Grunddatenbank passt der BLS gut, mit rund 7 000 Einträgen statt heute etwa 200 Grundlebensmitteln. Er deckt **keine Markenprodukte** ab. Die kommen weiter über den Strichcode (Open Food Facts).
- Die englischen Namen sind in der Datei enthalten, die EN-Fassung wäre also ohne Übersetzung möglich.
- Größe: Als Excel mit 418 Spalten ist die Datei groß. Für die App reichen die Kernwerte (kcal, Eiweiß, Fett, Kohlenhydrate, Ballaststoffe, ein paar Mikros), als JSON wohl unter 2 MB (geschätzt, nicht gemessen).
