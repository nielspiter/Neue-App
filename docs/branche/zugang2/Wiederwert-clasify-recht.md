# Wiederwert: clasify genau, Recht der Fernsteuerung, indirekte Wege, Soll-Konzept Übergabe

Stand: 7.12.2026. Das ist eine Einordnung und keine Rechtsberatung. Vor jeder Automatik sollte ein Fachanwalt für IT- und Wettbewerbsrecht prüfen.
**Methode:** Websuche mit Ausschnitten aus den genannten Quellen. Das direkte Abrufen war gesperrt (clasify.com, play.google.com, apps.shopify.com,
northdata, wko.at, onlinemarktplatz.de waren nicht erreichbar). **[unsicher]** heißt: nicht belegt oder nur aus Zweitquellen.
Ergänzt `recherche.md` und `recherche-teil2.md`. Assistenten und Schnittstellen stehen in `vertiefung.md` und werden hier nicht wiederholt.

## Kurzfassung

1. **clasify hat keine offizielle Schnittstelle von Kleinanzeigen.** Der Nutzer meldet sich in einem eingebetteten Fenster bei Kleinanzeigen
   an. Das geht nur mit einem **gewerblichen Konto mit PRO-Paket** [A1]. „Mit Kleinanzeigen abgestimmt“ sagt nur clasify selbst. Es gibt
   keine Bestätigung durch Kleinanzeigen und keinen öffentlichen Partnervertrag [A2][A3].
2. **Kleinanzeigen PRO** gibt es nur für Gewerbe. Ein Privatkonto lässt sich nach den meisten Quellen nicht umwandeln. Mit PRO kommen
   Pflichten wie Impressum und Widerrufsbelehrung [A5][A6]. **Für Wiederwert-Nutzer, also Privatleute, kommt der clasify-Weg nicht infrage.**
3. **Offizielle Händler-Schnittstellen** gibt es bei beiden Börsen nur für Werbung, Immobilien und Fahrzeuge oder Landmaschinen. Für
   private Gebrauchtwaren gibt es keine [A7–A10].
4. **Recht:** Für den Nutzer ist das Hauptrisiko die Kontosperre. Den Anbieter trifft in Deutschland vor allem das Vertrags- und
   Wettbewerbsrecht, und das Risiko steigt stark, sobald eine Börse **ausdrücklich widerspricht** oder **technische Sperren umgangen**
   werden [B1][B4][B6]. Wer Passwörter speichert, haftet zusätzlich nach DSGVO und braucht eine Erlaubnis nach Apple 5.2.2 [B12][C2].
5. **Empfehlung:** Bei Kleinanzeigen, Vinted und willhaben stellt der Mensch selbst ein und Wiederwert hilft nur (Stufe A). Eine Safari-Erweiterung, die nur vorausfüllt,
   kommt später als Test infrage. Automatik gibt es nur mit schriftlicher Zustimmung der Börse.

---

## Teil A – clasify genau

### A.1 Firma und Produkt

| Punkt | Befund | Quelle |
|---|---|---|
| Firma | Clasify GmbH, Dresden, Amtsgericht Dresden HRB 46204 | [A4] |
| Größe, Gründer | nicht gefunden **[unsicher]**; nach dem Auftritt eher ein kleines Team | – |
| Herkunft | Gleiche Firma wie die Chrome-Erweiterung „Kleinanzeigen-Enhanced“ (ab 4,99 €/Monat). clasify soll sie ablösen | [A3][A11] |
| Wandel | Erst eine eigene Kleinanzeigen-Plattform, jetzt ein „Ökosystem, das die großen Marktplätze verbindet … Foto machen, KI erstellt die Anzeige … Prototyp funktioniert mit Kleinanzeigen und eBay“ | [A3] |
| Börsen | Kleinanzeigen und Flinkanzeigen „live“; willhaben und Vinted „experimental“. Andere eigene Seiten sagen „in Planung/im Rollout“, die Angaben widersprechen sich | [A12] |
| App | Android belegt; iOS-Beta laut Forum, im App Store nicht gefunden **[unsicher]** | [A3][A12] |
| Shopify-App | Gestartet am 27.5.2026. Plus 69,90 $, Pro 139,90 $, Premium 229,90 $ im Monat (500/700/1.000 aktive Anzeigen). Die deutsche Seite nennt „Business Pro 139 $“ | [A13] |
| Bewertungen | Keine belastbaren Zahlen gefunden **[unsicher]** | – |

