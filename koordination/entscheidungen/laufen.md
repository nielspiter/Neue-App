# Entscheidungen Laufen & Rad

Format: Zeit · Frage · Alternativen · gewählt + Begründung · Annahme · umgesetzt in. Neueste oben. Alle „von Claude entschieden (Empfehlung)“ – Niels kann jederzeit anders wählen.

- 2026-12-19 10:40 Wien · **Sperrbildschirm-Anzeige** · A Zeit+Strecke / B Zeit+Strecke+Abstand zum Bestzeit-Ich / C keine · **B, ab Werk an, im Profil abschaltbar**: Abstand ist Lapios Markenzeichen, Handy steckt beim Laufen gesperrt in der Tasche; Abstand nur mit Plus wie in der App · umgesetzt `Apps/Hausrunde/Widget/LapioWidget.swift`, `Sources/LiveRun.swift` (Zugang 2, Teil 4)
- 2026-12-19 10:40 Wien · **Apple Health** · A aus, im Profil einschalten / B ab Werk an · **A**: Freigabe-Blatt von iOS würde den ersten Start stören; schreibt Einheiten mit Spur, übernimmt Läufe der Apple Watch mit Spur (bilden auch Hausrunden) · umgesetzt `Sources/HealthLink.swift`
- 2026-12-19 10:40 Wien · **iCloud-Abgleich** · A jetzt bauen / B erst mit Niels' Ja · **B**: Projektregel „Nutzerdaten nur lokal“ (wie GainPlate GP-0169, Pflanzen); Bauplan in `Apps/Hausrunde/UEBERGABE.md` Teil 4 · Zeile in FUER_NIELS_AM_ENDE.md
- 2026-12-18 10:30 Wien · **Name** · A Lapio / B Laprio / C Orbilo (`Apps/Hausrunde/marke/namen-claude.md`) · **A Lapio**: kurz, in 8 Sprachen gleich, sagt „Runde“; Websuche 18.12. ohne App gleichen Namens · Annahme ja (Markenprüfung bei Niels) · claude/laufen-leitbild 62b48843
- 2026-12-18 10:30 Wien · **Grundstil** · A Morgenlauf (Blau) / B Reflex (Weiß-Schwarz, Reflexgelb nur Bestzeit-Ich) / C Tartan (Bahnrot) (`entwuerfe/v2/tafel-A/B/C.jpg`) · **B Reflex**: Claude-Blindprüfung 79/72/55; A zu nah an Kilovia-Kobalt, C Rot kollidiert mit „langsamer“; Astra ausgefallen → ohne Astra (Inhaber 17.12.) · Annahme ja · 2ba1be8a
- 2026-12-18 10:30 Wien · **Karte in der Auswertung** · A Apple-Karte (MapKit) / B eigener Streckenumriss ohne Kartendienst / C keine Strecke · **B**: hält das Datenblatt „Keine Daten erfasst“ und das Versprechen „nichts verlässt das Handy“; A bleibt als Alternative (BEGRUENDUNG.md 4) · Annahme ja · 62b48843
- 2026-12-18 10:30 Wien · **Teilen** · A Bild mit Karte / B Bild ohne Karte mit 200-m-Schutzzone / C nur GPX · **B** (+ GPX bleibt): Strava-Klage „Wohnadresse erkennbar“; 500 m als Untervariante (eine Zahl im Code) · Annahme ja · 62b48843
- 2026-12-18 10:30 Wien · **Apple Health, Sperrbildschirm-Anzeige** · jetzt / nach erster Testversion · **nach TestFlight**: brauchen App-ID-Fähigkeit bzw. eigene Erweiterung, ohne Mac riskant; Kernnutzen braucht sie nicht · Annahme ja · –
- 2026-12-18 10:30 Wien · **Preis** · A Abo 3,99/24,99 € / B Einmalkauf 19,99 € / C Jahresabo 19,99 € · **A** (Annahme seit 14.12.), deutlich unter Strava (79,99 $/Jahr) · Geld entscheidet Niels (FUER_NIELS_AM_ENDE) · Recipe.swift

- 14.12.2026 19:00 Inhaber: App wird gebaut wie alle anderen (Auftrag „die letzten 23 Apps“).
- 14.12.2026 20:05 Annahme (Chat Laufen & Rad, Konto 2): Leitbild = Strava (Umsatz 415–490 Mio. $ 2025, US-Führer, DE Top-3). Quelle Apps/Hausrunde/LEITBILD.md.
- 14.12.2026 20:05 Annahme: Arbeitsname „Hausrunde“, Ordner Apps/Hausrunde, Zweig claude/laufen-leitbild.
- 14.12.2026 20:05 Annahme: Nische gegen Apple 4.3 = privates Tagebuch ohne Konto/Feed, Hausrunden automatisch erkannt, Vergleich nur mit sich selbst; nichts verlässt das Handy.
- 14.12.2026 20:05 Annahme: Preis Kern gratis, Plus 3,99 €/Monat bzw. 24,99 €/Jahr, 7 Tage gratis; Daten bleiben ohne Abo.
- 14.12.2026 20:05 Annahme: Menüleiste Heute · Runden · [Start] · Verlauf · Ich; GPS-Aufzeichnung wird in der App gebaut (Kern unverändert).
