# Recherche Marktführer: Driversnote (für Wegbuch)

Stand 14.12.2026 · Regel: `koordination/SOLL.md` (Zweig `cznay1`), Nachtrag 14.12. 19:30 „Mindestumfang der Marktführer-Recherche“ ·
Vorstufe: `LEITBILD.md` · Videos: `video-liste.md` · Abgleich: `SOLL.md` und `Sources/` (Stand Zweig `claude/fahrtenbuch-leitbild`, 14.12.2026).

## 0. Ehrlich: Was erreichbar war und was nicht

| Quelle | Ergebnis am 14.12.2026 |
| --- | --- |
| iTunes-API (`itunes.apple.com/lookup?id=924418916`) und Bewertungs-RSS DE/US | **gesperrt** (curl: Proxy 403 „host not allowed“; WebFetch: Name nicht auflösbar) |
| apps.apple.com, driversnote.helpscoutdocs.com, driversnote.com/.de, youtube.com, reddit.com, appshunter.io | direkt **gesperrt** (Proxy 403 bzw. nicht auflösbar); Reddit ist auch für die Websuche gesperrt |
| Websuche (Suchmaschine mit Seitenauszügen) | **erreichbar**: alle Angaben unten stammen aus Suchauszügen dieser Seiten (App Store, Hilfe-Center, Google Play, Trustpilot, G2, Capterra, Testseiten, YouTube-Titel) |

Folgen: Kein Volltext der App-Store-Seite, keine Bildschirmfoto-URLs (die API war nicht erreichbar), Versionsverlauf nur in Bruchstücken,
Bewertungen nicht aus dem RSS, sondern aus Suchauszügen mehrerer Seiten (Sterne oft nicht sichtbar). Für die volle Tiefe muss der Inhaber
`itunes.apple.com`, `apps.apple.com` und `driversnote.helpscoutdocs.com` in den Netzwerk-Einstellungen der Arbeitsumgebung freigeben;
dann lässt sich Teil 1 und 3 mit dem RSS in wenigen Minuten nachholen.

## 1. App-Store-Seiten (DE und US)

| Feld | DE (`apps.apple.com/de/app/fahrtenbuch-von-driversnote/id924418916`) | US (`apps.apple.com/us/app/mileage-tracker-by-driversnote/id924418916`) |
| --- | --- | --- |
| Name | „Fahrtenbuch von Driversnote“ | „Mileage Tracker by Driversnote“ (NZ/AU: „Vehicle Logbook by Driversnote“, NL „Driversnote rittenregistratie“, FR „Suivi kilométrage: Driversnote“) |
| Untertitel | nicht im Auszug | „Auto-Track Miles & Log Trips“ (ältere Fassung der Seite) |
| Bewertung | 4,7 ★; Anzahl je nach Abruf 1.798 bzw. 2.676 (AT 4,7 / 582–688, CH 4,7 / 228) | 4,8 ★ bei 36.000–39.000 Bewertungen |
| Kategorie, Alter | Finanzen, 4+, Entwickler Driversnote ApS | Finanzen |
| Voraussetzung | iOS 16.4 oder neuer | dto. |
| Preis | gratis mit In-App-Käufen: Monat 14,00 €, Jahr 150,00 €, Jahr mit Gratis-iBeacon 167,99 € (CH: Monat 12 CHF) | Monat 14,00 $ (zweimal gelistet), Jahr 150,00 $, Jahr mit iBeacon 167,99 $ (App Pricing Lab, Stand 24.4.2026, gleiche Werte) |
| Beschreibung (Kern) | steuerkonformes, detailliertes Fahrtenbuch; automatische Erfassung; Einordnung geschäftlich/privat; Kostenrechnung nach amtlichen oder eigenen Kilometersätzen; Export PDF/Excel; Webzugang | „IRS-compliant logs“ für Steuerabzug oder Erstattung; Bericht mit einem Tipp; Aufbewahrung für Prüfungen; eigener Erstattungssatz statt IRS-Satz; Export PDF/Excel; Start ab bestimmter Geschwindigkeit; Urlaubsmodus (Erfassung pausieren); Berichts-Erinnerungen; häufige Adressen speichern; Kilometerstände eintragen; Web mit Sammelbearbeitung und Route neu zeichnen; Hinweis: Standort im Hintergrund kann Akku kosten |
| Versionsverlauf (Bruchstücke) | Fehler beim Laden von Fahrten ohne aktives Fahrzeug behoben; „Login-Probleme, gelegentliche Abstürze und höherer Akkuverbrauch“ behoben; „kleine Fehlerbehebungen und verbesserte Navigation“ | 4.31.2 (12.11.2026, Drittanbieter): Android Auto wieder da, gespeicherte Orte behalten ihre Adresse; voller Posteingang stürzt nicht mehr ab; CarPlay/Android Auto zeigen Strecke, Betrag und Zweck während der Fahrt; ältere Notiz 4.30.1 |
| Bildschirmfotos | **nicht erreichbar** (API gesperrt, Suchauszüge enthalten keine Bildtexte). Fremdes Konzept auf Dribbble ist kein Original und wird nicht verwendet. | dto. |
| Entwickler-Antworten | – | kurze Dankesantworten mit Vornamen (Heinrich, Lauren, Camila); bei Problemen immer „support@driversnote.com“; „Wir empfehlen nicht, die App während der Fahrt zu bedienen“ |

