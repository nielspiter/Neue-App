# Übergabe Schaltpult (TV-Fernbedienung, Projekt-id fernbedienung)

Stand 14.12.2026 ca. 17:45 Wien (Teil 2 arbeitet; davor Teil 1) · Konto 2 · Chat „1 App-Programmierung › TV-Fernbedienung“ · Zweig `claude/fernbedienung-leitbild`
Wecker „Wecker › TV-Fernbedienung (stündlich)“ legt die Steuerung an; keinen eigenen anlegen.


## Neue Oberfläche „Form und Farbe“ (23.12.2026) – gilt vor allem Älteren in dieser Datei
- Sender = Säule links (koralle), Ton = Säule rechts (gelb), Steuern = Kreis unten (blau), dazwischen der gezeichnete Fernseher als einzige Stimme
  (`TVFace`): Er zeigt nur, was gesendet oder gemeldet wurde, in Ruhe die drei Formen, auf „Große Tasten“ ohne Kopfzeile seinen Namen. Name oder Wiedergabe-Zeichen im Fernseher, ein abgesetzter Fußbereich und höhere Säulen haben im Blindvergleich zweimal gegen diese Fassung verloren (2.1.2027): nicht wieder einbauen. „Ton einschalten“ ist dunkel gefüllt mit Lautsprecher (hat gewonnen). Auf dem Pult ist er klein; darunter steht „Verbunden“ (nur nach echter Antwort, nie beim Beispiel) oder ein kurzer Fehler. Keine Menüleiste: Pult unten, alles andere als Seite darüber (`AppNav.path`).
- Ohne Antwort, Erlaubnis oder Kopplung steht statt des Rings eine große Meldung mit einem Knopf (`Views/ConnectionNotice.swift`). Die übrigen
  Tasten sind blass; „Ein / Aus“ bleibt kräftig, wo der Befehl auch einschalten kann. Solange sie dasteht, fragt `TVStore.awaitReply` alle 5 s nach.
- Maße rechnen `PultLayout` und `TafelLayout` (Tests prüfen alle Geräte und Schriftstufen). Farben und Schriften: `Views/Style.swift`.
- Suchen und Koppeln von überall über `Connector`. Einstieg, „Ich“ und Bezahlseite sind eigene Ansichten; der Kern liefert Kamera, Kauf und Zustimmung.
- Seite Apps: feste Reihenfolge, die zuletzt geöffnete ist an ihrem Platz markiert.
- Ein/Aus: `TV/PowerSwitch.swift`, ein Zustand je Fernseher. „Ein“ (blau, Mitte des Pults) gibt es nur, wo Zapuno wirklich einschalten kann
  (Beispiel-Fernseher). LG und Philips: ausgeschaltet steht dort „Am Fernseher einschalten“, keine Taste; zurück ans volle Pult führen die Frage alle
  10 s (`TVStore.offHold`, auch wenn er ganz aus dem WLAN war), jede andere Taste und die Rückkehr in die App. Umschalter: 3 s Pause nach dem Senden.
- Roku nimmt keine Sendernummern an: dort keine Ziffern (statt dessen „Info“) und keine Lieblingssender (`TVBrand.hasDigits`).
- Hintergrund: `TVStore.pause()/resume()`; vor jedem Senden prüft `KeyAge.check()`, ob die Taste noch gewollt ist.
- Der Fernseher antwortet in der Farbe der Taste (`TVStore.Tint`); dunkel tragen nur Kontur und Zeichen Farbe (`GlowEdge`).
- 320 pt breite iPhones (Anzeigezoom) haben eigene Maße in `PultLayout`/`TafelLayout`; Fotos dafür mit `-shotFrame 320x568`.
- Hat Zapuno eine App gestartet (`TVStore.playback`), liegt auf dem Pult an der Stelle von „Ziffern“ bzw. „Info“ die Taste „Pause“ oder „Play“
  (`pauseKey`); „Ziffern“ und „Info“ stehen dann auf der Tastatur-Seite. Start, Sender, Quelle, Aus oder ein anderer Fernseher beenden das;
  einzelne Ziffern nicht (PIN eines Profils).