### A.2 Wie clasify bei Kleinanzeigen einstellt

| Schritt | Ablauf laut clasify-Hilfe [A1] |
|---|---|
| 1 | In clasify Business: Integrationen → Kleinanzeigen → Konto hinzufügen |
| 2 | **Ein Anmeldefenster öffnet sich; der Nutzer meldet sich mit seinen Kleinanzeigen-Daten an** (eingebettetes Login, also ein Sitzungs-Cookie; kein OAuth belegt) |
| 3 | Voraussetzung: „Kleinanzeigen PRO-Konto oder passendes PRO-Paket“. Das Profil braucht Name, Ort und **Impressum** |
| 4 | Danach geht alles über clasify: Anzeigen, Nachrichten, Statistik. Die Zahl der Gratis-Anzeigen kommt aus dem Kleinanzeigen-Paket |

- **„API“ von clasify:** Das ist eine Schnittstelle von clasify selbst. Sie ist „in Vorbereitung“ und hat eine Warteliste. Kleinanzeigen bietet sie
  ausdrücklich **nicht** an [A2].
- **„Abgestimmt“:** Der Wortlaut lautet „…ist aber mit Kleinanzeigen abgestimmt und wir stehen mit Kleinanzeigen in Kontakt“ [A3]. Ein ähnlicher Satz
  steht bei Kleinanzeigen-Enhanced: „in direktem Kontakt mit Kleinanzeigen“ [A11]. **Deutung [unsicher]:** Kleinanzeigen duldet das
  bei zahlenden, namentlich bekannten PRO-Händlern. Ein Recht darauf gibt es nicht, auch keinen Vertrag, den man nachlesen kann. Die Duldung kann jederzeit enden.
- **Vinted und willhaben:** Die Anbindung ist „experimentell“. Ein Forenbeitrag erwähnt „Session-Handling“, also ebenfalls eine Anmeldung
  über den Browser und keine Schnittstelle [A12] **[unsicher]**.

### A.3 Kleinanzeigen PRO

| Punkt | Befund | Quelle |
|---|---|---|
| Wer darf PRO haben | Nur gewerbliche Konten. Eine Umwandlung von privat ist nach den meisten Quellen nicht möglich, nötig ist ein neues Konto mit neuer E-Mail. Eine Quelle sagt das Gegenteil | [A5] |
| Pakete | Seit 4.5.2026 für Neukunden PRO Basic, Power und Premium, getrennt nach Bereich (Waren, Fahrzeuge, Dienstleistungen …). Bestandskunden behalten ihr Paket bis Ende 2026 | [A6] |
| Preise | Ältere Einstiegspreise 35/39/49 € netto im Monat. Ein Ratgeber nennt 39/59/99 €. Sondertarif: 15 €/Monat für bis zu 10 Anzeigen mit Waren bis 25 € **[unsicher, widersprüchlich]** | [A5][A6] |
| Ohne PRO | Gewerbliche Anbieter haben je nach Kategorie bis zu 3 Gratis-Anzeigen. Laut einer Quelle laufen sie seit 1.9.2026 nach 30 Tagen ab | [A5][A6] |
| Pflichten | Impressum nach § 5 DDG; mit PRO zentral unter „Rechtliche Angaben“. Dazu kommen nach Gesetz Widerrufsrecht und Gewährleistung, weil Verbraucher im Fernabsatz kaufen | [A5][A14] |

