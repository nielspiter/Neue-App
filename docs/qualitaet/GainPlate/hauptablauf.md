# Hauptablauf GainPlate im Simulator (29.11., Stand hebc7k 379f920, Testmodell gpt-5.4-mini)

Ablauf: Essen fotografieren → (beim ersten Mal KI-Zustimmung) → Ergebnis → „Zum Tagebuch hinzufügen“. Drei Essensfotos nacheinander, Daten bleiben zwischen den Teilen erhalten. Rohdaten und Bildschirmfotos: `hauptablauf/`.

| Teil | Foto | Tipper bis Tagebuch | Sekunden | Ziel erreicht |
| --- | --- | --- | --- | --- |
| 1 | Spaghetti | 3 (inkl. einmalige Zustimmung) | 58 | ja |
| 2 | Rindercurry mit Reis | 2 | 20 | ja |
| 3 | Schinken-Käse-Sandwich | 2 | 29 | ja |

Ab dem zweiten Essen also **2 Tipper und 20–29 s** vom Start bis zum Tagebuch (Sekunden enthalten Auswertung und Simulator-Wartezeiten; Kamera im Simulator ersetzt durch Testfoto, ein echter Auslöser-Tipper käme dazu). Teil 1 ist langsamer wegen Zustimmung und erstem Start.

Erster Lauf (06:23 UTC) hing in allen drei Teilen an der Zustimmung „Passt, Teller fotografieren“, weil der Test den Knopf nicht kannte; zweiter Lauf mit ergänztem Knopf (oben).

## Auffälligkeiten (aus den Bildschirmfotos)

1. Curry: Spanne **550–1.140 kcal** (Faktor 2) bei „Unsicher“. Ehrlich begründet, aber für ein Tagebuch sehr breit; der Mittelwert wird eingetragen.
2. Tagebuch-Kopf: „**1 Tage**“ (Serie) statt „1 Tag“, Einzahl fehlt.
3. Nach dem Eintragen zeigt „Heute“ den Fortschritt (1.400/2.500 kcal, 58/120 g Eiweiß) und einen passenden nächsten Schritt mit Vorschlägen. Der Ablauf ist geschlossen.
