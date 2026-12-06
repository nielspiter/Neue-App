# GainPlate Etappe 2: Premium-Design (Stand 2.12.2026)

Zweig `gp-design`, Stand 26a0689b (noch nicht hochgeladen, noch nicht im Bau-Lauf geprüft).
Grundlage: Leitfaden „Anmutung eines Marktführers“ (Stufe B), Messlatte Nr. 39 bis 41, MacroFactor-Plan Etappe 2.

## Die Regeln (gelten jetzt für jeden Bildschirm)

Alle Regeln stehen an einer einzigen Stelle in der App (`Sources/Design/GPStyle.swift`). Jeder Bildschirm holt sie dort ab.

1. **Orange nur für das Wichtigste.** Orange hat nur noch die eine Haupttaste eines Bildschirms und der Foto-Knopf unten.
   Das Orange ist etwas dunkler als vorher, damit die weiße Schrift darauf gut lesbar ist.
2. **Jeder Nährwert hat genau eine Farbe, überall gleich:** Kalorien schiefergrau, Eiweiß beerenrot, Kohlenhydrate
   salbeigrün, Fett veilchenblau. Diese Farben stehen im Ring, in den Balken, an den Punkten und in den Diagrammen.
   Keine davon ist Orange. Das Gewicht hat ein eigenes, ruhiges Blau.
3. **Vier Schriftarten-Rollen:** Titel, Abschnitt, Inhalt, Zusatz (klein und grau). Dazu nur für die eine große Zahl
   (zum Beispiel die Kalorien im Foto-Ergebnis) die „Kennzahl“ aus dem Leitfaden. Die Systemschrift des iPhones, alles
   wächst mit der eingestellten Schriftgröße.
4. **Fester Abstand:** Rand 16, eng zusammen 8, Listenzeile 12, zwischen Abschnitten 24. Ecken nur in drei Rundungen
   (Karten 16, Tasten und Bilder 12, kleine Marken 8). Keine Schatten auf Karten.
5. **Keine Verläufe, kein Leuchten.** Tasten sind einfarbig, der Foto-Knopf leuchtet nicht mehr.
6. **Auswahl ist nicht Orange.** Gewählte Felder (zum Beispiel „Alles · Hälfte“, „klein · normal · groß“, Zeitraum)
   sind dunkel gefüllt, die anderen hellgrau.
7. **Listen statt Kartenstapel.** Mahlzeiten und Bereiche stehen als ruhige Liste auf einer Fläche mit feinen Linien.
8. **Menüleiste:** Der aktive Reiter ist dunkel und mit gefülltem Zeichen, die anderen grau. Der Foto-Knopf ist eine
   ruhige orange Taste in der Mitte.
9. **Dunkle Ansicht:** Jede Nährwert-Farbe hat eine hellere Fassung für die dunkle Ansicht.

## Was sich je Bildschirm geändert hat

- **Heute:** Ring außen Kalorien, innen Eiweiß in den festen Farben (vorher Orange). Neben dem Ring vier Zeilen mit
  Farbpunkt und dünnem Balken. „HEUTE“ nicht mehr in Großbuchstaben. Phase und Trainingstag als kleine graue Marken.
  Die Mahlzeiten stehen als eine ruhige Liste (Bild, Name, Uhrzeit, Wert) statt einzelner Karten, „Alle im Tagebuch“
  als letzte Zeile. Hinweise (wiegen, gestern, Wochenplan) als gleich gebaute ruhige Zeilen. Suchfeld weiß statt grau.
  Mehr Luft zwischen den Blöcken.
- **Foto-Ergebnis:** Die Kalorien als eine große Kennzahl. Eiweiß, Kohlenhydrate und Fett als drei kleine Kacheln mit
  Farbpunkt. Gewählte Antworten dunkel statt Orange, kein Verlauf. Tipp, Zugaben, Posten und „Eintrag berichtigen“
  neutral. Orange bleibt nur „Ins Tagebuch eintragen“ (oder nach dem Speichern „Fertig“).
- **Tagebuch:** Wochenleiste mit grauer Auswahl, die kleinen Füllbalken in der Kalorien-Farbe. Neu gespeicherte Einträge
  grau hervorgehoben statt orange. Tagesurteil und Stand neutral.
- **Eintragen (Blatt):** Reiter oben als dunkle Auswahl. Die „+“-Knöpfe in jeder Zeile neutral (vorher viele orange
  Kreise). Hinweise und Symbole grau.
- **Fortschritt:** „Gewicht eintragen“ ist die eine orange Taste. Gewicht als ruhige Kennzahl, Kurve und Punkte im
  Gewichts-Blau, Ziel-Linie grau. Die Bereiche unten als eine Liste. Nährwert-Kacheln und Detailseiten in den festen
  Farben, Zeitraum-Auswahl dunkel.
- **Plan:** Nur „Ziel und Tempo ändern“ ist orange. Wochensäulen in der Kalorien-Farbe, Zustand als kleine graue Marke,
  Wochentag-Auswahl dunkel, Links neutral.
- **Premium und Bezahlseite:** Bezahlseite im ruhigen Aufbau des Kerns (Preis, Abbuchungstag, was gratis bleibt, oben
  sichtbar). Premium-Erklärung mit einer Haupttaste, Beispiel auf weißer Fläche, das Wort „Premium“ als kleine graue Marke.

Unverändert: Aufbau der Bildschirme, alle Wege und Knöpfe, „ca.“-Regeln, Schutzregeln, Tests.

## Offen

- Im Bau-Lauf prüfen (es gibt hier keinen Mac). Dann Bildschirmfotos hell und dunkel, größte Schrift.
- Die ruhige Menüleiste des Kerns zeigt unter dem Foto-Knopf kein Wort. Das kleine „Premium“ unter dem Knopf fehlt
  dadurch (der Hinweis bleibt beim Tippen und für VoiceOver). Wunsch an den Kern: Wort unter dem ruhigen Foto-Knopf.
- In `docs/VARIANTEN.md` die Zeile GainPlate anpassen (Menü ruhig, Bezahlseite ruhig, Analyse ruhig, Knöpfe einfarbig,
  Systemschrift).
- Stufe C (Bewegung, Haptik) und die übrigen Unterseiten (Rezepte, Wochenplan, Einstellungen) folgen danach.
