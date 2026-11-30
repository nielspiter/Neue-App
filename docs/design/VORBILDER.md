# Was die besten Apps tun: Beobachtungen und abgeleitete Regeln

Fassung 1 · 30.11.2026 · eigene Analyse (Claude, stärkstes Modell), unabhängig von der Antwort des zweiten Modells
geschrieben. Grundlage: die Bildschirmaufnahmen des Inhabers von MacroFactor und BULKR, die Store-Vergleiche in
`docs/branche/`, sonst Wissen über die Apps (Stand kann veraltet sein; als Beobachtung, nicht als Messung zu lesen).
Wir haben keine großen Nutzertests. Deshalb gilt: Was mehrere Marktführer aus verschiedenen Branchen übereinstimmend
tun, behandeln wir als belegtes Prinzip.

## Vorbehalt zur Annahme „erfolgreich heißt gut gestaltet“

Sie stimmt im Schnitt, aber nicht für jede App. Manche sind groß durch Werbung, Alter oder Netzwerk (MyFitnessPal, viele
Banken) und tragen Altlasten. Wir lernen deshalb von dem, **was mehrere gute Apps gemeinsam haben**, und von Apps, die
ohne Netzwerk-Vorteil allein über Qualität gewachsen sind (Things, Flighty, MacroFactor, Oura, Headspace).

## Beobachtungen je Vorbild

| App | Was sie besonders gut löst | Übertragbare Regel |
|---|---|---|
| Apple Health, Fitness | Große ruhige Zahl, darunter Verlauf; feste Farbe je Messgröße; Ringe als Leitmotiv überall (App, Uhr, Widget). | Eine Hauptzahl je Ansicht. Ein Leitmotiv, das in App, Widget und Symbol wiederkehrt. |
| Apple Wetter, Karten | Eine Ansicht beantwortet die Frage sofort, Tiefe durch Scrollen und Antippen; Bewegung zeigt Zusammenhang. | Antwort zuerst, Einzelheiten darunter. Bewegung nur, wenn sie erklärt, woher etwas kommt. |
| MacroFactor | Schwarz bedient, Farbe gehört den Daten. Jede Analyse-Seite gleich gebaut, Erklärung direkt an der Kurve. Rechnet ehrlich mit unvollständigen Tagen. | Gleiches Muster für alle Detailseiten. Jede Zahl erklärt sich an Ort und Stelle. |
| Cal AI | Ein Hauptweg (Foto) von jedem Bildschirm; Ergebnis baut sich sichtbar auf; erster Start endet in einem persönlichen Plan. | Die Kernhandlung ist immer einen Tipp entfernt. Wartezeit wird gezeigt, nicht versteckt. |
| BULKR | „Was fehlt heute“ ohne Navigation; Rezepte mit Tausch; sagt, warum noch kein Wochen-Vorschlag kommt. Wirkt optisch klein (Maskottchen, viele Farben). | Den Grund für „noch nicht“ immer nennen. Kein Maskottchen, keine Schmuckfarben. |
| Revolut, N26 | Kontostand groß, letzte Vorgänge als ruhige Liste, jede Zeile gleich; Aktionen als wenige runde Tasten; sofortige Bestätigung mit Haptik. | Listen statt Kartenstapel. Jede Handlung bestätigt sich sofort und spürbar. |
| Headspace, Calm | Ruhe als Marke: viel Raum, wenig Text, ein Vorschlag für jetzt; kein Vorwurf bei Pausen. | Ein Vorschlag statt zehn. Rückkehr nach Pause freundlich, ohne Rückstand. |
| Duolingo | Jede Sitzung in unter drei Minuten abschließbar; klare Belohnung; aber Druck über Serien. | Kleine abschließbare Einheit übernehmen. Druck und Schuld nicht übernehmen. |
| Things | Fühlt sich organisch an: jede Geste antwortet sofort, Elemente bewegen sich von ihrem Ursprung, nichts ist überflüssig. | Reaktion im selben Augenblick. Weniger Elemente, dafür jedes durchgearbeitet. |
| Airbnb | Große echte Fotos, gleiche Bildrahmen, ruhige Schrift; Schritt für Schritt geführte Abläufe mit sichtbarem Fortschritt. | Echte Fotos groß und einheitlich. Mehrschrittige Abläufe zeigen, wo man steht. |
| Strava | Jede Aktivität wird zur ansehnlichen Karte, die man gern teilt. | Das Ergebnis ist ein schönes Objekt, kein Formular. |
| Oura | Drei Werte, je eine Aussage in Worten, dann Tiefe; „bereit“ statt Rohdaten. | Zahl plus Deutung in einem Satz. Rohdaten erst auf Wunsch. |
| Flighty | Dichte Information wirkt edel durch strenge Typografie; Live-Aktivitäten und Widgets in derselben Handschrift. | Dichte ist erlaubt, wenn die Rangfolge der Schrift streng ist. Die App geht außerhalb der App weiter. |
| Linear, Notion | Tastatur- und Gesten-Tempo, konsequentes System, leere Zustände als Einladung. | Tempo ist ein Gestaltungsmerkmal. Leere Zustände führen. |

## Abgeleitete Prinzipien

### Bedienung (Usability)

