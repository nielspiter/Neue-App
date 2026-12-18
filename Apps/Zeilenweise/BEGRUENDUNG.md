# ManuLinea – Begründung je Bildschirm, mit Alternativen

Stand 18.12.2026 · Konto 1, Chat „1 App-Programmierung › Übersetzer“ · Zweig `claude/uebersetzer-leitbild` · Entscheidungsweg: `koordination/entscheidungen/uebersetzer.md` (Zweig `claude/project-thread-cznay1`)

So ist diese Seite gebaut: Je Bildschirm das Bild der gewählten Fassung (aus der Testversion, `docs/screenshots/`), wozu der Bildschirm da ist,
warum diese Lösung, welche Annahmen drinstecken, und die Alternativen als Bilder (`entwuerfe/bilder-uv/`, im heutigen Stil „UV-Licht“ neu gezeichnet;
die gleichen Entwürfe im alten Stil liegen in `entwuerfe/bilder/`). Bildnamen: `<Bildschirm>-1` = so macht es der Marktführer (iTranslate, wird nie gebaut),
`-2` = gewählt, `-3 … -5` = eigene Alternativen. Punkte aus `entwuerfe/bewertung.md` (A schnell 25 · B lesbar 20 · C ehrlich 15 · D vertraut 10 · E eigenständig 20 · F baubar 10).

Wenn Sie etwas anders wollen: einfach sagen „bei Bildschirm X die Alternative Y“. Was schon vorbereitet ist, steht je Abschnitt unter „Vorbereitet“.

---

## A. Die ganze App

| Punkt | Gewählt | Warum | Alternativen (wann besser) |
|---|---|---|---|
| **Nische** | Alte Handschrift lesen und übersetzen (Kurrent, Sütterlin, Kirchenbuch-Latein, Feldpost) | Apple Übersetzen ist gratis und die Kategorie voll (Apple-Regel 4.3). Alte Schrift liest weder Apple noch iTranslate; das Spezialwerkzeug Transkribus ist ein Web-Programm für Archive und übersetzt nicht. Briefe von Behörden (Briefklar) und Speisekarten (Menüwahl) sind im Portfolio schon belegt. | Reise-Übersetzer (wäre 4.3-gefährdet) · Übersetzer für Gebärden/Zeichen (Daten fehlen) |
| **Name** | **ManuLinea** (lat. *manus* Hand + *linea* Zeile), Untertitel „Alte Handschrift lesen“ | Einziger Name unter den ersten 3 bei Claude, Astra und blindem Zweitbewerter; keine Kollision gefunden; in allen 8 Sprachen sprechbar (`marke/abstimmung-name.md`). | Kurrento (nur im deutschen Raum verständlich) · TintaLuma (Astras Platz 1, vage) · Ductus (klingt nach Medizin) |
| **Logo** | K1b: weiße Karte mit Handschriftzeile, darunter zwei weiße Abschrift-Blöcke, auf UV-Orchidee (`marke/logo/claude-3b-zeile-abschrift.svg`) | Blind Platz 1 (25/30), bei 40 px am klarsten; Verbesserung K1→K1b zeigt die Markenidee „Original ↔ Abschrift“. Astras Logo-Runde kam wegen leerem Guthaben nicht zustande (Inhaber 17.12.: spielt keine Rolle). | K4 Klammer Original↔Abschrift (23/30, inhaltlich am klarsten, klein zu kleinteilig) · K5 Lineal (22/30). Alle auf `marke/logo/tafel-blind.png`. |
| **Grundstil** | „UV-Licht“: Weiß/kühles Hellgrau, weiße Karten mit feiner Linie, SF Pro, SF Mono nur für Abschrift und Zahlen, eine Akzentfarbe UV-Orchidee #A3229E | Projektstandard Design (leicht wie Cal AI, kein Beige/Papier, keine Serifen). Idee: Archive lesen verblasste Tinte unter UV-Licht – die App ist das Licht. Lila-Pink ist im Stilregister frei; iTranslate ist blau. | Frühere 5 Grundstile (`entwuerfe/bilder/stil1–5.jpg`: Mikrofilm, Lichttisch, Feldpost, Urkunde, Druckbogen) – alle wegen Projektstandard verworfen. Untervarianten Akzent: Kobaltblau (näher am Marktführer), Petrol (Astras Zweitfarbe). |
| **Bezahlmodell** | 3 Seiten gratis vor jeder Bezahlseite · Monat 6,99 € / Jahr 39,99 € (7 Tage gratis, bis 300 Seiten im Monat) · Paket 100 Seiten 9,99 € ohne Abo · kein Wochenabo | Häufigste Klage beim Marktführer: Abo-Sperren und Preiserhöhungen. Familienforscher lesen in Schüben, Erben oft nur einmal eine Kiste – dafür das Paket. Unter iTranslate (9,99 $/Monat). | Nur Pakete (ehrlicher für Einmal-Nutzer, weniger planbar) · Jahr 29,99 € (mehr Abschlüsse, Kosten je Seite ungemessen) |
| **Datenweg** | Foto geht nach Zustimmung verschlüsselt über unseren Vermittler an OpenAI und wird nicht gespeichert; Mappe, Ergebnisse, Wörterbuch nur auf dem iPhone, kein Konto | Lesen alter Schrift braucht ein großes Bildmodell (Kernfunktion, Inhaber 14.12.). Alles andere bleibt lokal. | Anthropic als Anbieter (per `PROVIDER` umschaltbar, ohne App-Änderung) · Erkennung auf dem Gerät (für Kurrent heute zu schwach) |
| **Sprachen** | DE, EN, FR, ES, IT, PT, NL, PL, Auswahl unter „Ich“, sofort wirksam | Projektregel; US-Amerikaner mit deutschen Vorfahren sind eine Hauptgruppe. | – |

Vorbereitet für schnelle Wechsel: alle Farben und Schriften nur in `Sources/Style.swift` (anderer Grundstil = Austausch dieser Datei), Aufbau-Bausteine des Kerns
über `LayoutVariants` (Menüleiste, Bezahlseite, Analyse-Moment), Anbieter im Proxy über `PROVIDER`.

---

## 1. Lesen (Start)
<img src="../../docs/screenshots/Zeilenweise-3-start.jpg" width="260"> <img src="../../docs/screenshots/Zeilenweise-0-start-leer.jpg" width="260">

**Nutzerziel:** Dort weiterlesen, wo man aufgehört hat – und sehen, wie gut die Seite lesbar war.

**Warum so:** Der Marktführer öffnet mit einem leeren Eingabefeld (Alltags-Übersetzer). Unsere Nutzer arbeiten sich durch Briefe, oft über Tage; deshalb zeigt der Start
die zuletzt gelesene Seite mit dem **Lesbarkeits-Lineal** (ein Segment je Zeile: sicher / unsicher / unlesbar – mit Muster, nicht nur Farbe), drei Zeilen mit
Bildstreifen und „Weiterlesen ab Zeile …“. Beim ersten Start steht statt leerer Fläche ein Beispiel. 96 Punkte, blinder Zweitprüfer und Astra einig.
Neu am 18.12. nach Blindtest: Platz unter dem schwebenden Knopf „Fotografieren“, damit die Liste nicht verdeckt wird.
**Annahmen:** Nutzer kommen meist zurück, um weiterzulesen (nicht, um sofort neu zu fotografieren) – der Foto-Knopf bleibt trotzdem immer sichtbar.

**Alternativen:**
| Bild | Variante | Punkte | Wann besser |
|---|---|---|---|
| <img src="entwuerfe/bilder-uv/1-3.jpg" width="150"> | 1-3 Regal der Seiten (große Foto-Kachel, Seitenliste) | 81 | wenn viele Nutzer viele kurze Seiten haben statt langer Briefe |
| <img src="entwuerfe/bilder-uv/1-4.jpg" width="150"> | 1-4 Faksimile mit Randlineal (Seite im Ganzen) | 76 | wenn das Original-Erlebnis wichtiger ist als schnelles Lesen |
| <img src="entwuerfe/bilder-uv/1-1.jpg" width="150"> | 1-1 Marktführer (Eingabefeld) | 55 | nie – nur zum Vergleich |

**Vorbereitet:** Personen-Reiter unten lassen sich mit einer Zeile (`shelf` in `HomeView.swift`) ausblenden (Untervariante „ruhiger Start“, vom Blindtest 18.12. vorgeschlagen).

## 2. Fotografieren
<img src="../../docs/screenshots/Zeilenweise-3-zustimmung.jpg" width="260">

**Nutzerziel:** Eine ganze Briefseite (bis 4 Seiten) scharf aufnehmen und in höchstens 3 Tipps zum Ergebnis kommen.
**Warum so:** Live-Übersetzung im Kamerabild (Marktführer) funktioniert bei alter Schrift nicht – es braucht die ganze Seite. Kern-Kamera mit Seitenrahmen und
Fächern für Seite 1–4 (Entwurf 2-2, 93 Punkte). Vor dem ersten Foto die Zustimmung zur KI-Auswertung (Pflicht, Kern-Baustein, Wortlaut ehrlich: Empfänger OpenAI).
**Annahmen:** Gute Ergebnisse brauchen eine gerade, helle Aufnahme; Hinweise dafür kommen vom Kern.

| Bild | Variante | Punkte | Wann besser |
|---|---|---|---|
| <img src="entwuerfe/bilder-uv/2-4.jpg" width="150"> | 2-4 Kontaktbogen nach der Aufnahme | 78 | bei langen Briefen mit vielen Seiten, die man umsortieren muss |
| <img src="entwuerfe/bilder-uv/2-3.jpg" width="150"> | 2-3 Zeilenraster-Sucher | 76 | wenn sich zeigt, dass schiefe Fotos die Erkennung stark verschlechtern |

**Vorbereitet:** Rahmen-Art und Analyse-Moment sind Kern-Schalter (`LayoutVariants`); Zustimmung ist ein gemeinsamer Kern-Baustein (für alle Apps gleich).

## 3. Ergebnis zeilenweise (Markenzeichen)
<img src="../../docs/screenshots/Zeilenweise-4-ergebnis.jpg" width="260"> <img src="../../docs/screenshots/Zeilenweise-8-ergebnis-dunkel.jpg" width="260">

**Nutzerziel:** Jede Zeile verstehen und selbst prüfen können, was dasteht.
**Warum so:** Der Marktführer zeigt Quelltext und Übersetzung als zwei Blöcke – bei alter Schrift kann man so nicht nachprüfen. Bei uns steht über jeder Lesung der
**Bildstreifen der Originalzeile**, darunter buchstabengetreu · heute · Übersetzung; jede Ebene abschaltbar; unsichere Wörter gepunktet mit „?“. 92 Punkte,
alle drei Bewerter einig. Bei Latein heißt die mittlere Ebene „Aufgelöst“ (Astra). Unten: Vorlesen, Kopieren, PDF, In Mappe.
**Annahmen:** Das KI-Modell liefert Zeilen-Positionen genau genug für die Bildstreifen (Probe mit echten Seiten steht aus, Hürde H3).

| Bild | Variante | Punkte | Wann besser |
|---|---|---|---|
| <img src="entwuerfe/bilder-uv/3-4.jpg" width="150"> | 3-4 Großdruck: eine Zeile je Blick | 75 | für Nutzer mit sehr großer Schrift / schlechten Augen |
| <img src="entwuerfe/bilder-uv/3-3.jpg" width="150"> | 3-3 Parallel-Ausgabe in zwei Spalten | 72 | auf dem iPad oder für den Ausdruck |

**Vorbereitet:** Ebenen-Schalter (Original / Heute / Übersetzung) sind schon eingebaut – eine Untervariante „nur heute + Übersetzung“ ist ein Standardwert in `ReadingView`.

## 4. Wort-Detail
<img src="../../docs/screenshots/Zeilenweise-4b-wort.jpg" width="260">

**Nutzerziel:** Bei einem unsicheren Wort selbst entscheiden: Ausschnitt groß ansehen, Lesarten vergleichen, eine nehmen oder eigene eintragen.
**Warum so:** Ehrlichkeit statt stiller Fehler (Kernversprechen). Ausschnitt oben, darunter Lesarten mit Sicherheits-Stufe und „nehmen“, dann der alte Begriff erklärt
(z. B. Hufner). 96 Punkte. 18.12. nach Blindtest verbessert: Ausschnitt passt sich der Zeilenhöhe an (kein leeres graues Feld mehr), Hinweis „mit zwei Fingern
vergrößern“ steht darunter statt über der Schrift, Sicherheits-Wort bricht nicht mehr um.
**Annahmen:** Nie eine Lesart erzwingen; wenn nur eine Lesart da ist, nur eine zeigen.

