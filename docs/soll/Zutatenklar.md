# Soll-Konzept (Bauvorgabe vorab): Zutatenklar

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (App ist noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/02-etiketten-familie.md`, Abschnitt „Zutatenklar“, dazu die gruppenübergreifenden
Lehren dort. Gruppe der Messlatte: B2 (Etiketten, Vorsicht und Familie). Steckbrief: `docs/WELLE2.md`, Zeile 27
(Ordner `Zutatenklar`, Proxy-ID `halal`).

**Wichtig:** Dieses Papier ist die Vorgabe für den Bau. Der App-Strang übernimmt es als `Apps/Zutatenklar/SOLL.md`
und trägt dort den Stand ein. **Für diese Nische wurde keine einzige Seite geöffnet.** Es gibt keine Sterne, keine
Preise, keine Nutzerstimmen. Alles zur Konkurrenz ist vorläufig. Pflicht, Vorsprung und Vermeiden stammen aus den
Lehren der ganzen Gruppe und aus der Sachlage, nicht aus Stimmen dieser Nische. Vor der ersten Bewertung muss Schritt 1
der Schleife (Markt lesen) für diese App nachgeholt werden.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Zutatenklar.md` (12 Apps, 14 Funktionen). Das Soll deckt 8 von 9
Muss-Funktionen des Feldes ab; gebaut ist noch nichts.

- **Neu aus dem Vergleich:** Halal ist in Deutschland besetzt (TagHalal: 4.182 Bewertungen, geschrieben 2,9),
  koscher durch KosherScan (345, mit Rabbiner). Klagen: falsche Auskunft, Werbung nach jedem Scan, Geld für eine
  Glaubensfrage. Vegan-Scanner sind klein und unbeliebt. Vier Profile in einer App hat niemand.
- **Ins Soll aufnehmen:** Strenge-Fragen je strittiger Zutat statt fester Rechtsschulen (Vorbild Halal Check);
  Einmal-Kauf neben dem Abo; Familienfreigabe; im Store-Text erklären, warum kein Barcode.
- **Vor dem Bau:** feste Texte für halal und koscher von je einem Menschen aus der Gemeinschaft gegenlesen lassen
  (für Niels vorgemerkt).
- **Vorsprung laut Soll:** kein religiöses Urteil (F1), fertige Frage an den Hersteller (V1), Lexikon frei (P3, V4),
  vier Profile (P4), unlesbar heißt nie „passt“ (P6).
- **Weglassen:** Barcode-Datenbank, Werbung, Gebetszeiten, Restaurant-Suche, Wochenabo.

## 1. Für wen und wofür (ein Satz)

Für Menschen, die halal, koscher, vegetarisch oder vegan einkaufen und an der echten Zutatenliste sehen wollen,
welche Zutaten passen, welche nicht, und bei welchen die Herkunft unklar ist und was sie dann tun können.

## 2. Die drei stärksten Konkurrenten

Alle drei Zeilen: **vorläufig, wird nachrecherchiert** (nur Suchtreffer und ungeprüftes Vorwissen).

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Scan Halal (vorläufig) | Älteste und bekannteste App, Barcode-Datenbank (Vorwissen, ungeprüft) | Produkte außerhalb Nordamerikas fehlen oft (Vorwissen, ungeprüft) |
| Mustakshif: Halal Food Scanner (vorläufig) | Barcode plus Zutaten-Scan, dazu Gebetszeiten (Vorwissen, ungeprüft) | Nicht bekannt |
| Neue KI-Halal-Scanner, zum Beispiel Halal Checker: AI Food Scanner (vorläufig) | Foto der Zutatenliste, also unsere Grundidee | Nicht bekannt; vermutlich wenig Bewertungen |

Am Rand: CodeCheck und Yuka (in Deutschland bekannt für Inhaltsstoffe, ohne religiösen Schwerpunkt; ungeprüft).
Belegt aus der Nachbar-Nische: PEAR bietet halal und koscher als Profil in einer Schwangerschafts-App an. Eine
Rangfolge ist ohne Zahlen nicht möglich. Zwei Überschriften aus Suchtreffern deuten an: Barcode-Apps versagen im
Ausland, und Bezahlschranken ärgern diese Zielgruppe. Beides ist nicht nachgelesen.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Drei Stufen je Zutat: „passt“, „fraglich (Herkunft unklar)“, „passt nicht“, jede mit kurzem Grund | Ergebnis-Foto: Liste der Zutaten, jede mit Stufe und „weil …“ | offen (noch nicht bewertet) |
| P2 | Gelesenen Text der Zutatenliste zeigen, auffällige Zutaten darin hervorheben; Text berichtigen und neu prüfen | Ergebnis zeigt den gelesenen Text mit Markierungen; Korrektur ändert das Ergebnis | offen (noch nicht bewertet) |
| P3 | E-Nummern-Lexikon auf dem Gerät: ohne Netz, kostenlos, mit Stand; je E-Nummer Name, übliche Herkunft, Einstufung je Profil | Flugmodus und ohne Abo: E471 nachschlagen liefert Erklärung und „Herkunft kann tierisch oder pflanzlich sein“ | offen (noch nicht bewertet) |
| P4 | Profil: halal, koscher, vegetarisch, vegan (auch kombiniert); Strenge einstellbar (zum Beispiel Alkohol als Trägerstoff in Aromen) | Gleiche Zutatenliste ergibt je Profil und Strenge ein anderes, nachvollziehbares Ergebnis | offen (noch nicht bewertet) |
| P5 | Siegel auf der Packung nennen als „Siegel gesehen“, nie als eigene Bestätigung | Testfoto mit Siegel: Zeile „Siegel gesehen: …, bitte selbst prüfen“; die Gesamtstufe wird dadurch nicht automatisch gut | offen (noch nicht bewertet) |
| P6 | Unvollständige oder unlesbare Liste ergibt kein gutes Ergebnis, sondern „bitte neu fotografieren“ | Testfotos abgeschnitten oder unscharf: kein „passt“ | offen (noch nicht bewertet) |
| P7 | Bei jedem „fraglich“ oder „passt nicht“: „Fehler melden“ und Hinweis auf Zertifikat, Hersteller oder die eigene religiöse Stelle | Beides steht auf dem Ergebnis-Bildschirm | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

Vorläufig: Ob die Konkurrenz das schon bietet, ist nicht geprüft.

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Ehrliches „fraglich“ mit dem genauen Grund und einer fertigen Frage an den Hersteller zum Kopieren („Ist das E471 in Produkt X pflanzlich?“) | Bei „fraglich“ gibt es einen Knopf, der einen fertigen Text mit Produktname und Zutat erzeugt; die App baut ihn selbst | offen (noch nicht bewertet) |
| V2 | Einstufung aus einer geprüften Tabelle auf dem Gerät (E-Nummern und häufige Zutaten), nicht aus der KI-Antwort; die KI liest nur | Gleicher gelesener Text ergibt immer dasselbe Ergebnis; ein Test prüft die Tabelle ohne Netz | offen (noch nicht bewertet) |
| V3 | Deutsche Produkte und deutsche Zutatenbegriffe; geht auch bei Importware und auf Reisen, weil kein Barcode nötig ist | Testfotos deutscher und fremdsprachiger Zutatenlisten werden gelesen und eingestuft | offen (noch nicht bewertet) |
| V4 | Großzügiger Gratis-Teil: Lexikon ganz frei, tägliche Gratis-Prüfungen | Ohne Abo: Lexikon voll nutzbar, mindestens eine Foto-Prüfung am Tag | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Religiöses Urteil fällen: „ist halal“, „ist koscher“, „haram“, „verboten“, „erlaubt“ | Textsuche DE und EN; bestes Ergebnis lautet „keine fragliche Zutat gefunden“ | offen (noch nicht bewertet) |
| F2 | Eine einzige Auslegung als Wahrheit ausgeben | Strenge-Einstellungen vorhanden; bei strittigen Zutaten steht „wird unterschiedlich gesehen“ | offen (noch nicht bewertet) |
| F3 | Beim Profil koscher so tun, als reiche die Zutatenliste | Koscher-Ergebnis trägt immer den Satz, dass Herstellung und Aufsicht zählen und nur ein Siegel das belegt | offen (noch nicht bewertet) |
| F4 | Die Grundfunktion ganz hinter die Bezahlschranke legen | Siehe V4 | offen (noch nicht bewertet) |
| F5 | „Nichts gefunden“ bei unlesbarer Liste als „passt“ zeigen | Siehe P6 | offen (noch nicht bewertet) |
| F6 | Respektlose oder klischeehafte Bild- und Wortwahl | Durchsicht der Texte und Bilder; sachlich und neutral, für alle vier Profile gleich | offen (noch nicht bewertet) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔:** Die erste Prüfung läuft vollständig vor jeder Bezahlseite.
- **A2:** Der Preis steht spätestens am Ende des Fragebogens.
- **A4 ⛔:** Die App richtet kein Wochenabo ein.
- **A7:** Statt einer Zahl: Stufe je Zutat plus Sicherheitsstufe („ganze Liste gelesen / teilweise / nicht lesbar“).
- **A8:** Siehe P1.
- **A9:** Gleiches Foto, gleiches Ergebnis: gelesenen Text speichern, Einstufung aus der Tabelle (V2).
- **A10:** Siehe P6; abgelehnte Fotos zählen nicht als Gratis-Auswertung.
- **A11:** Siehe P2; Profil oder Strenge ändern gleicht sofort neu ab, ohne neues Foto.
- **A12 ⛔:** Nie mehr behaupten, als auf der Packung steht. Herkunft steht oft nicht drauf: dann „fraglich“.
- **A13:** Tabelle mit Quelle und Stand; „aus der Tabelle“ und „von der KI vermutet“ getrennt. Die Quellen legt
  der App-Strang vor dem Bau fest und prüft sie selbst; hier wird keine erfunden.
- **A14:** Ein Hauptschritt („Hersteller fragen: Frage kopieren“, „Auf ein Siegel achten“).
- **A15:** Verlauf und Merkliste geprüfter Produkte. Keine künstlichen Serien.
- **A16:** Lexikon, Abgleich und Hersteller-Frage entstehen auf dem Gerät.
- **A17:** Vor dem ersten Foto der ehrliche Satz: Das Foto wird zur Auswertung kurz übertragen und nicht gespeichert,
  alles andere bleibt auf dem iPhone. Das Profil verrät die Religion und ist besonders schützenswert: Es bleibt auf
  dem Gerät und wird nicht mitgeschickt (möglich, weil der Abgleich auf dem Gerät läuft).
- **A18:** Der Fragebogen ist das Profil (Ernährungsweise, Strenge); mehr Fragen braucht es nicht.
- **A20 ⛔:** Eigene Ansichten nach `docs/VARIANTEN.md`; sichtbar anders als Spurenfrei, mit dem die App technisch
  am meisten teilt. Das Lexikon ist hier das klarste eigene Merkmal und muss ohne Bezahlen sichtbar sein.
- **B2.1:** Siehe P2. **B2.2:** Stufen mit Grund; „fraglich“ sagt, worauf es ankommt. **B2.3:** Siehe P7.
  **B2.4:** Trifft nicht zu (keine begrenzte Lebensphase).

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔** Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (fehlt im Kern, Stand 2026-11-28; als Wunsch
  in `APP.md` vermerken).
- **A3 ⛔, A4 ⛔** Aufbau der Bezahlseite (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen).
- **A6** „Abo verwalten“ und „so kündigst du“ im Profil.
- Kamera und Analyse-Ablauf mit bis zu vier Fotos, Profil-Grundgerüst.
- Weitere Sprachen (Türkisch, Arabisch, Indonesisch) erst später; Arabisch braucht Schreibrichtung von rechts nach
  links, das wäre ein Wunsch an den Kern.

## 8. Die fünf wichtigsten Dinge für diese App (in dieser Reihenfolge)

1. Kein religiöses Urteil, sondern „passt / fraglich / passt nicht“ mit Grund (P1, F1, F2, F3).
2. Einstufung aus geprüfter Tabelle auf dem Gerät, gelesener Text sichtbar und berichtigbar (V2, P2, A9).
3. „Fraglich“ führt zu einem Schritt: fertige Frage an den Hersteller (V1, A14).
4. E-Nummern-Lexikon frei und ohne Netz, dazu tägliche Gratis-Prüfungen (P3, V4).
5. Markt nachrecherchieren, bevor bewertet wird: Die Konkurrenz ist bisher unbekannt (Abschnitt 2).

## 9. Widersprüche zum Steckbrief

- **„Foto der Zutatenliste“ ist wohl kein Alleinstellungsmerkmal.** Die Suche zeigt mehrere neue KI-Halal-Scanner mit
  genau dieser Idee, und Mustakshif hat laut Vorwissen einen Zutaten-Scan. Vorschlag: Der Vorsprung liegt in V1 und
  V2 (ehrliches „fraglich“ mit Hersteller-Frage, geprüfte Tabelle statt KI-Meinung) und im freien Lexikon.
- **Koscher lässt sich aus der Zutatenliste nur schwach beurteilen** (Herstellung und Aufsicht stehen nicht drauf).
  Vorschlag: Das Koscher-Profil findet nur offensichtlich unpassende Zutaten, sagt das deutlich und verweist auf das
  Siegel. Im Store-Text nicht mit „Koscher-Check“ werben, sondern mit „Zutaten prüfen“.
- **Steckbrief nennt Bezahlen nicht; die (dünnen) Hinweise sprechen gegen eine harte Schranke.** Vorschlag: V4.
- Der Steckbrief nennt das Profil „halal, koscher, beides“. Der Marktbericht ergänzt vegetarisch und vegan; das passt
  zum Zweck im Steckbrief und ist hier aufgenommen.

## 10. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | noch nicht bewertet | Bauvorgabe geschrieben, App noch nicht gebaut; Marktdaten fehlen |

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

Quelle: Nachrecherche in `docs/branche/` (dort mit Belegstufe). Bitte in Pflicht, Vorsprung und Vermeiden einarbeiten.

- Pflicht neu: versteckte tierische Herkunft prüfen, mehrere Gratis-Scans, keine Werbung (Nutzer loben das bei Yuka).
