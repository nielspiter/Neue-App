# Soll-Konzept „Depotlupe“ (Projekt boerse) – Fassung 1, 14.12.2026

Arbeitsname der App: **Depotlupe** („Mein Depot, klar erklärt“). Projekt-id: boerse. Konto 2, Zweig `claude/boerse-leitbild`.
Grundlage: Branchenreport 4.12. (Reserve, „Börse & Geldanlage-Info“, US ~95 Mio. $, DE ~61.800 Bewertungen, Schnitt 4,62),
`Apps/Boerse/LEITBILD.md`, koordination/SOLL.md (alle Nachträge 14.12.).

## 1 Branchenführer und Leitbild
- Branchenführer der Kategorie (Umsatz, Bewertungen DE/US): **TradingView** (Charts, Beobachtungslisten, Ideen-Gemeinschaft).
- Leitbild für den Kernablauf (Depot verfolgen): **getquin** (DACH-Marktführer Depot-Tracker), daneben Parqet.
- Die Nachzeichnung „So macht es der Marktführer“ zeigt je Bildschirm den getquin-Aufbau (Suche/Detail: TradingView). Sie wird nie gebaut.

## 2 Eigener Nutzen (Apple 4.3) – klar eigene Nische
Keine weitere Chart- oder Handels-App. Depotlupe ist ein **Depot-Begleiter für Einsteiger und Ältere im DACH-Raum**, der die
**eigenen Unterlagen** versteht: Abrechnung, Depotauszug oder Dividendengutschrift fotografieren oder als PDF teilen →
die App liest Wertpapier, Stückzahl, Kurs, Gebühren, Steuern und Ausschüttungen heraus und erklärt in einfachen Worten:
1. **Kosten-Röntgen**: Was kostet mich mein Depot laufend im Jahr in Euro (Depotgebühr + laufende Fondskosten/TER)? Einmalige Ordergebühren der letzten 12 Monate stehen getrennt daneben (Blindbewertung 14.12.: nicht vermischen).
2. **Steuer-Zählwerk je Land**: DE Freibetrag-Uhr (Sparer-Pauschbetrag 1.000 €/2.000 € verbraucht), AT „KESt einbehalten dieses Jahr“, CH „Verrechnungssteuer einbehalten, teils rückforderbar“. Ziffern verkleinern sich ab 5 Stellen.
3. **Ausschüttungs-Kalender** aus den echten Gutschriften, mit Monatsstreifen.
4. **Klumpen-Blick**: Länder, Branchen, Anbieter und Einzelwerte, die zu viel Gewicht haben – als Feststellung, nie als Rat.
5. **Wörterbuch** an jeder Zahl („TER“, „thesaurierend“, „Vorabpauschale“), 8 Sprachen.
Getquin/Parqet setzen auf Bank-Anbindung, Gemeinschaft und Konto; TradingView auf Charts. Depotlupe: kein Konto, keine Bank-Anbindung,
alles auf dem Gerät, Erfassung über das Papier/PDF, das der Nutzer ohnehin bekommt.

## 3 Funktionen und Menüführung (Kern wie Leitbild, Aussehen eigen)
Menüleiste unten (5): **Depot · Erfassen · Ausschüttungen · Wissen · Ich**.
- Depot (Start): Gesamtwert laut letztem Stand + Datum des Stands, Freibetrag-Uhr, Kosten im Jahr, Positionsliste (Name, Stück, Wert, seit Kauf).
- Erfassen: Kamera/PDF/Fotos → erkannte Zeilen prüfen (jede Zeile antippbar korrigieren) → speichern. Auch Handeingabe. 2–3 Tipps.
- Position: Kaufhistorie, Einstand, Kosten, Ausschüttungen, „Was ist das?“ (Fonds/ETF/Aktie in einfachen Worten), ISIN.
- Ausschüttungen: Kalender (12 Monatsstreifen), Liste der Gutschriften, Summe Jahr, Steuer einbehalten.
- Auswertung (im Depot-Reiter, zweite Ebene): Streuung (Länder, Branchen, Anbieter), Kosten-Röntgen, Klumpen-Hinweise.
- Wissen: kurze Erklärstücke zu Begriffen der eigenen Unterlagen; keine Kauf- oder Verkaufsempfehlung.
- Ich: Land (DE/AT/CH), Freistellungsauftrag, Sprache (Wie das iPhone + 8), Export (CSV/PDF), Daten löschen, Abo, Hinweise.
- Kurse: **Fassung 1 ohne laufende Kursdaten** (Werte aus dem letzten Dokument oder von Hand nachgetragen, Datum immer sichtbar).
  Laufende Kurse sind ein späterer Baustein, sobald die Lizenz geklärt ist (Hürde, siehe §7).