- Sendernamen: die Regel steht in `TV/StationTrail.swift` (reine Rechnung, mit Zufallsfolgen getestet). Dort ändern, nicht in `TVStore`.
- Tastatur-Seite: öffnet mit Schreibmarke und iPhone-Tastatur (nicht bei Sony, Philips, ohne Verbindung; Google TV auf 320 × 568 und in größter
  Schrift erst mit dem Hinweis). Was darunter Platz hat, rechnet `KeyboardStage`; das Zeichen im Feld schließt die iPhone-Tastatur.
- „Große Tasten“: Schloss vor „Sender ändern“, beim Halten füllt sich die Taste in 2 s; ein Tipp zeigt dort kurz „Gedrückt halten“. Keine Hinweiszeile mehr.
- Preis im Einstieg: auf der Begrüßung über „Weiter“ (`WelcomePrice`), nicht mehr unter den Marken.
- Typenschild: „Passt zu Zapuno“ und „Passt nicht“ nur mit Beleg, sonst „Noch nicht sicher“ mit Suche (`Guide.LabelResult.verdict`).
- Bildschirmfoto-Argumente: `Sources/ShotArgs.swift`. Das frühere App-Symbol liegt in `store/altes-symbol/`.

## Erledigt
- Leitbild Smart Fernbedienung Universal (Rangliste US-Führer, DE 5.600 Bewertungen Ø 4,05), Abgleich TV Remote - Universal Control – `LEITBILD.md`
  (Aufgaben 1, 3, 4, 7, 8; 2 nur über Suchauszüge, App Store aus der Umgebung gesperrt).
- Soll-Konzept mit eigener Nische gegen Apple 4.3 – `SOLL.md` (Aufgabe 9). Name „Schaltpult“ ist Arbeitsname (Annahme A1).
- Video-Auftrag gestellt (Aufgabe 5), ohne Links (Websuche fand keine echten Videolinks).

## Technische Annahmen für den Bau
- Protokolle: Samsung WebSocket wss://<ip>:8002/api/v2/channels/samsung.remote.control (Token nach „Zulassen“); LG webOS SSAP wss://<ip>:3001 (client-key);
  Roku ECP http://<ip>:8060/keypress/<Taste> (ohne Kopplung); Google/Android TV Remote-Protokoll v2 (TLS, Port 6466/6467, PIN); Sony IRCC-IP (PSK);
  Philips JointSpace (Port 1926). Apple TV ausgenommen (eigene Apple-Fernbedienung).
- Suche ohne Multicast-Berechtigung: NWBrowser für Bonjour-Dienste (_googlecast._tcp, _androidtvremote2._tcp, _airplay._tcp als Hinweis) + Unicast-Abfrage
  der bekannten Ports im eigenen /24-Netz + IP von Hand. Info.plist: NSLocalNetworkUsageDescription, NSBonjourServices.
- Ohne echten Fernseher in der CI: Beispiel-Fernseher auf dem Gerät (Simulator-Modus), damit alle Abläufe testbar sind (Annahme A2).

## Stand Teil 1 (21:30 Wien)
- Ergänzende Recherche Konto 1: `RECHERCHE_KONTO1.md` (Führer EVOLLY.APP „TV Remote - Universal Control“ = id1539090879, ~546.000 Bewertungen, ~0,6–2 Mio $/Monat,
  Wochenabo 4,99–6,99 $). In LEITBILD.md einarbeiten (Aufgabe offen).
