# Für Niels am Ende (gebündelt)

**28.12.2026: Der Inhaber will vorerst nichts veröffentlichen, auch nicht den KI-Dienst und die Datenschutz-/Hilfeseiten. Erst ganz am Schluss wieder fragen.**

Nur Dinge, die nicht ohne Niels gehen: echtes Geld, Verträge, App-Store-Einreichung, Schlüssel anlegen, Anfragen an fremde Firmen. Je Projekt ein Abschnitt, jeweils mit der Empfehlung, die bis dahin als Annahme gilt.

## Alle Projekte
- **Vor dem Einreichen, neu am 31.12.:** (1) Name, Anschrift und E-Mail auf allen Datenschutz- und Hilfeseiten sind noch Platzhalter. (2) Metriva: In welchen Ländern? Empfehlung: zuerst nur Deutschland, weil Steuersätze und Pflichtangaben nur dort passen. (3) VentoMap: Teilen mit Mitjägern ist gebaut, aber aus; Empfehlung: zum Start aus lassen. (4) Spurenfrei: Der Name kann wie die Zusage „ohne Spuren“ klingen; Empfehlung: anderer Store-Name. (5) Pakete für Familienfreigabe bei Entdeckerfuchs und Spurenfrei in App Store Connect einschalten. (6) Restlos: App zeigt 14,99/2,99 Euro, die Preisliste 26,99/5,99 Euro; Empfehlung: Preisliste.
- **DRINGEND 1 (22.12.) – Apple-Supportfall TestFlight:** Text in koordination/APPLE_SUPPORTFALL.md. Ohne ihn lässt sich keine App installieren.
- **DRINGEND 2 (22.12.) – OpenAI-Guthaben aufladen:** Alle 49 KI-Auswertungen aller Apps antworten „pausiert“ (Lauf 50921348570).
- **Freie KI-Modelle freischalten (optional, ca. 10 Minuten, kostenlos)** – Stand 18.12.: Das Hilfsprogramm `qa/frei_llm.py` erreicht keinen der 4 Anbieter, weil die Arbeitsumgebung diese Adressen sperrt und keine Schlüssel hinterlegt sind. Empfehlung: nur **Groq** freischalten (schnellstes Gratis-Kontingent); die anderen drei bei Bedarf genauso. Ohne das geht alles weiter, nur ohne diese Zusatzhilfe. Schlüssel nie in den Chat schreiben.
  1. Am Mac in Safari oder Chrome oben auf das **+** neben den Tabs klicken, in die Adresszeile `console.groq.com/keys` tippen, Enter. Mit Google oder E-Mail anmelden. Richtig sind Sie, wenn links die Leiste „API Keys“ markiert ist.
  2. Rechts oben auf den Knopf **„Create API Key“** klicken. Als Namen `claude-frei` eintippen, auf **„Submit“** klicken. Es erscheint ein Fenster mit einem langen Text, der mit `gsk_` beginnt. Rechts daneben auf das Kopier-Symbol (zwei Blätter) klicken. Fenster noch offen lassen.
  3. Neuen Tab öffnen (**+**), `claude.ai/code` eintippen, Enter. Links in der Liste einen beliebigen Chat dieses Projekts anklicken. Ganz oben in der Titelzeile des Chats auf den Namen der Umgebung (Wolken-Symbol) klicken, im Menü **„Edit“** (Bearbeiten) wählen.
  4. Im Fenster zum Abschnitt **„Network access“** scrollen. Steht dort „Limited“: darunter in das Feld **„Allowed domains“** `api.groq.com` eintippen und hinzufügen. Das Häkchen bei „Allow package managers“ angehakt lassen.
  5. Im selben Fenster weiter zum Abschnitt **„Network secrets“** (in älteren Fassungen „API credentials“) scrollen, auf **„Add“** klicken. Bei Host/Domain `api.groq.com` eintippen, in das Feld für den Wert mit **Cmd + V** den Schlüssel einfügen. Fehlt dieser Abschnitt: bitte ein Bildschirmfoto des Fensters in den Chat schicken (Cmd + Shift + 4), nicht den Schlüssel.
  6. Unten rechts auf **„Save“** klicken. Das Fenster schließt sich.
  7. Kontrolle: einen neuen Chat starten und schreiben: „Bitte `python3 qa/frei_llm.py --test` ausführen.“ Richtig ist es, wenn bei groq „OK“ statt „nicht verfügbar“ steht.
  Gleiches Vorgehen für die anderen: Cerebras (`cloud.cerebras.ai` → links „API Keys“ → `api.cerebras.ai`), Mistral (`console.mistral.ai/api-keys` → `api.mistral.ai`), NVIDIA (`build.nvidia.com` → oben rechts „Get API Key“ → `integrate.api.nvidia.com`).
- **Zusatzwerkzeuge geprüft (nur zur Kenntnis, nichts zu tun):** Design-Werkzeug „Taste“ und eine Prüf-Regel aus „Superpowers“ sind für alle Chats eingeführt. Ruflo und claude-mem werden wegen schwerer Sicherheitslücken und weil sie Daten wegschicken nicht eingeführt; Caveman ersetzt ein einziger Satz, der genauso viel spart. Bericht: `koordination/werkzeuge/PRUEFUNG.md`.
- OpenAI-Guthaben für Astra (Gegenlesen) ist aufgebraucht – Empfehlung: nur bei Bedarf aufladen; derzeit egal (Inhaber 17.12.).

## wiederwert
- eBay-Entwicklerschlüssel für direktes Einstellen (Klick-Anleitung folgt vom Wiederwert-Chat).
- willhaben/Kleinanzeigen: Partner-Zugang nur über Vertrag – Empfehlung: vorerst ohne, sicherer Weg Kopieren + Börse öffnen.