## 4 Daten
- Alles auf dem Gerät (SwiftData/Dateien), kein Konto, keine Bank-Anbindung.
- Texterkennung zuerst auf dem Gerät (Apple Vision). Nur wenn der Nutzer zustimmt, darf das Bild eines schwer lesbaren Dokuments zur
  KI-Auswertung über den Proxy (Kernfunktion „Dokument verstehen“, im Datenblatt; Name/Adresse/IBAN werden vorher geschwärzt). Speichert nichts.

## 5 Bezahlseite (ehrlich)
Kostenlos: 1 Depot, bis 10 Positionen, Handeingabe, Wörterbuch. Plus (Jahr und Monat, kein Wochenabo): Dokument-Erfassung unbegrenzt,
Kosten-Röntgen, Freibetrag-Uhr, Ausschüttungs-Kalender, Export. Preise nach Handbuch-Preisregel (Annahme: 2,99 €/Monat, 19,99 €/Jahr).

## 6 Kein KI-Look (SOLL.md 18:15 B, feste Anforderung)
- Höchstens 1 der verbotenen Muster; keine Fortschrittsringe, keine 2×2-Kacheln, kein „Guten Morgen“, keine Verläufe/Glas/Emoji/Funkel.
- Zur Sache erfunden: Freibetrag-Uhr als **Zähluhr/Rollzählwerk** (nicht Ring), Kosten als **Beleg-Streifen**, Streuung als
  **gestapelter Waagen-Balken**, Ausschüttungen als **12 Monatsstreifen**. Echte Beispielinhalte (z. B. „Vanguard FTSE All-World“, „Allianz“,
  „iShares Core MSCI World“) statt Platzhalter. Tonfall: ruhig, sachlich, wie ein guter Bankberater ohne Verkaufsdruck.
- Eigene Schrift-Rangordnung (≥ 3 Stufen), Festbreiten-Ziffern für Zahlen, bewusste Ungleichheit (Gesamtwert groß, Nebenwerte klein).
- Blindprüfung „KI-Standard oder Agentur?“ durch Unter-Agent und Astra; Ähnlichkeit zu anderen Apps (Stilregister, besonders Kartenwert „Kursblatt“) ausschließen.

## 7 Hürden (merken, nie anhalten; koordination/HUERDEN.md)
1. Keine Anlageberatung (WpHG/KWG, BaFin): nur Darstellung eigener Daten und allgemeine Erklärungen; Hinweis im Erststart und im Impressum. Rechtsprüfung vor Veröffentlichung.
2. Kursdaten-Lizenz für laufende Kurse (Geld/Vertrag) – Fassung 1 kommt ohne aus.
3. Steuer-Angaben (Pauschbetrag, KESt): nur Übersicht, „keine Steuerberatung“.
4. KI-Auswertung von Bank-Dokumenten: Schwärzen, Zustimmung, Datenblatt.

## 8 Bildschirme für die Entwürfe
1 Depot (Start) · 2 Erfassen (Dokument geprüft) · 3 Menüleiste · 4 Position · 5 Auswertung (Streuung & Kosten) · 6 Ausschüttungen · 7 Ich (Profil).

## 9 Weiter
Sprachen DE, EN, FR, ES, IT, PT, NL, PL mit Sprachauswahl im Profil. Webversion/iCloud-Abgleich: zweiter Schritt, falls der Branchenführer
sie hat (siehe leitbild_info). Messlatte und Freigaberegel gelten; Einreichen erst nach Hürden und Ja des Inhabers.

## 10 Marke und Gestaltung (SOLL.md Nachträge 19:40/19:50)
- „Depotlupe“ ist nur Arbeitsname und fällt nach 19:50 durch (deutsch). Neuer internationaler Name im Team Claude + Astra: je ≥ 8 Vorschläge
  (Claude: marke/name-claude.md; Astra: Lauf frage-name-boerse-1), Prüfung App Store/DPMA/EUIPO/Domains, blinde Bewertung, bis 3 Runden, dann übernehmen.
- Reihenfolge: Name → Markenidee (Entwurf: „Ihr Depot, so klar wie ein Kontoauszug“) → App-Symbol → Grundstile aus derselben Idee → Bildschirm-Varianten.
  Der Stil „Sparbuch“ wird nach der Namenswahl gegen die Markenidee geprüft; Funktionen bleiben.
- 8 Sprachen und Sprachumschalter von Anfang an (im Grundgerüst vorhanden); App-Store-Untertitel je Sprache, Name überall gleich.

