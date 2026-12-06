# Wiederwert: KI-Auswertung abschalten / Zustimmung zurücknehmen (WW-0017)

Stand: Zweig `claude/project-thread-e4wcma`, Commit 81ec7554. Nur gelesen, nichts geändert.
Alle Angaben mit Datei:Zeile, damit man sie nachprüfen kann. Das ist eine Beschreibung der Technik,
keine Rechtsberatung.

## Kurz gesagt

- **Ja, man kann die Zustimmung zurücknehmen:** im Reiter „Profil“, Abschnitt „Datenschutz“, Knopf
  „Zustimmung zur Auswertung durch OpenAI zurücknehmen“. Danach geht kein Foto mehr raus, bis der Nutzer
  beim nächsten Foto wieder zustimmt.
- Einen eigenen Schalter „KI aus“ gibt es nicht. Er wird aber auch nicht gebraucht: Ohne Zustimmung
  fragt die App vor jedem Foto neu, und mit „Ablehnen“ wird nichts gesendet.
- Schon gesendete Fotos lassen sich nicht zurückholen. Unser Vermittler (Proxy) speichert sie aber nicht.
  Der KI-Dienst kann Anfragen nach seinen eigenen Regeln kurz aufbewahren.

## 1. Heutiger Weg

### Welcher KI-Dienst

- Wiederwert trägt keinen eigenen Dienst ein (`Apps/Wiederwert/project.yml` enthält kein `AIProvider`).
  Dann gilt OpenAI: `Packages/PhotoCore/Sources/PhotoCore/Config/AppConfig.swift:79-86`
  (ohne Angabe `default: return .openAI`), Standardwert in `AppConfig.swift:39`.
- Der Proxy ist ebenfalls auf OpenAI eingestellt: `proxy/wrangler.toml:9` (`PROVIDER = "openai"`).

### Wo die Zustimmung eingeholt wird

- Beim ersten Foto, bevor die Kamera aufgeht: `Packages/PhotoCore/Sources/PhotoCore/Capture/ScanFlow.swift:334-337`
  (`needsConsent`: keine Zustimmung → Zustimmungs-Bildschirm) und `ScanFlow.swift:345-353`
  (`AIConsentView`, „Zustimmen“ → `core.giveAIConsent()`, „Ablehnen“ → Ablauf schließt, nichts wird gesendet).
- Der Bildschirm selbst: `Packages/PhotoCore/Sources/PhotoCore/Safety/AIConsent.swift:21-24` (Beschreibung),
  Knöpfe `AIConsent.swift:174` (Zustimmen) und `AIConsent.swift:179-180` (Ablehnen, gleich groß wie Zustimmen).
- Wiederwert setzt eigene Texte für diesen Bildschirm: `Apps/Wiederwert/Sources/Recipe.swift:78-86`
  und den eBay-Hinweis `Recipe.swift:121`. Die Texte selbst:
  `Apps/Wiederwert/Resources/de.lproj/Localizable.strings:586-595` (EN: `en.lproj/Localizable.strings:586-595`).
  Dort steht schon der Hinweis auf das Zurücknehmen: „Deine Zustimmung nimmst du jederzeit im Profil zurück.“
  (`de.lproj/Localizable.strings:592`, EN `en.lproj/Localizable.strings:592`).

### Wo die Zustimmung gespeichert ist

- Nur auf dem iPhone, in den App-Einstellungen (UserDefaults) unter dem Schlüssel `core.aiConsent.service`:
  `Packages/PhotoCore/Sources/PhotoCore/Safety/AIConsent.swift:6`. Gespeichert wird nur der Name des Dienstes
  (`AIConsent.swift:12-14`). Die Zustimmung gilt nur für genau diesen Dienst; wechselt er, wird neu gefragt
  (`AIConsent.swift:4`, `AIConsent.swift:8-10`).
- Beim App-Start wird sie gelesen: `Packages/PhotoCore/Sources/PhotoCore/Shell/CoreServices.swift:40`.
- Setzen: `CoreServices.swift:60-64` (`giveAIConsent`).

### Letzte Sperre vor dem Senden

- Jede Auswertung (auch „Korrigieren“/neu auswerten, `ScanFlow.swift:538-542` → `ScanFlow.swift:631`) läuft über
  `AnalysisClient`. Dort wird direkt vor dem Senden geprüft: ohne Zustimmung Abbruch mit Fehler, nichts verlässt
  das iPhone: `Packages/PhotoCore/Sources/PhotoCore/AI/AnalysisClient.swift:128-129`. Wiederwert schaltet diese
  Prüfung ein, weil der Kern den Dienst übergibt: `CoreServices.swift:37` (`consentService: config.aiService`).

### Wo man die Zustimmung zurücknimmt

