# Vermarktungsweg („Funnel“) der Marktführer nachbauen – Projektwissen

Stand 18.12.2026, Zugang 1. Auftrag des Inhabers (18.12.2026, 14:03 Wien, per Bildschirmvideo eines Instagram-Reels):
„Diese Möglichkeit analysieren und für die App-Entwicklung nachbauen, für zukünftige Projekte, ins Projektwissen schreiben.“
Gilt für alle Apps. Ergänzt `docs/SCHLEIFE.md` Schritt 1 („Markt lesen“), ersetzt nichts.

Quellen: Reel von christopher_thanisch (Instagram, angesehen 18.12.2026); Werkzeug REM
https://github.com/dansugc/reverse-engineer-marketing (MIT-Lizenz, Stand 18.12.2026 gelesen); Beispielbericht Cal AI
daraus, abgelegt als `calai.app-rem-beispiel-2026-12-18.md` in diesem Ordner (Datenstand Oktober 2026).

---

## 1. Was das Video zeigt – zwei Ebenen

**Ebene A: Das Werkzeug.** Ein kostenloses Programm (REM, „Reverse Engineer Marketing“). Man gibt eine Firmen- oder
App-Store-Adresse ein, es sammelt alle öffentlich sichtbaren Spuren der Vermarktung und schreibt daraus eine Anleitung
zum Nachmachen. Im Video an Cal AI gezeigt: Ergebnis ist ein „Funnel-Playbook“ in vier Stufen:
1. Anzeigen: Formate und Aufhänger (z. B. UGC-Video, „Vorher/Nachher“, Instagram)
2. Landingpage: Aufbau
3. App Store: Bildschirmfotos
4. Testphase und Preis

**Ebene B: Das Reel selbst ist ein Funnel.** Aufbau in 56 Sekunden:
| Sekunde | Baustein | Zweck |
| --- | --- | --- |
| 0–3 | Aufhänger „Vibe code das 30-Mio.-Marketing-Team von Cal AI“ | Neugier, große Zahl |
| 3–12 | Beweis: Zeitungsausschnitt TechCrunch (2 Teenager, 15 Mio. Downloads, 30 Mio. $ Jahresumsatz), Übernahme durch MyFitnessPal | Glaubwürdigkeit durch fremde Quelle |
| 12–35 | Kostenloses Werkzeug, Vorführung in Claude („Analysiere den Funnel von Cal AI“) | Zeigen statt behaupten |
| 35–48 | Ergebnis: Playbook in vier Stufen, Knopf „Für dein Angebot nutzen“ | Nutzen sichtbar |
| 48–52 | Preisanker: „Früher Marketing-Agentur: Tausende €“ | Wert hoch, Preis null |
| 52–56 | Handlungsaufruf „Kommentiere SPION“ | Kommentar löst automatisch eine Direktnachricht mit dem Link aus |

Das Kommentar-Schlüsselwort ist der eigentliche Funnel des Erstellers: Jeder Kommentar steigert die Reichweite des
Reels, die automatische Direktnachricht (üblich über Dienste wie ManyChat) baut eine Kontaktliste auf. Die
Bildunterschrift („MyFitnessPal kauft dich nicht, weil du einen …“) bricht absichtlich ab, damit man aufklappt.

## 2. Der Vermarktungsweg von Cal AI (Beleg: REM-Beispielbericht, Datenstand Okt. 2026)

Kurzurteil des Berichts: eine Dauer-Maschine aus Meta-Videoanzeigen (692 aktiv, alle Video, fast alle direkt in den
App Store), die eine 3-Tage-Testphase hinter dem Versprechen „Foto rein, Kalorien raus“ verkauft, dazu eine sehr große
Bewertungsbasis im App Store (371.236 Bewertungen, 4,8 Sterne).

| Stufe | Was Cal AI macht | Beleg im Bericht |
| --- | --- | --- |
| Anzeige | 894 Anzeigen in der Meta-Bibliothek, 692 aktiv, Stichprobe 61/61 Video; Gewinner liefen 184–185 Tage mit 10–12 Varianten; zwei Fassungen parallel: Funktion („AI Counts Your Food For You“, Knopf Download) und Angebot („Limited Time Free Trial“, Knopf Mehr erfahren) | E22 |
| Landingpage | Spielt kaum eine Rolle: 60 von 61 Anzeigen führen direkt in den App Store. Webseite = ein Satz „Track your calories with just a picture“, Testphasen-Knopf, Belege (5 Mio. Nutzer, Influencer) | E1, E22 |
| App Store | Ein einziges Versprechen überall gleich: Anzeige, Webseiten-Überschrift, Store-Untertitel | E1, E9, E13 |
| Testphase + Preis | Fragebogen zuerst (Plan erstellen), dann harte Bezahlschranke vor dem ersten Ergebnis, 3 Tage gratis; später Erstattungs-Links auf der Startseite (Beschwerden abfangen) | E6, E9, E18 |
| Nebenkanäle | Blog mit ~100 Antwort-Artikeln (Suchmaschine), Influencer, Instagram als Vertrauensanker; Reddit: keine eigene Präsenz, dort rankt die Kritik an der Genauigkeit | E10, E16, E17, E20 |

