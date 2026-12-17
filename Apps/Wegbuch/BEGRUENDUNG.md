# Kilovia – Begründung je Seite, mit Alternativen

Stand 17.12.2026 · App-Ordner `Apps/Wegbuch` · Regel: `koordination/ENTSCHEIDUNGSWEG.md` Punkte 8–11 (Zweig `cznay1`).

**Worum es hier geht:** Ich habe jede offene Frage selbst entschieden, so wie es die Regel verlangt. Auf dieser Seite steht für die ganze App
und für jeden Bildschirm, **was** gewählt ist, **warum**, welche **Annahmen** darin stecken, welche **Alternativen** es gab und was davon
schon **vorbereitet** ist. Wenn Sie etwas anders haben möchten, sagen Sie es einfach („beim Bericht lieber Variante 3“). Dann wird umgebaut.

**So lesen Sie die Bilder:**
- `entwuerfe/bilder/final/…` sind **echte Bildschirmfotos** der gebauten App (Prüflauf vom 16.12.2026).
- `entwuerfe/bilder/<bildschirm>-1.jpg` bis `-5.jpg` sind die fünf Entwürfe der ersten Abstimmung (14.12.). **Nr. 1 ist immer die Nachzeichnung
  des Marktführers Driversnote** (nur zum Vergleich, wird nie gebaut). Achtung: Diese Entwürfe sind noch im **alten, kräftigen Stil** gezeichnet
  (schmale Großbuchstaben, dicke Rahmen). Sie zeigen den **Aufbau** einer Alternative, nicht das heutige Aussehen. Würde man eine davon wählen,
  bekäme sie das heutige helle Aussehen.
- `entwuerfe/astra/bilder/…` sind Entwürfe von Astra (zweites KI-Team), `entwuerfe/v2/…` die Entwürfe im neuen hellen Stil (15.12.).
- Punktzahlen stammen aus `entwuerfe/bewertung.md` und `entwuerfe/abstimmung.md` (Mittel aus mehreren blinden Bewertern, höchstens 100).
  „gesperrt“ heißt: Die Variante war bei der wichtigsten Frage „Hauptaufgabe schnell erledigt“ zu schwach und durfte deshalb nicht Platz 1 werden.

**Ehrlicher Hinweis zur Blindprüfung des Designs:** Die Regel (`DESIGN_STANDARD.md` Nr. 4) verlangt, dass ein fremder Prüfer die echten
Bildschirmfotos mit „leicht und hochwertig: ja“, „menschlich gemacht: ja“, „ähnelt einer anderen App: nein“ beurteilt. Der Claude-Prüfer hat
in **drei Runden** am 16.12. jedes Mal gesagt: **(a) nein, (b) eher KI-Standard, (c) nein, eigenständig** (`entwuerfe/blindtest-2026-12-16.md`).
Nach jeder Runde wurde nachgebessert. Nach der dritten Runde gilt laut Regel (bis 3 Runden, dann Platz 1) die **dritte Fassung als Platz 1**.
Dazu gehört: Der Prüfer bemängelt auch Dinge, die der Standard ausdrücklich erlaubt (weiße Karten, Systemschrift). Astras Blindprüfung fehlt
noch, weil ihr Guthaben aufgebraucht ist. Das Design hat die Prüfung also **nicht** bestanden, es ist nur nach der Regel festgelegt.

---

## Teil A: Die ganze App

### A1. Name: **Kilovia**
**Gewählt:** Kilovia, im Store „Kilovia – Fahrtenbuch“ (EN „Kilovia – Mileage Log“), Untertitel „Jede Fahrt. Ein Fahrtenbuch.“

**Warum:**
- Die Vorgabe (SOLL Abschnitt 10) war ein Name für alle Länder, nicht deutsch, in 8 Sprachen leicht zu sprechen. „Wegbuch“ fiel deshalb weg.
- In der blinden Bewertung von 16 Namen (8 von Claude, 8 von Astra, drei Bewerter) lag Kilovia vorn: **20,7 von 25** Punkten
  (`marke/abstimmung-name.md`). Man hört „Kilometer“ und „Weg“ (via), in allen Sprachen gleich. Kein anderer Name hatte so viel Bezug zu Fahrten.
- Astra hat in Runde 2 zugestimmt.

**Annahmen:** Der Name ist im App Store und als Marke frei. Das ließ sich hier **nicht** prüfen (Markenregister und App-Store-Suche waren gesperrt).
Nur die Websuche fand keinen gleichen Namen.

**Alternativen:**
| Name | Punkte | Wann besser |
|---|---|---|
| Kilomo | 20,3 | wenn Kilovia als Marke belegt ist; wirkt aber verspielter, für eine Finanzamt-App weniger passend |
| ViaFolio (Astra) | 20,0 | wenn man den Namen eng zum Buch-Symbol passend will; aber länger, im Deutschen klingt „Folio“ nach „Folie“ |
| Etapo | 19,7 | wenn man eine sportlichere Marke („jede Fahrt eine Etappe“) möchte; Verwechslung mit anderen Marken möglich |
| Wegbuch (alt) | – | nur wenn die App ausschließlich in Deutschland erscheinen soll |

**Vorbereitet:** Der Name steht an wenigen Stellen (Anzeigename, Texte in 8 Sprachen, Store-Texte). Ein Wechsel kostet etwa **2–3 Stunden**
(Schätzung) plus neue Bildschirmfotos. Alle geprüften Namen liegen in `marke/namen-claude.md` und `marke/abstimmung-name.md`.

### A2. Logo / App-Symbol: **„Straßenbuch“**
![App-Symbol](Resources/Assets.xcassets/AppIcon.appiconset/icon.png)

**Gewählt:** Ein aufgeschlagenes Buch, zwischen den Seiten eine Straße mit Mittelstreifen. Heute eingebaut: **gelber Grund, schwarzes Buch,
blauer Mittelstreifen**; dazu eine dunkle und eine getönte Fassung für iOS.

**Warum:**
- Blind bewertet (7 Symbole, drei Bewerter, bei 180 bis 29 Bildpunkten): Straßenbuch **16,3 von 20**, vor „Zähler mit Haken“ (15,3) und
  Claudes „Kilometerstein“ (14,0). Auch ohne Claudes eigene Stimme lag es vorn.
- Es sagt ohne Worte „Fahrtenbuch“ und ist auf dem kleinen Symbol noch erkennbar. Kilometerstein und Leitpfosten wurden als Wahlurne bzw.
  Aktien-Diagramm gelesen.

**Ehrlich:** Die Farben stammen noch aus dem älteren Stil „Straßenatlas“ (Gelb/Schwarz), **vor** dem Design-Standard vom 14.12. In der App ist
heute Kobaltblau die Hauptfarbe. Das Symbol passt in der Form, in der Farbe aber nur teilweise zur App. Ich habe es so gelassen, weil Gelb auf dem
Startbildschirm am stärksten auffällt und am weitesten vom blauen Marktführer entfernt ist. Das ist eine **Annahme**, die nicht noch einmal blind geprüft wurde.

**Alternativen:**
- **Astras Original in Blau** (`marke/logo-astra-A.svg`, zu sehen in `marke/bilder/vergleich-platz1-strassenbuch.png`): blauer Grund, weißes Buch,
  gelber Streifen. Besser, wenn Symbol und App farblich genau zusammenpassen sollen.
- **Schwarze Fassung** (`marke/logo-platz1-strassenbuch-schwarz.svg`): schwarzer Grund, weißes Buch, gelber Streifen. Besser, wenn es ruhiger und
  edler wirken soll.
- **Kilometerstein** (`marke/bilder/logo-claude-1-1024.png`): nur, wenn der Stein-Gedanke wichtiger ist als die Lesbarkeit im Kleinen.

**Vorbereitet:** Alle Fassungen liegen als Bilddatei in `marke/`. Tausch des App-Symbols: etwa **1 Stunde** (Schätzung). Eine Kobalt-Fassung
(`#1F4FD8`) ist in `entwuerfe/v2/theme.md` beschrieben, aber noch nicht gezeichnet (ca. 1 Stunde mehr).

### A3. Grundstil und Farbe: **„Leicht“ mit Kobaltblau**
![Eingang hell](entwuerfe/bilder/final/3-eingang.jpg) ![Eingang dunkel](entwuerfe/bilder/final/8-eingang-dunkel.jpg)

**Gewählt:** Hellgrauer Grund (`#F6F7F9`), weiße Karten mit runden Ecken, Systemschrift von Apple, große ruhige Zahlen, **Kobaltblau `#1F4FD8`**
als einzige Akzentfarbe, **Gelb nur für Fristen und Lücken**, schwarzer Hauptknopf in Pillenform. Dunkelmodus mit echtem Dunkel.

**Warum:**
- Ihr Design-Standard vom 14.12.: leicht, hell, wie Cal AI, keine Braun-/Beige-Töne, keine Serifen, eine eigene Akzentfarbe je App.
  Kobaltblau war im Stilregister für diese App frei.
- Die früheren Stile (Wegweiser, Kassenbuch, Fahrzeugschein, Leitplanke, Straßenatlas) hatten schmale Großbuchstaben und dicke Rahmen, das
  verbietet der Standard jetzt.
- Im zweiten Durchgang (15.12.) wurden drei helle Stile gebaut. Gemeinsamer Platz 1 mit Astra war der Aufbau „Buchfalz“ (Astra, 92 Punkte),
  in Kobalt-Farben (`entwuerfe/v2/abstimmung-v2.md`).
- Am 16.12. kam nach der Blindprüfung der echten App der Cal-AI-Aufbau dazu (Karten, gerundete große Zahlen, Wochenleiste). Siehe Hinweis oben.
- Gelb nur für „offen/Frist“: das hat jeder Prüfer gefordert, sonst „verkauft die Oberfläche Stress statt Entlastung“ (Astra).

**Annahmen:** Systemschrift und weiße Karten wirken in der echten App hochwertiger als in den Entwurfsbildern. Der Claude-Prüfer sah das nicht so.

**Alternativen** (Übersicht: `entwuerfe/v2/bilder/stile.jpg`):
- **Mittelstreifen** (`entwuerfe/v2/bilder/mittelstreifen-1-eingang.png`): Kobalt auch für Knöpfe, Kette als gestrichelter Mittelstreifen. Besser, wenn
  es farbiger sein soll; wirkt aber näher an Driversnote.
- **Gelbe Kappe** (`entwuerfe/v2/bilder/kappe-1-eingang.png`): Gelb als Knopffarbe wie im App-Symbol. Besser, wenn Symbol und App gleich aussehen
  sollen; Gelb ist dann doppelt belegt (Knopf und Frist), das haben die Prüfer abgelehnt.
- **Straßenatlas** (alter Platz 1, Gelb/Schwarz, `entwuerfe/bilder/stile-eingang.jpg`): nur, wenn Sie einen kräftigen, auffälligen Stil wollen;
  widerspricht Ihrem Design-Standard.

**Vorbereitet:** Alle Farben, Schriften und Formen stehen an **einer** Stelle der App. Die fünf älteren Stile sind dort noch hinterlegt und lassen
sich für Tests per Startschalter einschalten (nicht für Kunden sichtbar). Andere Akzentfarbe: etwa **1 Stunde**. „Mittelstreifen“ oder „Gelbe Kappe“
als Stil nachbauen: etwa **3–5 Stunden** (Schätzung; liegen bisher nur als Entwurfsbilder vor).

### A4. Bezahlmodell: **Abo, 44,99 € im Jahr oder 5,99 € im Monat, 7 Tage gratis**
**Gewählt:**
- Jahresabo 44,99 €, Monatsabo 5,99 €, 7 Tage gratis testen, kein Wochenabo.
- **Gratis für immer:** 15 neue Fahrten im Monat, ein Fahrzeug, Eingang, Prüfsummen-Kette, Bericht als PDF. Lesen und Exportieren gespeicherter Fahrten geht immer.
- **Nur im Abo:** unbegrenzt Fahrten und Fahrzeuge, automatische Fahrterkennung.

**Warum:**
- Driversnote kostet im deutschen Store **14,00 € im Monat / 150,00 € im Jahr** (`LEITBILD.md`), Vimcar 24,90 € im Monat netto mit Stecker.
  Kilovia ist damit deutlich günstiger, das war eine der häufigsten Klagen („Preis im oberen Bereich“).
- 8 von 46 ausgewerteten Bewertungen zu Driversnote klagen über die Gratisgrenze und „eigene Fahrten hinter der Bezahlschranke“
  (`RECHERCHE.md` Abschnitt 3). Darum bleiben bei Kilovia gespeicherte Fahrten immer lesbar und exportierbar.
- Die Grenze 15 Fahrten im Monat kennt man vom Marktführer.
- Die Bezahlseite nennt die Gratis-Grenze und den Tag der ersten Abbuchung (ehrliche Bezahlseite).

**Annahmen:** Die Preise sind ein **Vorschlag**. Geld entscheiden Sie (`koordination/FUER_NIELS_AM_ENDE.md`).

**Alternativen:**
- **Einmalkauf** wie Meyer-Solutions („Fahrtenbuch“, 9,99 € einmalig, 4,5 Sterne): besser, wenn Abo-Ablehnung die größte Hürde ist (G2-Klagen
  „Abo statt Einmalkauf“); bringt aber dauerhaft weniger Geld für eine App, die jedes Jahr gepflegt werden muss.
- **Einmalkauf zusätzlich zum Abo** (z. B. „für immer“ neben dem Jahresabo): besser, wenn Sie beide Kundengruppen wollen.
- **Günstiger** (z. B. 29,99 €/Jahr): besser, wenn schneller viele Nutzer zählen als Umsatz je Nutzer.
- **Teurer** (z. B. 59,99–79,99 €/Jahr): immer noch klar unter Driversnote; besser, wenn die Testphase zeigt, dass kaum jemand am Preis abspringt.

**Vorbereitet:** Der gemeinsame App-Kern kann einen Einmalkauf schon anzeigen und verkaufen, in Kilovia ist er nur nicht eingeschaltet.
Umstellen: etwa **1 Stunde** plus Eintrag in App Store Connect durch Sie. Preise ändern Sie allein in App Store Connect, die App liest sie von dort.

### A5. Datenweg: **alles bleibt auf dem iPhone, kein Konto**
**Gewählt:**
- Fahrten, Kilometerstände, Fahrzeuge, Orte, Arbeitszeiten bleiben **nur auf dem iPhone**. Kein Konto, keine eigene Cloud, kein Server.
- Für **Adressen und Routen-Kilometer** gehen Start- und Zielpunkt an **Apples Kartendienst**. Das steht so ehrlich in der Datenschutzseite und im Store.
- Automatische Erkennung (nur im Abo, ab Werk aus): Standortpunkte bleiben auf dem iPhone und werden nach der Fahrt gelöscht; gespeichert werden Start, Ziel, Zeiten, km.
- Tacho-Foto: Die Zahl wird **auf dem iPhone** gelesen, das Foto wird weder gespeichert noch gesendet.
- PDF, Tabelle und Sicherungsdatei verlassen das iPhone nur, wenn Sie sie selbst teilen.

**Warum:** Apple-Regel 4.1/4.3 (eigener Nutzen, keine Kopie), Projekt-Regel „Nutzerdaten nur lokal“, und Klagen über Cloud-Daten und Konto-Probleme
beim Marktführer (Driversnote verlangt ein Konto mit E-Mail; Klagen über Anmeldung, die den Zugang sperrt).

**Annahmen:** Die iCloud-Gerätesicherung von iOS kann App-Daten mitsichern; darum steht in der App nie „keine Cloud“ ohne Zusatz. Eine eingebaute
Sicherung gibt es als **Datei zum Selbst-Speichern**.

**Alternativen:**
- **iCloud-Abgleich zwischen Geräten** (z. B. iPhone und iPad): besser für Nutzer mit mehreren Geräten; mehr Datenschutz-Fragen, etwa **1–2 Tage** Arbeit (Schätzung).
- **Konto mit Webzugang** wie Driversnote: besser für Firmen und Steuerbüros; widerspricht dem Kernversprechen, nicht vorbereitet.
- **Adressen ohne Apple-Kartendienst** (nur Koordinaten oder eigene Eingabe): noch strenger beim Datenschutz, aber unbequemer.

**Vorbereitet:** nichts davon gebaut.

---

## Teil B: Die Bildschirme

### B1. Ersteinrichtung (Fragebogen und erstes Fahrzeug)
![Fragebogen](entwuerfe/bilder/final/1-fragebogen.jpg) ![Erstes Fahrzeug](entwuerfe/bilder/final/2-erster-plan.jpg)

**Nutzerziel:** In unter einer Minute ein startbereites Fahrtenbuch: wissen, was die App tut, ein Fahrzeug mit Kennzeichen und Tachostand anlegen.

**Wie es heute ist:** Drei kurze Fragen (Begrüßung mit drei Versprechen, „selbständig / angestellt / anderes“, Arbeitszeiten). Danach „Das erste
Fahrzeug“: Kennzeichen, Tachostand mit Knopf „Tacho fotografieren“, Ablesedatum, freiwillig Fahrzeugname, freiwillig Zuhause und Büro
(Fahrten dazwischen schlägt Kilovia als Arbeitsweg vor), Hinweis „Kein Konto nötig“.

**Warum so:**
- Driversnote braucht laut Hilfe-Seiten Konto + 4 Berechtigungen + Fahrzeug, geschätzt **12–15 Tipps** bis zur ersten Fahrt (`LEITBILD.md`). Kilovia fragt kein Konto und
  den Standort erst, wenn man die automatische Erkennung einschaltet.
- Platz 1 der Abstimmung war Astras „Erster Eintrag“ (**82,5** Punkte, `entwuerfe/abstimmung.md` Abschnitt 7). Claude hatte für diesen Bildschirm keinen eigenen Entwurf.
- Der Tachostand mit Datum ist der Anfang der Prüfsummen-Kette; ohne ihn passen die späteren Kilometer nicht.
- Zuhause/Büro kam aus der Auswertung von 28 Videos (`VIDEO_AUSWERTUNG.md`): Arbeitsweg ist in Deutschland eine eigene Art.
- Blindprüfung 16.12.: Platzhalter waren zu groß und blass, „Weiter“ war nicht sichtbar → danach überarbeitet (Knopf fest unten).

**Annahmen:** Die Arbeitszeiten-Frage ersetzt eine eigene Einstellungsseite für den Anfang. Ein Fahrzeug genügt zum Start.

**Alternativen:**
- **Kilometer null** (Astra, ![](entwuerfe/astra/bilder/s7-astra2.png), 79,0 Punkte): großes Zählwerk oben, Knopf „Mit 35.186 km beginnen“. Besser, wenn der Tachostand
  im Mittelpunkt stehen soll und man den Start feierlicher machen will.
- **Buchfalz-Fassung** (Astra, ![](entwuerfe/v2/astra/a1-7-ersteinrichtung.png)): Kennzeichen und Tachostand als ruhiges Blatt mit blauer Randlinie. Besser, wenn es noch
  aufgeräumter wirken soll; zeigt aber weniger (kein Zuhause/Büro).
- **Großes Kennzeichen-Schild** (![](entwuerfe/v2/bilder/kobalt-7-ersteinrichtung.png)): Eingabe direkt auf einem nachgebauten Nummernschild. Besser für den Wiedererkennungswert;
  Astra riet davon ab („kein nachgebautes Kennzeichenblech“).
- Keine Variante aus `entwuerfe/bilder/` (dort gab es diesen Bildschirm nicht).

**Vorbereitet:** als Entwurfsbild vorhanden; Umbau auf eine der Alternativen etwa **3–4 Stunden** (Schätzung). Die Form des Fragebogens (Kacheln,
Fortschrittsbalken) kommt aus dem App-Kern und hat dort mehrere Ausführungen, die sich mit einer Zeile wechseln lassen.

### B2. Eingang (Startseite)
![Eingang](entwuerfe/bilder/final/3-eingang.jpg)

**Nutzerziel:** Sofort sehen, welche Fahrten noch offen sind und bis wann (7-Tage-Frist), und sie schnell bestätigen.

**Wie es heute ist:** Oben eine Karte „Nächste Frist 18. Dez – in 2 Tagen – 3 Fahrten offen · 51 km“ mit einer Wochenleiste aus 7 Feldern (gelb =
Frist, blau = heute). Darunter die offenen Fahrten als Karten mit Vorschlag („Geschäftlich?“ – „gespeicherter Ort“). Unten der schwarze Knopf
„3 Fahrten prüfen“ und darunter „2 vollständige bestätigen“. Wischen nach rechts = geschäftlich, nach links = privat.

**Warum so:**
- **Marktführer:** Driversnote startet mit dem Posteingang und „Alle prüfen“ (Hilfe-Artikel 156, 106). Den Ablauf behalten wir, weil Nutzer ihn kennen.
- **MileIQ** (weltweit größte Fahrtenbuch-App, ca. 116.000–128.000 Bewertungen): ein Wisch je Fahrt. Übernommen: 1 Wisch statt 2–3 Tipps.
- **Vimcar:** sperrt Fahrten nach 7 Tagen. Darum steht die Frist ganz oben und groß.
- Abstimmung: Platz 1 „Fristen-Tafel“ (Claude, **80,5** Punkte; mit Astra 79,3), verbunden mit Astras Frist-Lineal (Wochenleiste).
- **Kein blindes Bestätigen:** Alle Prüfer (Claude, Prüfer, Astra) haben „Alle 4 bestätigen“ abgelehnt, weil man so Fahrten mit fehlenden Angaben
  fürs Finanzamt durchwinkt. Darum „3 Fahrten prüfen“ als Hauptknopf und nur **vollständige** Fahrten mit einem Tipp bestätigen.