Weitere Zahlen: Google Play 4,6–4,7 ★ bei ca. 35.000–39.500 Bewertungen; Anbieter nennt „über 3 Mio. Nutzer in 70 Ländern“ (G2-Anbieterseite);
Adapty schätzt ca. 100.000 $ Umsatz und 5.000+ Downloads im Monat (Schätzung, nicht belegt).

## 2. Hilfe-Center (driversnote.helpscoutdocs.com): alle gefundenen Artikel

Volltext gesperrt; Titel und Inhalt aus Suchauszügen. 59 Artikel + 11 Bereiche gefunden; die Liste ist **nicht sicher vollständig**
(die Bereichsseiten zeigten im Auszug keine vollständigen Listen). Präfix aller Links: `https://driversnote.helpscoutdocs.com/`.

**Bereiche:** `collection/1-kb-english`, `category/49-getting-started`, `category/118-track`, `category/443-auto-tracking-iphone`, `category/119-trip`,
`category/120-report`, `category/121-account`, `category/122-vehicles-workplace-location`, `category/367-odometer`, `category/398-locations`, `category/145-driversnote-for-teams`.

| Nr. | Link (`article/…`) | Inhalt in einer Zeile |
| --- | --- | --- |
| 1 | 406-what-can-i-do-with-driversnote | Überblick: automatisch erfassen, einordnen, Bericht |
| 2 | 140-get-started | Einrichtungs-Checkliste: App laden, Konto, erste Fahrten laufen von selbst |
| 3 | 115-how-to-create-a-driversnote-account | Konto ist Pflicht; in der App „Get started“ → Angaben |
| 4 | 535-how-to-log-into-the-app | Anmeldung mit Passwort, Einmal-Link oder Code per E-Mail |
| 5 | 55-reset-my-password | Passwort zurücksetzen, Spam prüfen, sonst Support |
| 6 | 139-how-to-change-my-email-address | E-Mail = Benutzername, Änderung nur im Web mit Bestätigung |
| 7 | 314-how-to-change-the-language-of-the-app | Sprache: im Web im Konto, in der App über die iPhone-Einstellungen (ca. 11 Sprachen) |
| 8 | 62-upgrade | Konto und Abo verwalten |
| 9 | 565-how-to-in-app-subscription-on-your-iphone | Abo in der App über Apple (Einstellungen → Dein Abo); Preis weicht vom Webpreis ab; iBeacon nur bei Direktabo |
| 10 | 495-how-to-cancel-my-subscription | Kündigen im Web; Apple-Abos nur im App Store; danach Gratisstufe |
| 11 | 502-help-ive-already-paid-but-my-account-shows-free | bezahlt, aber Konto zeigt „Free“ |
| 12 | 492-is-there-a-free-trial-how-long-does-it-last | Gratisstufe = Test: alles nutzbar, Berichte nur für 15 Fahrten/Monat; gelöschte Fahrten zählen mit |
| 13 | 63-is-driversnote-free | wie lange gilt die Gratisstufe; über 15 Fahrten kein Zwangskauf, aber voller Bericht nur mit Abo |
| 14 | 110-how-to-delete-my-driversnote-account | erst Abo kündigen; Löschen nach 30 Tagen endgültig; vorher Berichte laden |
| 15 | 143-what-happens-if-i-delete-the-app-on-my-phone | App löschen löscht weder Konto noch Daten |
| 16 | 141-how-to-contact-us | Support nur per E-Mail, Rückruf nur nach E-Mail |
| 17 | 148-how-to-track-log-trips | Einführung: Fahrten erfassen und eintragen |
| 18 | 142-auto-tracking-with-motion-detection | Auto-Erfassung per Bewegung; Schalter „Auto track“ auf der Startseite; Einordnungs-Regeln |
| 19 | 52-connecting-the-ibeacon | Auto-Erfassung mit iBeacon (Bluetooth, nicht im iPhone koppeln); nicht zusammen mit Bewegung |
| 20 | 463-how-to-connect-the-ibeacon-in-the-app-android | iBeacon unter Android verbinden |
| 21 | 109-how-to-connect-your-ibeacon-to-a-new-vehicle | iBeacon einem neuen Fahrzeug zuordnen |
| 22 | 149-troubleshooting-for-ibeacons | iBeacon geht nicht: Bluetooth, Batterie, alte Geräte werden getauscht |
| 23 | 162-tracking-configuration-settings-requirements | nötige Handy-Einstellungen; Stromsparen beendet die App → Lücken; Fahrten wöchentlich prüfen |
| 24 | 453-help-my-auto-tracking-is-not-working-iphone | Fehlersuche Auto-Erfassung iPhone |
| 25 | 74-why-location-services | warum Standort „Immer“ nötig ist |
| 26 | 135-troubleshooting-bee-lines-straight-lines-in-trips | gerade Linien = kein Standortzugriff oder andere Standort-Apps |
| 27 | 100-why-cant-i-see-my-trips | Fahrten fehlen: Ursachen |
| 28 | 618-help-my-app-is-crashing-or-freezing | Absturz/weißer Bildschirm: neu starten, neu installieren, Daten bleiben im Konto |
| 29 | 151-use-driversnote-with-carplay-and-siri | Kurzbefehle/CarPlay: Auto-Erfassung aus, Automation „Fahrt starten“ |
| 30 | 104-how-to-log-a-trip-using-gps | Fahrt von Hand live per GPS aufzeichnen |
| 31 | 540-how-to-log-a-trip-manually-in-the-app | Fahrt von Hand: Start/Ziel, Routenvorschläge, Datum, Zweck, Fahrzeug (max. 2 Jahre zurück) |
| 32 | 97-how-to-log-a-trip-manually | Fahrt von Hand auf der Website |
| 33 | 106-how-to-edit-a-trip | Fahrten prüfen und ändern; „Review all“ mit Zusammenfassung; Rückfahrt über ＋ unter der letzten Fahrt; Löschen per Papierkorb; Zusammenfügen nicht möglich |
| 34 | 156-how-to-classify-trips | Posteingang: einordnen und bestätigen; ohne Regel erbt jede Fahrt die letzte Einordnung; langes Drücken auf die Mitteilung = bestätigen/umordnen |
| 35 | 588-how-to-split-trips-in-the-app | Fahrt in der App teilen (aufsplitten) |
| 36 | 78-adding-working-hours | Arbeitszeiten: Fahrten darin = geschäftlich, außerhalb = privat |
| 37 | 60-adding-vehicles | Fahrzeug: Name, Kennzeichen, Häufigkeit Kilometerstand, Art, Land (nicht änderbar) |
| 38 | 96-edit-vehicle | Fahrzeug ändern; Land nur über Archivieren + neu |
| 39 | 399-help-i-logged-trips-under-the-wrong-vehicle | Fahrten beim falschen Fahrzeug |
| 40 | 400-how-to-move-trips-between-vehicles | Fahrten zwischen Fahrzeugen verschieben |
| 41 | 192-how-to-move-trips-between-vehicles-workplaces | Fahrten zwischen Arbeitsplätzen verschieben (Sammelaktion im Web) |
| 42 | 393-how-to-edit-a-workplace | Arbeitsplatz ändern; alte Berichte neu erstellen |
| 43 | 112-how-do-i-set-my-odometer | Kilometerstand in der App eintragen |
| 44 | 373-how-can-the-app-automatically-log-my-odometer | App rechnet Anfangs-/Endstand je Fahrt aus den Ständen; etwa monatlich eintragen |
| 45 | 374-how-to-show-the-odometer-on-my-reports-for-every-drive | Kilometerstand je Fahrt im Bericht zeigen |
| 46 | 207-odometer-inconsistencies-and-troubleshooting | Unstimmigkeit, wenn Stand < erfasste km; über 3 % beheben, 1–3 % freiwillig |
| 47 | 54-creating-a-report | Bericht erstellen; Unstimmigkeiten gelb; Änderungen erst nach „Apply Updates“; Bericht nicht änderbar → neu erstellen |
| 48 | 517-how-to-create-a-report-in-the-mobile-app | Bericht in der App: Download-Symbol → PDF oder Excel |
| 49 | 518-how-to-create-a-report-on-the-website | Bericht im Web |
| 50 | 516-what-does-a-driversnote-report-look-like | Aussehen eines Berichts |
| 51 | 527-how-to-get-a-monthly-mileage-report | Monatsbericht |
| 52 | 407-how-to-create-a-detailed-mileage-logbook-general | ausführliches Fahrtenbuch (allgemein) |
| 53 | 534-how-to-create-a-detailed-mileage-logbook-uk | dto. UK |
| 54 | 533-how-to-create-a-detailed-mileage-logbook-australia | dto. Australien |
| 55 | 421-how-to-submit-a-report | Bericht beim Arbeitgeber einreichen, abgelehnten löschen |
| 56 | 520-how-to-set-up-reporting-periods-and-reminders | Zeiträume (jährlich bis täglich, Monatsmitte); Erinnerung 1 Werktag nach Ende |
| 57 | 154-reporting-periods-reminders | ältere Fassung zu Zeiträumen und Erinnerungen |
| 58 | 146-how-to-unsubscribe-from-emails | Mitteilungen: Posteingang-Erinnerung täglich/wöchentlich/monatlich, Berichts-Erinnerung |
| 59 | 619-how-to-use-the-edit-log | Änderungsprotokoll (DE Pflicht): nur im PDF; Änderungen > 24 h, gelöschte Fahrten; private Fahrten geschwärzt; Einstellungen → Berichtsdetails |

