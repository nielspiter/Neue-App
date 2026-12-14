# Übergabe Pendelplan (Getrennte Eltern, Projekt-id eltern)

Stand 14.12.2026 ca. 17:40 Wien · Konto 1 (sparsam, Hauptarbeit bis 16.12. 9:00 bei Konto 2) · Zweig `claude/eltern-leitbild` (von hebc7k)

## Erledigt
- Leitbild OurFamilyWizard + Abgleich TalkingParents, 2houses, deutsche Apps – `LEITBILD.md` (Aufgaben 1–4, 7, 8; Store-Seiten nur über Suchauszüge, apps.apple.com gesperrt).
- Soll-Konzept – `SOLL.md` (Aufgabe 9), Steckbrief + Aufbau-Vorschlag – `APP.md` (Aufgabe 10 vorläufig). Name „Pendelplan“ = Arbeitsname (A2).
- Video-Auftrag in docs/leitbild/videos/auftraege.md (cznay1), Hürden H1–H6 in koordination/HUERDEN.md.

## Stand Konto 2 (14.12.2026 ca. 21:20 Wien, Chat „1 App-Programmierung › Getrennte Eltern“, Konto 2 übernimmt die Hauptarbeit)
- Name: Claude-Vorschläge geprüft (`marke/NAMENSPRUEFUNG.md`): Platz 1 „Tando“, 2 „Bicasa“, 3 „Ambilo“ – vorläufig; Astra-Auftrag `frage-name-eltern-1` in anfrage.txt (cznay1), Ergebnis abwarten/abholen → Abstimmung.
- Entwürfe: `entwuerfe/SPEC.md`, `entwuerfe/stile.json` (5 Claude-Grundstile, Empfehlung „Zeitkarte“), `entwuerfe/render.js` (HTML → PNG). 8 Bildschirme × 5 Varianten in Arbeit (`entwuerfe/html/`).
- Proxy-Rezept `proxy/src/recipes/pendelplan.ts` + Test (94/94 grün).
- Recherche-Nachholung in `recherche/` (Bewertungen, Quellen, Funktionsliste) in Arbeit; Video-Auftrag Variante C (45+15+15) in docs/leitbild/videos/auftraege.md.
- App-Gerüst (XcodeGen, Logik, 8 Sprachen) in Arbeit.
- Danach: Astra-Entwurfsauftrag (design-eltern-entwurf-auftrag.md mit Marktführer-Bildern m-1..8), Bewertung A–F, Abstimmung, Platz 1 einbauen, Prüflauf.

## Nächste Schritte (wer zuerst kommt, Konto 2 bevorzugt)
1. Entwürfe: STILREGISTER lesen; 5 eigene Grundstile (kein Pastell-Familien-Klischee); Bildschirme: Heute (Pendel-Leiste), Plan-Assistent,
   Ausgaben + Saldo, Foto→Termin/Ausgabe, Kinder-Infos, Bericht/Export, Ich/Sprache, Bezahlseite; je Bildschirm OFW-Nachzeichnung + 4 eigene;
   Astra-Varianten + Abstimmung; Platz 1 bauen.
2. Proxy-Rezept `pendelplan.ts` (Dokument → Termine[] / Ausgabe{Betrag, Datum, Kategorie, Händler}) + Test.
3. Plan-Rechner (6 Modelle) + Ferien je Bundesland 2027 als Daten im App-Ordner, Tests.
4. Bau (XcodeGen, Recipe, L10n 8 Sprachen), Prüflauf, TestFlight.

## Meilensteine (Schätzung)
| Meilenstein | Datum | Schätzung |
| --- | --- | --- |
| Leitbild + Soll | 14.12.2026 | nein (erledigt) |
| Entwürfe + Astra-Abstimmung, Platz 1 | 18.12.2026 | ja |
| Plan-Rechner + Proxy-Rezept geprüft | 19.12.2026 | ja |
| Erste Testversion (TestFlight) | 23.12.2026 | ja |
| Einreichen bei Apple (nach Hürden und Ja) | 20.01.2027 | ja |
| Veröffentlichung im App Store | 30.01.2027 | ja |