- Reiter „Profil“: `Apps/Wiederwert/Sources/Views/RootView.swift:27-28` → `ProfileScreen`
  (`Apps/Wiederwert/Sources/Views/OtherViews.swift:184`), der den Profil-Bereich des Kerns nutzt
  (`OtherViews.swift:196`, `CoreSettingsView(appSectionFirst: true, …)`).
- Reihenfolge dort: zuerst Wiederwerts eigene Einstellungen, dann Abo, dann „Datenschutz“
  (`Packages/PhotoCore/Sources/PhotoCore/Profile/CoreSettingsView.swift:30-34`).
- Im Abschnitt „Datenschutz“: Knopf „Zustimmung zur Auswertung durch %@ zurücknehmen“, nur sichtbar, wenn
  zugestimmt wurde (`CoreSettingsView.swift:176-181`). Danach steht dort „Keine Zustimmung zur Auswertung
  durch %@. Vor dem nächsten Foto wirst du gefragt.“ (`CoreSettingsView.swift:182-185`). Texte:
  `Packages/PhotoCore/Sources/PhotoCore/Resources/de.lproj/Localizable.strings:181-182`
  (EN `en.lproj/Localizable.strings:181-182`).
- Was der Knopf tut: Eintrag löschen und Merker auf „nein“ setzen, sofort, ohne Rückfrage:
  `CoreServices.swift:66-70` → `AIConsent.swift:16-18`.
- Zweiter Weg: „Alle Daten löschen“ im selben Abschnitt (`CoreSettingsView.swift:192-196`). Nach der
  Sicherheitsfrage löscht Wiederwert seinen Bestand (`OtherViews.swift:258-263`) und der Kern ruft
  `resetOnboarding()` auf (`CoreSettingsView.swift:44-46`). Das nimmt auch die Zustimmung zurück und leert den
  Ergebnis-Speicher (`CoreServices.swift:200-204`).
- Dritter Weg (außerhalb der App): App löschen. Dann sind auch die Einstellungen weg.

### Was nach dem Zurücknehmen passiert

- Beim nächsten Foto kommt wieder der Zustimmungs-Bildschirm (`ScanFlow.swift:334-337`). „Ablehnen“ schließt
  den Ablauf, es wird nichts gesendet (`ScanFlow.swift:352`).
- Der Stapel, der Fahrplan und die Einnahmen gehen ohne Auswertung weiter
  (so auch im Text `de.lproj/Localizable.strings:594`).
- Getrennt davon: Der Knopf „Verkaufte Artikel ansehen“ öffnet eine eBay-Suche mit einem Suchbegriff, kein Foto
  (`Apps/Wiederwert/Sources/Views/ItemResultView.swift:1146-1149`, `Apps/Wiederwert/Sources/Views/BargainView.swift:208`;
  Hinweis-Text `de.lproj/Localizable.strings:595`). Das hängt nicht an der KI-Zustimmung, passiert aber nur auf
  ausdrücklichen Tipp.

### Was mit schon gesendeten Fotos passiert

- **Im Proxy (unser Vermittler):** Er reicht Foto und Angaben an den KI-Dienst weiter und gibt das Ergebnis zurück.
  Laut Beschreibung speichert er nichts: `proxy/src/index.ts:1-4`. Belege im Code:
  - In `proxy/wrangler.toml` ist keine Ablage eingerichtet (keine `kv_namespaces`, `d1_databases`,
    `r2_buckets`, `durable_objects`). Einzige Bindung ist eine Mengen-Sperre gegen Missbrauch
    (`proxy/wrangler.toml`, Abschnitt `[[ratelimits]]`, höchstens 30 Anfragen pro Gerät und Minute).
  - Die Mengen-Sperre zählt nur nach der zufälligen Gerätekennung, nicht nach dem Foto:
    `proxy/src/index.ts:246-250`.
  - Antworten tragen `cache-control: no-store`: `proxy/src/index.ts:70`.
  - Im Proxy-Code gibt es kein `console.log`/`console.error`; nur Warnungen ohne Nutzerdaten, wenn ein Modell
    eine Einstellung ablehnt (z. B. `proxy/src/providers/openai.ts:24`).
  - Die „Zwischenspeicher“-Kennung an den Anbieter besteht nur aus App und Sprache, keine Nutzerdaten:
    `proxy/src/index.ts:195-203`, Verwendung `proxy/src/providers/openai.ts:62-63`.
  - Nicht im Repo prüfbar: was die Plattform Cloudflare selbst an Betriebsdaten aufzeichnet.
- **Beim KI-Dienst (OpenAI):** Der Proxy bittet ausdrücklich, nichts zu speichern: `store: false`
  (`proxy/src/providers/openai.ts:61`). Der Dienst kann Anfragen nach seinen eigenen Regeln kurz aufbewahren,
  etwa um Missbrauch zu erkennen. Das sagt Wiederwert dem Nutzer schon im Zustimmungs-Bildschirm
  (`Apps/Wiederwert/Resources/de.lproj/Localizable.strings:590` und `:593`). Wie lange genau, steht im Datenschutz
  des Dienstes; der Link ist im Profil (`CoreSettingsView.swift:187-191`).