Teams (nicht unser Feld, nur gezählt): 408-intro-to-teams-features, 441-how-to-get-started-for-managers, 593-how-to-change-settings-for-teams-reporting (in den 59 nicht enthalten → zusammen **62 Artikel**).
Aus `LEITBILD.md` bekannt, Titel diesmal nicht gefunden: 108, 418, 444, 446, 485, 522, 580, 592 (Inhalte dort beschrieben). Korrektur: 588 ist „Fahrt aufteilen“, nicht „Fahrt teilen“.

## 3. Nutzerbewertungen (46 ausgewertet)

Das RSS war gesperrt. Ausgewertet wurden 46 einzelne Bewertungen aus Suchauszügen: App Store DE/US/NZ, Google Play, Trustpilot (.dk/.com),
G2, Capterra/Software Advice, justuseapp, AppGrooves. **15 lobend, 31 kritisch** (kritisch = Klage; Sterne sind im Auszug meist nicht
sichtbar, inhaltlich entsprechen sie 1–3 Sternen). Herkunft: ca. 10 DE/deutschsprachig bzw. europäisch, ca. 36 englischsprachig (US/CA/AU/NZ).
Gesamtschnitt bleibt hoch (4,7–4,8): Die Klagen sind wenige, aber sie wiederholen sich.