## bibel (Lucevia, früher Bibel & Glaube)
- App-Eintrag: siehe Abschnitt „Apple-Einträge“ (blockiert TestFlight; Upload wird danach erneut versucht). Bisher: TestFlight-Lauf 50079340810 (17.12.) hat die App fertig gebaut, der Upload scheiterte mit „Error Downloading App Information“ = es gibt noch keinen App-Eintrag. Anleitung: appstoreconnect.apple.com/apps → „+“ → „Neue App“ → iOS, Name „Lucevia: Bibel & Lesepläne“ (falls vergeben „Lucevia – Bibel lesen“), Sprache Deutsch, Bundle-ID com.nielspiter.bibelglaube, SKU bibelglaube → „Erstellen“. Danach lädt der Chat sofort hoch.
- Markenprüfung „Lucevia“ (DPMA/EUIPO/USPTO Kl. 9/41), App-Store-Name weltweit, Domains lucevia.com/.app/.de – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit Lucevia gebaut (HUERDEN.md).
- Datenschutz-/Hilfeseite: Name, Anschrift, E-Mail des Anbieters eintragen (Platzhalter in docs/bibelglaube/*.html).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja). Muttersprachler-Prüfung PL/NL/PT der Store-Texte empfohlen.

## fahrtenbuch (Kilovia, Ordner Wegbuch)
- **App in App Store Connect anlegen** (ca. 3 Minuten, Anleitung in fragen/fahrtenbuch-appstoreconnect.json): Name „Kilovia – Fahrtenbuch“, Bundle-ID `com.nielspiter.wegbuch`, SKU `wegbuch`. Ohne diesen Eintrag lehnt Apple den TestFlight-Upload ab (Stand 17.12.: App fehlt in der Liste von „Apple einrichten“). Danach lädt der Chat die Testversion selbst hoch.
- Zwei Abos anlegen: `wegbuch.premium.yearly` 44,99 €, `wegbuch.premium.monthly` 5,99 €, 7 Tage gratis (Empfehlung; Geld entscheiden Sie).
- **Steuerberater** prüft die 11 Annahmen zum Finanzamt (`Apps/Wegbuch/ANNAHMEN.md`) vor der Veröffentlichung – Empfehlung: Ihr eigener Steuerberater, ca. 1 Stunde. Bis dahin keine Aussage „anerkannt“ im Store.
- Markenprüfung „Kilovia“ (DPMA/EUIPO/USPTO Kl. 9), Domains – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit Kilovia gebaut.
- Datenschutz-/Hilfeseite: Name, Anschrift, E-Mail des Anbieters eintragen (Platzhalter in `docs/wegbuch/*.html`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).

## fangbuch (Finmetra, früher Fangbuch)
- **OpenAI-Guthaben für die App selbst** (nicht nur Astra): Die Foto-Bestimmung der App läuft über OpenAI; mit leerem Guthaben bestimmt auch die Testversion keine Fische, und der KI-Test mit 20 Fischfotos (qa/testfotos/faelle.json) bricht ab. Empfehlung: vor dem Ausprobieren und vor der Einreichung aufladen; danach startet der Chat den KI-Test (KI-Testfotos, recipes=fishing).
- **Preis** in App Store Connect anlegen – Empfehlung (gilt als Annahme): `fangbuch.premium.yearly` 24,99 €/Jahr mit 7 Tagen gratis, `fangbuch.premium.monthly` 4,99 €/Monat, kein Wochenabo.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail des Anbieters eintragen (Platzhalter in `docs/fangbuch/privacy.html`, `support.html`).
- **Markenprüfung „Finmetra“** (DPMA/EUIPO, Kl. 9/42), App-Store-Name, Domains – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit Finmetra gebaut.
- **Am iPhone ausprobieren:** Testkauf, Kündigen, Wiederherstellen, größte Schrift, VoiceOver, Flugmodus (Liste in `Apps/Fangbuch/FREIGABE.md`). TestFlight-Testversion 6 ist da.
- Einreichen zur App-Store-Prüfung (nach Ihrem Ja).

## paket (Pakuno, Ordner Paketlotse)
- App-Eintrag erledigt (18.12.); **Testversion Build 256 auf TestFlight** – bitte in der TestFlight-App ausprobieren.
- **Abos anlegen** – Empfehlung (gilt als Annahme): `paketlotse.plus.yearly` 9,99 €/Jahr mit 7 Tagen gratis, `paketlotse.plus.monthly` 1,99 €/Monat, kein Wochenabo. Gratis: 5 offene Sendungen, 2 offene Rücksendungen.
- **Automatische Statusabfrage (später, optional):** braucht einen Abfrage-Schlüssel (DHL-Schnittstelle kostenlos, aber nur 250 Abfragen/Tag für Dritte; für viele Nutzer ein bezahlter Sammeldienst ab ca. 119 $/Jahr). Empfehlung: erst nach den ersten Nutzern entscheiden; bis dahin öffnet die App die Seite des Paketdienstes (Frage `paket-schluessel`).
- **Markenprüfung „Pakuno“** (DPMA/EUIPO/USPTO Kl. 9/39), App-Store-Name, Domains – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit Pakuno gebaut.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail des Anbieters eintragen (Platzhalter in `docs/paketlotse/privacy.html`, `support.html`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).

## mitschrift (Fonotinta, Ordner Wortlaut)
- App-Eintrag: siehe Abschnitt „Apple-Einträge“ (blockiert TestFlight; Upload wird danach erneut versucht). Bisher: Uploads scheiterten mit „Error Downloading App Information“ = kein App-Eintrag. appstoreconnect.apple.com/apps → „+“ → „Neue App“ → iOS, Name „Fonotinta – Gespräche abschreiben“ (falls vergeben „Fonotinta: Mitschrift“), Sprache Deutsch, Bundle-ID `com.nielspiter.wortlaut`, SKU `wortlaut` → „Erstellen“. Danach lädt der Chat die Testversion selbst hoch.
- **Zwei Abos anlegen** (Empfehlung, gilt als Annahme): `wortlaut.premium.yearly` 29,99 €/Jahr mit 7 Tagen gratis, `wortlaut.premium.monthly` 4,99 €/Monat.
- **Markenprüfung „Fonotinta“** (DPMA/EUIPO/USPTO Kl. 9/42), Domains – Websuche 17.12. ohne Treffer; bis dahin wird mit Fonotinta gebaut.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail eintragen (Platzhalter in `docs/wortlaut/privacy.html`, `support.html`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja). Muttersprachler-Prüfung der Store-Texte PL/NL/PT empfohlen.

## zutatenklar (Listinta, Ordner Zutatenklar)
- **Fachkundiges Gegenlesen der Zutaten-Tabelle halal/koscher** (97 Einträge, `Apps/Zutatenklar/Resources/Lexicon.json`) durch eine sachkundige Person – Empfehlung: vor der Einreichung, ca. 2–3 Stunden, ggf. Kosten. Bis dahin steht in der App überall „ohne Gewähr, kein religiöses Urteil“.
- Markenprüfung „Listinta“ (DPMA/EUIPO/USPTO Kl. 9), App-Store-Name und Domains – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit Listinta gebaut.
- Abos in App Store Connect: `zutatenklar.premium.yearly` 19,99 € (7 Tage gratis), `zutatenklar.premium.monthly` 2,99 € – Empfehlung; Geld entscheiden Sie. (App-Eintrag besteht, TestFlight läuft.)
- Store-Texte 8 Sprachen liegen als Entwurf vor (`Apps/Zutatenklar/docs/store-texte-*.md`) – Muttersprachler-Prüfung empfohlen.
- Einreichen zur App-Store-Prüfung (nach Ihrem Ja).

## handfest (Metriva, Ordner Handfest)
- App-Eintrag „Metriva“ (com.nielspiter.handfest) besteht schon (TestFlight-Uploads bis 1.0.0 (18) gehen durch). Noch nötig in App Store Connect: Abo-Gruppe mit handfest.premium.monthly und .yearly. Empfehlung: 12,99 € / 134,99 €, 7 Tage Test nur beim Jahresabo. Datenschutz-Angaben laut Apps/Handfest/APP.md, Altersfreigabe 4+.
- Markenprüfung „Metriva“ (DPMA/EUIPO/USPTO Kl. 9/42) und Domains. Empfehlung: vor dem Einreichen prüfen; bis dahin wird mit Metriva gebaut.
- Datenschutz- und Hilfeseite: Name, Anschrift und E-Mail des Anbieters eintragen (Platzhalter in docs/handfest/privacy.html und support.html).
- Freigabetest auf dem iPhone (10 Abläufe, Apps/Handfest/SOLL.md Abschnitt 0) und ein Testkauf in TestFlight.
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).

## boerse (Belego, Ordner Boerse)
- ~~App-Eintrag anlegen~~ erledigt (18.12., „Belego: Depot aus Belegen“).
- **Zwei Abos anlegen** (Empfehlung, gilt als Annahme): `depotlupe.plus.yearly` 19,99 €/Jahr mit 7 Tagen gratis, `depotlupe.plus.monthly` 2,99 €/Monat, kein Wochenabo.
- **Rechtsprüfung der Texte** (keine Anlage- und keine Steuerberatung, WpHG/KWG): Empfehlung vor der Einreichung durch eine Anwältin/einen Anwalt für Bank- und Kapitalmarktrecht, ca. 1 Stunde. Die App zeigt nur eigene Belege, keine Kauf-/Verkaufsempfehlungen, keine Kurse.
- **Markenprüfung „Belego“** (DPMA/EUIPO/USPTO Kl. 9/36; Zeichenfolge „LEGO“) – Empfehlung vor der Einreichung; Ersatzname Notavo liegt bereit.
- **Laufende Kurse (später, optional):** braucht eine bezahlte Kurslizenz – Empfehlung: in Fassung 1 ohne (Werte aus den eigenen Auszügen, Datum sichtbar).
- Datenschutz-/Hilfeseite: Name, Anschrift, Support-E-Mail eintragen (Platzhalter in `docs/belego/privacy.html`, `support.html`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).

## partnersuche (PlanDuo, Ordner Verabredet)
- App Store Connect: App „PlanDuo“ anlegen (Bundle com.nielspiter.verabredet), falls der TestFlight-Upload daran scheitert; Abo-Gruppe mit verabredet.plus.monthly (Empfehlung 9,99 €) und verabredet.plus.yearly (59,99 €), keine Probezeit. Altersfreigabe 18+ (Partnersuche).
- Server, Moderation und laufende Kosten (Anbieter, Vertrag) – ohne Server zeigt die App nur Beispiel-Personen. Empfehlung: erst nach dem TestFlight-Test entscheiden.
- Recht: Altersprüfung, DSA-Meldewege, Impressum, AGB, Datenschutzseite mit Anbieter-Anschrift (Platzhalter in docs/verabredet/privacy.html) prüfen lassen.
- Markenprüfung „PlanDuo“ (EUIPO/WIPO Kl. 9/42/45, auch „Plan Duo“, „DuoPlan“), Ersatz Randevo. Empfehlung: vor dem Einreichen.
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja); Prüfnotiz zu Apple 4.3(b) liegt in Apps/Verabredet/SOLL.md Abschnitt 3.

## haushaltsbuch (Quedo, Ordner Monatsrest)
- App-Eintrag: siehe Abschnitt „Apple-Einträge“ (blockiert TestFlight; Upload wird danach erneut versucht). Bisher: appstoreconnect.apple.com/apps → „+“ → „Neue App“ → iOS, Name „Quedo: Haushaltsbuch“ (falls vergeben „Quedo – Haushaltsbuch ohne Bank“), Sprache Deutsch, Bundle-ID `com.nielspiter.monatsrest` (bei Apple schon angelegt), SKU `monatsrest` → „Erstellen“. Danach lädt der Chat die Testversion sofort hoch (Frage `haushaltsbuch-appstore-eintrag`).
- **Abos anlegen** – Empfehlung (gilt als Annahme): `monatsrest.premium.yearly` 29,99 €/Jahr mit 7 Tagen gratis, `monatsrest.premium.monthly` 3,99 €/Monat. Gratis: Eingabe von Hand ohne Grenze, 3 Töpfe, 10 Bon-Fotos im Monat; Premium bis 150 Bon-Fotos.
- **Markenprüfung „Quedo“** (DPMA/EUIPO/USPTO Kl. 9/36), App-Store-Name, Domains – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit Quedo gebaut.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail des Anbieters eintragen (Platzhalter in `docs/monatsrest/privacy.html`, `support.html`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).

## kichat (Klarilo, Ordner Nachgefragt)
- **App-Eintrag in App Store Connect anlegen (ca. 3 Min., nur falls der TestFlight-Upload mit „Error Downloading App Information“ scheitert):** appstoreconnect.apple.com/apps → „+“ → „Neue App“ → iOS, Name „Klarilo – Fragen einfach erklärt“ (falls vergeben „Klarilo: Helfer ab 60“), Sprache Deutsch, Bundle-ID `com.nielspiter.nachgefragt`, SKU `nachgefragt` → „Erstellen“. Danach lädt der Chat erneut hoch.
- Abos anlegen – Empfehlung (gilt als Annahme): `nachgefragt.premium.monthly` 4,99 €, `nachgefragt.premium.yearly` 39,99 €, 3 Fragen täglich gratis, kein Wochenabo.
- Markenprüfung „Klarilo“ (DPMA/EUIPO/USPTO Kl. 9/42), Domains – Empfehlung: vor der Einreichung; bis dahin wird mit Klarilo gebaut.
- Datenschutz-/Hilfeseite: Name, Anschrift, E-Mail des Anbieters eintragen (Platzhalter in `docs/nachgefragt/*.html`).
- Rechtlicher Blick auf KI-Antworten zu Gesundheit/Geld/Recht (die App verweist dort nur an Fachleute) – Empfehlung: einmal vor der Einreichung.
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja). Muttersprachler-Prüfung PL/NL/PT der Store-Texte empfohlen.

## flugtracker (Avinota, Ordner Startbahn)
- App-Eintrag: siehe Abschnitt „Apple-Einträge“ (blockiert TestFlight; Upload wird danach erneut versucht). Bisher: appstoreconnect.apple.com/apps → „+“ → „Neue App“ → iOS, Name „Avinota – Flug-Tracker“ (falls vergeben „Avinota: Flüge & Rechte“), Sprache Deutsch, Bundle-ID `com.nielspiter.avinota` (am 18.12. bei Apple angelegt), SKU `avinota` → „Erstellen“. Danach lädt der Chat die Testversion selbst hoch.
- **Zwei Abos anlegen** (Empfehlung, gilt als Annahme): `avinota.plus.yearly` 19,99 €/Jahr mit 7 Tagen gratis, `avinota.plus.monthly` 2,99 €/Monat.
- **Flugdaten-Anbieter (Geld/Vertrag):** Empfehlung AeroDataBox (über API-Marktplatz, ab ca. 0–30 $/Monat); Alternative FlightAware AeroAPI. Bis zu Ihrem Ja zeigt die App Beispielflüge (überall „Beispiel“) und Eingabe von Hand. Ohne echte Daten ist eine Einreichung im App Store nicht sinnvoll.
- **Rechtstexte Fluggastrechte-Prüfer** (EU 261) vor Veröffentlichung von einer Fachperson prüfen lassen (keine Rechtsberatung, „voraussichtlich“).
- **Markenprüfung „Avinota“** (EUIPO/TMview + USPTO, Klassen 9/39); Ersatzname JetFolio steht bereit.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, E-Mail des Anbieters eintragen (`docs/avinota/*.html`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).

## fernbedienung (Zapuno, Ordner Schaltpult)
- **App-Eintrag in App Store Connect anlegen (ca. 3 Min., blockiert TestFlight – Lauf 50254225541 am 18.12.: App fertig gebaut, Upload scheitert nur daran):** appstoreconnect.apple.com/apps → „+“ → „Neue App“ → iOS, Name „Zapuno“ (falls vergeben „Zapuno: TV-Fernbedienung“), Sprache Deutsch, Bundle-ID `com.nielspiter.schaltpult` (schon bei Apple angelegt), SKU `zapuno` → „Erstellen“. Danach lädt der Chat die Testversion hoch.
- **Preise anlegen** – Empfehlung (gilt als Annahme): `schaltpult.voll.lifetime` 9,99 € einmalig, `schaltpult.voll.yearly` 4,99 €/Jahr, kein Wochenabo, keine Werbung.
- **Am eigenen Fernseher ausprobieren** (Suchen, Koppeln, Lautstärke-Rad, Tastatur) – in der Cloud gibt es keinen echten Fernseher.
- **Multicast-Berechtigung** bei Apple beantragen (kostenlos, Formular) – Suche wird schneller; ohne geht es auch.
- **Markenprüfung „Zapuno“** (DPMA/EUIPO/USPTO Kl. 9), Domains; Datenschutz-/Hilfeseite mit Name, Anschrift, E-Mail des Anbieters.
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja). Begründung je Bildschirm: Apps/Schaltpult/BEGRUENDUNG.md, Vorstellung: Apps/Schaltpult/VORSTELLUNG.md (Zweig claude/fernbedienung-leitbild).
## laufen (Lapio, Ordner Hausrunde)
- App-Eintrag besteht; Testversion „Lapio“ liegt in TestFlight (Lauf 50283968528, 18.12.). Den angezeigten App-Namen in App Store Connect bei Gelegenheit auf „Lapio – Lauf & Rad privat“ ändern.
- **Zwei Abos anlegen** (Empfehlung, gilt als Annahme): `hausrunde.premium.yearly` 24,99 €/Jahr mit 7 Tagen gratis, `hausrunde.premium.monthly` 3,99 €/Monat.
- **iCloud-Abgleich (wahlweise, zwischen eigenen Geräten)**: gilt erst mit Ihrem Ja (gemeinsame Linie „nur lokal“). Bis dahin bleibt alles auf dem iPhone; Bauplan liegt bereit.
- **Markenprüfung „Lapio“** (DPMA/EUIPO/USPTO Kl. 9/42), Domains – Websuche 18.12. ohne App gleichen Namens; bis dahin wird mit Lapio gebaut.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail eintragen (Platzhalter in `docs/hausrunde/privacy.html`, `support.html`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja). Muttersprachler-Prüfung der Store-Texte (`Apps/Hausrunde/STORE.md`) PL/NL/PT empfohlen.

## scanner (Folenda, Ordner Hausakte)
- **Erledigt 18.12.:** App-Eintrag besteht, Testversion ist auf TestFlight hochgeladen (Lauf 50267148066). Bitte in der TestFlight-App ausprobieren.
- **Kauf-Angebote anlegen** – Empfehlung (gilt als Annahme): Jahresabo `hausakte.voll.yearly` 9,99 €/Jahr, Einmalkauf `hausakte.voll.lifetime` 19,99 € (nicht verbrauchbar). Gratis: 15 Papiere + Notfallmappe für die Familie. Kein Wochenabo.
- **Markenprüfung „Folenda“** (DPMA/EUIPO/USPTO Kl. 9/42), App-Store-Name, Domains – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit Folenda gebaut.
- **Recht Ausweis-Kopien:** Die App weist darauf hin, Kopien nur für eigene Zwecke aufzubewahren. Empfehlung: so lassen; kurze anwaltliche Prüfung vor der Einreichung optional.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail eintragen (Platzhalter in `docs/hausakte/privacy.html`, `support.html`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja). Muttersprachler-Prüfung der Store-Texte FR/ES/IT/PT/NL/PL empfohlen.
## fotobearbeitung (Gradino, Ordner Lichtprobe)
- App-Eintrag: siehe Abschnitt „Apple-Einträge“ (blockiert TestFlight; Upload wird danach erneut versucht). Bisher: appstoreconnect.apple.com/apps → „+“ → „Neue App“ → iOS, Name „Gradino“ (falls vergeben „Gradino: Foto richten“), Sprache Deutsch, Bundle-ID `com.nielspiter.lichtprobe`, SKU `gradino` → „Erstellen“. Danach lädt der Chat die Testversion selbst hoch.
- **Preise anlegen** – Empfehlung (gilt als Annahme): `lichtprobe.voll.monthly` 3,99 €/Monat, `lichtprobe.voll.yearly` 24,99 €/Jahr, `lichtprobe.voll.lifetime` 49,99 € einmal; gratis 5 Befunde pro Woche, kein Wasserzeichen.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail eintragen (Platzhalter in `docs/lichtprobe/privacy.html`, `support.html`, Zweig claude/fotobearbeitung-leitbild).
- **Markenprüfung „Gradino“** (DPMA/EUIPO/USPTO Kl. 9), App-Store-Name, Domains – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit Gradino gebaut.
- Store-Texte (8 Sprachen, `Apps/Lichtprobe/docs/store-texte.md`) vor dem Einreichen von Muttersprachlern gegenlesen lassen (Empfehlung).
## sammelklagen (Restitu, Ordner Restitu)
- App-Eintrag: siehe Abschnitt „Apple-Einträge“ (blockiert TestFlight; Upload wird danach erneut versucht). Bisher: TestFlight-Lauf 50254115638 (18.12.) hat die App fertig gebaut, der Upload scheiterte mit „Error Downloading App Information“ = kein App-Eintrag; die App-ID `com.nielspiter.restitu` ist schon bei Apple angelegt (Frage `sammelklagen-appstore-eintrag`). appstoreconnect.apple.com/apps → „+“ → „Neue App“ → iOS, Name „Restitu: Fahrgastrechte“ (falls vergeben „Restitu – Geld zurück ohne Provision“), Sprache Deutsch, Bundle-ID `com.nielspiter.restitu`, SKU `restitu` → „Erstellen“.
- **Zwei Abos anlegen** (Empfehlung, gilt als Annahme): `restitu.plus.yearly` 19,99 €/Jahr mit 7 Tagen gratis, `restitu.plus.monthly` 2,99 €/Monat. Gratis bleiben Prüfen, Klagen-Liste und eine offene Akte.
- **Rechtsprüfung durch eine Anwältin/einen Anwalt** (Empfehlung: Fachanwalt IT-/Verbraucherrecht, ca. 1–2 Stunden): (1) Ist die App reine Information nach RDG § 2 (keine Einzelfallprüfung, Nutzer schickt selbst)? (2) Brief-Vorlagen (Flug, Bahn, Bus, Erinnerung) in 8 Sprachen; (3) Haftungshinweis bei falscher Frist/Berechnung; (4) Nennung von Unternehmen in der Klagen-Liste. Gebaut ist die empfohlene Lösung: Information + Rechnen nach festen Gesetzessätzen, Hinweis „keine Rechtsberatung“, nichts wird im Namen des Nutzers eingereicht.
- **Klagen-Liste mit dem BfJ-Verbandsklageregister abgleichen** (7 Einträge, `Apps/Restitu/Resources/verfahren.json`; das Register ist aus der Arbeitsumgebung gesperrt). Bis dahin steht bei jedem Eintrag „Angaben prüfen“.
- **Markenprüfung „Restitu“** (DPMA/EUIPO/USPTO Kl. 9/45), App-Store-Name, Domains – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit Restitu gebaut.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail eintragen (Platzhalter in `docs/restitu/privacy.html`, `support.html`, Zweig claude/sammelklagen-leitbild).
- Muttersprachler-Prüfung der Store-Texte FR/ES/IT/PT/NL/PL empfohlen (`Apps/Restitu/docs/store-texte.md`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).

## sprachen (Pictolex, Ordner Apps/Wortfang)
- ✓ Testversion in TestFlight (18.12., Lauf 50368726370, „Upload succeeded“). Zum Ausprobieren: TestFlight-App auf dem iPhone → Pictolex.
- Abos anlegen: `wortfang.premium.yearly` 49,99 €, `wortfang.premium.monthly` 8,99 €, 7 Tage gratis (Empfehlung; Geld entscheiden Sie).
- Markenprüfung „Pictolex“ (DPMA/EUIPO/USPTO Kl. 9/41; ähnlich klingende App „LexPix“), Domains – Empfehlung: vor der Einreichung prüfen; Ersatzname Etivoca.
- Datenschutz-/Hilfeseite: Name, Anschrift, E-Mail des Anbieters eintragen.
- Muttersprachler-Prüfung der Store-Texte und des Startpakets PT/NL/PL empfohlen (`Apps/Wortfang/docs/store-texte.md`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).

## fuehrerschein (Etavo, Ordner Vorfahrt)
- App-Eintrag: siehe Abschnitt „Apple-Einträge“ (blockiert TestFlight; Upload wird danach erneut versucht). Bisher: appstoreconnect.apple.com/apps → „+“ → „Neue App“ → iOS, Name „Etavo: Führerschein Theorie“ (falls vergeben „Etavo – Theorie Klasse B“), Sprache Deutsch, Bundle-ID `com.nielspiter.vorfahrt`, SKU `etavo` → „Erstellen“. Danach lädt der Chat die Testversion sofort hoch (Frage `fuehrerschein-appstore-eintrag`).
- **Einmalkauf anlegen** – Empfehlung (gilt als Annahme): „Bis zur Prüfung“ 9,99 € einmalig, kein Abo. Gratis: 15 Fragen und 1 Übungsprüfung am Tag, alle Schilder, 3 Schild-Fotos.
- **Lizenz amtlicher Fragenkatalog** (TÜV|DEKRA arge tp 21, Vertrag + Geld) – Empfehlung: erst nach den ersten Nutzern entscheiden; bis dahin 251 eigene Übungsfragen, nie „amtlich“ genannt.
- **Markenprüfung „Etavo“** (DPMA/EUIPO, Kl. 9/41), Domains – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit Etavo gebaut.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail eintragen (Platzhalter in `docs/vorfahrt/privacy.html`, `support.html` auf claude/fuehrerschein-leitbild).

## vpn (Homevia, Ordner Heimtunnel)
- ~~App-Eintrag~~ erledigt (18.12.); Testversion ist auf TestFlight (Lauf 50309035453).
- **Apple-Regel 5.4:** VPN-Apps im App Store nur von als Organisation angemeldeten Entwicklern. Empfehlung: vor dem Einreichen Apple (App Review) fragen, ob ein reiner Tunnel zum eigenen Router betroffen ist; sonst Konto auf Organisation umstellen (D-U-N-S-Nummer, kostenlos, Firma nötig). TestFlight intern ist davon nach unserem Stand nicht betroffen.
- Markenprüfung „Homevia“ (DPMA/EUIPO/USPTO Kl. 9/38/42), Datenschutz- und Hilfeseite im Netz (Entwurf docs/homevia/privacy.html + support.html: Name, Anschrift, E-Mail eintragen), Werbeaussagen zur FRITZ!Box rechtlich prüfen.
- Anbieter-Server (Geld/Vertrag): Empfehlung nicht nötig – Homevia nutzt den eigenen Router; nur falls später „Streaming im Ausland“ gewünscht.
## uebersetzer (ManuLinea, Ordner Zeilenweise)
- App-Eintrag: siehe Abschnitt „Apple-Einträge“ (blockiert TestFlight; Upload wird danach erneut versucht). Bisher: appstoreconnect.apple.com/apps → „+“ (oben links neben „Apps“) → „Neue App“ → Plattform iOS, Name „ManuLinea“ (falls vergeben „ManuLinea – Handschrift“), Primärsprache Deutsch, Bundle-ID `com.nielspiter.zeilenweise`, SKU `zeilenweise` → „Erstellen“. Der Bau ist grün; ohne diesen Eintrag lehnt Apple den Upload ab. Danach lädt der Chat die Testversion selbst hoch.
- **Abos und Paket anlegen** – Empfehlung (gilt als Annahme): `zeilenweise.premium.yearly` 39,99 €/Jahr mit 7 Tagen gratis, `zeilenweise.premium.monthly` 6,99 €/Monat (beide bis 300 Seiten im Monat), `zeilenweise.pages100` 9,99 € einmalig (100 Seiten). Kein Wochenabo.
- **OpenAI-Guthaben für die App:** Das Lesen der Handschrift läuft über OpenAI. Vor dem Ausprobieren und vor der Erkennungs-Probe mit echten Kurrent-Seiten (Hürde „Erkennungsgüte“) muss Guthaben da sein. Kosten je Seite werden dann gemessen.
- **Markenprüfung „ManuLinea“** (DPMA/EUIPO/USPTO, Klassen 9 und 42), App-Store-Name, Domains – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit ManuLinea gebaut.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail des Anbieters eintragen (Platzhalter in `docs/zeilenweise/privacy.html`, `support.html`).

## medizinwissen (TintaTempo, Ordner Apps/MedizinWissen)
- ~~App-Eintrag anlegen~~ erledigt: Testversion am 18.12. hochgeladen (Lauf 50271662920). Hinweis: Apple verlangt ab April 2027 Bau mit dem iOS-27-Werkzeug (betrifft alle Apps, Bau-Umgebung bis dahin anheben).
- **Abos anlegen** – Empfehlung (gilt als Annahme): `medizinwissen.premium.yearly` 39,99 €/Jahr mit 7 Tagen gratis, `medizinwissen.premium.monthly` 6,99 €/Monat. Gratis bleibt: Lernen mit allen Karten + 3 Fotos/Monat.
- **Rechtliche Abgrenzung Medizinprodukt:** gebaut als reine Lernhilfe (keine Diagnose, keine Behandlungsempfehlung, Hinweise in App/Store, Warnung „keine Patientendaten“). Empfehlung: vor der Einreichung kurz von einer Medizinrechts-Stelle bestätigen lassen (ca. 1 Std.).
- **Markenprüfung „TintaTempo“** (DPMA/EUIPO/USPTO Kl. 9/41/42, Nähe zu „Tempo“), Domains – Empfehlung: vor der Einreichung prüfen; Prüfungsnamen (Physikum, USMLE, MIR, LEK) nur als Suchwörter.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail eintragen (Platzhalter in `docs/medizinwissen/privacy.html`, `support.html`, Zweig claude/medizinwissen-leitbild).
## preisalarme (LimitBell, Ordner Preiswacht)
- App-Eintrag: siehe Abschnitt „Apple-Einträge“ (blockiert TestFlight; Upload wird danach erneut versucht). Bisher: TestFlight-Lauf 50254228474 (18.12.) hat die App fertig gebaut, der Upload scheiterte mit „Error Downloading App Information“ = es gibt noch keinen App-Eintrag. Anleitung: appstoreconnect.apple.com/apps → „+“ → „Neue App“ → iOS, Name „LimitBell: Preisalarm“ (falls vergeben „LimitBell – Wunschpreis“), Sprache Deutsch, Bundle-ID `com.nielspiter.preiswacht`, SKU `preiswacht` → „Erstellen“.
- **Abos anlegen** – Empfehlung (gilt als Annahme): `preiswacht.plus.yearly` 12,99 €/Jahr mit 7 Tagen gratis, `preiswacht.plus.monthly` 1,99 €/Monat. Gratis: 3 Wachen.
- **Recht: AGB der Shops** zum Preisabruf vom iPhone (einzelne gespeicherte Seiten, höchstens etwa stündlich) – Empfehlung: vor der Einreichung kurz anwaltlich prüfen lassen; bis dahin so gebaut, Hinweis „Preise ohne Gewähr“ in der App.
- **Markenprüfung „LimitBell“** (DPMA/EUIPO/USPTO Kl. 9/35), App-Store-Name, Domains – Empfehlung: vor der Einreichung prüfen.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail eintragen (Platzhalter in `docs/preiswacht/*.html`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).
## instrument (NotaVolta, Ordner Notenpult)
- ~~App-Eintrag in App Store Connect anlegen~~ **erledigt 18.12.** (danke!). Früherer Text: Die App-ID ist seit 18.12. angelegt (Lauf 50254804708), der App-Eintrag fehlt. Anleitung: appstoreconnect.apple.com/apps → oben links neben „Apps“ das blaue „+“ → „Neue App“ → Plattform iOS, Name „NotaVolta: Eigene Noten üben“ (falls vergeben „NotaVolta – Noten üben“), Primärsprache Deutsch, Bundle-ID „com.nielspiter.notenpult“ aus der Liste, SKU „notenpult“, Zugriff „Voller Zugriff“ → „Erstellen“. Danach lädt der Chat die Testversion selbst hoch.
- **Preis/Abos** – Empfehlung (gilt als Annahme): `notenpult.premium.yearly` 29,99 €/Jahr mit 7 Tagen gratis, `notenpult.premium.monthly` 4,99 €/Monat, kein Wochenabo. Gratis bleiben ein eigenes Stück, Metronom, Stimmgerät, Tagebuch.
- **Markenprüfung „NotaVolta“** (DPMA/EUIPO/USPTO, Klassen 9/41/42) und Domains – Empfehlung: vor der Einreichung prüfen; Websuche 14.12. ohne Treffer, bis dahin wird mit NotaVolta gebaut.
- **Urheberrecht Notenblätter:** Fotos gehen nur zur Auswertung (Tonart, Takt, Tempo, Abschnitte), keine Notenwiedergabe, nichts gespeichert – Empfehlung: so lassen, vor Einreichung kurz rechtlich bestätigen lassen.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, E-Mail des Anbieters eintragen (wird wie bei den anderen Apps als `docs/notenpult/*.html` angelegt).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).

## fahrzeugcheck (Rondaro – Gebrauchtwagen selbst prüfen)
- ~~App-Eintrag anlegen~~ erledigt (18.12., „Belego: Depot aus Belegen“).
- **Preise (Geld):** Empfehlung, gilt bis dahin als Annahme: `autolupe.premium.monthly` 6,99 €/Monat, `autolupe.premium.yearly` 24,99 €/Jahr, 3 Tage gratis, kein Wochenabo.
- **Markenprüfung „Rondaro“** (EUIPO, DPMA, USPTO, WIPO, Klassen 9 und 42) vor dem Einreichen; Ersatzname Panelo.
- **Datenschutzerklärung:** Name und Anschrift des Verantwortlichen eintragen (docs/autolupe/privacy.html).
- **Einreichen bei Apple** nur mit Ihrem Ja (Messlatte Nr. 11). Empfehlung vorher: ein Test an echten Autos; Spanisch/Italienisch von Muttersprachlern lesen lassen.
## pflanzen (Sepalio, Ordner Blattkunde)
- **App-Eintrag in App Store Connect** (ca. 3 Min., nur falls der TestFlight-Upload „Error Downloading App Information“ meldet): appstoreconnect.apple.com/apps → „+“ → „Neue App“ → iOS, Name „Sepalio – Pflanzen bestimmen“ (falls vergeben „Sepalio: Pflanzen & Pflege“), Sprache Deutsch, Bundle-ID `com.nielspiter.pflanzen`, SKU `pflanzen` → „Erstellen“. Danach lädt der Chat die Testversion selbst hoch.
- **Zwei Abos anlegen** (Empfehlung, gilt als Annahme): `pflanzen.premium.yearly` 24,99 €/Jahr mit 7 Tagen gratis, `pflanzen.premium.monthly` 3,99 €/Monat, kein Wochenabo. Gratis: 3 KI-Auswertungen; Gift, Pflege, Garten, Erinnerungen immer frei.
- **Gift-Hinweise rechtlich prüfen lassen** (Kinder/Hund/Katze aus KI-Auswertung): Empfehlung vor der Einreichung; in der App steht überall „kein Ersatz für Giftnotruf/Tierarzt“, keine Essbarkeit, keine Pilze.
- **Markenprüfung „Sepalio“** (DPMA/EUIPO/USPTO Kl. 9/42), App-Store-Name, Domains – bis dahin wird mit Sepalio gebaut.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail eintragen (Platzhalter in `docs/pflanzen/privacy.html`, `support.html`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja). Muttersprachler-Prüfung der Store-Texte PL/NL/PT empfohlen.
- **iCloud-Abgleich des Gartens** (Soll P11, wahlweise): gilt erst mit Ihrem Ja (gemeinsame Linie „nur lokal“). Bis dahin bleibt alles auf dem iPhone.

## hausaufgaben (Margino, Ordner Rotstift)
- **App-Name in App Store Connect ändern** (ca. 1 Min.): appstoreconnect.apple.com/apps → „Rotstift: Hausaufgaben prüfen“ → links „App-Informationen“ → Name „Margino: Hausaufgaben prüfen“ → „Sichern“. Der App-Eintrag besteht schon, TestFlight läuft darüber.
- **Zwei Abos anlegen** (Empfehlung, gilt als Annahme): `rotstift.premium.yearly` 29,99 €/Jahr mit 7 Tagen gratis, `rotstift.premium.monthly` 5,99 €/Monat, kein Wochenabo. Gratis: 3 Korrekturen.
- **Rechtsprüfung** (Fachanwalt IT-/Datenschutzrecht, ca. 1–2 Std.): Fotos von Kinderarbeiten an einen KI-Dienst in den USA. Gebaut ist die Empfehlung: App nur für Erwachsene, Namen werden vor dem Senden auf dem iPhone geschwärzt, Zustimmung nennt OpenAI, nichts wird gespeichert, nicht an Schulen vermarkten (KI-Verordnung). Unterlagen: `Apps/Rotstift/docs/recherche-bewertungen-2026-12-18.md` Abschnitt 3.
- **Markenprüfung „Margino“** (DPMA/EUIPO/USPTO Kl. 9/41), Domains – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit Margino gebaut.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, E-Mail eintragen (Platzhalter in `docs/rotstift/privacy.html`, `support.html`).
- Muttersprachler-Prüfung der Store-Texte PL/NL/PT empfohlen; Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).


## astrologie (Aspekta, Ordner Astrologie)
- ~~App-Eintrag~~ erledigt: Testversion am 18.12.2026 zu TestFlight hochgeladen (Lauf 50289211040, „Upload succeeded“). Sie erscheint nach Apples Verarbeitung (meist unter 1 Stunde) in der TestFlight-App auf Ihrem iPhone.
- **Zwei Abos anlegen** (Empfehlung, gilt als Annahme): `astrologie.premium.yearly` 34,99 €/Jahr mit 7 Tagen gratis, `astrologie.premium.monthly` 4,99 €/Monat, kein Wochenabo.
- **Apple 4.3 (Astrologie gilt als „voll“):** Einreichen nur mit der Prüfnotiz aus `Apps/Astrologie/STORE.md` (Himmel per Kamera + ehrliches Tagebuch zuerst). Risiko einer Ablehnung bleibt – Empfehlung: trotzdem einreichen, bei Ablehnung einmal mit Video der Kamera-Funktion nachreichen.
- **Markenprüfung „Aspekta“** (DPMA/EUIPO/USPTO Kl. 9/41; es gibt eine Schrift „Aspekta“) und Domains – bis dahin wird mit Aspekta gebaut.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail eintragen (Platzhalter in `docs/astrologie/privacy.html`, `support.html`).
- Muttersprachler-Prüfung der Store-Texte FR/ES/IT/PT/NL/PL empfohlen (Astra-Gegenlesen fiel aus).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).

## eltern (Alternio, Ordner Pendelplan – getrennte Eltern)
- ✓ App-Eintrag erledigt (18.12., „Alternio – Betreuungsplan“, Bundle-ID `com.nielspiter.alternio`); Testversion 266 ist auf TestFlight – bitte auf dem iPhone ausprobieren.
- **Zwei Abos anlegen** (Empfehlung, gilt als Annahme): `pendelplan.premium.yearly` 29,99 €/Jahr mit 7 Tagen gratis, `pendelplan.premium.monthly` 3,99 €/Monat. Nur ein Elternteil braucht Plus.
- **Markenprüfung „Alternio“** (DPMA/EUIPO/USPTO Kl. 9/45) und Domains – Empfehlung: vor der Einreichung; Ersatzname Pontio liegt bereit.
- **Schulferien prüfen:** In der App stehen nur die Sommerferien 2027 aller 16 Länder (aus übereinstimmenden Ferienportalen, kmk.org war gesperrt). Empfehlung: vor der Einreichung einmal mit kmk.org vergleichen (10 Min.) oder den Chat mit Netzfreigabe für kmk.org laufen lassen.
- **Rechtliche Durchsicht (empfohlen, ca. 1 Std.):** Texte sagen bewusst „geordnet und nachvollziehbar“, nie „gerichtsfest“, und „keine Rechtsberatung“. Eine Familienrechtlerin/ein Familienrechtler sollte Bericht-PDF und Store-Text einmal lesen.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail eintragen (Platzhalter in `docs/pendelplan/privacy.html`, `support.html` auf `claude/eltern-leitbild`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).

## zyklus (Calendula, Ordner Zyklus)
- App-Eintrag: siehe Abschnitt „Apple-Einträge“ (blockiert TestFlight; Archiv wird gebaut, Upload scheitert nur daran – zuletzt 19.12.).
- **Datenschutzseite ausfüllen:** in `docs/zyklus/privacy.html` stehen noch Platzhalter für Name, Anschrift und E-Mail. Die Seite ist auf der Bezahlseite, unter „Ich“ und im Store verlinkt; vor dem Einreichen nötig.
- **Ja zu den fruchtbaren Tagen** (Anzeige als Schätzung, abschaltbar, „nicht zur Verhütung geeignet“). Empfehlung: ja – gilt bis dahin als Annahme.
- **Markenprüfung „Calendula“** (DPMA/EUIPO/USPTO Kl. 9/44) vor der Einreichung. Empfehlung: prüfen lassen.
- **Abos anlegen** (Empfehlung, gilt als Annahme): `zyklus.premium.yearly` 35,99 €/Jahr mit 7 Tagen gratis, `zyklus.premium.monthly` 6,99 €/Monat, kein Wochenabo.

## jagdkarte (VentoMap, Ordner JagdKarte)
- App-Eintrag: siehe Abschnitt „Apple-Einträge“ (blockiert TestFlight; Stand 20.12. „Apple einrichten“: App-ID besteht, App-Eintrag fehlt). Danach lädt der Chat die Testversion selbst hoch.
- **Zwei Abos anlegen** (Empfehlung, gilt als Annahme): `jagdkarte.premium.yearly` 22,99 €/Jahr mit 7 Tagen gratis, `jagdkarte.premium.monthly` 2,99 €/Monat (Leitbild Jagdgefährte 24,99 €/Jahr), kein Wochenabo.
- **Netzfreigabe für Gesetzestexte** (gesetze-im-internet.de, Landesrecht-Seiten), damit die Jagdzeiten je Bundesland geprüft eingebaut werden können (Frage `jagdkarte-netz-jagdzeiten`). Bis dahin zeigt die App keine Jagdzeiten.
- **Markenprüfung „VentoMap“** (DPMA/EUIPO/USPTO Kl. 9/42), Domains – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit VentoMap gebaut.
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail des Anbieters eintragen.
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja). Muttersprachler-Prüfung der Store-Texte (FR/ES/IT/PT/NL/PL) empfohlen.

## Apple-Einträge (App Store Connect, je App einmal)
Format: `App-Name · Bundle-ID · SKU · Sprache`. Die Steuerung macht daraus eine einzige Klick-Anleitung.
- Fonotinta – Gespräche abschreiben · com.nielspiter.wortlaut · wortlaut · Deutsch (Projekt mitschrift)
- Lucevia: Bibel & Lesepläne (bibel) · com.nielspiter.bibelglaube · bibelglaube · Deutsch
- TintaTempo/Tintono (medizinwissen) · com.nielspiter.medizinwissen · medizinwissen · Deutsch
- ✓ erledigt (18.12., angelegt als „Avinota – Flug-Tracker“) · Avinota – Flug-Tracker (flugtracker) · com.nielspiter.avinota · avinota · Deutsch
- ~~Pictolex: Wörter aus Fotos (sprachen) · com.nielspiter.wortfang · pictolex · Deutsch~~ – angelegt, Testversion hochgeladen 18.12.
- PlanDuo (partnersuche) · com.nielspiter.verabredet · planduo · Deutsch
- Calendula (zyklus) · com.nielspiter.zyklus · zyklus · Deutsch
- Etapio: Einrichten mit KI (einrichten, Ordner Wohnidee; falls vergeben „Etapio – Raum planen“) · com.nielspiter.wohnidee · wohnidee · Deutsch
- ~~Homevia: VPN nach Hause (vpn) · com.nielspiter.heimtunnel · heimtunnel · Deutsch~~ – angelegt, Testversion hochgeladen 18.12.
- ✓ erledigt (18.12., angelegt als „Alternio – Betreuungsplan“) · Alternio (eltern, Ordner Pendelplan) · com.nielspiter.alternio · alternio · Deutsch
- VentoMap – Revierkarte & Wind (jagdkarte; falls vergeben „VentoMap: Jagd-Revierkarte“) · com.nielspiter.jagdkarte · jagdkarte · Deutsch

## speicher (FotoSaldo, Ordner Lichtung)
- App-Eintrag: siehe Abschnitt „Apple-Einträge“ (blockiert TestFlight; Upload wird danach erneut versucht). Bisher: appstoreconnect.apple.com/apps → „+“ → „Neue App“ → iOS, Name „FotoSaldo“ (falls vergeben „FotoSaldo – Fotos ausmisten“), Sprache Deutsch, Bundle-ID `com.nielspiter.lichtung`, SKU `lichtung` → „Erstellen“. Die App-ID ist schon angelegt (Apple einrichten, 18.12.). Danach lädt der Chat sofort hoch.
- Zwei Abos anlegen – Empfehlung (gilt als Annahme): `lichtung.premium.yearly` 19,99 €/Jahr mit 7 Tagen gratis, `lichtung.premium.monthly` 2,99 €/Monat, kein Wochenabo.
- Markenprüfung „FotoSaldo“ (DPMA/EUIPO/USPTO Kl. 9), App-Store-Name – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit FotoSaldo gebaut.
- Datenschutz-/Hilfeseite: Name, Anschrift, E-Mail des Anbieters eintragen (Platzhalter in `docs/lichtung/*.html`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).

## einrichten (Etapio, Ordner Wohnidee)
- App-Eintrag: siehe Abschnitt „Apple-Einträge“ (blockiert TestFlight: Lauf 50267082321 am 18.12. hat die App gebaut und signiert, Upload scheiterte nur am fehlenden Eintrag; danach erneuter Upload).
- Zwei Abos anlegen – Empfehlung (gilt als Annahme): `wohnidee.premium.yearly` 29,99 €/Jahr mit 7 Tagen gratis, `wohnidee.premium.monthly` 5,99 €/Monat, kein Wochenabo (Marktführer Home AI verkauft Wochenabos teuer, das ist der häufigste Ärger in den Bewertungen).
- Markenprüfung „Etapio“ (DPMA/EUIPO/USPTO Kl. 9/42), App-Store-Name – Empfehlung: vor der Einreichung prüfen; bis dahin wird mit Etapio gebaut.
- Datenschutz-/Hilfeseite: Name, Anschrift, E-Mail des Anbieters eintragen (Platzhalter in `docs/wohnidee/*.html`).
- Einreichen zur App-Store-Prüfung (nach TestFlight und Ihrem Ja).

## gainplate (Kalorama)
- Testversion 207 auf TestFlight ansehen und Rückmeldung geben (Video oder Auswahl) – Empfehlung: bis dahin bleibt alles wie gebaut.
- Datenschutz-/Hilfeseite: Name, Anschrift, E-Mail des Anbieters eintragen (docs/gainplate/privacy.html, support.html); Seiten veröffentlichen.
- Markenprüfung „Kalorama“ (DPMA/EUIPO, Klassen 9/42/44) – Websuche 17.12. ohne Treffer in App Store und US-Klasse 9 (Apps/GainPlate/marke/LIESMICH.md); Empfehlung: vor dem Einreichen TMview prüfen, bis dahin Kalorama.
- Einreichen bei Apple: erst nach Freigaberegel der Messlatte, dann Ihr Ja.

## Apple-Einträge über Ihren Mac (Zugang 2, 20.12.2026 14:20 Wien)
- Die 16 App-Einträge aus koordination/APPLE_EINTRAEGE_ANLEITUNG.md konnte Zugang 2 nicht anlegen: Ihr Mac war für den Cloud-Chat nicht erreichbar (kein Ordner über Remote Control freigegeben, die Liste war leer).
- Was nötig ist, damit wir es selbst machen: auf dem Mac in der Claude-App unter Einstellungen → Claude Code → Remote Control den Ordner „Bauplatz“ freigeben und die App offen lassen. Danach legt der Chat die Einträge im Browser an; Sie bestätigen nur die eine Verbindungsanfrage.
- Alternative ohne Verbindung: die Tabelle in APPLE_EINTRAEGE_ANLEITUNG.md in App Store Connect abtippen (ca. 2 Minuten je App).

- Margino (Rotstift): Soll „Frag nach“ auch bei gespeicherten Arbeiten in der Mappe gehen? Dann müssten die gespeicherten, geschwärzten Fotos erneut an die KI gesendet werden; das Datenblatt (APP.md) verspricht bisher das Gegenteil. Bis zur Entscheidung ist es abgeschaltet.

### Spurenfrei (Allergie-Prüfung, Zweig claude/pruefung-spurenfrei, Zugang 2, 26.12.)
- **Datenschutz-/Hilfeseite:** Name, Anschrift, Support-E-Mail eintragen (Platzhalter in `docs/spurenfrei/privacy.html`, `support.html`). Ohne Adresse teilt „Fehler melden“ den Text statt eine Mail zu öffnen.
- **Name international:** „Spurenfrei“ ist nur deutsch verständlich; ein Name für die anderen 7 Sprachen wird gebraucht (Vorschlag folgt im Bericht).

### Aus der Nachtrunde Zugang 2, 28.12.
- **TensiNote (Pulsbuch):** In welchen Ländern soll die App verkauft werden? Davon hängt die Liste der Notrufnummern ab. Vor dem Verkauf sollte eine medizinische Fachperson die Sätze zu Zielwerten und Schwangerschaft gegenlesen. Dazu gehören die Fragen: Soll der Warnhinweis in der Schwangerschaft schon ab 160/110 kommen (heute für alle erst ab 180 oder 110)? Bis zu welchem Wert darf man ein von der Praxis genanntes Ziel eintragen? (Vorläufig gesetzt: für zu Hause höchstens 145/85, nach der britischen Leitlinie NICE NG136 für Menschen ab 80.)
- **Listinta (Zutatenklar):** Vor dem Verkauf sollte jemand Sachkundiges die Einordnung der Zutaten für halal und koscher gegenlesen.
- **Calendula (Zyklus):** Ihr Ja zur Anzeige der fruchtbaren Tage (als Schätzung, nicht als Verhütung).
- **KI-Dienst veröffentlichen, bevor diese Apps hochgeladen werden:** Briefklar, Autolupe, Zeilenweise, Fangbuch, Ketoblick, Menüwahl, Rasenrat, Leichtraum, Farbsaison, Habgut, Stilfaden, Haarbild, Lächelcheck, Grünteller, Entdeckerfuchs, Pfotencheck, Formwerk, Trinota, Listinta, Pictolex, Etapio, Murento, Margino, NotaVolta, Valtago, TintaTempo, Rondaro, Finmetra, Estimaro, ManuLinea, Klarilo (dort besonders wichtig: die alte Fassung kürzt lange Nachrichten und erkennt keine Krise). Technisch vorbereitet; ausgelöst wird es erst mit Ihrem Ja.
- **Geänderte Datenschutz- und Hilfeseiten veröffentlichen:** bisher Kalorama, Pfotencheck, Formwerk, Menüwahl, Valtago, Rotstift, Entdeckerfuchs; später alle Apps mit KI-Auswertung (Satz, wie lange Antworten auf dem iPhone bleiben). Erst mit Ihrem Ja.
- **Trinota (Bauchgefuehl):** Vor dem Verkauf sollte eine Hebamme oder Ärztin die Liste „was darf ich essen“ und die Warnzeichen gegenlesen.
- **Haarbild:** Drei oder vier Gratis-Checks? Erst der vierte erlaubt einen Vergleich. Empfehlung des Prüfers: vier. Heute sind es drei, der Hinweis steht vor dem Kauf. **Außerdem:** Zwei Fotos je Check würden das Ergebnis „nicht sicher“ nach unserer Rechnung von etwa 47 auf 27 von 100 senken, verdoppeln aber die KI-Kosten je Check. Empfehlung: erst mit echten Doppelfotos messen, dann entscheiden.
- **Wegbuch (Kilovia), eine Frage an die Steuerberatung:** Die App meldet Abweichungen zwischen gemessener Strecke und Tacho erst ab 1 km plus 3 %. Die 3 % sind unsere Annahme, eine amtliche Zahl haben wir nicht gefunden. Reicht das für ein Fahrtenbuch beim Finanzamt? Begründung in `Apps/Wegbuch/ANNAHMEN.md`, Punkt A6.
- **Entdeckerfuchs:** Vor dem Verkauf sollte jemand mit Naturkunde-Wissen das feste Fuchs-Lexikon und die Gefahrenhinweise gegenlesen (entsteht gerade).
- **Avinota (Startbahn):** Vor dem Verkauf sollte jemand mit Reiserecht-Kenntnis die Regeln zu den Fluggastrechten gegenlesen. Eine Frage dabei: Ist „voraussichtlich kein Anspruch“ für den Rückflug richtig, wenn man wegen des ausgefallenen Hinflugs nicht mitfliegen konnte?
- **ManuLinea (Zeilenweise):** Wie gut die App echte alte Handschriften liest, wurde noch nie gemessen. Dafür brauchen wir etwa 20 Fotos echter Briefe oder Kirchenbuchseiten und den veröffentlichten KI-Dienst.
- **Aspekta (Astrologie) und Klarilo (Nachgefragt):** Vor dem Verkauf jede Krisen-Nummer auf der Seite der jeweiligen Stelle bestätigen.
- **Grünteller:** Vor dem Verkauf eine Ernährungsfachkraft über die Tagesziele und die Hinweise zu B12, Jod und Schwangerschaft schauen lassen.
- **Briefklar:** Vor dem Verkauf jemanden mit Rechtskenntnis über Fristen, Klage-Hinweise und die Antwortvorlagen schauen lassen.
- **Metriva (Handfest):** Drei Sätze auf den Rechnungen vom Steuerberater bestätigen lassen: Leistung „noch nicht erbracht“, Skonto und 0 % Steuer.
- **Setfolio (Haltungscheck):** Für die Videoprüfung brauchen wir einige echte Übungsvideos vom iPhone (Kniebeuge, Kreuzheben, Ausfallschritt, je 5 Wiederholungen von der Seite).
- **Ketoblick:** Vor dem Verkauf eine Ernährungs- oder Diabetesfachkraft über die Hinweise zu Medikamenten, Schwangerschaft und Insulin schauen lassen.
- **Kamera-Test am echten iPhone (für alle Foto-Apps):** etwa zehn Fotos hochkant, quer und flach über dem Tisch, dazu ein Selfie. Die Liste steht in `pruefung-apps/nachpruefung/Zeilenweise.md`.
- **Pfotencheck:** Vor dem Verkauf eine Tierärztin oder einen Tierarzt über Warnzeichen, Giftliste und Dringlichkeit schauen lassen.
- **Sepalio (Blattkunde):** Vor dem Verkauf jede Giftnotruf-Nummer einmal auf der Seite der jeweiligen Stelle bestätigen (macht Claude, sobald die Seiten erreichbar sind).
- **Name, Anschrift und E-Mail des Anbieters** fehlen weiter auf den Hilfe- und Datenschutzseiten vieler Apps (einmal für alle).
- **Hilfe-Nummern (Krisen- und Essstörungs-Telefone) vor der Einreichung anrufen oder auf den Originalseiten nachsehen:** Die Seiten waren hier gesperrt, alle Nummern stammen aus Suchauszügen. Liste in `ergebnis/Ketoblick-1.md`.

### Aus der Runde Zugang 1, 30.12.
- **VentoMap (JagdKarte): Sitze und Reviergrenze als Datei an Mitjäger geben?** Ist fertig gebaut, aber abgeschaltet, weil das Leitbild Teilen ausschließt und Ihr Ja verlangt. Empfehlung: ja, die Datei geht nur, wenn man sie selbst verschickt.
- **Finmetra (Fangbuch):** Schonmaße und Schonzeiten für Bayern, Hessen, Niedersachsen und Nordrhein-Westfalen sind mit den amtlichen Seiten verglichen (95 Werte), die Ampel darf dort grün zeigen. NRW wurde ein zweites Mal unabhängig geprüft. Baden-Württemberg ist nicht erreichbar und bleibt gelb. Empfehlung: Vor dem Verkauf eine Stichprobe von Hand; die 38 Merkmalstexte zu den Arten fachlich gegenlesen lassen.
- **Bezahlseite einmal von selbst nach dem ersten eigenen Ergebnis:** jetzt auch in Sepalio, Estimaro, Grünteller, Lächelcheck, Leichtraum, Etapio, FotoSaldo und Alternio (immer schließbar, Gratis-Umfang unverändert). Nicht in Calendula, Farbsaison, Formwerk und Entdeckerfuchs, dort widerspricht es den Regeln der App.
- **Fonotinta (Wortlaut):** Am iPhone eine Stunde aufnehmen, dabei einen Anruf annehmen und die App einmal beenden. **Tintono:** Wecker bei beendeter App, gesperrt und stumm, einige Male testen.
- **KI-Dienst, Schutz gegen Missbrauch:** gebaut und getestet auf `claude/proxy-sammel` (571454901), nicht veröffentlicht: Grenze je Netzadresse, höchstens 3000 Auswertungen je App und Tag, Ablehnung ohne App-Geheimnis. Der stärkste Schutz („App Attest“, Apple bestätigt, dass die Anfrage aus der echten App kommt) braucht eine Änderung in allen Apps und eine neue Berechtigung bei Apple. Empfehlung: vor dem Verkaufsstart in einem Zug für alle Apps.
- **Formwerk:** Die neue Sicherungsdatei enthält Körperfotos ohne Passwort; das steht in der App darunter. Empfehlung: so lassen, der Nutzer legt sie selbst ab.
- **Aspekta:** Heute sind zwei Vergleiche gratis. Der Vorschlag „nur der erste gratis“ würde den Gratis-Umfang verkleinern und ist nicht umgesetzt.

- **Preise: Bei Apple hinterlegt und in der App geplant weichen in acht Apps ab** (gefunden 31.12.; nichts geändert, weil Geld). Quelle Apple: `scripts/asc_preise.json` vom 28.11. (Konkurrenz minus etwa 10 %), Quelle App: `Recipe.swift`. Jahr / Monat in Euro:
  - Valtago: Apple 53,99 / 5,99, App 29,99 / 5,99
  - Briefklar: Apple 21,99 / 3,49, App 34,99 / 5,99
  - Rotstift: Apple 28,99 / 4,99, App 29,99 / 5,99
  - Restlos: Apple 26,99 / 5,99, App 14,99 / 2,99
  - Kalorama: Apple 30,99 / 5,99, App 29,99 / 8,99
  - Etikami: Apple 30,99 / 4,99, App 39,99 / 4,99
  - Metriva: Apple 39,99 / 6,99, App 134,99 / 12,99
  - Formwerk: Apple 39,99 / 6,99, App 39,99 / 9,99
  - Vor dem Verkaufsstart je App eine Zahl festlegen. Verkauft wird immer der Preis bei Apple; die App zeigt im echten Betrieb von selbst diesen.

## Gesammelte Fragen aus den Sollplänen (31.12.2026, nichts davon eilt)
- **Alle Apps:** Namen amtlich prüfen lassen, Preise bestätigen, Anschrift und E-Mail für Datenschutz- und Hilfeseiten (dort stehen Platzhalter).
- **Fachleute zum Gegenlesen:** Pfotencheck (Tierarzt, Gift-Liste), Rasenrat (Pflanzen, Dünger), Spurenfrei (Suchwörter, Allergie-Karte), Avinota (Fluggast-Rechte), Belego (Steuertexte DE, AT, CH), Jagd und Medizin.
- **Homevia:** VPN-Apps nimmt Apple nur von Firmenkonten (Regel 5.4). Firmenkonto nötig, sonst kein Einreichen.
- **Zapuno:** Antrag bei Apple für die WLAN-Suche; Einmalpreis 9,99 € oder 19,99 €; soll es auch 7 Gratis-Tage geben?
- **Etikami:** Abo 39,99/4,99 € oder 62,99/8,99 €; eBay-Entwicklerkonto.
- **Pakuno:** Paketstand automatisch abfragen? Braucht einen Vertrag und kostet Geld.
- **Avinota:** Bezahlter Anbieter für Live-Flugdaten?
- **Quedo:** Widget-Kennung und App-Gruppe bei Apple anlegen, sonst scheitert das Hochladen; Grenze 150 Bons im Monat in Ordnung?
- **Pfotencheck, Rasenrat, Wandklar:** Ergebnis der KI ist bewusst nicht von Hand änderbar (Schutz). Empfehlung: so lassen.
- **Lapio:** Auf den vorbereiteten Hilfeseiten stehen Ersetzungsfehler („Lapion“). Korrektur vor der Veröffentlichung.

## Aus der Fehlersuche vom 1.1.2027 (nichts davon eilt)
- **Sepalio:** Die Giftnotruf-Nummern vor der Veröffentlichung einzeln auf den amtlichen Seiten prüfen; bisher nur aus Suchergebnissen.
- **Pfotencheck:** In der Gift-Liste fehlen Efeu, Tulpe, Monstera, Buchsbaum und Hefe. Ergänzen, sobald ein Tierarzt die Liste prüft.
- **Listinta:** Einige E-Nummern fehlen (E123, E127, E155, E626, E628 bis E634, E1103). Mit Fachleuten ergänzen.
- **FotoSaldo:** In einer geteilten iCloud-Mediathek löscht die App Bilder für alle Teilnehmer. Am Gerät prüfen, ob ein Hinweis nötig ist.
- **App-Gruppen bei Apple (einmalig, etwa 10 Minuten):** Widgets und Teilen-Fenster brauchen je App eine „App Group“ im Apple-Entwicklerkonto. Der hinterlegte Schlüssel darf sie nicht anlegen („Authentication failed“, 1.1.2027). Betroffen: Lucevia, Kalorama, Haarbild, CookTab, Quedo, Pakuno, LimitBell. Bis dahin laufen die Testversionen, nur zeigen diese Widgets keine Daten und das Teilen in die App geht nicht. Namen: `group.com.nielspiter.` und dahinter bibelglaube, gainplate, haarbild, rezeptheft, monatsrest, paketlotse, preiswacht.
