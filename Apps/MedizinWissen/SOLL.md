# Soll-Konzept Medizin-Wissen (Arbeitsname „Lernvisite“)

Stand 14.12.2026 (Fassung 1, Konto 2). Leitbild: AMBOSS (LEITBILD.md). Grundlage: Branchenreport 4.12., Inhaber-Auftrag 14.12. 19:00, SOLL.md-Nachträge 14.12.

## 1. Eigener Nutzen (Apple 4.3) und Nische
AMBOSS verkauft eine redaktionelle Bibliothek + Fragenbank. Wir bauen keine zweite Bibliothek (Haftung, Lizenzen, Umfang), sondern:
**„Aus deinem Skript werden Prüfungsfragen.“** Medizin- und Pflege-Studierende, Azubis (Pflege, MFA, Rettungsdienst) fotografieren eigenes Lernmaterial
(Skript, Folie, Lehrbuchseite, Mitschrift; bis zu 4 Fotos) → die KI macht daraus Karteikarten und Einzelauswahl-Fragen im Fallbeispiel-Stil mit Erklärung →
Lernen mit Wiederholung im Abstand → Prüfungs-Fahrplan bis zum Prüfungstag. Jede Karte zeigt ihre Quelle (Ausschnitt des eigenen Fotos).
Bewertungs-Wunsch „eigene Inhalte lernen“ (LEITBILD.md Abschnitt 3) wird zur Kernfunktion; AMBOSS hat keine eingebauten Karteikarten.

## 2. Grenzen (Recht, Medizinprodukt) – fest
- **Keine Diagnose, keine Behandlungsempfehlung, keine Patientenfragen.** Die App ist eine Lernhilfe (Zweckbestimmung „Lernen für Prüfungen“), kein Nachschlagewerk
  für die Behandlung. Eingaben wie Symptome eines echten Menschen werden abgelehnt (Hinweis + Verweis auf Ärztin/Arzt, Notruf 112).
- **Quellen belegen:** Jede Antwort und Erklärung stützt sich auf das Foto; was die KI ergänzt, steht sichtbar als „Ergänzung, nicht aus Ihrer Vorlage – bitte im
  Lehrbuch prüfen“. Unsicherheit wird angezeigt (Kern-Baustein Sicherheitsstufe/Quelle aus `Components/Trust.swift`).
- **Keine Patientendaten fotografieren:** Hinweis an der Kamera; die KI wird angewiesen, Namen/Geburtsdaten nicht zu übernehmen.
- Hürde (HUERDEN.md): Abgrenzung Medizinprodukt/Haftung prüfen lassen, vor dem Einreichen.

## 3. Daten
Fotos gehen zur Auswertung an die KI (Kernfunktion, im Datenblatt), über den Proxy, der nichts speichert. Karten, Fragen, Lernstand, Fotos bleiben auf dem Gerät.
Kein Konto, keine Ranglisten mit anderen Nutzern.

## 4. Funktionen erste Fassung (aus Leitbild übernommen = Ablauf, nicht Aussehen)
1. Einstieg: 4 Fragen (Studiengang/Beruf, Prüfung + Datum, Fächer, Minuten pro Tag) → Fahrplan → erstes Foto → erstes Ergebnis gratis.
2. Foto → Analyse → Ergebnis: neuer Stapel mit Karten + Fragen, jede mit Quelle; einzelne Karten verwerfen/bearbeiten.
3. Lernen: „Heute fällig“ (Wiederholung im Abstand auf dem Gerät), Lernmodus (sofort Erklärung) und Prüfungsmodus (Zeit, Auswertung am Ende).
4. Sitzung zusammenstellen: Fach, Stapel, nur falsche, nur neue.
5. Verlauf/Analyse: Fächer-Stand, Trefferquote je Fach, schwache Themen, Empfehlung „als Nächstes“ (ohne Vergleich mit anderen).
6. Fahrplan bis zur Prüfung (Kern `RoadmapView`).
7. Suche in den eigenen Karten.
8. Profil: Sprache (Wie das iPhone + DE, EN, FR, ES, IT, PT, NL, PL), Prüfungsdatum, Erinnerung, Abo, Datenschutz, Hinweis „Lernhilfe, keine Diagnose“.
9. Ehrliche Bezahlseite: Gratis 3 Auswertungen insgesamt + 1 Prüfung auf Zeit, Lernen mit allen Karten und Fahrplan bleiben gratis; Premium unbegrenzt Auswertungen + Prüfungen auf Zeit.
   Preise als Annahme unter AMBOSS (z. B. 6,99 €/Monat, 39,99 €/Jahr) – Hürde Geld: Preise vom Inhaber bestätigen.

Zweiter Schritt (leitbild_info): Webversion + Anmeldung mit Apple-ID + Abgleich über iCloud des Nutzers.

## 5. Kein KI-Look (Nachtrag 18:15 B, feste Anforderung)
Verbotene Muster meiden (runde Karten mit weichem Schatten, 2×2-Kacheln, Symbol im Farbkreis vor jeder Zeile, „Guten Morgen“-Kopf, Fortschrittsring als Hauptelement,
Verläufe/Glas, Emoji, Funkel-Symbole, Systemschrift ohne Rangordnung, zentrierte Leer-Zustände, Creme + Grün/Rost). Pflicht: eigenes Raster mit Ungleichheit,
3 Schriftstufen, eigene Symbole, eigenes Diagramm passend zum Lernen (z. B. „Fächer-Regal“/Stapelhöhen statt Ring), echte Beispielinhalte (z. B. Herzinsuffizienz,
Niere, Pharmakologie), Tonfall von Studierenden für Studierende, Details mit Absicht (Karteikarten-Kante, Lineatur, Stempel „fällig“).
Prüfung: Claude-Unter-Agent ohne Vorwissen + Astra blind („KI-Standard oder Agentur?“).

