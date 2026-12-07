Stand 7.12.2026, Paket WW-0080, Konto 1 Dauerlauf Wiederwert

# Wiederwert: Automatische Weitergabe an die Börsen und Rückmeldung „eingestellt/verkauft“

**Methode:** Zuerst die vorhandenen Grundlagen gelesen (I1–I6, Liste in Abschnitt 8). Danach Websuche am 7.12.2026. Direkt abrufbar waren nur
Seiten von developer.apple.com. Alle anderen Seiten (kleinanzeigen.de, developer.ebay.com, flinkanzeigen.de, help.vendoo.co,
crosslist.com, apps.apple.com, a.storyblok.com/willhaben) waren in dieser Umgebung gesperrt. Dazu gibt es nur Suchauszüge, und sie sind
entsprechend gekennzeichnet. Hier steht nur Neues. Was in I1–I6 schon belegt ist, wird lediglich verwiesen.
**Kennzeichnung:** [Qn] = Quelle, **[Annahme]** = nicht belegt oder eigene Schätzung, **[Auszug]** = nur Suchauszug, Seite nicht selbst gelesen.
Keine Rechtsberatung.

---

## 1. Kurzfassung

1. Kein Anbieter schafft auf dem iPhone „Foto → Anzeige ist bei allen Börsen online“ ohne einen Tipp des Nutzers. Am Computer läuft die
   Konkurrenz über Browser-Erweiterungen, bei eBay über die offizielle Schnittstelle [I1 Teil B/D] [Q22–Q24]. Auf dem Handy sind die
   Abläufe dünner: Bei Vendoo braucht die Verkaufserkennung auch auf dem Handy einen eingeschalteten Computer [Q23].
2. **Der vom Inhaber bestätigte Weg „App-Fenster mit Anmeldung des Nutzers“ ist technisch machbar.** Seit iOS 18.4 darf eine App selbst
   bestimmen, welche Fotos ins Datei-Feld einer Webseite gehen, sobald der Nutzer auf „Bilder hinzufügen“ tippt [Q2–Q4]. Das ist der
   sauberste Ersatz für das Einsetzen per Skript, das in der Probe gescheitert ist (I6, 403).
3. Der 403-Fehler beim Foto-Hochladen in der Probe kam auch bei einem **von Hand** gewählten Foto (I6). Am wahrscheinlichsten liegt das am
   Simulator oder an der selbst gesetzten Browser-Kennung. Kleinanzeigen nutzt nach Angaben von Akamai deren Bot-Abwehr [Q11]. Der nächste
   Test gehört deshalb aufs echte iPhone, ohne eigene Browser-Kennung [Annahme].
4. **Empfehlung zur Reihenfolge:** (1) Kleinanzeigen im App-Fenster fertig machen: Text per Skript, Fotos über das Datei-Feld,
   Veröffentlichen tippt der Nutzer. (2) eBay über die offizielle Schnittstelle. Dort kann Wiederwert auch selbst nachsehen, ob etwas
   verkauft ist [Q13–Q17]. (3) Flinkanzeigen im App-Fenster und parallel um eine schriftliche Erlaubnis bitten. (4) Vinted zuletzt, mit
   eigenem Ausschalter, weil Vinted Fremdwerkzeuge seit 10/2026 nach Anbieterberichten aktiv sperrt [Q21].
5. **Rückmeldung:** „Eingestellt“ lässt sich bei allen Börsen im App-Fenster erkennen, weil der Nutzer dort selbst „Aufgeben“ tippt. Der
   genaue Weg ist eine Annahme und muss in der Probe gemessen werden. „Verkauft“ geht automatisch nur bei eBay über die Schnittstelle. Bei
   den anderen Börsen nur halbautomatisch: Wiederwert liest beim nächsten Öffnen des Fensters die Seite „Meine Anzeigen“, oder der Nutzer
   tippt „verkauft“.
6. **Schutzregeln** (vom Inhaber im Grundsatz bestätigt, I6): kein Passwort bei uns, Veröffentlichen nur durch einen Tipp des Nutzers,
   Tagesgrenze, Ausschalter je Börse und ein Notschalter aus der Ferne. Neu dazu: Die Ausfüll-Skripte liegen fest in der App und kommen
   nie vom Server (Apple 2.5.2 [Q1]).
7. Das größte Apple-Risiko ist Regel 5.2.2. Die App braucht dafür eine Erlaubnis nach den Nutzungsbedingungen der Börse, und Apple kann
   sie verlangen [Q1]. Für Kleinanzeigen und Vinted haben wir keine. Deshalb den Ausschalter je Börse von Anfang an einbauen und in der
   Prüfnotiz alles offen beschreiben (2.3.1, 2.5.19 [Q1]).
8. Zuerst gebaut wird der Baustein „Fotos über das Datei-Feld“ und der Test auf dem echten iPhone. Ohne Fotos ist die halbautomatische
   Weitergabe für den Inhaber wertlos.

---

## 2. Tabelle je Börse

Tipper = Tipps je Artikel nach der einmaligen Verbindung. **Alle Tipper- und Aufwandszahlen hier sind Schätzungen [Annahme]** und müssen in
der Probe gemessen werden. Aufwand in Arbeitstagen für eine Entwicklerspur, grob.