Was davon für uns zählt, steht in Abschnitt 4.

## 3. Wie das Werkzeug arbeitet (zum Nachbauen)

Ablauf (laut Repo `README.md`, `src/`):
1. Webseite lesen: verlinkte Kanäle, Apps, Personen finden.
2. Sammler parallel: Anzeigen-Bibliotheken (Meta, Google, LinkedIn; Apple Search Ads nur EU), Tracking-Pixel,
   Sitemap und Suchmaschine, Wayback Machine (wie sich Überschrift und Knopf über die Jahre geändert haben),
   App Store / Google Play, soziale Kanäle, Reddit, Hacker News, Gründer.
3. Beweisbündel: jede Beobachtung mit Adresse (`E1`, `E2` …), Unbekanntes ausdrücklich als „unbekannt“ mit Prüf-Link.
4. Feste Bewertungstabelle ohne KI (Kanal: aktiv/ruhend/keiner, Stärke 0–3).
5. Bericht durch ein Sprachmodell aus festen Vorgaben (`harness/`), danach Prüfung: jede Aussage hat einen Beleg,
   keine erfundenen Werbeausgaben.

Bedienung: `npx reverse-engineer-marketing <adresse>` (Node 22). Schalter: `--no-ai` (nur Belege, kein Bericht),
`--only paid,social,seo`, `--out <ordner>`, `--json`. Ergebnis: `report.md`, `report.html`, `evidence.json`.
Auch als MCP-Werkzeug für Claude Code (`claude mcp add reverse-engineer-marketing -- npx -y reverse-engineer-marketing mcp`).

Kosten und Grenzen:
- Ohne Schlüssel kostenlos: Webseite, Pixel, Sitemap, Wayback, App Stores, Apple Search Ads (EU), Hacker News.
- Anzeigen-Bibliotheken, soziale Kanäle, Reddit nur mit Schlüssel von Scrape Creators (25–50 Guthabenpunkte je Lauf,
  Deckel 50). **Kostet Geld → nur mit Ja des Inhabers** (bündeln in `koordination/FUER_NIELS_AM_ENDE.md`).
- TikTok- und X-Anzeigen sind nicht öffentlich. Werbeausgaben und Besucherzahlen schätzt das Werkzeug bewusst nicht.
- Das Repo wirbt stark für die Firma des Autors (UGC-Clips). Das ist Werbung, kein Teil des Werkzeugs.
- Die Cloud-Arbeitsumgebung der Zugänge darf fremde Seiten meist nicht abrufen. Ausführen daher in GitHub Actions
  (Internet vorhanden) oder auf dem Mac des Inhabers, nicht in der Sitzung.

## 4. Nachbau für unsere Apps: Schritt „Vermarktungs-Röntgen“

Gilt in jeder App beim Schleifen-Schritt 1 (Markt lesen), einmal vor dem Soll-Konzept und dann alle 30 Tage.

**4.1 Erheben**
- Je App den Marktführer und Nr. 2/3 (dieselben wie im Leitbild / Vorlagen-Blatt) durch REM laufen lassen, zuerst
  `--no-ai` (kostenlos). Ablage: `docs/branche/vermarktung/<App>/<domain>-<JJJJ-MM-TT>/` (`evidence.json`, `report.md`).
- Den Bericht schreibt Claude selbst aus `evidence.json` (kein Extra-Geld), Vorgaben wie REM: jede Aussage mit Beleg,
  Unbekanntes als Prüfauftrag.
- Was REM nicht sieht (Anzeigen-Videos, Bezahlseite, Fragebogen), kommt aus den vorhandenen Leitbild-Videos
  (`docs/leitbild/videos/`) und den Store-Seiten.

