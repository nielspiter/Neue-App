# Übergabe an „0 Projektsteuerung“: Videos der Marktführer (Stand 14.12.2026 ~18:45 UTC)

Auftrag Inhaber (wörtlich gekürzt): „an Projektsteuerung übergeben … damit die selbsttätig alle Aufgaben machen. Ich habe keine Lust, weiter zu sitzen und zu organisieren.“

## Was läuft (selbsttätig)
- **Zugang:** Gemini über Google Cloud / Vertex AI („Agent Platform API“), abgerechnet über „My Billing Account“ (Cloud-Guthaben ~190–240 €).
  Schlüssel = Netzwerk-Secret `aiplatform.googleapis.com`, Kopfzeile `x-goog-api-key`, Dienstkonto ais-gemini-key-35630b604cae4ff@955197226310 mit Rolle „Agent Platform User“.
  AI-Studio-Vorauszahlung ist leer – **nie nachkaufen**. Getestet: Text + YouTube-Video ok.
- **Auswertung:** `docs/leitbild/videos/werkzeug/lauf.py` (wählt selbst: erst Vertex, dann AI Studio; bricht sofort ab, wenn keins geht). Stufe 1 ZIEL=45 läuft (10 parallel, Bremse 250 $ nach vorsichtiger Schätzung).
  Stand: 765 Auswertungen. Gesperrte Videos (403) sind fast alle schon früher gesperrt – normal.
- **Selbstlauf stündlich (:11):** Scheduled Task trig_01MNwT8SwsbwUwdWWDEFcAvV in Sitzung „Hilfsmittel: Videos (Teil 3)“: Lauf am Leben halten (45, dann 75), Links suchen,
  ZUSAMMENFASSUNG.md + BILDSCHIRME.md je App, Projektseite (videos.json, recherche.json), Commit. Schaltet sich bei FERTIG selbst ab.

## Festlegungen des Inhabers (bindend)
- Qualität vor Preis: volles „Nachdenken“ von Gemini (Test: sparsam −21–25 % Inhalt). Nicht senken.
- Ziel je App 45 + 15 + 15 = 75 Videos; dazu Apotheke, Friseur, Baukasten-Kern (Elektro pausiert).
- Kein Studenten-/Gratis-Weg (Ersparnis klein, kostet Inhaber-Zeit).
- Über 250 $ (Bremse) nur mit Ja des Inhabers. Er will nur bei Geld/Zugang gefragt werden, auf Deutsch, einfach, mit Klick-Anleitung.

## Was die Steuerung tun soll
1. Den Selbstlauf beobachten (Projektseite videos.json, kosten.csv, VERLAUF.md). Hängt er > 3 Std. ohne neue video-*.md: Sitzung „Videos (Teil 3)“ prüfen oder Nachfolger starten (UEBERGABE.md oben lesen).
2. In 1–2 Tagen: echte Cloud-Kosten je Video mit AI Studio vergleichen (dort 28,40 € für ~640 Videos ≈ 4–5 ct). Nur wenn Cloud deutlich teurer: Inhaber fragen.
3. App-Chats informieren, sobald ihre App 45 bzw. 75 Videos + BILDSCHIRME.md hat (Nachbesserungspflicht laut Dauerregel LEITBILD_VERFAHREN.md).
4. Offene Linksuche (Liste „NOCH OFFEN“ in UEBERGABE.md) erledigt der Selbstlauf; Apotheke/Friseur: Ergebnisse an Repo apotheken-gehirn (AP-0287, BK-0008) melden.
5. Sicherheit: Schlüssel war teilweise auf einem Chat-Foto lesbar – in einigen Tagen Tausch anbieten (Klick-Anleitung in fragen/videos-google-zugang.json als Vorlage).