- **Zurückholen geht nicht:** Das Zurücknehmen wirkt nur für die Zukunft. Weder App noch Proxy haben etwas,
  das man nachträglich löschen könnte, weil der Proxy nichts behält.
- **Auf dem iPhone:** Fertige Ergebnisse bleiben im Bestand (Teile mit ihrer Auswertung), bis der Nutzer sie löscht.
  Zusätzlich hält der Kern bis zu 80 Ergebnisse höchstens 14 Tage in einem Ergebnis-Speicher
  (`Packages/PhotoCore/Sources/PhotoCore/AI/ResultCache.swift:7-10`). Dort liegen nur Ergebnisse (Text), unter einem
  Fingerabdruck der Fotos, nicht die Fotos selbst (`ResultCache.swift:17-18`, `ResultCache.swift:46-50`).

## 2. Lücke

1. **Zurücknehmen leert den Ergebnis-Speicher nicht.** `withdrawAIConsent()` löscht nur die Zustimmung
   (`CoreServices.swift:66-70`), nicht `ResultCache`. Fotografiert der Nutzer dasselbe Teil noch einmal mit gleichen
   Angaben, kann ein altes Ergebnis aus dem Speicher kommen, ohne dass gefragt wird: Der Speicher wird vor der
   Zustimmungs-Prüfung gelesen (`AnalysisClient.swift:123-126` vor `:128-129`). Dabei wird **nichts gesendet**,
   es ist also keine neue Übertragung. Ob das in Wiederwert überhaupt vorkommt, ist fraglich: Vor jeder Aufnahme
   kommt erst der Zustimmungs-Bildschirm (`ScanFlow.swift:334-337`), auch bei vorgegebenen Bildern
   (`ScanFlow.swift:486`). Klein, aber die alten Ergebnisse bleiben bis zu 14 Tage im Speicher, obwohl die
   Zustimmung weg ist.
2. **Der Knopf liegt weit unten.** Im Profil kommen erst Wiederwerts eigene Einstellungen und das Abo, dann
   „Datenschutz“ (`CoreSettingsView.swift:30-34`, `OtherViews.swift:196`). Man findet ihn, der Zustimmungs-Text
   verweist auch darauf (`de.lproj/Localizable.strings:592`), aber man muss scrollen.
3. **Keine Bestätigung beim Zurücknehmen.** Der Knopf wirkt sofort (`CoreSettingsView.swift:177-179`). Das ist
   eher gut (leicht zurückzunehmen), die geänderte Zeile darunter ist die einzige Rückmeldung.
4. **Kein „KI dauerhaft aus“.** Wer nie KI will, wird vor jedem Foto wieder gefragt (`ScanFlow.swift:334-337`).
   Das ist ehrlich und erfüllt den Zweck, kann aber auf Dauer lästig sein. Keine Datenschutz-Lücke.

Keine Lücke gefunden bei: Senden ohne Zustimmung (die Sperre in `AnalysisClient.swift:128-129` greift für jede
Auswertung) und Speichern im Proxy (siehe oben).

## 3. Vorschlag

Grundsätzlich: **Es muss nichts gebaut werden.** Der Weg zum Zurücknehmen ist da, wird im Zustimmungs-Text genannt
und wirkt sofort.

Wenn Niels nachbessern will, in dieser Reihenfolge:

1. **Ohne Kern-Änderung (nur Wiederwert, hinter `NewSurface.isOn`):** Im eigenen Profil-Abschnitt oben eine kurze
   Zeile „KI-Auswertung: an / aus“ zeigen, mit Knopf „Zustimmung zurücknehmen“. Das geht mit dem, was der Kern schon
   öffentlich anbietet: `core.hasAIConsent` (`CoreServices.swift:24`) und `core.withdrawAIConsent()`
   (`CoreServices.swift:67`). Neue Texte DE + EN. Behebt Lücke 2. Nachteil: die Funktion steht dann zweimal im Profil.
2. **Kern-Änderung nötig (ausdrücklich: betrifft `Packages/PhotoCore`, also alle Apps):** Beim Zurücknehmen auch
   den Ergebnis-Speicher leeren, also in `withdrawAIConsent()` (`CoreServices.swift:67-70`) zusätzlich
   `ResultCache.clear()` aufrufen. Wiederwert kann das nicht selbst, weil `ResultCache` nur im Kern sichtbar ist
   (`ResultCache.swift:6`, ohne `public`). Behebt Lücke 1. Klein, braucht aber einen Kern-Test und die
   Zustimmung des Kern-Strangs.
3. **Nicht empfohlen:** ein eigener Schalter „KI dauerhaft aus“ (Lücke 4). Das bräuchte einen neuen Zustand im Kern
   und bringt wenig, weil „Ablehnen“ schon dasselbe bewirkt.
