# Soll-Konzept (Vorab, Bauvorgabe): Farbsaison

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (die App ist in diesem Zweig noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/03-koerper-aussehen.md`, Abschnitt „Farbsaison“ und „Gruppenübergreifende
Lehren“. Steckbrief: `docs/WELLE2.md`, Zeile 23. Gruppe der Messlatte: B3 (dort Punkt 5: Farbsaison braucht einen
anderen Vorsprung als „Kleidung im Laden prüfen“).

Dieses Papier ist die Vorgabe für den Bau. Sobald die App im Zweig liegt, zieht es nach `Apps/Farbsaison/SOLL.md` um
und wird dort bewertet. Datenlage: Die zwei größten Apps und ein Praxistest wurden geöffnet (US-Store); der Rest
sind nur Suchtreffer.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Farbsaison.md` (12 Apps, 16 Funktionen). Das Soll deckt 8 von 8
Muss-Funktionen des Feldes ab; gebaut ist noch nichts.

- **Neu aus dem Vergleich:** Schlechtester Ruf aller zwanzig Nischen (geschriebene Bewertungen 1,0 bis 2,6 bei 4,1
  bis 4,7 Sternen): Bezahlseite nach dem Selfie, Foto lädt nicht, Ergebnis wechselt, Werbung.
- **Ins Soll aufnehmen:** beide Paletten nebeneinander (Haupttyp und Nachbartyp); erkannte Haar- und Augenfarbe
  anzeigen und ändern lassen; Palette an Stilfaden übergeben.
- **Preis:** Einmal-Kauf statt nur Abo prüfen (Show My Colors 4,99 € je Palette, My Best Colors 24,90 € einmalig).
  Entscheidung Niels.
- **Vorsprung laut Soll:** festgeschriebener Typ (V1), Lichtprüfung (P1), gerechneter Farbabstand (V4), Typ gratis (P5).
- **Weglassen:** Anprobe im Bild, Kleiderschrank, Netzwerk, Prozent-Versprechen, Werbung.

## 1. Für wen und wofür (ein Satz)

Für Menschen ab 16, die wissen wollen, welche Farben ihnen stehen, und dafür einen Farbtyp brauchen, der stimmt, der
begründet ist und der morgen noch derselbe ist.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Color Analysis - Dressika (4,3 bei 5.800 Bewertungen, US) | Reine Farb-App mit 12 Typen, 120 Farben je Typ, viele Funktionen, sehr günstig (12 Monate 12,49 $) | Ergebnis wechselt („bräuchte ein gleichbleibendes Ergebnis, bevor es das Bezahlen wert wäre“); wirbt mit „bis zu 97 Prozent Genauigkeit“ |
| Style DNA (4,3 bei 7.600 Bewertungen, US) | Farbtyp plus Figur plus Stil, Kleiderschrank, prüft per Foto, ob ein Teil im Laden passt | Im Praxistest falscher Farbtyp; Bildzuschnitt „grenzwertig unbenutzbar“; Palette kostet extra neben dem Abo |
| Palette - AI Color Analysis (nicht geöffnet, vorläufig, wird nachrecherchiert) | Laut Titel 12 Typen, Farb-Quiz, virtueller Kleiderschrank | Nicht geprüft |

Der Praxistest (Kettlewell, nicht neutral, verkauft selbst Farbberatung): Über alle getesteten Werkzeuge wurde die
grobe Jahreszeit nur in etwa der Hälfte der Fälle getroffen. Am nützlichsten waren Werkzeuge, bei denen man Farben
direkt neben dem eigenen Gesicht vergleichen kann.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Lichtprüfung vor dem Selfie: Tageslicht am Fenster, kein Filter, kein Blitz, möglichst ohne Make-up | Karte vor der Kamera; Testfotos (Kunstlicht gelb, starker Filter, Gegenlicht) werden mit Tipp abgelehnt | offen (noch nicht bewertet) |
| P2 | Ergebnis mit Begründung: Hautunterton, Kontrast, Haar- und Augenfarbe, je mit „weil …“ | Ergebnis zeigt die drei Merkmale einzeln, nicht nur den Typ-Namen | offen (noch nicht bewertet) |
| P3 | Gleiches Foto ergibt gleichen Typ | Testfotos zweimal auswerten: gleicher Typ, gleiche Palette | offen (noch nicht bewertet) |
| P4 | Palette zum Mitnehmen: gespeichert, ohne Netz aufrufbar, als Bild teilbar, frei auch ohne Abo | Flugmodus: Palette öffnet; Teilen-Knopf erzeugt ein Bild | offen (noch nicht bewertet) |
| P5 | Typ und Palette im ersten Ergebnis kostenlos | Rundgang ohne Kauf bis Typ und Palette | offen (noch nicht bewertet) |
| P6 | Sauberer Bildzuschnitt: Gesicht, Haaransatz und Hals bleiben im Bild | Zuschnitt lässt sich prüfen und verschieben; nichts Wichtiges abgeschnitten | offen (noch nicht bewertet) |
| P7 | Nur Farben, keine Bewertung des Aussehens; 16+; Gesicht nur für die Analyse | Texte ohne Urteil über die Person; Altersabfrage; Datenschutz-Satz (siehe Abschnitt 6) | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Der Typ wird festgeschrieben und sichtbar bestätigt: „Bestätigt: n Selfies“. Weitere Selfies bei anderem Licht erhöhen die Zahl; der Typ springt nicht mehr bei jedem Foto. Weicht ein neues Selfie ab, sagt die App das und fragt, statt still zu wechseln | Zweites und drittes Selfie: Zähler steigt, Typ bleibt; abweichendes Testfoto ergibt Rückfrage, keinen neuen Typ | offen (noch nicht bewertet) |
| V2 | Haupttyp und Nachbartyp, jeder mit Sicherheitsstufe, wenn es knapp ist, mit dem Merkmal, das den Unterschied macht | Ergebnis zeigt „Haupttyp (sicher/mittel/unsicher)“ und „Nachbartyp“ mit einem Satz zum Unterschied | offen (noch nicht bewertet) |
| V3 | Tücher-Probe am eigenen Foto: Farbfelder aus festen Paletten liegen direkt neben dem eigenen Gesicht, Haupttyp gegen Nachbartyp, zum Durchwischen | Ansicht mit eigenem Foto und Farbfläche darunter; funktioniert ohne Netz und ohne neue KI-Anfrage | offen (noch nicht bewertet) |
| V4 | Farbabstand wird auf dem iPhone gemessen, nicht von der KI geraten: Wie weit eine Farbe von der eigenen Palette entfernt ist, rechnet das Gerät aus festen Tabellen | Gleiche Farbe ergibt immer denselben Abstand und dieselbe Stufe („nah / mittel / weit“); Paletten liegen als feste Tabelle in der App | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Wechselnde Ergebnisse je Foto ohne Erklärung | Siehe P3 und V1 | offen (noch nicht bewertet) |
| F2 | Genauigkeits-Versprechen („97 Prozent“) | Kein Prozentwert in App, Store-Text und Bildern | offen (noch nicht bewertet) |
| F3 | Typ hinter der Bezahlschranke nach langem Fragebogen | Siehe P5; Fragebogen höchstens wenige Fragen | offen (noch nicht bewertet) |
| F4 | Palette oder Typ-Details als Extra-Kauf neben dem Abo | Nur Abo-Produkte, keine Einzelkäufe | offen (noch nicht bewertet) |
| F5 | Überladene App zum Start (Frisuren-Anprobe, Kleiderschrank, Stilberater-Chat) | Menü hat nur: Typ, Palette, Tücher-Probe, Verlauf der Selfies, Profil | offen (noch nicht bewertet) |
| F6 | Urteil über das Aussehen der Person | Kein Satz wie „steht dir nicht“ über das Gesicht; nur „diese Farbe liegt nah / weit von deiner Palette“ | offen (noch nicht bewertet) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 Erstes Ergebnis gratis:** Typ und Palette (P5).
- **A7 Spanne und Sicherheitsstufe:** Haupttyp und Nachbartyp mit Stufe (V2); Farbabstand als Stufe, nicht als Kommazahl.
- **A8 Begründung:** je Merkmal (P2).
- **A9 Gleiches Foto, gleiches Ergebnis:** P3 und V1; das ist hier der Kern des Vorsprungs.
- **A10 Schlechte Fotos ablehnen:** P1; Absagen zählen nicht als Gratis-Auswertung.
- **A11 Korrigieren und neu auswerten:** Haarfarbe „gefärbt, Naturton ist …“, Augenfarbe, Bräune lassen sich berichtigen; danach neue Auswertung. Den festgeschriebenen Typ kann der Nutzer selbst lösen und neu bestimmen.
- **A12 Nicht mehr behaupten als das Foto hergibt:** Farbtypen sind eine Stil-Lehre, keine Wissenschaft; das steht einmal ehrlich in der App. Kein „sicher“ ohne Bestätigung durch mehrere Selfies.
- **A13 Gemessen und geschätzt trennen:** Typ „KI-Einschätzung“, Farbabstand „vom iPhone gerechnet“, Paletten mit Stand.
- **A14 Nächster Schritt:** z. B. „Mach morgen ein zweites Selfie am Fenster, dann ist dein Typ bestätigt“ oder „Probier diese drei Farben zuerst“.
- **A15 Verlauf und Erinnerung:** Liste der Selfies mit Licht-Angabe; Erinnerung an das Bestätigungs-Selfie. Kein künstlicher Dauer-Takt.
- **A16 Mehr als ChatGPT:** feste Paletten, Farbabstand und Tücher-Probe auf dem Gerät; Palette als Bild.
- **A17 Ehrlicher Datenschutz-Satz vor dem ersten Selfie:** „Dein Selfie wird zur Auswertung kurz übertragen und nicht gespeichert. Alles andere bleibt auf dem iPhone.“
- **A18 Fragebogen kurz:** nur Fragen, die das Ergebnis ändern (gefärbtes Haar, Naturton, Bräune).
- **A20, B3.3:** keine Note für den Menschen, 16+.
- **B3.1 Aufnahme-Schablone mit Licht-Tipp:** Gesichtsrahmen und Lichtprüfung (P1, P6).
- **B3.2 Vergleich und Zeitstrahl:** passt hier nur sinngemäß (Selfies bestätigen den Typ, das Gesicht ändert sich nicht alle paar Wochen).
- **Kein Wochenabo im Vordergrund (A4), keine Zusatzkäufe (A5):** kein Wochen-Produkt, keine Paletten-Einzelkäufe.

## 7. Kommt aus dem Kern, nicht selbst bauen

- Zustimmung vor dem ersten Selfie an den KI-Dienst (A21). Fehlt im Kern noch; als Wunsch in `APP.md`.
- Bezahlseite (A3, A4), Abo verwalten und Kündigen im Profil (A6).
- Altersabfrage, Hinweis-Bildschirm, Kamera-Ablauf (`ScanFlowView`), Menüleiste, Profil.
- Eigene Dateien der App: feste Paletten-Tabellen, Farbabstand, Tücher-Probe, Festschreiben des Typs.

## 8. Die fünf wichtigsten Dinge für diese App

1. Verlässlichkeit sichtbar machen: festgeschriebener Typ, „Bestätigt: n Selfies“, gleiches Foto gleicher Typ. Das ist die größte belegte Lücke.
2. Tücher-Probe am eigenen Foto mit festen Paletten und auf dem Gerät gemessenem Farbabstand.
3. Haupttyp und Nachbartyp mit Sicherheitsstufe und Begründung, statt eines scheinsicheren Namens.
4. Lichtprüfung und sauberer Zuschnitt vor der Auswertung; schlechte Selfies ablehnen.
5. Typ und Palette gratis, Palette immer frei mitnehmbar, keine Extra-Käufe, kein Prozent-Versprechen.

## 9. Widersprüche zum Steckbrief

- **„Kleidung im Laden fotografieren → passt zu mir?“ ist kein Vorsprung.** Style DNA prüft Teile per Foto, Dressika prüft Farben in Online-Läden. Abgestimmte Alternative: Vorsprung über Verlässlichkeit (V1, V2) und die Tücher-Probe (V3, V4). Die Laden-Prüfung kann später als Zugabe kommen, weil der Farbabstand auf dem Gerät dafür schon da ist; sie ist nicht Teil der ersten Fassung und kein Werbeargument. Zusätzlich gilt: Ladenlicht verfälscht Farben, das müsste die App dann ehrlich sagen.
- **„Make-up-/Haarfarben-Hinweise“:** Der Marktbericht warnt vor einer überladenen App zum Start. Vorschlag: nur als kurze Textliste aus der festen Palette, ohne Anprobe-Funktion.
- **Preis:** Dressika kostet 12,49 $ für 12 Monate. Über den Preis gewinnt Farbsaison nicht; der Jahrespreis sollte trotzdem nicht weit darüber liegen. Preisfrage für den Inhaber vormerken.

## 10. Punktzahl und Verlauf

Noch keine Punktzahl. Erste Messung, sobald die App im Zweig liegt und Bildschirmfotos vorhanden sind.

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben |
