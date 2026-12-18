# Blindtest Calendula – App-Fotos v9

Grundlage: nur die 8 Bilder in diesem Ordner, verglichen mit `docs/screenshots/` (Bauchgefuehl-3, Ketoblick-3, Leichtraum-3, Stilfaden-3, Rotstift-3) und Wissen über Flo, Clue und Cal AI. Kein Quellcode, keine Begründungstexte gelesen.

## Urteile

**(a) Leicht, modern, hochwertig? – teilweise**
- Leicht: ja. Viel Luft, wenige Karten, ruhige Flächen, keine Bilderflut. Heute ist in 2 Sekunden erfasst (Zyklustag 24, Periode in 6 Tagen).
- Modern: ja. Schwebende Menüleiste, Bogen-Anzeige, Serifen-Überschriften.
- Hochwertig: nur teilweise. Ich, Bezahlseite und Begrüßung sehen aus wie die iOS-Standardliste (graues `#F2F2F7`-artiges Grau, weiße Karten, Symbole aus dem System-Satz). Die Schriften sind gemischt: Begrüßung und Bezahlseite in fetter Sans, die App selbst in Serife, in Verlauf sogar beide in einer Zahl („29“ Serife, „Tage“ fette Sans). Zwei Rottöne laufen nebeneinander (Ziegelrot bei Knöpfen, Korallrot bei Schaltern und Periodenbogen). Die Symbole in Eintragen passen nicht zueinander.

**(b) Menschlich gestaltet oder KI-Standard? – eher KI-Standard**
Sichtbare Schablonen-Muster:
- Grauer Hintergrund, weiße Karten mit großem Radius, Abschnittstitel in grauer Kleinschrift (Ich, Bezahlseite) – iOS-Einstellungs-Schablone.
- Symbole aus dem System-Satz in Markenfarbe vor jeder Zeile (Begrüßung 3×, Ich 7×, Bezahlseite 2×).
- Eintragen: ca. 25 gleich aussehende weiße Pillen, ohne Symbol, ohne Stärke-Abstufung (Schmierblutung/leicht/mittel/stark sehen gleich aus).
- Bezahlseite: Standardaufbau „Symbol – Titel – Satz – zwei Tarifkarten – Abzeichen – großer Knopf – Kleingedrucktes – drei Links untereinander“.
- Menschliche Spuren, die bleiben sollten: der Halbbogen mit stimmigen Anteilen (Periode ≈ 5/29, fruchtbar ≈ Tag 11–17), „Spanne 23.–25. Dez.“, „Wie berechnet?“, die Punkt-Streifen in Verlauf mit Ø-Linie, die Mini-Zeitleiste im Kalender.

**(c) Zu ähnlich zu Flo/Clue oder den Firmen-Apps? – teilweise**
- Flo: nein. Kein Rosa, keine Illustrationen, kein großer Vollkreis.
- Clue: teilweise. Bogen mit Phasen und großer Tageszahl in der Mitte erinnert an Clues Zyklus-Ring; Verlauf mit einer Zeile je Zyklus und Länge rechts erinnert an Clues Zyklus-Verlauf. Eigenständig genug, aber nicht unverwechselbar.
- Cal AI: Bogen mit großer Zahl in der Mitte ist das gleiche Anzeige-Muster wie Cal AIs Ringe.
- Firmen-Apps: ja an zwei Stellen.
  - Menüleiste: schwebende Kapsel + runder Extraknopf rechts daneben ist bei Leichtraum-3 identisch (gleiche Form, gleiche Lage, gleicher gefüllter Hintergrund am aktiven Reiter).
  - Farbe und Schrift: das Ziegelrot ist praktisch das Rot von Rotstift-3; Serifen-Überschriften auf Grau wie Rotstift und Stilfaden. Nebeneinander im App Store wirken Calendula und Rotstift wie eine Familie.
  - Der Name Calendula (Ringelblume, orange-gelb) findet sich in der Gestaltung nirgends wieder – verschenkte Eigenart.

## Sichtbare Fehler und Widersprüche

Zahlen geprüft und stimmig: 25. Nov. + 23 Tage = 18. Dez. = Zyklustag 24; 18. Dez. + 6 = 24. Dez.; Zyklen 28/29/30/28/29 passen zu den Startdaten (4. Juli → 1. Aug. → 30. Aug. → 29. Sept. → 27. Okt. → 25. Nov.), Ø 28,8 ≈ 29, Spanne 28–30, 25. Nov. + 28/30 = 23./25. Dez.; Eisprung 10. Dez. = 14 Tage vor 24. Dez.; fruchtbar 5.–11. Dez.; Einträge 9. und 17. Dez. im Kalender als Punkte; 6 Perioden / 5 Zyklen in Ich passt; Bezahlseite erste Abbuchung 25.12.2026 = 18.12. + 7 Tage.

