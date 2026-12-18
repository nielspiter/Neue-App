# Zapuno – Fernbedienung für deinen TV (Vorstellung)

Stand 18.12.2026 · Projekt-id `fernbedienung` · Ordner `Apps/Schaltpult` (interner Arbeitsname) · Begründung je Bildschirm: [BEGRUENDUNG.md](BEGRUENDUNG.md) ·
Entscheidungsweg: `koordination/entscheidungen/fernbedienung.md` (Zweig `claude/project-thread-cznay1`)

## In einem Satz
Zapuno macht das iPhone zur Fernbedienung für Samsung-, LG-, Roku-, Google-TV-, Sony- und Philips-Fernseher – über das eigene WLAN, ohne Werbung, mit Grundtasten gratis und einem
fairen Einmalkauf statt Wochenabo.

## Was die App kann
1. **Pult:** rundes Steuerkreuz mit grüner OK-Lampe, Lautstärke-Rad am Rand für den Daumen, Ein/Aus, Zurück, Home, Stumm, Programm, Ziffern, Quelle, Farbtasten.
2. **Tafel:** wenige riesige Tasten für Eltern, Kinder und Gäste; Ändern erst nach 2 Sekunden Festhalten.
3. **Apps:** Netflix, YouTube & Co. direkt am Fernseher starten (Roku, Google TV); bei anderen Marken ehrlich „geht hier nicht“.
4. **Geräte:** Fernseher im WLAN suchen, mit Zulassen/PIN koppeln, mehrere Fernseher mit einem Tipp wechseln, IP von Hand als Ausweg.
5. **Typenschild-Foto:** Rückseite des Fernsehers fotografieren → Marke, Modell, Baujahr, „geht / geht nicht“ und die Anleitung für genau dieses Modell.
6. **Verbindungs-Prüfung:** sagt in 4 Klartext-Zeilen, woran es hakt, und nennt den nächsten Schritt.
7. **Tastatur und Touchpad:** Suchbegriffe an den Fernseher schreiben, wischen statt Pfeile tippen.
8. **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL) mit Sprachwahl im Profil; hell und dunkel nach iPhone-Einstellung.

## Wichtigste Entscheidungen (Details und Alternativen in BEGRUENDUNG.md)
- **Name Zapuno** und **Logo „Meldelicht“** (Claude + Astra einig).
- **Heller Stil „Bereitschaftslicht“** mit Signalgrün als einziger Akzentfarbe (Projektstandard Design).
- **Eigener Nutzen gegen Apple 4.3:** Typenschild-Foto, Prüfung im Klartext, Großtasten-Tafel, Einmalkauf.
- **Preis:** Grundtasten + 1 Fernseher gratis; „Voll“ einmalig 9,99 € oder 4,99 €/Jahr; kein Wochenabo, keine Werbung.
- **Daten:** Tasten gehen nur ins eigene WLAN; nur das Typenschild-Foto geht zur Auswertung (nichts wird gespeichert).
- 18.12.: Fehler behoben – die App stand fest auf Dunkel, der helle Stil war nie zu sehen. Jetzt folgt sie der iPhone-Einstellung.

## Stand
- Bau und Tests in der CI: grün (Prüflauf 49444630308 vom 15.12.; Prüflauf mit der Korrektur vom 18.12. siehe Projektseite).
- Bildschirmfotos aller Bildschirme: `docs/screenshots/Schaltpult-*.jpg` (Lauf „Bildschirmfotos“ 50254222466).
- TestFlight: Lauf 50254225541 gestartet. **Falls er beim Hochladen scheitert**, fehlt nur der App-Eintrag bei Apple (siehe unten, ca. 3 Minuten).

## Was nur Niels tun kann (auch in `koordination/FUER_NIELS_AM_ENDE.md`)
1. **App-Eintrag in App Store Connect anlegen** (falls noch nicht da): appstoreconnect.apple.com/apps → „+“ → „Neue App“ → iOS, Name „Zapuno: TV Fernbedienung“
   (falls vergeben „Zapuno – Fernbedienung für TV“), Sprache Deutsch, Bundle-ID `com.nielspiter.schaltpult`, SKU `schaltpult` → „Erstellen“. Danach lädt der Chat die Testversion hoch.
2. **Preise anlegen:** `schaltpult.voll.lifetime` 9,99 € (einmalig), `schaltpult.voll.yearly` 4,99 €/Jahr (Empfehlung, gilt bis dahin als Annahme).
3. **Am echten Fernseher ausprobieren:** Gerät suchen, koppeln, Lautstärke-Rad, Tastatur – mit Ihrem Fernseher zu Hause (in der Cloud gibt es keinen).
4. Multicast-Berechtigung bei Apple beantragen (kostenlos, Formular) – macht die Suche schneller; ohne geht es auch.
5. Markenprüfung „Zapuno“ (DPMA/EUIPO/USPTO) und Einreichen zur App-Store-Prüfung nach Ihrem Ja.