| Bild | Variante | Punkte | Wann besser |
|---|---|---|---|
| <img src="entwuerfe/bilder-uv/4-5.jpg" width="150"> | 4-5 Gleiche Hand, andere Stellen (dasselbe Wort an anderen Stellen der Seite) | 81 | sobald das Modell Wort-Positionen liefert – stärkster Beleg für Profis |
| <img src="entwuerfe/bilder-uv/4-3.jpg" width="150"> | 4-3 Blatt über der Zeile | 80 | wenn Nutzer den Zusammenhang der Zeile nicht verlieren wollen |

## 5. Mappe
<img src="../../docs/screenshots/Zeilenweise-5-mappe.jpg" width="260">

**Nutzerziel:** Seiten nach Person ordnen und die Lebensdaten für den Stammbaum herausholen.
**Warum so:** Familienforscher denken in Personen, nicht in einem Verlauf (Marktführer: Verlauf + Stern). Personen-Reiter, darunter Namen & Daten
(Taufe, Heirat, Tod mit Ort, Quelle, „?“ bei erschlossenem Datum) zum Kopieren, dann die Seiten mit ihrem Lineal. 92 Punkte.
Zeichen ~ (Taufe), ⚭ (Heirat), † (Tod) sind die üblichen Zeichen der Ahnenforschung – bewusst beibehalten, obwohl der Blindtest „~“ unklar fand; das Wort steht daneben.
Gleiche Namen werden nie automatisch zu einer Person verschmolzen (Astra).
**Annahmen:** Personen trägt der Nutzer selbst ein bzw. bestätigt sie.

| Bild | Variante | Punkte | Wann besser |
|---|---|---|---|
| <img src="entwuerfe/bilder-uv/5-3.jpg" width="150"> | 5-3 Zeitstrahl eines Lebens | 82 | wenn eine Person viele Seiten hat (ganzer Lebenslauf) |
| <img src="entwuerfe/bilder-uv/5-5.jpg" width="150"> | 5-5 Nach Dokumentart (Briefe, Kirchenbuch, Rezepte) | 75 | für Erben, die eine Kiste sortieren und keine Personen pflegen |

## 6. Wörterbuch alter Begriffe
<img src="../../docs/screenshots/Zeilenweise-6-woerterbuch.jpg" width="260">

**Nutzerziel:** Einen alten Beruf, ein Maß, eine Krankheit oder ein Kirchenbuch-Kürzel nachschlagen – offline.
**Warum so:** Nachschlagewerk statt Satz-Kacheln (Marktführer). Oben „In Ihren Seiten gefunden“ (Astras Vorschlag statt Daumenindex A–Z, spart Breite),
Suche, vier Bereiche, Einträge mit alten Schreibweisen, Bedeutung und „heute“. 40 Begriffe in 8 Sprachen. 93 Punkte (Daumenindex-Fassung), Blindtest 18.12.: 8/10.
**Annahmen:** 40 Begriffe reichen für den Start; Ausbau nach Rückmeldungen.

| Bild | Variante | Punkte | Wann besser |
|---|---|---|---|
| <img src="entwuerfe/bilder-uv/6-3.jpg" width="150"> | 6-3 Kürzel-Tafel mit Schriftbild | 82 | für Kirchenbuch-Leser (Kürzel wie „cop.“, „bapt.“ in Handschrift) – Kandidat als zusätzlicher Bereich |
| <img src="entwuerfe/bilder-uv/6-4.jpg" width="150"> | 6-4 Umrechner für alte Maße | 76 | bei alten Rezeptheften und Kaufverträgen |

## 7. Ich
<img src="../../docs/screenshots/Zeilenweise-7-ich.jpg" width="260">

**Nutzerziel:** Zielsprache und App-Sprache wählen, Gratis-Seiten sehen, Daten und Zustimmung im Griff haben.
**Warum so:** Formblatt mit Randspalte statt Pro-Banner (Marktführer). Zielsprache und 8 App-Sprachen als Tasten (ein Tipp, sofort wirksam),
Gratis-Seiten als Kästchen, ein Satz zum Datenweg mit „Zustimmung zurücknehmen“. 92 Punkte. **18.12. geändert:** Preistabelle herausgenommen
(Astra und Blindtest: „ruhiger“, Preise gehören auf die Bezahlseite); der Satz „Kein Wochenabo, jederzeit kündbar“ und „Angebote ansehen“ bleiben.