| Börse | Bester Weg auf dem iPhone | Aufwand | Risiko (AGB-Stelle, Konto, Recht) | Tipper je Artikel | Rückmeldung eingestellt / verkauft |
|---|---|---|---|---|---|
| **Kleinanzeigen** (DE) | **App-Fenster** (WKWebView) mit Anmeldung des Nutzers auf der echten Seite. Titel, Text, Preis und Preistyp per Skript (in der Probe gelungen, I6). Fotos über das Datei-Feld beim Tipp auf „Bilder hinzufügen“ (iOS 18.4+ [Q2]). Kategorie schlägt Kleinanzeigen selbst vor (I6). Keine offizielle Schnittstelle [I1 B.1] | 8–12 Tage bis stabil [Annahme], davon Probe zum Teil fertig (I6) | **Mittel bis hoch.** AGB Ziffer 5 verbietet nach Zweitquellen „automatisierte Mechanismen“ ohne schriftliche Zustimmung [I1 Nr. 12]; den Wortlaut der aktuellen Fassung konnten wir nicht abrufen (Seite gesperrt), die Fassung gilt seit 17.2.2024 [Q35]. Bot-Abwehr von Akamai [Q11]. Sicherheitsprüfung per SMS bei fremden Geräten [I1 D2]. Kostenlos sind bis 50 Anzeigen in 30 Tagen [Q31]. Apple 5.2.2 ohne Erlaubnis [Q1] | **ca. 4–6**: öffnen, „Bilder hinzufügen“, Kategorie bestätigen, „Anzeige aufgeben“, schließen [Annahme] | **Eingestellt: ja**, halbautomatisch: Wiederwert erkennt nach dem Tipp die Bestätigungsseite im Fenster [Annahme, messen]. **Verkauft: halb.** Seite „Meine Anzeigen“ lesen, wenn der Nutzer das Fenster öffnet. Kleinanzeigen kennt „reserviert“, „deaktiviert“ und „gelöscht“ [Q32]. Ein eigenes „verkauft“ für Privatverkäufe ohne Bezahlfunktion haben wir nicht gefunden [Annahme] |
| **eBay** (DE/AT) | **Offizielle Schnittstelle** (Sell APIs, OAuth im Systemfenster, Code-Tausch im Worker ohne Speichern) [I1 C.2, I2 3.1] | 10–15 Tage [Annahme] (I1/I2 nennen 3–5 Wochen für Stufe B) | **Niedrig.** Die Schnittstelle ist die „ausdrückliche Erlaubnis“ zu automatisierten Zugriffen, die die Nutzervereinbarung verlangt. Seit 20.1.2026 sind KI-Kaufagenten zusätzlich ausdrücklich verboten [Q18]. Offen: Rahmenbedingungen bei Privatkonten [I1 C.2] | **2–3** [I1 C.1] | **Eingestellt: ja** (Antwort von `publishOffer` mit Angebotsnummer [I2 3.1]). **Verkauft: ja, automatisch.** Entweder Abfrage von Bestellungen über die Fulfillment API `getOrders` [Q17] oder Benachrichtigungen. Die alte Meldung `ItemSold`/`FixedPriceTransaction` gehört zur Trading API [Q13]. In der neuen Notification API fehlt `ITEM_SOLD` laut einem Entwickler [Q15][Auszug]. Empfehlung: Abfrage beim Öffnen der App statt Push, weil Push einen Server mit Gerätezuordnung bräuchte [Annahme] |
| **Flinkanzeigen** (DE) | **App-Fenster** wie Kleinanzeigen. Parallel schriftlich um Erlaubnis bitten. Laut clasify gibt es mit Flinkanzeigen eine „Partnerschaft“ (I4, Hinweistext 08:16). Eine öffentliche Schnittstelle haben wir nicht gefunden [Q28] | 4–6 Tage, wenn der Kleinanzeigen-Baustein steht [Annahme] | **Niedrig bis mittel [Annahme].** AGB-Wortlaut nicht abrufbar (Seite gesperrt). Betreiber laut Startbase ein Berliner Einzelunternehmen, gegründet 2023 [Q28][Auszug]. Mit schriftlicher Erlaubnis wäre Apple 5.2.2 erfüllt | ca. 4–6 [Annahme] | Eingestellt: ja, wie Kleinanzeigen [Annahme]. Verkauft: halb, über „Meine Anzeigen“ [Annahme]. clasify Business zeigt bei Flinkanzeigen die Zustände „abgelehnt“ und „archiviert“, also ist ein Abgleich möglich [I3 3.4] |
| **Vinted** (DE/AT) | **App-Fenster**, nur mit eigenem Ausschalter und vorab erneuter Zustimmung. Die offizielle Schnittstelle gilt nur für ausgewählte Pro-Firmen [Q19][I2 3.3] | 8–12 Tage, viele Auswahlfelder: Marke, Größe, Zustand, Paketgröße [Annahme] | **Hoch.** Externe Software ohne Erlaubnis verboten. Nach Anbieterberichten seit Oktober 2026 strenger durchgesetzt, mit 24-Stunden-Sperren [Q21][I2 3.3]. Crosslist nimmt keine neuen Vinted-Nutzer mehr auf [Q21]. Den offiziellen Wortlaut von 10/2026 konnten wir nicht prüfen. Die US-Fassung gilt seit 18.12.2025 [Q21][Auszug] | ca. 6–10 [Annahme] | Eingestellt: ja, im Fenster [Annahme]. **Verkauft:** Vinted nimmt einen verkauften Artikel bei Zahlung über Vinted selbst aus dem Angebot [Q20]. Wiederwert erkennt das halbautomatisch über „Meine Artikel“ im Fenster [Annahme]. Die Pro-Schnittstelle hätte einen `ITEM_SOLD`-Webhook, aber nur für zugelassene Firmen [Q19] |
| **willhaben** (AT) | App-Fenster wie Kleinanzeigen. Keine Schnittstelle für Privatanzeigen gefunden [I2 3.4] | 5–8 Tage [Annahme] | **Mittel [Annahme].** AGB-Wortlaut zu Automatik nicht gefunden (PDF nicht abrufbar). Andere Börsen im deutschsprachigen Raum verbieten automatisierte Abfragen üblicherweise [Auszug, nur Vergleich]. Vor dem Start AT im Wortlaut prüfen | ca. 4–6 [Annahme] | wie Kleinanzeigen [Annahme] |
| **Ricardo** (CH) | Offizielle Schnittstelle (SOAP, Partner-ID und Passwort, Token) [Q29], aber nur für Partner. Für Privatnutzer zuerst App-Fenster, parallel Partner-Anfrage [Annahme] | App-Fenster 5–8 Tage. Schnittstelle 10–15 Tage nach Zulassung [Annahme] | **Mittel.** AGB-Wortlaut nicht geprüft. Die Zulassungsbedingungen für Partner haben wir nicht gefunden [Q29][Auszug] | Fenster ca. 4–6, Schnittstelle 2–3 [Annahme] | Mit Schnittstelle vermutlich ja (Verkäuferkonto-Dienst [Q29]) [Annahme]. Sonst halb über das Fenster |
| **tutti** (CH) | App-Fenster. Keine Schnittstelle gefunden [Q30][I1 B.1] | 5–8 Tage [Annahme] | **Mittel [Annahme].** AGB nicht gefunden. tutti gehört zur TX Group, Schwester von Ricardo [Q30]. 2019 sagte die damalige Eigentümerin, sie könne das automatische Kopieren von Inseraten kaum rechtlich verhindern [Q30] (das betraf das Auslesen, nicht das Einstellen) | ca. 4–6 [Annahme] | halb über das Fenster [Annahme] |