- Blindprüfung 16.12.: zu viel kleiner grauer Text, Karten unter dem festen Knopf angeschnitten → Text reduziert, Abstand nachgebessert.

**Annahmen:** Der Vorschlag (geschäftlich/privat/Arbeitsweg) aus Arbeitszeit, gespeicherten Orten und früheren Fahrten stimmt meistens.
Fahrten sollen innerhalb von 7 Tagen eingeordnet werden (Annahme zum Finanzamt, Steuerberater prüft).

**Alternativen:**
- **Eine Fahrt nach der anderen** (![](entwuerfe/bilder/eingang-4.jpg), 85,0 Punkte mit Astra, **gesperrt**): immer nur die dringendste Fahrt groß mit drei Knöpfen.
  Astras Favorit. Besser für Leute mit sehr wenigen Fahrten, die nie vergleichen müssen; man sieht aber nicht, was sonst noch offen ist.
- **Wochenleiste** (![](entwuerfe/bilder/eingang-3.jpg), 66,0, gesperrt): ganze Woche als Kalenderleiste, darunter die Fahrten des gewählten Tages. Besser für
  Vielfahrer, die tageweise abarbeiten. (Die heutige Wochenleiste in der Karte ist eine kleine Form davon.)
- **Fristlineal** (Astra, ![](entwuerfe/astra/bilder/s1-astra1.png), 80,5): Liste mit Fristspalte links. Besser, wenn man die Frist je Fahrt statt nur die nächste sehen will.
- Zum Vergleich der Marktführer: ![](entwuerfe/bilder/eingang-1.jpg)

**Vorbereitet:** als Entwurfsbild vorhanden. Umbau auf „Eine Fahrt nach der anderen“ etwa **4–6 Stunden**, auf die Wochenleiste etwa **6–8 Stunden** (Schätzung).
Nicht als Schalter in der App.

### B3. Einordnen (eine Fahrt prüfen)
Kein echtes Bildschirmfoto im Prüflauf (der Bildschirm öffnet sich erst nach einem Tipp). Bauvorlage, nach der er gebaut ist:
![Einordnen Bauvorlage](entwuerfe/v2/astra/a1-2-einordnen.png)

**Nutzerziel:** Eine Fahrt in wenigen Sekunden richtig einordnen (geschäftlich, Arbeitsweg, privat) und sicher sein, dass nichts fürs Finanzamt fehlt.

**Wie es heute ist:** Blatt „Vorschlag prüfen – 2 von 4“. Kilometer groß, Strecke, Frist. Vorschlag groß (z. B. „Dienstlich“) mit Begründung
(„weil: Termin im Kalender“). Darunter „Angaben fürs Finanzamt“ mit Häkchen je erfüllter Angabe; fehlt etwas, ist es gelb markiert mit Vorschlag
zum Antippen („Zuletzt an diesem Ort: …“). Unten Wahl Dienstlich / Privat / Arbeitsweg und Knopf „Als dienstlich übernehmen“. **Der Knopf ist aus,
solange eine Pflichtangabe fehlt.** Wischen geht auch. Tachostand-Vorschlag aus dem Standort zum Übernehmen.

**Warum so:**
- Driversnote: Karte antippen → Zweck wählen → Notiz → Bestätigen, **2–3 Tipps**; Kilovia: **1 Wisch** oder 1 Tipp, wenn alles da ist.
- Abstimmung: Platz 1 „Vorschlag mit Begründung“ (**85,7** Punkte mit Astra; Runde 1: 89,0). Die Begründung zeigt, *warum* die App etwas vorschlägt – das
  schafft Vertrauen.
- Von Astra übernommen: gelb markierte fehlende Angabe mit Vorschlag und „erst bestätigen, wenn nichts fehlt“; Arbeitsweg als gleichwertiger dritter Knopf.
- Klage beim Marktführer: „Why the extra steps and another page to pop up?“ (Google Play) → alles auf einem Blatt.

**Annahmen:** Pflichtangaben für eine geschäftliche Fahrt sind Ziel, Zweck, Geschäftspartner und Tachostände (Annahme zum Finanzamt, Steuerberater prüft).
Der Tachostand-Vorschlag aus dem Standort ist nur ein Vorschlag; ob das Finanzamt geschätzte Stände akzeptiert, ist offen.

**Alternativen:**
- **Wisch-Feld mit Pflichtangaben** (![](entwuerfe/bilder/einordnen-2.jpg), 84,3 mit Astra): alle Angaben als Liste, unten zwei große Wisch-Knöpfe. Besser,
  wenn man vor allem wischen und alle Angaben auf einmal sehen will; Astra fand es „zu viele kleine Informationen“.
- **Drei Spuren** (![](entwuerfe/bilder/einordnen-3.jpg), 76,3, gesperrt): drei große Knöpfe, ein Tipp ordnet ein und springt weiter. Besser, wenn Tempo
  wichtiger ist als die Kontrolle der Angaben.
- **Buchungsprobe** (Astra, ![](entwuerfe/astra/bilder/s2-astra2.png), 83,0): eher wie ein Buchungsbeleg. Besser für Nutzer, die es formell mögen.
- Weitere helle Fassung: ![](entwuerfe/v2/bilder/kobalt-2-einordnen.png). Zum Vergleich der Marktführer: ![](entwuerfe/bilder/einordnen-1.jpg)

**Vorbereitet:** als Entwurfsbild vorhanden; Umbau auf „Wisch-Feld“ etwa **3–4 Stunden**, auf „Drei Spuren“ etwa **2–3 Stunden** (Schätzung). Nicht als Schalter.

