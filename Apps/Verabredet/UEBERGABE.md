# Übergabe Verabredet (Partnersuche, Projekt-id partnersuche)

Stand 14.12.2026 ca. 19:30 Wien · Konto 2 · Chat „1 App-Programmierung › Partnersuche“ · Zweig `claude/partnersuche-leitbild`

## Erledigt
- Leitbild Tinder (US-Führer), Abgleich Hinge – `LEITBILD.md` (Aufgaben 1, 3, 4, 7, 8; 2 nur über Suchauszüge, App Store gesperrt).
- Soll-Konzept mit eigener Nische gegen Apple 4.3(b) – `SOLL.md` (Aufgabe 9). Name „Verabredet“ ist Arbeitsname (Annahme A1).
- Video-Auftrag gestellt (Aufgabe 5).

- Entwürfe Runde 1 (ceacbae1): Platz 1 = Variante 2 überall, Grundstil „Programmheft“; Astra-Entwurf angefragt (frage-design-verabredet-entwurf-1).
- Namen Runde 1 (marke/namen-claude.md, Favorit Venio), Astra-Namensauftrag (frage-name-verabredet-1). App-Bau erste Fassung läuft.

## Nächste Schritte (in dieser Reihenfolge)
0. Astra-Ergebnisse holen: docs/qualitaet/gegenlesen/frage-design-verabredet-entwurf-1.md und frage-name-verabredet-1.md (cznay1). Läufe nur per
   gh api …/gegenlesen.yml/dispatches, wenn keiner läuft und Zeilen offen sind. Dann: blinde gemeinsame Namenswahl → Logo (≥ 3 Symbole je Seite) →
   Grundstil-Abgleich → Astra-Entwürfe rendern (entwuerfe/astra/), Abstimmung Runde 2.
1. Aufbau-Variante festlegen (docs/VARIANTEN.md) – Aufgabe 10.
2. Entwürfe: 5 eigene Grundstile (Stilregister lesen/eintragen), je Bildschirm Marktführer-Nachzeichnung + 4 eigene; Astra-Entwürfe (≥ 2 je Bildschirm,
   ≥ 1 Grundstil) über qa/gegenlesen.py; Abstimmung bis 3 Runden; Platz 1 sofort bauen. Bildschirme: Wochenblatt (Start), Plan ansehen/Bewerben,
   Vorschlagen, Treffen/Chat, Echtheits-Prüfung, Profil, Bezahlseite.
3. Bau: App-Ordner nach Paketlotse-Muster (XcodeGen, Recipe, L10n mit Sprachauswahl, 8 Sprachen), Beispiel-Dienst auf dem Gerät (A3), Proxy-Rezept
   `proxy/src/recipes/verabredet.ts` (Echtheits-Prüfung, Foto-Rat).
4. Prüflauf, TestFlight.

## Meilensteine (Schätzung)
| Meilenstein | Datum | Schätzung |
| --- | --- | --- |
| Leitbild + Soll | 14.12.2026 | nein (erledigt) |
| Entwürfe + Abstimmung mit Astra, Platz 1 | 16.12.2026 | ja |
| Erste Testversion (TestFlight, Beispiel-Dienst) | 20.12.2026 | ja |
| Server + Moderation (nach Ja des Inhabers, H2) | 15.01.2027 | ja |
| Einreichen bei Apple (nach Hürden H1–H5 und Ja) | 31.01.2027 | ja |
| Veröffentlichung im App Store | 15.02.2027 | ja |
