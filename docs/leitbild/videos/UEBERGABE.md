# Übergabe: Hilfsmittel „Videos der Marktführer lesen“ (Projekt-id videos)

## AUFTRAG INHABER 28.12.2026: Testvideos wieder ansehen, Kostengrenze jetzt 280 $ (ersetzt die Antwort vom 14.12.)
Ausführen: Zugang 1 (nur dort liegt der Schlüssel für aiplatform.googleapis.com; Zugang 2 bekommt 401). Liste: `meinungen.md` (liegt sie noch nicht da, stellt Zugang 2 sie gerade fertig). Start:
`AUFTRAG_DATEI=meinungen.md BACKEND=vertex CAP_USD=280 PAR=6 python3 docs/leitbild/videos/werkzeug/lauf.py .`
Nie AI-Studio-Guthaben nachkaufen. Danach je App neue Kritik nach `koordination/werkzeuge/wettbewerb/WIRTSCHAFT.md` einordnen, in `koordination/leitstand/vorteile.json` ergänzen, `bau.py` ausführen, Leitstand aktualisieren.

## ANTWORT INHABER 14.12. ~23:10 Wien: Kostenbremse bleibt bei 250 $ (NICHT anheben). Keine weiteren bezahlten Auswertungen. Jetzt nur noch kostenlose Schritte: BILDSCHIRME.md/ZUSAMMENFASSUNG.md aus vorhandenen video-*.md (ohne Gemini-Aufrufe über der Bremse), Meldung „KATALOG <App>“. Selbstlauf danach abschalten (update_trigger enabled=false). Siehe koordination/SOLL.md Nachtrag 23:10.


## STAND 15.12.2026 ~14:15 UTC (Selbstlauf, Endphase)
- Kataloge 35/44 fertig. Claude-Wochengrenze Konto 1 seit ~04:30 UTC, frei ab 16.12. 10:00 UTC – danach restliche Kataloge (4 je Stunde) weiter.

## STAND 15.12.2026 ~00:40 UTC (Selbstlauf, Endphase)
- Keine bezahlten Läufe mehr (Inhaber 23:10). Kataloge BILDSCHIRME.md: 19 von 44 Ordnern fertig. Restliche schreibt Claude (Helfer je Ordner, Vorbild Wandklar),
  4 je Stunde, alphabetisch. Hinweis: Selbstlauf-Text sagt noch „lauf.py starten“ – NICHT tun (Umstellen des Auftrags brauchte Freigabe, kam nicht an).

## STAND 14.12.2026 ~19:30 UTC (Selbstlauf)
- 1391 Auswertungen; alle 44 ZUSAMMENFASSUNG.md neu (19:20 UTC). Neues Werkzeug werkzeug/bildschirme.py (BILDSCHIRME.md, Test Wandklar 23 Bildschirme);
  läuft je App bei 45 und 75 Videos (Geld fließt vor allem in Videos). werkzeug/recherche_zahlen.py füllt recherche.json. SPEC.txt liegt in werkzeug/.
- Kostenbremse rechnet über ganz kosten.csv (inkl. AI-Studio-Zeit): Schätzung ~175 $ von 250 $; echte Kosten ≈ halbe Schätzung.

## STAND 14.12.2026 ~18:45 UTC (Teil 3) – LÄUFT ÜBER CLOUD-GUTHABEN (geprüft)

- Weg: Vertex AI (heißt bei Google jetzt „Agent Platform API“), https://aiplatform.googleapis.com/v1/publishers/google/models/gemini-3.5-flash:generateContent,
  Kopfzeile x-goog-api-key (Proxy setzt Schlüssel ein). Schlüssel neu (14.12. ~18:25 UTC), gebunden an Dienstkonto
  ais-gemini-key-35630b604cae4ff@955197226310.iam.gserviceaccount.com mit Rolle „Agent Platform User“. Abrechnung über „My Billing Account“.
- lauf.py wählt selbst (BACKEND=auto: erst vertex, dann studio). AI Studio (Vorauszahlung) ist leer – NIE nachkaufen.
- Gesperrte Videos (403 „caller does not have permission“) sind fast alle dieselben wie früher (60 von 61) – normal.
- Kosten: kosten.csv zählt beim Vertex-Weg das „Nachdenken“ mit (Schätzung ~15 ct/Video), beim AI-Studio-Weg nicht (~11 ct). Echte AI-Studio-Rechnung:
  28,40 € für ~640 Videos ≈ 4–5 ct/Video. Inhaber schickt in 1–2 Tagen Bildschirmfoto der Cloud-Abrechnung; ist Vertex je Video deutlich teurer,
  BACKEND=studio (dann AI-Studio-Vorauszahlung nötig, nur mit Ja des Inhabers). Volles Nachdenken bleibt (Test: sparsam −21–25 % Inhalt).