### B4. Plus und Menüleiste
Menüleiste: unten in jedem echten Bildschirmfoto, z. B. ![Menüleiste](entwuerfe/bilder/final/3-eingang.jpg)
Plus-Blatt: kein echtes Bildschirmfoto. Bauvorlage: ![Plus Bauvorlage](entwuerfe/v2/astra/a1-3-plus.png)

**Nutzerziel:** Von überall in einem Tipp eine Fahrt starten, nachtragen oder den Kilometerstand eintragen.

**Wie es heute ist:** Menüleiste mit vier Bereichen **Eingang · Fahrten · Bericht · Mehr** (gelbe Zahl am Eingang = offene Fahrten) und rechts ein
blauer runder **Plus**-Knopf. Plus öffnet „Neu eintragen“: oben „Tacho laut Buch“ mit der Zahl, darunter drei Karten **Fahrt starten** (läuft eine
Fahrt: „Fahrt beenden“), **Fahrt von Hand** (mit „Zuletzt: …“ als Abkürzung) und **Kilometerstand** (wann zuletzt abgelesen, wann wieder fällig).
Dazu Siri-Kurzbefehle „Fahrt starten / beenden / offene Fahrten zeigen“.

**Warum so:**
- Driversnote: vier Bereiche plus Plus für die Fahrt von Hand (Hilfe-Artikel 540). Gleiche Ordnung = vertrauter Ablauf.
- Abstimmung: Platz 1 „Drei Tafeln mit Vorwissen“ (**83,7** Punkte mit Astra). Jede Tafel zeigt schon etwas Nützliches (letzte Ziele, nächste Ablesung).
- Prüfer: Die Symbole Eingang/Fahrten/Bericht ähnelten dem Marktführer zu sehr → Eingang ist jetzt ein offenes Buch (wie das App-Symbol).
- Fahrt von Hand: Driversnote **7–9 Tipps**, Kilovia 5–7 dank „Zuletzt“-Zielen und Routen-Kilometern auf Knopfdruck.

**Annahmen:** Die meisten Nutzer tragen öfter nach, als dass sie live starten; darum steht „Fahrt von Hand“ gleichrangig neben dem Start.

**Alternativen:**
- **Großer Startknopf** (![](entwuerfe/bilder/plus-4.jpg), 78,0; Astra gab ihm 89): ein großer runder Knopf „Fahrt starten“. Besser für Nutzer, die fast immer live
  aufzeichnen. Helle Fassung: ![](entwuerfe/v2/bilder/kobalt-3-plus.png)
- **Häufige Ziele zuerst** (![](entwuerfe/bilder/plus-5.jpg), 73,0, gesperrt): Zielsuche oben, ein Tipp auf ein Ziel legt die Fahrt an. Besser für Leute mit immer
  gleichen Kunden.
- **Schreibpult** (Astra, ![](entwuerfe/astra/bilder/s3-astra1.png), 83,0): knapp hinter Platz 1.
- Menüleiste: schwebende Pille statt durchgehender Leiste (in `entwuerfe/v2/bilder/stile.jpg` zu sehen). Besser, wenn es moderner (iOS-26-Art) wirken soll.
- Zum Vergleich der Marktführer (einfaches Auswahlmenü): ![](entwuerfe/bilder/plus-1.jpg)

**Vorbereitet:** Plus-Varianten als Entwurfsbild; Umbau etwa **2–4 Stunden** (Schätzung). Die Menüleiste ist eine eigene Kilovia-Leiste; der App-Kern hätte
weitere fertige Leisten-Formen (z. B. schwebend), Wechsel etwa **2 Stunden**.

### B5. Fahrten (das Buch)
![Fahrten](entwuerfe/bilder/final/4-fahrten.jpg)

**Nutzerziel:** Das Fahrtenbuch lückenlos sehen, Lücken im Tachostand finden und klären, sehen, dass nichts heimlich geändert wurde.

**Wie es heute ist:** Titel „Fahrten“, Fahrzeug und Kennzeichen, Monat, „Kette geprüft“ mit Schloss. Karte „Dezember 95 km – 2 Lücken · 3 offen“.
Darunter die Fahrten, neueste oben, je Zeile Strecke, Datum, Zweck, km und **Tachostand rechts**. Fehlen Kilometer zwischen zwei Fahrten, steht dazwischen
eine schlanke Zeile „13 km fehlen – Lücke prüfen“. Geänderte Fahrten zeigen ihren Änderungsverlauf.

**Warum so:**
- **Eigener Vorteil gegenüber Driversnote:** Dort steht das Änderungsprotokoll **nur im PDF** (Hilfe-Artikel 619). Bei Kilovia sind Änderungen und
  Prüfsummen-Kette **in der App** sichtbar.
- Driversnote markiert unstimmige Kilometerstände gelb (Artikel 207) – übernommen als Lücken-Zeile.
- Abstimmung: Platz 1 Astras „Tachokette“ (**93,0** Punkte, klar vor Claudes Fassung 80,7): Tachostände als durchgehende Kette, Lücke als eigene Zeile.
- Ehrlichkeit (Astra): „Kette geprüft“ heißt nur „Protokoll unverändert“. Eine Lücke wird nie mit einem Tipp „privat“, sie muss geprüft werden.
- Blindprüfung 16.12.: zu dicht, lange Ortsnamen brachen um, gelbe Lücken-Karten störten → Lücken als schlanke Zeile, Namen einzeilig gekürzt.

