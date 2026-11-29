# 07 Tests mit echten Menschen vor der Veröffentlichung

Stand: 28.11.2026. Ergänzt Teil B in `00-uebergreifend.md` (dort stehen PickFu und Lyssna, das wird hier nicht wiederholt).

**Frage:** Wie lässt eine Einzelperson in Deutschland oder Österreich rund 30 Foto-KI-Apps günstig und möglichst automatisch von echten Menschen bewerten?

**Wie belegt ist das?** Zehn Seiten wurden geöffnet und gelesen (Liste unten). Kennzeichen wie im übrigen Ordner:

- **[G]** = auf einer geöffneten, offiziellen Seite gesehen
- **[T]** = nur Suchtreffer (Überschrift gesehen, Seite nicht geöffnet)
- **[V]** = Vorwissen, nicht nachgeprüft
- **(gerechnet)** = von mir aus belegten Einzelpreisen ausgerechnet

## Das Wichtigste in fünf Sätzen

1. **Amazon Mechanical Turk gibt es nicht mehr.** Der Dienst wurde am 30. September 2026 endgültig geschlossen. [G, M1] Er fällt als Weg weg.
2. **Günstigster Weg für Umfragen mit Bildschirmfotos:** Prolific. 30 Personen, 5 Minuten: rund 43 USD plus Mehrwertsteuer auf die Gebühr (gerechnet aus [G, M3]). Per Schnittstelle steuerbar. [G, M4]
3. **Günstigster Weg für echte App-Tests mit Video:** TestFi. 5,99 USD je Tester mit Bildschirmaufnahme und Stimme, TestFlight-Link genügt. [G, M7, M8] 20 Tester also rund 120 USD. Keine Schnittstelle genannt.
4. **Kostenlos:** Apples TestFlight mit öffentlichem Link, bis zu 10.000 Tester, Rückmeldung mit Bildschirmfoto. [G, M9] Das Problem ist nicht der Preis, sondern Tester zu finden.
5. **Userbrain und BetaTesting sind deutlich teurer** (rund 23 bis 45 USD je Tester). [G, M5, M6] Testbirds und UserTesting nennen keine Listenpreise. [T]

## Tabelle