### Lob (15)
| Thema | Anzahl | Beispiele (wörtlich, kurz) |
| --- | --- | --- |
| Einfache Bedienung, schnell eingerichtet | 7 | „could not be easier to use“ (Trustpilot) · „super easy to use, which is amazing because I'm not a big tech person“ (G2) · „logisch zu bedienen“ (App Store DE) |
| Zuverlässige Erfassung, lückenloses Buch | 4 | „captured every single trip so far in 2026“ (Trustpilot) · „absolut fantastische App für jeden, der beruflich viel unterwegs ist und ein lückenloses Fahrtenbuch führen muss“ (App Store DE) |
| Schneller, freundlicher Support | 3 | „customer support team is also very fast and friendly“ (Trustpilot) · „staff respond quickly“ (Capterra) |
| Steuerfertige Berichte, Wert je Fahrt | 1 | „keeps accurate records of my work trips for taxes … and calculates trip value“ (G2) |

### Klagen (31)
| Thema | Anzahl | Beispiele (wörtlich, kurz) |
| --- | --- | --- |
| Fahrten fehlen, starten zu spät oder enden zu spät, falsche Strecke | 11 | „missing entire trips or starting tracking several kilometres after the trip began“ (Trustpilot) · „seems to forget it's recording my trip after a few minutes“ (justuseapp) · „distances are estimated and not actual recorded“ (Software Advice) |
| Gratisgrenze, Abo, eigene Daten hinter Bezahlschranke | 8 | „locked my recorded trips behind a paywall“ (Google Play) · „no indication … that it was subscription based“ (App Store) · „exceeded the trip limit … but I'm consistently under 15 trips/month“ (Google Play) |
| Abstürze, Einfrieren, Anmeldung klemmt, Daten weg | 5 | „frozen on a white screen“ (Google Play, 8–10-h-Fahrt) · „stuck on the green startup screen“ (Google Play) |
| Akku | 3 | „Terrible battery drain, the "pause auto-tracking" feature does not work“ (Google Play) · „uses a lot of battery life, especially in permanent auto mode“ (Trustpilot) |
| Datenschutz / Cloud | 2 | „my data going to "the cloud"“ (justuseapp) · Datenschutz-Schalter entfernt (AppGrooves) |
| Support nur per E-Mail | 2 | „no phone number“ (Trustpilot) · „only answers your inquiries through email“ |

### Wünsche (aus den Klagen abgeleitet, Häufigkeit)
1. Fahrten nie verlieren und **sofort Bescheid**, wenn die Erfassung aussetzt (11; „trips went unrecorded for a week or more … no alert“).
2. **Faire Gratisstufe**, Grenze vorher sagen, eigene Fahrten immer lesbar und exportierbar (8).
3. **Weniger Schritte** beim Notiz-/Zweck-Eintrag („Why the extra steps and another page to pop up?“, Google Play nach Update 17.8.2026) (2).
4. Stabil auch bei langen Fahrten, Anmeldung darf nie den Zugang sperren (5).
5. Weniger Akku (3), Daten nicht in der Cloud (2), Zwischenstopps erkennen („does not pick up stops between locations easily“, G2) (1).

## 4. Testberichte und Foren (11 Quellen)

| Quelle | Kernaussage |
| --- | --- |
| Timeero, Driversnote Review 2026 | früher Test: 58,9 von 208,3 Meilen fehlten, 3 Geisterfahrten; Nachtest März 2026: lange Fahrten ohne Lücken; im Stop-and-go Start erst nach 300–400 m; Web-App und Import aus Google-Maps-Zeitachse gelobt (Wettbewerber, vorsichtig lesen) |
| MileageWise, Driversnote Review | leicht einzurichten, steuerfertige Berichte; Zuverlässigkeit und Preis dämpfen (Wettbewerber) |
| G2 (14–40 Bewertungen, 4,6) | einfach, Akku, Zwischenstopps |
| Trustpilot driversnote.dk (ca. 156–163) / driversnote.com (8–12, 4,1–4,2) | sehr positiv zum Support; .com-Seite mit harten Abo-Klagen |
| Capterra (4 bzw. 6 Bewertungen, 4,0–4,2) | einfach; Strecken zu kurz geschätzt |
| all4phones.de, kostenlose Fahrtenbuch-Apps im Test | Driversnote Platz 3, „saubere Ordnung bei beruflichen Strecken“, kein halbes Fahrzeugverwaltungs-Programm |
| letsbecrazy.de, 7 Fahrtenbuch-Apps | 15 Fahrten gratis, Pro ca. 11 $/Monat |
| Finanztip, Fahrtenbuch | nennt Kfz-Fahrtenbuch und Driverslog Pro 2 als günstigen Einstieg; elektronisch nur, wenn zeitnah, vollständig, geschlossen; kein eigener App-Test gefunden |
| Stiftung Warentest | **kein** Test zu Fahrtenbuch-Apps gefunden (laut vergleich.org nur allgemeine Hinweise) |
| steuer-katze.de, elektronisches Fahrtenbuch 2026 | keine amtliche Zulassung von Apps; geprüft wird das abgegebene Buch, Manipulationssicherheit entscheidet |
| motor-talk.de Forum „Fahrtenbuch App – anerkannt & gratis“ | Anerkennung je Finanzamt verschieden; Driversnote-Gratisstufe zeitweise nur 10 Fahrten |

