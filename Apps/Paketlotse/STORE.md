# Paketlotse: Store-Paket (Entwurf, Stand 14.12.2026)

Nichts hiervon ist eingereicht. Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11) und mit dem Ja des Inhabers.
Grundlage: App-Stand `claude/paket-leitbild` (Prüflauf 49292561459 grün), `SOLL.md`, `APP.md`.

Regeln für diesen Text:
- Keine „Live-Verfolgung“, keine Ankunftszeit versprechen. Der Stand kommt vom Paketdienst (Seite auf Tippen) oder vom Nutzer.
  Automatische Abfrage erst erwähnen, wenn sie gebaut ist.
- Keine fremden App-Namen. Paketdienste werden nur in der Beschreibung genannt (die App öffnet deren Seiten), mit dem Satz,
  dass Paketlotse unabhängig ist. In Stichwörtern keine Markennamen (Richtlinie 2.3.7).
- Datenschutz wie im Datenblatt: Sendungen werden nur in der App auf dem iPhone gespeichert; die Kamera liest nur die Nummer;
  „Bei … ansehen“ schickt die Sendungsnummer an den Paketdienst. Nie pauschal „alles bleibt auf dem iPhone“.
- Keine festen Euro-Beträge, solange die Preise nicht in App Store Connect angelegt und abgeglichen sind.
- Längen: Name/Untertitel ≤ 30, Werbetext ≤ 170, Stichwörter ≤ 100 Zeichen (nachgezählt mit `len()` am 14.12.2026).

## Botschaften gegen die Ärgernisse im Markt

| Ärgernis | Unsere Aussage | Darf stehen, weil |
| --- | --- | --- |
| Werbung in Tracking-Apps | „Keine Werbung.“ | kein Werbe-Baustein im Code |
| Status hängt, erfundene Zeiten | „Der Stand kommt vom Paketdienst oder von dir – nie geraten.“ | Zeitleiste mit Herkunft je Eintrag |
| Konto-Zwang, Postfach-Zugriff | „Kein Konto, kein Zugriff aufs Postfach.“ | keine Anmeldung, Einfügen statt Mail-Lesen |
| Abo-Ärger | „Bis 5 offene Sendungen gratis. Kein Wochenabo.“ | `Ledger.freeOpenShipments = 5`, nur Jahr/Monat |
| Rücksendung vergessen, Geld nicht da | „Rücksende-Wächter mit Summe ‚Noch offen‘.“ | `ReturnsView`, Erinnerungen |

## Deutsch

**Name (21):** Paketlotse: Sendungen

**Untertitel (28):** Pakete, Abholen und Retouren

**Werbetext (140):** Alle Pakete in einer Liste: was heute kommt, was du abholen musst, wo noch Geld aus einer Rücksendung fehlt. Scannen oder einfügen – fertig.

**Stichwörter (93):** paket,sendungsverfolgung,tracking,retoure,rücksendung,abholen,packstation,lieferung,paketshop

**Beschreibung:**
Paketlotse bringt Ordnung in deine Bestellungen.

SENDUNG IN DREI TIPPS
Plus tippen, Etikett scannen oder Nummer aus der Versandmail einfügen, speichern. Den Paketdienst erkennt die App an der Nummer. Passt eine Nummer zu mehreren Diensten, fragt sie nach, statt zu raten.

ALLES AUF EINEN BLICK
Heute erwartet, abholen, unterwegs, zugestellt – sauber getrennt. Zu jeder Sendung eine Zeitleiste, die zeigt, woher jeder Eintrag stammt. Mit einem Tipp öffnest du die Verfolgungsseite des Paketdienstes.

ABHOLEN OHNE SUCHEN
Abholcode groß zum Vorzeigen, Ort und Frist. Am Tag vor der Frist erinnert dich die App.

RÜCKSENDE-WÄCHTER
Was geht zurück, bis wann, wann abgeschickt, wann das Geld da sein sollte. Oben die Summe „Noch offen“. Erinnerungen an Rücksendefrist und Erstattung.

EHRLICH
Kein Konto, keine Werbung, kein Zugriff auf dein Postfach. Deine Sendungen werden nur in der App auf deinem iPhone gespeichert. Die Kamera liest nur die Nummer, das Bild wird nicht gespeichert. Erst wenn du „Beim Paketdienst ansehen“ tippst, geht die Sendungsnummer an den Dienst.

Funktioniert mit DHL, Deutsche Post, Hermes, DPD, GLS, UPS, FedEx, Amazon, Österreichischer Post, Schweizer Post, PostNL und weltweit über 17TRACK. Paketlotse ist unabhängig und gehört zu keinem Paketdienst.

Gratis: bis zu 5 offene Sendungen und 2 offene Rücksendungen mit allen Grundfunktionen. Paketlotse Plus (Jahr oder Monat, 7 Tage gratis testen) hebt die Grenzen auf. Kein Wochenabo. Kündbar jederzeit in den iPhone-Einstellungen.

In 8 Sprachen: Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch.

**Neu in 1.0:** Erste Fassung.

## English

**Name (21):** Paketlotse: Shipments

**Subtitle (28):** Parcels, pickups and returns

**Promotional text (141):** All your parcels in one list: what arrives today, what to pick up, where a refund is still missing. Scan or paste – done. No account, no ads.

**Keywords (83):** parcel,package,tracking,return,refund,pickup,locker,delivery,order,shipment,tracker

**Description:** wie Deutsch, sinngleich (Übersetzung siehe unten, Abschnitt „Weitere Sprachen“).

## Weitere Sprachen
FR, ES, IT, PT, NL, PL: Übersetzung folgt (zweites Modell, gegengelesen), zusammen mit den Bildschirmfotos.

## Offene Punkte
- Bildschirmfotos je Sprache (Workflow `screenshots.yml`, Startargumente `-seedDemo YES -startTab shipments|pickup|returns`).
- Datenschutzseite `paketlotse/privacy.html` und Hilfe-Seite auf GitHub Pages anlegen.
- Datenschutzangaben in App Store Connect: „Keine Daten erhoben“ (keine Übertragung an uns; die Paketdienst-Seite öffnet sich im Browser).
