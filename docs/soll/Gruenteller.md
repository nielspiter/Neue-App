# Soll-Konzept (Bauvorgabe vorab): Grünteller

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (App ist noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/01-essen-ziele.md`, Abschnitt „Grünteller“, dazu die gruppenübergreifenden
Lehren dort. Gruppe der Messlatte: B1 (Essen und Ziele). Steckbrief: `docs/WELLE2.md`, Zeile 11 (Ordner `Gruenteller`,
Proxy-ID `vegan`).

**Wichtig:** Dieses Papier ist die Vorgabe für den Bau. Der App-Strang übernimmt es als `Apps/Gruenteller/SOLL.md`
und trägt dort den Stand ein. Der Marktbericht ist für diese Nische dünn: Nur Cronometer wurde wirklich geöffnet,
alle veganen Spezial-Apps sind nur als Suchtreffer bekannt.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Gruenteller.md` (11 Apps, 17 Funktionen). Das Soll deckt 8 von 9
Muss-Funktionen des Feldes ab; gebaut ist noch nichts.

- **Neu aus dem Vergleich, wichtig:** Zwei ganz neue Gratis-Apps treffen die Idee fast wörtlich: GapPlate (11/2026,
  Nährstofflücken und was sie füllt, bei vegan B12, Eisen, Kalzium, Vitamin D, Jod zuerst; ohne Konto, ohne Abo) und
  MyNutriTracker (11/2026, deutsch, 39 Nährstoffe, kostenlos). Beide noch ohne Bewertungen und ohne belegtes Foto.
  Die Lücken-Anzeige allein lässt sich nicht verkaufen.
- **Ins Soll aufnehmen:** kleine Suche über die geprüfte Tabelle; Mahlzeit in einem Satz beschreiben statt Foto;
  Vitamin D als siebten Nährstoff prüfen; Pflanzen-Vielfalt je Woche als eine Zahl (Vorbild Plant Power);
  Erinnerung nennt die fehlende Mahlzeit.
- **Preis:** Lücken-Anzeige und Einkaufsliste frei, kleiner Preis nur für Foto-Auswertung (Entscheidung Niels).
- **Vorsprung laut Soll:** Wochen-Sicht (P2), Tabletten und Angereichertes zählen mit (P3, P4), Tausch am Foto (V2),
  Einkaufsliste (V3), ruhige Oberfläche (V4).
- **Weglassen:** Milligramm-Listen, Kalorien als Hauptwert, Barcode-Datenbank, Fasten, Blut- und Darm-Tests.

## 1. Für wen und wofür (ein Satz)

Für Menschen, die vegan essen und ohne Zahlenwüste wissen wollen, ob sie über die Woche genug von den sechs
heiklen Nährstoffen erfassen (B12, Eisen, Eiweiß, Omega-3, Jod, Calcium) und womit sie eine Lücke am leichtesten
schließen.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Cronometer (4,8 bei 101.000 Bewertungen, US; geschriebene Oktober-Bewertungen 3,87) | Bis zu 84 Nährstoffe, vertrauenswürdige Daten, brauchbarer Gratis-Teil, im Oktober keine einzige Abo-Beschwerde | Video-Werbung im Gratis-Teil, „dicht und überfordernd“, Mengen muss man wiegen oder schätzen, zeigt nicht, was noch fehlt; kein Foto-Eintrag (laut einem Konkurrenz-Blog) |
| Allgemeine Foto-Nährstoff-Apps: NutriCam, Intake (vorläufig, wird nachrecherchiert) | Foto plus Nährstoffe | Keine vegane Sicht; Bewertung, Preis und Qualität nicht geprüft |
| Vegane Spezial-Apps: Tofu, Plantevo, VegUp (vorläufig, wird nachrecherchiert) | Richtige Zielgruppe schon im Namen | Qualität, Preis und Nutzerstimmen unbekannt |

Eine bekannte App mit „Foto, Wochen-Sicht, so schließt du die Lücke“ wurde nicht gefunden. Das ist aber nur ein
Suchbild, kein Beweis. Deutsche Store-Daten fehlen ganz.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Die sechs Nährstoffe je Mahlzeit, verständlich: Stufe statt Milligramm-Liste, Zahlen nur auf Wunsch | Ergebnis-Foto zeigt genau sechs Zeilen mit Stufe; Zahlen erst nach Antippen, dann als Spanne | offen (noch nicht bewertet) |
| P2 | Wochen-Sicht mit klarem „fehlt noch“ je Nährstoff | Wochen-Bildschirm zeigt je Nährstoff den Stand und was noch offen ist, ohne dass man rechnen muss | offen (noch nicht bewertet) |
| P3 | Nahrungsergänzung eintragen (B12, Jod, Omega-3 aus Algenöl und so weiter), einmal einstellen, zählt automatisch mit | Rundgang: Tablette eintragen, Wochen-Sicht ändert sich sofort; die Rechnung macht das Gerät | offen (noch nicht bewertet) |
| P4 | Angereicherte Produkte und Unsichtbares berücksichtigen: Pflanzendrink mit Calcium/B12, Jodsalz, Art des Öls | Nachfrage nach dem Foto oder Etikett-Foto; Antwort ändert das Ergebnis sichtbar | offen (noch nicht bewertet) |
| P5 | Erkannte Zutaten und Mengen berichtigen und neu auswerten | Rundgang: Zutat streichen oder ergänzen, Portion ändern, Ergebnis rechnet neu | offen (noch nicht bewertet) |
| P6 | Schnelles Nachtragen ohne Foto (gleiche Mahlzeit noch einmal, Lieblingsessen) | Eine Mahlzeit lässt sich mit höchstens zwei Tipps wiederholen | offen (noch nicht bewertet) |
| P7 | Hinweis im Ergebnis und in der Wochen-Sicht: Schätzung aus erkannten Zutaten, keine Diagnose, Blutwerte klärt die Arztpraxis | Der Satz steht an beiden Stellen, nicht nur im Profil | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Konkrete Lücken-Schließer mit Menge („2 EL Leinsamen für dein Omega-3“), aus einer geprüften Tabelle auf dem Gerät, mit Quelle und Stand | Zu jeder offenen Lücke mindestens ein Vorschlag mit Menge; Tabelle liegt in der App, nicht in der KI-Antwort | offen (noch nicht bewertet) |
| V2 | Tausch am Foto: „Statt X nimm Y, das bringt mehr Calcium“, bezogen auf genau diese Mahlzeit | Ergebnis nennt mindestens einen Tausch, der eine erkannte Zutat betrifft | offen (noch nicht bewertet) |
| V3 | Einkaufsliste der Lücken: aus der Wochen-Sicht mit einem Tipp, abhakbar, teilbar, auch ohne Abo | Liste entsteht aus den offenen Nährstoffen; Teilen funktioniert ohne Kauf | offen (noch nicht bewertet) |
| V4 | Ruhige Oberfläche als Gegenentwurf zu Cronometer; Eisen kurz und alltagsnah erklärt (Vitamin C dazu, Abstand zum Kaffee) | Hauptbildschirm zeigt höchstens die sechs Nährstoffe; kein Werbeplatz, kein Konto | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Scheingenauigkeit: Jod oder B12 in genauen Mikrogramm aus einem Foto | Keine Nachkommastellen; Zahlen nur als Spanne mit „geschätzt“ | offen (noch nicht bewertet) |
| F2 | Diagnose-Sprache („Mangel“, „Unterversorgung“, „du brauchst“) | Textsuche DE und EN: Die Wörter kommen nicht vor; stattdessen „wenig erfasst“ | offen (noch nicht bewertet) |
| F3 | Dauerhaft rote Ampel, weil Tabletten oder angereicherte Produkte nicht mitzählen | Testfall: Nutzer mit B12-Tablette sieht B12 nicht rot | offen (noch nicht bewertet) |
| F4 | Belehrender Ton, Schuld-Wörter, Warnfarben für normales Essen | Durchsicht der Texte; Rot nur in der Wochen-Sicht, nie als Urteil über eine einzelne Mahlzeit | offen (noch nicht bewertet) |
| F5 | Verbindungen versprechen, die brechen (Apple Health) | Keine solche Zusage in App oder Store-Text, solange sie nicht gebaut und getestet ist | offen (noch nicht bewertet) |
| F6 | Abnehm-Versprechen oder Kalorien als Hauptsache | Kalorien sind kein Hauptwert; kein Text zu Gewicht verlieren | offen (noch nicht bewertet) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔:** Die erste Mahlzeit wird vollständig ausgewertet, bevor eine Bezahlseite erscheint.
- **A2:** Der Preis steht spätestens am Ende des Fragebogens.
- **A4 ⛔:** Die App richtet kein Wochenabo ein (nur Monat und Jahr).
- **A7:** Je Nährstoff eine Stufe plus „so sicher bin ich“ (sicher / mittel / unsicher); Zahlen als Spanne.
- **A8:** Je Nährstoff ein kurzer Grund („weil Tofu und Brokkoli erkannt“).
- **A9:** Ergebnis je Foto speichern, nie neu würfeln; die Wochen-Sicht rechnet das Gerät aus gespeicherten Werten.
- **A10:** Unscharfes Foto oder kein Essen: ablehnen mit Tipp, nicht raten, zählt nicht als Gratis-Auswertung.
- **A11:** Siehe P5.
- **A12 ⛔:** „Wenig erfasst“ heißt nie „Mangel“, „gut erfasst“ heißt nie „du bist versorgt“.
- **A13:** Quelle und Stand der Referenzwerte sichtbar (im Steckbrief ist keine Quelle festgelegt: vor dem Bau
  festlegen, zum Beispiel die Referenzwerte der DGE, und selbst nachprüfen). KI-Schätzung und Tabellenwert getrennt.
- **A14:** Ein Hauptschritt je Ergebnis und je Woche („Diese Woche: Jod. Jodsalz verwenden oder Nori dazu“).
- **A15:** Wochenverlauf über mehrere Wochen; Erinnerung freundlich und abschaltbar.
- **A16:** Wochen-Rechnung, Lücken-Tabelle und Einkaufsliste entstehen auf dem Gerät.
- **A17:** Vor dem ersten Foto der ehrliche Satz: Das Foto wird zur Auswertung kurz übertragen und nicht gespeichert,
  alles andere bleibt auf dem iPhone. Einkaufsliste und Verlauf frei exportierbar.
- **A18:** Kurzer Fragebogen; jede Frage ändert das Ergebnis (Tabletten, Jodsalz, angereicherter Pflanzendrink).
- **A20 ⛔:** Eigene Ergebnis-, Start- und Verlaufsansicht nach `docs/VARIANTEN.md`.
- **B1.1 (sinngemäß):** Nach dem Unsichtbaren fragen. Hier weniger Fett als: welches Öl (Raps- oder Leinöl zählt für
  Omega-3), Jodsalz, angereichert oder nicht.
- **B1.2:** Gemischte Gerichte (Eintopf, Bowl, Curry) als unsicherer kennzeichnen als Einzelzutaten.
- **B1.3:** Siehe P6.
- **B1.4:** Essstörungs-Hilfe eingeschaltet, kein Abnehm-Versprechen, Ziel bleibt „gut versorgt vegan“.

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔** Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (fehlt im Kern, Stand 2026-11-28; als Wunsch
  in `APP.md` vermerken, nicht selbst nachbauen).
- **A3 ⛔, A4 ⛔** Aufbau der Bezahlseite (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen).
- **A6** „Abo verwalten“ und „so kündigst du“ im Profil.
- Kamera und Analyse-Ablauf, Essstörungs-Hilfe, Altersabfrage, Abzeichen und Serien.

## 8. Die fünf wichtigsten Dinge für diese App (in dieser Reihenfolge)

1. Nahrungsergänzung und angereicherte Produkte zählen mit (P3, P4, F3). Ohne das ist die Wochen-Sicht falsch.
2. Ehrliche Sprache: Stufe, Spanne, „wenig erfasst“, Hinweis auf Blutwerte (P7, F1, F2, A12).
3. Wochen-Sicht mit „fehlt noch“ und einem klaren Hauptschritt (P2, A14).
4. Lücken-Schließer mit Menge aus geprüfter Tabelle, dazu die Einkaufsliste (V1, V3, A16).
5. Erste Auswertung gratis, berichtigen und neu auswerten, gleiches Foto gleiches Ergebnis (A1, P5, A9).

## 9. Widersprüche zum Steckbrief

- **Im Steckbrief fehlt die Nahrungsergänzung.** Der Marktbericht nennt sie Pflicht: B12 kommt bei Veganern fast immer
  aus Tabletten. Eine „Wochen-Ampel“ nur aus Fotos wäre bei B12 dauerhaft rot und damit falsch. Vorschlag: P3 und P4
  als Pflicht aufnehmen.
- **„Ampel“ mit Rot klingt nach Diagnose.** Vorschlag: drei Stufen mit den Worten „gut erfasst / etwas erfasst /
  wenig erfasst“. Farbe ja, aber das Wort „Mangel“ nie.
- **Jod und B12 sind aus einem Foto kaum zu schätzen** (Jodsalz sieht man nicht). Vorschlag: diese beiden vor allem
  über Profil-Fragen und Etikett-Foto führen und im Ergebnis immer als „unsicher“ kennzeichnen.

## 10. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | noch nicht bewertet | Bauvorgabe geschrieben, App noch nicht gebaut |