**Folge für Wiederwert:** Wer PRO verlangt, macht aus Privatleuten Händler, mit Kosten, Impressum und Widerrufspflicht. Das passt nicht zur
Zielgruppe. Ein „Händler-Modus“ wäre ein eigenes, späteres Produkt.

### A.4 Offizielle Importwege der Börsen

| Börse | Weg | Für wen | Quelle |
|---|---|---|---|
| Kleinanzeigen | Feed-Import (XML/TSV, „API: TBD“), angelegt durch den Technical Account Manager | **Werbekunden** (Produkt-/Stellenfeeds) | [A7] |
| Kleinanzeigen | OpenImmo-Übertragung aus Makler-Programmen (z. B. FlowFact) | Immobilienmakler | [A8] **[Zweitquelle]** |
| willhaben | Schnittstelle zusammen mit landwirt.com | Landmaschinen-Händler | [A9] |
| willhaben | Übertragung aus Makler-Programmen (FlowFact, 2009) | Makler | [A10] **[alt]** |
| beide | Öffentliche Einstell-Schnittstelle für private Gebrauchtwaren | **nicht gefunden** | Teil 1 |

**Kann Wiederwert Partner werden?** Diese Wege sind für Firmen gedacht, die eigene Ware oder Werbung einstellen. Eine App, die
Anzeigen für fremde Privatkonten einstellt, gehört nicht dazu. Möglich ist nur eine **Einzelvereinbarung** über die Geschäftsentwicklung **[unsicher]**.
Dazu kommt: Kleinanzeigen bietet in der eigenen App seit 2025 eine **eigene KI-Hilfe** an (Foto + Titel → Text) [A15]. Das Interesse, Dritte
anzubinden, dürfte deshalb klein sein.

### A.5 Wie man den clasify-Weg besser gehen könnte

| clasify | Wiederwert besser |
|---|---|
| Nur mit PRO (Gewerbe) | Privat: Übergabe durch den Menschen, kein Konto nötig |
| Login im Fenster, Sitzung beim Anbieter [unsicher] | Keine Zugangsdaten, nichts auf Servern |
| „Abgestimmt“ ohne schriftlichen Beleg | Automatik erst mit **schriftlicher** Erlaubnis, die man Apple vorlegen kann (5.2.2) |
| Viele Börsen „experimentell“ | Je Börse nur so weit, wie es sicher ist (Teil D) |

**Konkrete Schritte für einen möglichen Partnerweg:** (1) Kleinanzeigen und willhaben anschreiben, Kontakt über Werbung/Partner oder
Presse. (2) Anfrage: „Darf Wiederwert für **private** Nutzer eine Anzeige vorausfüllen? Per Link mit Parametern, per Übergabe an eure App oder
per Schnittstelle mit Anmeldung des Nutzers (OAuth)?“ (3) Die Antwort schriftlich ablegen und mit der App bei Apple einreichen. (4) Ohne Antwort
bleibt Stufe A.

---

## Teil B – Recht der Fernsteuerung, Bots und Passwort-Speicherung

### B.1 Warum US-Anbieter das tun

- **Geschäftsmodell:** Abos (Vendoo ab etwa 29 $/Monat, „Crosslisting“-App ab 5,99 $/Monat) und Zusatzfunktionen wie das automatische Entfernen nach einem Verkauf
  [B13][B14].
- **Duldung:** Poshmark und Mercari haben keine Schnittstelle zum Einstellen. Poshmarks Regeln verbieten Automatik beim „Teilnehmen“
  (Liken, Teilen, Folgen). Das Einstellen über ein Werkzeug gilt laut Zweitquelle nicht als solche Teilnahme. Mercari hat einem Nutzer
  geschrieben, Dienste wie Vendoo seien verboten [B13][B15]. Durchgesetzt wird das kaum. Ein Blog vermutet, dass die Börsen mitverdienen,
  weil mehr Ware eingestellt wird [B13] **[Meinung]**. **Klagen von Börsen gegen Crosslister wurden nicht gefunden.**
