# Urteil GainPlate, Runde 1 (Claude statt Astra)

Stand 29.11.2026, 18:20 UTC. Geurteilt hat Claude Fable 5.2 nach demselben Muster wie Astra (Abschnitte A bis G in `qa/gegenlesen.py`).
Anlass: Entscheidung des Inhabers vom 29.11. 17:49 UTC, „Mach weiter ohne Astra“ (OpenAI-Guthaben leer). Kosten: keine.

**Vorbehalt (vom Prüfer-Strang):** Ein Urteil desselben Modells, das die App mitgebaut hat, ist kein zweites unabhängiges Paar Augen. Vor einer
Freigabe braucht GainPlate ein Urteil eines anderen Modells. Das kostet Geld und ist Sache des Inhabers.

Grundlage: Sammelzweig `c493024f` (App aus rszyxa `a7428c35`), `Apps/GainPlate/SOLL.md` mit Gegenprüfung (85,5), `APP.md`,
`docs/branche/funktionen/GainPlate.md`, Hinweise in `eingabe/gainplate/`, neun Bildschirmfotos aus `docs/screenshots/`, Texte in
`Localizable.strings`. Die Treffgenauigkeit der Auswertung ist nach Vorgabe des Inhabers getrennt ausgewiesen (Testmodell).

## A. Urteil in drei Sätzen

Ein Nutzer von BULKR würde wechseln, ein Nutzer von MacroFactor oder Yazio noch nicht: Tagebuch, Wochen-Abgleich und ehrliche Spannen sind
auf Augenhöhe oder besser, aber Lebensmittel-Suche und Strichcode sind unbewiesen und der Wochenplan ist dünn. Funktionen: fast. Bedienung:
ja, knapp. Aussehen: fast, die zwei Hauptbildschirme (Heute, Fortschritt) sind die hochwertigsten im ganzen Bestand. GainPlate ist von den
drei ersten Apps die, die dem Ziel am nächsten ist.

## B. Noten je Vorgabe

1. Ergebnis nicht schlechter als ein KI-Chat: **3** (Testmodell, getrennt zu lesen). 15 von 20 bekannten Tellern in der Spanne, aber die
   Spannen sind breit (560–940 kcal) und die Stufe ist fast immer „mittel“. Ein Chat nennt eine Zahl, die genauer wirkt, aber nicht ist. Die
   Fett-Frage und der Portions-Regler sind besser als jeder Chat.
2. Schneller und einfacher, Drumherum: **2.** 3 Tipper bis ins Tagebuch, „Oft gegessen“ mit 1 Tipper, Eintragen ohne Foto, Tagebuch, Ziel,
   Verlauf, Wochen-Abgleich, Körpermaße, Export. Nicht am Gerät gestoppt.
3. Beste Vorlage: **2–3.** 87 % Abdeckung. Vom Besten der Vorlagen ist der Wochen-Abgleich (MacroFactor) da. Es fehlen Widget, Apple Health,
   und der Wochenplan erreicht Yazio nicht.
4. Schmal, aber Spitzenklasse: **2–3.** „Zunehmen“ ist klar besetzt. Für Spitzenklasse fehlt Eiweiß als zweite Hauptzahl im Ergebnis.
5. Aussehen: **2.** Ruhig, eigener Orange-Akzent, gute Zahlen-Typografie. Abzüge im Ergebnis (zwei feste Knöpfe), im Blatt „Schnell
   eintragen“ (durchscheinend) und im Wochenplan (wirkt wie eine Liste aus den Einstellungen).
6. Hauptvorteil führt vom ersten Bildschirm: **1–2.** „Noch etwa 1.340 kcal bis zum Ziel“ mit dem Knopf darunter ist genau richtig.

## C. Bildschirm für Bildschirm

- `GainPlate-2-plan.jpg`: gut. „Rechnung, keine Zusage“ ist ehrlich. „74,0 kg“ und „0,30 kg“ täuschen Genauigkeit vor. Vorschlag: „74 kg“
  und „etwa 0,3 kg“.
- `GainPlate-3-start.jpg`: stark. Mängel: Die Zahl 1.340 steht zweimal (Karte oben und Ring). Vorschlag: Im Ring die gegessene Menge zeigen
  („≈1.620 von 2.960“), oben das, was fehlt. Der Erklärtext unter „Oft gegessen“ (zwei Zeilen grau) gehört hinter ein Info-Zeichen. Die
  Kachel bricht „Erdnuss butter“ falsch um.
- `GainPlate-4-ergebnis.jpg`: Eiweiß fehlt im sichtbaren Teil. Für eine Zunehm-App ist Eiweiß die zweite Hauptzahl und muss neben den
  Kalorien stehen. Es fehlt auch die Zahl, die ins Tagebuch gezählt wird (im Tagebuch steht „gezählt 720“, hier nicht). Der Balken mit Punkt
  sieht aus wie ein Regler, lässt sich aber vermutlich nicht ziehen: entweder ziehbar machen (das wäre der Portions-Regler an der richtigen
  Stelle) oder ohne Punkt zeichnen. Zwei feste Knöpfe unten verdecken ein Drittel. Vorschlag: nur „Zum Tagebuch hinzufügen“ fest, „Teilen“
  als Zeichen oben rechts. Die Fett-Frage ist ausgezeichnet.