**Andere Wege, geprüft und verworfen** (Belege in I2 Abschnitt 6 und I5 Teil C):
- *Teilen-Erweiterung:* übergibt nur Text und Fotos an eine fremde App, füllt dort aber kein Formular. Das ist kein Gewinn gegenüber dem App-Fenster.
- *Safari-Erweiterung:* könnte ausfüllen, braucht aber das Einschalten in den Einstellungen und eine Freigabe je Seite. Unter iOS 26 gibt es
  Fehlerberichte [I5 C1]. Fotos lassen sich dort genauso schwer setzen wie im Fenster, und die eingebaute Lösung aus iOS 18.4 gibt es nur
  im App-Fenster [Q2].
- *Kurzbefehle:* Die Aktion „JavaScript auf Webseite ausführen“ gibt es nur aus dem Teilen-Menü von Safari [Annahme, nicht geprüft]. Das
  ist für Laien zu umständlich.
- *Server-Weg mit Nutzer-Sitzung (Nifty-Muster):* Das widerspricht „Daten nur lokal“ und Apple 5.1.1 (v) sinngemäß [Q1]. Rechtlich ist es
  der riskanteste Weg [I5 B.4]. **Nicht bauen.**

---

## 3. Wie die Konkurrenz es technisch macht

| Anbieter | Technik zum Einstellen | „Verkauft“ erkennen und überall entfernen | Handy | Quelle (abgerufen 7.12.2026) |
|---|---|---|---|---|
| **Vendoo** | eBay über die Schnittstelle, sonst Browser-Erweiterung [I1 B.2] | „Sale Detection & Auto Delist“: durchsucht die verbundenen Börsen. Erkennung innerhalb von 10 Min. Unterstützt eBay, Depop, Vinted, Etsy, Whatnot (Angaben widersprüchlich). **„your computer must be on and connected“** | App kann einstellen und crosslisten. Verkaufserkennung, Import und Massen-Entfernen nur mit Computer | [Q23][Auszug] |
| **Crosslist** | eBay über die Schnittstelle, sonst Erweiterung. Vinted für Neukunden gestoppt | Erkennung bei eBay „through the cloud“ (Schnittstelle). Entfernen auf Börsen mit Erweiterung nur bei wachem Computer mit offenem Chrome. Erkennung meist in 15 Min., bei Vinted bis 30 Min. | App: laut Konkurrenzvergleich nur „create and prepare“, nicht einstellen | [Q22][Q27][Auszug] |
| **List Perfectly** | Erweiterung mit „Connection Wizard“; Nutzer veröffentlicht selbst [I1 D.1] | „Sales Detection“ + „Auto Delist“ (nur Pro Plus) über die Erweiterung, „device needs to remain on“ | keine eigene Lösung belegt | [Q24][Auszug] |
| **SellRaze** | Foto → KI → „lists it across multiple marketplaces, automatically“ (eigene Angabe, YC-Profil); eBay vermutlich per Schnittstelle [I1 B.2] | Nachrichten aller Börsen in der App (eigene Angabe). Technik der anderen Börsen nicht belegt | iPhone-App | [Q26][Auszug] |
| **„Crosslisting“** (iOS) | Anmeldung bei den Börsen **in der App**, also eingebettetes Fenster [I5 B17] | wirbt mit „automatically de-list from all marketplaces when an item sells“; Änderungshinweis 4/2024 zu „auto-delisting status“ | iPhone-App, US/CA/UK | [Q25][Auszug] |
| **clasify** | Anmeldung im App-Fenster, Abläufe auf dem Server (Business). eBay per OAuth | Business: eBay-Ausverkauf pausiert die Kleinanzeigen-Anzeige automatisch | iOS nur TestFlight | [I3 3.1–3.3][I4] |
| **Kleidio** | Chrome/Edge-Erweiterung füllt das Formular, der Nutzer klickt | nicht gefunden | nein | [I1 A.1] |
| **ExportYourStore** | Abgleich eBay → Vinted (Beta Vinted → eBay) | „closes on your eBay source store … automatically close on your linked Vinted account“ | – | [Q36][Auszug] |

