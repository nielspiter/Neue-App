# Übergabe: Trainings-Tagebuch (App-Ordner Haltungscheck)

## Aktueller Stand (Konto 2, Chat „1 App-Programmierung › Trainings-Tagebuch“, Sitzung session_017o49zAdo9xXS5TzYwEozpc)
- 14.12. 00:51 UTC: ÜBERNOMMEN von Konto 1 gemeldet (cznay1, koordination/meldungen/an-steuerung.md). Sammelzweig hebc7k eingemischt.
- Freigabeliste `.claude/settings.json` vom Sammelzweig zu übernehmen wurde in dieser Sitzung von der Sicherheitsprüfung abgelehnt → nicht übernommen (INFO an Steuerung).
- Fertig: `leitbild-recherche.md` (Belege), `LEITBILD.md` (Leitbild Hevy, Abgleich Strong; Abschnitt 3 = Soll: Menü Verlauf · Training · Ich,
  Technik-Prüfung als Reiter „Technik“ der Übungs-Seite, Bezahlseite erst nach dem ersten Training, Verlauf immer gratis).
- Fertig: Entwurfsseite https://claude.ai/artifact/CbAohDaUwkWM67G826LVea (privat), Quelle `entwuerfe/` (README mit Platz 1–4).
  Platz 1: Start-A1, Training-B1, Leiste-A1, Uebung-B1, Statistik-B1, Ich-B1, Gesamtbild-A2. Wahl des Inhabers steht aus.
- FRAGEN an die Steuerung (14.12. 01:25 UTC): Name (Empfehlung „Satzbuch“), Preis (Empfehlung 24,99 €/Jahr, 3,99 €/Monat). Bis zur Antwort: Arbeitsname, Preise aus APP.md.
- Video-Ergebnisse unter `docs/leitbild/videos/Haltungscheck/` (cznay1): noch keine (nur suche.md).

- 14.12. 01:04 UTC: Bau geht weiter in „Teil 2“ (session_017o49zBpwuTe2Ru4Rvs7JdW); Teil 1 ruht.
- 14.12. 01:20 UTC (Teil 2): Meldung „Teil 2 übernimmt“ gesendet. Schritt 1 erledigt: `SOLL.md` neu (Tagebuch zuerst, alter Inhalt als Anhang „Baustein Technik“). Antworten zu Name/Preis/Plätzen: noch keine (geprüft in an-zweiten-zugang.md).

## Nächste Schritte (Bau mit Platz 1, offline, ohne CI-Lauf)
1. ~~`SOLL.md` nachziehen~~ erledigt 14.12.
2. Datenmodell: Training, Übung (Bibliothek ca. 60 Grundübungen, eigene Übungen), Satz (kg, Wdh., Art, erledigt), Routine, Ordner; SwiftData, nur lokal.
3. Reiter: Verlauf (Start-A1), Training (Leiste-A1 + laufendes Training Training-B1 mit Pausen-Uhr, Vorwert, Steigern-Hinweis), Ich (Ich-B1, Statistik-B1).
4. Übungs-Seite mit Reitern Übersicht · Verlauf · Technik · Rekorde; Technik = bisheriger Haltungscheck-Ablauf (Uebung-B1).
5. Texte DE+EN über `T()`, `scripts/check_strings.py` lokal; Kern nicht ändern; Prüflauf erst mit Ja des Inhabers.

---
(Ältere Übergabe von Konto 1:)

Stand 14.12.2026 ~00:50 UTC · von Chat „Trainings-Tagebuch · Leitbild“ (Konto 1) · Zweig `claude/training-leitbild`
(abgezweigt von `claude/project-thread-hebc7k`). Grund: `koordination/SOLL.md` Nachtrag 14.12. ca. 01:50 Wien (Konto 2 baut).

## Auftrag (aus der Steuerung, 13.12.)
App „Trainings-Tagebuch ohne Trainer“, Rang 5 der Rangliste ohne Kapital (Eintrag `kraft` in
`koordination/projektordner/branchenreport/rangliste-ohne-kapital.json` auf cznay1: Markt „Krafttraining & Fitnesspläne“,
DE-Apps MCI, Hevy, Pushing Limits Club; US-Führer LADDER; Abdeckung 0,3; ohne Videos/Trainer). Die bestehende App
**Haltungscheck wird ein Baustein darin** (Technik-Prüfung per Foto/Video). Verfahren: `docs/LEITBILD_VERFAHREN.md` (cznay1).
Kern nicht ändern; gebaut wird erst nach der Wahl des Inhabers (Vorbild Fangbuch: vorläufig mit Platz 1 bauen ist üblich geworden).

## Entscheidungen dieses Chats
- **Ordner bleibt `Apps/Haltungscheck`** (Bundle `com.nielspiter.haltungscheck`, Aufbau-Zeile „Haltungscheck“ in
  `docs/VARIANTEN.md`: Menü classic, segments, tiles, links, planThenMain, spotlight, rings, corners, timeline, elevated,
  capsule/solid, grouped, default/bold; Farben Fuchsia `#C026D3`, Violett `#6D28D9`). Eigener neuer Name: noch offen.
- Leitbild vermutlich **Hevy** (DE-Liste und Videos), Abgleich **Strong**; noch nicht belegt (siehe unten).
- Soziale Funktionen des Leitbilds (Strom, Folgen) nicht übernehmen: Daten bleiben auf dem iPhone.

## Erledigt
1. Videosuche (Werkzeug „Video lesen“, Eingabe `suche`): `docs/leitbild/videos/Haltungscheck/suche.md` (cznay1), 48 Treffer.
2. Video-Auftrag mit 6 Links: `docs/leitbild/videos/auftraege.md` (cznay1), Block „2026-12-14 | Trainings-Tagebuch“.
   Der Video-Chat wurde **nicht** benachrichtigt (send_message abgelehnt); bitte über die Steuerung anstoßen oder Datei lesen lassen.
3. Untertitel: YouTube sperrt GitHub-Rechner („Sign in to confirm you’re not a bot“, auch im Lauf 49181918635 eines anderen
   Chats) → Weg „kostenlose Abschrift“ geht derzeit nicht.
4. Recherche Branchenführer (Hevy, Strong, Fitbod, JEFIT, LADDER): falls fertig, Ergebnis in `Apps/Haltungscheck/leitbild-recherche.md`.

## Offen (Reihenfolge)
1. `Apps/Haltungscheck/LEITBILD.md` schreiben (Vorlage: `Apps/Fangbuch/LEITBILD.md` auf `claude/fangbuch-leitbild`):
   Branchenführer mit Zahlen und Quellen, Menüleiste, Startseite, Kernablauf „Training starten → Übung → Satz → Pause →
   Beenden → Zusammenfassung“ mit Tipps, Routinen, Übungsseite, Verlauf, Statistik, Profil, Bezahlseite.
2. Soll (Abschnitt 3 im LEITBILD + `SOLL.md` nachziehen): Funktionen und Menü des Leitbilds, eigenes Aussehen und Name;
   Haltungscheck-Prüfung als Baustein (z. B. auf der Übungsseite „Technik prüfen“).
3. Entwurfsseite Platz 1–4 je Bildschirm (Start, Training eintragen, Menüleiste, Verlauf, Fortschritt, Profil, Gesamtbild),
   Satz A + unabhängiger Satz B; selbst als Artifact veröffentlichen, sonst Dateien unter `Apps/Haltungscheck/entwuerfe/`.
4. Meldung in `koordination/meldungen/an-steuerung.md` (cznay1); nicht per send_message.
