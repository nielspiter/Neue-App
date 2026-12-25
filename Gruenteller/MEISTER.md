# Grünteller: der Wochenteller
**Was nur diese App kann:** Sie zeigt, was auf einem veganen Teller fehlt. Der Gegenstand ist ein Teller mit sechs Plätzen, je Nährstoff einer. Gefüllt wird er mit dem eigenen Essen aus den eigenen Fotos. Die Lücke ist ein leerer Platz auf Porzellan.

## Zeichen (jede Bedeutung nur einmal)
- **Foto im Feld:** vom Foto geschätzt, vom Teller mit dem größten Beitrag.
- **Grün mit Haken:** von dir angegeben (Tablette, Eintrag ohne Foto, Jodsalz, erledigt).
- **Leeres Porzellan:** noch Platz. Volles Feld = gut (ab 90 %), Feld bis 64 % des Radius = etwas (ab 60 %), leer = wenig. Beim einzelnen Teller gelten die Stufen viel, etwas, kaum. Keine Zwischengrößen, sonst täuscht das Bild Genauigkeit vor.
- **Schwarzes Plus:** hier passt etwas dazu; Tippen öffnet Vorschläge.
- **Blasses Foto** (nur Ergebnis und Bezahlseite): liegt auf dem Teller, bringt aber wenig.
- **Schwarzer Umriss** (nur Verlauf): das Feld, von dem die Überschrift spricht.
- Die Plätze sind immer gleich, oben beginnend im Uhrzeigersinn: Protein, B12, Jod, Calcium, Omega-3, Eisen.

## Satz je Seite
| Bild | Satz |
|---|---|
| 01 Einstieg | Was auf dem Teller leer bleibt, siehst du sofort. |
| 02 Woche, 08 dunkel | Für Jod ist noch Platz, Jodsalz hilft. |
| 03 Foto | Den ganzen Teller in den Kreis. |
| 04 Ergebnis, 11 nach einem Tipp | Viel Eisen und Protein; Jodsalz sagst du selbst dazu. |
| 05 Verlauf | Jod blieb vier Wochen fast leer. |
| 06 Bezahlseite | Ein Esslöffel Tahin passt noch auf dieses Mittagessen. |
| 07, 12 größte Schrift | Dasselbe untereinander, rollbar. |
| 09 Einkauf | Zwei Dinge für die leeren Plätze. |
| 10 Ich | So viel gehört an einem Tag auf deinen Teller. |

## Farben
Akzent, Vorschlag: **Erbsengrün #74B72B** (dunkel #7FC833), im STILREGISTER nicht vergeben. Nächste Nachbarn: Limette #A3E635 (Metriva, viel heller) und #2F7A14 (Avinota, viel dunkler). Nie als Schrift, nie als Knopf.
Feld hell #BFE08F mit Haken #2C5209, dunkel #5C9A20 mit weißem Haken. Schrift und Hauptknopf #14161B. Porzellan #FFFFFF bis #EDEFF3, Rand #E1E4EA, leer #E9ECF1. Dunkel wird daraus Steingut #33363F bis #22242B, leer #121318.
Schrift SF Pro (im Bild Inter). Die sechs Nährstoff-Farben entfallen ganz.

## Bewegung
- Ergebnis: Das Foto liegt rund und ganz da (0,4 s), sechs Schnitte laufen von der Mitte nach außen (0,35 s), schwache Felder verblassen (0,3 s).
- Jodsalz antippen: Grün wächst im Jod-Feld von der Mitte nach außen, leichtes Klopfen.
- Hinzufügen: Der Teller schrumpft auf den Wochenteller, geänderte Felder wachsen. Bei „Bewegung reduzieren“ nur überblenden.

## Skizzen
A Wochenteller, B Tisch mit sechs ganzen Tellern (skizzen/tafel.png). Gewählt A: ein Gegenstand, die Lücke ist sofort zu sehen, und dieselbe Form trägt Ergebnis und Verlauf. B zeigt mehr Essen, sieht aber aus wie ein Symbolraster.

## Bewusst entfallen
Ampel und große „4 von 6“, Nährstoff-Blüte (Blüten gehören Calendula), sechs Farben, Kartenstapel, Verlaufsknöpfe, Serien-Flamme. Pflanzen-Vielfalt, Abzeichen und Fahrplan stehen im Verlauf weiter unten. Der runde Mittelknopf wird zum beschrifteten Knopf über der Leiste.

## Behobene Mängel aus note.md
Dort steht nur: älteste Gestaltung, kein Akzent im Register, kein Ernährungstagebuch. Neue Leitidee, Akzentvorschlag oben, keine Kalorien auf den Hauptseiten. „Schätzung, keine Diagnose“ steht im Einstieg, der Blutwerte-Hinweis im Verlauf; der volle Hinweistext bleibt am Seitenende von Woche und Ergebnis.

## Fotos
Alle Bilder sind gemeinfrei. Curry, Tofu und Bowl sind die Motive aus Gruenteller/DemoPhotos, hier in den besser aufgelösten Ausschnitten aus einem älteren GainPlate-Stand (/tmp/altgain/Apps/GainPlate/Resources/DemoPhotos: demo-curry, demo-scan, demo-bowl). Benötigt werden drei weitere vegane Teller senkrecht von oben, rund, mindestens 1200 px, helles Tageslicht: Haferbrei mit Walnüssen, Linsengericht mit Spinat, Nudeln oder Ofengemüse. Sonst wiederholen sich im Verlauf drei Motive. demo-buddha-bowl (482 × 640) ist für die Kameraseite knapp.

## Noch schwach oder offen
- Der Verlauf wiederholt drei Fotos.
- Nach vielen Einträgen ohne Foto wird der Teller überwiegend grün.
- Ein angebrochener Tag drückt den Wochenschnitt (WeekStatus.compute teilt durch alle erfassten Tage). Morgens würden Felder schrumpfen. Vorschlag: heute erst ab zwei Mahlzeiten mitzählen. Das ändert die Rechnung und braucht eine Entscheidung.
- Nicht blind benotet; Bilder sind HTML, nicht am Gerät geprüft.
