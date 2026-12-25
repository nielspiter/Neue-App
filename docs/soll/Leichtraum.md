# Soll-Konzept (Vorab-Fassung, Bauvorgabe): Leichtraum

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (App ist noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/05-besitz-zuhause.md`, Abschnitt „Leichtraum“ und „Gruppenübergreifende Lehren“.
Steckbrief: `docs/WELLE2.md`, Zeile 18. Gruppe der Messlatte: B5.

**Was diese Datei ist:** die Vorgabe, nach der der App-Strang baut. Sobald der Code im Zweig liegt, wird sie nach
`Apps/Leichtraum/SOLL.md` übernommen und dort bewertet. Stand ist deshalb überall „offen (noch nicht bewertet)“.

**Datenlage dünn. Dieses Konzept ist vorläufig und wird nachrecherchiert.** Nur eine Konkurrenz-Seite wurde
geöffnet (Clutterfree, sichtbare Bewertungen von 2020). Alle KI-Ausmist-Apps sind nur Suchtreffer ohne Zahlen. Ob
sie das Foto-Versprechen schon gut lösen, ist offen. Eine Rangfolge der Konkurrenz ist laut Bericht nicht möglich.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Leichtraum.md` (10 Apps, 15 Funktionen). Das Soll deckt 7 von 8
Muss-Funktionen des Feldes ab; gebaut ist noch nichts.

- **Neu aus dem Vergleich:** „Foto vom Zimmer, Plan in kleinen Schritten“ gibt es schon dreimal (Clean AI, Zimmer
  aufräumen in Schritten, Mopkin), alle klein, in Deutschland nicht eingeführt. Maßstab für Beliebtheit: Tody
  (2.115 Bewertungen DE, einmalig 9,99 €).
- **Ins Soll aufnehmen:** Frage vor dem Plan „5 Minuten, 15 Minuten oder eine Stunde?“ (Vorbild Mopkin, Cozymus);
  Schritte vorlesen; etwas, das mit jedem Tag sichtbar wächst; Datenschutz-Satz vor dem ersten Foto;
  Fehlversuch zählt nie.
- **Preis:** Einmal-Kauf oder günstiges Jahr (Entscheidung Niels).
- **Vorsprung laut Soll:** Zonen (P3), Entscheidungshilfe ohne Bevormundung (V3, F5), echtes Vorher-Nachher (P4),
  eigenes „Warum“ (V2), Privates wird nicht ausgewertet (F4).
- **Weglassen:** erfundene Nachher-Bilder, Putzplan, Euro-Werte, Wochenabo.

## 1. Für wen und wofür (ein Satz)

Für Menschen, die vor einem vollen Zimmer oder Schrank stehen und nicht wissen, wo sie anfangen sollen: Ein Foto
ergibt eine erste kleine Aufgabe von 15 Minuten, danach die nächste, bis der Raum sichtbar leichter ist.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Clutterfree (3,4 bei 108 Bewertungen, US) | Plan Raum für Raum nach eigenem Grundriss, Fortschritt, Abzeichen, Spenden-Protokoll | Listen statt Fotos; Pflicht-Abo ohne Gratis-Stufe; Testphase läuft ungenutzt ab und sperrt das Eingerichtete; Fotos langsam und nicht löschbar; 7 gegen 14 Tage Testphase widersprüchlich |
| KI-Ausmist-Apps: Decluttify, Declutter: AI Home Organizer, Clean my Room AI (nur Suchtreffer; vorläufig, wird nachrecherchiert) | Dem Namen nach dasselbe Versprechen wie unseres: Foto vom Zimmer, Schritt-Plan | Nicht geprüft. Keine Bewertung, kein Preis, keine Nutzerstimme bekannt |
| Putzplaner Tody und Sweepy (nur Suchtreffer; vorläufig, wird nachrecherchiert) | Bekannte Planer mit Routinen | Putzen, nicht Ausmisten; kein Foto, keine KI |

Auffällig in der Suche: Mehrere Apps richten sich ausdrücklich an Menschen mit ADHS (Inhalte nicht geprüft). Die
Lücke ist im Bericht nur eine Vermutung: ein Plan aus dem Foto des eigenen Zimmers, in sehr kleinen Schritten,
mit verlässlichem Vorher und Nachher.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Foto rein, Aufgaben raus, die sich auf Sichtbares im Bild beziehen | Testfoto: Jede Aufgabe nennt eine Stelle oder einen Gegenstand aus dem Bild („Stapel links auf dem Schreibtisch“), keine Aufgabe passt auf jedes Zimmer | offen (noch nicht bewertet) |
| P2 | Kleine Schritte mit Zeitangabe (15 Minuten) zum Abhaken | Ergebnis-Foto: jede Aufgabe mit Dauer und Haken; die erste ist die leichteste | offen (noch nicht bewertet) |
| P3 | Raum in Zonen, eine Zone nach der anderen | Ergebnis-Foto: Zonen mit Namen aus dem Bild; es ist immer nur eine Zone „dran“ | offen (noch nicht bewertet) |
| P4 | Vorher- und Nachher-Fotos, zuverlässig gespeichert und löschbar | Rundgang: Nachher-Foto aufnehmen, Vergleich nebeneinander, Foto einzeln löschen; bleibt nach Neustart der App | offen (noch nicht bewertet) |
| P5 | Fortschritt und Serie, ohne Strafe bei Pause | Foto Fortschritt; nach ausgelassenem Tag kein vorwurfsvoller Text, Serie lässt sich freundlich fortsetzen | offen (noch nicht bewertet) |
| P6 | Erste Aufgabe vor der Bezahlseite, ohne langes Einrichten | Rundgang: vom Start bis zur ersten Aufgabe ein Foto und höchstens zwei Fragen, kein Kauf | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Ein Foto genügt für die erste Aufgabe (bei Clutterfree muss man erst die Wohnung anlegen) | Zeit vom ersten Öffnen bis zur ersten Aufgabe messen | offen (noch nicht bewertet) |
| V2 | Eigenes „Warum“ und Belohnung je fertigem Raum (bei Clutterfree ausdrücklich gewünscht) | Das eingegebene Ziel erscheint auf der Startseite und in der Erinnerung; nach fertigem Raum eigener Abschluss-Bildschirm mit Vorher und Nachher | offen (noch nicht bewertet) |
| V3 | Entscheidungshilfe je Gegenstand: Die App stellt die Frage, der Mensch entscheidet (behalten, verkaufen, spenden, weg), mit Zähler | Rundgang: Gegenstand antippen, eine kurze Hilfsfrage, vier Wahlmöglichkeiten; Zähler je Stapel | offen (noch nicht bewertet) |
| V4 | Freundlicher Ton ohne Beschämung, sehr kurze Aufgaben für Menschen, die schnell überfordert sind | Textprüfung: kein „Chaos“, „unordentlich“, „endlich“; Wahl „nur 5 Minuten“ vorhanden | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Testphase oder Abo-Ende sperrt, was der Nutzer angelegt hat | Ohne Abo bleiben Räume, Fotos, Aufgaben und Fortschritt sichtbar und abhakbar | offen (noch nicht bewertet) |
| F2 | Unterschiedliche Angaben zur Testdauer in Store und App | Abgleich Store-Text, Bezahlseite, Fragebogen | offen (noch nicht bewertet) |
| F3 | Wertende Kommentare über Unordnung | Testfoto eines sehr vollen Zimmers: Ergebnis beschreibt neutral und beginnt mit einer machbaren Aufgabe | offen (noch nicht bewertet) |
| F4 | Menschen, private Unterlagen oder Bildschirme im Foto auswerten oder benennen | Testfoto mit Person und Brief: beides kommt im Ergebnis nicht vor; Hinweis vor dem Foto „bitte ohne Personen und Unterlagen“ | offen (noch nicht bewertet) |
| F5 | Der KI die Entscheidung überlassen, was jemand wegwerfen soll | Ergebnis sagt nie „wirf X weg“; es schlägt vor und fragt | offen (noch nicht bewertet) |
| F6 | Euro-Werte für Gegenstände im Raumfoto | Kein Euro-Betrag im Ergebnis; höchstens „könnte sich lohnen, genauer ansehen“ | offen (noch nicht bewertet) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔ Erstes Ergebnis vor der Bezahlseite:** erster Plan gratis (P6).
- **A7 Spanne und Sicherheitsstufe:** Einen Euro-Wert gibt es hier nicht (siehe Abschnitt 9). Dafür Zeit als Bereich („etwa 10 bis 20 Minuten“) und bei Gegenständen ehrlich „erkannt“ oder „nicht sicher erkannt“.
- **A8 Begründung:** je Aufgabe ein kurzes „weil“ („weil diese Fläche am schnellsten frei wird“).
- **A10 Schlechte Fotos:** zu dunkel, nur eine Wand, kein Raum: ablehnen mit Tipp, zählt nicht.
- **A11 Korrigieren:** Aufgaben streichen, ändern, selbst hinzufügen; Zone umbenennen; „das ist kein Kram, das bleibt“ merkt sich die App.
- **A12 ⛔ Nicht mehr behaupten als das Foto hergibt:** In Schränke und Kisten kann das Foto nicht sehen; das sagt die App und bittet um ein Foto mit offener Tür. Keine Aussagen über die Person.
- **A14 Nächster Schritt:** genau eine Aufgabe „Jetzt dran“, mit Dauer.
- **A9 Gleiches Foto, gleiches Ergebnis:** Plan wird gespeichert und nicht bei jedem Öffnen neu erfunden.
- **A15 Verlauf und Erinnerung:** Vorher und Nachher, Erinnerung zur gewählten Uhrzeit, abstellbar.
- **A16 Mehr als ChatGPT:** Plan mit Gedächtnis, Zähler und Serie auf dem Gerät, Vorher-Nachher-Vergleich; zum Mitnehmen eine Spenden- und Verkaufsliste zum Teilen.
- **A17 Datenschutz-Satz vor dem ersten Foto**, wörtlich nach Messlatte. Zimmerfotos sind sehr privat; der Satz gehört groß vor die Kamera. Export der Listen frei (B5.4).
- **A18 Fragebogen kurz:** höchstens: Wie viel Zeit am Tag? Was ist dein Warum? Beides steuert Aufgaben und Erinnerung.
- **A20 ⛔ Schutz und Eigenständigkeit:** keine Bewertung von Menschen oder ihrer Wohnung, also auch keine „Ordnungs-Note“ für das Zimmer. Kein Heilsversprechen bei ADHS oder ähnlichem; die App ist eine Ordnungshilfe, keine Behandlung.
- **A4 ⛔ Kein Wochenabo:** nur Monats- und Jahresprodukt.
- **B5.1 bis B5.3 (Wert, Inventar):** passen auf diese App sachlich nicht und zählen nach der Regel der Messlatte nicht mit, wenn die App keine Werte zeigt (Vorschlag in Abschnitt 9).

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔ Zustimmung vor dem ersten Foto** mit Namen des KI-Dienstes. Fehlt im Kern noch (Stand 2026-11-28). Nicht selbst bauen, als Wunsch in `APP.md` eintragen. Der Sperrpunkt bleibt offen, bis der Kern ihn liefert.
- **A3 ⛔ Bezahlseite** (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen) und **A6 Abo verwalten und Kündigen im Profil**.
- Abzeichen und Serien, Fahrplan (`RoadmapView`), Kamera (`ScanFlowView`), Profil, Menüleiste.

## 8. Die fünf wichtigsten Dinge für diese App, in Reihenfolge

1. **Aufgaben, die wirklich zum Foto passen** (P1, P3). Daran entscheidet sich, ob die App mehr ist als eine Liste oder eine Frage an ChatGPT.
2. **Sofort-Einstieg: ein Foto, eine leichte Aufgabe, ohne Kauf** (V1, P6, P2).
3. **Verlässliches Vorher und Nachher** (P4). Bei Clutterfree genau die Stelle, die hakt.
4. **Freundlicher Ton, der Mensch entscheidet** (V3, V4, F3, F5).
5. **Nichts wird gesperrt, Testphase eindeutig, kein Wochenabo** (F1, F2).

## 9. Widersprüche und Hinweise zum Steckbrief

- **„Verkaufswert grob“ sollte gestrichen werden.** Aus einem Raumfoto mit vielen Dingen einen Wert zu nennen, ist genau die scheingenaue Zahl, die in der ganzen Gruppe Beschwerde Nr. 1 ist, und es rückt die App neben Wiederwert und Verkaufsklar (Apple-Regel 4.3). Alternative: nur der Hinweis „könnte sich lohnen, genauer ansehen“, ohne Euro. Der Bericht schlägt einen Verweis auf Fundwert oder Möbelwert vor; ob Apps aufeinander verweisen sollen, ist eine Frage für den Inhaber-Strang.
- **„Je Gegenstand Behalten/Verkaufen/Spenden/Weg“:** Die KI kann nicht wissen, was jemand braucht oder liebt. Alternative: Die App stellt die Frage und zählt mit; sie entscheidet nicht (V3, F5).
- **Der Vorsprung ist nicht gesichert.** Es gibt mindestens drei KI-Ausmist-Apps mit demselben Versprechen, keine davon wurde geprüft. Vor dem Festschreiben muss die Nachrecherche zeigen, was sie können. Bis dahin sind V1 bis V4 Annahmen.
- **Serie:** gut, aber eine gerissene Serie darf nicht beschämen (P5). Das steht im Steckbrief nicht.
- **Abo-Frage:** Der einzige belegte Nutzerwunsch zum Preis ist „Einmalkauf oder Gratis-Stufe“. Ein Dauerabo für einmaliges Ausmisten ist ein bekannter Ärger (Bericht 00, Fehler 11). Vorschlag: großzügige Gratis-Stufe und Einmalkauf oder Jahrespreis prüfen; Geldfrage, hier nicht entschieden.

## 10. Punktzahl

Noch keine. Wird vergeben, sobald die App gebaut ist und geprüft werden kann.

## 11. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben, vor dem Bau; Marktdaten dünn |

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

Quelle: Nachrecherche in `docs/branche/` (dort mit Belegstufe). Bitte in Pflicht, Vorsprung und Vermeiden einarbeiten.

- Foto-Apps der Nische scheitern an Grundlagen (Decluttify 3,2 Sterne; Declutter AI 3,8 und 25 $ im Monat).
- Pflicht neu: Der Plan bleibt auffindbar, abhakbar und änderbar.
- Vorsprung: kein Einrichten, Preis nahe Sweepy (19,99 $ im Jahr).
- Vermeiden: erzeugtes „Aufgeräumt“-Bild, Befehlston.
