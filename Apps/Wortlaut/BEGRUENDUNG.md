# Fonotinta: Begründung je Bildschirm und Alternativen

Stand 17.12.2026 · App-Ordner `Apps/Wortlaut` (Arbeitsname „Wortlaut“, sichtbarer Name **Fonotinta**).
Auftrag: `koordination/ENTSCHEIDUNGSWEG.md` Punkte 8 bis 11 (Zweig `cznay1`).

**Worum es hier geht:** Sie sehen hier für jede Stelle der App, wofür ich (Claude) mich entschieden habe, warum, und welche
anderen Möglichkeiten es gibt. Alle Alternativen liegen schon als Bild bereit. Wenn Sie etwas anders haben möchten,
reicht ein Satz wie „Bei der Suche lieber Variante 5“. Dann wird umgebaut.

**Wie die Entscheidungen zustande kamen:**
- **Vorbild (Marktführer):** Otter. Grundlage ist `LEITBILD.md`. Otter hat unter den Apps, die ein Gespräch vor Ort aufnehmen
  und abschreiben, die meisten Bewertungen. Abgleich mit Whisper Notes und Apple Sprachmemos, weil beide ebenfalls nur auf
  dem iPhone arbeiten.
- **Blindprüfungen:** Für jeden Bildschirm gab es fünf Entwürfe. Variante 1 ist immer eine Nachzeichnung von Otter und
  wurde nie gewählt. Die Entwürfe wurden mehrfach „blind“ bewertet, also nur nach Bildern und ohne Vorwissen: von
  Claude-Prüfern (`entwuerfe/bewertung*.md`, `entwuerfe/abstimmung.md`) und vom zweiten KI-Modell „Astra“
  (`docs/qualitaet/gegenlesen/frage-design-wortlaut-1.md` und `-3.md` auf `cznay1`). Am Ende waren sich beide bei allen
  sieben Bildschirmen einig (`entwuerfe/abstimmung.md`, Abschnitt „Astra Runde 3“).
- **Wichtig zu den Belegen:** Videos von Otter konnten nicht ausgewertet werden, weil YouTube eine Anmeldung verlangte
  (`LEITBILD.md`, „Einschränkung der Recherche“). Die Begründungen stützen sich deshalb auf Store-Texte, Hilfeseiten,
  Bewertungen Dritter und die Blindprüfungen. Belege über Videos gibt es nicht.
- **Bilder:** Die Fotos der fertigen App stammen aus dem App-Store-Lauf (`docs/screenshots/Wortlaut-store-de-*.jpg`). Für
  Ordner und Bezahlseite stammen die App-Fotos aus `docs/screenshots/Wortlaut-5-ordner.jpg` und `-8-bezahlseite.jpg`.

---

## Teil A: Die ganze App

### A1 Name: Fonotinta

**Entscheidung:** Fonotinta. Innen heißen Ordner und Zweige weiter „Wortlaut“.

**Warum:**
- „Wortlaut“ ist ein deutsches Wort. In Französisch, Spanisch, Italienisch, Portugiesisch und Polnisch ist es schwer
  auszusprechen und ohne Bedeutung (`marke/namen-claude.md`).
- „Fonotinta“ heißt „Ton“ + „Tinte“: Was gesagt wird, wird zu Schrift. Vier gleichmäßige Silben, in allen acht Sprachen lesbar.
- Astra hat den Namen unabhängig auf Platz 1 gesetzt (18 von 20 Punkten), Claude hat sich angeschlossen (`marke/namen-runde1.md`).
- Websuche am 15.12. und 17.12.: keine App, keine Marke und keine Firma mit diesem Namen gefunden (`marke/namen-claude.md`, unten).

**Annahme:** Die amtliche Markenprüfung (Europa, Deutschland, USA) und die Internet-Adresse fehlen noch. Das muss vor dem
Einreichen geschehen. Falls dabei ein Treffer auftaucht, geht es zurück zum Ersatznamen.

**Alternativen:**

| Name | Stand | Wann besser |
| --- | --- | --- |
| Silabro | Astra Platz 2, keine App gefunden | Wenn Fonotinta bei der Markenprüfung scheitert. Das ist der vereinbarte Ersatz. |
| Ipsis („ipsis verbis“ = mit genau diesen Worten) | früherer Claude-Favorit | Wenn eine sehr kurze, lateinische Marke gewünscht ist. Risiko: Nähe zur Firma „Ipsos“ und eine gleichnamige Lern-App (`marke/namen-pruefung.md`). |
| Wortlaut | Arbeitsname | Nur wenn die App ausschließlich auf Deutsch verkauft würde. |
| Verba, Verbatim, Dicto, Parlo | verworfen | Nie. Es gibt schon Apps mit diesen Namen, „Verba: AI Meeting Notes“ ist sogar fast dieselbe App (`marke/namen-pruefung.md`). |

**Vorbereitet:** Der Name steht an einer einzigen Stelle (`Sources/Recipe.swift`, `displayName`) und in den Texten der acht Sprachen.
Ein Wechsel ist eine kleine Änderung.

### A2 Logo: Tintentropfen C2

<img src="marke/logo/fonotinta-C2-hell.png" width="140" alt="Logo C2 hell"> <img src="marke/logo/fonotinta-C2-dunkel.png" width="140" alt="Logo C2 dunkel">

**Entscheidung:** Ein Tropfen in Kopiertinte. Durch ihn läuft ein einzelner Wellenzug, der rechts in eine gerade
Schriftzeile übergeht. Ton wird zu Schrift.

**Warum:**
- Astra hat die Entwürfe A bis D blind bewertet. C „Tintentropfen“ kam mit 22 von 25 Punkten auf Platz 1. Das war auch
  Claudes Favorit (`frage-logo-wortlaut-1.md` auf `cznay1`, `entwuerfe/abstimmung.md`).