- **Technik:** Meist läuft eine Browser-Erweiterung in der Sitzung, in der der Nutzer schon angemeldet ist. Ein Passwort wird dabei nicht gespeichert (so für Vendoo
  behauptet) [B16]. Die iOS-App „Crosslisting“ meldet sich in der App an („Fixed Vinted login & publish issue“) [B17].
- **Vinted, EU:** Neue Bedingungen ab Oktober 2026 (EU ab 5.10.; Crosslist nennt den 8.10.). Externe Software ist ohne Erlaubnis verboten.
  Crosslist berichtet von 24-Stunden-Sperren und nimmt keine neuen Vinted-Nutzer mehr auf [B18]. Die Quellen sind Anbieter mit Eigeninteresse.

### B.2 Gerichtsfälle

| Fall | Kern | Bedeutung für Wiederwert | Quelle |
|---|---|---|---|
| eBay v. Bidder's Edge (N.D. Cal. 2000) | Einstweilige Verfügung gegen automatische Abfragen ohne schriftliche Erlaubnis (Besitzstörung). Später durch Intel v. Hamidi eingeschränkt | Börsen können Bots verbieten lassen | [B1] |
| Facebook v. Power Ventures (9th Cir. 2016) | Mit Erlaubnis der Nutzer zuerst in Ordnung, **nach Abmahnung und IP-Sperre** Verstoß gegen CFAA. Die Erlaubnis der Nutzer reicht dann nicht | Ein Widerspruch der Börse ist der Wendepunkt | [B2] |
| hiQ v. LinkedIn (2019–2022) | Öffentliche Daten fallen nicht unter CFAA, aber **AGB-Bruch** (eigenes Konto, Fake-Profile) wurde festgestellt. 500.000 $ und Unterlassung | Wer selbst ein Konto hat, ist an die AGB gebunden | [B3] |
| Meta v. BrandTotal (2022) | Browser-Erweiterung in eingeloggten Nutzerkonten: Haftung aus **Vertrag** festgestellt; CFAA-Teil wird unterschiedlich berichtet; Vergleich | Erweiterungen sind nicht automatisch sicher | [B4] |
| Ryanair v. Booking.com (D. Del.) | Jury-Urteil 2024 wegen CFAA; im Januar 2025 aufgehoben, weil der Schaden unter 5.000 $ lag | CFAA ist schwer durchzusetzen | [B5] |
| **Amazon v. Perplexity** (9th Cir., 4.8.2026) | Ein KI-Agent im Browser des Nutzers: **der Nutzer „greift zu“, nicht der Entwickler**. Einstweilige Verfügung aufgehoben. AGB der Börse bleiben durchsetzbar, die Entscheidung ist eng gefasst | Am nächsten an Wiederwert: Hilfe auf dem Gerät des Nutzers ist eher haltbar; eine Steuerung durch den Anbieter auf seinem Server nicht | [B6] |
| EuGH C-30/14 Ryanair/PR Aviation (2015) | Eine Datenbank ohne gesetzlichen Schutz darf per **AGB** beschränkt werden | Die Verbote in den Börsen-AGB gelten | [B7] |
| BGH I ZR 224/12 (2014) | Screen-Scraping ist **keine** gezielte Behinderung, **nur weil** AGB verletzt werden. Anders kann es sein, wenn **technische Schutzvorrichtungen überwunden** werden | Kein Umgehen von Captchas oder Bot-Sperren | [B8] |
| BGH I ZR 159/10 (2011) | Datenbankrecht (§ 87b UrhG) ist nicht verletzt, wenn nur unwesentliche Teile genommen werden | Wiederwert schreibt eigene Anzeigen und liest nichts aus, also kaum relevant | [B9] |

### B.3 Deutsches Recht (Einordnung)

- **§ 4 Nr. 4 UWG (gezielte Behinderung):** Ein AGB-Verstoß allein reicht nicht [B8]. Es setzt außerdem ein Wettbewerbsverhältnis voraus
  **[unsicher bei Wiederwert]**. Das Risiko steigt, wenn Sperren umgangen werden oder die Last für die Seite merklich wird.