1. **Kernhandlung in einem Tipp von überall.** (Cal AI, Revolut) Prüfung: Von jedem Hauptbildschirm zählt man einen Tipp bis zur Kamera.
2. **Antwort zuerst.** (Wetter, Oura) Prüfung: Die Frage des Bildschirms ist ohne Scrollen beantwortet.
3. **Höchstens drei Handlungen für die häufigste Aufgabe**, höchstens eine für die Wiederholung. (Cal AI, Things)
4. **Alles ist umkehrbar.** Löschen mit „Rückgängig“, Bearbeiten nach dem Speichern, kein Verlust bei Abbruch. (Things, Apple Mail)
5. **Der Grund steht dabei.** Jede gesperrte, leere oder wartende Stelle sagt, warum und was als Nächstes hilft. (BULKR, MacroFactor)
6. **Gleiche Dinge gleich.** Ein Muster je Art von Seite, eine Stelle für Zeitraum-Wahl, eine für Bearbeiten. (Health, MacroFactor)
7. **Eingaben mit geringster Mühe.** Vorbelegte Werte, passende Tastatur, Regler mit sinnvollen Stufen, zuletzt Benutztes zuerst. (Revolut, Health)
8. **Barrierearm ab Werk.** Größte Schrift, VoiceOver, Kontrast, Tippflächen ab 44 Punkten. (Apple-Apps)

### Erlebnis über die Zeit (User Experience)

9. **Erste Minute:** ein persönliches Ergebnis vor jeder Bezahlfrage und vor jeder Berechtigung, die nicht nötig ist. (Cal AI, Headspace)
10. **Erster Tag:** Die App sieht mit einem Eintrag schon bewohnt aus; leere Zustände laden ein. (Notion, Things)
11. **Erste Woche:** ein erkennbarer Moment, in dem die App mehr weiß als am Anfang (erster Wochen-Abgleich). Bis dahin sagt sie, wie viele Tage noch fehlen. (BULKR, Oura)
12. **Jeder Besuch endet abgeschlossen.** Nach dem Eintrag eine ruhige Bestätigung und zurück zum Tagesstand. (Duolingo ohne den Druck, Revolut)
13. **Kein Vorwurf.** Fehlende Tage, Pausen und Rückkehr werden freundlich behandelt, nie als Rückstand. (Headspace)
14. **Die App geht außerhalb weiter.** Widget, Sperrbildschirm, Kurzbefehl, Mitteilung in derselben Handschrift, jede frei wählbar. (Flighty, Fitness)
15. **Vertrauen ist Teil des Erlebnisses.** Klare Worte zu Daten, Preis und Unsicherheit an der Stelle, an der die Frage entsteht. (Apple, Oura)

### Funktionslogik

16. **Zahl plus Deutung plus Herkunft.** Keine nackte Zahl; ein Satz, was sie bedeutet, und woher sie kommt. (Oura, MacroFactor)
17. **Mit lückenhaften Daten richtig umgehen.** Fehlendes ist unbekannt, nicht null; die App sagt, was sie deshalb nicht behauptet. (MacroFactor)
18. **Die App lernt die Gewohnheiten.** Häufiges, Zuletzt, Favoriten und übliche Zeiten stehen vorn. (Revolut, Cal AI)
19. **Tiefe in Schichten.** Erste Ebene für alle, zweite mit einem Tipp, dritte für Kenner; nichts Wichtiges nur in der Tiefe. (Health, MacroFactor)
20. **Der nächste Schritt ist angebunden.** Vom Ergebnis direkt zur Handlung: eintragen, Idee übernehmen, Plan anpassen, teilen, exportieren. (Strava, Airbnb)

### Was aus „ordentlich“ „atemberaubend“ macht

1. **Ein Signatur-Moment.** Ein einziger Ablauf, der so gut gemacht ist, dass man ihn zeigt (Strava-Karte, Apple-Ringe, Cal-AI-Auswertung). Für GainPlate: Das Foto des Tellers wird zum Eintrag, die Spanne baut sich auf, der Tagesring füllt sich um genau diesen Anteil.
2. **Daten als Bild.** Der Fortschritt ist ein schönes Diagramm, das man gern ansieht, nicht eine Tabelle (Health, Oura).
3. **Bewegung mit Bedeutung.** Elemente kommen von dort, wo sie herkommen (Things, Karten).
4. **Strenge Typografie.** Große, ruhige Zahlen mit leisen Einheiten (Flighty, Health).
5. **Großzügigkeit.** Raum, echte Fotos, keine Angst vor leerer Fläche (Airbnb, Headspace).

## Ersatz für Nutzertests (Rangfolge)

1. **Aufgaben-Durchlauf nach Schritten** für die fünf häufigsten Aufgaben, mit gezählten Tipps und Sekunden am Gerät.
2. **Vergleich nebeneinander** mit zwei Marktführern, Bildschirm für Bildschirm, durch das zweite Modell und den Inhaber.
3. **Erststart ohne Vorwissen**, als Video aufgenommen und Bild für Bild geprüft.
4. **Fünf-Sekunden-Prüfung** je Kernansicht: Frage, Hauptzahl, nächste Aktion.
5. **Rand-Prüfung:** leer, Laden, Fehler, ohne Netz, dunkel, größte Schrift, VoiceOver.
6. **Zufalls-Prüfung:** Abstände, Radien, Farben, Schriftgrößen auszählen.
7. **Der Inhaber am iPhone** nach jeder Runde; sein Urteil schlägt jede Punktzahl.