**Muster:** (a) Bei eBay arbeiten alle über die offizielle Schnittstelle, auch beim Erkennen eines Verkaufs. (b) Bei allen anderen Börsen
braucht es eine *angemeldete Sitzung beim Nutzer*: eine Erweiterung im Browser des Computers oder ein Fenster in der App. Die Erkennung
läuft deshalb nur, solange dieses Gerät wach ist [Q22–Q24]. (c) Auf dem Handy bieten nur App-Fenster-Apps („Crosslisting“, clasify) echtes
Einstellen bei Börsen ohne Schnittstelle. **Wiederwert wäre mit dem App-Fenster also auf demselben Stand wie die Spitze.** Besser werden
kann es durch das Foto-Datei-Feld, die Börsen-Wörter und „verkauft → überall entfernen“ als geführten Ablauf.

---

## 4. App-Fenster-Weg im Detail

### 4.1 Ablauf (Kleinanzeigen als Vorbild, gilt für alle Börsen ohne Schnittstelle)

**Einmalig: „Kleinanzeigen verbinden“**
1. Hinweisblatt in einfachen Worten: Die Anmeldung geschieht direkt bei Kleinanzeigen, Wiederwert sieht das Passwort nicht, die Nutzung
   ist auf eigene Verantwortung, eine Sperre ist möglich. Haken „verstanden“ und Knopf „Weiter“. Vorbild ist der clasify-Text (I4).
2. Das App-Fenster öffnet die **echte Anmeldeseite**. Der Nutzer meldet sich selbst an, auch mit SMS-Code oder Passkey.
3. Wiederwert speichert nur die Sitzung der Seite, getrennt je Börse, in einem eigenen Webspeicher auf dem Gerät
   (`WKWebsiteDataStore(forIdentifier:)`, ab iOS 17 [Q10]). „Trennen“ löscht diesen Speicher.

**Je Artikel: „Bei Kleinanzeigen einstellen“**
1. Das Fenster öffnet das Formular „Anzeige aufgeben“ (in der Probe `/p-anzeige-aufgeben-schritt2.html`, I6).
2. Ein Skript, das fest in der App liegt, füllt Titel, Beschreibung, Preis, Preistyp und VB. Feldnamen laut Probe:
   `#ad-title`, `#ad-description`, `#ad-price-amount`, `#ad-price-type`, `#ad-zip-code` (I6). Kleinanzeigen schlägt danach selbst eine
   Kategorie vor (I6). Ein großes Banner zeigt „Bitte prüfen“.
3. **Fotos:** Der Nutzer tippt im Formular auf „Bilder hinzufügen“. Wiederwert übergibt die vorbereiteten JPEGs direkt (siehe 4.2), es
   öffnet sich keine Auswahl.
4. Der Nutzer prüft und tippt selbst auf **„Anzeige aufgeben“**. Das Skript drückt diesen Knopf nie.
5. Wiederwert erkennt die Bestätigungsseite, merkt sich die Anzeigen-Nummer oder Adresse (falls sichtbar) und setzt „eingestellt“
   [Annahme: Form der Bestätigungsseite in der Probe messen].
6. Das Fenster schließt sich. Bei mehreren Börsen folgt die nächste („2 von 3: Flinkanzeigen“).

**Stufe 3 des Inhabers (mehrere Artikel × Börsen):** Das wird eine Warteschlange, und jede Anzeige braucht einen Tipp „Aufgeben“. Bei
10 Artikeln × 3 Börsen sind das 30 Bestätigungen. Mit den Schätzungen aus Abschnitt 2 sind das etwa 120–180 Tipper statt Abtippen
[Annahme]. Die Tagesgrenze (4.3) begrenzt die Menge je Börse und Tag.

### 4.2 Foto-Hochladen im App-Fenster

| Weg | Stand | Bewertung |
|---|---|---|
| **A. Eigenes Datei-Feld über `runOpenPanelWith…` (iOS 18.4+)** | Apple führt `WKOpenPanelParameters` und die Methode des UI-Delegaten ab iOS 18.4 [Q2]. WebKit hat das 2024 für iOS freigeschaltet, „if they desire non-default behavior for the file upload flow“ [Q3]. Seit 10/2024 wird die gelieferte Datei kopiert, nicht verschoben [Q3]. Chromium nutzt es auf iOS hinter `@available(iOS 18.4, *)` [Q4] | **Empfohlen.** Der Nutzer tippt auf das echte Feld der Seite, und die Seite lädt mit ihrer eigenen Logik hoch. Für die Börse sieht das aus wie eine normale Auswahl [Annahme]. Mehrfachauswahl ist über `allowsMultipleSelection` erkennbar [Q2]. Höchstzahl der Börse beachten (Kleinanzeigen 20 [I2 Nr. 43]) |
| B. Skript setzt Dateien per `DataTransfer` | In der Probe: Datei erschien, Upload mit 403 (I6). Auf iOS-WebKit berichten Entwickler, dass `DataTransfer.items.add()` → `input.files` nicht greift [Q5][Auszug]. Eine Forumsfrage dazu seit 2020 ohne Antwort [Q6] | **Nicht weiterverfolgen.** Bruchanfällig, und es ist die Form, die Bot-Abwehr am ehesten bemerkt [Annahme] |
| C. Fotos als „neueste Bilder“ ins Fotoalbum, Nutzer wählt in der normalen Auswahl | In der Probe als Rückfall gebaut (I6) | **Rückfall für iOS < 18.4** und falls A von der Börse abgelehnt wird. Kostet n + 2 Tipper [Annahme] |