- **§ 826 BGB (sittenwidrige Schädigung):** Die Hürde ist hoch. Für Crosslister wurde kein Fall gefunden **[unsicher]**.
- **§ 87b UrhG:** Wiederwert entnimmt keine Daten aus der Börse, das Risiko ist gering [B9].
- **§ 202a StGB:** Strafbar macht sich nur, wer **eine Zugangssicherung überwindet**, um an Daten zu kommen, die nicht für ihn bestimmt sind [B10]. Mit den eigenen
  Zugangsdaten und der Zustimmung des Nutzers ist das eher fernliegend. Bei umgangenen Captchas ist das offen **[unsicher, keine Rechtsprechung gefunden]**.
- **DSGVO beim Speichern fremder Passwörter:** Das ist eine Verarbeitung personenbezogener Daten und braucht Schutz nach dem Stand der Technik (Art. 32).
  Bei Datenpannen droht Schadensersatz (Art. 82; vergleichbar LG München I 14.3.2024, 44 O 3464/23) [B11]. Im Bankwesen gilt Screen-Scraping
  mit Kundenzugangsdaten neben vorhandenen Schnittstellen als unzulässig (BaFin/EBA) [B12]. Das ist ein Signal, wie Aufsichtsbehörden
  über Passwort-Weitergabe denken.

### B.4 Handlung × Risiko

| Handlung | Risiko Nutzer | Anbieter zivil/UWG | Anbieter Strafrecht | Beleg |
|---|---|---|---|---|
| Text, Fotos, Kopierknöpfe; der Mensch stellt selbst ein | **grün** | grün | grün | – |
| Vorausfüllen im Browser des Nutzers, der Mensch klickt „Aufgeben“ | gelb (Vinted: „keine Drittsoftware“) | gelb: AGB-Verstoß allein nicht unlauter | grün | [B6][B8][B18] |
| Eingebettetes Login in der App, Sitzung bleibt auf dem Gerät | gelb bis rot (Sperre) | gelb; Apple 5.2.2 verlangt eine Erlaubnis | grün | [A1][C2] |
| Automatisch absenden ohne Klick | **rot** (Sperre) | gelb bis rot (Vertrag, nach Widerspruch deutlich) | grün bis gelb | [B2][B18] |
| Passwort auf eigenem Server, Fernsteuerung von dort | rot | **rot** (DSGVO, Haftung, Steuerung durch den Anbieter wie bei Power Ventures) | gelb | [B2][B6][B11] |
| Captcha oder Bot-Sperre umgehen | rot | **rot** (gezielte Behinderung möglich) | gelb (§ 202a offen) | [B8][B10] |
| Weitermachen nach Abmahnung | rot | **rot** | gelb bis rot | [B2] |

---

## Teil C – Indirekte Wege