Weitere gelesene Vergleichsseiten: omr.com (beste Fahrtenbuch-Apps), vimcar.de (App-Vergleich, Anbieter), Auto Bild (elektronische Fahrtenbücher), hackceleration.com.
Reddit: **nicht erreichbar** (für Abruf und Suche gesperrt).

## 5. Ergebnis

### (a) Funktionsliste des Marktführers und Abgleich mit Wegbuch
Status: **haben wir** = in `Sources/` gebaut (nicht kompiliert) · **besser** = gebaut und über dem Marktführer · **bewusst nicht** = mit Absicht weggelassen ·
**fehlt (geplant)** = noch nicht gebaut, im Soll vorgesehen. Wegbuch-Belege in Klammern.

| # | Funktion Driversnote | Wegbuch | Status |
| --- | --- | --- | --- |
| 1 | Auto-Erfassung per Bewegung + GPS im Hintergrund | noch keine Hintergrund-Erfassung (kein CoreLocation/CoreMotion in `Sources/`) | **fehlt (geplant)**, UEBERGABE Schritt 3 |
| 2 | Auto-Erfassung per iBeacon (Bluetooth-Plakette) | – | bewusst nicht |
| 3 | Schalter „Auto track“ oben links auf der Startseite | – | fehlt (mit Nr. 1) |
| 4 | Urlaubsmodus / Erfassung pausieren | – | fehlt (mit Nr. 1) |
| 5 | Fahrt live starten/stoppen von Hand (GPS) | Fahrt starten/beenden mit Kilometerstand (`startRecording`/`stopRecording`), ohne GPS-Route | haben wir (ohne Karte) |
| 6 | Posteingang mit neuesten Fahrten | Eingang, älteste Frist oben, Fristzelle links (`InboxView`) | besser |
| 7 | Einordnen geschäftlich/privat (US: + Ehrenamt, Arzt) | geschäftlich / Arbeitsweg / privat (`Purpose`) | besser für DE (Arbeitsweg) |
| 8 | Bestätigen je Fahrt (2–3 Tipps) | 1 Wisch rechts/links oder „Stimmt so“ (`InboxView`, `ClassifyView`) | besser |
| 9 | „Review all“ mit Zusammenfassung | „Alle bestätigen“ (`confirmAll`) | haben wir |
| 10 | Mitteilung lang drücken → bestätigen/umordnen | Erinnerungs-Mitteilung ohne Aktionen (`DeadlineReminders`) | fehlt (klein) |
| 11 | Einordnungsregeln: Arbeitszeit, „wie letzte Fahrt“, immer geschäftlich/privat, gespeicherter Ort | Vorschlag aus Ort, früherer Fahrt, Arbeitszeit **mit Begründung „weil …“** (`suggestionBasis`) | besser |
| 12 | Arbeitsplätze (mehrere Arbeitgeber) | – | bewusst nicht (ein Buch je Fahrzeug) |
| 13 | Fahrt von Hand mit Routenvorschlag auf Karte | Fahrt von Hand mit Orten und km aus Tacho, ohne Karte (`TripEditorView`) | haben wir (ohne Karte/Route) |
| 14 | Rückfahrt: ＋ unter letzter Fahrt, Start vorbefüllt | Kilometerstand vorbefüllt (`suggestedOdoStart`), Rückfahrt-Knopf nicht | fehlt (klein) |
| 15 | Fahrt aufteilen (Split) | – | fehlt |
| 16 | Fahrten zusammenführen | auch dort nicht möglich | – |
| 17 | Fahrt löschen | löschen mit Pflicht-Grund, bleibt sichtbar im Buch (`delete(reason:)`) | besser |
| 18 | Notizen und Schlagworte je Fahrt | Notiz, Reisezweck, Geschäftspartner, Umweg (Pflichtangaben DE) | besser für DE; Schlagworte fehlen |
| 19 | Kilometerstand eintragen, App rechnet Anfang/Ende je Fahrt | Kilometerstand je Fahrt und eigene Stände (`OdometerReading`) | haben wir |
| 20 | Unstimmigkeit Kilometerstand gelb (> 3 %) | Lücke als gelbe Zeile „LÜCKE 51 KM“ in der Liste (`OdometerGap`) | besser (sichtbar im Buch, nicht erst im Bericht) |
| 21 | Fahrzeuge (Name, Kennzeichen, Land, Art) | Name, Kennzeichen, Stand Jahresbeginn (`VehicleForm`) | haben wir |
| 22 | Fahrten zwischen Fahrzeugen verschieben | – | fehlt |
| 23 | Gespeicherte Orte (Adresse, ordnen ein) | Orte mit Adresse und Zweck (`PlacesView`) | haben wir |
| 24 | Bericht je Fahrzeug, Zeitraum, Filter, Vorschau | Bericht je Monat/Jahr und Fahrzeug, Summen, Anteil geschäftlich (`ReportView`) | haben wir |
| 25 | Export PDF und Excel | PDF und CSV teilen, Datei liegt sofort bereit (3 Tipps) | besser (schneller) |
| 26 | Bericht nach Änderung nur über „Apply Updates“, Bericht nicht änderbar | Bericht wird immer frisch aus dem Buch gebaut | besser |
| 27 | Änderungsprotokoll (DE Pflicht), **nur im PDF** | Änderungsverlauf je Fahrt **in der App** + Prüfsummen-Kette + Siegelkasten im Bericht (`SealedChain`) | besser |
| 28 | 7-Tage-Hinweis DE | Fristzähler je Fahrt, Erinnerung 2 Tage vorher, „nach Frist eingeordnet“-Vermerk | besser |
| 29 | Berichtszeiträume + E-Mail-Erinnerung | Monat/Jahr; Berichts-Erinnerung am 1. Werktag 9 Uhr (lokal, abschaltbar, 15.12.) | haben wir |
| 30 | Erstattungssatz / Kostenrechnung (amtlich oder eigen) | – | fehlt; geplant: Vergleich Fahrtenbuch gegen 1-%-Regel (SOLL V2) |
| 31 | Kurzbefehle / CarPlay „Fahrt starten“ | – | fehlt |
| 32 | CarPlay/Android Auto: Strecke, Betrag, Zweck während der Fahrt | – | bewusst nicht im ersten Stand |
| 33 | Konto, Anmeldung, Web-Version, Sammelbearbeitung im Web | kein Konto, alles auf dem iPhone | bewusst nicht |
| 34 | Teams, Einreichen beim Arbeitgeber, Freigabe | – | bewusst nicht |
| 35 | KI-Assistent über MCP (ChatGPT/Claude fragen) | – | bewusst nicht |
| 36 | Import aus Google-Maps-Zeitachse | – | bewusst nicht (Cloud) |
| 37 | 11 Sprachen, Sprache über iPhone-Einstellungen | 8 Sprachen, Umschalter **in der App** (Mehr → Sprache) | besser (Umschalter) |
| 38 | Gratisstufe: Berichte bis 15 Fahrten/Monat, gelöschte zählen | 15 neue Fahrten/Monat; Lesen und Export **immer** | besser |
| 39 | Abo in der App (Apple) oder Web | Kern-Bezahlseite (StoreKit 2) | haben wir |
| 40 | Support nur per E-Mail | Hilfeseite `docs/wegbuch/` | – |

