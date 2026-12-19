# Calendula – Vorstellung

![Heute](entwuerfe/app-fotos-v25/Zyklus-3-heute.jpg) ![Kalender](entwuerfe/app-fotos-v25/Zyklus-5-kalender.jpg) ![Eintragen](entwuerfe/app-fotos-v25/Zyklus-4-eintragen.jpg)

**Was die App kann:** Periode, Stimmung und Beschwerden eintragen (fast 40 Merkmale). Die Periode braucht dafür 1 Tipp, drei Beschwerden 5 Tipps. Die App
schätzt, wann die nächste Periode und die fruchtbaren Tage ungefähr kommen. Sie zeigt alles im Kalender und im Verlauf und erstellt einen
Bericht für die Frauenärztin (PDF/CSV). Das unterscheidet sie von der Zyklus-Anzeige in Apple Health: Tagebuch mit vielen Merkmalen,
Bericht für die Frauenärztin, Verlauf je Zyklus als Balken und ein eigener Kinderwunsch-Modus (Temperatur, LH-Tests).

**Was sie nicht kann:** Sie hilft nicht bei der Verhütung, stellt keine Diagnose und begleitet keine Schwangerschaft. Dafür gibt es die
Geschwister-App „Schwangerschaft“.

**Für wen:** Frauen und Mädchen ab 16, die ihre Periode verfolgen, und Paare mit Kinderwunsch.

**Die 5 wichtigsten Entscheidungen** (alle von Claude als Empfehlung getroffen, alle umkehrbar):
1. **Nichts verlässt das iPhone.** Es gibt kein Konto, keinen Server, keine KI und keine Werbung. Den Bericht teilt nur die Nutzerin
   selbst. Das ist die Antwort auf das größte Misstrauen gegenüber dem Marktführer Flo.
2. **Name „Calendula“** (Ringelblume, von lat. *calendae*, „erster Tag des Monats“). Er funktioniert in allen 8 Sprachen. Astra hat
   blind abgestimmt: Calendula 20 Punkte, Platz 1.
3. **Hell und leicht, mit eigener Marke.** Koralle ist die einzige warme Farbe (Knöpfe und Periode), so wie sie im Stilregister für
   Calendula eingetragen ist; Himmelblau steht für die fruchtbaren Tage. Eine feine, zweifarbige Ringelblume in Koralle ist das Zeichen
   (App-Symbol, Begrüßung, Startseite). Die Schrift ist überall die iPhone-Schrift ohne Serifen, wie es der Design-Standard verlangt.
   Auf der Startseite steht ein offener Zyklus-Bogen statt Flos rosa Kreis; die Menüleiste hat keinen Extraknopf.
4. **Ehrlich bei der Vorausschau.** Sie nennt den erwarteten Tag und den frühesten möglichen Beginn (z. B. „ca. 25. Dez.“ und
   „Frühestens 24. Dez.“) und ist immer als Schätzung markiert, auch direkt unter der Legende im Kalender. Die fruchtbaren
   Tage sind sichtbar (Annahme „ja“, braucht das Ja von Niels) und lassen sich abschalten.
5. **Faires Abo.** 35,99 € im Jahr mit 7 Tagen Test oder 6,99 € im Monat, kein Wochenabo. Eintragen, Kalender, Vorausschau,
   Erinnerungen und der Bericht über 3 Zyklen bleiben gratis. Premium enthält Muster rund um die Periode und den Bericht über alle Zyklen.

**Stand 19.12.2026:**
- Alle Bildschirme sind gebaut, in 8 Sprachen.
- Die Prüfläufe in der CI sind grün (zuletzt Prüflauf 34, Build und alle Tests).
- Prüfung durch Zugang 2 am 19.12. übernommen: Farbe zurück auf Koralle und Schrift zurück auf die iPhone-Schrift (beides war gegen
  die Regeln), Bezahlseite und Fragebogen jetzt in allen 8 Sprachen, schlanker Knopf „Eintragen“.
- Blinde Prüfungen v6–v24; zuletzt (v24, nach den Regeln) hochwertig ja, menschlich, keine Verwechslung mit Flo, Clue, Apple Health
  oder den eigenen Apps. Fotos: `entwuerfe/app-fotos-v25/` (auch Französisch, Italienisch, Niederländisch, Portugiesisch).
- Bildschirmfotos und App-Store-Texte sind fertig.
- **TestFlight wartet auf den App-Eintrag bei Apple**: Calendula · com.nielspiter.zyklus. Den Eintrag kann nur Niels anlegen.
- Offen sind die Marke „Calendula“, das Ja zu den fruchtbaren Tagen und Name und Anschrift in der Datenschutzerklärung.
- Nur im gemeinsamen Kern lösbar (bewusst nicht angefasst): eigene Blüte statt Rosette auf der Bezahlseite.

**Mehr dazu:**
- Jeder Bildschirm mit Begründung, Alternativen und dem, was schon vorbereitet ist: [BEGRUENDUNG.md](BEGRUENDUNG.md)
- Entscheidungsweg mit Datum:
  [koordination/entscheidungen/zyklus.md](https://github.com/nielspiter/Neue-App/blob/claude/project-thread-cznay1/koordination/entscheidungen/zyklus.md)
  (Zweig `claude/project-thread-cznay1`)
- Regeln dazu:
  [koordination/ENTSCHEIDUNGSWEG.md](https://github.com/nielspiter/Neue-App/blob/claude/project-thread-cznay1/koordination/ENTSCHEIDUNGSWEG.md)