| Weg | Machbarkeit | Schritte für den Nutzer | Risiko | Begründung |
|---|---|---|---|---|
| **(1) Safari-Web-Erweiterung**, füllt das Formular auf der Börsenseite vor | Ja. Inhalts-Skripte mit Freigabe je Seite; der Nutzer muss jede Seite erlauben [C1]. Unter iOS 26 gibt es Fehlerberichte (Popup, App-Group-Daten, Skript-Verzögerung) [C1] | Einmal in Einstellungen → Safari → Erweiterungen aktivieren und Seite erlauben. Danach: Seite öffnen, Knopf drücken, prüfen, Fotos wählen, „Aufgeben“ | **gelb** | Der Mensch klickt selbst, alles läuft auf dem Gerät (Linie von Perplexity [B6]; List Perfectly hält das bei Vinted für zulässig). Vinted verbietet aber jede Drittsoftware [B18]. Fotos lassen sich per Skript schwer hochladen [unsicher] |
| **(2) WKWebView in der App** mit Vorausfüllen per JavaScript | Technisch ja | In der App bei der Börse anmelden, Daten werden eingefügt, der Nutzer klickt | **gelb bis rot** | Der Nutzer tippt sein Passwort in unsere App, was Vertrauen kostet. Apple 5.2.2: Wer Dienste Dritter nutzt, braucht deren Erlaubnis, ein Nachweis kann verlangt werden [C2]. Bot-Erkennung der Börsen. Die App „Crosslisting“ ist trotzdem im Store [B17] |
| **(3) Eigene iOS-Tastatur**, fügt Felder ein | Ja; braucht „Vollen Zugriff“ für App-Group-Daten. Tippen muss auch ohne gehen (4.4.1) [C3] | Tastatur aktivieren, „Voller Zugriff“ erlauben, in der Börsen-App Feld für Feld einfügen | **grün** (Regeln), Bedienung schwer | Kein Zugriff auf die Börse, nur Texteingabe. Hürde „Voller Zugriff“ (Teil 1) |
| **(4) Teilen-Blatt / Kurzbefehle** | Ja: Text in die Zwischenablage, Fotos ins Album, Börse per Link öffnen | Knopf „An Kleinanzeigen“ → App öffnet sich → Einfügen | **grün** | Normale iOS-Funktionen. Ob die Börsen-Apps geteilte Fotos annehmen: [unsicher] |
| **(5) Formular-Link mit Parametern** | Keine dokumentierten Parameter gefunden [C4] | – | **grün**, falls vorhanden | Es wäre eine Funktion der Börse selbst, aber nicht belegt; vor dem Bau im Browser testen |

---

## Teil D – Soll-Konzept „Übergabe“

| Stufe | eBay | Kleinanzeigen | Vinted | willhaben (AT) |
|---|---|---|---|---|
| **A (jetzt)** | Assistent | **Assistent:** Kopierknöpfe in Feld-Reihenfolge, Album „Wiederwert – Artikel“, Börse öffnen (Weg 4) | Assistent | Assistent |
| **B** | **Offizielle Schnittstelle** über den Proxy (Teil 1) | Anfrage nach Partnerschaft (A.5) | Kein Vinted Pro, weil es nicht zu Privatleuten passt | Anfrage nach Partnerschaft |
| **C (Test)** | – | Safari-Erweiterung „nur vorausfüllen“ (Weg 1), nur bei Zustimmung oder ohne Widerspruch | **nein** (AGB 10/2026) | wie Kleinanzeigen, nachdem der AGB-Wortlaut geprüft ist [unsicher] |
| **Nie** | – | Passwort speichern, Absenden ohne Klick, Sperren umgehen | dito | dito |

**Begründung:** Stufe A hat kein Rechtsrisiko, passt zu „Daten lokal, keine Konten“ und ist schneller als clasify für Privatleute, denn
clasify braucht für Kleinanzeigen PRO. eBay ist die einzige offene Schnittstelle. Bei allen anderen hängt eine Automatik von einer Duldung ab,
die jederzeit enden kann, wie Vinted im Oktober 2026 gezeigt hat.

**Nächste Schritte**
1. Im Browser prüfen: Kleinanzeigen-Nutzungsbedingungen (Ziffer zu Automatik, Zweitquelle Ziffer 5 [B19]), willhaben-AGB, Vinted-AGB 10/2026 im Wortlaut.
2. Prüfen, ob `p-anzeige-aufgeben` Parameter annimmt und ob die Börsen-Apps Fotos über das Teilen-Blatt annehmen.
3. Stufe A bauen und messen, wie lange eine Übergabe in Sekunden dauert.
4. Kleinanzeigen und willhaben anschreiben (A.5), die Antworten für Apple 5.2.2 ablegen.
5. Den Inhaber entscheiden lassen: Verzicht auf Automatik als Grundsatz (Empfehlung: ja). Danach die Meldung an den Strang „Apps zum Branchenführer optimieren“.
6. Vor Stufe C: anwaltliche Kurzprüfung (UWG/AGB) und eine Probe-Einreichung bei Apple.