- Hinweis Sicherheit: Teile des Schlüssels waren auf einem Bildschirmfoto im Chat; Niels später anbieten, den Schlüssel zu tauschen.

## (überholt) STAND 14.12.2026 ~18:20 UTC (Teil 3) – KORREKTUR: NICHT GELÖST

- Der AI-Studio-Weg lief nur ~18:00–18:10 UTC (67 Videos), dann bei jedem Aufruf 402 „Your prepayment credits are depleted“.
  Projekt „Apps“ ist mit „My Billing Account“ verbunden, rechnet aber per Vorauszahlung ab. Frage an Niels erneuert (Umstellung auf Nachzahlung).
  Selbstlauf trig_01MNwT8SwsbwUwdWWDEFcAvV prüft stündlich und startet lauf.py, sobald der Test nicht mehr 402 liefert. Die 539 abgelehnten Links bleiben offen (werden nachgeholt).

## (überholt) STAND 14.12.2026 ~19:35 UTC (Teil 3)

- Zugang geht: Projekt „Apps“ ist in AI Studio an „My Billing Account“ gebunden (Preisstufe 1, Nachzahlung). Weg =
  https://generativelanguage.googleapis.com/v1beta/openai/chat/completions mit „Authorization: Bearer proxy-injected“ (Proxy setzt Schlüssel ein).
  lauf.py steht jetzt standardmäßig auf BACKEND=studio. Vertex nimmt den AI-Studio-Schlüssel nicht (401) – nicht mehr benutzen.
- Lauf `ZIEL=45 CAP_USD=250 PAR=10` läuft (Protokoll im Arbeitsordner der Sitzung, Kosten in kosten.csv).
- 485 neue Links in nachsuche.md (Wozu „Nr. 2 …“/„Nr. 3 …“ bzw. Nr. 1–3 für Baukasten-Apotheke/-Friseur/-Kern). Suchgrenze 200 je Runde erreicht.
  LINKSUCHE ABGESCHLOSSEN (Stand 14.12. ~21:30 UTC, vierte Runde inkl. einmaliger Lücken-Nachsuche). Alle Apps haben Links für Nr. 2/3.
  Bleibende Lücken (YouTube hat nicht mehr; nicht erneut suchen): Curio 0, Parcel 2, FishVerify 3, What to Expect 4, The Pattern 6, Mela 6,
  BabyCenter 7, 2houses 2, Zutobi 5, TV Remote 0 (6 Ersatz), Folkerts-App 0 (11 Ersatz), Flightright 6, ClaimMoney 8, SleepScore 9, Glorify 9,
  CodeCheck 9, Open Food Facts 9, Flora Incognita 10, Geizhals 11, Ludex 11, Interior AI 11. Baukasten: WINAPO 10/45 (kaum öffentlich), awinta 3,
  ADG 0, Salonized 17/45 (meist NL), Shore 12. Weitere Linksuche nur auf ausdrücklichen Auftrag.
  Tipp: WebSearch mit allowed_domains ["youtube.com"] statt „site:“.

## STAND 14.12.2026 ~19:05 UTC (Teil 3)

- Zugang weiter blockiert. Test: Vertex v1/v1beta1 (3.5-flash, 2.5-flash, auch ?key=, Bearer, Projektpfad) → 401 „API keys are not supported“;
  generativelanguage → 401 API_KEY_SERVICE_BLOCKED. Frage an Niels: koordination/projektseite/fragen/videos-google-zugang.json (Weg A/B).
  Sobald „erledigt“: obigen curl testen, bei Erfolg lauf.py starten (BACKEND passend setzen: Weg A = AI-Studio-Endpunkt, Weg B = vertex).
- Inzwischen: Linksuche Nr. 2/3 je App + Apotheke-Software, Friseur-Software, Baukasten-Kern (siehe nachsuche.md).

## STAND 14.12.2026 ~18:45 UTC – ZUERST LESEN (Nachfolger)

