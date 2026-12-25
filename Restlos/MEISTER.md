# Restlos: Meisterentwurf „Die Kante“

**Leitidee:** Der Abstand zum Rot sind die Tage, die eine Zutat noch hat. Jede Zutat steht als Wort auf einem Brett. Ist sie heute fällig, kippt das Wort über die Kante ins Rot. Ein Rezept ist ein schwarzes Brett, das über das Rot reicht und das Wort wieder hält.
Das kann nur diese App, denn nur sie schätzt aus einem Foto, was zuerst weg muss. CookTab zeigt Mengen als Zeichnung; hier gibt es keine Zeichnung und kein Speisenfoto, nur Wörter. So geht jede Zutat in jeder Sprache.
Verworfen: „Vorne im Fach“ (Wörter werden nach hinten kleiner, skizzen/skizze.html, Bild B). Es zeigt eine Rangfolge, aber keine Tage, und Wichtiges am Ende wird unlesbar.

## Satz je Seite
01 Iss zuerst, was zuerst weg muss. · 02 Der Reis muss heute weg. · 03 Stimmt das? · 04 Dieses Rezept rettet den Reis. · 05 Das ist der nächste Handgriff. · 06 Restlos gegessen. · 07 Sechs gegessen, eins weggeworfen. · 08 Jeden Abend wissen, was weg muss. · 09 wie 02, größte Schrift · 10 wie 02, dunkel. Zugaben: 11 Ich, 12 Einkauf, 13 Zutat angetippt, 14 Rezepte.

## Ein Zeichen, eine Bedeutung
- **Rot = fällig oder verloren.** Vorschlag Tomate **#DE1B2C** (Weiß darauf etwa 5:1), dunkel **#D21F30**. Der Farbwert steht nicht im STILREGISTER, die Familie hat dort nur ersetzte oder nicht gewählte Einträge; bitte eintragen. Rot nie für Knöpfe, Löschen oder Schmuck. Wo nichts fällig werden kann (Einkauf, Immer da), gibt es kein Rot.
- **Graues Brett = Fach, schwarzes Brett = Rezept oder geschafft.** Hohles Wort = fehlt noch.
- Hauptknopf schwarz (dunkel: weiß). Grund #FFFFFF / #0B0B0F, Text #101217 / #F4F5F8, Nebentext #5C6370 / #A0A6B3, Brett #C9D0DA / #454B58.
- Schrift SF Pro (im Entwurf Inter), Wörter Semibold. Serifen entfallen.

## Bewegung
- Neues Foto: Wörter rutschen von links an ihren Platz, 0,45 s, zuletzt kippt das heutige (Feder, einmal, 8 Grad).
- Rezept gewählt: Das schwarze Brett fährt von links über das Rot, das Wort richtet sich auf.
- Kochen: Nach jedem Schritt weicht das Rot nach rechts; nach dem letzten ist die Seite weiß.
- „2 Tage länger“: Das Wort rückt sichtbar von der Kante weg.
- Bewegung reduzieren: alles steht sofort, nur überblenden.

## Bewusst entfallen
Wochenziel-Ring, Kacheln, Serie, Kartenstapel, Symbole je Lebensmittel, Verlauf-Hintergrund, Begrüßung, zweiter Reiter „Start“ neben „Vorrat“ (jetzt eine Seite „Kühlschrank“).

## Fotos
Keine Seite braucht ein Beispielfoto. Für Store-Bilder und den Demo-Lauf der Kamera fehlt eines: ein echter, offener Kühlschrank von vorn, hochkant, Tür ganz auf, gut lesbar darin eine Schale Reis, angebrochener Feta, Cherrytomaten, Zucchini, Naturjoghurt halb verdeckt, Blumenkohl, vier Eier; keine Marken, Freigabe für gewerbliche Nutzung.

## Offene Punkte, vor dem Bau zu klären
- **Preise:** Gezeichnet sind 5,99 € und 26,99 € aus scripts/asc_preise.json. APP.md nennt 2,99 € und 14,99 €, alte Fotos 4,99 € und 29,99 €. In der App kommt der Preis immer aus dem Store.
- **Fehler im heutigen Code:** Nach dem Kochen gilt alles Passende als ganz verbraucht, auch vier Eier, wenn zwei gebraucht wurden (`markPantryUsed`). Auf Seite 06 gehört je Zutat ein „noch etwas da“. Nicht gezeichnet, weil es die Funktion noch nicht gibt.
- „Restlos gegessen“ spielt mit dem Arbeitsnamen. Bei neuem Namen und in anderen Sprachen trägt der Satz auch allein („All gone“).

## Nachtrag vor dem Einbau (verbindlich)
Namen stehen links bei 20, Tage rechts; nur Fälliges kippt. Das Rot beginnt unter der Uhr und endet nach der fälligen Zeile. 04: Titel „Das rettet“, Knopf „Jetzt kochen“. 08: „Beispiel“ unter dem Brett. 13: Tage im Rot.
