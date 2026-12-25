# Sepalio (Name gewählt 14.12.2026, marke/abstimmung-name.md; Ordner „Blattkunde“ = Arbeitsname)

Zweck: Pflanze fotografieren → Name mit ehrlicher Sicherheitsstufe, Gift-Einstufung für Kinder, Hund und Katze ganz oben,
Grundpflege, „Nicht verwechseln mit“; Pflanzen-Doktor mit Fallblatt und Nachkontrolle; Garten, in dem das eigene Foto den Wasserstand zeigt, mit Erinnerungen;
jede Bestimmung wird ein nummerierter Herbar-Beleg (Etikett teilbar).

- Zielgruppe: Zimmer- und Gartenpflanzen-Besitzer, Eltern, Hunde- und Katzenhalter, Spaziergänger.
- Bundle-ID: `com.nielspiter.pflanzen` (bleibt auch nach der Namenswahl gleich)
- Proxy-IDs: `pflanzen` (Bestimmen), `pflanzen-doktor` (Doktor)
- Abos: `pflanzen.premium.yearly` (Vorschlag 24,99 €), `pflanzen.premium.monthly` (Vorschlag 3,99 €), 7 Tage Test, kein Wochenabo.
  Gratis: 3 KI-Auswertungen; Gift-Einstufung, Pflege, Garten, Erinnerungen und Herbar immer gratis.
- Grundstil: „Farbe ist Wasser“ (Meisterentwurf 25.12.2026): randlose eigene Fotos statt Karten, SF Pro, Jade = Hauptknopf, Blau = gießen,
  Orangerot = giftig. Alle Werte in `Sources/Views/Herbar.swift`. „Lichtblatt“, „Haarlinie“, „Kühlbogen“ und „Herbarbeleg“ sind verworfen.
- Fotos groß (25.12.2026): Start zeigt eine Pflanze über die ganze Breite, die übrigen klein in einer Zeile; Grau ist ein helles Schwarzweißfoto,
  Schrift auf Fotos immer weiß. Garten: heute fällige Pflanze in voller Breite. Doktor beginnt mit dem offenen Fall. Bezahlseite zeigt die zuletzt bestimmte
  eigene Pflanze. Profil nennt je Kind, Hund und Katze die betroffenen Pflanzen. Entwurf: `meister/acht`.
- Wasserregel (eine für alle Seiten, `Watering.waterLevel`): Es zählen nur die Tage bis zum nächsten Gießen. Fällig = 0, je Tag 30 % + 10 %,
  ab 7 Tagen voll; am Gießtag selbst immer voll; ohne Gießplan volles Foto ohne Linie.
- Giftangaben: ein Schild für alle Fotos (`ToxicShield`, schlimmste Einstufung; „unbekannt“ wiegt schwerer als „ungiftig“), „giftig“ und
  „leicht giftig“ stehen nie in einem Satz (`Household.statements`). Die Bestimmung heißt höchstens „sehr wahrscheinlich“, nie „sicher“.
- Aufbau-Variante (neu, Abstand ≥ 7 zu jeder Zeile in docs/VARIANTEN.md, nächste: Briefklar 7):
  quiet | segments | tiles | links | straightToScan | calm | checklist | corners | stepper | filled | capsule, solid | grouped | default, semibold
  Einstieg (`SepalioRoot`), Aufnahme (`PlantCapturePage`) und Bezahlseite (`SepalioPaywall`) sind eigene Seiten; Abstand zu `docs/VARIANTEN.md` nach dem Umbau neu zählen.
- Sprachen: DE, EN, FR, ES, IT, PT, NL, PL; Sprachwahl im Profil (Texte-Quelle `texte/`, erzeugen mit `python3 Apps/Blattkunde/texte/build.py`).
- Datenblatt: Fotos (max. 4, verkleinert), Sprache, Land, Standorte aus dem Fragebogen → Proxy → KI-Dienst; nichts gespeichert.
  Haushalt (Kinder/Tiere), Garten, Herbar, Fälle nur auf dem Gerät.
- Besonderheiten: keine Pilze, nie Essbarkeit/Heilwirkung; unbekannte Gift-Werte gelten nie als ungiftig.

Offen: iCloud-Abgleich (P11, zweiter Schritt), KI-Test mit echten Pflanzenfotos. Erledigt: Name Sepalio, Lichtmesser, Store-Texte 8 Sprachen,
Begründung je Bildschirm (`BEGRUENDUNG.md`), Vorstellung (`VORSTELLUNG.md`).

## Wünsche an den Kern
- Demo-Ergebnis je Rezept-ID (heute ein gemeinsames Demo-JSON für Bestimmen und Doktor).
- Startargument „Mitteilungen verboten“ im Kern (Lauf 3, Blattkunde-P4): `Reminders.promise()` liefert im Simulator nie `.none`. Sepalio täuscht es für Bildschirmfotos selbst vor (`-shotNotifDenied YES`, `ReminderAccess.promise()`); ein Schalter im Kern würde das für alle Apps lösen.

## Seit 24.12.2026 erfüllt
- P2 „Foto ergänzen“ behält die ersten Fotos und zählt nicht neu (`RootView.ScanRound`, Kern: `presetImages` + `isFreeOfCharge`).
- D9 ein Grund (`Theme.page`) und ruhige Zustimmung (`consent: .hairline`), P6 Sprachwechsel sofort (`CoreText.apply`, Dienste neu).
- Kleine Kern-Ergänzungen dafür: `TabShell.hidesDockScan`, `LayoutVariants.Consent.hairline`, `AppLanguage.current` folgt `CoreText.language`,
  gesperrter Hauptknopf lesbar (grau statt Weiß auf blasser Farbe).

## Kern-Haken für den Umbau vom 25.12.2026
- `ScanFlowConfig.capturePage` (zusätzlich, Standard `nil` = Kamera des Kerns wie bisher; Test `OwnCapturePageTests`).

## Fotos vor dem Store
- Zitronenbaum (`garden-2`): gelbe Zitrone mit Blättern bei Tageslicht, hochkant, mindestens 1800 × 2400. Das jetzige ist dunkel und unscharf.
- Fensterblatt (`demo-scan`, `garden-0`): Monstera im Zimmer am Fenster, mindestens 1800 breit, dazu eine zweite Aufnahme.
- Lupine (`herbar-1`): blühend, von vorn. Das jetzige zeigt vor allem Hülsen.
- Doktor (`doctor-0`): eine wirklich kranke Pflanze mit gelben Blättern. Das jetzige zeigt ein gesundes Fensterblatt.
