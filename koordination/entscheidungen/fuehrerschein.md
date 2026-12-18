# Entscheidungen Führerschein-Theorie

- 2026-12-18 10:00 Wien · Frage: Übersetzungen gegenlesen (Aufgabe 21) · A Astra (Guthaben leer) · B Claude-Unteragent · gewählt B: 30 Befunde, 27 übernommen (u. a. Zeichen 286 in 6 Sprachen „Parkverbot“ statt „eingeschränktes Halten“, EN „Stays free“ statt „Free forever“ = ehrlicher, PL „punkty ujemne“ statt „punkty karne“ = Strafpunkte). Nicht übernommen: IT „cartelli“→„segnali“ überall (beides üblich), ES „simulacro“ (optional), PL-Mehrzahlformen über .stringsdict (Umbau von T(); nach TestFlight-Rückmeldung) · Annahme ja · umgesetzt in claude/fuehrerschein-leitbild 07d9eeeb.

- 2026-12-18 09:20 Wien · Konto-1-Chat übernimmt als `besitzer` (Auftrag 18.12.: durcharbeiten bis TestFlight, kein Wecker).
- 2026-12-18 09:20 Wien · Frage: Weiter warten auf den App-Eintrag bei Apple oder neu versuchen? · A neu hochladen (falls Niels ihn angelegt hat) · B nur notieren · gewählt A + B: TestFlight-Lauf erneut angestoßen, Eintrag in FUER_NIELS_AM_ENDE.md · Annahme ja · umgesetzt: testflight.yml auf claude/fuehrerschein-leitbild.
- 2026-12-18 09:30 Wien · Frage: Bezahlseite – Termin verschoben? · A nichts sagen · B Satz „gilt, bis du bestanden hast – auch wenn sich dein Termin verschiebt“ (Astra-Idee 6) · gewählt B (ehrliche Bezahlseite, häufige Sorge in Bewertungen) · Annahme ja · umgesetzt in claude/fuehrerschein-leitbild (paywall.sub, 8 Sprachen).
- 2026-12-18 09:30 Wien · Frage: Datenschutz-/Hilfeseite · A gemeinsame Kernseite · B eigene Seite docs/vorfahrt/ (App verweist schon darauf) · gewählt B; Name/Anschrift des Anbieters als Platzhalter (Niels) · Annahme ja.
- 2026-12-18 09:30 Wien · Begründung je Bildschirm mit Alternativen: Apps/Vorfahrt/BEGRUENDUNG.md. Frage-Bildschirm bleibt größte Unsicherheit (V2 168 / Astra-a 170 / V4 170) → nach TestFlight-Rückmeldung ggf. umschaltbar machen.

