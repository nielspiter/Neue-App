# Boerse (Belego), Runde 15: Baubericht
Zweig `claude/boerse-leitbild`, Programmstand ba90dc176 (90e2fb21e plus Testanpassung). Kern unverändert. Funktion und Noten entscheidet die Nachprüfung.

## Befunde
- **K1:** Ein Umrechnungskurs gilt nur noch für sein eigenes Währungspaar. Fehlt der passende, bleiben die Beträge leer und die App fragt. Zahlen ohne Währungszeichen gelten nicht mehr als Heimatwährung, wenn der Beleg nur fremde Währungen nennt.
- **K2:** Die Warnung vor Beträgen in fremder Währung rechnet die gedruckte Rundung ein und lässt sich von einem Cent nicht mehr abschalten.
- **Prüfseite (E1 bis E5):** umgesetzt, eine Frage nach der anderen, Zahl der offenen Angaben sichtbar. Neue Texte in 8 Sprachen, nicht von Muttersprachlern gegengelesen.

## Tests
- Neu `RundeFuenfzehnTests.swift`. K1 und K2 scheitern nachweislich gegen den alten Leser.
- Zwei Zeilen in `OberflaecheTests` entfernt: Sie maßen eine Doppeltaste, die es nicht mehr gibt.
- 2.882 öffentliche Musterbelege, alt gegen neu: Deutschland und Österreich je 91 anders (66 nur intern, 23 ohne genannte Euro jetzt leer, 2 genauer); Schweiz 613 anders (384 nur intern, 229 ohne genannte Franken jetzt leer).

## Läufe
- **CI 52169879073 grün, 240 Tests, 0 Fehler.**
- **Fotolauf 52170051200 grün, 159 Bilder** (Programmstand ba90dc176), alle angesehen, abgelegt in `docs/screenshots/Boerse-*.jpg` auf dem App-Zweig.
  - **Falsches Bild:** `3d-auswertung-rechnung` zeigt den Seitenwechsel zur Auswertung statt der Rechnung. Das Motiv fehlt, im Satz von Runde 14 ebenso.
  - `10-pruefen-dollar-warnung-groesste-schrift`: Beim Rollen scheint die Zeile „Zahltag 25.11.2026“ hinter Uhrzeit und Schließen-Knopf durch. Das Feld mit dem falschen Betrag ist neben der Warnung nicht zu sehen.
  - `1-begruessung` und `11-depot` blieben beim ersten Versuch leer („App läuft, Ansicht bleibt leer“), nach einem Neustart der App waren sie gefüllt. Ob das am langsamen Simulator oder an der App liegt, ist nicht geklärt.
  - Runde 16 (d7b265002) überholt kein Bild: gleiche Oberfläche, die 8 Belegtexte der Fotos werden gleich gelesen.

## Offen
- Die Nachprüfung fand M1, M2, einen Rest von K1 und zwei Belege aus K2: siehe `Boerse-16.md`.
