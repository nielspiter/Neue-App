# Rasenrat

**Zweck:** Rasen oder Unkraut fotografieren und sofort sehen, wie es dem Rasen geht (Rasen-Note 0 bis 100), was ihm
fehlt und was jetzt zu tun ist, mit einem Pflegekalender fürs ganze Jahr. Unkraut wird bestimmt und immer ohne Gift
bekämpft: biologisch zuerst, dann von Hand, dann bessere Pflege.

**Zielgruppe:** Hausbesitzer und Gartenfreunde mit eigenem Rasen, die keine Fachleute sind und keinen Unkrautvernichter
benutzen wollen oder dürfen.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Rasenrat` / „Rasenrat“ |
| Bundle-ID | `com.nielspiter.rasenrat` |
| Proxy-ID | `lawn` (`proxy/src/recipes/lawn.ts`) |
| Abos | `rasenrat.premium.yearly` (Vorschlag 24,99 €, 3 Tage gratis), `rasenrat.premium.monthly` (4,99 €). Bewusst kein Wochenabo (Marktbericht 06: Erkennungszeichen der Billig-Klone) |
| Gratis | 3 Prüfungen (unbrauchbare Fotos zählen nicht) |
| Aufbau | Menü mit großem Mittelknopf, Fragebogen mit Zähler „2 von 8“, Kacheln, Titel mittig, Fragen → Rasenplan → App, Bezahlseite „Vergleich“, Analyse mit Scan-Strahl, Rahmen hochkant, Fahrplan als Karten, Karten gefüllt, Knöpfe eckig einfarbig, Hintergrund gruppiert, Schrift Serif/extra fett |
| Farben | Moosgrün `#3B6E22`, Stroh-Gold `#D4A72C` |

## Eigener Nutzen
- **Rasen-Note:** Die KI vergibt fünf Teilnoten (Dichte, Farbe, Gleichmaß, Unkraut, Moos); die App rechnet daraus auf
  dem iPhone die Rasen-Note 0 bis 100 (gewichtet) und zeigt sie als Grashalme. Dazu Stufe in Worten, Veränderung seit
  dem letzten Mal, der „größte Hebel“ (schwächste Teilnote) und ein Verlauf als Linie.
- **Zwei Prüf-Arten:** Mittelknopf fragt „Ganzen Rasen prüfen“ oder „Unkraut bestimmen“ (eigene Tipps und Zusatzfotos).
- **Unkraut-Bestimmung:** Name, botanischer Name, Sicherheit, Verbreitung, was die Pflanze über den Boden verrät
  (Zeigerpflanze) und ein Lösungsweg in fester Reihenfolge: biologisch → von Hand → Pflege. Die App sortiert selbst,
  auch wenn die KI anders antwortet. Alle Funde gesammelt im Bereich „Unkraut“.
- **Jahres-Pflegekalender:** 11 bis 16 Schritte, passend zu Rasenart, Sonne, Mäher, Sorgen aus dem Fragebogen und den
  Problemen der letzten Prüfung („Wichtig für dich“). Monatsleiste, Abhaken je Jahr, Fortschrittsring, Mengen für die
  eigene Fläche (Saat, Dünger in g/kg, Wasser in Litern, als Richtwert). Erinnerungen am Monatsanfang (nur lokal).
  Südhalbkugel (z. B. Australien, Brasilien, Südafrika, Argentinien) wird erkannt, der Kalender um sechs Monate verschoben.
- Sicherheitsstufe der Einschätzung und je Problem „Kann auch sein: …“ (andere mögliche Ursachen).
- Vor der Kamera ein Satz, wohin das Foto geht (KI-Dienst, nicht gespeichert).
- Abzeichen für Pflege und Fortschritt.

## Besonderheiten
- **Keine Mittel empfehlen, die verboten sind:** Die KI-Anweisung verbietet Unkrautvernichter, Pflanzenschutzmittel,
  Markennamen, Wirkstoffe und Hausmittel wie Essig oder Salz. Dünger wird nur „ohne Unkrautvernichter“ empfohlen,
  Kalk nur nach Bodentest.
- Alle Werte und Mengen sind als Schätzung/Richtwert gekennzeichnet. Kein Mindestalter.
- Abgrenzung: keine andere App der Familie befasst sich mit Garten oder Pflanzen.

## Offene Punkte
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/rasenrat/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).

## Wünsche an den Kern
- Keine.
