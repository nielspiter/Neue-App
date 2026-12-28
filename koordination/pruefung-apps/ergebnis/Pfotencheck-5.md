# Pfotencheck, Lauf 5 (28.12.2026)

**Stand:** `claude/pruefung-pfotencheck` = `047d3c3caa6b123af80e3b5d3caf2718cd790489` (vorher `47d1568a`), gepusht.
**Prüflauf:** Zweig `claude/pruef-pfotencheck5`, CI **52281619686**, voller Fotosatz **52281632349**; beide laufen, nicht abgewartet.
Abgebrochen: Fotos 52273208709 (App-Bau hatte nicht begonnen). Stehen geblieben: 52273209366 (Fund 39), App-Bau wartet noch.
**Die Oberfläche ist weiter nie übersetzt worden.** Geprüft ist unter Linux: 97 Tests der Regeln, 0 Fehler (langsamster 61 s bei Last 20); geänderte Ansichten nur auf Schreibfehler gelesen (`-parse`); `check_strings.py` in Ordnung. Der Vermittler ist unverändert.

## R1: nicht verstandene Notiz
- Neue Stufe `noted` zwischen „beobachten“ und „unklar“: neutral grau, Überschrift „Beobachten, bei Sorge anrufen“, darunter wörtlich der verlangte Satz, unten „Praxis anrufen“. Acht Sprachen, ein Speicherort (`urgency.noted.advice`).
- Der Satz steht auch bei „in den nächsten Tagen“ und „heute“, bei verneintem Gefahrenwort (`unsure`) und bei viel Durst. Beim Notfall nicht, dort steht „sofort“. Beim schlechten Foto steht der Anruf-Knopf direkt unter dem Satz, weil die Leiste unten dem neuen Foto gehört.
- Grün nur noch ohne Notiz oder mit verstandener alltäglicher Notiz.
- Tests: `testReviewersSilentEmergenciesSayWhenToCall` (die 14 Sätze und 5 der Auslegungsfälle, sinngemäß nach dem Bericht), `testTheSentenceIsFixed`, `testOnlyUnreadNotesLeaveTheCalmResult`.

**Preis, bitte bewusst entscheiden:** Von den 104 gewöhnlichen Notizen (`lauf4Harmlos`) sind jetzt **9 grün und 95 neutral mit dem Satz**, von den 80 aus `lauf3Blind5` 15 grün. Kein Alarm, keine zusätzliche Seite. Das folgt aus der Vorgabe: Die App versteht frei formulierte Sätze meist nicht.

## `testNoDangerousNoteStaysQuiet`
Seite ungelesen verneint, Nachfragen verneint, KI ohne Befund: Jede Notiz aus 17 Notfall-Listen muss mindestens „heute“ ergeben oder genau den Satz mit Knopf. Die vom Bauer gesetzten Buchstaben zählen nicht mehr.

## Zeilen der Seite
| Punkt | Jetzt |
|---|---|
| Gift | gefressen, eingeatmet oder im Fell; Hund: Trauben, falsches Flohmittel; Katze: Lilien, Flohmittel für Hunde; Vogel: Teflon-Dämpfe, Rauch |
| Kaninchen, Kleintier | „Frisst weniger oder nichts, oder setzt wenig, kleinen oder keinen Kot ab“ |
| Geburt, Vorfall | eine Zeile: stockende Geburt, grüner oder eitriger Ausfluss, etwas hängt heraus (Vogel und Reptil eigene Fassung) |
| Plötzlich blind | in der Zeile Auge |
| Umgeräumt | Sabbern in die Frage „Unfall, verschluckt“, Ausfluss aus der Zeile Blut |
| Tierartgerecht | Vogel: Schnabel, Flügel, „kein Ei“ statt Urin und Zahnfleisch; Kaninchen: Durchfall statt Erbrechen, kein Würgen |

Zeilen beim Hund **112 statt 129 Wörter**, andere Sprachen 116 bis 127 (vorher 118 bis 141); mit Kopf und Knopf 135 statt 157. Vier Tests, darunter Länge je Sprache und Tier.

## Alt gegen neu (Fund 40)
- 1505 Notizen aus den Listen, 600 zufällige Paare und 21 Extremfälle, je 30 Kombinationen: 63.780 Vergleiche. 62.740 gleich, 1.040 strenger, **0 milder**.
- Gezielt 23 Sätze zu Pilz und Bier, 1.320 Vergleiche: 37 milder, alle gewollt („Ist das ein Pilz?“, „Pilz am Ohr“, „ausprobieren“ fragen nicht mehr nach Gift). „Kaut auf einem Pilz“, „Pilz ausgespuckt“, „Pilze im Garten“ fragen weiter; ein erster Entwurf war dort zu mild und ist korrigiert.
- Auf der Seite selbst fallen weg: beim Vogel Urin, Zahnfleisch und Sabbern, bei Kaninchen und Kleintier Erbrechen und Würgen. Die Prüfung der Notiz kennt sie weiter.

## Kleine
Bier nur am Wortanfang, Weizenbier und ähnliche ergänzt; „hat Pilz gefressen“ bleibt Alarm. Italienisch und Französisch nennen den Hitzschlag zuerst, Niederländisch „Is niets van toepassing“. „Säuft den Napf dreimal am Tag leer“ und „hängt am Wassernapf“ heißen jetzt „in den nächsten Tagen“.

## Entscheidungen
- Tests aus Lauf 2 bis 4 an die neue Vorgabe angepasst: Unverstandene Notiz erwartet jetzt `noted` statt „beobachten“; `testOrdinaryNotesEndCalmly` prüft „keine höhere Stufe als `noted`“ statt „grün“. Das ist an dieser Stelle weniger streng als vorher und folgt aus R1.
- Vergleich mit dem letzten Foto: `noted` zählt wie „beobachten“, sonst stünde dort „dringender“, nur weil eine Notiz da ist.

## Offen
- Erste Übersetzung der Oberfläche, Bild der Seite bei großer Schrift, Gerät.
- Ohne Quelle: Teflon-Dämpfe und Rauch, Vorfall, nasser Po, kein Ei. Für kleine Köttel nur Pet Circle. Alles nur Suchauszüge, tierärztliche Durchsicht steht aus (APP.md).
- Neue Texte in sieben Sprachen nicht von Muttersprachlern gelesen.
- Die Tests nutzen die neue Stufe und lassen sich am alten Stand nicht übersetzen; dass der alte Stand scheitert, zeigt der Vergleich, kein eigener Testlauf.
