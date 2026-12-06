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
  Der KI-Dienst kann Anfragen nach seinen eigenen Regeln aufbewahren; wie lange, steht in dessen Datenschutz.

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
- Der Bildschirm selbst: `Packages/PhotoCore/Sources/PhotoCore/Safety/AIConsent.swift:24` (`struct AIConsentView`),
  seine drei Aussagen „Was wird gesendet / an wen / was bleibt“ `AIConsent.swift:45-51`,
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
  (`AIConsent.swift:8-10`: geprüft wird, ob der gespeicherte Name gleich dem Dienst ist).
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
  durch %@. Vor dem nächsten Foto wirst du gefragt.“ (`CoreSettingsView.swift:182-186`). Texte:
  `Packages/PhotoCore/Sources/PhotoCore/Resources/de.lproj/Localizable.strings:181-182`
  (EN `en.lproj/Localizable.strings:181-182`).
- Was der Knopf tut: Eintrag löschen und Merker auf „nein“ setzen, sofort, ohne Rückfrage:
  `CoreServices.swift:66-70` → `AIConsent.swift:16-18`.
- Zweiter Weg: „Alle Daten löschen“ im selben Abschnitt (`CoreSettingsView.swift:192-196`). Nach der
  Sicherheitsfrage löscht Wiederwert Teile, Abzeichen und Sparziel (`OtherViews.swift:258-263`) und der Kern ruft
  `resetOnboarding()` auf (`CoreSettingsView.swift:44-46`). Das nimmt auch die Zustimmung zurück und leert den
  Ergebnis-Speicher (`CoreServices.swift:200-204`, Löschen in `:202`).
  Nicht gelöscht werden dabei die gemerkten Schnäppchen-Prüfungen (siehe Lücke 2) und die Gerätekennung (nächster Punkt).
- Dritter Weg (außerhalb der App): App löschen. Dann sind auch die Einstellungen weg.
- Die zufällige Gerätekennung, die bei jeder Auswertung mitgeht, liegt im Schlüsselbund des iPhones
  (`Packages/PhotoCore/Sources/PhotoCore/Access/Keychain.swift:42-49`). Sie wird einmal erzeugt und dann immer
  wieder benutzt. Sie bleibt nach „Alle Daten löschen“ (kein Löschen in `CoreServices.swift:200-204` oder
  `OtherViews.swift:258-263`) und nach Apples üblichem Verhalten meist auch nach dem Löschen der App, weil
  Schlüsselbund-Einträge das oft überdauern. Sie enthält keine persönlichen Angaben (`Keychain.swift:42`).

### Was nach dem Zurücknehmen passiert

- Beim nächsten Foto kommt wieder der Zustimmungs-Bildschirm (`ScanFlow.swift:334-337`). „Ablehnen“ schließt
  den Ablauf, es wird nichts gesendet (`ScanFlow.swift:352`).
- Der Stapel, der Fahrplan und die Einnahmen gehen ohne Auswertung weiter
  (so auch im Text `de.lproj/Localizable.strings:594`).
- Getrennt davon: Der Knopf „Verkaufte Artikel ansehen“ öffnet eine eBay-Suche mit einem Suchbegriff, kein Foto
  (`Apps/Wiederwert/Sources/Views/ItemResultView.swift:1146-1149`, `Apps/Wiederwert/Sources/Views/BargainView.swift:208`;
  Hinweis-Text `de.lproj/Localizable.strings:595`). Das hängt nicht an der KI-Zustimmung, passiert aber nur auf
  ausdrücklichen Tipp.

### Was mit schon gesendeten Fotos und Angaben passiert

