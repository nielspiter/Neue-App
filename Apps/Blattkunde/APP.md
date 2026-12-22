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