Gefundene Fehler:
1. **Eisprung-Zeichen uneinheitlich**: im Kalender und in der Mini-Zeitleiste eine Raute, auf Heute und Begrüßung ein weißer Kreis im blauen Bogen.
2. **Heute-Marker unbeschriftet**: der schwarze Punkt auf dem Bogen (Heute, Begrüßung) hat keine Beschriftung; neben dem weißen Eisprung-Punkt sind es zwei unerklärte Punkte.
3. **Dunkelmodus (Bild 9)**: der Heute-Punkt wird weiß – jetzt gibt es zwei weiße Punkte auf dem Bogen (Eisprung und Heute), kaum zu unterscheiden.
4. **Verlauf, Punktlage**: der Punkt für 29 Tage liegt links der Ø-Linie, obwohl 29 > Ø 28,8; alle Punkte sitzen ca. 5 px (≈ 0,3 Tage) zu weit links. Achsenbeschriftung „ab 20“ … „33“ ist ungleich formuliert.
5. **Kalender**: vorausberechnete Periode beginnt schraffiert erst am 24., die angezeigte Spanne beginnt am 23. – der 23. ist nicht als möglich markiert. Legende erklärt nur „Periode (vorausberechnet)“, nicht die echte Periode (volles Rot in der Mini-Zeitleiste).
6. **Bezahlseite**: Satz „Wenn du Mitteilungen erlaubst, erinnern wir dich an …“ wird von der festen weißen Fußfläche hart mitten im Satz abgeschnitten (keine weiche Ausblendung). „7 Tage gratis“ steht 4× auf einem Bildschirm. Abzeichen „Günstiger pro Monat“ ohne Zahl (35,99 € / 12 = 3,00 € statt 6,99 €, also 57 % günstiger).
7. **Schrift-Bruch**: „Calendula“ (Begrüßung) und „Calendula Premium“ (Bezahlseite) in fetter Sans, alle App-Bildschirme in Serife.
8. **Zwei Rottöne**: Knöpfe Ziegelrot, Schalter (Ich) und Periodenbogen Korallrot; im Dunkelmodus wird der Plus-Knopf Korallrot.
9. **Eintragen, Symbole**: Blutung = rote Umriss-Tropfen, Stimmung = schwarzer Umriss-Smiley, Körper = rot gefülltes Männchen – drei Stile.
10. **Lesbarkeit Heute**: „Ausfluss: wie Eiweiß · viel Lust“ steht schon jetzt bündig am Kartenrand; bei großer Schrift wird das abgeschnitten.

## Korrekturen je Bildschirm

- **1 Begrüßung**: „Calendula“ in der App-Serife; Bogen beschriften („Periode“, „fruchtbar“, „heute“) oder durch ein echtes Beispiel ersetzen; Leerraum zwischen Karte und Fußzeile (ca. 110 px) verkleinern oder Fortschritt „1 von 5“ als Punkte zeigen.
- **3 Heute**: Heute-Punkt beschriften oder als Strich mit „heute“ wie im Kalender; Eisprung als Raute; Einträge-Zeilen zweizeilig erlauben (Datum oben, Stichworte darunter).
- **4 Eintragen**: Blutungsstärke als Tropfen 1–3 statt reiner Wörter; Symbole eines Stils (alle Umriss, eine Farbe); „nichts davon“/„keine Blutung“ optisch absetzen (z. B. gestrichelt).
- **5 Kalender**: 23. Dez. als „möglich“ (heller schraffiert) zeigen; Legende um „Periode“ (voll) ergänzen.
- **6 Verlauf**: Punkte exakt auf den Wert setzen; Achse „20“ … „33 Tage“; „29“ und „Tage“ in einer Schriftfamilie.
- **7 Ich**: Schalterfarbe = Markenrot; „Mein Ziel“ als ruhiges Segment statt großer gefüllter Pille.
- **8 Bezahlseite**: Titel in Serife; eigenes Bild statt Listen-Symbol; Abzeichen mit Zahl („3,00 € pro Monat“ oder „57 % günstiger“); „7 Tage gratis“ auf 2 Nennungen kürzen; drei Links in eine Zeile; Fußfläche mit weicher Kante statt harter Schnittkante.
- **9 Heute dunkel**: Heute- und Eisprung-Punkt farblich trennen (z. B. Heute = Strich in Textfarbe, Eisprung = blaue Raute).

## Die 3 wirkungsvollsten Maßnahmen

1. **Eigene Markenfarbe und eigene Menüleiste**: Ringelblumen-Orange/Safran statt Rotstift-Rot, und eine Menüleisten-Ausführung, die nicht der von Leichtraum gleicht. Größter Hebel gegen „Familienähnlichkeit“ (Apple 4.3) und gegen Schablonen-Eindruck.
2. **Bogen-Zeichen vereinheitlichen und beschriften**: Eisprung überall Raute, Heute überall als beschrifteter Strich, im Dunkelmodus klar unterscheidbar. Behebt Fehler 1–3 auf vier Bildschirmen.
3. **Eine Schrift- und Farbsprache durchziehen**: Begrüßung und Bezahlseite in der App-Serife, ein Rot statt zwei, Symbole eines Stils; dazu die Bezahlseite straffen (Zahl im Abzeichen, Links in eine Zeile). Hebt den hochwertigen Eindruck am stärksten.
