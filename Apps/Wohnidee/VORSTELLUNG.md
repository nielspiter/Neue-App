# Etapio: Einrichten mit KI · Vorstellung

**In einem Satz:** Sie fotografieren einen Raum, wählen Stil und Budget. Etapio macht daraus einen Plan für genau diesen Raum: was bleibt, welche Farben, welche Schritte zu welchem Preis, und einen Fahrplan zum Abhaken.

## Was die App kann
- **Foto, Stil, Budget, Vorschlag**: 16 Stile, Budget in Stufen, mit „Stil aus Foto“ auch nach einem Vorbild-Foto.
- **Vorschlag für den echten Raum**:
  - was bleibt, wie es ist
  - eine Farbkarte mit 5 benannten Farben (teilen oder kopieren mit Farbcodes)
  - nummerierte Schritte mit Preisspanne, Dauer und dem Hinweis „selbst machen oder Fachbetrieb“
- **Meine Räume und Fahrplan**: mehrere Räume, Fortschritt in Prozent, „Als Nächstes“ und Abhakliste, Abzeichen.
- **Ehrliches Abo**: 3 Vorschläge gratis, dann 29,99 €/Jahr (7 Tage gratis) oder 5,99 €/Monat, kein Wochenabo.
- **Datenschutz**: Fotos bleiben auf dem iPhone, nur zur Auswertung gehen sie kurz an die KI. Im Profil steht das Datenblatt „Was wird übertragen?“.
- **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL), umschaltbar im Profil.

## Wichtigste Entscheidungen
1. Plan statt Fantasiebild: der Unterschied zum Marktführer Home AI, dessen häufigste Beschwerden verzerrte Räume und nicht kaufbare Möbel sind.
2. Stil und Budget auf einem Bildschirm statt eines Assistenten mit 4 Schritten.
3. Name „Etapio“, Logo „Stufenregal“, heller Stil mit einem blauen Akzent.
4. Kein Wochenabo.

Ausführliche Begründung mit allen Alternativen und Bildern: [BEGRUENDUNG.md](BEGRUENDUNG.md).
Entscheidungsweg mit Datum: `koordination/entscheidungen/einrichten.md` (Zweig `claude/project-thread-cznay1`).

## Stand
- Gebaut und geprüft: Bau und Tests in der CI grün, Bildschirmfotos vom 18.12., Übersetzungen vollständig, Proxy-Tests 95/95.
- **TestFlight:** Der Upload wird versucht. Er klappt erst, wenn der App-Eintrag „Etapio“ bei Apple angelegt ist (gesammelt in `FUER_NIELS_AM_ENDE.md`, Abschnitt „Apple-Einträge“).
- Noch offen vor einer Einreichung: Markenprüfung, Abos anlegen, Anschrift auf Datenschutz- und Hilfeseite, Ihr Ja.
