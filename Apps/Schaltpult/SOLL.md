# Soll-Konzept: Schaltpult (TV-Fernbedienung, die ehrlich sagt, was geht)

## Spitzenplan (30.12.2026)
**Hauptsache:** Das iPhone wird in unter einer Minute zur Fernbedienung und sagt ehrlich, was an diesem Fernseher geht.
**Gewolltes Gefühl:** ruhig und sicher, „ich habe es im Griff“.
**Signaturmoment:** Der gezeichnete Fernseher antwortet in der Farbe der gedrückten Taste, und beim Öffnen einer App gleitet ihr Name von der Taste in seinen Bildschirm. Steht, nichts Neues gebaut.

| Seite | Zweck | Hauptaktion | Weiter |
|---|---|---|---|
| Suche | Fernseher finden | den Treffer antippen | Pult |
| Pult | Fernsehen steuern | Tasten | Apps, Tippen, Tafel |
| Tafel | große Tasten für Eltern und Gäste | Sender antippen | sperren |
| Apps | eine App am Fernseher öffnen | App antippen | Pult |
| Tippen und Wischen | Text und Zeiger | „Senden“ | Pult |
| Fernseher | auswählen, umbenennen, entfernen | Fernseher antippen | Pult, neue Suche |
| Verbindung prüfen | sagen, woran es liegt | der eine nächste Schritt | Pult |
| Ich | Kauf, Sprache, Daten | Zapuno Voll ansehen | Datenblatt |

**A-Regeln, die verletzt waren**
- ✓ R1 Rückgängig: Ein entfernter Fernseher war samt Kopplung sofort und für immer weg. Jetzt steht „Rückgängig“ da, auch auf der Suchseite, wenn es der letzte war. Er kommt gekoppelt an denselben Platz zurück. Sobald ein neuer Fernseher verbunden ist, endet das Angebot.
- ✓ F4 keine Sackgasse: Scheiterte die Liste der Apps, half nur Verlassen. Jetzt „Noch einmal versuchen“, und nach neuer Verbindung lädt sie von selbst.
- ✓ K6 nichts verlieren: Was während des Sendens weitergetippt wurde, verschwand. Ein Lieblingssender mit Name, aber ohne Nummer, ging beim Sichern still verloren.
- ✓ K7 Taste tut, was sie sagt: Zwei Lieblingssender kurz nacheinander mischten ihre Ziffern und schalteten auf einen falschen Sender.
- ✓ R3 Fehlermeldung: Ohne Verbindung hieß es „Kein Kauf gefunden“. Unter der Tastatur blieb „antwortet nicht“ stehen, obwohl der Fernseher wieder da war.

**Weitere Fehler behoben**
- ✓ Google TV: Eine negative Zahl oder unsinnige Länge vom Fernseher beendete die App.
- ✓ Ein leerer Name war möglich. Namen zeigten Zeichen wie „&amp;“.
- ✓ „Alle Daten löschen“ ließ einen Eintrag des Kerns stehen.
- ✓ In Sprachen, die es nicht gibt, mischten sich Englisch und Deutsch. Jetzt überall Englisch. Kalender fest gregorianisch.

**Offen**
- K1, K2: Die Begründung zum Schild kommt in der Sprache des iPhones, auch wenn in der App eine andere gewählt ist. Das liegt im gemeinsamen Kern.
- Lieblingssender gelten für alle Fernseher gemeinsam. Haben zwei Fernseher andere Sendernummern, stimmt nur einer. Vorschlag: je Fernseher eine eigene Belegung.

**Mögliche Probleme**
- Hersteller ändern ihre Schnittstelle: Die Verbindungs-Prüfung nennt den Grund. Prüfen an je einem echten Gerät von Samsung, LG, Roku und Google TV.
- LG gibt das Recht, den laufenden Sender zu lesen, vielleicht nicht frei: Dann fragt Zapuno nicht wieder. Nur am echten Gerät zu belegen.

**Am Gerät prüfen:** Rückgängig-Zeile in größter Schrift und mit VoiceOver, letzten Fernseher entfernen und zurückholen, zwei Sender schnell nacheinander, Wiederherstellen im Flugmodus.
**Nur der Inhaber:** Einmalpreis, Probezeit ja oder nein, Test an echten Fernsehern, Antrag bei Apple für die Suche im WLAN, amtliche Namensprüfung Zapuno.