**4.2 Auswerten: ein Blatt „Vermarktungsweg“ je App in `Apps/<Name>/SOLL.md`** mit den vier Stufen des Videos:
| Stufe | Marktführer macht (Beleg) | Wir übernehmen | Wir machen bewusst anders (Grund) |
| --- | --- | --- | --- |
| 1 Anzeigen / Inhalte: Format, Aufhänger, Knopf | | | |
| 2 Landingpage: Überschrift, Knopf, Belege | | | |
| 3 App Store: Untertitel, Bildschirmfoto 1–3, Reihenfolge | | | |
| 4 Testphase + Preis: Fragebogen, Zeitpunkt Bezahlseite, Dauer, Abo-Arten | | | |

**4.3 Übertragbare Grundsätze (aus Cal AI belegt)**
1. **Ein einziges Versprechen**, wortgleich in Store-Untertitel, Bildschirmfoto 1, Webseiten-Überschrift und jeder
   Anzeige (E1, E9, E22). Je App diesen einen Satz in `APP.md` festschreiben.
2. **Bildschirmfotos zeigen den magischen Moment** (Foto → Ergebnis), nicht Menüs.
3. **Video zuerst**: Wenn später geworben wird, nur kurze Hochkant-Videos; mehrere Fassungen gleichzeitig, das
   Versprechen bleibt gleich, getestet wird das Video.
4. **Direkt in den Store** statt über eine Webseite; die Webseite ist nur Vertrauensanker (Datenschutz, Hilfe, FAQ
   „Wie kündige ich die Testphase?“).
5. **Antwort-Inhalte für die Suche**: Fragen der Nische ehrlich beantworten (Hilfe-Artikel gibt es in den Apps schon,
   als Webseite wiederverwenden).
6. **Die Schwäche des Marktführers besetzen**: Bei Cal AI ist es die Genauigkeit (Reddit-Kritik rankt bei Google) →
   ehrliche Genauigkeits-Seite mit Spanne und Sicherheitsstufe (haben wir im Kern: `Components/Trust.swift`).

**4.4 Schutzfilter (nicht verhandelbar, eigene Regeln gehen vor)**
- Keine harte Bezahlschranke vor dem ersten Ergebnis: bei uns Bezahlseite nach dem ersten Ergebnis
  (`docs/branche/funktionen/GainPlate.md`, Kern-Runde 1), Messlatte A3 (Preis, Zeitraum, Testphase, Abbuchungstag).
- Keine erfundenen oder gekauften Belege („5 Mio. Nutzer“, Influencer-Streifen nur mit echten, bezahlten Partnern und
  Kennzeichnung), keine Countdown-„Nur heute“-Angebote ohne echte Frist.
- Jede Bezahlseite und jeder Werbetext vor dem Einsatz durch die Prüfung „dark-pattern-check“ (Skill
  `marketing-psychology:dark-pattern-check`, wenn verfügbar) oder eine gleichwertige Prüfliste.
- Nichts im Namen des Inhabers veröffentlichen (Reels, Kommentare, Anzeigen, Reddit), nichts Kostenpflichtiges ohne
  sein Ja. Werbung zunächst keine (`docs/PROJEKTWISSEN.md`) – vorbereitet wird trotzdem alles, damit es beim Ja
  sofort losgehen kann.

**4.5 Eigener Funnel wie im Reel (vorbereiten, Start nur mit Ja des Inhabers)**
Kurzvideo mit Aufhänger → Beweis → Vorführung der App → Ergebnis → Handlungsaufruf „Kommentiere <WORT>“ → automatische
Nachricht mit Store-Link. Je App: drei Aufhänger, ein Drehbuch, ein Schlüsselwort. Das ist Arbeit für die Zeit nach
TestFlight.

## 5. Erste Anwendung: GainPlate

GainPlate hat den Schwerpunkt Aufbauen/Halten (`Apps/GainPlate/STORE.md`), Cal AI vor allem Abnehmen. Folgerungen,
vorläufig bis zum eigenen Lauf:
- Ein Satz für alle Stellen festlegen (Vorschlag in der Art „Foto vom Teller – sehen, ob du genug isst“), in STORE.md,
  Bildschirmfoto 1 und künftiger Webseite gleich.
- Bildschirmfoto-Satz „Aufbauen“ prüfen: Steht der Foto-zu-Ergebnis-Moment auf Platz 1?
- FAQ „Testphase kündigen“ und Abbuchungstag sichtbar (Cal AI musste das nachträglich ergänzen, E18).
- Genauigkeits-Seite als Gegenstück zur Hauptkritik an Cal AI.
- Eigener REM-Lauf für calai.app (aktueller Stand nach der Übernahme) und die Nr. 2/3 aus `docs/branche/01-essen-ziele.md`.

## 6. Offene Arbeitspakete

Siehe `koordination/aufgaben/offen/MKT-0001-vermarktungs-roentgen.md`.