**Auftrag (Inhaber, Dauerregel docs/LEITBILD_VERFAHREN.md „Dauerregel: Recherche, Bildschirm-Katalog, Designvorlagen, Name und Logo“):**
Variante C je App = 45 Videos Marktführer + 15 Nummer 2 + 15 Nummer 3 (alle Bildschirme), dazu BILDSCHIRME.md (Bildschirm-Katalog) und
ZUSAMMENFASSUNG.md je App. Gilt für alle 43 Apps und alle künftigen.

**Geld/Zugang – wichtig:**
- AI-Studio-Vorauszahlung (Projekt „Apps“, apps-517000) ist LEER (HTTP 402). Der Inhaber will dort NICHT nachladen.
- Sein Guthaben liegt im Google-Cloud-Rechnungskonto „My Billing Account“ (Cloud-Abrechnung, ca. 190–310 € Guthaben).
- Darum läuft Gemini ab jetzt über **Agent Platform API (Vertex AI)** im selben Projekt: aktiviert; API-Schlüssel (beginnt „AQ.“, an Dienstkonto
  ais-gemini-key-…@955197226310.iam.gserviceaccount.com gebunden) ist als Netzwerk-Secret der Umgebung hinterlegt:
  Host aiplatform.googleapis.com, Header x-goog-api-key, ohne Präfix (vom Inhaber am 14.12. ~18:40 UTC eingetragen).
- In der alten Sitzung wirkte das Secret noch nicht (401 „API keys are not supported“ = Platzhalter kam an). Neue Sitzung testen:
  `curl -s "https://aiplatform.googleapis.com/v1/publishers/google/models/gemini-3.5-flash:generateContent" -H "Content-Type: application/json" -H "x-goog-api-key: proxy-injected" -d '{"contents":[{"role":"user","parts":[{"text":"OK?"}]}]}'`
  Klappt es nicht: Modellname prüfen (Vertex-Liste), sonst Hinweis an den Inhaber über koordination/projektseite/fragen/ (nie send_message).

**Weiterarbeiten (Werkzeug docs/leitbild/videos/werkzeug/, Standard BACKEND=vertex):**
1. `ZIEL=45 CAP_USD=250 PAR=10 python3 -I docs/leitbild/videos/werkzeug/lauf.py .` – wertet alle offenen Links aus auftraege.md + nachsuche.md aus
   (81 wegen leerem Guthaben abgelehnte zuerst, dann 494 Marktführer-Links; Apps mit den wenigsten Videos zuerst). Kosten in kosten.csv
   (Bremse rechnet mit 2/12 $ je Mio.; tatsächlich lt. AI Studio ca. 5 Cent je Video).
2. Links für Nummer 2 und 3 (je 15) suchen: Vorlage /links3/alle.txt-Format = Ordner<TAB>Nr1<TAB>Nr2<TAB>Nr3 (Liste in dieser Datei unten) → Helfer mit
   WebSearch (youtube.com, nur echte Treffer) → `werkzeug/baue_nachsuche.py . <linkordner>` (braucht SPEC.txt) → Lauf mit ZIEL=75.
3. Je App ZUSAMMENFASSUNG.md (`werkzeug/zusammen.py . <Ordner>`) neu und BILDSCHIRME.md (Bildschirm-Katalog, noch zu schreiben: aus allen video-*.md
   je Bildschirm Name, Zweck, Inhalt oben→unten, Knöpfe, Weg dorthin, Unterschiede Nr. 1/2/3, Belege).
4. Nach jedem Schritt: VERLAUF.md, diese Datei, koordination/projektseite/projekte/videos.json, Meldung, Commit [skip ci].