Stand: 14.12.2026 · Leitbild: Smart Fernbedienung Universal (`LEITBILD.md`), Abgleich TV Remote - Universal Control · Code-Stand: noch kein Code ·
Punktzahl: keine · Vermerk: Vorsprung ungeprüft

## 1. Anspruch
Wer die Fernbedienung verlegt hat, die Eltern beim Fernsehen entlasten will oder Gästen eine einfache Bedienung geben möchte, richtet Schaltpult
**in unter einer Minute** ein: ein Foto vom Typenschild (Rückseite des Fernsehers) oder der alten Fernbedienung genügt, die App erkennt Marke und
Baujahr, sagt ehrlich, ob WLAN-Steuerung möglich ist, und zeigt genau die eine Einstellung, die am Fernseher an sein muss. Danach eine ruhige
Fernbedienung ohne Werbung. Stärkste Alternativen: Herstellerapps (SmartThings, LG ThinQ, Roku – je Marke eine App), Universal-Apps der
Kategorie (Wochenabo, Werbung, „nicht gefunden“), Apple-TV-Fernbedienung im Kontrollzentrum (nur Apple TV).

## 2. Bedarfsblatt
| Wer zahlt | Moment | Wie oft | Heutige Alternative | Modell | Beleg |
| --- | --- | --- | --- | --- | --- |
| Haushalte mit Smart-TV (Samsung, LG, Roku, Google/Android TV, Sony, Philips); Kinder älterer Eltern; Ferienwohnungs-Vermieter | Fernbedienung weg/kaputt/Batterie leer; Eltern kommen nicht zurecht; Gäste | täglich nach Einrichtung | Herstellerapps, Universal-Apps mit Wochenabo | Grundtasten gratis, „Schaltpult Voll“ einmalig + optional Jahr | mittel (US-Markt 134 Mio. $, DE 5.600 Bewertungen beim Führer, Ø 4,05 = Unzufriedenheit) |

Zurückstellen, wenn im Test weniger als 80 % der Testfernseher (Samsung ≥ 2016, LG webOS, Roku, Google TV) in höchstens 3 Tipps verbunden werden.

## 3. Eigener Nutzen gegen Apple 4.3 (Kategorie gilt als voll mit Kopien)
Prüfnotiz-Begründung, was es so nicht gibt:
1. **Einrichtung per Foto (Kern der App-Familie):** Typenschild oder Original-Fernbedienung fotografieren → KI liest Marke, Modellnummer, Baujahr →
   Ergebnis mit Sicherheitsstufe (Trust-Bausteine) und der genauen Anleitung für dieses Modell („Einstellungen › Verbindung › Externe Geräte › Zugriffsbenachrichtigung“).
   Bei Modellen ohne WLAN-Steuerung ehrlich: „Geht nicht – darum“ statt Kauf.
2. **Verbindungs-Prüfung im Klartext:** Prüfprotokoll in 4 Zeilen (gleiches WLAN? Fernseher erreichbar? Zugriff erlaubt? Antwortzeit) mit dem nächsten Schritt.
3. **Großtasten-Tafel:** eine zweite, frei gewählte Tafel mit 4–8 großen Tasten (z. B. Ein/Aus, Lauter/Leiser, ZDF, Tagesschau-App), mit Sperre
   (Ausstieg nur mit langem Druck) – für Eltern, Kinder und Gäste.
4. **Ehrliche Bezahlseite:** Grundtasten gratis und ohne Werbung; kein Wochenabo; Bezahlseite erst, wenn man eine Zusatzfunktion antippt.
Risiko bleibt hoch → Hürde H1.

## 4. Freigabetest
- Foto-Erkennung sagt nie sicher, was sie nicht sicher weiß: Sicherheitsstufe sichtbar, „Modell bestätigen“ immer möglich, Hand-Auswahl als Ausweg.
- Keine Taste ohne Rückmeldung: jede gesendete Taste bestätigt (kurzes Tippgefühl), bei Fehler sofort Klartext statt stillem Versagen.
- Sperrfehler: Bezahlseite vor der ersten funktionierenden Taste; Werbung; Daten (Geräteliste, WLAN-Name) verlassen das Handy.