| Bild | Variante | Punkte | Wann besser |
|---|---|---|---|
| <img src="entwuerfe/bilder-uv/7-3.jpg" width="150"> | 7-3 Seiten-Konto (Verlauf der verbrauchten Seiten) | 81 | wenn viele das 100-Seiten-Paket kaufen und den Stand sehen wollen |
| <img src="entwuerfe/bilder-uv/7-5.jpg" width="150"> | 7-5 Brief an den Nutzer (alles in Sätzen) | 78 | für sehr unerfahrene Nutzer |
| <img src="entwuerfe/bilder/7-2.jpg" width="150"> | 7-2 mit offenen Preisen (bisherige Fassung) | 92 | wenn Ehrlichkeit beim Preis stärker zählen soll als Ruhe – Rückbau = 3 Zeilen in `MeView.swift` |

Untervariante (Blindtest 18.12.): App-Sprache als eine Zeile mit Auswahlliste statt 9 Tasten – ruhiger, aber ein Tipp mehr. Nicht umgesetzt, weil die Tasten für die
Zielgruppe schneller sind.

## 8. Bezahlseite
<img src="../../docs/screenshots/Zeilenweise-7-bezahlseite.jpg" width="260"> <img src="../../docs/screenshots/Zeilenweise-bezahlseite-groesste-schrift.jpg" width="260">

**Nutzerziel:** Verstehen, was es kostet und was man bekommt – ohne Trick.
**Warum so:** Kern-Bezahlseite in der Ausführung „Vergleich“ (Gratis gegen Abo), Jahr vorgewählt mit 7 Tagen gratis, Monat und 100-Seiten-Paket daneben.
**18.12. geändert:** Überschrift „Weiterlesen, Seite für Seite“ statt „ohne Grenze“ und „300“ statt „∞“ in der Vergleichstabelle – das Abo hat eine faire
Obergrenze von 300 Seiten im Monat, „unbegrenzt“ wäre unehrlich (Astra, Messlatte). Der Satz „Beispielpreise, nur für Bildschirmfotos“ erscheint nur in den
Bildschirmfotos, nicht in der App.
**Alternativen:** Kern-Ausführungen der Bezahlseite (`LayoutVariants`): Liste der Vorteile ohne Vergleich · Karten nebeneinander. Gewählt „Vergleich“, weil der
Unterschied gratis/Abo bei uns klein ist (Lesen, Lesarten, Mappe sind auch gratis) und das ehrlich zeigt.

## 9. Begrüßung und Zielsprache
<img src="../../docs/screenshots/Zeilenweise-1-begruessung.jpg" width="260"> <img src="../../docs/screenshots/Zeilenweise-1-zielsprache.jpg" width="260">

**Nutzerziel:** In zwei Schritten verstehen, was die App tut, und die eigene Sprache wählen. **Warum so:** Kurz (2 Fragen), Beispielbild echter Kurrent-Zeilen, dann direkt zur
ersten Seite („straightToScan“) – keine Bezahlseite vor dem ersten Ergebnis. **Alternative:** längerer Fragebogen (Schriftart, Zweck) – nicht nötig, das Modell erkennt die Schrift selbst.

---

## Prüfungen
- Blinde Zweitbewertung der Entwürfe (14.12.): 7/7 Bildschirme einig, Urteil „Agentur“, Graustufen „klar andere App“ (`entwuerfe/abstimmung.md`).
- Astra Runde 2 (15.12.): gleicher Aufbau auf 7/7; inhaltliche Punkte eingebaut.
- Blindtest der gebauten App (18.12., Claude-Unter-Agent, Cal-AI-Bezug): (a) teilweise leicht, (b) überwiegend menschlich, (c) keine Kopie von Apple/iTranslate;
  Noten Start 6, Ergebnis 7, Wort 4, Mappe 7, Wörterbuch 8, Ich 5, Bezahlseite 6. Behoben: Wort-Ausschnitt, Umbruch, verdeckte Listen, Preistabelle in „Ich“, „unbegrenzt“.
  Nicht in unserer Hand (Kern, für alle Apps gleich): Zustimmungsseite wirkt „nach Vorlage“, Anrede „du“ im Kern gegen „Sie“ in der App – als Hinweis an den Kern gemeldet.
