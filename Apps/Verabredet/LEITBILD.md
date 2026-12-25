# Leitbild: Partnersuche (Arbeitsname „Verabredet“)

Stand 14.12.2026 · Verfahren: `docs/LEITBILD_VERFAHREN.md` (Zweig `claude/project-thread-cznay1`), Reserve aus dem Branchenreport
(`koordination/projektordner/branchenreport/rangliste-ohne-kapital.json`, Schlüssel `dating`). Alles in eigenen Worten; keine Bilder,
Logos, Texte oder Namen des Leitbilds werden übernommen.

**Einschränkung der Recherche:** apps.apple.com und tinder.com sind aus der Arbeitsumgebung nicht direkt lesbar; gelesen wurden
Suchauszüge (Match-Group-Geschäftszahlen, Bewertungs-Sammler unstar.app, Trustpilot, ConsumerAffairs, deutsche Preisvergleiche giga.de,
netzwelt.de, trusted.de, Apple-Entwicklerforum). Was nicht belegt ist, steht als „vermutet“. Videos: Auftrag in
`docs/leitbild/videos/auftraege.md` (Ordner `Verabredet`).

## 1. Branchenführer

| App | Kernleistung | Zahlen | Quelle, Abruf 14.12.2026 |
| --- | --- | --- | --- |
| **Tinder** (Match Group) | Profile per Wischen (rechts/links), Match bei Gegenseitigkeit, dann Chat | US-Führer der Kategorie (Rangliste: 770 Mio. $ US-Markt); Q4 2025 Tinder-Direktumsatz 464 Mio. $ (−3 %), 8,8 Mio. Zahlende; ca. 1,7 Mio. Bewertungen, Schnitt 4,19 | Match Group Q4/Gesamtjahr 2025 (ir.mtch.com, 3.2.2026); unstar.app |
| Hinge (Match Group) | „zum Löschen gemacht“: Profile aus Fragen + Fotos, Like auf ein einzelnes Element mit Kommentar | Q4 2025 Direktumsatz 186 Mio. $ (+26 %), 1,9 Mio. Zahlende | Match Group Q4 2025 |
| Bumble | Frauen schreiben zuerst | DE unter den 3 meistbewerteten | Rangliste (`de_apps`) |
| Parship / ElitePartner, LOVOO | DE: Fragebogen-Partnervermittlung (teuer) bzw. Umkreis-Chat | – | Marktkenntnis, vermutet |

Markt DE (Rangliste): 427.907 Bewertungen über Tinder, Hinge, Bumble, Schnitt 4,2. Match Group gesamt 2025: 3,49 Mrd. $ Umsatz, 14,2 Mio. Zahlende (−5 %).

**Entscheidung:** Leitbild ist **Tinder** (US-Führer laut Rangliste, deutschsprachig). Abgleich für den Gegenentwurf: Hinge (wächst als einzige stark,
weil es auf echte Treffen statt Wischen setzt).

**leitbild_info:** Anmeldung mit Apple-ID: ja (neben Telefonnummer, Google, Facebook; vermutet belegt). Konto-Abgleich: ja, serverseitig
(eigenes Konto, nicht iCloud). Webversion: ja (tinder.com im Browser).

## 2. Was das Leitbild macht

### Menüleiste (vermutet nach üblichem Aufbau, Videos klären)
5 Reiter: Entdecken (Kartenstapel) · Erkunden/Bereiche · Likes („Wer dich mag“, Gold) · Chats · Profil.

### Startseite „Entdecken“
Vollbild-Karte mit Foto, Name, Alter, Entfernung; Wischen rechts (Like), links (Nein), hoch (Super Like); runde Knöpfe unten
(Zurück, Nein, Super Like, Like, Boost). Werbung/Upsell-Karten im Stapel.