## 6. Mindestabstand zum Marktführer (17:15/17:30)
Start ist NICHT ein Suchfeld (AMBOSS), sondern der heutige Stapel mit großer Fällig-Zahl + Kamera-Knopf; Analyse als eigenes Diagramm statt Prozent-Balken/Vergleich.
Zwei Markenzeichen auf dem Start: (1) „Stapel-Kante“ – die heute fälligen Karten als sichtbarer Kartenstapel mit Höhe = Menge, (2) „Prüfungs-Countdown-Lineal“ – Tage bis zur
Prüfung als Lineal mit Fach-Markierungen.

## 7. Bildschirme für die Entwürfe
Start · Kernablauf (Foto → Ergebnis-Stapel) · Lernen (Frage mit Erklärung) · Menüleiste · Verlauf/Analyse · Profil · Gesamtbild.
Je Bildschirm 5 Varianten (1 Marktführer-Nachzeichnung, 4 eigene, 1 Empfehlung) + ≥ 5 Grundstile, dazu Astra ≥ 2 Varianten + 1 Grundstil; Abstimmung bis 3 Runden.

## 8. Annahmen (koordination/entscheidungen/medizinwissen.md)
A1 Zielgruppe Studierende/Azubis statt fertiger Ärzte (keine Behandlungs-Nutzung). A2 Name „Lernvisite“ vorläufig (Markenprüfung = Hürde). A3 Preise wie oben.
A4 Erzeugung über den bestehenden Proxy (Rezept `proxy/src/recipes/medizinwissen.ts`).

## 9. Marke und Gestaltung (Nachtrag 19:50)
Internationaler Name für alle Länder (≤ 12 Zeichen, sprechbar in DE, EN, FR, ES, IT, PT, NL, PL, Marke EU/USA frei, App-Store-Name frei); Untertitel je Sprache.
„Lernvisite“ fällt durch (deutsch) → Namenswahl Claude + Astra (marke/namen.md, vorläufig „Recallo“). Reihenfolge: Name → Markenidee → Logo → Grundstile → Bildschirm-Varianten,
alles aus derselben Markenidee; jede Stufe Claude + Astra, bis 3 Runden, dann übernehmen. Sprachumschalter von Anfang an (Profil → Sprache).

## Nachtrag 14.12.2026 ~21:15: aus der Video-Auswertung (45 Videos, docs/leitbild/videos/MedizinWissen/)
- Übernommen: zweistufiges Antwort-Feedback bei Fallfragen (falsch → rot mit Begründung, Lösung bleibt verdeckt, zweiter Versuch), Antworten ausschließen (durchstreichen),
  offener Export der eigenen Karten für Anki (Beschwerde „Notizen im System gefangen“).
- Nicht übernommen (Nische, Recht): Bibliothek, Arzneimittel-Werkzeuge, Rechner, KI-Chat zu Patientenfragen, Klinik-Lizenzprüfung.
- Später prüfen: Fachbegriffe antippbar (key_terms aus der Auswertung im Stapel speichern), Lernplan mit Lerntagen je Woche.

## Nachtrag 14.12.2026 ~23:00: Name und Symbol entschieden (Abstimmung Claude + Astra, Runde 1)
Name **TintaTempo** (Recallo fällt aus: „Recallio“ im App Store). Markenidee: eigene Unterlagen → prüfungsnahe Karten und Fallfragen mit Belegstelle, rechtzeitig vor dem Examen.
App-Symbol Astra B. Grundstil „Antwortbogen“ passt weiter (Kreuz-Blau, Blaupapier). Hürde: Markenprüfung (Nähe „Tempo“). Einzelheiten marke/ABSTIMMUNG.md.

## Nachtrag 15.12.2026 ~03:00: Design-Standard umgesetzt (koordination/DESIGN_STANDARD.md, Auftrag 14.12. 23:25)
Grundstil „Leicht · Himmelblau“ statt „Antwortbogen“: Hintergrund #F6F7F9 (dunkel #0B0B0F), weiße Karten Radius 20 mit feiner Linie #ECEDF0 und sehr leichtem Schatten,
SF Pro (Zahlen SF Pro Rounded, leicht), Titel semibold, keine Großbuchstaben-Etiketten, Pillen-Knöpfe. Akzent Himmelblau #1A8FE3 (Familie im Stilregister frei),
Rot #E5484D nur als kleiner Akzent für „falsch“/„bitte prüfen“. Markenzeichen bleiben: Antwort-Kästchen (abgerundet, Haken/Kreuz), Stapel-Kante, Prüfungs-Lineal.
App-Symbol: Astra B in Himmelblau auf Weiß. Offen: Blindtest „leicht/menschlich/ähnelt anderer App?“ (Unter-Agent + Astra), Astra-Gegenentwurf im neuen Standard.
Aus Astras Entwurf übernommen (Inhalte): Quelle sichtbar als Teil der Oberfläche, Karten und Fallfragen getrennt messen, keine „Prüfungsreife“-Prognose.
