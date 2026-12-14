# Name – vorläufiges Claude-Ergebnis (Teil 3, 14.12.2026 22:15 Wien)

Astra-Auftrag `frage-name-schaltpult-1` liegt in der Warteschlange (cznay1 `docs/qualitaet/gegenlesen/anfrage.txt`). Bis zur Antwort gilt dieses Ergebnis
als Arbeitsstand (SOLL.md 22:00 „Engstellen zuerst“). Die App heißt im Code weiter „Schaltpult“, bis Claude + Astra sich einig sind.

Prüfung (Websuche; App-Store-Schnittstelle und Domain-Abfrage sind aus der Cloud gesperrt, darum Domains noch offen = Hürde):

| Name | Fund | Urteil |
| --- | --- | --- |
| Kanalo | „Kanalo“ ist schon eine IPTV-App für iPhone (gleiches Umfeld Fernsehen) | fällt durch |
| Tivola | Tivola Publishing (Berliner Lernsoftware-Verlag); Klang nah an TiVo (Fernseh-Marke) | fällt durch |
| Telino | US-Marken TELINO in Klasse 9 (Software), Inhaber in Frankreich | hohes Risiko |
| Dialto | UK-Markenanmeldung „Dialto Ltd“ 2025 (Produktgestaltung, Unterhaltungselektronik) | Risiko |
| Zaply | Firma Zaply (Brasilien, Handel/Werbung), keine App | mittleres Risiko, andere Branche |
| Lampio | kein Fund (nur ähnliche: Lampora, Lampova) | frei nach Websuche |
| Panelo | kein Fund (ähnlich: Planeo, Planelo, Panels) | frei nach Websuche |
| Tastio, Pultino, Stelio | nicht geprüft (deutsche Wortwurzel bzw. schwach im Nutzen) | zurückgestellt |

Bewertung A merkbar · B sagt den Nutzen · C unterscheidbar · D als Beschriftung (1–5):

| Platz | Name | A | B | C | D | Summe | Begründung |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | **Lampio** | 5 | 3 | 5 | 5 | 18 | trägt die Markenidee (gelbe Meldelampe zeigt, wo der Daumen hin soll); „lampo“ IT = Blitz, „lampa“ PL/SE = Lampe – überall freundlich, leicht zu sprechen |
| 2 | Zaply | 4 | 4 | 3 | 4 | 15 | „zappen“ kennt man in DE/FR/ES/IT/NL/PL; im Deutschen „Tsaply“ gelesen; Firmenname schon in Brasilien |
| 3 | Panelo | 3 | 3 | 4 | 4 | 14 | „Panel“ = Pult in allen Sprachen, aber blass |

Markenidee zu Lampio: „Die Fernbedienung mit der Meldelampe“ – eine gelbe Lampe zeigt immer den nächsten Schritt (Daumen, Verbindung, Prüfung); ruhig, handwerklich, Klartext.
Grundstil „Stellwerk“ passt unverändert (Meldelampe #FFC61A ist schon das Hauptmerkmal).

Logo: Entwürfe A–F in `logo/` (A, B für Lampio; C, D für Zaply; E, F für Panelo), Astra-Auftrag `frage-logo-schaltpult-1`.
Vorläufige Claude-Empfehlung: **A** (Lampe über eckigem Steuerkreuz) – sagt Fernbedienung und Lampe zugleich, auf 29 px klar.
Offen (Hürde): Markenregister EUIPO/USPTO/DPMA und Domains lampio.app/.com von Hand prüfen.

## Logo-Entscheidung (14.12.2026 23:10 Wien, Claude + Astra)
- Astra `frage-logo-schaltpult-1` (docs/qualitaet/gegenlesen/ auf cznay1): Platz 1 eigener Entwurf „Meldelicht“ 24/25 (vier Richtungstasten um
  eine gelbe Lampe), Platz 2 „Doppelsteuerung“ 23/25, Platz 3 C „Z mit Endpunkt“ 21/25.
- Claude: Vergleich bei 29/60 px (`marke/logo/vergleich-J-G-klein.png`) – Meldelicht als Steuerkreuz sofort erkennbar, Z mit gelbem Block wird klein unruhig.
  → Einig: **Meldelicht** = App-Symbol. Umgesetzt mit Astras Verbesserung 1 (Tasten außen 304 statt 272 breit): `marke/logo/logo-J-meldelicht-{dunkel,hell}.svg`.
- Folge (Astra): „Eine Lampe, eine Bedeutung: hier geht es weiter“ – Gelb nur für die nächste Handlung; Ergebnisse immer im Klartext.
  Gleiche Geometrie für die OK-Taste im Pult prüfen (nächster Schritt).
