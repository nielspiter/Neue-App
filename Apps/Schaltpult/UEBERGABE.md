# Übergabe Schaltpult (TV-Fernbedienung, Projekt-id fernbedienung)

Stand 14.12.2026 ca. 21:30 Wien (Teil 1 übergibt an „1 App-Programmierung › TV-Fernbedienung (Teil 2)“) · Konto 2 · Chat „1 App-Programmierung › TV-Fernbedienung“ · Zweig `claude/fernbedienung-leitbild`
Wecker „Wecker › TV-Fernbedienung (stündlich)“ legt die Steuerung an; keinen eigenen anlegen.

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

## Nächste Schritte Teil 2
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