- Entwürfe fertig (Zweig hier, `entwuerfe/`): 5 Grundstile, Empfehlung **Stellwerk** (#FFC61A auf #2E3330, Titillium Web / Oswald / Sometype Mono);
  je Bildschirm Marktführer + 4 eigene; Platz 1: Pult „Stelltisch mit Daumenrad“, Tafel „Schildertafel mit Haltesperre“, Geräte „Gleisplan der Fernseher“,
  Typenschild „Prüfschein“, Prüfung „Prüfstrecke in 4 Zeilen“, Tastatur „Schreiben & Wischen auf einem Blatt“, Bezahlseite „Preistafel“. Bewertung nur ein Bewerter
  (`entwuerfe/bewertung.md`); **blinde Zweitprüfung fehlt** (Unter-Agent ohne Vorwissen auf `entwuerfe/bilder/grau-*.jpg` + Empfehlungsbilder: „KI-Standard oder Agentur?“,
  „Kopie oder klar andere App?“, A–F). Frage `koordination/projektseite/fragen/fernbedienung-entwuerfe.json` (cznay1), Stilregister eingetragen.
- Astra-Entwurfsauftrag in der Warteschlange: `frage-design-schaltpult-entwurf-1` (docs/qualitaet/gegenlesen/anfrage.txt auf cznay1). Ergebnis erscheint als
  docs/qualitaet/gegenlesen/frage-design-schaltpult-entwurf-1*.md → Astra-HTML zu Bildern (entwuerfe/astra/), dann Abstimmung bis 3 Runden (Auftrag design-schaltpult-auftrag.md).
- Technik-Schicht auf Zweig **`claude/fernbedienung-bau`** (3 Commits, noch NICHT hier eingemischt): `Sources/TV/` Models, Keymaps, Clients (Samsung WS 8002 + Token,
  LG SSAP 3001 + client-key + Zeiger-Kanal, Roku ECP, Sony IRCC/PSK, Philips JointSpace, Demo), Discovery (Unicast /24, IP von Hand), ConnectionCheck (4 Zeilen),
  Guide (Typenschild-Ergebnis → geht/geht nicht, Schritt-Schlüssel guide.<marke>.<n>), Store (Geräte, Taste mit Tippgefühl, Kopplung, Prüfung);
  `Tests/SchaltpultTests.swift`; Proxy-Rezept `proxy/src/recipes/schaltpult.ts` + Test (lokal 94/94 grün). Swift noch nie kompiliert.

## Stand Teil 5 (15.12. ab 04:00 Wien)
- Blindtest-Befunde 3 a–g eingebaut (ein Code-Commit, löst neuen Prüflauf aus; ersetzt den wartenden Lauf 49444046155):
  (a) rundes Steuerkreuz 220 pt, OK-Kern 88 pt, Pfeile 22 pt (`DpadArrow`, Festhalten wiederholt); (b) Tastatur/Touchpad als Symbole rechts in der
  Verbindungszeile, 24 pt Luft ums Kreuz; (c) dunkel Tasten #1C1C1E, Rand #2C2C2E; (d) Menüleiste mit SF-Symbolen (`AppNav.Tab.symbol`), aktiv grün+fett;
  (e) Grau #6B6B70, IP-Zeilen 13 pt, Rad-Striche `Palette.tick` 1,5 pt; (f) Ergebnis-Kopf: Typenschild-Vorschau 96 pt + Haken/Zeichen + Urteil;
  (g) Geräte-Aktionen im „…“-Menü (neuer Text `devices.actions`, 8 Sprachen), Stumm-Symbol 22 pt gefüllt.
  „Linker Rand“ aus (d) als Seitenränder 16 pt verstanden (unverändert).
- Prüflauf 49444630308 (Merge aea49464) GRÜN (15.12. 03:43 Wien): Design v2 + a–g + Google-TV-Texteingabe kompilieren, Tests grün. Alter Lauf 49444046155 abgebrochen.
- Vorschau v2.1: `entwuerfe/v2-1-leicht.html` + `bilder/v2-1-leicht.png` (Frage fernbedienung-entwuerfe-v2.json nennt sie zuerst). Renderskript:
  Playwright `page.screenshot(fullPage)` bei 1720×960.
- TestFlight vorbereitet: App-ID com.nielspiter.schaltpult angelegt (Apple einrichten, Lauf 49445001971); App-Eintrag in App Store Connect FEHLT →
  Hürde in HUERDEN.md + Frage fernbedienung-appstore-eintrag (Inhaber). Erst danach testflight.yml (app=Schaltpult) und asc-abos.yml.
- 15.12. 04:10 Wien (Wecker-Runde): App-Store-Beschreibungen EN/FR/ES/IT/PT/NL/PL vollständig in STORE.md; Astra-Auftrag
  frage-store-zapuno-1 (Gegenlesen + fehlende Untertitel/Werbetexte/Stichwörter) in der Warteschlange. Freie Modelle (qa/frei_llm.py) sind hier gesperrt.
  Offen danach: Astra frage-prio-design-zapuno-v2-1 und frage-store-zapuno-1 einarbeiten (docs/qualitaet/gegenlesen/ auf cznay1).
- 15.12. 04:40 Wien: ASTRA-GUTHABEN LEER (Lauf 49455981112, HTTP 429 insufficient_quota; von speicher 03:05 UTC gemeldet). Beide Zapuno-Aufträge
  bleiben in anfrage.txt liegen und laufen automatisch, sobald Guthaben da ist. Bis dahin gilt v2.1 (Claude-Prüfer) als vorläufiger Platz 1.

## Nächste Schritte Teil 5 (Stand 15.12. 03:45 Wien, Teil 4 endet wegen Speichergrenze)
0. Wecker dieses Projekts: trig_01G3QxB27AaEXi5r8Lz6gaJr (weckt Teil 5, session_017o49zD7qgEjYg9qGKFFNZR); Teil-4-Wecker trig_01REMVQ4… ist aus. Keinen weiteren anlegen.
1. Prüflauf 49444046155 (Commit a912d7e8 = Design v2 + alle ungeprüften Teil-4-Änderungen: Google-TV-Texteingabe, Gelb-Befund, runde OK-Taste,
   neue Palette/Schriften) auswerten. Lauf 49399685502 war nur ein Warteschlangen-Abbruch (Job ohne Schritte), kein Code-Fehler.
   Mögliche Stolperstellen: `Color(uiColor: UIColor { … })` in Recipe.swift (Palette.dyn), `.background(x, in: Shape)` mit Ternär, StyleFont/UIFontMetrics.
2. DESIGN v2 „Bereitschaftslicht“ ist eingebaut (koordination/DESIGN_STANDARD.md): Weiß/#F6F7F9, SF Pro, Akzent Signalgrün #087F55 (dunkel #34D399),
   schwarzer Pillenknopf (`Palette.primary`), hell+dunkel (UIUserInterfaceStyle-Sperre und eigene Schriften entfernt). Vorschau
   `entwuerfe/v2-leicht.html` + `entwuerfe/bilder/v2-leicht.png`; App-Symbol `marke/logo/logo-K-bereitschaft-*.svg` (Form = Meldelicht, entschieden).
3. Blindtest Claude-Prüfer (erledigt): hell 7, dunkel 6, Geräte 7, Ergebnis 6, Symbol 7; „eher menschlich“, keine Ähnlichkeit zum Marktführer.
   UMSETZEN: (a) Steuerkreuz als EIN runder Körper (~220 pt, OK-Kern ~88 pt, Pfeile ≥ 20 pt) wie im Symbol; (b) Tastatur/Touchpad als kleine
   Symbole in die Kopfzeile, mehr Luft ums Steuerkreuz (≥ 24 pt); (c) dunkel: Tasten heller (#1C1C1E auf #0B0B0F, Rand #2C2C2E), OK-Schrift dunkel (ist so);
   (d) Menüleiste mit SF-Symbolen + aktiver Reiter in Akzent/fett, linker Rand; (e) Nebentexte ≥ 13 pt, Grau #6B6B70; Rad-Skalenstriche kräftiger;
   (f) Ergebnis-Bildschirm: Typenschild-Vorschau + Haken oben; (g) Geräte-Aktionen als „…“-Menü statt drei farbiger Textlinks; Stumm-Symbol größer.
4. Astra `frage-prio-design-zapuno-v2-1` (cznay1 docs/qualitaet/gegenlesen/) einarbeiten, bis 3 Runden; Ergebnis in entscheidungen + Frage
   koordination/projektseite/fragen/fernbedienung-entwuerfe-v2.json nachziehen (Bild neu rendern: Playwright-Skript wie in Teil 4).
5. Danach TestFlight (testflight.yml), Produkte in App Store Connect (asc-abos.yml).
6. ≥ 40 Bewertungen: itunes.apple.com hier gesperrt → bei der Steuerung erbeten (Meldung 14.12. 23:05).

## Stand Teil 4 (laufend, 14.12. ab 22:40 Wien)
- Prüflauf alt 49393687261 abgebrochen (überholt). Neuer Code-Commit 07b19640 (enthält alles aus Teil 3 + Google-TV-Texteingabe) → Prüflauf prüfen:
  `gh api "repos/nielspiter/neue-app/actions/runs?branch=claude/fernbedienung-leitbild&per_page=3"`. Mac-Warteschlange lang (~30 Läufe).
- Google TV Texteingabe gebaut (`ATVMessage.imeText`, Feld 21; Zähler aus Feld 20/21 in der Empfangsschleife; Funktion IME=4 angemeldet), Test
  `testImeTextAndCounters`, Hinweis `kb.atvHint` (8 Sprachen): erst Suchfeld am Fernseher öffnen.
- App-Symbol ENTSCHIEDEN (23:10, Claude + Astra): „Meldelicht“ `marke/logo/logo-J-meldelicht-*.svg` (Begründung marke/NAME.md). Davor vorläufig Logo G (Z aus Gleislinien, gelber Schaltpunkt), 1024er PNG ohne Transparenz aus SVG gerendert. Nach Astra
  `frage-logo-schaltpult-1` ggf. tauschen (Skript: Playwright, svg → png, dann RGB).
- OK-Taste im Pult = runde gelbe Lampe wie im App-Symbol (PultView.dpad, [skip ci], noch nicht kompiliert).
- Wecker dieses Chats: trig_01REMVQ4pCTbCCdrZ29L8GC3 (Teil-3-Wecker trig_01Tkvr… ist aus). Bei Übergabe an Teil 5 diesen umstellen.
- Befund (3) „volles Gelb nur für die Hauptaktion“ umgesetzt (Commit [skip ci], noch nicht kompiliert – im nächsten Code-Prüflauf mit drin):
  PultKey hat `selected` (gelber Rahmen 2 pt); Zahlenblock-Taste, Geräte-Wahl im Pult, Sperrband der Tafel nur noch Rahmen. Volles Gelb: OK, Senden.
- ≥ 40 Bewertungen: Apple-Bewertungs-Feed (itunes.apple.com) ist in dieser Umgebung gesperrt (Netz-Regel). Offen; Weg: Steuerung/Video-Chat
  bitten oder einen Actions-Lauf nutzen (nicht selbst Workflows anlegen).
- Astra-Lauf „Konzept-Gegenlesen“ 49396861694 lief um 22:40; Ergebnisse logo/design danach in docs/qualitaet/gegenlesen/ auf cznay1.

## Stand Teil 3 (23:50 Wien)
- **Name entschieden: „Zapuno“** (Claude + Astra einig; Astra `frage-name-schaltpult-1.md` auf cznay1, Entscheidung in koordination/entscheidungen/fernbedienung.md).
  Sichtbarer Name umgestellt: CFBundleDisplayName, Kamera-/Netzwerk-Texte, alle 8 Sprachen, Anzeige am Fernseher (Samsung/LG/Google TV), Recipe.displayName.
  Intern bleibt „Schaltpult“ (Ordner, Zweig, Ziel, Kauf-IDs `schaltpult.voll.*`). Reserve-Namen: Telemano, Dialto. Marken-/Domainprüfung = Hürde.
- Logo: 8 Entwürfe A–H in `marke/logo/` (G, H und C für Zapuno: Z aus versetzten Gleislinien mit gelbem Schaltpunkt = Astras Idee);
  Astra-Auftrag `frage-logo-schaltpult-1` auf Zapuno umgestellt, wartet. Danach AppIcon (Resources/Assets.xcassets/AppIcon) ersetzen.
- Google TV / Android TV gebaut: `Sources/TV/AndroidTV.swift` (Protokoll v2: Gerätezertifikat im Schlüsselbund, Kopplung Port 6467 mit 6-stelligem
  Hex-Code + Prüfbyte, Steuerung Port 6466 mit Ping-Antworten, Android-Tastencodes, App-Start per Link). Suche erkennt Port 6466; Kopplung in
  Store.startPairing/pair + DevicesView. Texteingabe bei Google TV fehlt noch. Nur am echten Gerät prüfbar (Inhaber-Test).
- Farbtasten Rot/Grün/Gelb/Blau (alle Marken außer Roku) unter dem Zahlenblock; App-Starter für Google TV (feste Liste YouTube, Netflix, …).
- Typenschild-Ergebnis „Gerät suchen“ setzt `nav.expectedBrand`: Suche startet sofort, prüft die Marke zuerst, sortiert sie nach oben.
- STORE.md (Store-Paket Entwurf, DE/EN voll, 6 Sprachen Kurztexte, Längen geprüft).
- Recherche: 32 Videos ausgewertet (docs/leitbild/videos/Schaltpult auf cznay1) → Mindestumfang Videos erfüllt; Farbtasten-Lücke daraus geschlossen.
- Blinde Zweitprüfung (Unter-Agent) in `entwuerfe/bewertung.md` Abschnitt 3: Pult/Tafel/Geräte bestätigt; im Mittel vorn: Typenschild „Urteil zuerst“,
  Prüfung „Signalreihe“, Bezahlseite „Ein Satz“ – endgültig nach Astra `frage-design-schaltpult-entwurf-1` (drei Bewerter). Hinweistexte auf ≥ 15 pt angehoben.
- Prüfläufe: 1c0b8a1d (Lauf 49393687261, Mac-Bau in der Warteschlange) und **e346931e (Lauf 49399181602, enthält ALLES aus Teil 3)**
  – Ergebnis prüfen: `gh api repos/nielspiter/neue-app/actions/runs/49399181602/jobs`. Bei Rot: Log des Jobs „App bauen (Schaltpult)“
  (`gh api repos/nielspiter/neue-app/actions/jobs/<id>/logs | grep -B2 -A6 "error:"`) lesen, beheben, neu pushen (ohne [skip ci]).

## Wecker und Nachfolge
- Teil 4 = session_017o49zDRMdcDwNPkKmrqjvU, Wecker **trig_01REMVQ4pCTbCCdrZ29L8GC3** („Wecker › TV-Fernbedienung (Teil 4) (stündlich)“, Minute 2).
  Alter Wecker trig_01TkvrAYEBjBdjKdM4kh8rWT (Teil 3) ist abgeschaltet. Ein Wecker lässt sich nicht auf eine andere Sitzung umbiegen:
  für Teil 5 neuen Wecker mit persistent_session_id des Nachfolgers anlegen und den eigenen abschalten.

## Nächste Schritte Teil 4 (bzw. weiter Teil 3)
1. Prüflauf 49399181602 auswerten (AndroidTV.swift ist neu und ungetestet kompiliert – mögliche Stellen: sec_protocol-Aufrufe, withTimeout-Closures).
2. Astra-Ergebnisse `frage-logo-schaltpult-1.md` und `frage-design-schaltpult-entwurf-1.md` (danach drei Wechsel aus bewertung.md Abschnitt 3 entscheiden und bauen; Befund „Gelb nur für die Hauptaktion“ umsetzen) (cznay1 docs/qualitaet/gegenlesen/) einarbeiten; Logo Platz 1
   als AppIcon (1024er PNG aus SVG mit Playwright rendern), Abstimmung bis 3 Runden.
3. Google TV: Texteingabe (RemoteImeBatchEdit, Feld 21); 45/75-Video-Nachbesserung (SOLL 23:40) wenn der Video-Chat neue Auswertungen liefert.
4. ≥ 40 Bewertungen auswerten (rohdaten), blinde Zweitprüfung der Entwürfe (Unter-Agent).
5. TestFlight (testflight.yml), Produkte in App Store Connect (asc-abos.yml).

## Stand Teil 2 (17:45 Wien)
- `claude/fernbedienung-bau` eingemischt (Technik-Schicht `Sources/TV/`, Tests, Proxy-Rezept).
- App-Gerüst fertig: `project.yml` (Kamera, Lokales Netz, Bonjour, ATS lokal, Dunkel fest, 4 Schriften), `Config/Base.xcconfig`,
  `Sources/SchaltpultApp.swift` (CoreRoot, TVStore/AppNav als Umgebung), `Recipe.swift` (Theme, Kauf: Einmalkauf `schaltpult.voll.lifetime`
  + Jahr `schaltpult.voll.yearly`, 3 Typenschild-Prüfungen gratis, 1 Fernseher gratis; Palette/StyleFont „Stellwerk“ zentral), `L10n.swift`.
- Bildschirme nach Platz 1 (`Sources/Views/`): RootView (eigene Stelltisch-Leiste PULT·TAFEL·APPS·GERÄTE·ICH), PultView (+ VolumeWheel),
  TafelView (Haltesperre, 3 Lieblingssender), AppsView (Roku-App-Liste, sonst ehrlicher Hinweis), DevicesView (Gleisplan, WLAN-Suche, IP von Hand,
  Koppeln mit PIN, Beispiel-Fernseher), LabelScanView/LabelResultView (Prüfschein mit Stempel), CheckView (Prüfstrecke), KeyboardView, ProfileView + Datenblatt.
- Resources: Schriften (OFL), AppIcon (vorläufig, Stelltisch-Kreuz + Lautstärke-Säule), AccentColor, PrivacyInfo, DemoLabel.json, de/en fertig,
  fr/es/it/pt/nl/pl per Unter-Agent. `scripts/aktive_apps.txt`: Schaltpult nur auf diesem Zweig ergänzt (nie in den Sammelzweig mischen).
- Aufbau-Variante als Vorschlag in Recipe.swift; VARIANTEN-Zeile bei der Steuerung erbeten (Meldung 16:34 UTC).

## Nächste Schritte Teil 3 (bzw. weiter Teil 2)
1. ✅ Prüflauf 49337330490 (Commit 9caafceb) GRÜN: Übersetzungen, Proxy, „App bauen (Schaltpult)“ inkl. Tests. Weitere Prüfläufe nur mit echtem Code-Commit ohne [skip ci] (baut nur Schaltpult).
   Astra-Aufträge in der Warteschlange (cznay1 anfrage.txt): frage-design-schaltpult-entwurf-1, frage-name-schaltpult-1 (eigene Liste: Kanalo, Tivola, Dialto, Panelo, Zaply, Telino, Lampio, Tastio, Pultino, Stelio). Ergebnis: docs/qualitaet/gegenlesen/frage-name-schaltpult-1*.md. Danach frage-logo-schaltpult-1.
2. Nachträge 19:40/19:50 (SOLL.md cznay1): Name international prüfen (≥ 8 Namen Claude + Astra), Markenidee, Logo (≥ 3 Symbole), dann Stil/Bildschirme
   aus derselben Markenidee; Abschnitt „Marke und Gestaltung“ in SOLL.md. Astra über docs/qualitaet/gegenlesen/anfrage.txt.
3. Blinde Zweitprüfung der Entwürfe (Unter-Agent), RECHERCHE_KONTO1.md ins Leitbild, Recherche-Mindestumfang 19:30 (≥ 15 Videos, ≥ 40 Bewertungen).
4. Google TV / Android TV (Protokoll v2, TLS + PIN) nachrüsten; Typenschild-Ergebnis „Gerät suchen“ mit Marke vorbelegen.
5. TestFlight (testflight.yml), Produkte in App Store Connect (asc-abos.yml) – Kauf-IDs siehe Recipe.swift.

## Nächste Schritte Teil 2 (aus Teil 1, Punkte 1 und 3 erledigt)
1. `git merge origin/claude/fernbedienung-bau` hier einmischen.
2. Blinde Zweitprüfung (Unter-Agent) nachholen, Mittelwert in bewertung.md + Frage-Datei; RECHERCHE_KONTO1.md ins Leitbild.
3. App-Gerüst nach Apps/Paketlotse (Zweig claude/paket-leitbild): project.yml (NSLocalNetworkUsageDescription, NSBonjourServices _googlecast._tcp _androidtvremote2._tcp,
   Kamera), Config/Base.xcconfig, App.swift, Recipe.swift (Theme aus Stil Stellwerk, Palette zentral), L10n.swift (Sprachauswahl), Views nach Platz 1,
   Resources/<8>.lproj/Localizable.strings (alle Schlüssel aus Sources inkl. check.*, err.*, guide.*, conf.*), PrivacyInfo, AppIcon.
4. Eigene aktive_apps-Zeile nur auf diesem Zweig (Fundwert-Lehre: sonst baut die CI die App nicht) und VARIANTEN-Zeile bei der Steuerung erbitten; Prüflauf; Job „App bauen“ prüfen.
5. Astra-Ergebnis einarbeiten, Abstimmung, Platz 1 bauen; TestFlight.

## Ursprüngliche Reihenfolge (Teil 1)
1. Aufbau-Variante festlegen (docs/VARIANTEN.md) – Aufgabe 10.
2. Entwürfe: Stilregister lesen; 5 eigene Grundstile; je Bildschirm Marktführer-Nachzeichnung + 4 eigene; Astra-Entwürfe (≥ 2 je Bildschirm, ≥ 1 Grundstil)
   über qa/gegenlesen.py (Zeile in docs/qualitaet/gegenlesen/anfrage.txt); Abstimmung bis 3 Runden; Platz 1 sofort bauen.
   Bildschirme: Pult (Start), Großtasten-Tafel, Geräte/Verbinden, Typenschild-Foto + Ergebnis, Verbindungs-Prüfung, Tastatur/Touchpad, Bezahlseite.
3. Bau: App-Ordner nach Paketlotse-/Restlos-Muster (XcodeGen, Recipe, L10n mit Sprachauswahl, 8 Sprachen), Netzwerk-Schicht je Marke,
   Proxy-Rezept `proxy/src/recipes/schaltpult.ts` (Typenschild lesen), `Schaltpult` in die eigene aktive_apps-Liste (Fundwert-Lehre).
4. Prüflauf, TestFlight.

## Meilensteine (Schätzung)
| Meilenstein | Datum | Schätzung |
| --- | --- | --- |
| Leitbild + Soll | 14.12.2026 | nein (erledigt) |
| Entwürfe + Abstimmung mit Astra, Platz 1 | 17.12.2026 | ja |
| Erste Testversion (TestFlight, Beispiel-Fernseher + Roku/Samsung/LG) | 22.12.2026 | ja |
| Alle 6 Marken im Test am echten Fernseher (Inhaber, Rückmeldung) | 10.01.2027 | ja |
| Einreichen bei Apple (nach Hürden H1–H5 und Ja) | 25.01.2027 | ja |
| Veröffentlichung im App Store | 08.02.2027 | ja |

## 21.12.2026: Funktionsprüfung und Design umgesetzt
- Suche bestätigt jede Marke an ihrer Antwort (kein Router als „Sony“); Philips mit Google TV läuft über Google TV, neuere Philips ohne Google TV werden ehrlich abgelehnt.
- Samsung/LG: Leitung mit Dauer-Empfang (`TV/TVSocket.swift`), 45 s Zeit für „Zulassen“, einmal neu verbinden nach Trennung; Fehlerantworten werden sichtbar.
- Einschalten: kein Versprechen mehr bei LG und Philips; bei ausgeschaltetem Gerät klarer Satz. Wake-on-LAN per Rundruf bräuchte einen Apple-Antrag (Inhaber).
- Gratis bleibt gratis: Tafel, Tastatur, Apps. Bezahlt sind nur weitere Fernseher und mehr als 3 Typenschild-Prüfungen. Das Beispiel zählt nicht mit.
- Tests gegen nachgebaute Fernseher: `Tests/FakeTV.swift`, `Tests/WirkungTests.swift`. Offen: Test an echten Geräten (P8); LG-Rechte ohne gültige Signatur sind ungeprüft.