## 5. Konkurrenz
| App | Stärke | Schwäche | Beleg |
| --- | --- | --- | --- |
| Smart Fernbedienung Universal | viele Marken, US-Führer | Ø 4,05, Abo-Druck (vermutet) | LEITBILD.md |
| TV Remote - Universal Control | meistbewertet US | Wochenabo-Muster der Kategorie | LEITBILD.md |
| Herstellerapps (SmartThings, ThinQ, Roku) | zuverlässig, gratis | je Marke eine App, überladen | Suchauszug alphr.com |
| Apple Remote (Kontrollzentrum) | eingebaut | nur Apple TV | Marktkenntnis |

## 6. Pflicht
| Nr. | Punkt | Woran ein Test es erkennt |
| --- | --- | --- |
| P1 | Menü: Pult (Start) · Tafel · Apps · Geräte · Ich | Bildschirmfoto Leiste |
| P2 | Ersteinrichtung in höchstens 3 Tipps + „Zulassen“ am TV (gefundene Liste) | Zählung |
| P3 | Steuerung über WLAN: Samsung (Tizen, ab 2016), LG (webOS), Roku (ECP), Google/Android TV (Fernbedienungs-Protokoll 2), Sony Bravia (IP-Steuerung), Philips (JointSpace) | Test je Marke |
| P4 | Grundtasten: Ein/Aus, Steuerkreuz + OK, Zurück, Home, Lautstärke, Stumm, Programm, Ziffern, Quelle | Bildschirmfoto |
| P5 | Touchpad und Tastatur (Text an den Fernseher) | Test |
| P6 | App-Starter (installierte TV-Apps, wo die Marke es erlaubt) | Test Roku/LG/Samsung |
| P7 | Foto-Einrichtung (Rezept `schaltpult`, Proxy): Marke, Modell, Baujahr, Anleitung | Test mit Beispielbildern |
| P8 | Ehrliche Bezahlseite: einmalig + Jahr, kein Wochenabo; Grundtasten gratis | Bildschirmfoto |
| P9 | Mehrere Fernseher, Wechsel mit 1 Tipp | Test |
| P10 | 8 Sprachen mit Sprachauswahl im Profil (DE, EN, FR, ES, IT, PT, NL, PL) | check_strings |
| P11 | Suche ohne Multicast-Berechtigung: Bonjour (NSBonjourServices) + Abfrage im eigenen Netz (Unicast) + IP von Hand; mit Berechtigung zusätzlich SSDP | Test |

## 7. Vorsprung
| Nr. | Punkt | Woran ein Test es erkennt |
| --- | --- | --- |
| V1 | **Typenschild-Foto** → Modell + Anleitung für genau dieses Modell | Bildschirmfoto |
| V2 | **Verbindungs-Prüfung** in 4 Klartext-Zeilen mit nächstem Schritt | Bildschirmfoto |
| V3 | **Großtasten-Tafel** mit Sperre | Test |
| V4 | **Lautstärke-Rad**: Daumen dreht am Rand statt 20× tippen | Test |

## 8. Vermeiden
Wochenabo, Werbung, Bezahlseite beim Start, Spiegeln als Lockmittel (Bildschirm spiegeln braucht eine Bildschirm-Aufnahme-Erweiterung → erst Kür, H4),
Marken-Logos der Hersteller, „funktioniert mit allen Fernsehern“, Infrarot-Versprechen.

## 9. Kein KI-Look (Nachtrag 18:15 B, feste Anforderung)
Keine runden Karten mit weichem Schatten, kein 2×2-Kachelraster, keine Symbole in Farbkreisen, kein „Guten Abend“-Kopf, kein Fortschrittsring,
keine Lila/Blau-Verläufe oder Glas, keine Emoji/Funkel-Symbole, keine Schablonen-Seiten. Stattdessen: Anmutung eines echten Bedienpults
(Mischpult, Stellwerk, alte Röhrenradio-Skala) mit bewusster Ungleichheit (Steuerkreuz groß, Ziffern klein), eigene Schrift-Rangordnung (3 Stufen),
eigene Tasten-Symbole als Strichzeichnung, echte Beispielinhalte („Wohnzimmer · LG OLED65C3 · 2023“), Tonfall: knapp, freundlich, technisch ehrlich.
Blindprüfung durch Unter-Agent und Astra.