| Anbieter | Wofür geeignet | Kosten für einen Test mit 20 bis 30 Personen | Automatisierbar | Was der Inhaber selbst tun muss | Beleg |
|---|---|---|---|---|---|
| **Amazon Mechanical Turk** | Nichts mehr. | Entfällt. | Entfällt. | Nichts. Kein Konto anlegen. | **[G]** "permanently closed on September 30, 2026" (M1, M2) |
| **Prolific** | Umfragen mit Bildschirmfotos, Store-Seiten, Texten, Namen. Für echte App-Tests nur bedingt (siehe unten). | **30 Personen, 5 Minuten: rund 43 USD** bei empfohlener Vergütung, rund 29 USD beim erlaubten Minimum (gerechnet). Dazu Mehrwertsteuer nur auf die Gebühr, etwa 2,50 USD (gerechnet). | **Ja [G]**: Studie anlegen, Filter setzen, veröffentlichen per Schnittstelle (M4). Die Umfrage selbst liegt auf einer eigenen Seite, z. B. einem Formular. | Konto anlegen, Guthaben aufladen (USD oder GBP). Als Privatperson gilt der teurere Firmentarif; der günstigere Tarif verlangt eine Hochschul-Mailadresse [G]. Ob ein Gewerbe nötig ist: auf den geöffneten Seiten nicht genannt, bei der Anmeldung prüfen. | M3, M4 |
| **TestFi** | Echte App-Tests: Tester lädt die App über den TestFlight-Link und spricht beim Benutzen. | **Mit Video: 20 Tester 119,80 USD, 30 Tester 179,70 USD. Nur schriftlich: 79,80 bzw. 119,70 USD** (gerechnet aus 5,99 und 3,99 USD je Tester [G]). Kein Abo, kein Mindestkauf. | **Nein**: keine Schnittstelle genannt [G]. Anlegen von Hand, Berichte abholen von Hand. | Konto, Karte, TestFlight-Link eintragen. Land kann auf eines begrenzt werden [G]. Deutsche Tester: nicht bestätigt; Aufnahmen in anderer Sprache werden ins Englische übersetzt [G]. Gewerbe: nicht genannt. Kleiner Anbieter (CDrop LLC), Rückerstattung auf der Seite nicht geregelt. | M7, M8 |
| **Userbrain** (Österreich [V]) | Video mit lautem Denken, 5 bis 20 Minuten je Tester. Apps auf iPhone und Android in allen Tarifen [G]. Tests auf Deutsch möglich [G]. | **Jahrespaket Flex: 1.100 USD für 30 Tester** (rund 37 USD je Tester), jeder weitere 45 USD. Monatlich: 49 USD für 3 Tester, 249 USD für 10 Tester. 20 Tester also etwa 500 USD über zwei Monate (gerechnet). Probe: 30 Tage, 2 Tester gratis, ohne Karte. | **Teilweise**: keine Schnittstelle genannt, aber ein "MCP"-Anschluss für KI-Werkzeuge [G]. | Konto, Karte. TestFlight wird auf der Preisseite nicht erwähnt; vor dem Kauf mit den 2 Gratis-Testern ausprobieren. Gewerbe: nicht genannt. | M5 |
| **BetaTesting.com** | Größere Beta-Tests mit Umfrage und Video, Tester in über 200 Ländern, aber mehr als die Hälfte in den USA [G]. | **23 bis 39 USD je Tester** (1 Guthaben je Tester bei einfachen Tests). 20 Tester: 460 bis 780 USD, 30 Tester: 690 bis 1.170 USD (gerechnet). Guthaben verfällt nicht. | **Nein** für uns: Schnittstelle nur im Firmentarif ab 20.000 USD im Jahr [G]. | Konto, Karte. TestFlight und Deutschland stehen nicht auf der Preisseite. Gewerbe: nicht genannt. | M6 |
| **Testbirds** (München [V]) | Betreute Tests für Firmen, deutschsprachige Tester [V]. | Kein Listenpreis gefunden [T]. Schätzung: vierstellig je Projekt [V]. | Nicht geprüft. | Angebot anfragen; richtet sich an Firmen [V]. | Nur Suchtreffer (M12) |
| **UserTesting** | Videotests für große Firmen. | Kein Listenpreis, Jahresverträge [T, V]. | Nicht geprüft. | Für eine Einzelperson unpassend. | Nur Suchtreffer (M13) |
| **Apple TestFlight, öffentlicher Link** | Echte App auf echtem iPhone. Kostenlos, aber Tester muss man selbst finden. | **0 USD.** Bis zu 10.000 externe Tester, 100 interne [G]. | **Großteils ja**: Hochladen läuft schon über unsere CI. Rückmeldungen mit Bildschirmfoto lassen sich laut Apples Dokumentation per App Store Connect Schnittstelle abholen [T, M10]. Aufrufzahlen des Links zeigt Apple an [G]. | Apple-Entwicklerkonto (ist ohnehin nötig). Erster Stand je App braucht Apples Beta-Prüfung [G]. Link verteilen. | M9, M10 |
| **Apple Produktseiten-Optimierung** | Vergleich von Symbol und Bildschirmfotos der Store-Seite, **erst nach Veröffentlichung**. | **0 USD.** Bis zu 3 Varianten gegen das Original, höchstens 90 Tage [V]. | Auswertung in App Store Connect [V]. | Nichts außer Varianten hochladen. Bei wenig Besuchern dauert es lange oder bleibt ohne Ergebnis [V]. | Nicht geöffnet (M11) |

## Zu den Einzelfragen

### 1. Amazon Mechanical Turk