**Nummer 2/3 je App:** Astrologie Co–Star|Nebula|The Pattern · Autolupe carVertical|CARFAX|AutoDNA · Bauchgefuehl Pregnancy+|What to Expect|BabyCenter ·
BibelGlaube YouVersion|Hallow|Glorify · Blattkunde PictureThis|PlantNet|Flora Incognita · Blutdruck SmartBP|Qardio|Blutdruck App (Folkerts) ·
Fundwert AntiqSnap|Curio|WorthPoint · Haltungscheck Hevy|Strong|Fitbod · Handfest Invoice Simple|Invoice2go|sevdesk · Hausakte CamScanner|Adobe Scan|Genius Scan ·
JagdKarte Jagdgefährte|onX Hunt|HuntStand · Kartenwert CoinSnap|Collectr|Ludex · Lichtprobe CapCut|VN|InShot · Lichtung Cleanup|CleanMyPhone|Clever Cleaner ·
MedizinWissen AMBOSS|UpToDate|Medscape · Mitschrift Otter|Plaud|Notta · Nachgefragt ChatGPT|Gemini|Copilot · Notenpult Simply Piano|Yousician|flowkey ·
Paketlotse pkge|Parcel|17TRACK · Rezeptheft ReciMe|Paprika|Mela · Rotstift Gauth|Photomath|Brainly · SchlafTagebuch Sleep Cycle|Pillow|SleepScore ·
Wegbuch Driversnote|MileIQ|Vimcar · Wohnidee Home AI|AI Decor/Interior AI|REimagine · Zutatenklar Yuka|CodeCheck|Open Food Facts · Zyklus Flo|Clue|Natural Cycles ·
Depotlupe TradingView|getquin|Parqet · Pendelplan OurFamilyWizard|TalkingParents|2houses · Monatsrest Finanzguru|YNAB|Money Manager · Verabredet Tinder|Hinge|Bumble ·
Wortfang Duolingo|Babbel|Busuu · Preiswacht idealo|Keepa|Geizhals · Heimtunnel NordVPN|ExpressVPN|Surfshark · Zeilenweise iTranslate|Google Übersetzer|Transkribus ·
Hausrunde Strava|Komoot|Runna · Schaltpult Universal TV Remote|TV Remote Universal Control|SmartThings · Vorfahrt theorie24|Fahren Lernen|Zutobi ·
Startbahn Flighty|Flightradar24|FlightAware · Mitklage Settlemate|ClaimMoney|Flightright · Fangbuch Fishbrain|Fishangler|FishVerify ·
Wandklar Schimmel-Apps|Testo Smart|Mold Busters · GainPlate Cal AI|MacroFactor|MyFitnessPal · Wiederwert Vinted|Kleinanzeigen|eBay.

**Stand Videos:** 576 ausgewertet (je App meist 10–15, Zyklus 28); Wiederwert erst Links. Messung Sättigung: https://claude.ai/artifact/UKHaUaSXGT2WHgx7URAeUF

---


Stand 2026-12-14 ~15:30 Wien · Chat „1 App-Programmierung › Hilfsmittel: Videos der Marktführer lesen“ (Konto 1).

## Ergebnis dieser Runde

Alle Aufträge aus `auftraege.md` (15 Apps) sind ausgewertet: **107 Videos** (16 Apps) mit Gemini, je App eine `ZUSAMMENFASSUNG.md`
(Menüleiste als Tabelle, Startseite, Kernabläufe mit Tipps, Bezahlseite mit Preisen, Stärken/Beschwerden, Empfehlungen, Lücken).

| Ordner | App | Leitbild | Videos ausgewertet | Lesen |
|---|---|---|---|---|
| SchlafTagebuch | Schlaf-Tagebuch (Nachtbuch) | Sleep Cycle | 6/7 (Nr. 7 gesperrt) | `SchlafTagebuch/ZUSAMMENFASSUNG.md` |
| Bauchgefuehl | Schwangerschaft | Pregnancy+ | 11/11 | `Bauchgefuehl/ZUSAMMENFASSUNG.md` |
| BibelGlaube | Bibel & Glaube | YouVersion | 4/5 (Nr. 4 gesperrt) | `BibelGlaube/ZUSAMMENFASSUNG.md` |
| Blutdruck | Blutdruck-Tagebuch | SmartBP | 5/5 | `Blutdruck/ZUSAMMENFASSUNG.md` |
| Fundwert | Fundwert | AntiqSnap | 6/7 (Nr. 1 gesperrt) | `Fundwert/ZUSAMMENFASSUNG.md` |
| Haltungscheck | Trainings-Tagebuch | Hevy | 6/6 | `Haltungscheck/ZUSAMMENFASSUNG.md` |
| Handfest | Angebote & E-Rechnung | Invoice Simple | 6/6 (meist Web-Fassung; Nr. 6 iPhone-App, Nachsuche) | `Handfest/ZUSAMMENFASSUNG.md` |
| JagdKarte | Jagd-Karte | Jagdgefährte | 6/6 | `JagdKarte/ZUSAMMENFASSUNG.md` |
| Kartenwert | Kartenwert | CoinSnap | 6/6 | `Kartenwert/ZUSAMMENFASSUNG.md` |
| Mitschrift | Gesprächs-Mitschrift | Otter | 6/6 | `Mitschrift/ZUSAMMENFASSUNG.md` |
| Paketlotse | Paket-Verfolgung | pkge | 7/9 (Nr. 1, 9 gesperrt; 7, 8 Nachsuche) | `Paketlotse/ZUSAMMENFASSUNG.md` |
| Rezeptheft | Rezepte & Wochenplan | ReciMe | 7/7 | `Rezeptheft/ZUSAMMENFASSUNG.md` |
| Wegbuch | Fahrtenbuch | Driversnote | 9/9 | `Wegbuch/ZUSAMMENFASSUNG.md` |
| Wohnidee | Einrichten mit KI | Home AI (HubX) | 7/9 (Nr. 4, 9 gesperrt; 8 Nachsuche) | `Wohnidee/ZUSAMMENFASSUNG.md` |
| Zutatenklar | Zutatenklar | Yuka | 5/7 (Nr. 1, 7 gesperrt; 5, 6 Nachsuche) | `Zutatenklar/ZUSAMMENFASSUNG.md` |
| Zyklus | Zyklus & Baby | Flo | 10/10 | `Zyklus/ZUSAMMENFASSUNG.md` |