## 10. Datenblatt
Auf dem Gerät: Geräteliste (Name, IP, Marke, Schlüssel/Token für die Kopplung im Schlüsselbund), Tafel-Einstellungen, Sprache.
Verlässt das Handy nur: das Typenschild-/Fernbedienungs-Foto zur Auswertung, dazu Sprache, Land und eine zufällige Kennung (Proxy, speichert nichts; Zustimmung zur KI-Auswertung des Kerns).
Tastenbefehle gehen nur im eigenen WLAN direkt an den Fernseher, nie ins Internet.

## 11. Preis (Annahme A3)
Leitbild-Kategorie: 6,99 $/Woche, 13,99–39,99 $/Jahr, Lebenslang 29,99–39,99 $. Wir: Grundtasten + 1 Fernseher gratis ohne Werbung;
„Schaltpult Voll“ einmalig 9,99 € (alle Fernseher, Tafel, Tastatur, Touchpad, App-Starter, Foto-Einrichtung unbegrenzt) oder 4,99 €/Jahr.
Abweichung zur Messlatte Nr. 23 (zwei Abos) begründet: Einmalkauf ist hier der ehrliche Vorsprung gegen die Abo-Kategorie → Meldung an die Steuerung.

## 12. Zweiter Schritt
Leitbild hat keine Webversion und kein Konto → entfällt. Kür: Geräteliste über iCloud-Schlüsselbund auf iPad übernehmen; Widget/Kontrollzentrum-Taste (iOS 18) für Lautstärke.

## 13. Hürden (koordination/HUERDEN.md)
H1 Apple 4.3 (volle Kategorie) – Begründung Abschnitt 3 · H2 Multicast-Berechtigung (com.apple.developer.networking.multicast) bei Apple beantragen (kostenlos, Formular) –
bis dahin ohne SSDP · H3 Marken-/Protokollnutzung: Herstellernamen nur beschreibend („für Samsung-Fernseher“), keine Logos; Nutzungsbedingungen der Hersteller-Schnittstellen prüfen ·
H4 Bildschirm spiegeln (Kür) braucht Broadcast-Erweiterung und Streaming-Empfänger am TV (DLNA/Cast) – erst nach Test · H5 Typenschild-Foto an KI-Anbieter (Datenblatt, Zustimmung).

## Marke und Gestaltung (Nachträge 19:40 und 19:50, Stand Teil 2)
- Reihenfolge: Name → Markenidee → Logo → Grundstile → Bildschirm-Varianten, alles aus derselben Markenidee; jede Stufe Claude + Astra, bis 3 Runden.
- Name (Teil 3, vorläufig Claude): **Lampio** (Meldelampe; frei nach Websuche), dann Zaply, Panelo; Kanalo/Tivola/Telino/Dialto mit Konflikten
  (`marke/NAME.md`). Astra-Antwort offen; Marken- und Domain-Prüfung von Hand = Hürde.
- Name: „Schaltpult“ ist Arbeitsname (Annahme A1). Für weltweit nötig: ≥ 8 Namen von Claude und Astra, Prüfung Marken (EUIPO/USPTO),
  App Store, Domains, Aussprache in 8 Sprachen; offen (nächster Schritt Teil 3). Risiko: „Schaltpult“ ist für EN/FR/ES schwer auszusprechen.
- Markenidee (vorläufig, aus dem Stil „Stellwerk“): Das Wohnzimmer-Pult – eine Fernbedienung, die wie ein ruhiges Stellpult arbeitet:
  eine gelbe Meldelampe zeigt, wo der Daumen hin soll; Gleislinien verbinden Geräte und Prüfschritte; Klartext statt Symbolrätsel.
- Logo: vorläufiges Symbol (eckiges Steuerkreuz mit gelbem OK + Lautstärke-Säule) in `Resources/Assets.xcassets`; 6 neue Entwürfe A–F in
  `marke/logo/` (vorläufig A: Lampe über eckigem Steuerkreuz), Astra-Auftrag `frage-logo-schaltpult-1` eingereiht.
- Gebaut ist der bisherige Platz 1 (vorab freigegeben, SOLL.md 18:15); Werte zentral in `Recipe.swift` (Palette, StyleFont), damit ein
  späterer Wechsel nach der Marken-Runde ohne Umbau der Bildschirme geht.