- **Geschlossen seit 30.09.2026.** Guthaben werden bis 30.11.2026 erstattet, Abrechnungen bleiben bis 28.01.2027 einsehbar. [G, M1] Die Preisseite zeigt nur noch den Schließungshinweis. [G, M2]
- Die Fragen nach Konto aus Deutschland/Österreich, Gebühren und deutschsprachigen Arbeitern haben sich damit erledigt. Zur Einordnung, falls der Freund danach fragt:
  - Die Regeln (Stand 2018) verboten Aufgaben, die eine **Anmeldung auf einer anderen Seite** verlangen, und das Abfragen von **Mailadressen**. [G, M2a] Ein TestFlight-Test braucht beides nicht zwingend, lag aber im Graubereich.
  - Die Gebühr lag bei 20 Prozent, ab 10 Personen je Aufgabe bei 40 Prozent. [V]
  - Die Arbeiter saßen überwiegend in den USA und Indien, deutschsprachige gab es kaum; die Antwortqualität galt ohne strenge Filter als schwach. [V]
- **Ehrliche Einordnung:** (a) Für Umfragen mit Bildschirmfotos war es brauchbar, aber schlechter als Prolific. (b) Für echte App-Tests war es nie der richtige Ort. Heute: weglassen.
- **Ersatz:** Prolific (unten). Der deutsche Anbieter Clickworker wäre zu prüfen, ist hier aber nicht belegt. [V]

### 2. Prolific

- **Gebühr:** 42,857 Prozent auf die Vergütung im Firmentarif. Hochschulen und Gemeinnützige zahlen 33,3 Prozent, brauchen dafür aber eine Mailadresse der Einrichtung; Gmail und Ähnliches zählen nicht. [G, M3]
- **Vergütung:** mindestens 8 USD je Stunde, empfohlen mindestens 12 USD je Stunde. [G, M3]
- **Beispiel von Prolific selbst:** 70 USD an Teilnehmer kosten im Firmentarif 100 USD. [G, M3]
- **Unser Fall, 30 Personen mal 5 Minuten (gerechnet):**
  - empfohlen: 30 mal 1,00 USD = 30 USD, plus Gebühr 12,86 USD = **42,86 USD**
  - Minimum: 30 mal 0,67 USD = 20 USD, plus Gebühr 8,57 USD = **28,57 USD**
  - Mehrwertsteuer fällt nur auf die Gebühr an [G], also etwa 2 bis 3 USD.
  - Für alle 30 Apps je eine Runde: rund 1.300 USD.
- **Filter:** Prolifics eigene Filter kosten nichts extra. [G, M3] Dass es Filter für "wohnt in Deutschland" und "benutzt iPhone" gibt, ist Vorwissen; die Liste der Filter wurde nicht geöffnet. [V] Die Liste lässt sich per Schnittstelle abrufen (`GET /api/v1/filters/`). [G, M4]
- **Schnittstelle:** Studie anlegen (`POST /api/v1/studies/`), veröffentlichen (`.../transition/` mit `PUBLISH`), Anmeldung per Token. [G, M4]
- **Achtung:** Deutsche Teilnehmer gibt es deutlich weniger als britische und amerikanische [V]. Mit dem Filter "Deutschland plus iPhone" kann es länger dauern, bis 30 Antworten da sind. Die Zahl der passenden Teilnehmer zeigt Prolific beim Anlegen an [V].
- **Für echte App-Tests** (TestFlight installieren) ist Prolific nicht gebaut. Ob das erlaubt ist, wurde nicht geprüft; bei Bedarf dort nachlesen, bevor Geld aufgeladen wird.

### 3. Userbrain, Testbirds, UserTesting

- **Userbrain:** Preise siehe Tabelle. [G, M5] Ein Tester liefert 5 bis 20 Minuten Bildschirm und Stimme. Auswahl nach Land, Alter, Geschlecht, Sprache, Gerät. Tests "in Englisch, Deutsch, Spanisch und weiteren Sprachen". Apps auf iPhone sind in allen Tarifen enthalten; **wie** die App auf das Gerät kommt (TestFlight), steht nicht auf der Preisseite. Die Seite nennt "$", ohne die Währung auszuschreiben.
- **Testbirds, UserTesting:** keine öffentlichen Preise gefunden, nur Suchtreffer. Beide richten sich an Firmen. Für 30 kleine Apps nicht sinnvoll.