Mit jedem Foto gehen auch Angaben mit (`Packages/PhotoCore/Sources/PhotoCore/AI/AnalysisClient.swift:135-141`):
Sprache und Land, die Antworten aus dem Fragebogen (Marktplätze, Ziel; `Apps/Wiederwert/Sources/Recipe.swift:126-132`),
ein selbst eingetippter Text, Korrekturen und Rückfragen (`ScanFlow.swift:619-621`) sowie die Gerätekennung
(`AnalysisClient.swift:136`). Alles in diesem Abschnitt gilt für das Foto **und** diese Angaben.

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
    `proxy/src/index.ts:196-203`, Verwendung `proxy/src/providers/openai.ts:62-63`.
  - Nicht im Repo prüfbar: was die Plattform Cloudflare selbst an Betriebsdaten aufzeichnet.
  - Zwei Einstellungen in `proxy/wrangler.toml` sind heute leer: `MODELS` (`:16`, anderes Modell oder anderer Anbieter
    je App) und `SECOND_OPINION` (`:22`, zweite Meinung). Mit `SECOND_OPINION` könnte ein Foto ein zweites Mal
    gesendet werden. Beides greift aber nur für Dienste, die die App als „zugestimmt“ mitschickt
    (`proxy/src/index.ts:282-288` und `:325`). Wiederwert schickt nur OpenAI mit (`AnalysisClient.swift:140`).
    Das Wiederwert-Rezept (`proxy/src/recipes/resale.ts`) hat außerdem keine zweite Meinung eingebaut.
- **Beim KI-Dienst (OpenAI):** Der Proxy bittet, die Anfrage nicht zum späteren Abruf abzulegen: `store: false`
  (`proxy/src/providers/openai.ts:61`). Der Dienst kann Anfragen nach seinen eigenen Regeln aufbewahren,
  etwa um Missbrauch zu erkennen; wie lange, steht in dessen Datenschutz. Das sagt Wiederwert dem Nutzer schon im Zustimmungs-Bildschirm
  (`Apps/Wiederwert/Resources/de.lproj/Localizable.strings:590` und `:593`). Der Link zu diesem Datenschutz
  ist im Profil (`CoreSettingsView.swift:187-191`).
- **Zurückholen geht nicht:** Das Zurücknehmen wirkt nur für die Zukunft. Weder App noch Proxy haben etwas,
  das man nachträglich löschen könnte, weil der Proxy nichts behält.
- **Auf dem iPhone:** Fertige Ergebnisse bleiben im Bestand (Teile mit ihrer Auswertung), bis der Nutzer sie löscht.
  Zusätzlich legt der Kern Ergebnisse in einem Ergebnis-Speicher ab (`Packages/PhotoCore/Sources/PhotoCore/AI/ResultCache.swift:46-51`).
  Nach 14 Tagen wird ein Eintrag nur nicht mehr benutzt (`ResultCache.swift:10`, `:38-43`), die Datei bleibt aber liegen.
  Gelöscht wird erst, wenn mehr als 80 Einträge da sind (die ältesten, `ResultCache.swift:59-69`), oder bei
  „Alle Daten löschen“ (`CoreServices.swift:202`). Bis zu 80 Ergebnisse können also unbegrenzt auf dem iPhone liegen.
  Dort liegen nur Ergebnisse (Text), unter einem Fingerabdruck der Fotos, nicht die Fotos selbst
  (`ResultCache.swift:17-18`, `:31-34`, `:50`).
- **Gemerkte Schnäppchen-Prüfungen:** Bis zu 50 Einträge mit Titel, verlangtem Preis und KI-Preisschätzung, ohne Foto,
  unter `wiederwert.bargains` in den App-Einstellungen (`Apps/Wiederwert/Sources/Selling.swift:765-776`, `:810-820`).
- **Randfall:** Scheitert der Versand mit einem Server-Fehler, wiederholt die App ihn einmal automatisch
  (`AnalysisClient.swift:145`), ohne die Zustimmung noch einmal zu prüfen. Die Prüfung lief Augenblicke vorher
  (`AnalysisClient.swift:128-129`); praktisch hat das keine Wirkung.

## 2. Lücke

1. **Alte Ergebnisse bleiben nach dem Zurücknehmen liegen.** `withdrawAIConsent()` löscht nur die Zustimmung
   (`CoreServices.swift:66-70`), nicht den Ergebnis-Speicher. Bis zu 80 Ergebnisse bleiben unbegrenzt auf dem
   iPhone (siehe oben). Dass ein solches Ergebnis ohne Zustimmung wieder angezeigt wird, ist in Wiederwert praktisch
   nicht möglich: Ohne Zustimmung öffnet sich keine Kamera (`ScanFlow.swift:334-337`, `:345-353`), der Speicher
   erkennt nur exakt gleiche Bilddaten (`ResultCache.swift:31-34`), und Wiederwert gibt keine vorgegebenen Bilder
   mit (`Apps/Wiederwert/Sources/Views/RootView.swift:53-61` und `:79-83`, kein `presetImages`). Gesendet wird
   dabei ohnehin nichts.