### Kernablauf „Kennenlernen“
1. Profil anlegen (Fotos, Geburtstag, Geschlecht, Suche nach, Entfernung) – ca. 10–15 Schritte.
2. Wischen; bei gegenseitigem Like „It's a Match“-Bildschirm.
3. Chat im Reiter Chats; Treffen außerhalb der App. → bis zum ersten Treffen viele Dutzend Wischer und Nachrichten.

### Sicherheit
Foto-Verifizierung per Selfie-Video (blauer Haken), Meldefunktion, Hinweise zum ersten Treffen (Hilfe-Center). Freigabe des Treffens an Freunde
gab es zeitweise über Partner-Apps (vermutet).

### Bezahlseite und Preise (DE, Quellen widersprechen sich, altersabhängig)
Plus ca. 16,49–19,99 €/Monat (unbegrenzt Likes, Zurück, Reisepass, keine Werbung); Gold ca. 24,99–29,99 € (wer dich mag, Top Picks, Boost);
Platinum ca. 33–39 € (Nachricht vor dem Match, Vorrang); „Select“ 499 $/Monat auf Einladung. Preise unterscheiden sich nach Alter.

### Was Nutzer loben und bemängeln (Trustpilot, ConsumerAffairs, unstar.app 2025–2026)
- Lob: riesige Auswahl, schnell, kostenlos nutzbar.
- Kritik: **Bots und Fake-Profile** (ca. 21 % der Beschwerden laut unstar), **Preise/Bezahlschranken** (ca. 42 % der negativen Bewertungen),
  Sperrungen ohne Begründung (auch zahlender Konten), Abbuchung nach Kündigung, **Wisch-Müdigkeit** (79 % der Gen Z erleben Ermüdung,
  Forbes Health 2024), viele Matches ohne Gespräch, Gespräche ohne Treffen.

## 3. Funktionsliste des Leitbilds

| Nr. | Funktion | Beleg |
| --- | --- | --- |
| F1 | Kartenstapel mit Wischen | allgemein bekannt, Bewertungen |
| F2 | Match bei Gegenseitigkeit, dann Chat | dto. |
| F3 | Umkreis, Alter, Geschlecht als Filter | dto. |
| F4 | Foto-Verifizierung (Selfie) | Hilfe-Center (Suchauszug) |
| F5 | Melden/Blockieren | dto. |
| F6 | Wer hat mich geliked (Gold) | Preisvergleiche |
| F7 | Boost, Super Like, Vorrang (Platinum) | Preisvergleiche |
| F8 | Reisepass (anderer Ort) | Preisvergleiche |
| F9 | Webversion, Konto auf dem Server | tinder.com |
| F10 | Werbung in der Gratisfassung | Preisvergleiche |

## 4. Folgerung für unsere App
Tinder misst Erfolg in Wischern und Matches; Nutzer klagen über Müdigkeit, Fakes und Kosten. Hinge wächst, weil es näher am Treffen ist.
Unsere Lücke: **erst der Plan, dann die Person** – man schlägt ein konkretes Treffen vor (was, wann, Stadtteil), andere fragen mit einem Satz an,
höchstens wenige Vorschläge pro Woche, Echtheit per Foto-Prüfung. Siehe `SOLL.md`.

Stand 25.12.2026: Umgesetzt als „Zwei Kreise“: Jede Person ist ein Kreis, ein Plan sind zwei. Vorn steht immer die andere Person. Der zweite
Kreis ist gestrichelt (frei), zu einem Drittel gefüllt (angefragt) oder voll und überlappt den ersten (zugesagt); mit der Zusage füllt sich
auch das Ortsbild.

Quellen: ir.mtch.com (Match Group Q4/Gesamtjahr 2025); unstar.app/blog/best-dating-apps-ranked-by-negative-reviews-2026; trustpilot.com/review/tinder.com;
consumeraffairs.com/dating_services/tinder.html; giga.de, netzwelt.de, trusted.de (Tinder-Preise); developer.apple.com/forums (4.3(b) Dating).