### 4. BetaTesting.com und TestFi

- **BetaTesting:** 23 bis 39 USD je Guthaben, ein Guthaben je Tester bei einfachen Tests, Belohnung der Tester inbegriffen. Jahrestarif 3.588 USD mit 225 Guthaben. Mindestbelohnung je Tester 5 USD (bis 15 Minuten). Schnittstelle erst im Firmentarif ab 20.000 USD. [G, M6]
- **TestFi:** gefunden. 3,99 USD je schriftlichem Bericht, 5,99 USD je Aufnahme mit Stimme. iOS über App-Store-Seite oder **öffentlichen TestFlight-Link**. Erste Berichte meist nach Stunden, die meisten Aufträge sind binnen 48 Stunden voll. Betreute Variante "Pro" ab 249 USD für 5 handverlesene Tester. [G, M7, M8]
  - Vorsicht: sehr günstiger, kleiner Anbieter. Erst mit 5 Testern (30 USD) ausprobieren, ob die Aufnahmen etwas taugen.

### 5. Kostenlos bei Apple

- **TestFlight:** bis 10.000 externe Tester über öffentlichen Link, ohne deren Mailadresse zu kennen. Bis 100 interne Tester. Der erste Stand braucht Apples Beta-Prüfung. Tester können ein Bildschirmfoto machen, bemalen und abschicken; Abstürze kommen automatisch. Man sieht, wie viele den Link angesehen und die App geladen haben. Der Link lässt sich auf Gerätetyp und Systemversion beschränken. [G, M9]
- **Abruf per Schnittstelle:** Apples Dokumentation führt eigene Abrufe für Rückmeldungen mit Bildschirmfoto und für Absturzmeldungen. [T, M10] Nicht geöffnet, vor dem Einbau prüfen. Ein Forenbeitrag meldet, dass der Eingang bei einer App seit Mai 2026 hing. [T]
- **Laufzeit eines Test-Stands 90 Tage:** steht nicht auf der geöffneten Seite. [V]
- **Produktseiten-Optimierung:** erst nach Veröffentlichung, bis zu 3 Varianten, höchstens 90 Tage, nur Symbol, Bildschirmfotos und Vorschauvideo. [V, M11 nicht geöffnet] Für neue Apps mit wenig Besuchern liefert sie anfangs kaum Ergebnisse.
- **Regel, die immer gilt:** Tester dürfen für das Testen bezahlt werden, aber nie für eine Bewertung im Store (siehe `00-uebergreifend.md`).

## Empfehlung in drei Stufen

**Stufe 1: kostenlos (für alle 30 Apps, immer)**

- Jede App bekommt einen öffentlichen TestFlight-Link. Hochladen macht die CI.
- Tester: Freunde, Familie, die Foren aus `00-uebergreifend.md`.
- Rückmeldungen automatisch per Apple-Schnittstelle abholen und ins Soll-Konzept der App schreiben (Schnittstelle vorher prüfen, M10).
- Nach Veröffentlichung: Apples Produktseiten-Optimierung für Symbol und erstes Bildschirmfoto.

**Stufe 2: klein bezahlt (rund 45 bis 100 USD je App, für jede App vor dem Einreichen)**

- **Prolific-Umfrage, 30 Personen, 5 Minuten, rund 45 USD:** Bildschirmfotos von Einstieg, Ergebnis und Bezahlseite zeigen. Fragen: "Was macht diese App?", "Würdest du dem Ergebnis trauen?", "Was würdest du zahlen?". Läuft vollautomatisch per Schnittstelle.
- Dazu wahlweise **TestFi mit 5 bis 10 Aufnahmen, 30 bis 60 USD:** echte Bedienung der echten App.
- Für Vergleiche zweier Bilder bleibt PickFu der einfachste Weg (siehe `00-uebergreifend.md`).