**Zum 403 aus der Probe** (I6): Auch ein von Hand gewähltes Foto scheiterte. Belegte mögliche Ursachen sind: (1) **Selbst gesetzte
Browser-Kennung.** Unter iOS 26.4 konnte `customUserAgent` die Kennung durch eine fremde ersetzen [Q8]. Eine Kennung „Version/18.0“, die
nicht zum System passt, kann einer Bot-Abwehr auffallen [Annahme]. (2) **Bot-Abwehr** bei Kleinanzeigen (Akamai Bot Manager laut
Akamai-Fallstudie [Q11]). (3) **Simulator** statt echtem Gerät [Annahme]. Bekannt ist außerdem ein offener WebKit-Fehler: Die
Dateiauswahl geht verloren, wenn das Datei-Feld in einem fremden eingebetteten Rahmen liegt (iOS, 5/2026) [Q7]. Zu prüfen ist, ob das
Kleinanzeigen-Formular so einen Rahmen nutzt [Annahme].
**Testreihenfolge:** echtes iPhone ohne eigene Kennung, dann Weg C von Hand, dann Weg A.

**Warnsignal Anmeldung im Fenster:** Google sperrt seine Anmeldung in eingebetteten Fenstern seit 2021/2023 ganz („disallowed_useragent“)
[Q12]. Bietet eine Börse „Mit Google anmelden“ an, geht das im App-Fenster also nicht. Der Nutzer braucht dann E-Mail und Passwort der
Börse, oder die Börse muss ihre Anmeldung auch für eingebettete Fenster zulassen [Annahme]. Im Suchindex steht eine Kleinanzeigen-Seite
`m-benutzer-anmeldung-inapp.html` [Q31-Suchergebnis]. Wofür sie da ist, ist nicht geklärt [Annahme].

### 4.3 Schutzregeln

| Regel | Umsetzung | Begründung |
|---|---|---|
| **Kein Passwort bei uns** | Auf Anmeldeseiten läuft kein eigenes Skript. Wiederwert liest keine Formularfelder der Anmeldung, und die Sitzung bleibt im Webspeicher auf dem Gerät [Q10]. Kein Server sieht sie | Apple 5.1.1 (vi): heimliches Erfassen von Passwörtern führt zum Ausschluss [Q1]. 5.1.1 (v) verlangt sinngemäß für soziale Netze: Zugangsdaten nicht außerhalb des Geräts speichern [Q1] |
| **Veröffentlichen nur durch Tipp des Nutzers** | Das Skript füllt nur aus und drückt nie „Aufgeben“, „Speichern“ oder „Löschen“ | Der wichtigste Unterschied zu Bots [I5 B.4]. Das Urteil Amazon/Perplexity stützt „Hilfe auf dem Gerät des Nutzers“ [I5 B6]. eBay verbietet Abläufe „without human review“ [Q18] |
| **Tagesgrenze je Börse** | Vorschlag: höchstens 10 neue Anzeigen je Börse und Tag, mindestens 60 s Abstand, keine zwei gleichen Anzeigen [Annahme, Zahl offen]. Kleinanzeigen erlaubt kostenlos 50 in 30 Tagen [Q31] | clasify: Sperren kamen bisher nur bei „übermäßig“ häufigem Neu-Inserieren oder doppelten Anzeigen vor (Hinweistext, I4). Ein Bot-Projekt rät zu Pausen [Q33] |
| **Ausschalter je Börse** | In den Einstellungen; Vinted erst nach eigener Zustimmung aktiv | vom Inhaber bestätigt (I6) |
| **Notschalter aus der Ferne** | Die App liest beim Start eine kleine Schalterdatei vom bestehenden Worker, ohne Nutzerdaten, z. B. `{"kleinanzeigen":"aus"}`. Damit lassen sich Börsen nur abschalten, nicht ändern | **Nur Schalter, keine Skripte vom Server.** Apple 2.5.2 verbietet nachgeladenen Code, der Funktionen „introduces or changes“ [Q1]. Ausfüll-Skripte daher nur mit App-Updates ändern |
| **Offenlegung** | Funktion in Beschreibung und Prüfnotiz klar nennen; Probe-Schalter (Startargumente) nicht in die Store-Fassung | Apple 2.3.1 und 2.5.19 („hidden, dormant, or undocumented features“) [Q1] |
| **Keine Umgehung** | Bei Captcha, SMS-Prüfung oder Sperrseite stoppt Wiederwert und zeigt die Seite dem Nutzer. Kein Wechsel der Kennung, um Sperren auszuweichen | BGH I ZR 224/12: Das Überwinden technischer Schutzvorrichtungen ist der Kipp-Punkt [I5 B8] |

### 4.4 Apple-Regeln im Überblick

- **5.2.2** „ensure that you are specifically permitted to do so under the service’s terms of use. Authorization must be provided upon
  request.“ [Q1]. Für eBay (Schnittstelle) erfüllt. Für Flinkanzeigen ist es mit schriftlicher Erlaubnis erfüllbar. Für Kleinanzeigen,
  Vinted, willhaben und tutti **nicht** belegt, das ist das Hauptrisiko bei der Prüfung. Gegenbeispiel: Die App „Crosslisting“ mit Anmeldung
  in der App ist im Store [I5 B17].
