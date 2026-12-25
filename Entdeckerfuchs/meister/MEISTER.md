# Entdeckerfuchs: Meisterentwurf
**Die eine Sache:** Das fotografierte Ding wird ausgeschnitten und der Fuchs trägt es in seinen Bau. Der Bau im Querschnitt wächst mit jedem Fund, jedes Thema ist eine Kammer. Er ersetzt das Sticker-Album auf Hügeln, führt Fuchs, Hügel und Sticker aber weiter.
**Verworfen** (`quelle/sk.png`, Bild 3 und 4): Riesenfund mit kleinem Fuchs darauf. Laut, aber die Startseite verriet die Lösung der Aufgabe, und die Sammlung blieb ein gewöhnliches Album. Der sitzende Fuchs vor dem Foto wurde daraus für Seite 03 übernommen.

## Satz je Seite, laute Stelle
| Seite | Satz | laut |
|---|---|---|
| 01 Einstieg | Der Fuchs findet mit euch Dinge und nimmt sie mit. | Käfer auf dem Kopf |
| 02/07/08 Start | Such heute etwas ganz Kleines und fotografiere es. | der lange Fuchs vom Boden bis zum Ausgang |
| 03 Hinschauen | Der Fuchs schaut sich dein Foto an. | Foto |
| 04 Ergebnis | Das ist ziemlich sicher ein Marienkäfer. | Käfer |
| 05 Bau | Hier liegt alles, was du gefunden hast. | der Bau |
| 06 Bezahlseite | Drei am Tag sind gratis, mit Abo dürfen alle mit. | drei drinnen, zwei draußen |
| 09 Eltern | Das hat euer Kind entdeckt, darüber könnt ihr reden. | Gesprächsidee |
| 10 Schläft | Für heute ist Schluss, morgen geht es weiter. | schlafender Fuchs |
| 11 Quiz | Wie heißt das? | Fund |

## Regeln
- Funde haben keinen weißen Rand (Wunsch des Inhabers): sauber ausgeschnitten, weicher Schatten, nachts ein leiser Schein.
- Nur Funde sind Fotos, nur der Fuchs und seine Welt sind gezeichnet.
- Orange `#D9480F` = Knopf und Auswahl. Fuchsfell `#F0672A`. Gras `#4FAE5B` nur als 7 pt starke Kante, nie Fläche.
- Hell: Himmel `#EDF6FF`, Erde `#C9E6FF`, Kammer `#FFFFFF`, Gang `#E0F1FF`, Schatten `#8FA5D0` 75 %. Dunkel: `#0C0F1C`, `#1A2036`, `#2D3656`, `#222A46`, Schatten `#11172A`, Pfoten `#3C4677`. Text `#1B1F3B` / `#F4F5FA`, leise `#565C73` / `#B4B8C8`.
- Die Himmelsfarbe ist einen Hauch kräftiger als der Standard (`#F6F7F9`), sonst verschwindet die weiße Schnauze.
- Schrift SF Rounded (im Bild Nunito). Titel 40/44, 36, 32 heavy; Text 19/26; klein 14 bis 16. Knopf 64 pt hoch, Kapsel, Rand 20. Kammern Rand 12, Inhalt Rand 44.
- Die Pfoten als Sicherheitsanzeige entfallen: Pfoten zählten auch die Monatsaufgabe. Die Sicherheit steht jetzt als Wort im Satz.

## Bewegung
Start: der Fuchs zieht sich hoch (0,5 s), schaut zur Aufgabe, ein Ohr zuckt alle 6 bis 9 s. Hinschauen: Kopf neigt sich 5°. Einkleben: Fund schrumpft, fällt durch den Gang in seine Kammer, Haptik beim Aufkommen; danach öffnet sich der Bau dort. „Bewegung reduzieren“: nur Überblenden.

## Fehler aus note.md
- **Fuchs steif und immer gleich:** fünf Haltungen (steht, streckt sich, schnüffelt, sitzt von hinten, schläft), Blick und Ohren einzeln beweglich, auf jeder Seite eine andere Lage. `Views/FoxView.swift`.
- **Texte abgeschnitten:** Knopf in größter Schrift nur „Foto“, volle Bezeichnung für VoiceOver. Kein `lineLimit(1)` mit Verkleinern an Fundnamen. Bezahlknopf ohne zweite Preiszeile. Noch offen: Bezahlseite, Bau und Ergebnis in größter Schrift sind nicht gezeichnet, Vorgaben in BAUPLAN.md 9.

## Fotos, die gebraucht werden
1. **Marienkäfer**, gemeinfrei, Tier mindestens 1200 px breit, ganz scharf, von schräg oben. Im jetzigen Foto (960 × 640) ist er nur rund 180 px breit, auf 03 und 04 sichtbar weich.
2. **Bagger oder Spielzeugauto**, seitlich, freigestellt, ab 1200 px: zeigt, dass die App nicht nur Natur kann.
3. **Pusteblume** mit Stiel statt rundem Ausschnitt; **Katze** ganz, die jetzige ist unten gerade abgeschnitten.
Der Käfer wurde für den Entwurf neu freigestellt (`quelle/st.py`), sein Rand ist sauberer als in `cut-ladybird.png`.

## Runde „auf 8“
- Erde und Himmel frischer (Werte oben). Auf der Erde sind zweite Knöpfe weiß.
- Neue Haltungen `sit`, `wave`, `leap` in `quelle/fuchs.js`: winkt = Begrüßung, sitzt mit schiefem Kopf = fragt nach, springt = geschafft und Bezahlseite.
- 06: Der Abo-Satz ist die Überschrift, die Kammer mit Gratis-Funden ist weg; „Ohne Abo bleiben 3 am Tag gratis“ steht unter den Preisen. 14 zeigt die größte Schrift.
