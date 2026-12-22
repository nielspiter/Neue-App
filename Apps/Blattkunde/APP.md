# Sepalio (Name gewählt 14.12.2026, marke/abstimmung-name.md; Ordner „Blattkunde“ = Arbeitsname)

Zweck: Pflanze fotografieren → Name mit ehrlicher Sicherheitsstufe, Gift-Einstufung für Kinder, Hund und Katze ganz oben,
Grundpflege, „Nicht verwechseln mit“; Pflanzen-Doktor mit Fallblatt und Nachkontrolle; Garten mit Gießstreifen und Erinnerungen;
jede Bestimmung wird ein nummerierter Herbar-Beleg (Etikett teilbar).

- Zielgruppe: Zimmer- und Gartenpflanzen-Besitzer, Eltern, Hunde- und Katzenhalter, Spaziergänger.
- Bundle-ID: `com.nielspiter.pflanzen` (bleibt auch nach der Namenswahl gleich)
- Proxy-IDs: `pflanzen` (Bestimmen), `pflanzen-doktor` (Doktor)
- Abos: `pflanzen.premium.yearly` (Vorschlag 24,99 €), `pflanzen.premium.monthly` (Vorschlag 3,99 €), 7 Tage Test, kein Wochenabo.
  Gratis: 3 KI-Auswertungen; Gift-Einstufung, Pflege, Garten, Erinnerungen und Herbar immer gratis.
- Grundstil: „Lichtblatt“ (Blindprüfung 18.12.: kühles Hellgrau, weiße Karten, SF Pro, Akzent Veilchen-Violett #6A4BE0),
  Werte zentral in `Sources/Views/Herbar.swift`; Alternativen „Haarlinie“/„Kühlbogen“ per Startargument `-grundstil …`. Der frühere Stil „Herbarbeleg“ ist verworfen (zu schwer, DESIGN_STANDARD §3).
- Aufbau-Variante (neu, Abstand ≥ 7 zu jeder Zeile in docs/VARIANTEN.md, nächste: Briefklar 7):
  dock | segments | tiles | links | straightToScan | calm | checklist | corners | stepper | filled | capsule, solid | grouped | default, semibold
- Sprachen: DE, EN, FR, ES, IT, PT, NL, PL; Sprachwahl im Profil (Texte-Quelle `texte/`, erzeugen mit `python3 Apps/Blattkunde/texte/build.py`).
- Datenblatt: Fotos (max. 4, verkleinert), Sprache, Land, Standorte aus dem Fragebogen → Proxy → KI-Dienst; nichts gespeichert.
  Haushalt (Kinder/Tiere), Garten, Herbar, Fälle nur auf dem Gerät.
- Besonderheiten: keine Pilze, nie Essbarkeit/Heilwirkung; unbekannte Gift-Werte gelten nie als ungiftig.

Offen: iCloud-Abgleich (P11, zweiter Schritt), KI-Test mit echten Pflanzenfotos. Erledigt: Name Sepalio, Lichtmesser, Store-Texte 8 Sprachen,
Begründung je Bildschirm (`BEGRUENDUNG.md`), Vorstellung (`VORSTELLUNG.md`).

## Wünsche an den Kern
- Demo-Ergebnis je Rezept-ID (heute ein gemeinsames Demo-JSON für Bestimmen und Doktor).
- Foto zum Ergebnis hinzufügen (Prüfung 22.12., Blattkunde-P2): „Noch ein Foto“ soll die ersten Fotos behalten und nicht als neue Auswertung zählen. Bis dahin sagt der Knopf ehrlich „Neu aufnehmen … zählt als neue Bestimmung“.
- Menüleiste `.dock`: `hidesScanButtonOn` wirkt dort nicht (nur `.floating`/`.classic`). Sepalio setzt `["start"]` schon, damit Start nur EINEN Kameraknopf zeigt (Blattkunde-D3), sobald der Kern es unterstützt.
- Sprache der Kern-Seiten sofort wechseln (Blattkunde-P6): heute erst nach Neustart; die App zeigt dazu einen Hinweis im Profil.
- Eigene Grundfarbe für Kern-Seiten (Lauf 2, Blattkunde-D9): `Theme.backdrop` kennt nur `.grouped` (#F2F2F7), `.plain`, `.tinted`. Gewünscht `.color(Color)`, das auch `ScreenBackdrop` und die Fläche unter der Menüleiste (`TabShell` nutzt fest `Color.screenBackground`) verwenden. Dann haben Begrüßung, Fragebogen, Zustimmung, Bezahlseite und der Streifen unter der Menüleiste denselben Grund #F5F9F8 wie die App-Seiten (Profil hat ihn schon, app-seitig).
- Zustimmung ruhiger (Lauf 2, Blattkunde-D9): Schild-Kachel im Kopf (`AIConsentView.header`) und runde Symbol-Tönungen je Zeile abschaltbar, z. B. `consent: .hairline` = drei Zeilen mit Haarlinie, Symbol 18 pt frei in der Akzentfarbe. Sepalio hat die Texte schon kürzer und in „Sie“.
- Begrüßung als eigene Ansicht (Lauf 2, Blattkunde-D10): heute nur `.info` (Verlaufs-Symbol + Häkchen) oder `.showcase` (Foto + Zeilen). Gewünscht: eigene SwiftUI-Ansicht je App, damit Sepalio ein Herbarblatt 200 pt („Nr. 0001“) zeigen kann. Bis dahin `.showcase` mit Beispielfoto.
- Bezahlseite bei größter Schrift (Lauf 2, Blattkunde-D12): Untertitel linksbündig und Kopf mit `dynamicTypeSize(...accessibility2)`. Sepalio lässt den Untertitel weg (Satz steht als `freeNote` unter den Plänen).
- Bezahlseite `.calm`: Satz `freeNote` liegt halb unter dem festen Knopfblock (Lauf 2, Blattkunde-D8/D14, Bild `7-bezahlseite`). Gewünscht: Scroll-Inhalt unten Abstand = Höhe des Knopfblocks + 16 pt, oder `freeNote` über den Plänen. Sepalio kann den Satz nur kürzen, nicht verschieben.
- Bezahlseite bei größter Schrift (Lauf 2, Bild `bezahlseite-groesste-schrift`): Wörter werden mitten im Wort getrennt („tes-“ in „testen“). Gewünscht: Überschriften und Knopftexte ohne Silbentrennung (`.hyphenationFactor` 0 bzw. `lineLimit` + `minimumScaleFactor`), lieber eine Zeile mehr.
- Startargument „Mitteilungen verboten“ im Kern (Lauf 3, Blattkunde-P4): `Reminders.promise()` liefert im Simulator nie `.none`. Sepalio täuscht es für Bildschirmfotos selbst vor (`-shotNotifDenied YES`, `ReminderAccess.promise()`); ein Schalter im Kern würde das für alle Apps lösen.