- **4.2.2** (keine reine Link-Sammlung) [Q1]: erfüllt, weil KI, Preis und Verwaltung eigenen Nutzen bringen.
- **2.5.6** Webinhalte nur mit WebKit [Q1]: WKWebView erfüllt das.
- **2.5.2** keine nachgeladenen Funktionen [Q1]: siehe Notschalter.
- **5.2.1** Marken: Börsennamen nur beschreibend, keine Logos ohne Erlaubnis [Q1][I2 Abschnitt 7].

---

## 5. Rückmeldung „eingestellt / verkauft“

| Börse | Eingestellt | Verkauft | Wie |
|---|---|---|---|
| eBay | **automatisch** | **automatisch** | Nach `publishOffer` [I2 3.1]. Verkauf: beim Öffnen der App (und mit iOS-Hintergrundaktualisierung [Annahme]) Bestellungen über `getOrders` abfragen [Q17]. Hinweis: Statusfilter nur als Kombination, z. B. `{FULFILLED|IN_PROGRESS}`, sonst Fehler 30800 [Q17][Auszug]. Push-Benachrichtigungen gibt es (Notification API, Trading-Meldungen `FixedPriceTransaction`/`ItemSold` [Q13][Q14]), brauchen aber eine Empfangsadresse und eine Zuordnung zum Gerät auf dem Server. Das passt nicht zu „Proxy speichert nichts“ [Annahme]. `ITEM_SOLD` fehlt laut Entwicklerforum in der neuen Notification API [Q15][Auszug]. eBay rät, Meldungen per Abfrage zu bestätigen [Q13][Auszug]. **Danach:** bei eBay selbst ist das Angebot beendet. Die anderen Börsen bietet Wiederwert zum Entfernen an |
| Kleinanzeigen, Flinkanzeigen, willhaben, tutti, Ricardo (ohne Schnittstelle) | **halbautomatisch** (Bestätigungsseite nach Nutzer-Tipp) [Annahme] | **halbautomatisch** | Wenn der Nutzer das Börsenfenster öffnet, liest Wiederwert die sichtbare Seite „Meine Anzeigen“ und gleicht sie ab (aktiv, reserviert, deaktiviert, gelöscht [Q32]). Kein Abruf im Hintergrund durch ein unsichtbares Fenster, denn das wäre ein automatisierter Zugriff im Sinn der AGB [Annahme, Rechtsfrage 6.3]. Zusätzlich ein Knopf „Verkauft“ in Wiederwert → Ablauf „überall entfernen“: Fenster je Börse öffnet die Anzeige, der Nutzer tippt „Löschen“ |
| Vinted | halbautomatisch [Annahme] | halbautomatisch | Bei Zahlung über Vinted erscheint der Artikel als verkauft [Q20]. Abgleich über „Meine Artikel“ im Fenster [Annahme]. Webhook `ITEM_SOLD` nur in der Pro-Schnittstelle [Q19] |

**Vergleich:** Auch die Spitze erkennt Verkäufe bei Börsen ohne Schnittstelle nur, solange ein angemeldetes Gerät wach ist (Vendoo,
Crosslist, List Perfectly [Q22–Q24]). „Beim Öffnen abgleichen“ ist auf dem iPhone deshalb kein Rückstand, sondern derselbe Grundsatz
ohne Dauerbetrieb.

---

## 6. Offene Rechtsfragen für die anwaltliche Prüfung (nur Fragen)

1. Verstößt das Ausfüllen eines Börsen-Formulars per Skript im App-Fenster des Nutzers, bei dem der Nutzer selbst „Aufgeben“ tippt, gegen
   Kleinanzeigen-AGB Ziffer 5 (aktuelle Fassung im Wortlaut) und die entsprechenden Klauseln von Flinkanzeigen, Vinted (10/2026),
   willhaben, Ricardo und tutti? Wer verstößt dabei: der Nutzer, Wiederwert oder beide?
2. Ist Wiederwert damit „Anbieter“ eines automatisierten Zugriffs (Fall Power Ventures, I5 B2) oder nur Werkzeug des Nutzers (Fall
   Amazon/Perplexity, I5 B6), nach deutschem und österreichischem Recht und für die Schweiz?
3. Ist schon das Lesen der Seite „Meine Anzeigen“ im sichtbaren Fenster für den Statusabgleich ein unzulässiger automatisierter Zugriff
   oder ein Datenbank-Eingriff (§ 87b UrhG)?
4. Welche Folgen hätte es, wenn eine Börse widerspricht oder abmahnt (UWG § 4 Nr. 4, § 826 BGB)? Muss die Börse dann sofort per
   Notschalter abgeschaltet werden, und reicht das?
5. Reicht ein Hinweis „auf eigene Verantwortung“ mit Zustimmung, um eine Haftung von Wiederwert gegenüber dem Nutzer bei einer Kontosperre
   auszuschließen (AGB-Kontrolle gegenüber Verbrauchern, §§ 307, 309 BGB)? Wie muss der Text lauten?
6. Datenschutz: Ist Wiederwert für die im Webspeicher auf dem Gerät liegende Sitzung Verantwortlicher? Was gehört ins App-Datenblatt und in
   die Datenschutzerklärung (eBay-Schlüssel im Schlüsselbund, Fotos an die Börsen)?