- 14.12.2026 19:00 Inhaber: App wird gebaut wie alle anderen (Auftrag „die letzten 23 Apps“).
- 14.12.2026 19:00 Steuerung: Amtlicher Fragenkatalog ist lizenzpflichtig (Geld/Vertrag) → Frage; bis dahin Aufbau mit Beispielfragen.
- 14.12.2026 ~19:40 Chat (Annahme): Branchenführer DACH = theorie24 „Führerschein 2026“ (GOLD 4,8 ★/3.208, BASIC 3.719 Bewertungen, App Store DE); Vergleich Zutobi (4,7 ★/~220 T, US). Grund: meistbewertete frei verkaufte Theorie-App in DE; USA kein Zielmarkt.
- 14.12.2026 ~19:40 Chat (Annahme): Arbeitsname „Vorfahrt“, Ordner Apps/Vorfahrt, Zweig claude/fuehrerschein-leitbild.
- 14.12.2026 ~19:40 Chat (Annahme): Fassung 1 nur Klasse B, Deutschland zuerst (Österreich-Katalog im 2. Schritt), selbst geschriebene Übungsfragen nach StVO/FeV, nie als „amtlich“ bezeichnet, bis Lizenz (arge tp 21) geklärt ist.
- 14.12.2026 ~19:40 Chat (Annahme): Preis Einmalkauf „Bis zur Prüfung“ 9,99 € (wie theorie24 GOLD, kein Wochen-Abo wie Zutobi); gratis: Tagesetappe 15 Fragen/Tag, 1 Übungsprüfung/Tag, Schilder-Übersicht, 3 Schild-Fotos.
- 14.12.2026 ~19:40 Chat (Annahme): Eigener Nutzen (Apple 4.3): Tagesetappe aus Prüfungstermin, Lernkasten als Strecke, Schild-Kamera (Foto verlässt das Gerät nur auf Knopfdruck, Kernfunktion, Datenblatt), ehrliche Prüfungsreife als Spanne statt Ampel.
- 14.12.2026 ~19:40 Chat (Annahme): Prüfungsregeln Klasse B: 30 Fragen (20 Grundstoff/10 Zusatzstoff), ≤ 10 Fehlerpunkte, nicht bestanden bei zwei falschen 5-Punkte-Fragen (FeV Anlage 7, vor Bau gegenprüfen).
- 14.12.2026 ~21:30 Chat (Annahme): Fragen in Fassung 1 auf Deutsch und Englisch; andere App-Sprachen zeigen die deutschen Fragen (Prüfungssprache), Übersetzung der Fragen im 2. Schritt.
- 14.12.2026 ~21:30 Chat: Frage-Bildschirm Platz 1 = V3 (V2 fiel bei der blinden Kopie-Gegenprobe durch, SOLL.md 17:15 Nr. 2).
- 14.12.2026 ~23:15 Chat (Annahme): Name „Etavo“ + Symbol „Etappen-E“ – Astra Runde 1 und Claude-Blindbewertung nennen unabhängig dasselbe Paar (17/20); Astra Runde 2 bestätigt nur noch. Store-Titel „Etavo: Führerschein Theorie“. Hürde: Markenrecherche Kl. 9/41.
- 14.12.2026 ~23:50 Chat (Teil 3): Etavo + Etappen-E eingebaut (Feinschliff: 2 Lücken, breitere Senkrechte; App-Icon hell = gelber Grund, dunkel, getönt). Ordner/Zweig bleiben „Vorfahrt“.
- 14.12.2026 ~23:50 Chat (Annahme, Auftrag 22:55/23:00/23:05): Dunkler Stil „Leitlinie“ fällt durch „leicht und modern“ → v1-Entwürfe nach entwuerfe/alt/, neue helle Grundstile (Claude 3: Etappe/Grüne Welle/Morgenfahrt; Astra 3: frage-prio-design-fuehrerschein-entwurf-2), Platz 1 wird eingebaut. Signalgelb nur als Akzent (als Fläche im Stilregister vergeben).
- 15.12.2026 ~00:45 Chat (Annahme, vorab freigegeben 18:15): Platz 1 Fassung 2 = Stil „Etappe“ (Weiß, Tinte, Leuchtstift-Gelb, Nata Sans) + je Bildschirm V2; eingebaut. Astra-Abstimmung folgt (bis 3 Runden), Wechsel bleibt möglich.
- 15.12.2026 ~00:45 Chat: Übungsfragen in Sie-Form wie die amtliche Prüfung, App-Texte in du-Form.
- 15.12.2026 ~03:15 Chat: Astra Runde 2 nennt Zebro + S2 (Etavo + S4 Platz 4 der Paare, 30/40). Claude-Blind: Etavo + S4. Zebro hat hohes Verwechslungsrisiko („ZeBro: Visual Learning“, Bildung), S2 wirkt wie US-Warnschild → Etavo bleibt vorläufig; Runde 3 (Erwiderung) frage-name-fuehrerschein-3. Bei Patt nach Runde 3 gilt Etavo (Annahme: Freiheit des Namens wiegt schwerer).
- 15.12.2026 ~03:15 Chat: TestFlight scheitert am fehlenden App-Eintrag (Error Downloading App Information) → Aufgabe an Inhaber (fragen/fuehrerschein-appstore-eintrag.json).

- 2026-12-15 ~04:10 Wien (Teil 4): **Name endgültig Etavo + Symbol Etappen-E** (Astra Runde 3 stimmt zu; nur Markenprüfung offen = Hürde).
  **Design v2:** Astra-Blindbewertung + Claude-Blindbewertung, Runde 2 = Summe beider: Heute → V4, Themen → Astra-a „Lernstrecke“, Kamera → Astra-a „Schild verstanden“;
  Frage, Ergebnis, Ich bleiben V2 (Frage: kein klarer Sieger, ≤ 2 Punkte). Grundstil Etappe bleibt (kein Violett). Store-Texte Fassung 2 nach Astra übernommen.

- 18.12.2026 ~15:00 Wien: **Store-Fotos geprüft.** Befund: Kern-Bezahlseite „ruhig“ zeigt bei Einmalkauf den Abo-Satz „Kündigen … während der Gratis-Tage“ (irreführend) → App ersetzt ihn über `AppConfig(texts:)` durch „Kein Abo, also nichts zu kündigen. Du zahlst einmal über Apple.“ (8 Sprachen, Kern unverändert).
  Alternativen: andere Kern-Variante `.comparison` (ändert Aufbau-Zuteilung, verworfen) · Kern ändern (verboten für App-Chats, als Meldung an Steuerung).
  Beispielpreis 19,99 € auf dem Bezahlseiten-Foto ist fest im Kern → Foto nicht für den Store; echter Preis kommt von Apple (9,99 €).
