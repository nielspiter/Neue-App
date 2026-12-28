# Leichtraum: Store-Texte, Entwurf (DE, EN)

Stand 28.12.2026. Entwurf, nicht eingereicht. Übersetzungen FR, ES, IT, PT, NL, PL: `store-texte-sprachen.md`.

Leitplanken: kein Preis im Text, keine fremden Markennamen, kein Versprechen über Gefühle oder Gesundheit, nur Funktionen, die es in der App gibt.

| Aussage | Beleg |
| --- | --- |
| zwei bis fünf Zonen, Aufgaben mit Zeit und Schritten, Frage je Ding | `proxy/src/recipes/declutter.ts` |
| 5, 15 oder 60 Minuten, Pause, Vorlesen | `Recipe.swift` (`limits`), `FocusTimerView.swift`, `StepReader.swift` |
| geschaffte Zonen verschwinden | `Models.swift` (`goneZones`) |
| Vergleich mit beiden Fotos, sonst Rückfrage | `RootView.swift` (`scanFlow`), `PlanResultView.swift` (`saveOnce`) |
| nie „Entsorgen“ bei Batterien, Medikamenten und so weiter | `Care.swift`, `Tests/VorsichtTests.swift` |
| drei Gratis-Fotos, Nachher-Fotos frei | `Recipe.swift` (`freeScans`, `isFreeOfCharge`) |
| was übertragen wird | Datenblatt in `APP.md`, `Tests/VersandTests.swift` |

## Deutsch (DE)

| Feld | Grenze | Text | Zeichen |
| --- | --- | --- | --- |
| Name | 30 | Leichtraum | 10 |
| Untertitel | 30 | Ausmisten, Zone für Zone | 24 |
| Werbetext | 170 | Fotografiere eine volle Ecke und bekomme kleine Aufgaben mit Zeit und Grund. Was geschafft ist, verschwindet aus dem Foto. Entscheiden tust du. | 143 |
| Stichwörter | 100 | ausmisten,aufräumen,ordnung,entrümpeln,umzug,schrank,keller,minimalismus,haushalt,timer,aufgaben | 96 |

### Beschreibung (DE, 1816 Zeichen, Grenze 4000)

```text
Leichtraum macht aus einem Foto deines vollen Schranks oder Zimmers einen ruhigen Plan: zwei bis fünf Zonen, kleine Aufgaben und zu jedem erkannten Ding eine Frage, die beim Entscheiden hilft.

SO FUNKTIONIERT ES
- Du fotografierst eine Ecke, einen Schrank oder ein Zimmer und schreibst, wenn du magst, dazu, was dich am meisten stört.
- Du bekommst Aufgaben mit Zeitspanne und Schritten. Die erste ist die leichteste.
- Du startest einen Block mit 5, 15 oder 60 Minuten. Ist die Zeit um, darfst du aufhören.
- Geschaffte Zonen verschwinden aus dem Foto. Am Ende zeigt ein Nachher-Foto den Unterschied.

WAS DAZUGEHÖRT
- Vier Stapel: Behalten, Verkaufen, Spenden, Entsorgen. Jede Wahl lässt sich zurücknehmen.
- Aufgaben streichen, eigene hinzufügen, Zonen umbenennen.
- Schritte vorlesen lassen, Blöcke pausieren.
- Liste der Stapel und der losgelassenen Dinge zum Teilen.
- Verlauf und Abzeichen mit erlaubten Pausentagen.

EHRLICH GESAGT
- Die Vorschläge stammen von einer KI und können falsch sein. Unsicher Erkanntes ist gekennzeichnet.
- In geschlossene Schränke und Kisten kann die App nicht sehen.
- Batterien, Medikamente, Farben, Geräte, Datenträger, Ausweise und Erinnerungen schlägt die App nie zum Entsorgen vor, sondern sagt, wo du fragen kannst.
- Die App nennt keine Geldbeträge und bewertet weder dich noch deine Wohnung.

DATENSCHUTZ
Kein Konto, keine Werbung, kein Tracking. Zur Auswertung gehen nach deiner Zustimmung das Foto, dein getippter Text und wenige Angaben an einen KI-Dienst, beim Nachher-Foto auch das Vorher-Foto. Wir speichern davon nichts. Räume, Fotos und Pläne liegen auf deinem iPhone.

Kostenlos: drei Fotos für neue Pläne; Nachher-Fotos zählen nicht mit. Danach mit Abo beliebig viele Fotos. Deine Räume bleiben auch ohne Abo offen. Preise und Laufzeit siehst du vor dem Kauf.
```

## English (EN)

| Feld | Grenze | Text | Zeichen |
| --- | --- | --- | --- |
| Name | 30 | Leichtraum | 10 |
| Untertitel | 30 | Declutter, zone by zone | 23 |
| Werbetext | 170 | Photograph a full corner and get small tasks with a time and a reason. What is done disappears from the photo. You make every decision. | 135 |
| Stichwörter | 100 | declutter,tidy,organize,organizer,cleanup,moving,wardrobe,closet,minimalism,home,timer,tasks | 92 |

### Beschreibung (EN, 1632 Zeichen, Grenze 4000)

```text
Leichtraum turns a photo of your full wardrobe or room into a calm plan: two to five zones, small tasks, and for every recognised thing a question that helps you decide.

HOW IT WORKS
- Photograph a corner, a wardrobe or a room and, if you like, type what bothers you most.
- Get tasks with a time range and steps. The first one is the easiest.
- Start a session of 5, 15 or 60 minutes. When time is up, you may stop.
- Finished zones disappear from the photo. At the end, an after photo shows the difference.

WHAT IS INCLUDED
- Four piles: keep, sell, donate, throw away. Every choice can be undone.
- Remove tasks, add your own, rename zones.
- Have the steps read aloud, pause sessions.
- Share the list of piles and of the things you let go.
- History and badges that allow rest days.

HONESTLY SPEAKING
- The suggestions come from an AI and can be wrong. Things it is unsure about are marked.
- The app cannot see into closed cupboards or boxes.
- The app never suggests throwing away batteries, medicines, paint, devices, data storage, identity papers or keepsakes. It tells you where to ask.
- The app names no amounts of money and rates neither you nor your home.

PRIVACY
No account, no ads, no tracking. For the analysis, after your consent, the photo, the text you type and a few details go to an AI service, for an after photo also the before photo. We store none of it. Spaces, photos and plans are on your iPhone.

Free: three photos for new plans; after photos do not count. Then a subscription for as many photos as you like. Your spaces stay open without a subscription. You see prices and duration before you buy.
```