**Annahmen:** Das Finanzamt erwartet lückenlose Tachostände (Annahme, Steuerberater prüft).

**Alternativen:**
- **Tacho-Kette mit Lücke** (Claude, ![](entwuerfe/bilder/fahrten-2.jpg), 80,7): Tachostand links als Spalte, Lücke als gelber Block. Besser, wenn die Lücke
  noch stärker auffallen soll; kleiner und dichter.
- **Monatsprüfung** (Astra, ![](entwuerfe/astra/bilder/s4-astra2.png), 80,0): Buch als Prüfliste je Monat. Besser für den Monatsabschluss.
- **Buchtabelle** (![](entwuerfe/bilder/fahrten-5.jpg), 60,3, gesperrt): wie ein Papier-Fahrtenbuch als Tabelle. Besser für Nutzer, die das Papierbuch gewohnt sind;
  auf dem iPhone schwer lesbar.
- Helle Kettenfassung mit Linie links: ![](entwuerfe/v2/bilder/kobalt-4-fahrten.png). Zum Vergleich der Marktführer: ![](entwuerfe/bilder/fahrten-1.jpg)

**Vorbereitet:** als Entwurfsbild vorhanden. Rückkehr zur Kette mit Linie links (Buchfalz-Fassung): etwa **3 Stunden**; Buchtabelle etwa **4–5 Stunden** (Schätzung).

### B6. Bericht
![Bericht](entwuerfe/bilder/final/5-bericht.jpg)

**Nutzerziel:** Am Monatsende in 3 Tipps ein PDF fürs Finanzamt (oder eine Tabelle für die Steuerberatung) teilen und vorher sehen, ob noch etwas fehlt.

**Wie es heute ist:** Monate (Sep … Dez, Jahr, „…“ für einen freien Zeitraum oder das Vorjahr). Karte mit km-Summe und Balken. Aufteilung
Geschäftlich / Arbeitsweg / Privat. Hinweis-Karte („Kilometerstand eingetragen“, „3 Fahrten noch nicht eingeordnet“). Schwarzer Knopf „PDF fürs
Finanzamt teilen“, darunter Tabelle (CSV). Erinnerung am ersten Werktag des Monats.

**Warum so:**
- Driversnote: Bericht-Bereich → Plus → Fahrzeug, Zeitraum, Optionen → Vorschau → Speichern → Herunterladen, **6–8 Tipps** (`LEITBILD.md`). Kilovia: **3 Tipps**.
- Abstimmung: Platz 1 „Monatsbogen mit Siegel“ (**86,7** Punkte mit Astra), mit Astras Pflichtkorrekturen: **kein** Steuer-Sparbetrag („2.140 € gespart“
  ohne Beleg ist unehrlich), offene Fahrten werden **vor** dem Teilen genannt.
- Nie „vom Finanzamt anerkannt“ (Entscheidung 4.12.).

**Annahmen:** Ein Monatsbericht je Fahrzeug genügt den meisten. Der Vergleich Fahrtenbuch gegen 1-%-Regel ist **noch nicht** gebaut.

**Alternativen:**
- **Abgabe-Checkliste** (![](entwuerfe/bilder/bericht-5.jpg), 75,0, gesperrt): erst abhaken, dann PDF. Besser für sehr gründliche Nutzer; ein Schritt mehr.
- **Große PDF-Vorschau** (![](entwuerfe/bilder/bericht-3.jpg), 63,7, gesperrt): zeigt das Blatt fast in voller Größe. Besser, wenn Nutzer genau sehen wollen, was der
  Prüfer bekommt.
- **Druckfahne** (Astra, ![](entwuerfe/astra/bilder/s5-astra1.png), 81,0): kleine PDF-Vorschau mitten im Bericht.
- **Jahr und 1-%-Regel** (![](entwuerfe/bilder/bericht-4.jpg), 56,7, gesperrt): Jahresbalken und Steuervergleich. Besser als eigene Funktion unter „Mehr“, später.
- Helle Fassung mit Ring statt Balken: ![](entwuerfe/v2/bilder/kobalt-5-bericht.png). Zum Vergleich der Marktführer: ![](entwuerfe/bilder/bericht-1.jpg)

**Vorbereitet:** als Entwurfsbild vorhanden. Ring statt Balken etwa **2 Stunden**; Checkliste vor dem Teilen etwa **3 Stunden** (Schätzung).

### B7. Mehr (Einstellungen)
![Mehr](entwuerfe/bilder/final/6-mehr.jpg)

**Nutzerziel:** Fahrzeug, Vorschlags-Regeln, automatische Erkennung, Erinnerungen, Sicherung, Sprache und Abo an einem Ort finden – ohne Fachbegriffe.

**Wie es heute ist:** Oben die Fahrzeugkarte (Kombi, Kennzeichen, letzter Tachostand groß, „wechseln“). Dann Gruppen **Vorschläge** (Regeln als Sätze:
„Geschäftlich: Fahrten an Arbeitstagen zwischen 8 und 17 Uhr“), **Aufzeichnung** („Fahrten automatisch erkennen“, im Abo), **Erinnerungen**,
**Verwaltung** (Datensicherung, Sprache, Abo, Datenschutz, Hilfe).

**Warum so:**
- Driversnote hat dieselben Inhalte als Liste von Begriffen (Fahrzeuge, Orte, Arbeitszeiten …). Kilovia schreibt die Regeln als **Sätze**, damit man sie ohne
  Erklärung versteht.