**Stufe 3: groß bezahlt (nur für die 3 bis 5 wichtigsten Apps oder für den gemeinsamen Kern)**

- **Userbrain Flex, 1.100 USD für 30 deutschsprachige Videotests im Jahr.** Vorher die 2 Gratis-Tester nutzen und prüfen, ob TestFlight klappt.
- Weil alle Apps denselben Kern haben, gilt ein Fund im Fragebogen, in der Kamera oder auf der Bezahlseite gleich für alle Apps. 30 Videotests auf 5 Apps verteilt reichen deshalb weit.
- BetaTesting, Testbirds und UserTesting: für dieses Vorhaben zu teuer.

**Was der Inhaber selbst tun muss (einmalig, gebündelt):**

1. Prolific-Konto anlegen, etwa 100 USD aufladen, den Schnittstellen-Schlüssel sicher hinterlegen.
2. TestFi-Konto anlegen und einen Probelauf mit 5 Testern freigeben (rund 30 USD).
3. Bei jeder Anmeldung auf die Frage "Firma oder Privatperson" achten. Auf keiner geöffneten Seite stand, dass ein Gewerbe nötig ist; ausdrücklich bestätigt ist es aber auch nirgends. Im Zweifel beim Steuerberater nachfragen, da es um Ausgaben für ein späteres Geschäft geht.

## Was offen bleibt

- Prolific: genaue Filter für Deutschland und iPhone, Zahl der passenden Teilnehmer, Mindestaufladung, Regeln für App-Installation.
- TestFi: ob es deutsche Tester gibt, Rückerstattung, Qualität der Aufnahmen.
- Userbrain: TestFlight-Ablauf, Währung.
- Apple: Schnittstelle für Rückmeldungen und die Regeln der Produktseiten-Optimierung im Wortlaut.
- Testbirds, UserTesting, Clickworker: Preise.

## Quellen

Geöffnet und gelesen (10 Seiten, 28.11.2026):

- M1: Amazon Mechanical Turk, Hilfe (Schließung, Fristen): https://www.mturk.com/help
- M2: Amazon Mechanical Turk, Preisseite (nur noch Schließungshinweis): https://www.mturk.com/pricing
- M2a: Amazon Mechanical Turk, Nutzungsregeln (Stand 17.05.2018): https://www.mturk.com/acceptable-use-policy
- M3: Prolific, Hilfe "What is your pricing": https://researcher-help.prolific.com/en/articles/445239-what-is-your-pricing
- M4: Prolific, Dokumentation der Schnittstelle (Filter, Studie anlegen): https://docs.prolific.com/documentation/core-concepts/finding-the-right-participants
- M5: Userbrain, Preise: https://www.userbrain.com/en/pricing
- M6: BetaTesting, Preise: https://betatesting.com/pricing
- M7: TestFi, Preise: https://www.testfi.app/pricing
- M8: TestFi, Ablauf und TestFlight: https://www.testfi.app/app-testing-service
- M9: Apple, TestFlight: https://developer.apple.com/testflight/

Nur Suchtreffer, nicht geöffnet:

- M10: Apple, Schnittstelle für Rückmeldungen mit Bildschirmfoto: https://developer.apple.com/documentation/appstoreconnectapi/beta-feedback-screenshot-submissions ; Rückmeldungen ansehen: https://developer.apple.com/help/app-store-connect/test-a-beta-version/view-tester-feedback
- M11: Apple, Produktseiten-Optimierung: https://developer.apple.com/app-store/product-page-optimization/
- M12: Testbirds, Plattform und Preise: https://www.testbirds.com/en/why-testbirds/platform-pricing/
- M13: UserTesting, Tarife: https://usertesting.com/plans/platform
- Prolific, Rechner und Schnittstelle: https://www.prolific.com/calculator ; https://prolific.com/api
