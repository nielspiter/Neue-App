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
  Schrift auf Fotos immer weiß. Garten: heute fällige Pflanze in voller Breite. Doktor beginnt mit dem offenen Fall. Bezahlseite zeigt
  vier Beispielpflanzen (die große von Grau zu Grün) und das Angebot in einem Satz. Profil nennt je Kind, Hund und Katze die betroffenen Pflanzen. Entwurf: `meister/acht`.
- Gießstand erklärt sich selbst (26.12.2026): Zu jeder Kachel gehört unter dem Namen ein Tropfen mit „heute“, „morgen“, „in 3 Tagen“; der Start zeigt die
  übrigen Pflanzen als Fotostreifen, Name und Tag unter dem Foto. Der Satz „Grau heißt: gießen“ entfällt.
- Doktor: feiner weißer Ring um die befallene Stelle (`DamageSpot`, Feld `spot` im Proxy-Rezept `pflanzen-doktor` ab Fassung 2; ohne Angabe kein Ring).
  Mit Kontrollfoto stehen erstes und neuestes Foto nebeneinander; die Überschrift ist dann der eigene Satz des Nutzers zum neuen Foto
  (`FollowUp.note`, nach der Aufnahme gefragt, nur auf dem Gerät), ohne Satz das Datum. Titel stehen unter dem Foto, nie darauf. Wahrscheinlichkeit als Wort, keine Striche.
- Pflanzenseite: „Fotos im Verlauf“ mit „Neues Foto“ (`Specimen.laterPhotos`, nur auf dem Gerät). Start und Garten zeigen das neueste Foto, das Herbar das erste.
- Wasserregel (eine für alle Seiten, `Watering.waterLevel`): Es zählen nur die Tage bis zum nächsten Gießen. Fällig = 0 (im Bild bleibt unten ein schmaler farbiger Rest), je Tag 30 % + 10 %,
  ab 7 Tagen voll; am Gießtag selbst immer voll; ohne Gießplan volles Foto.
  Die Grenze zwischen Farbe und Grau ist ein weicher Übergang, nie eine Linie: Jede Pflanze bleibt ein Foto.
- Giftangaben: ein Schild für alle Fotos (`ToxicShield`, schlimmste Einstufung; „unbekannt“ wiegt schwerer als „ungiftig“), „giftig“ und
  „leicht giftig“ stehen nie in einem Satz (`Household.statements`). Die Bestimmung heißt höchstens „sehr wahrscheinlich“, nie „sicher“.
- Aufbau-Variante (neu, Abstand ≥ 7 zu jeder Zeile in docs/VARIANTEN.md, nächste: Briefklar 7):
  quiet | segments | tiles | links | straightToScan | calm | checklist | corners | stepper | filled | capsule, solid | grouped | default, semibold
  Einstieg (`SepalioRoot`), Fragen (`QuestionsPage`), Aufnahme (`PlantCapturePage`) und Bezahlseite (`SepalioPaywall`) sind eigene Seiten; Abstand zu `docs/VARIANTEN.md` nach dem Umbau neu zählen.
- Sprachen: DE, EN, FR, ES, IT, PT, NL, PL; Sprachwahl im Profil (Texte-Quelle `texte/`, erzeugen mit `python3 Apps/Blattkunde/texte/build.py`).
- Datenblatt: Fotos (max. 4, verkleinert), Sprache, Land, Standorte (freiwillig, im Profil) → Proxy → KI-Dienst; nichts gespeichert.
  Haushalt (Kinder/Tiere), Garten, Herbar, Fälle nur auf dem Gerät.
- Ohne Bestimmung anlegen (`AddPlantView`, Garten): eigenes Foto, Name, Gießabstand; kein Dienst, kein Gratis-Zähler, kein Herbarbeleg. Die App sagt
  dazu nur „Nicht bestimmt“; im Filter und im Profil zählt sie als „unbekannt“, nie als harmlos (`Specimen.isIdentified`).
- Neue Gestaltung (`LookVariant.bold`, nur Testversionen), unsicheres Ergebnis: Der Balken (`UnsureWarning`) sagt in einem Satz „Vielleicht giftig für Katze, Hund und Kinder“ (`UnsurePlant.warning`, gebeugte Formen je Sprache), im vollen Orangerot von „giftig“; darunter „Vorsichtshalber fernhalten“, immer sichtbar direkt über dem Anruf „Im Zweifel sofort Hilfe holen, nicht auf Anzeichen warten“. „Wie giftig behandeln“ beginnt offen den Text darunter (sehr große Schrift: im Feld), zugeklappt ist nichts. Ist eine Stufe bekannt giftig, bleibt das ganze Giftfeld mit drei Feldern. „Auch möglich“ ist eine eigene antippbare Zeile unter der Warnung und führt zu den Doppelgängern, dort steht der botanische Name. Uhr und Batterie sind zu sehen, außer auf iPhones mit Home-Taste (`SteadyTop`).
- Neue Gestaltung, Knöpfe unten: ein gefüllter Hauptknopf (unsicher das fehlende Foto, darunter „Kostet keine Gratis-Bestimmung“; sicher „In meinen Garten“ mit der Zeile „Mit Gießplan“), darunter eine ruhige Textzeile ohne Flächen: „Pflege ansehen“ und „Nur merken“ (= Fund ohne Gießplan, im Herbar) oder unsicher „Merken“ (Wahl zwischen beidem).
- Neue Gestaltung, bestimmte giftige Pflanze (`ToxicBand(fitted: true)`): „giftig“ orangerot, „leicht giftig“ kräftig gelborange mit dunkler Schrift, kein Häuschen (wer im Haushalt lebt, steht zuerst und wird so vorgelesen), der Anruf als umrandeter, leicht getönter Knopf über die ganze Breite (Notfallweg).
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
- Erledigt am 25.12.2026: Fensterblatt (`demo-scan`), Zitronenbaum (`garden-2`), Lupine (`herbar-1`), Nachweise in `BILDNACHWEISE.md`.
- Doktor (`doctor-0` bis `-2`) und Fensterblatt im Garten (`garden-0`): seit 25.12.2026 KI-Beispielbilder mit sichtbarem Schaden und passendem, vorsichtigem Befund. Echte Schadensfotos wären noch besser. Die Monstera gibt es dreimal (`garden-0` gesund, `doctor-0` krank, `garden-0-spaeter` ohne das kranke Blatt); im Beispiel-Garten trägt der Verlauf die Marke „Beispiel“. In Store-Texten nie als echten Erfolg ausgeben.