Zusätzlich nur bei Wegbuch: Prüfsummen-Kette „Buch prüfen“, gelöschte Fahrten bleiben sichtbar, Pflichtfelder-Prüfung („unvollständig“), 5 Grundstile.
Bilanz: 40 Funktionen · haben wir 8 · besser 13 · bewusst nicht 7 · fehlt 10 · nicht vergleichbar 2 (Nr. 16, 40) (davon groß: Auto-Erfassung mit Schalter und Pause; klein: Mitteilungs-Aktionen, Rückfahrt, Aufteilen, Verschieben, Berichts-Erinnerung, Kurzbefehle, Kostenrechnung).

### (b) Bedienwege-Karte Driversnote (aus Hilfe-Artikeln; Reihenfolge der Reiter weiter unbelegt → Videos)
```
Erster Start: „Get started“ → Konto (E-Mail) → Standort „Immer“ + genau, Bewegung & Fitness, Mitteilungen → Fahrzeug (Land!) → Startseite
Startseite = Posteingang
 ├─ oben links: Schalter „Auto track“
 ├─ Fahrt-Karte antippen → Zweck ändern, Notiz, Fahrzeug → Bestätigen (Papierkorb oben rechts = löschen; „Split“ = aufteilen)
 ├─ „Review all“ → Zusammenfassung → alle bestätigen
 └─ ＋ unter der letzten Fahrt → Rückfahrt (Start vorbefüllt)
Fahrten → Reiter „Alle“ → jede Fahrt ändern
＋ → Fahrt von Hand (Start, Ziel, Route wählen, Datum, Zweck, Fahrzeug) · Fahrt live starten
Bericht → ＋ oben rechts → Fahrzeug, Arbeitsplatz, Zeitraum, Fahrtart, Schlagworte, Kilometerstände → Vorschau → Speichern
       → Download-Symbol → PDF oder Excel → teilen · später „Apply Updates“
Einstellungen → Fahrzeuge · Arbeitsplatz · Arbeitszeiten · Auto-Tracking (Bewegung oder iBeacon, Einordnung nach Arbeitsplatz)
             → Berichtsdetails (Änderungsprotokoll, Kilometerstand) · Berichtszeiträume + Erinnerung · Mitteilungen · Dein Abo · Konto
Außerhalb der App: Mitteilung lang drücken → bestätigen/umordnen · Kurzbefehle/CarPlay „Fahrt starten“ · Web: Sammelbearbeitung, Route neu zeichnen
```
Wegbuch zum Vergleich: Eingang · Fahrten · ＋ · Bericht · Mehr (SOLL.md Abschnitt 2), kein Konto-Schritt im Einstieg.