---

## Quellen

- A1 clasify-Hilfe Konto verbinden: https://clasify.com/business/help/kleinanzeigen-konto-verbinden ; https://clasify.com/business/help/erste-schritte
- A2 clasify Kleinanzeigen-API: https://clasify.com/business/kleinanzeigen-api ; https://clasify.com/plattformen
- A3 Forum zu clasify: https://kleinanzeigen-community.de/t/was-bei-clasify-gerade-passiert-neuausrichtung-als-multiplattform-provider-gatekeeper/2531 ; https://kleinanzeigen-community.de/t/clasify-com-deine-kleinanzeigen-deine-community/2058
- A4 Handelsregister: https://www.northdata.com/Clasify%20GmbH,%20Dresden/HRB%2046204
- A5 PRO, Kontoarten, Impressum: https://kleinanzeigen-ratgeber.de/accounts-erklaert/ ; https://kleinanzeigen-ratgeber.de/ebay-kleinanzeigen-pro-pakete-vergleich/ ; https://themen.kleinanzeigen.de/gewerblich-handeln/ ; https://www.e-recht24.de/impressum/13083-impressum-fuer-ebay-kleinanzeigen.html ; https://www.betterteam.com/de/kleinanzeigen
- A6 PRO-Pakete 2026: https://onlinemarktplatz.de/267016/kleinanzeigen-pro-neue-pakete/ ; https://t3n.de/news/?p=1721243 ; https://www.mobiflip.de/kleinanzeigen-krempelt-pro-abo-komplett-um/
- A7 Kleinanzeigen Technical Documentation: https://advertising.kleinanzeigen.de/support/technical-documentation ; https://ads.kleinanzeigen.de/en/support/documentation
- A8 FlowFact/OpenImmo: https://www.listenchampion.de/top-5-anbieter-fuer-makler-software-in-der-dach-region/
- A9 landwirt.com–willhaben: https://www.landwirt.com/news/wp-json/wp/v2/posts/900
- A10 FlowFact Österreich: https://www.derstandard.at/story/1234370663036/objekt-datenbanken-derstandardat-kooperiert-mit-flowfact-ag
- A11 Kleinanzeigen-Enhanced: https://kleinanzeigen-enhanced.de/anleitung/welche-plattform-uebertragungen-werden-unterstuetzt/ ; https://www.mydealz.de/deals/kleinanzeigen-enhanced-black-week-70-dauerhaft-auf-privaten-jahreslizenzen-17-21112025-2671887
- A12 clasify App/Verkäufer: https://clasify.com/en/app ; https://clasify.com/verkaeufer ; https://clasify.com/business
- A13 Shopify-App: https://apps.shopify.com/clasify ; https://apps.shopify.com/clasify?locale=de
- A14 Gewerbliche Pflichten: https://www.vodafone.de/business/blog/ebay-kleinanzeigen-gewerblich-97116/
- A15 Kleinanzeigen-KI: https://ohn.haendlerbund.de/themen/marktplaetze/kleinanzeigen-leicht-inserieren-ki
- B1 https://law.justia.com/cases/federal/district-courts/FSupp2/100/1058/2478126/ ; https://en.wikipedia.org/wiki/EBay_v._Bidder%27s_Edge
- B2 https://law.justia.com/cases/federal/appellate-courts/ca9/13-17102/13-17102-2016-12-09.html ; https://www.fenwick.com/insights/publications/the-ninth-circuit-holds-that-accessing-a-website-after-receiving-a-cease-desist-letter-is-a-violation-of-the-computer-fraud-and-abuse-act
- B3 https://www.morganlewis.com/blogs/sourcingatmorganlewis/2022/12/linkedin-v-hiq-landmark-data-scraping-suit-provides-guidance-to-data-scrapers-and-web-operators
- B4 https://www.courthousenews.com/judge-rules-brandtotals-data-harvesting-violates-metas-terms-of-use-and-anti-hacking-laws/ ; https://techcrunch.com/2022/10/03/meta-settles-lawsuit-for-significant-sum-against-businesses-scraping-facebook-and-instagram-data
- B5 https://blog.ericgoldman.org/archives/2024/08/ryanair-v-booking-cfaa-trial-ends-with-strangest-possible-outcome-guest-blog-post.htm ; https://news.bloomberglaw.com/litigation/ryanair-wins-jury-verdict-in-scraping-case-against-booking-com
- B6 https://www.cooley.com/news/insight/2026/2026-08-06-ninth-circuit-rules-on-ai-agent-access-to-third-party-websites-under-cfaa ; https://www.wsgr.com/en/insights/ninth-circuit-addresses-cfaa-and-agentic-ai-tools-in-groundbreaking-decision.html ; https://www.cnbc.com/2026/03/10/amazon-wins-court-order-to-block-perplexitys-ai-shopping-agent.html
- B7 https://www.osborneclarke.com/de/insights/besser-keinen-gesetzlichen-datenbankschutz-eugh-lasst-vertragliche-beschrankungen-von-datenbanknutzung-zu-wenn-die-datenbank-nicht-gesetzlich-geschutzt-ist
- B8 https://www.lto.de/recht/hintergruende/h/bgh-urteil-izr22412-screen-scraping-flugdaten-automatisiert-auslesen-ryanair-reiseportal ; https://www.ra-plutte.de/bgh-zum-automatisierten-auslesen-fremder-websites-via-screen-scraping/
- B9 https://www.otto-schmidt.de/blog/it-recht-blog/sind-datenbanken-gegen-screen-scraping-geschutzt-ITBLOG0001400.html ; https://rewis.io/urteile/urteil/rlw-21-06-2011-i-zr-15910/
- B10 https://www.gesetze-im-internet.de/stgb/__202a.html ; https://www.ferner-alsdorf.de/zugangssicherung-202a/
- B11 https://www.gesetze-bayern.de/Content/Rtf/Y-300-Z-GRURRS-B-2024-N-5479?all=False
- B12 https://www.it-finanzmagazin.de/?p=217351 ; https://edpb.europa.eu/system/files/2021-06/edpb_guidelines_202006_psd2_afterpublicconsultation_de.pdf
- B13 https://frompenniestoplenty.squarespace.com/blog/vendoo-review ; https://mylabelhaven.blogspot.com/2025/03/does-ebay-poshmark-and-mercari-allow.html
- B14 https://crosslist.com/crosslist-vs-vendoo
- B15 https://blog.vendoo.co/poshmark-bots-what-you-need-to-know-about-using-bots ; https://nifty.ai/post/poshmark-bot
- B16 https://closo.co/blogs/community/what-i-learned-after-1-400-logins-a-complete-guide-to-the-vendoo-login-experience-for-clothing-sellers
- B17 https://apps.apple.com/us/app/id1622734136
- B18 https://crosslist.com/blog/does-vinted-allow-resellers ; https://listperfectly.com/selling/list-perfectly-vinted-integration-compliant-crosslisting/ ; https://www.vendystudio.com/blog/vinted-bots-blacklist-2026
- B19 https://quanticdata.io/blog/kleinanzeigen-proxies/ ; https://github.com/expositions/kleinanzeigen-mcp
- C1 https://developer.apple.com/documentation/safariservices/managing-safari-web-extension-permissions ; https://developer.apple.com/forums/thread/720885 ; https://developer.apple.com/forums/thread/825155 ; https://bugs.webkit.org/show_bug.cgi?id=320812
- C2 https://developer.apple.com/app-store/review/guidelines/ (5.2.2) ; https://developer.apple.com/forums/thread/134224
- C3 https://developer.apple.com/documentation/uikit/configuring-open-access-for-a-custom-keyboard ; https://developer.apple.com/forums/thread/843118
- C4 https://github.com/provinzio/kleinanzeigen-bot (keine Formular-Parameter dokumentiert)