- Astras zwei Verbesserungen sind eingebaut: nur noch ein Wellenzug statt mehrerer, und im Dunkelmodus eine hellere
  Tinte (#B54BC4). Das ist die Fassung „C2“.
- Bewusst nicht verwendet: Mikrofon, Tonwelle aus Balken wie bei Sprachmemos, Tier wie bei Otter und Blau.

**Alternativen** (alle auf einem Blatt: `marke/logo/fonotinta-entwuerfe.png`):

<img src="marke/logo/fonotinta-entwuerfe.png" width="420" alt="Logo-Entwürfe A bis D">

| Entwurf | Idee | Astra-Punkte | Wann besser |
| --- | --- | --- | --- |
| A „Welle wird Satz mit Punkt“ | Welle wird zur Zeile und endet mit einem Punkt | 18 | Wenn das Symbol sehr schlicht und waagerecht sein soll, etwa neben einem Schriftzug. |
| B „F aus Zeitspalte“ | Der senkrechte Strich der Zeitspalte bildet mit zwei Zeilen ein F | 18 | Wenn der Anfangsbuchstabe des Namens im Symbol stehen soll. |
| D „Zwei Stimmen, eine Zeile“ | Zwei Punkte (zwei Sprecher) laufen in Zeilen | 15 | Kaum: wirkt wie eine gewöhnliche Liste und ist am wenigsten eigenständig. |
| Astras eigene E „Sprechfeder“, G „Zitatzug“ | Sprechblase mit Schreibfeder, Zitatzeichen | Platz 3 und 2 bei Astra | Wenn die Sprechblase wichtiger sein soll als die Tinte. Risiko: wird leicht für eine Chat-App gehalten. |

So sehen A bis D auf einem iPhone-Startbildschirm aus: `marke/logo/fonotinta-start-A.png` bis `-D.png`.

**Vorbereitet:** Alle Entwürfe liegen als Bilddateien hell und dunkel in `marke/logo/`. Das Skript `marke/logo/icon.js`
erzeugt daraus das App-Symbol. Ein Wechsel dauert Minuten.

### A3 Grundstil und Farbe: „Hellzeile“ mit Kopiertinte, Schrift Gantari

<img src="entwuerfe/bilder-v10/stil-hell.jpg" width="200" alt="Grundstil Hellzeile v10">

**Entscheidung:** Fast weißer Grund (#FAFAFB), weiße Flächen mit feiner Linie statt Schatten, fast schwarze Schrift, eine
einzige Akzentfarbe **„Kopiertinte“ #8C1C9A** (Purpur) für Aufnehmen, Hauptknöpfe und die Zeitspalte. Löschen ist immer
rot, nie lila. Eigene Schrift **Gantari** (frei nutzbar, wird mit der App ausgeliefert).

Eigene Erkennungszeichen, die auf mehreren Bildschirmen wiederkehren:
1. die feine lila **Zeitspalte** mit Uhrzeiten links neben jedem Text,
2. die **Sprecherspur**: ein dünner Streifen je Gespräch, der zeigt, wer wann gesprochen hat,
3. das **Zeilen-Zeichen** (Strich + Punkt) im Aufnahmeknopf und in der Menüleiste,
4. die Datenkarte „Nirgendwohin. 0 Byte“ beziehungsweise „Übertragen: nichts“.

**Warum:**
- Ihr Projektstandard vom 14.12. (`koordination/DESIGN_STANDARD.md`): hell wie Cal AI, keine Grün- oder Erdtöne als Grund,
  keine Serifen, keine Stempel, eine frische Akzentfarbe.
- Orange wäre die erste Wahl gewesen (auch Astra fand es passend), ist aber im Stilregister schon an Estimaro vergeben.
  Zwei Apps mit gleicher Farbe sind verboten (`entwuerfe/abstimmung.md`, Fassung v9).
- Lila passt zum Namen: Kopiertinte war früher genau dieser Purpurton. #8C1C9A ist bewusst weg vom üblichen
  „KI-Violett“ (Fassung v10). Weiße Schrift darauf ist gut lesbar.
- Ehrlich: Auch nach drei Runden nannten Claude-Prüfer jede Akzentfarbe „Standard“, egal ob Orange oder Violett. Die eigenen
  Zeichen (Zeitspalte, Sprecherspur, Datenkarte) wurden aber jedes Mal als eigenständig gelobt. Ähnlich wie Otter sah der
  Stil in keiner Runde aus (`entwuerfe/abstimmung.md`, v8 bis v10).

**Alternativen** (die gleiche Startseite in sieben Grundstilen, `entwuerfe/bilder-v10/stil-*.jpg`):

<img src="entwuerfe/bilder-v10/stil-spur.jpg" width="150" alt="Sprecherspur"> <img src="entwuerfe/bilder-v10/stil-steno.jpg" width="150" alt="Stenoblock"> <img src="entwuerfe/bilder-v10/stil-band.jpg" width="150" alt="Tonband"> <img src="entwuerfe/bilder-v10/stil-film.jpg" width="150" alt="Untertitel"> <img src="entwuerfe/bilder-v10/stil-plenar.jpg" width="150" alt="Plenarprotokoll"> <img src="entwuerfe/bilder-v10/stil-kass.jpg" width="150" alt="Kassette">

| Grundstil (Bild oben von links) | Kurz | Wann besser |
| --- | --- | --- |
| Sprecherspur | gebrochenes Weiß, Signalrot, farbige Sprecherbalken | Wenn mehr Farbe und Wiedererkennung im Vordergrund stehen sollen. Blindprüfung: „knapp KI-Standard“ (`bewertung-runde2.md`). |
| Stenoblock (beruhigt) | Salbeigrün wie Stenoblock-Papier, blaue Ränder | Bestand als einziger die Prüfung „wirkt wie von einer Design-Agentur“, bei Claude und Astra. Er ist nur wegen Ihres Standards (kein Grün als Grund) raus. Bild der beruhigten Fassung: `entwuerfe/bilder-v6/stil-steno.jpg`. |
| Tonband | Aluminium-Grau, Bernstein, Breitschrift | Für Technik-Fans und Leute aus Radio und Studio. |
| Untertitel | schwarz mit gelber Schrift | Wenn die App vor allem nachts oder im Dunkeln genutzt wird. Im Sonnenlicht schlechter. |
| Plenarprotokoll | Zeitungsschrift mit Serifen auf Weiß | Für Juristen und Behörden. Blindprüfung: „Zeitungs-Klischee“ (`bewertung-runde2.md`). |
| Kassette | Filzstift-Schrift, Pink | Für junges Publikum (Schule, Studium). Wirkt verspielt, nicht für den Arzttermin. |

Farb-Alternativen innerhalb von Hellzeile:

<img src="entwuerfe/bilder-v7/stil-hell.jpg" width="150" alt="Hellzeile Orange"> <img src="entwuerfe/bilder-v9/stil-hell.jpg" width="150" alt="Hellzeile Tintenlila v9"> <img src="entwuerfe/bilder/Gesamt-B1.jpg" width="150" alt="Tinte und Papier">

- **Aufnahme-Orange #FF6B1A** (v7/v8, Bild links): wäre besser, wenn Estimaro die Farbe abgibt. Astra hat Orange bevorzugt.
- **Tintenlila #8A2BD1** (v9, Mitte): etwas heller und blauer. Wäre besser, wenn Ihnen der Purpur zu rötlich ist. Prüfer nannten es aber „häufigste KI-Farbe“.
- **„Tinte & Papier“** (erste Fassung, rechts): warmes Papier mit Ziegelrot und Serifen. Wäre besser für ein Notizbuch-Gefühl, verstößt aber gegen Ihren Standard.
- **„Graphit“** (14.12., Hellgrau mit Korallenrot, nur in `entwuerfe/auswahl-v2.html` beschrieben, kein eigenes Bild): sachlich wie ein Diktiergerät, aber ohne eigenes Erkennungszeichen.

**Vorbereitet:** Alle Farben stehen an einer Stelle (`Sources/Recipe.swift`, Abschnitt `Palette`, je ein Wert hell und
dunkel). Eine andere Akzentfarbe ist eine Änderung von zwei Zahlen. Alle sieben Grundstile lassen sich mit den
Entwurfs-Skripten neu zeichnen (`entwuerfe/quellen/v3/themes.js`, `build.js`, `render.js`). Die Auswahlseite ist `entwuerfe/auswahl.html`.

### A4 Bezahlmodell: „Fonotinta Plus“ im Abo, großzügig gratis

**Entscheidung (Empfehlung von Claude, Preis ist eine Annahme):**
- **Gratis für immer:** 3 neue Gespräche je Woche, **ohne Längengrenze**; Lesen, Suche, Teilen als Text und Ton.
- **Plus:** unbegrenzt Gespräche, Teilen als PDF und Untertitel, Zusammenfassung (nur wenn das iPhone sie selbst kann), mehr Ordner.
- **Preis:** 4,99 € im Monat oder 29,99 € im Jahr, 7 Tage gratis testen, Erinnerung vor der ersten Abbuchung, **kein Wochenabo**.
- Die Bezahlseite erscheint von selbst nur einmal, und zwar **nach** der ersten fertigen Abschrift (`APP.md`).

**Warum:**
- Otter verlangt in Deutschland 19,99 € im Monat oder 99,99 € im Jahr. Gratis gibt es dort nur wenige Minuten und höchstens
  30 Minuten je Gespräch (`LEITBILD.md`, Abschnitt 1).
- Die häufigsten Ärgernisse bei Otter sind die 30-Minuten-Grenze, wenige Gratis-Minuten und die Abbuchung nach der
  Probezeit ohne Erinnerung (`LEITBILD.md`, „Ärgernisse der Nutzer“). Fonotinta macht genau das anders.
- Fonotinta braucht keine Server. Es entstehen also keine laufenden Kosten je Minute. Deshalb kann der Preis deutlich unter
  Otter liegen und gratis trotzdem großzügig sein.
- Die Messlatte verlangt eine ehrliche Bezahlseite: erst ein vollständiges Ergebnis, dann das Angebot, kein Wochenabo
  (`SOLL.md`, Abschnitt „Bezahlseite“; `Sources/Recipe.swift`, Hinweis „Messlatte Nr. 23“).

**Annahmen:**
- Der Preis 4,99 € / 29,99 € ist meine Empfehlung, kein geprüfter Wert. Die Entwürfe zeigen noch Beispielpreise
  (39,99 € im Jahr, 5,99 € im Monat). Der echte Preis wird nicht in der App, sondern beim Anlegen der Abos bei Apple
  festgelegt. Das gehört zu den Schritten, die bei Ihnen bleiben.
- Ob 3 Gespräche je Woche die richtige Grenze sind, lässt sich erst mit echten Nutzern messen.

**Alternativen:**

| Modell | Wann besser |
| --- | --- |
| **Einmalkauf** (wie Just Press Record; Whisper Notes kostet einmalig 7,99 $) | Wenn die App vor allem Menschen ansprechen soll, die Abos grundsätzlich ablehnen. Nachteil: keine laufenden Einnahmen für Pflege und neue iOS-Fassungen. |
| **Höhere Preise nahe an Otter** (rund 20 € im Monat) | Wenn die App sich an Firmen richtet, die die Kosten absetzen. Für Privatleute (Arzttermin, Elterngespräch) zu teuer, und ohne Server-Kosten schwer zu begründen. |
| **Dauerlizenz zusätzlich zum Abo** („Lifetime“) | Wenn sich zeigt, dass viele Besucher die Bezahlseite wegen des Abos schließen. Lässt sich später ergänzen. |
| **Nur Jahresabo** | Wenn der Monatspreis kaum gewählt wird. Weniger Auswahl, dafür eine einfachere Seite. |

**Vorbereitet:** Die Abo-Kennungen (`wortlaut.premium.yearly`, `wortlaut.premium.monthly`) und die 7 Probetage stehen in
`Sources/Recipe.swift`. Die Gratis-Grenze steht an einer Stelle (`Allowance.freePerWeek`).

### A5 Datenweg: Alles bleibt auf dem iPhone

**Entscheidung:** Ton und Text verlassen das iPhone nie. Die Abschrift macht Apples eigene Spracherkennung,
ausdrücklich nur auf dem Gerät. Die Zusammenfassung macht nur Apples Modell auf dem iPhone (ab iOS 26 mit Apple Intelligence).
Wo das nicht geht, zeigt die App ehrlich „Wichtige Sätze“ aus Ihren eigenen Markierungen. Kein Konto, kein Server, kein
Vermittlungsdienst. Im Datenblatt der App steht: „Übertragen: nichts“.

**Warum:**
- Das ist der eigene Nutzen gegenüber Otter (Apple-Regel 4.3). Gerade bei vertraulichen Gesprächen (Arzt, Behörde, Schule)
  ist „nichts in der Cloud“ der Grund zu wechseln (`SOLL.md`, „Für wen“).
- Gegen Otter läuft eine Sammelklage wegen Aufnahmen ohne Einwilligung (laut `LEITBILD.md` nicht entschieden; Quellen eweek.com, mofo.com).
  Datenschutz gehört zu den fünf häufigsten Beschwerden.
- Ohne Internet schreibt Otter nichts ab. Fonotinta funktioniert auch im Flugmodus.
- Sprecher werden von Hand zugeordnet („Wer?“ am Absatz). Apple bietet auf dem Gerät keine Stimmen-Trennung, und die App
  behauptet nichts, was sie nicht kann.

**Annahmen:** Ist eine Sprache auf dem iPhone nicht verfügbar, gibt es einen ehrlichen Hinweis, aber keinen Ausweg über
das Internet. Aufnahmen werden nicht aus Ihrer iPhone-Sicherung ausgenommen. Die Sicherung gehört Ihnen, Fonotinta selbst
überträgt nichts (`koordination/entscheidungen/wortlaut.md`).

**Alternativen:**

| Weg | Wann besser |
| --- | --- |
| **Abschrift über einen Internet-Dienst** (wie Otter) | Bessere automatische Sprecher-Erkennung und mehr Sprachen. **Verworfen**, weil genau das den Vorteil der App zerstören würde und ein Datenblatt mit Übertragung nötig wäre. |
| **Eigenes Erkennungsmodell in der App** (wie Whisper Notes) | Wenn Apples Erkennung bei langen Gesprächen zu schwach ist. Nachteil: App wird mehrere hundert MB groß. Mit Apples neuer Erkennung ab iOS 26 (`SpeechAnalyzer`, in `APP.md` als nächster Schritt notiert) vermutlich nicht nötig. |

**Vorbereitet:** Es gibt bewusst keine Verbindung nach außen und kein Vermittlungs-Rezept. Ein Wechsel zum Internet-Dienst
wäre ein echter Umbau, keine Kleinigkeit.

### A6 Menüleiste (gilt für alle Bildschirme)

**Entscheidung:** Fünf feste Ziele **Gespräche · Ordner · [Aufnehmen] · Suche · Ich**. Der erhöhte Mittelknopf mit dem
Zeilen-Zeichen startet die Aufnahme mit einem Tipp. Bei Otter liegen die Ordner versteckt in einem Seitenmenü. Genau das wurde
kritisiert („Ordner anlegen schlecht sichtbar“, `LEITBILD.md`). Bei Fonotinta haben sie einen eigenen Reiter.

---

## Teil B: Die Bildschirme

Lesehilfe: Die Variante mit der Nummer 1 ist bei jedem Bildschirm die Nachzeichnung von Otter. Die Nummern 2 bis 5 sind
eigene Entwürfe und bleiben in allen Entwurfsfassungen (v3 bis v10) gleich. Nur das Aussehen hat sich geändert.
Die Graustufen-Gegenprobe „sieht die App in Schwarz-Weiß klar anders aus als Otter?“ liegt je Bildschirm als
`entwuerfe/bilder-v10/grau-<Bildschirm>-otter.jpg` und `-platz1.jpg` bei. Sie wurde in allen sieben Fällen bestanden (`entwuerfe/bewertung.md`).

### B1 Start: Gespräche

<img src="../../docs/screenshots/Wortlaut-store-de-1-start.jpg" width="220" alt="Start in der App"> <img src="entwuerfe/bilder-v10/1-Start-v3.jpg" width="220" alt="Entwurf Start v3">

*Links: die fertige App. Rechts: der gewählte Entwurf, Variante 3 „Großes Aufnahmefeld oben“.*

**Nutzerziel:** Sofort aufnehmen können, ohne zu suchen, und die letzten Gespräche wiederfinden.

**Warum diese Lösung:**
- Oben ein einziges breites Feld „Aufnahme starten“ mit dem Satz zur Einwilligung, darunter die Gespräche nach Tagen an
  der Zeitspalte mit Uhrzeit, Dauer, Ordner und Sprecherspur. Aufnehmen braucht einen Tipp, wie bei Otter (`SOLL.md`, Messpunkte).
- Otter zeigt oben eine Werbekarte „Freunde einladen“ und Karten mit runden Avatar-Kreisen. Fonotinta zeigt stattdessen den
  Hinweis „Nur auf diesem iPhone“. Alle sechs sichtbaren Punkte sind anders als bei Otter (`entwuerfe/varianten.json`, `abstand_platz1`).
- **Blindprüfungen:** Astra Runde 1 Platz 1 mit 4,80; Claude-Zweitprüfer Platz 1 (`bewertung.md`); in der Stilrunde
  „Sprecherspur“ ebenfalls bester Start mit 87 von 100 (`bewertung-runde2.md`); Astra Runde 3: Start 8 von 10. Claude und Astra
  waren sich bei Start von Anfang an einig (`abstimmung.md`).

**Annahmen:** Die meisten Menschen öffnen die App, um aufzunehmen, nicht um zu stöbern. Die Liste reicht für das Wiederfinden der letzten Tage, ältere Gespräche findet man über die Suche.

**Alternativen:**

<img src="entwuerfe/bilder-v10/1-Start-v2.jpg" width="180" alt="Start v2"> <img src="entwuerfe/bilder-v10/1-Start-v5.jpg" width="180" alt="Start v5"> <img src="entwuerfe/bilder-v10/1-Start-v4.jpg" width="180" alt="Start v4">

- **Variante 2 „Liste mit Weiter mitschreiben“** (links): Oben „Weiter mitschreiben“ für ein angehaltenes Gespräch, darunter
  die Liste mit Zitat-Anfang. Besser für Menschen, die viele Gespräche pausieren und fortsetzen, etwa Vorlesungen. Claude-Erstprüfer hatte sie vorn (4,80).
- **Variante 5 „Ordner-Reiter oben“** (Mitte): Ordner als Reiter direkt über der Liste. Besser für Vielnutzer mit vielen Gesprächen, die nach Bereich filtern.
- **Variante 4 „Wochenstapel“** (rechts): Wochenübersicht mit Balken je Tag. Besser für Menschen, die sehen wollen, wie viel sie aufgenommen haben (etwa Studierende).

**Vorbereitet:** Alle vier Varianten als Bild in `entwuerfe/bilder-v10/` und als Zeichenquelle in `entwuerfe/quellen/v3/screens.js`.
In der App ist nur Variante 3 gebaut (`Sources/Views/ConversationsView.swift`). Ein Wechsel ist ein Umbau dieses einen Bildschirms, kein Schalter.

### B2 Aufnahme

<img src="../../docs/screenshots/Wortlaut-store-de-2-aufnahme.jpg" width="220" alt="Aufnahme in der App"> <img src="entwuerfe/bilder-v10/2-Aufnahme-v4.jpg" width="220" alt="Entwurf Aufnahme v4">

*Links: die fertige App. Rechts: der gewählte Entwurf, Variante 4 „Hosentasche“.*

**Nutzerziel:** Während des Gesprächs sicher sein, dass alles mitläuft, und mit einem Tipp beenden. Das iPhone liegt dabei meist auf dem Tisch.

**Warum diese Lösung:**
- Riesige Laufzeit, die letzten zwei Sätze groß an der Zeitspalte, darunter Markieren und Pause, ein breiter Stopp-Knopf
  in Kopiertinte und fest unten die Zeile „Alle Beteiligten einverstanden?“. Von weitem lesbar, Stopp nicht zu verfehlen.
- Otter hat keinen Hinweis auf die Einwilligung (`LEITBILD.md`). Fonotinta zeigt ihn dauerhaft, wegen § 201 StGB (vertraulich gesprochenes Wort).
- **Blindprüfungen:** Claude Runde 2: v4 vor v2 (4,45 zu 4,10). Claude-Test Hellzeile: v4 vor v2 (4,45 zu 3,40, „v2 ohne Stopp“).
  Astra Runde 3: v4 vor v2 (79 zu 59). Stilrunde „Sprecherspur“: v4 bester Aufnahme-Bildschirm (89 von 100). Astra hatte in Runde 1
  noch v2 vorn (4,35), hat sich in Runde 3 aber für v4 entschieden (`abstimmung.md`, `bewertung-runde2.md`).

**Abweichung vom Entwurf:** Der Entwurf zeigt „Wer spricht – bis jetzt“ als Sprecherspur. Die App kann Stimmen während der
Aufnahme nicht trennen. Deshalb zeigt sie ehrlich einen Lautstärke-Pegel und „n Stellen markiert“ (`UEBERGABE.md`, 16.12.).

**Annahmen:** Das Gespräch findet vor Ort statt, das iPhone liegt auf dem Tisch, und Sie schauen nur gelegentlich hin.

**Alternativen:**

<img src="entwuerfe/bilder-v10/2-Aufnahme-v2.jpg" width="180" alt="Aufnahme v2"> <img src="entwuerfe/bilder-v10/2-Aufnahme-v3.jpg" width="180" alt="Aufnahme v3"> <img src="entwuerfe/bilder-v10/2-Aufnahme-v5.jpg" width="180" alt="Aufnahme v5">

- **Variante 2 „Untertitel-Band“** (links): Die aktuelle Zeile sehr groß, ältere klein darüber. Besser, wenn man aktiv mitlesen will, etwa als Hörhilfe. Astras früherer Favorit.
- **Variante 3 „Randzeit mit Zeigerpegel“** (Mitte): Längere Live-Abschrift mit Zeigerpegel wie an einem Aufnahmegerät. Besser, wenn man während des Gesprächs viel Text sehen möchte.
- **Variante 5 „Zwei Spalten“** (rechts): Links ich, rechts das Gegenüber, Knöpfe am rechten Rand. Besser für Zwiegespräche wie Interviews. Funktioniert erst, wenn die App Stimmen trennen kann.

**Vorbereitet:** Bilder in `entwuerfe/bilder-v10/`, Quelle `entwuerfe/quellen/v3/screens.js`. Gebaut: `Sources/Views/RecordView.swift` (nur Variante 4).

### B3 Abschrift

<img src="../../docs/screenshots/Wortlaut-store-de-3-abschrift.jpg" width="220" alt="Abschrift in der App"> <img src="entwuerfe/bilder-v10/3-Abschrift-v2.jpg" width="220" alt="Entwurf Abschrift v2">

*Links: die fertige App. Rechts: der gewählte Entwurf, Variante 2 „Protokoll mit Randspalte“.*

**Nutzerziel:** Das Gespräch nachlesen, an jede Stelle springen, Sprechern Namen geben, Fehler korrigieren und teilen.

**Warum diese Lösung:**
- Der Abspieler ist ein schmales Band **oben** mit sichtbaren Markierungen. Darunter die Reiter „Abschrift · Zusammenfassung ·
  Markiert“, dann der Text an der Zeitspalte mit Uhrzeit und Sprecher. „Wer?“ steht direkt am Absatz, ein Tipp ordnet den Sprecher zu.
  Das gespielte Wort ist hell hinterlegt. „Teilen“ ist ein beschrifteter Knopf oben rechts.
- Gleiche Aufgaben wie bei Otter (Wort-Markierung, Tipp springt, Reiter getrennt), aber anderer Aufbau: Otter hat den Spieler unten und runde Avatar-Kreise.
- **Blindprüfungen:** Astra Runde 1 Platz 1 (4,20); Claude-Erstprüfer Platz 1 (4,60) und Claude-Zweitprüfer Platz 1 (3,85) (`bewertung.md`);
  Astra Runde 3: „stärkster Bildschirm“, 8,5 von 10 (`abstimmung.md`). Von Anfang an einig.

**Annahmen:** Die meisten wollen zuerst den Text, nicht die Zusammenfassung. Die Zusammenfassung gibt es nur, wenn das iPhone sie selbst erstellen kann.

**Alternativen:**

<img src="entwuerfe/bilder-v10/3-Abschrift-v3.jpg" width="180" alt="Abschrift v3"> <img src="entwuerfe/bilder-v10/3-Abschrift-v4.jpg" width="180" alt="Abschrift v4"> <img src="entwuerfe/bilder-v10/3-Abschrift-v5.jpg" width="180" alt="Abschrift v5">

- **Variante 3 „Zusammenfassung zuerst“** (links): Kernpunkte und Aufgaben mit Kästchen oben, Text darunter. Besser für Menschen, die nur das Ergebnis wollen (Kundentermine). Nur auf iPhones mit Apple Intelligence sinnvoll.
- **Variante 4 „Wortprotokoll“** (Mitte): Gesetzt wie ein Sitzungsprotokoll, „Name:“ vor dem Absatz, Pausen in Klammern. Besser für Behörden, Vereine und Gerichtsnähe.
- **Variante 5 „Bandzähler unten“** (rechts): Großes Bedienfeld unten wie am Tonbandgerät. Besser für Menschen, die viel hin- und herspulen (Interviews abtippen).

**Vorbereitet:** Bilder in `entwuerfe/bilder-v10/`, Quelle `entwuerfe/quellen/v3/screens.js`. Gebaut: `Sources/Views/TranscriptView.swift` (Variante 2).

### B4 Suche

<img src="../../docs/screenshots/Wortlaut-store-de-4-suche.jpg" width="220" alt="Suche in der App"> <img src="entwuerfe/bilder-v10/5-Suche-v2.jpg" width="220" alt="Entwurf Suche v2">

*Links: die fertige App. Rechts: der gewählte Entwurf, Variante 2 „Fundstellen mit Randzeit“.*

**Nutzerziel:** Einen Satz wiederfinden („Was hat die Ärztin zur Überweisung gesagt?“) und direkt an die Stelle springen.

**Warum diese Lösung:**
- Oben steht, wie viele Stellen in wie vielen Gesprächen gefunden wurden. Die Treffer sind nach Gespräch geordnet, jede
  Fundstelle hat ihre Zeit an der Zeitspalte und den Sprecher. Die ganze Zeile ist antippbar und springt in die Abschrift.
  Zwei Tipps bis zum Ziel, so wie es das Soll vorgibt (`SOLL.md`, Messpunkte: wiederfinden 2).
- Astras Verbesserungen sind eingebaut: ganze Zeile tippbar statt kleiner „Zur Stelle“-Links, größerer Treffertext (`UEBERGABE.md`, 15.12.).
- **Blindprüfungen:** Claude-Erst- und Zweitprüfer Platz 1 (4,60 und 3,95, `bewertung.md`); Stilrunde „Sprecherspur“ Platz 1 (85 von 100);
  Astra Runde 3: v2 vor v5 (83 zu 74). Nur ein Claude-Test sah v5 hauchdünn vorn (4,00 zu 3,95). Astra hatte in Runde 1 v5 vorn.
  **Diese Wahl war am knappsten**, entschieden wurde mit der Mehrheit der Runden für v2 (`abstimmung.md`).

**Annahmen:** Man sucht meist nach einem Wort oder einer Person und will die Stelle hören, nicht nur lesen.

**Alternativen:**

<img src="entwuerfe/bilder-v10/5-Suche-v5.jpg" width="180" alt="Suche v5"> <img src="entwuerfe/bilder-v10/5-Suche-v4.jpg" width="180" alt="Suche v4"> <img src="entwuerfe/bilder-v10/5-Suche-v3.jpg" width="180" alt="Suche v3">

- **Variante 5 „Satzliste“** (links): Nur die gefundenen Sätze, neuester zuerst, sehr dicht. Besser zum schnellen Überfliegen vieler Treffer. Knapp Zweiter.
- **Variante 4 „Vor dem Tippen“** (Mitte): Schlägt vorher zuletzt gesuchte Wörter, Personen und Ordner vor. Besser für Menschen, die ungern tippen. Lässt sich gut als Ergänzung zu v2 einbauen.
- **Variante 3 „Treffer auf dem Band“** (rechts): Jedes Gespräch als Band, Treffer als Striche. Besser bei langen Aufnahmen (Vorlesungen), um zu sehen, wo im Gespräch etwas vorkam.

**Vorbereitet:** Bilder in `entwuerfe/bilder-v10/`, Quelle `entwuerfe/quellen/v3/screens.js`. Gebaut: `Sources/Views/SearchView.swift` (Variante 2;
bis 15.12. war Variante 5 gebaut, der Umbau zurück wäre klein).

### B5 Ordner

<img src="../../docs/screenshots/Wortlaut-5-ordner.jpg" width="220" alt="App: Ordner"> <img src="entwuerfe/bilder-v10/4-Ordner-v4.jpg" width="220" alt="Entwurf Ordner v4">

*Links: die gebaute App (Foto 17.12.). Rechts: der gewählte Entwurf, Variante 4 „Etiketten-Liste“.*

**Nutzerziel:** Gespräche nach Lebensbereich sortieren (Gesundheit, Schule, Arbeit) und einen neuen Ordner leicht anlegen.

**Warum diese Lösung:**
- Eine kompakte Liste: je Ordner ein Symbol, Name, Anzahl der Gespräche und Gesamtdauer. „Bearbeiten“ oben rechts, „Neuer Ordner“
  gut sichtbar am Ende der Liste. Alles auf einen Blick ohne Blättern. Umbenennen und Löschen per Wischen oder langem Druck (`Sources/Views/FoldersView.swift`).
- Bei Otter liegen die Ordner in einem Seitenmenü mit kleinem Plus. Genau das wurde kritisiert (`LEITBILD.md`, ixd.prattsi.org 2024).
- **Blindprüfungen:** Astra Runde 1 Platz 1 (4,50); Claude Runde 2: v4 vor v3 (4,00 zu 3,20) (`abstimmung.md`). Astra Runde 3 gab
  Ordner nur 6 von 10, wegen der Kürzel „GE/ST“. Diese sind jetzt durch Symbole ersetzt.

**Annahmen:** Die meisten Menschen haben wenige Ordner (unter zehn). Gratis gibt es 2 eigene Ordner, mehr mit Plus (`Sources/Recipe.swift`). Der neueste
Entwurf (v10) hatte diese Grenze auf der Bezahlseite schon weggelassen. Ob sie bleibt, ist offen. Ich empfehle, sie zu behalten, bis sich zeigt, ob sie Leute verärgert.

**Alternativen:**

<img src="entwuerfe/bilder-v10/4-Ordner-v2.jpg" width="180" alt="Ordner v2"> <img src="entwuerfe/bilder-v10/4-Ordner-v5.jpg" width="180" alt="Ordner v5"> <img src="entwuerfe/bilder-v10/4-Ordner-v3.jpg" width="180" alt="Ordner v3">

- **Variante 2 „Karteikasten“** (links): Ordner als gestaffelte Karteikarten mit dem letzten Gespräch, „Neuer Ordner“ breit ganz oben. Besser, wenn die Ordner mehr Gesicht haben sollen. Claude-Erstprüfer hatte sie vorn (4,60), sie braucht aber viel Platz.
- **Variante 5 „Ordner mit Vorschau“** (Mitte): Zeigt je Ordner die zwei neuesten Gespräche, die man direkt öffnen kann. Besser für Menschen, die meist das letzte Gespräch eines Bereichs suchen.
- **Variante 3 „Bandlänge“** (rechts): Ein Balken je Ordner zeigt die aufgenommene Zeit. Besser, um zu sehen, wo am meisten liegt. Prüfer fanden die Bedeutung der Balken aber unklar.

**Vorbereitet:** Bilder in `entwuerfe/bilder-v10/`, Quelle `entwuerfe/quellen/v3/screens.js`. Gebaut: Variante 4.

### B6 Ich (Profil und Datenblatt)

<img src="../../docs/screenshots/Wortlaut-store-de-5-ich.jpg" width="220" alt="Ich in der App"> <img src="entwuerfe/bilder-v10/7-Ich-v2.jpg" width="220" alt="Entwurf Ich v2">

*Links: die fertige App. Rechts: der gewählte Entwurf, Variante 2 „Datenblatt des iPhones“.*

**Nutzerziel:** Sicher sein, dass nichts weitergegeben wird. Sprache und Teilen einstellen, Abo verwalten, notfalls alles löschen.

**Warum diese Lösung:**
- Ganz oben das **Datenblatt**: übertragen „nichts“, gespeichert Ton, Text, Ordner und Einstellungen, Ort „nur dieses iPhone“,
  Konto „keins“, darunter der Satz „Ton und Abschrift bleiben auf diesem iPhone.“ Dann Sprache der App, Sprache der Erkennung
  (getrennt, damit man ein englisches Gespräch abschreiben und die App auf Deutsch bedienen kann), Teilen, Hinweis vor jeder
  Aufnahme. „Alle Gespräche löschen“ steht abgesetzt in Rot und fragt nach.
- Otter zeigt hier Avatar, E-Mail, Tarif und einen Minutenbalken. Fonotinta hat kein Konto und keine Minuten. Das Datenblatt
  ist der sichtbare Beweis für das Versprechen der App.
- **Blindprüfungen:** Claude Runde 2: v2 vor v5 (4,25 zu 4,10); Claude-Test Hellzeile: v2 vor v5 (4,05 zu 3,95); Astra Runde 3:
  v2 vor v5 (73 zu 69). Astra hatte in Runde 1 noch v5 vorn (4,45). Astras Vorschläge aus Runde 3 sind eingebaut: Vertrauenssatz,
  abgesetztes Löschen mit Rückfrage (`abstimmung.md`, `UEBERGABE.md` 15.12.).

**Annahmen:** Wer eine App für vertrauliche Gespräche nutzt, schaut hier vor allem nach, ob Daten weggehen. Einstellungen werden selten geändert.

**Alternativen:**

<img src="entwuerfe/bilder-v10/7-Ich-v5.jpg" width="180" alt="Ich v5"> <img src="entwuerfe/bilder-v10/7-Ich-v4.jpg" width="180" alt="Ich v4"> <img src="entwuerfe/bilder-v10/7-Ich-v3.jpg" width="180" alt="Ich v3">

- **Variante 5 „Was möchten Sie ändern?“** (links): Große Fragen statt Einstellungsliste („Eine andere Sprache erkennen“). Besser für ältere oder unsichere Menschen, die Einstellungen sonst meiden. Knapp Zweiter.
- **Variante 4 „Speicher je Ordner“** (Mitte): Speicherbalken je Ordner und „Ton älter als 1 Jahr löschen, Text behalten“. Besser für Menschen mit vollem iPhone und vielen langen Aufnahmen.
- **Variante 3 „Gruppierte Einstellungen“** (rechts): Wie die iPhone-Einstellungen mit Schaltern. Am vertrautesten, aber ohne eigenes Gesicht und ohne Datenblatt oben.

**Vorbereitet:** Bilder in `entwuerfe/bilder-v10/`, Quelle `entwuerfe/quellen/v3/screens.js`. Gebaut: `Sources/Views/ProfileView.swift`
(Variante 2; eine eigene Seite, weil die gemeinsame Profilseite einen Abschnitt „Fotos und KI-Dienst“ zeigt, der hier nicht passt, `APP.md`).

### B7 Bezahlseite

<img src="../../docs/screenshots/Wortlaut-8-bezahlseite.jpg" width="220" alt="App: Bezahlseite"> <img src="entwuerfe/bilder-v10/6-Bezahl-v5.jpg" width="220" alt="Entwurf Bezahl v5"> <img src="entwuerfe/bilder-v10/6-Bezahl-v2.jpg" width="220" alt="Entwurf Bezahl v2">

*Links: die gebaute App (Foto 17.12., Beispielpreise 4,99 €/29,99 €; oben die Abos mit Preis und Abbuchungstag, darunter die Gegenüberstellung gratis/Plus). Mitte: der in den Blindprüfungen gewählte Entwurf, Variante 5 „Preis-Etiketten“. Rechts: Variante 2 „Gegenüberstellung“.*

**Nutzerziel:** Fair verstehen, was gratis bleibt, was Plus kostet und wann zum ersten Mal abgebucht wird. Dann frei entscheiden, auch für „Gratis weiter“.

**Warum diese Lösung:**
- Die Seite erscheint erst nach der ersten fertigen Abschrift. Man hat also schon ein vollständiges Ergebnis. Danach nur noch, wenn man an eine Grenze stößt.
- Gezeigt werden: was gratis bleibt („3 Gespräche je Woche, beliebig lang, Lesen und Suche“), was Plus dazugibt, Jahr und Monat,
  7 Tage gratis, Tag der Erinnerung und Tag der ersten Abbuchung, „Gratis weiter“ gut sichtbar. Kein Wochenabo.
- Otter: großer Knopf „Kostenlos testen“, Vorteile mit Häkchen, keine Erinnerung vor der Abbuchung. Genau das ist ein häufiger Grund für Beschwerden (`LEITBILD.md`).
- **Blindprüfungen:** Astra Runde 1 Platz 1 v5 (4,10); Claude Runde 2: v5 vor v4 (4,40 zu 3,70) (`abstimmung.md`). Astra Runde 3 gab der Bezahlseite nur 6,5 von 10. Sie ist damit der schwächste gewählte Bildschirm.

**Wichtige Abweichung (ehrlich):** Die App nutzt im Moment **nicht** den Aufbau von Variante 5, sondern den Tabellen-Aufbau des
gemeinsamen Baukastens („comparison“: Gratis und Plus Zeile für Zeile nebeneinander). Er liegt nah an Variante 2. Geprüft
am 17.12.: Diese Form zeigt den Tag der ersten Abbuchung, ist also ehrlich (`UEBERGABE.md`, 17.12. 04:25). Variante 5 als
eigener Bildschirm ist noch nicht gebaut. **Meine Empfehlung:** Tabelle vorerst behalten, weil sie am meisten erklärt und
schon geprüft ist. Variante 5 nachbauen, wenn Sie die kürzere Seite wollen.

**Annahmen:** Preis 4,99 € im Monat / 29,99 € im Jahr (siehe A4). Die Entwürfe zeigen noch Beispielpreise (5,99 € und 39,99 €).

**Alternativen:**

<img src="entwuerfe/bilder-v10/6-Bezahl-v3.jpg" width="180" alt="Bezahl v3"> <img src="entwuerfe/bilder-v10/6-Bezahl-v4.jpg" width="180" alt="Bezahl v4">

- **Variante 2 „Gegenüberstellung mit Erinnerungsband“** (oben rechts): Tabelle plus Band „Heute – Tag 5 Erinnerung – Tag 7 Abbuchung“. Besser, wenn Vertrauen wichtiger ist als Kürze. Kommt dem heutigen Stand der App am nächsten.
- **Variante 3 „Ein Satz, ein Preis“** (links): Nur „Unbegrenzt mitschreiben, als PDF teilen“, ein Preis, ein Knopf, Details hinter „Was genau bleibt gratis?“. Besser, wenn die Seite möglichst wenig stören soll.
- **Variante 4 „Erst fragen, dann vorschlagen“** (rechts): Fragt, wie oft man aufnimmt, und sagt bei „ab und zu“ ehrlich, dass gratis reicht. Besser für maximales Vertrauen. Verkauft vermutlich weniger.

**Vorbereitet:** Hier gibt es als einzigem Bildschirm einen **echten Schalter**. In `Sources/Recipe.swift` steht `paywall: .comparison`.
Der gemeinsame Baukasten bietet vier fertige Formen, die man mit einem Wort umstellt:
`.comparison` (Tabelle, heute), `.calm` (ruhig wie eine Apple-Seite, kurze Liste, Abbuchungstag und „was gratis bleibt“ über den Abos; ähnelt Variante 3),
`.timeline` (Vorteile als Liste mit Zeitleiste der Probezeit) und `.spotlight` (farbiger Kopf, Vorteile als Kacheln, Abos nebeneinander).
Dazu kommen die fünf Entwurfsbilder in `entwuerfe/bilder-v10/6-Bezahl-v*.jpg` und die Quelle in `entwuerfe/quellen/v3/screens.js`.

---

## Teil C: Was noch fehlt (ehrlich)

1. **Markenprüfung des Namens** und Internet-Adresse: vor dem Einreichen, bei Ihnen (A1).
2. **Preise** werden beim Anlegen der Abos bei Apple festgelegt: bei Ihnen. Meine Empfehlung steht in A4.
3. **App-Fotos von Ordner und Bezahlseite** liegen seit 17.12. vor (B5, B7).
4. **Bezahlseite Variante 5** ist gewählt, aber noch nicht als eigener Bildschirm gebaut. Die App zeigt die Tabellen-Form (B7).
5. **Umschaltbare Varianten im Code** gibt es nur bei der Bezahlseite. Bei Aufnahme und Suche, wo die Wahl am knappsten war,
   liegen die Alternativen nur als Bild vor. Ein Wechsel dort bedeutet einen Umbau dieses einen Bildschirms.
6. **Videos von Otter** konnten nicht ausgewertet werden (A, Vorbemerkung). Belege kommen aus Texten, Bewertungen und Blindprüfungen.
7. **Sprecherspur bei der Aufnahme** ist im Entwurf zu sehen, in der App aber durch einen Pegel ersetzt, weil das iPhone Stimmen nicht live trennt (B2).

## Kurzübersicht

| Stelle | Gewählt | Nächstbeste Alternativen |
| --- | --- | --- |
| Name | Fonotinta | Silabro · Ipsis |
| Logo | C2 Tintentropfen | A Welle mit Punkt · B F aus Zeitspalte |
| Grundstil / Farbe | Hellzeile, Kopiertinte #8C1C9A, Gantari | Hellzeile Orange (wenn frei) · Stenoblock beruhigt · Sprecherspur |
| Bezahlmodell | Abo 4,99 € / 29,99 €, 7 Tage gratis, 3 Gespräche je Woche gratis | Einmalkauf · Dauerlizenz zusätzlich |
| Datenweg | nur auf dem iPhone | eigenes Erkennungsmodell in der App · (Internet-Dienst verworfen) |
| Start | v3 Großes Aufnahmefeld | v2 · v5 · v4 |
| Aufnahme | v4 Hosentasche | v2 · v3 · v5 |
| Abschrift | v2 Protokoll mit Randspalte | v3 · v4 · v5 |
| Suche | v2 Fundstellen mit Randzeit | v5 · v4 · v3 |
| Ordner | v4 Etiketten-Liste | v2 · v5 · v3 |
| Ich | v2 Datenblatt | v5 · v4 · v3 |
| Bezahlseite | v5 Preis-Etiketten (gewählt), gebaut: Tabelle | v2 · v3 · v4 · Schalter `.calm`/`.timeline`/`.spotlight` |