- `GainPlate-4-verlauf.jpg`: gut, Herkunft je Zeile ist klar. Verwirrend: „1.340 kcal unter Ziel“ und darunter „lag der Tag zwischen 1.340
  und 1.900 kcal“. Zweimal 1.340 mit zwei Bedeutungen. Vorschlag: „Gegessen: etwa 1.340 bis 1.900 kcal. Bis zum Ziel fehlen noch 1.060 bis
  1.620.“ Bitte nachrechnen, ob Summe und Spanne zusammenpassen (≈1.620 gezählt, Spanne 1.340–1.900 stimmt).
- `GainPlate-3d-mahlzeiten.jpg`: gut, mit Essensbildern lebendig.
- `GainPlate-3e-wochenplan.jpg`: schwächster Bildschirm. Keine Kalorien und kein Eiweiß je Gericht, keine Bilder, kein Rezept, und „Portionen
  heute ×0,9“ steht in Warnfarbe und klingt nach Technik. Vorschlag: je Gericht eine Zeile „820 kcal · 38 g Eiweiß“, Tipp aufs Gericht zeigt
  Zutaten mit Mengen, der Faktor wird zu „Portionen etwas kleiner, damit der Tag passt“ in Grau. Gericht tauschen mit einem Tipper.
- `GainPlate-5-fortschritt.jpg`: bester Bildschirm. Wochen-Abgleich mit „Übernehmen“ ist Spitzenklasse. „Faustwert: 1 kg“ ist abgeschnitten.
- `GainPlate-3c-ohne-foto.jpg`: Das Blatt ist durchscheinend, der Start schlägt durch und macht es unruhig. Vorschlag: deckender Hintergrund.
  Der Datenschutz-Absatz hat vier Zeilen vor dem Knopf. Vorschlag: ein Satz plus „Genauer“.
- `GainPlate-bezahlseite-groesste-schrift.jpg`: lesbar, der Kauf ist erreichbar. In Ordnung für diese Schriftgröße.

## D. Vergleich mit den Vorlage-Apps

Fehlt oder schwächer: Lebensmittel-Suche und Strichcode am Gerät unbewiesen (bei Yazio und MacroFactor Kernfunktion). Widget und Apple
Health. Wochenplan ohne Werte, Rezepte und Tausch. Erinnerungen sind im Profil, aber nicht im Ablauf angeboten (BULKR fragt nach der ersten
Mahlzeit). Unnötig übernommen: nichts. Besser als die Vorlagen: Spanne statt Scheinzahl durch alle Ansichten, Fett-Frage, Herkunft je
Zeile, „wahrscheinlich erreicht“, alles nur auf dem iPhone, kein Konto.

## E. Die zehn wichtigsten Änderungen

1. **Eiweiß ins Ergebnis nach oben**: direkt unter den Kalorien „Eiweiß 38–52 g“ in gleicher Bauart, dazu eine Zeile „Gezählt werden
   720 kcal und 45 g Eiweiß“.
2. **Balken im Ergebnis** wird zum Portions-Regler (halbe bis doppelte Portion, Zahlen ändern sich mit) oder verliert den Punkt.
3. **Wochenplan aufwerten**: Werte je Gericht, Zutaten mit Mengen auf Tipp, „anderes Gericht“ mit einem Tipper, Faktor-Zeile in ruhigem Grau
   und in Alltagssprache.
4. **Doppelte Zahl auf Heute auflösen**: Ring zeigt gegessen von Ziel, Karte oben zeigt, was fehlt.
5. **Tagebuch-Fuß** in zwei klaren Sätzen ohne doppelte 1.340.
6. **Ein fester Knopf im Ergebnis**, Teilen nach oben rechts.
7. **Erinnerung im Ablauf anbieten**: nach der ersten gespeicherten Mahlzeit einmal fragen („Soll ich dich an Mittag und Abend erinnern?“),
   mit Ja und Nein, nie wieder ungefragt.
8. **Blatt „Schnell eintragen“** deckend, Datenschutz-Satz kürzen, Suche und Strichcode als erste und größte Aktion.
9. **Widget „Noch x kcal bis zum Ziel“** und Gewicht aus Apple Health lesen (nur lesen, bleibt auf dem iPhone). Beides sind bei den Vorlagen
   Gründe zu bleiben.
10. **Kleinigkeiten**: „74 kg“ statt „74,0 kg“, falscher Umbruch „Erdnuss butter“, abgeschnittene Quelle im Wochen-Abgleich, Erklärtext unter
    „Oft gegessen“ hinter ein Info-Zeichen.

## F. Nur am echten Gerät zu beurteilen

Strichcode-Kamera und Suche (Tempo, Treffer für deutsche Produkte). Tipper und Sekunden vom Start bis ins Tagebuch. Ob die Kamera im Dämmerlicht
einer Küche brauchbare Fotos liefert. Mitteilungen. Lesbarkeit bei größter Schrift auf kleinem Display. Die Beispielwerte der Begrüßung gegen
einen echten Lauf (braucht einen KI-Aufruf).

## G. Wo ich dem Prüfer widerspreche

1. Der Prüfer hat das fehlende Eiweiß im Ergebnis nicht bemängelt. Für mich ist das der wichtigste Mangel am wichtigsten Bildschirm.
2. Den Wochenplan zählt der Prüfer als gebaute Zeile der Vorlagen-Abdeckung. In dieser Tiefe würde ich ihn nur halb zählen (Nr. 27a Tiefe).
3. 85,5 Punkte halte ich für angemessen. GainPlate ist näher am Ziel als Wiederwert und Rotstift, vor allem weil hier keine Übergabe an eine
   fremde App bewiesen werden muss.

Für den Inhaber bleibt unverändert: Rechtsfrage 18+ und Gesundheitsangaben, und vor dem Einreichen die Modellwahl mit Zahlen.