## Wichtige Hinweise für die App-Chats

- **Paket-Verfolgung:** Kein Video zeigt die pkge-App selbst (Nr. 1 gesperrt, Nr. 2/3 nur Standbilder, Nr. 4 Webseite). Die Bildschirme
  stammen von Parcel und Deliveries (Nachsuche Nr. 7, 8). Laut Suchergebnis heißt die iPhone-App von pkge im App Store „Posylka.net Delivery Tracking“
  (unbestätigt). Empfehlung: Leitbild für die Menüführung auf Parcel umstellen oder per App-Store-Bildern bestätigen.
- **Einrichten mit KI:** Video 1 („Home AI App Review“) zeigt in Wahrheit die Web-Plattform „AI HomeDesign“, nicht Home AI von HubX.
  Die echte HubX-App ist nur in Nachsuche Nr. 8 zu sehen.
- **Angebote & E-Rechnung:** Die meisten Videos zeigen die Web-Fassung von Invoice Simple, nicht die iPhone-App.
- **Schwangerschaft:** Nr. 5 zeigt keine App (Philips-Zukunftskonzept); Nr. 10 zeigt vor allem „Vivi Baby“ statt Nara.
- **Jagd-Karte:** Nr. 6 zeigt Google Maps/My Maps, nicht Jagdgefährte.
- Gesperrte Videos (Google antwortet „keine Berechtigung“, auch beim zweiten Versuch): Paketlotse 1 und 9, BibelGlaube 4, Zutatenklar 1 und 7, Fundwert 1, Wohnidee 4 und 9, SchlafTagebuch 7.
- Alles ist maschinell ausgewertet: Zeitmarken und wörtliche Texte vor der Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos, Texte oder Namen des Leitbilds übernehmen.

## Werkzeug und Kosten

- Modell `gemini-3.5-flash` über den Google-Endpunkt in OpenAI-Form (Schlüssel setzt der Proxy ein; `gemini-2.5-flash` ist abgeschaltet).
  Das Video geht als YouTube-Link an Google; hier wird nichts heruntergeladen.
- Skripte: `werkzeug/lauf.py` (je Video eine Datei `video-NN-<id>.md`, liest die Tabellen aus `auftraege.md`, überspringt Fertiges) und
  `werkzeug/zusammen.py` (je Ordner `ZUSAMMENFASSUNG.md`). Aufruf aus der Repo-Wurzel: `python3 -I docs/leitbild/videos/werkzeug/lauf.py . [Ordner …]`.
- Verbrauch bis jetzt: 3,39 Mio. Tokens ein, 0,35 Mio. aus (`kosten.csv`) ≈ **7,70 $** (≈ 7,10 €) nach Google-Preisliste 1,50 $/7,50 $ je Mio.;
  höchstens ≈ 11 $, falls der höhere Tarif 2 $/12 $ gilt. Ein 10-Minuten-Video kostet etwa 0,10–0,20 $.
- Guthaben: Laut LEITBILD_VERFAHREN ca. 70 € aufgeladen; Kontostand ist hier nicht abfragbar. Grenze für diesen Chat (Annahme): 55 € geschätzt.

## Nächste Schritte

1. Neue Blöcke in `auftraege.md` sofort auswerten (das Skript überspringt Fertiges, nur neue Videos kosten).
2. Den App-Chats per `koordination/meldungen/an-steuerung.md` Bescheid geben (erledigt).
3. Wenn Guthaben bleibt: je App 2–4 weitere Videos suchen, die die iPhone-App des Leitbilds wirklich zeigen (besonders pkge, Invoice Simple, Home AI, Yuka).