## 11 Nachbesserung nach 45 Videos (Bildschirm-Katalog docs/leitbild/videos/Depotlupe/, 14.12.2026, SOLL.md 23:40)
Quelle: ZUSAMMENFASSUNG.md + BILDSCHIRME.md auf cznay1 (TradingView, getquin, Parqet, Finanzfluss Copilot; V-Nummern = Videodateien).
Fassung 1 (aufgenommen):
1. Freibetrag-Uhr zählt auch realisierte Gewinne aus Verkaufsabrechnungen (und Verluste), nicht nur Ausschüttungen; Liste „Verkaufte Positionen“ (V11, V31, V33, V48).
2. Mehrere Fotos/PDFs auf einmal erfassen, Bank wird nicht vorher gewählt (V11, V14, V48).
3. Ausschüttungs-Monat antippen → wer hat gezahlt (V41, V43, V48).
4. „Erwartet (wie im Vorjahr)“ getrennt von „erhalten“, klar als Annahme beschriftet; keine Marktdaten (V14, V41, V48).
5. Auge „Beträge ausblenden“ für alle Euro-Werte (V26, V38).
6. App-Sperre mit Face ID/Code im Bereich „Ich“ (V12, V15, V33, V48).
7. Ausschüttungs-Kennzahlen in Worten: letzte 12 Monate, im Schnitt pro Monat, Ertrag auf Ihren Einstand (V10, V43, V48).
8. Buchungsart „Kapitalmaßnahme“ (Split/Zusammenlegung/Einbuchung/Ausbuchung) in der Prüfmaske (V41, V43, B4).
9. Handeingabe: Gebühren/Steuern/Uhrzeit eingeklappt, „Speichern und nächste“ (V31, V42).
Später: CSV-Import aus Portfolio Performance/getquin (V34, Fassung 1.1); ETF-Durchschau (Lizenzdaten nötig); Teilen-Bild nur in Prozent, lokal.
Bewusst nicht: Index-Vergleich, Beobachtungsliste, Kursalarm, Gemeinschafts-Feed, Aktien-Auswahl (Beratung/Kursdaten).
Werbeaussagen gegen Ärgernisse der Leitbilder: „Kein Abgleich, der abbricht – Ihr Beleg ist die Quelle“, keine Werbung/kein Premium-Schild an jeder Kachel,
kein Konto, jede Zeile korrigierbar mit Quelle und Stand-Datum; Copilot mobil ohne PDF-Import (V12) = unsere Stärke.
Abstand (Kopier-Risiko): „Kosten-Röntgen“ zu nah an Parqet „X-Ray/Röntgen“ → umbenannt in **„Kosten-Beleg“**. Start ohne Kurve/Torte, „Seit Kauf“ nicht in
Grün/Rot, Stand-Datum vorne. Ausschüttungen als waagrechte Kontoauszug-Zeilen, nie 12 senkrechte Balken oder 12er-Kacheln. Auswertung als Waagen-Balken, keine Torte.

## 12 Grundstil leicht und modern, kein Beige (SOLL.md Nachträge 22:55/23:00, Auftrag 23:05)
- Vorbild-Anmutung Cal AI: hell, luftig, viel Weißraum, moderne Grotesk, große leichte Zahlen, feine Linien/dezente Schatten, sanft gerundet, wenige Akzente.
- Verboten: Beige/Creme/Papier/Papyrus-Grund, Erdtöne, Buch-Serifen, Stempel/Etiketten/Retro, dunkle/dicke Bänder, klobige Knöpfe, Folien-Optik.
- Folge: Der bisherige Stil „Sparbuch“ (Leinengrau, Petrol, Stempelviolett, Papier-Grund) und alle Varianten liegen in entwuerfe/alt/. Neu: Claude 4 Grundstile +
  je Bildschirm 5 Varianten, Astra 3 Grundstile + je Bildschirm 2 Varianten (frage-design-boerse-entwurf-2), blinde Abstimmung bis 3 Runden mit Sperrkriterium
  „leicht & modern“ und „kein KI-/Claude-Look“, dann Platz 1 in Stil.swift und Views. Ideen Beleg/Buchungszeile/Zählwerk bleiben, aber leicht umgesetzt.

## Nachtrag 22.12.2026 (Funktions- und Design-Prüfung)
- Der Bestand wird immer aus allen Buchungen neu gerechnet (zeitlich sortiert); Buchungen sind änderbar, Löschen wirkt, doppelte Belege werden gemeldet.
- Fehlende TER, fehlendes Datum/Art und fremde Währung ohne Kurs werden gesagt statt überspielt. Quellensteuer steht getrennt.
- Depotauszüge (mehrere Wertpapiere) werden abgelehnt, nicht als Kauf gebucht. Teilen: PDF und Bilder über „Teilen → Belego“.
- Beispieldepot ist gekennzeichnet und verschwindet mit dem ersten eigenen Beleg. App-Sperre liegt als eigenes Fenster über allem.
- Offen: Prüfung an 20 echten, geschwärzten Belegen (Inhaber).