7. Ist ein Notschalter aus der Ferne (nur Ein/Aus) zulässig, und muss er dem Nutzer angekündigt werden?
8. Marken: Dürfen Börsennamen in Knöpfen stehen („Bei Kleinanzeigen einstellen“)? Logos?
9. Apple 5.2.2: Reicht als Nachweis, dass keine ausdrückliche Erlaubnis besteht, aber auch kein Verbot gegen nutzergesteuertes Ausfüllen?
   Oder ist vor dem Einreichen eine schriftliche Erlaubnis nötig?
10. Wenn ein Nutzer gewerblich handelt: Entstehen Pflichten für Wiederwert (z. B. bei Mehrfach-Einstellen in Mengen)?

---

## 7. Vorschlag „Karte an Niels“

> **Weitergabe an die Börsen: so machen wir es.** Bei eBay stellt Wiederwert über den offiziellen eBay-Zugang ein und merkt selbst, wenn
> etwas verkauft ist. Bei Kleinanzeigen, Flinkanzeigen und später Vinted öffnet Wiederwert die echte Börsenseite in der App und füllt alles
> aus, auch die Fotos. Du tippst nur noch auf „Anzeige aufgeben“. „Verkauft“ erkennt Wiederwert dort, wenn du das Fenster öffnest.
> 1. Sollen wir zuerst das Foto-Hochladen auf deinem echten iPhone testen (ca. 10 Min. von dir in Block 1)? **Ja / Nein**
> 2. Tagesgrenze 10 neue Anzeigen je Börse und Tag, darf das so bleiben? **Ja / Nein**
> 3. Dürfen wir Flinkanzeigen (und später Kleinanzeigen) schriftlich um Erlaubnis bitten, damit Apple zufrieden ist? **Ja / Nein**
> 4. Vinted erst nach einer eigenen Warnung und mit eigenem Schalter? **Ja / Nein**

---

## 8. Quellen

**Vorhandene Grundlagen (Arbeitsbaum, gelesen 7.12.2026)**
- I1 `docs/branche/zugang2/Wiederwert-assistent-schnittstellen.md` (Teil A–D)
- I2 `docs/branche/zugang2/Wiederwert-plattformen-uebergabe.md` (nummerierte Quellen 1–46)
- I3 `docs/branche/zugang2/Wiederwert-clasify-komplett.md`
- I4 `docs/branche/zugang2/Wiederwert-video-clasify-2026-12-07.md` (Hinweistext clasify 08:16)
- I5 `docs/branche/zugang2/Wiederwert-clasify-recht.md` (Rechtsfälle B1–B19, Wege C1–C4)
- I6 `koordination/zugang2/UEBERGABE.md` (Einträge 7.12.2026: Entscheidungen Niels, Probe Kleinanzeigen Lauf 1–3) und
  `koordination/zugang2/apps/video-niels-2026-12-07.md`