- Abstimmung: Platz 1 Astras „Betriebsblatt“ (**83,0** / Gegenprobe 84,5) mit Claudes Fahrzeugkarte oben und den Regelsätzen. Echte iPhone-Schalter.
- **Wichtigster Fund von Astra:** Es gab keine Datensicherung. Bei einer App ohne Cloud gehört sie zum Kern → eingebaut („Noch keine Sicherung / Zuletzt
  gesichert … · 3 neue Fahrten seitdem“).
- Sprache in der App umstellbar (8 Sprachen), wie von Ihnen vorgegeben.
- Blindprüfung 16.12.: viel Kleintext, Fahrzeugkarte schief ausgerichtet → danach überarbeitet.

**Annahmen:** Wer die Sicherungsdatei braucht, speichert sie selbst (z. B. in „Dateien“). Ein Zurückspielen der Sicherung ist **noch nicht** gebaut.

**Alternativen:**
- **Fahrzeugschein oben** (Claude, ![](entwuerfe/bilder/mehr-2.jpg), 82,3): alles als Sätze mit Schaltern, ohne Gruppen. Besser, wenn es noch kürzer sein soll.
- **Sachregister** (Astra, ![](entwuerfe/astra/bilder/s6-astra1.png), 84,5, gesperrt: zu nah am Marktführer): klassische Liste mit Pfeilen. Besser, wenn Nutzer
  genau die iPhone-Einstellungen gewohnt sind.
- **Mit Suche** (![](entwuerfe/bilder/mehr-5.jpg), 72,0, gesperrt): Suchfeld oben. Besser, sobald es deutlich mehr Einstellungen gibt.
- Zum Vergleich der Marktführer: ![](entwuerfe/bilder/mehr-1.jpg)

**Vorbereitet:** als Entwurfsbild vorhanden; Umbau etwa **2–3 Stunden** (Schätzung).

### B8. Bezahlseite
![Bezahlseite](entwuerfe/bilder/final/7-bezahlseite.jpg)

**Nutzerziel:** In Ruhe verstehen, was das Abo bringt, was gratis bleibt und wann zum ersten Mal abgebucht wird.

**Wie es heute ist:** „Kilovia ohne Grenze – Alle Fahrten und Fahrzeuge, gespeichert nur auf Ihrem iPhone“. Wahl Jährlich 44,99 € (vorausgewählt,
„Günstiger pro Monat“, „7 Tage gratis testen“) oder Monatlich 5,99 €. Knopf „7 Tage kostenlos testen – danach 44,99 € pro Jahr“. Darunter der Tag der
ersten Abbuchung, Verlängerung, Kündigung, „Käufe wiederherstellen“, Nutzungsbedingungen, Datenschutz. Die Vorteile-Liste zeigt Gratis gegen Abo
(z. B. 15 gegen unbegrenzt Fahrten). Im Bildschirmfoto stehen Beispielpreise; echte Preise kommen aus App Store Connect.

**Warum so:**
- Projekt-Regel „ehrliche Bezahlseite“ und Apple-Regeln: Preis, Zeitraum, erste Abbuchung und Kündigung sichtbar.
- Klagen beim Marktführer: „no indication … that it was subscription based“ (App Store) → bei Kilovia steht vorher, was gratis bleibt.
- Am 15.12. gegen den Design-Standard geprüft: besteht (Pillenknopf, weißer Grund, feine Ränder).
- Blindprüfung 16.12.: eine weitere Karte liegt unter dem Knopf angeschnitten (sichtbar im Foto) – das liegt im gemeinsamen App-Kern, den Kilovia nicht
  ändern darf; als Wunsch an den Kern gemeldet.

**Annahmen:** Jahresabo als Vorauswahl ist fair, weil es pro Monat günstiger ist und das auch dasteht.

**Alternativen** (alle im App-Kern fertig):
- **Vergleichstabelle Gratis gegen Abo**: besser, wenn Nutzer die Gratisgrenze besonders genau sehen sollen.
- **Ruhig wie eine Apple-Seite** („calm“): kurze Liste, erste Abbuchung und „was gratis bleibt“ über den Abos. Besser, wenn es noch zurückhaltender wirken soll.
- **Farbiger Kopf mit Kacheln** („spotlight“): auffälliger; passt weniger zum leichten Stil.
- Keine Entwurfsbilder in `entwuerfe/bilder/` (die Bezahlseite gehört dem Kern).

**Vorbereitet:** **Ja, als Schalter vorhanden.** Der Aufbau der Bezahlseite lässt sich im App-Rezept mit einer Zeile wechseln. Dauer etwa **30 Minuten**
plus neue Bildschirmfotos.

---

## Was bewusst (noch) nicht drin ist
- Vergleich Fahrtenbuch gegen 1-%-Regel (geplant unter „Mehr“, mit offen gezeigten Annahmen).
- Österreich-Regeln, CarPlay, Teams/Firmen, Webzugang, Bluetooth-Plakette (Teams, Web und Plakette bewusst weggelassen).
- Zurückspielen einer Sicherungsdatei.

## Quellen in diesem Ordner
`LEITBILD.md`, `RECHERCHE.md`, `VIDEO_AUSWERTUNG.md`, `SOLL.md`, `APP.md`, `STORE.md`, `UEBERGABE.md`, `marke/abstimmung-name.md`,
`entwuerfe/bewertung.md`, `entwuerfe/abstimmung.md`, `entwuerfe/v2/abstimmung-v2.md`, `entwuerfe/v2/theme.md`, `entwuerfe/blindtest-2026-12-16.md`.
Entscheidungsweg: `koordination/entscheidungen/fahrtenbuch.md` (Zweig `cznay1`).
