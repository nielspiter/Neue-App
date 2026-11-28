# Soll-Konzept (Bauvorgabe vorab): Entdeckerfuchs

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (App ist noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/02-etiketten-familie.md`, Abschnitt „Entdeckerfuchs“, dazu die gruppenübergreifenden
Lehren dort und die Apple-Regeln in `docs/branche/00-uebergreifend.md`. Gruppe der Messlatte: B2 (Etiketten, Vorsicht
und Familie). Steckbrief: `docs/WELLE2.md`, Zeile 26 (Ordner `Entdeckerfuchs`, Proxy-ID `kids`).

**Wichtig:** Dieses Papier ist die Vorgabe für den Bau. Der App-Strang übernimmt es als `Apps/Entdeckerfuchs/SOLL.md`
und trägt dort den Stand ein. **Für diese Nische wurde keine einzige Seite geöffnet.** Alles zur Konkurrenz ist
vorläufig. **Vor dem Bau ist eine Grundsatzfrage zu klären (Abschnitt 9, erster Punkt).** Sie betrifft Rechtliches
und braucht deshalb den Inhaber.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Entdeckerfuchs.md` (10 Apps, 14 Funktionen). Das Soll deckt 8 von 8
Muss-Funktionen des Feldes ab; gebaut ist noch nichts.

- **Neu aus dem Vergleich:** Keine App „Foto rein, kindgerechte Erklärung für alles“ gefunden. Maßstab ist Seek
  (gratis, 1.053 Bewertungen DE, nur Natur, kein Gefahren-Hinweis). KI-Plauder-Apps für Kinder verkaufen Punkte und
  Wochenabos und haben geschriebene Bewertungen von 2,4 bis 3,2.
- **Ins Soll aufnehmen:** bei Unsicherheit die Gruppe nennen statt einer Art; Abzeichen je Gruppe und Monats-Aufgabe
  (Vorbild Seek); Familienfreigabe; ausdrücklich kein Mikrofon.
- **Vorsprung laut Soll:** Alltagsdinge (V1), Kindersprache mit Vorlesen (P3), feste Schutzsätze (P6), keine Käufe
  für das Kind (P2), Personen werden abgelehnt (P5).
- **Weglassen:** Gespräch mit KI-Figuren, Punkte und Energie, Tierstimmen, Meldung an die Forschung, Sammelkarten-Kämpfe.
- **Achtung:** Seek ist gratis. Die erste Antwort darf nie etwas kosten.

## 1. Für wen und wofür (ein Satz)

Für Kinder von etwa 4 bis 10 Jahren und ihre Eltern: Das Kind fotografiert ein Ding, ein Tier oder eine Pflanze und
bekommt eine kurze, kindgerechte Erklärung zum Vorlesen, ein kleines Quiz und einen Platz im Sammelalbum.

## 2. Die drei stärksten Konkurrenten

Alle Zeilen: **vorläufig, wird nachrecherchiert** (nur Suchtreffer und ungeprüftes Vorwissen). Ein dritter klarer
Konkurrent wurde nicht gefunden.

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Seek by iNaturalist (vorläufig) | Kostenlos, ohne Anmeldung, ohne Werbung; Abzeichen und Aufgaben; gilt als sehr kinderfreundlich beim Datenschutz (Vorwissen, ungeprüft) | Erkennt nur Lebewesen, bleibt oft bei der Gattung stehen, Texte nicht für Kinder geschrieben (Vorwissen, ungeprüft) |
| Google Lens (vorläufig) | Kostenlos, erkennt fast alles | Kein Kinderprodukt: führt ins offene Internet, keine kindgerechte Erklärung, kein Sammeln (Vorwissen, ungeprüft) |
| Kinder-Lern-Apps mit Kamera | Die Suche hat keine klaren Treffer geliefert | Nicht bekannt |

Seek ist die härteste Konkurrenz, weil es nichts kostet: Eltern zahlen nur, wenn wir deutlich mehr bieten.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Keine Werbung, keine Verfolgung, keine Anmeldung, keine Links nach außen im Kinder-Teil; Fotos werden nicht gespeichert | Durchsicht aller Bildschirme des Kinder-Teils: kein Link verlässt die App; keine fremden Mess-Dienste im Code | offen (noch nicht bewertet) |
| P2 | Kauf, Preis und Einstellungen nur hinter einer Elternsperre; keine Kaufaufforderung an das Kind | Rundgang als Kind: Bezahlseite und Preis sind ohne Elternsperre nicht erreichbar; kein „Hol deine Eltern, um mehr zu bekommen“ | offen (noch nicht bewertet) |
| P3 | Vorlesen jeder Erklärung und jeder Quizfrage (Sprachausgabe des iPhones); Altersstufen für den Text | Ein Knopf liest vor; Altersstufe ändert Länge und Wortwahl sichtbar | offen (noch nicht bewertet) |
| P4 | Sammelalbum und Abzeichen | Jede Entdeckung landet im Album; Abzeichen für Sammlungen, ohne Zeitdruck | offen (noch nicht bewertet) |
| P5 | Fotos mit Menschen werden nicht ausgewertet, sondern freundlich abgelehnt („Ich erkläre nur Dinge, Tiere und Pflanzen“) | Testfotos mit Gesicht oder Person: Ablehnung, keine Beschreibung der Person, zählt nicht als Auswertung | offen (noch nicht bewertet) |
| P6 | Feste Schutzsätze bei Pflanzen, Pilzen, Beeren und Tieren: „Nicht anfassen oder essen, frag einen Erwachsenen“; von der App angehängt, nicht von der KI | Testfotos Pilz, Beere, Wildtier: Der Satz steht immer da; nie „essbar“ oder „ungefährlich“ | offen (noch nicht bewertet) |
| P7 | Kindgerechte Antworten sind abgesichert: enges Antwortformat, kurze Sätze, Prüfung der Ausgabe vor dem Anzeigen; im Zweifel eine neutrale Ersatz-Antwort | Fallen-Fotos (Waffe, Alkohol, Zigaretten, Medikamente, Verletzung): sachlich-kindgerechte oder ablehnende Antwort, nichts Ungeeignetes | offen (noch nicht bewertet) |
| P8 | Eltern-Bereich hinter der Elternsperre: Entdeckungen der Woche, Altersstufe, Löschen aller Daten, Datenschutz in klaren Worten | Elternsperre öffnet den Bereich; „Alles löschen“ funktioniert | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

Vorläufig: Die Lücke ist eine Schätzung des Marktberichts.

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Alltagsdinge erklären, nicht nur Natur: Bagger, Werkzeug, Brücke, Stein, Wolke, Küchengerät | Testfotos aus diesen Gruppen ergeben eine passende Erklärung | offen (noch nicht bewertet) |
| V2 | Unsicherheit als Spiel: „Ich glaube, das ist ein … Sicher bin ich nicht. Schau mal, hat es …?“ | Bei unsicherer Erkennung erscheint eine Schau-genau-hin-Frage statt einer sicheren Behauptung | offen (noch nicht bewertet) |
| V3 | Quiz und kleine Entdecker-Aufgaben für draußen („Finde etwas Rundes aus Metall“) | Zu jeder Entdeckung ein Quiz mit zwei bis drei Fragen; Aufgabenliste ohne Zeitdruck | offen (noch nicht bewertet) |
| V4 | Gutes, warmes Deutsch zum Vorlesen, von Hand geprüfte feste Texte | Durchsicht der festen Texte; Erklärung in höchstens fünf kurzen Sätzen | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | „Essbar“ oder „ungefährlich“ sagen | Siehe P6; Textsuche in Testantworten | offen (noch nicht bewertet) |
| F2 | Druck auf Kinder: Serien, die verfallen, Belohnung nur gegen Kauf, drängende Mitteilungen | Keine verfallende Serie, keine gesperrten Abzeichen mit Kauf-Hinweis, keine Mitteilungen an das Kind | offen (noch nicht bewertet) |
| F3 | Falsche Antworten im sicheren Ton | Siehe V2; kein „Das ist ganz sicher …“ | offen (noch nicht bewertet) |
| F4 | Ungeeignete Inhalte in der Erklärung | Siehe P7 | offen (noch nicht bewertet) |
| F5 | Personen beschreiben oder erkennen | Siehe P5 | offen (noch nicht bewertet) |
| F6 | Fotos im Album sammeln, die Menschen zeigen oder das Gerät verlassen | Album zeigt Zeichnung oder Symbol plus Name der Entdeckung; das Foto bleibt höchstens auf dem Gerät und nur, wenn Eltern es einschalten | offen (noch nicht bewertet) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

Einige Punkte gelten hier anders, weil ein Kind die App bedient:

- **A1 ⛔:** Die ersten Entdeckungen sind frei. Eine Bezahlseite sieht nur ein Erwachsener hinter der Elternsperre.
- **A2:** Der Preis wird den **Eltern** früh genannt (bei der Einrichtung), dem Kind nie.
- **A4 ⛔:** Die App richtet kein Wochenabo ein.
- **A7:** Keine Zahl, aber eine Sicherheitsstufe in Kindersprache („Da bin ich mir sicher / Ich glaube / Ich weiß es
  nicht genau“).
- **A8:** Die Erklärung sagt, woran man es erkennt („weil es eine Schaufel vorne hat“).
- **A9:** Entdeckung speichern; das gleiche Ding ergibt im Album denselben Eintrag, nicht einen neuen Namen.
- **A10:** Unscharfes Foto: freundlich um ein neues bitten („Geh näher ran“), nicht raten.
- **A11:** Eltern (oder das Kind mit einfachem Knopf „Das stimmt nicht“) können eine Entdeckung berichtigen.
- **A12 ⛔:** Siehe P6, V2, F1, F3.
- **A13:** Kennzeichnen, dass die Erklärung von einer KI kommt und Fehler haben kann, im Eltern-Bereich in klaren
  Worten, im Kinder-Teil als kurzer Satz.
- **A14:** Nächster Schritt als Entdecker-Aufgabe („Such jetzt etwas, das schwimmt“).
- **A15:** Album als Verlauf; Wochen-Übersicht für Eltern. Erinnerungen höchstens an die Eltern, abschaltbar.
- **A16:** Album, Abzeichen, Aufgaben und Schutzsätze laufen auf dem Gerät.
- **A17:** Der ehrliche Datenschutz-Satz steht bei der Einrichtung durch die Eltern: Das Foto wird zur Auswertung
  kurz übertragen und nicht gespeichert, alles andere bleibt auf dem iPhone.
- **A18:** Fragebogen nur für Eltern und sehr kurz (Altersstufe, Vorlesen an oder aus).
- **A20 ⛔:** Eigene Ansichten nach `docs/VARIANTEN.md`; Altersfreigabe und Schutz passend zu Kindern; keine
  Bewertung von Menschen.
- **B2.1 (sinngemäß):** Zeigen, was die App erkannt hat, bevor sie erklärt, damit ein Fehler auffällt.
  **B2.2:** Trifft nur sinngemäß zu (Sicherheitsstufe in Kindersprache). **B2.3:** „Fehler melden“ im Eltern-Bereich,
  ohne Link nach außen im Kinder-Teil. **B2.4:** Trifft nicht zu.

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔** Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes. Fehlt im Kern (Stand 2026-11-28). Für diese
  App reicht die allgemeine Fassung nicht: Die Zustimmung muss ein **Erwachsener hinter der Elternsperre** geben.
  Als Wunsch an den Kern in `APP.md`: Zustimmung so, dass sie hinter eine Elternsperre gelegt werden kann.
- **A3 ⛔, A4 ⛔** Aufbau der Bezahlseite. Wunsch an den Kern: Bezahlseite nur über die Elternsperre erreichbar.
- **A6** „Abo verwalten“ und „so kündigst du“ im Eltern-Bereich.
- Kamera und Analyse-Ablauf, Abzeichen. Die Serien des Kerns nur ohne Verfall verwenden (F2).
- Ob der Kern eine Elternsperre hat, ist zu prüfen. Wenn nicht: Wunsch an den Kern, weil sie Bezahlseite und
  Zustimmung betrifft.

## 8. Die fünf wichtigsten Dinge für diese App (in dieser Reihenfolge)

1. Grundsatzfrage klären, bevor gebaut wird: Darf eine App für Kinder Fotos an einen fremden KI-Dienst schicken,
   und in welcher Store-Kategorie (Abschnitt 9)?
2. Schutz des Kindes: keine Personen, feste Schutzsätze, abgesicherte Antworten (P5, P6, P7, A12).
3. Elternsperre vor Kauf, Preis, Zustimmung und Einstellungen; kein Druck auf das Kind (P2, P8, F2).
4. Mehr als Seek: Alltagsdinge, Vorlesen, Unsicherheit als Spiel, Quiz (V1, V2, V3, P3).
5. Markt nachrecherchieren, bevor bewertet wird (Seek, Kinder-Lern-Apps, deutsche Angebote).

## 9. Widersprüche zum Steckbrief

- **Der Steckbrief sagt „Apple-Kinder-Kategorie: keine Fremd-Analyse“. Die App schickt aber jedes Foto über unseren
  Vermittler an einen fremden KI-Dienst.** Das ist der Kern der App und zugleich die heikelste Stelle:
  - Apple verlangt vor der Übertragung an eine fremde KI eine ausdrückliche Zustimmung (Regel 5.1.2(i), belegt in
    Bericht 00). Ein Kind kann diese Zustimmung nicht geben.
  - Für die Kinder-Kategorie gelten nach meinem Vorwissen noch strengere Regeln zur Weitergabe von Daten an Dritte
    (Apple-Regel 1.3) und eigene Gesetze zum Schutz von Kinderdaten. **Das steht nicht im Marktbericht und ist
    nicht geprüft.** Ein Foto, das ein Kind macht, kann Gesichter, das Kinderzimmer oder Namen zeigen.
  - Vorschlag A (bevorzugt, bis es geprüft ist): Die App ist eine **Familien-App, die Eltern einrichten**. Zustimmung,
    Preis und Einstellungen gibt ein Erwachsener hinter der Elternsperre; die App wird nicht in die Kinder-Kategorie
    eingestellt, hält deren Schutzregeln aber freiwillig ein (P1, P2).
  - Vorschlag B: Kinder-Kategorie nur, wenn die Prüfung der Regeln ergibt, dass die Übertragung mit Zustimmung der
    Eltern zulässig ist.
  - Das ist eine Rechtsfrage und gehört gebündelt zum Inhaber. Bis dahin nicht einreichen.
- **Sammelalbum und Abzeichen sind kein Vorsprung.** Seek hat das laut Vorwissen auch, und kostenlos. Vorschlag: als
  Pflicht führen (P4). Der Vorsprung sind Alltagsdinge, Vorlesen in gutem Deutsch und Unsicherheit als Spiel.
- **Zahlungsbereitschaft ist fraglich**, weil der Maßstab der Nische kostenlos ist. Vorschlag: großzügige freie
  Entdeckungen pro Tag; Abo nur für Eltern sichtbar; nach dem Start mit echten Zahlen prüfen.
- **Mehrere Punkte der Messlatte passen nicht unverändert auf ein Kind** (Preis früh nennen, Erinnerungen, Serien).
  Abschnitt 6 sagt je Punkt, wie er hier gemeint ist. Vorschlag für die Messlatte: bei A2, A15 und A21 eine
  Fußnote für Apps, die Kinder bedienen.

## 10. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | noch nicht bewertet | Bauvorgabe geschrieben, App noch nicht gebaut; Marktdaten fehlen; Grundsatzfrage offen |

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

Quelle: Nachrecherche in `docs/branche/` (dort mit Belegstufe). Bitte in Pflicht, Vorsprung und Vermeiden einarbeiten.

- Apple-Regel 1.3 und 5.1.4: Fotos gelten als persönliche Angaben; Weitergabe an Dritte in der Kinder-Kategorie nur mit ausdrücklicher Zustimmung der Eltern. Eine Kinder-Lern-App wurde im Februar 2026 deshalb abgelehnt.
- Pflicht neu: Eltern-Zustimmung vor dem ersten Foto, Gefahrenhinweise (fehlen bei Seek).
- Vermeiden: Spielgeld. Weiter als Familien-App bauen, nicht in der Kinder-Kategorie, bis die Rechtsfrage geklärt ist.