**Neu (Abruf 7.12.2026; „direkt“ = Seite gelesen, sonst Suchauszug)**
- Q1 Apple App Review Guidelines (2.3.1, 2.5.1, 2.5.2, 2.5.6, 2.5.19, 4.2.2, 4.4, 5.1.1 v–vii, 5.2.1, 5.2.2), direkt: https://developer.apple.com/app-store/review/guidelines/
- Q2 Apple, WKOpenPanelParameters (iOS 18.4+), direkt: https://developer.apple.com/documentation/webkit/wkopenpanelparameters
- Q3 WebKit Bug 280537 und Commits 9–10/2024: https://bugs.webkit.org/show_bug.cgi?id=280537 ; https://lists.webkit.org/pipermail/webkit-changes/2024-September/307780.html ; https://lists.webkit.org/pipermail/webkit-changes/2024-October/308698.html ; https://bugs.webkit.org/show_bug.cgi?id=281689
- Q4 Chromium iOS, `@available(iOS 18.4, *)`: https://chromium.googlesource.com/chromium/src.git/+/lkgr-android-internal/ios/web/web_state/ui/crw_wk_ui_handler.mm
- Q5 Apple Forum, Mehrfachfotos/FileList auf iOS-WebKit: https://developer.apple.com/forums/thread/826732
- Q6 Apple Forum, Datei per Code in WKWebView-Feld (2020, ohne Antwort), direkt: https://developer.apple.com/forums/thread/128287
- Q7 WebKit Bug 314257 (Dateiauswahl in fremdem Rahmen, 5/2026): https://bugs.webkit.org/show_bug.cgi?id=314257
- Q8 Apple Forum, customUserAgent iOS 26.4, direkt: https://developer.apple.com/forums/thread/822080
- Q9 Apple Forum, customUserAgent und Verbindungsproblem iOS 17.5: https://developer.apple.com/forums/thread/762223
- Q10 Apple, WKWebsiteDataStore init(forIdentifier:) (iOS 17+), direkt: https://developer.apple.com/documentation/webkit/wkwebsitedatastore/init(foridentifier:)
- Q11 Akamai-Fallstudie Kleinanzeigen (Bot Manager): https://www.akamai.com/es/resources/customer-story/kleinanzeigen
- Q12 Google, OAuth in eingebetteten Fenstern gesperrt: https://developers.googleblog.com/2021/06/upcoming-security-changes-to-googles-oauth-2.0-authorization-endpoint.html ; https://auth0.com/blog/google-blocks-oauth-requests-from-embedded-browsers/
- Q13 eBay Platform Notifications: https://developer.ebay.com/api-docs/static/pn_fixed-price-transaction.html ; https://developer.ebay.com/api-docs/static/pn_item-sold.html ; https://developer.ebay.com/api-docs/static/platform-notifications-landing.html
- Q14 eBay Sell Communications Guide / Notification API: https://developer.ebay.com/develop/guides-v2/communications/sell-communications-guide ; https://www.developer.ebay.com/develop/api/sell/notification_api.md
- Q15 eBay-Forum, ITEM_SOLD nicht in neuer API: https://community.ebay.com/forum/fulfillment-57961/topic/inquiry-regarding-production-topic-id-for-new-order-notifications-replacing-legacy-itemsold-468420/
- Q16 eBay Notification-Ereignisse: https://developer.ebay.com/develop/api/sell/notification_events
- Q17 eBay Fulfillment API getOrders: https://developer.ebay.com/api-docs/sell/fulfillment/resources/order/methods/getOrders ; https://community.ebay.com/forum/fulfillment-57961/topic/retrieving-orders-filtered-by-status-returns-error-467743/
- Q18 eBay-Nutzervereinbarung 20.1.2026: https://www.theregister.com/2026/01/22/ebay_updates_legalese_to_ban/ ; https://www.ecommercebytes.com/2026/01/21/ebay-bans-ai-shopping-agents-updates-arbitration-provision/ ; https://www.valueaddedresource.net/ebay-bans-ai-agents-updates-arbitration-user-agreement-feb-2026/
- Q19 Vinted Pro Integrations (Freigabeliste, Webhook ITEM_SOLD): https://pro-docs.svc.vinted.com ; https://vinted.co.uk/pro/integrations
- Q20 Vinted „verkauft“: https://www.vinted.com/help/214 ; https://www.giga.de/tipp/vinted-artikel-loeschen-so-gehts/
- Q21 Vinted-Regeln 10/2026 (Anbieterberichte) und AGB: https://crosslist.com/blog/does-vinted-allow-resellers ; https://crosslist.com/blog/vinted-cross-listing ; https://vinted.com/terms-and-conditions
- Q22 Crosslist Autodelist: https://docs.crosslist.com/knowledge-base/sales/autodelist ; https://crosslist.com/features/autodelisting
- Q23 Vendoo Verkaufserkennung und App: https://help.vendoo.co/eu/en/articles/8852291-sale-detection-auto-delist ; https://vendoo.co/mobile-app ; https://help.vendoo.co/en/collections/3488387-vendoo-mobile-app
- Q24 List Perfectly Auto Delist: https://listperfectly.com/selling/list-perfectlys-auto-delist/ ; https://help.listperfectly.com/en/articles/12263540-does-list-perfectly-remove-listings-when-sold
- Q25 App „Crosslisting“: https://apps.apple.com/us/app/id1622734136
- Q26 SellRaze: https://apps.apple.com/us/app/-/id6455042085 ; https://www.ycombinator.com/companies/sellraze ; https://www.getapp.co.uk/software/2243468/sellraze
- Q27 Crosslist-App und Vergleich: https://crosslist.com/features/mobile-app ; https://blog.vendoo.co/vendoo-vs.-crosslist-what-is-the-best-crosslisting-app
- Q28 Flinkanzeigen (Startbase-Profil): https://www.startbase.de/organization/flinkanzeigen/
- Q29 Ricardo API (Partner-ID, Token): https://help.ricardo.ch/hc/fr/articles/115002974805-Authentication ; https://help.ricardo.ch/hc/fr/articles/115002970529-Technical-documentation
- Q30 tutti (TX Group, Preso-Fall 2019): https://www.zunapro.com/switzerland/de/blog/ricardo-ch-marketplace-verkaeufer-guide ; https://www.beobachter.ch/digital/presoch-kopiert-tutti-inserate-durfen-die-das-245115
- Q31 Kleinanzeigen 50 Anzeigen in 30 Tagen; In-App-Anmeldeseite im Suchindex: https://www.vodafone.de/business/blog/ebay-kleinanzeigen-gewerblich-97116/ ; https://ohn.haendlerbund.de/themen/marktplaetze/gewerbliche-verkaeufer-kleinanzeigen-kostenlose-anzeigen ; https://www.kleinanzeigen.de/m-benutzer-anmeldung-inapp.html
- Q32 Kleinanzeigen reservieren/deaktivieren: https://www.giga.de/tech/kleinanzeigen-anzeige-reservieren-bedeutung-wie-es-geht--01J5QNYQQ77R550H7DD3547RV6 ; https://www.bezahlen.net/ratgeber/ebay-kleinanzeigen-anzeige-deaktivieren/
- Q33 kleinanzeigen-bot (Fork-Hinweis auf Sperren und Pausen): https://github.com/patchwork-lab/kleinanzeigen-bot
- Q34 Kleinanzeigen-Enhanced, Nutzerberichte: https://www.mydealz.de/deals/kleinanzeigen-enhanced-black-week-70-dauerhaft-auf-privaten-jahreslizenzen-17-21112025-2671887
- Q35 Kleinanzeigen neue Nutzungsbedingungen ab 17.2.2024: https://www.mobiflip.de/shortnews/kleinanzeigen-bekommt-neue-nutzungsbedingungen/
- Q36 ExportYourStore eBay → Vinted: https://exportyourstore.com/integration/ebay-to-vinted

**Nicht erreichbar (in dieser Umgebung gesperrt):** kleinanzeigen.de (AGB-Wortlaut), developer.ebay.com, flinkanzeigen.de, help.vendoo.co,
crosslist.com, apps.apple.com, willhaben-AGB-PDF (a.storyblok.com). Für diese Seiten liegen nur Suchauszüge vor.