### (c) Design-Merkmale des Marktführers
- **Farbe:** Hauptfarbe Grün („Persian Green“ #00A380), Nebenfarben sehr helles Blaugrün #EEF8F9 und fast Schwarz #212121 (Brandfetch, Angabe ca. 5 Jahre alt);
  grüner Startbildschirm (Google-Play-Bewertung „green startup screen“). Gelb nur für Kilometer-Unstimmigkeiten im Bericht.
- **Schrift:** nicht belegt (keine Bildschirmfotos erreichbar).
- **Aufbau:** Liste von Fahrt-Karten im Posteingang, Schalter oben links, Plus-Knopf, Berichts-Reiter in der unteren Leiste, Einstellungen als lange Liste;
  Ton sachlich-freundlich, Antworten mit Vornamen.
- **Für Wegbuch:** Grün und „Karte mit Schalter oben links“ meiden; unser Blau #1450A0 / Fristen-Gelb (UEBERGABE) ist klar anders. Gelb für Warnungen
  teilen wir – bei uns nur für Fristen und Lücken, das ist sachlich begründet.

### (d) Schwächen = unsere Chancen
1. **Fahrten gehen verloren, ohne dass man es merkt** (11 Klagen, Timeero-Test). Chance: Lücken-Wächter – Kilometer-Lücken und „seit X Tagen keine Fahrt“ sofort im Eingang zeigen (Lückenzeile gibt es schon).
2. **Gratisgrenze überrascht, eigene Fahrten hinter Bezahlschranke** (8). Chance: Grenze vor dem ersten Eintrag nennen, Zähler „12 von 15“, Lesen und Export immer frei (so gebaut).
3. **Konto, Cloud, Anmeldung klemmt** (5 + 2). Chance: kein Konto, alles auf dem iPhone, startet immer.
4. **Änderungsprotokoll nur im PDF, Bericht muss neu erstellt werden.** Chance: Verlauf je Fahrt in der App, Bericht immer aktuell, Prüfsumme.
5. **Preis 150 €/Jahr bzw. 14 €/Monat.** Chance: Vorschlag 44,99 €/Jahr, 5,99 €/Monat (Inhaber entscheidet).
6. **Zusätzliche Schritte beim Eintragen** (Update 8/2026). Chance: 1 Wisch mit vorgewähltem Zweck und Begründung.
7. **Akku im Dauer-Automodus** (3). Chance: bei der kommenden Auto-Erfassung sparsame Standort-Dienste (Ortswechsel + Bewegung) und offen anzeigen, was es kostet.

### (e) Preise und Bezahlseite
- App Store DE: 14,00 €/Monat, 150,00 €/Jahr, 167,99 €/Jahr mit iBeacon; US gleiche Zahlen in $; Web „Pro“ ca. 11 $/Monat; Teams 11 $ je Fahrer/Monat (2–10), ab 11 auf Anfrage.
- Gratis: alles nutzbar, **Berichte nur für 15 Fahrten im Monat**, gelöschte zählen mit; früher zeitweise 10 (Forum). Keine zeitlich begrenzte Probezeit.
- Bezahlseite: Abo in der App unter Einstellungen → „Dein Abo“; wann sie sich von selbst zeigt, ist **nicht belegt** (Klage: Hinweis „Grenze überschritten“ erscheint dauerhaft, wenn je einmal überschritten – laut Support Absicht, um zum Kauf zu bewegen).
- Kündigen: Apple-Abo im App Store, Direktabo nur im Web.
- Abgleich: MileIQ 40 Fahrten gratis, dann ca. 11,66 $/Monat (jährlich) bzw. 13,99 $ (monatlich), Einordnen per Wisch; Vimcar nur mit eigenem Stecker, ab ca. 18,92–24,90 €/Monat, Einordnen bis 7 Tage danach.

### (f) Quellen (alle abgerufen am 14.12.2026; „Auszug“ = nur über Suchauszug gelesen, Seite selbst gesperrt)
App Store / Store-Daten
1. https://apps.apple.com/DE/app/id924418916 (Auszug)
2. https://apps.apple.com/de/app/fahrtenbuch-von-driversnote/id924418916 (Auszug)
3. https://apps.apple.com/us/app/mileage-tracker-by-driversnote/id924418916 (Auszug)
4. https://apps.apple.com/us/app/mileage-tracker-by-driversnote/id924418916?see-all=reviews&platform=iphone (Auszug)
5. https://apps.apple.com/at/app/924418916?see-all=reviews&platform=iphone (Auszug)
6. https://apps.apple.com/ch/app/fahrtenbuch-von-driversnote/id924418916 (Auszug)
7. https://apps.apple.com/nz/app/vehicle-logbook-by-driversnote/id924418916?see-all=reviews&platform=iphone (Auszug)
8. https://apppricinglab.com/iap/apple/924418916 (Auszug)
9. https://foxdata.com/en/app-marketing-analytics/924418916/as/US/mileage-tracker-by-driversnote/ (Auszug, Versionsverlauf)
10. https://adapty.io/paywall-library/mileage-tracker-2/ (Auszug)
11. https://play.google.com/store/apps/details?id=com.driversnote.driversnote&hl=en_US (Auszug, Bewertungen)

Hilfe-Center: die 62 Artikel und 11 Bereiche aus Abschnitt 2 unter https://driversnote.helpscoutdocs.com/ (alle Auszug).

Anbieter
12. https://www.driversnote.com/pricing (Auszug) · 13. https://www.driversnote.com/classifying (Auszug) · 14. https://www.driversnote.co.nz/blog/whats-new (Auszug)
15. https://www.driversnote.com/insights?type=news (Auszug) · 16. https://www.driversnote.de/blog/beste-fahrtenbuch-app (Auszug) · 17. https://www.driversnote.de/blog/fahrtenbuch-richtig-fuehren (Auszug)
18. https://brandfetch.com/driversnote.dk (Auszug, Farben)

Bewertungen
19. https://www.trustpilot.com/review/driversnote.dk · 20. https://www.trustpilot.com/review/driversnote.com · 21. https://au.trustpilot.com/review/driversnote.dk
22. https://www.g2.com/products/driversnote/reviews · 23. https://www.g2.com/products/driversnote/reviews?qs=pros-and-cons · 24. https://www.capterra.com/p/218160/Driversnote/
25. https://www.softwareadvice.com/product/493778-Driversnote/ · 26. https://justuseapp.com/en/app/924418916/mileage-tracker-by-driversnote/reviews
27. https://appgrooves.com/app/mileage-tracker-by-driversnote-by-driversnote-aps/negative · 28. https://appshunter.io/ios/topics/free-mileage-tracking-apps (alle Auszug)

Tests, Ratgeber, Foren
29. https://timeero.com/reviews/driversnote-review · 30. https://www.mileagewise.com/mileiq-alternative/driversnote-review/ · 31. https://all4phones.de/articles/kostenlose-fahrtenbuch-apps-im-test-diese-5-lohnen-sich-fuer-android-iphone.2281/
32. https://letsbecrazy.de/fahrtenbuch-app/ · 33. https://www.finanztip.de/fahrtenbuch/ · 34. https://www.vergleich.org/elektronisches-fahrtenbuch/ (Stiftung-Warentest-Hinweis)
35. https://steuer-katze.de/elektronisches-fahrtenbuch-2026/ · 36. https://www.motor-talk.de/forum/fahrtenbuch-app-anerkannt-gratis-t7400292.html · 37. https://omr.com/de/reviews/contenthub/beste-fahrtenbuch-apps
38. https://vimcar.de/boxenstopp/blog/fahrtenbuch-app-vergleich · 39. https://www.autobild.de/produktvergleich/elektronische-fahrtenbuecher-im-auto-bild-vergleich-vergleichstabelle-26305069.html
40. https://de.mobexer.com/fahrtenbuch-von-driversnote/com.driversnote.driversnote (wenig vertrauenswürdig) · 41. https://frontdeskreview.com/software/mileage-tracking/driversnote/

Abgleich Nr. 2 und 3
42. https://apps.apple.com/app/id578830929 (MileIQ, Auszug) · 43. https://mileiq.com/pricing · 44. https://timeero.com/reviews/mileiq-review · 45. https://fitsmallbusiness.com/mileiq-review/
46. https://apps.apple.com/app/id1665679289 (Vimcar Logbook, Auszug) · 47. https://play.google.com/store/apps/details?id=com.vimcar.spots · 48. https://www.heise.de/download/product/vimcar-fahrtenbuch-97498

Videos: siehe `video-liste.md` (22 Links).

### (g) Zahlen
| Größe | Wert | Mindestumfang |
| --- | --- | --- |
| Quellen mit Link (ohne Hilfe-Artikel und Videos) | 48 | – |
| Hilfe-Artikel | 62 (+ 11 Bereichsseiten; 8 weitere Nummern aus LEITBILD ohne Titel) | „alle“ – nicht sicher vollständig |
| Nutzerbewertungen | 46 (15 Lob, 31 Kritik) | 40, Hälfte 1–3 ★ – erfüllt, aber **nicht aus dem RSS** und Sterne meist nicht sichtbar |
| Testberichte/Foren | 11 | 6 – erfüllt (Reddit gesperrt, Stiftung Warentest ohne Test) |
| Videos | 22 (siehe `video-liste.md`) | 15 – erfüllt |
| Bildschirmfotos App Store | 0 | alle – **nicht erfüllt** (API gesperrt) |
| Funktionen Marktführer | 40 (haben 8, besser 13, bewusst nicht 7, fehlt 10, nicht vergleichbar 2) | vollständig – Astra liest gegen |