2. **„Alle Daten löschen“ löscht die Schnäppchen-Prüfungen nicht.** Die bis zu 50 Einträge unter
   `wiederwert.bargains` (`Selling.swift:810-820`) werden von `deleteAll()` nicht angefasst; dort werden nur Teile,
   Abzeichen und Sparziel gelöscht (`OtherViews.swift:258-263`). Der Hinweis-Text verspricht „Verlauf, Fortschritt und
   Einstellungen werden von diesem iPhone gelöscht“ (`Packages/PhotoCore/Sources/PhotoCore/Resources/de.lproj/Localizable.strings:98`).
3. **Der Knopf liegt weit unten.** Im Profil kommen erst Wiederwerts eigene Einstellungen und das Abo, dann
   „Datenschutz“ (`CoreSettingsView.swift:30-34`, `OtherViews.swift:196`). Man findet ihn, der Zustimmungs-Text
   verweist auch darauf (`de.lproj/Localizable.strings:592`), aber man muss scrollen.
4. **Keine Bestätigung beim Zurücknehmen.** Der Knopf wirkt sofort (`CoreSettingsView.swift:177-179`). Das ist
   eher gut (leicht zurückzunehmen), die geänderte Zeile darunter ist die einzige Rückmeldung.
5. **Kein „KI dauerhaft aus“.** Wer nie KI will, wird vor jedem Foto wieder gefragt (`ScanFlow.swift:334-337`).
   Das ist ehrlich und erfüllt den Zweck, kann aber auf Dauer lästig sein. Keine Datenschutz-Lücke.

Keine Lücke gefunden bei: Senden ohne Zustimmung (die Sperre in `AnalysisClient.swift:128-129` greift für jede
Auswertung) und Speichern im Proxy (siehe oben).

## 3. Vorschlag

Grundsätzlich: **Es muss nichts gebaut werden.** Der Weg zum Zurücknehmen ist da, wird im Zustimmungs-Text genannt
und wirkt sofort.

Wenn Niels nachbessern will, in dieser Reihenfolge:

1. **Ohne Kern-Änderung (nur Wiederwert):** In `deleteAll()` (`OtherViews.swift:258-263`) zusätzlich
   `UserDefaults.standard.removeObject(forKey: Selling.bargainHistoryKey)` aufrufen, so wie es die Bildschirmfoto-Hilfe
   schon tut (`Apps/Wiederwert/Sources/TaskScreenshots.swift:121`). Behebt Lücke 2. Eine Zeile, aber Verhalten der
   alten Oberfläche: Wiederwert-Strang entscheidet, ob hinter `NewSurface.isOn` oder für alle.
2. **Ohne Kern-Änderung (nur Wiederwert, hinter `NewSurface.isOn`):** Im eigenen Profil-Abschnitt oben eine kurze
   Zeile „KI-Auswertung: an / aus“ zeigen, mit Knopf „Zustimmung zurücknehmen“. Das geht mit dem, was der Kern schon
   öffentlich anbietet: `core.hasAIConsent` (`CoreServices.swift:24`) und `core.withdrawAIConsent()`
   (`CoreServices.swift:67`). Neue Texte DE + EN. Behebt Lücke 3. Nachteil: die Funktion steht dann zweimal im Profil.
3. **Kern-Änderung nötig (ausdrücklich: betrifft `Packages/PhotoCore`, also alle Apps):** Beim Zurücknehmen auch
   den Ergebnis-Speicher leeren, also in `withdrawAIConsent()` (`CoreServices.swift:67-70`) zusätzlich
   `ResultCache.clear()` aufrufen. Wiederwert kann das nicht selbst, weil `ResultCache` nur im Kern sichtbar ist
   (`ResultCache.swift:6`, ohne `public`). Behebt Lücke 1. Klein, braucht aber einen Kern-Test und die
   Zustimmung des Kern-Strangs.
4. **Nicht empfohlen:** ein eigener Schalter „KI dauerhaft aus“ (Lücke 5). Das ginge auch ohne Kern: Wiederwert
   könnte sich den Wunsch selbst merken und dann die Kamera gar nicht öffnen. Es bringt aber wenig, weil „Ablehnen“
   schon dasselbe bewirkt.
