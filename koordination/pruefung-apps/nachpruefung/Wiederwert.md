# Wiederwert (Etikami) – Nachprüfung
Lauf 2, 23.12.

**Stand:** `claude/project-thread-e4wcma` e70264d1a. Mac-Lauf 51183773375 grün (1128 Tests, 1 übersprungen, 0 Fehler), Prüf-Commit 1de5a84fe; danach nur `screenshots.txt` geändert. Pfade ab `Apps/Wiederwert/`.
Formulare selbst in Chromium ausgeführt, nicht auf echten Börsen-Seiten: `boersen-formulare.js` 7 von 7, `schwere-formulare.js` 18 von 18, dazu 15 eigene Fälle (`nachpruefung2/qa/eigen.js`) und ein echtes React-Formular (`qa/r/run.js`).

| ID | Ergebnis | Beleg |
|---|---|---|
| K2 / N1 Kleinanzeigen-Titel | bestanden | `windowTitle` → `payload(title:)`, `wanted` verlangt ihn immer; Test baut die Daten für alle 7 Börsen mit den echten App-Funktionen und würde ohne Titel rot |
| K3 / N3 späte und mehrstufige Formulare | bestanden | „10 s“ und „Mehrstufig“ selbst gefüllt; Lücke bei Seiten, die ihre Felder nachträglich leeren: M1 |
| K4 / N4 schwierige Felder | bestanden | alle 11 alten Fälle; eigene Fälle ok: Vinted-Art, Euro/Cent getrennt, Marke vor Titel, Französisch, Neupreis neben Verkaufspreis, gesperrte Kopie, Kurzbeschreibung, Titel als Auswahlfeld, vom Blur formatierter Preis. Falsch gefüllt: M2 |
| K6 / N2 Stand nach dem Fenster | bestanden | Frage beim Schließen → `finishWindow` → online bzw. übergeben; ein schon eingestelltes Teil fällt bei „Noch nicht“ nicht zurück (`handingOver`); zweites Öffnen warnt; Tagesgrenze gilt. Lücke: M3 |
| K7 / N5 neue Fenster, Rückfragen | bestanden | `WKUIDelegate`; WebKit-Tests für Link, Anmelde-Fenster, Ja/Nein/unbeantwortet |
| W2, W4 / N6 Verkauf und Betrag | bestanden | `Amount.parse` ist der einzige Leser; Auswahl und „noch online“ aus allen 7 Börsen; Tests würden mit dem alten Leser rot |
| K8 echte Seiten, eBay direkt, App Store | offen (Inhaber) | Fenster weiter nur in Testfassungen |

**Zählung:** durchgefallene IDs K2, K3, K4, K6, K7, W2, W4: 7 bestanden, 0 durchgefallen · N1–N6: 6 bestanden · offen 1 (K8)

## Neue Aufgaben
**Wiederwert-M1 „Eingetragen“, obwohl die Felder leer sind (schwerster Befund, stand schon vor Lauf 2 so)** · Nachgestellt mit echtem React 18: Die Seite kommt fertig vom Server, ihr Programm startet erst 1,5 s später. Etikami füllt vorher aus. Sobald der Nutzer etwas auf der Seite tippt, sind Titel, Beschreibung und Preis leer, die Seite kennt 0 Fotos. Die App sagt weiter „Eingetragen: Titel, Beschreibung, Preis, Fotos“ (`done.formUnion`, wird nie zurückgenommen) und füllt nicht nach, weil `data-ww` das Leeren dem Nutzer zuschreibt. Der Knopf füllt die Texte wieder, **die Fotos nie** (`data-ww-fotos` sperrt auch bei `again`). Dasselbe Foto-Problem, wenn dieselbe Seite ein neues leeres Formular zeigt: 0 Fotos, gemeldet „Fotos“. Ob eine der sieben Börsen so arbeitet, ist nur an der echten Seite zu klären. · Änderung: nur `data-ww-nutzer` gilt als Nutzer-Eingriff; geleerte Felder bis zu 3-mal nachfüllen; Meldung aus dem jetzigen Stand; Knopf darf Fotos erneut übergeben. · Abnahme: `run.js` mit 0/1,5/3 s: Seite kennt alle Texte und 2 Fotos.

**Wiederwert-M2 Füllt Felder, die nicht zum Inserat gehören** · Ausgeführt: Suchseite mit „Preis von“ und „PLZ“ → 1299 und 1010 eingetragen, Meldung „Eingetragen: Preis, Postleitzahl“, beim Schließen „Hast du es abgeschickt?“. Eigener Versandpreis (Gruppe „Versand“, Feld „Preis“) bekommt den Warenpreis 1299, der echte Preis bleibt leer. Ricardo, tutti und Flinkanzeigen starten auf der Startseite, der Nutzer geht dort über normale Seiten. · Änderung: nur füllen, wenn ein Titel-, Beschreibungs- oder Foto-Feld da ist oder schon eines gefüllt wurde; „von/bis/min/max“ ausschließen; Gruppenüberschrift (`legend`) mitlesen. · Abnahme: `eigen.js` Fall A nichts, Fall I richtiges Feld.

**Wiederwert-M3 Selbst ausgefüllt und abgeschickt: App merkt es nicht (klein)** · Hat Etikami kein Feld erkannt, schließt das Fenster ohne Frage (`close()`): Das Teil bleibt „bereit“, die Warnung vor doppelter Anzeige fehlt. · Änderung: immer fragen, wenn das Fenster auf einer Seite der Börse war und der Nutzer dort etwas eingegeben hat. · Abnahme: Test ohne erkanntes Feld, mit Eingabe → Frage erscheint.

**Urteil:** Alle Aufgaben aus Lauf 1 erledigt. Funktion noch **nicht bestanden**: M1 betrifft den Kernwunsch und eine falsche Meldung.


---

