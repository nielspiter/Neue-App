# JagdKarte Nachprüfung Runde 3 · ad5ddbf4b (gegen c0a63b34a) · nur Quelltext
11 Dateien, +25/−32, nur Apps/JagdKarte (kein Packages/, proxy/, .github/). CI 50941661595 laut Auftrag grün; Fotos nicht neu geprüft.
## 1. R2-Durchfaller
| Befund | Urteil | Beleg |
|---|---|---|
| P6-neu stille Region Hessen | geschlossen | Picker + @AppStorage("region") weg (ProfileScreen.swift, SitView.swift, LogView.swift); Hinweis law.deOnly immer: SitView.swift:93, LogView.swift:127. In Sources kein Lesen von "region" mehr |
| Rollen-Frage ohne Wirkung | geschlossen | Recipe.swift:140-148 nur `welcome` (.info); screenshots.txt ohne 1-fragebogen-rolle |
| STORE.md-Versprechen | teils | Regelzeilen STORE.md:26-27, :457 korrigiert. **Öffentlicher Text verspricht weiter AT/CH ohne Rechtshinweis:** „Gemacht für die Jagd in Deutschland, Österreich und der Schweiz“ STORE.md:79 (DE), :127 EN, :175 FR, :223 ES, :271 IT, :319 PT, :367 NL, :415 PL. Das widerspricht der eigenen Regel :26 („sagt das in jeder Sprache“). Keine Bundesland-Auswahl versprochen |
| D8-Foto Uhrzeit | geschlossen (Code) | Forms.swift:51 `date = ScreenshotSupport.now` → 9:41 bei shotStage, sonst Date() (Support.swift:17-21) |
| D8-Foto Koordinaten | geschlossen (Code), Foto offen | RootView.swift:81-82 öffnet am „Bachsitz“ mit f.coord+f.id → coord==f.coord → seatName (Forms.swift:202-205) → „Bachsitz · heute 9:41“, keine Koordinaten. Greift nur, wenn @Query beim onAppear schon Daten hat: DemoData.seedIfNeeded läuft im selben onAppear (RootView.swift:76); bei leerem Speicher Rückfall auf alte Koordinaten-Zeile. CI-Fotolauf installiert einmal (scripts/screenshots.sh:23), 2-plan/3-karte säen vorher → im Lauf vermutlich ok, am Foto bestätigen |
| D8 Rest (R2 Nr. 3/4) | offen | „— kg“ weiter links vom Stepper (Forms.swift:109); deaktiviert = Kern accent 40 % statt #C9CCD1 (Kern) |
| P4a Mitternacht | geschlossen | SitView.swift:72-77 vorab gewählter Tag, der heute wird, läuft mit; :81 scenePhase .active frischt bei followNow auf. Rest: Tag wird im Hintergrund „heute“ → bis 60 s alt (unkritisch) |
| D9 dunkel | geschlossen (Code), Bild nur am Gerät | PlanView.swift:44-45 Grund dunkel #1C2321; Grenze AppRecipe.ink (hell im Dunkeln, Recipe.swift:23-27). Kein 2-plan-dunkel in screenshots.txt; kein ScrollView weiter ungeprüft |
| D12 Knopffarbe | geschlossen (Code) | ProfileScreen.swift:98 `.tint(AppRecipe.ink)` → Premium/Wiederherstellen #111214 hell, #F2F3F5 dunkel; Löschen bleibt rot (role .destructive) |

## 2. Neue Fehler / Reste durch ad5ddbf4b
- Fragebogen = 1 Info-Seite: Kern-Fortschritt steht sofort auf 100 % / „1 von 1“, Knopf ist „Fertig“ (OnboardingFlow.swift:121-123, :141). Funktioniert, Hinweis.
- Verwaiste Texte (Hinweis, kein Fehler): q.region.title/sub, q.role.* (6 Schlüssel), me.region in allen 8 Localizable.strings (de :244, :275-281). HuntingRegion (Game.swift:309) nirgends mehr benutzt.
- Doppelter Rechtssatz Ansitz: sit.footer nennt schon § 19 BJagdG + „Landesrecht“, law.deOnly wiederholt „Nachtzeit … Bundesjagdgesetz“ (de :226 + :320). Strecke: law.deOnly nennt „Nachtzeit“ unter dem Jagdjahr (LogView.swift:127) – thematisch schief, kein Fehler.
- SOLL.md:41 „Region (Bundesland/Land) für Jagdzeiten und Altersklassen“ unter Ich, SOLL.md:40 Jagdzeiten je Bundesland: Soll-Ziel, kein Kundentext; nicht mehr gebaut. APP.md:6 Zielgruppe DE/AT/CH (intern).
- BEGRUENDUNG.md:125, :139 angepasst. VORSTELLUNG.md: kein Bundesland-/Rollen-/Altersklassen-je-Land-Versprechen. Game.swift:308 Kommentar korrigiert. Kein Kompilier-/Logikfehler gefunden.

## 3. Gesamturteil
| ID | Urteil | Beleg |
|---|---|---|
| P1 Wind alt | bestanden | R1/R2; unverändert |
| P2 erfundener Ort | nur am Gerät | R1; Bearbeiten Forms.swift:193-199 |
| P3 Apple Wetter | nur am Gerät | Berechtigung erst im TestFlight-Archiv belegbar |
| P4 anderer Tag / Uhr | bestanden | SitView.swift:72-81 |
| P5 Jagdzeiten | braucht Inhaber | Netzfreigabe Gesetzestexte |
| P6 Bundesland | bestanden | Frage + Picker weg, law.deOnly immer (SitView.swift:93, LogView.swift:127); Store-Text siehe P6/Store |
| P6-Store | durchgefallen | STORE.md:79/:127/:175/:223/:271/:319/:367/:415 (alle 8 Sprachen) „gemacht für DE, AT, CH“ ohne Hinweis auf deutsches Recht |
| P7 Sicherung | bestanden | R1/R2; Tests JagdKarteTests.swift:135-147 |
| D1 Beige | braucht Inhaber | Ladebild Apple-Karten, nicht abschaltbar (begründet offen) |
| D2 Geruchsfahne | bestanden | R1 |
| D3 Namen | nur am Gerät | MapScreen.swift:75, :407-419 |
| D4 Sitzkarte | bestanden | R1/R2 |
| D5 Ansitz | bestanden (Code), Bild nur am Gerät | 9:41, Uhr läuft |
| D6 Eintrag | bestanden | Forms.swift:160 |
| D7 | Kern | – |
| D8 Abschuss | bestanden bis auf Rest, Foto nur am Gerät | Uhrzeit/Sitz geschlossen; „— kg“-Lage (Forms.swift:109) und Grau #C9CCD1 (Kern) offen |
| D9 Plan | bestanden (Code), Bild nur am Gerät | PlanView.swift:44-46 |
| D10 | Kern | – |
| D11 Bundesland-Liste | bestanden | durch Entfernen (Recipe.swift:140-148) |
| D12 Ich | bestanden (Code), Bild nur am Gerät | ProfileScreen.swift:98 |
