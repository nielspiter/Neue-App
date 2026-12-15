# Monatsrest – Abstimmung Claude + Astra (Entwürfe v2 „leicht und modern“)

Verfahren: SOLL.md 17:45/18:35/23:05 – Claude und Astra bewerten blind, bis zu 3 Runden, Platz 1 wird ohne Rückfrage gebaut.
Gewichte Claude A25 B20 C15 D10 E20 F10; Astra 5A+4B+3C+2D+4E+2F (beide höchstens 100). Gemeinsamer Wert = Mittel beider Summen.

## Runde 1 (15.12.2026 ca. 03:30 Wien)

Quellen: Claude `bewertung.md` (Entwurfs-Agent), Astra blind `docs/qualitaet/gegenlesen/frage-prio-design-monatsrest-v2-1.md` (cznay1, 0,63 $),
Schlüssel `astra-schluessel-v2.md`. Variante 1 (Marktführer) nicht bewertet.

| Bildschirm | Claude Platz 1 (Summe) | Astra Platz 1 (Summe) | Astra zu Claude-Platz-1 | Claude zu Astra-Platz-1 | Gemeinsam vorn |
|---|---|---|---|---|---|
| Monat | V2 (92) | V2 (89) | – | – | **V2** (90,5) – Einigkeit |
| Tippen | V2 (92) | V2 (88) | – | – | **V2** (90) – Einigkeit |
| Bon | V2 (92) | V4 „Foto mit Nummern“ (88) | 68 | 77 | **V4** (82,5) vor V2 (80) |
| Buchungen | V2 (89) | V2 (82) | – | – | **V2** (85,5) – Einigkeit |
| Töpfe | V2 Gläser (92) | V3 feine Balken (81) | 68 | 87 | **V3** (84) vor V2 (80) |
| Fix | V2 (92) | V2 (83) | – | – | **V2** (87,5) – Einigkeit |
| Profil | V2 Satz (92) | V5 aufklappbar (84) | 68 | 78 | V5 (81) ≈ V2 (80) – offen |
| Grundstil | Frühlicht | Kobaltluft (89) = Frühlicht (89), Gleichstand | – | Kobaltluft Rang 4 | **Frühlicht** (Astra Gleichstand, Claude Rang 1) |

Astras Hauptgründe gegen unsere Abweichler: Bon V2 – Buchungszustand und „nur lokal“-Aussage widersprüchlich, Häkchen/Streifen fehleranfällig;
Töpfe V2 – fünf Gläser nebeneinander mit gekürzten Namen nicht in 8 Sprachen und großer Schrift tragfähig (F 1); Profil V2 – antippbare Wörter im Satz
schlecht übersetzbar und schlecht bedienbar (F 2). Diese Gründe sind sachlich (Baubarkeit, Ehrlichkeit) und werden übernommen.

**Zwischenstand nach Runde 1 (wird gebaut):** Monat V2, Tippen V2, **Bon V4**, Buchungen V2, **Töpfe V3** (Glas aus V2 als Detailansicht eines Topfes),
Fix V2, Profil vorerst V2 (Runde 2 entscheidet), Grundstil Frühlicht (Astra-Hinweise: Ziffern etwas kräftiger, Nebentexte dunkler, schwarzer Knopf leichter).

Pflicht-Änderungen aus Astras Kritik (unabhängig vom Platz):
1. Ehrlicher Datenschutz-Satz überall: „Deine Buchungen werden auf diesem iPhone gespeichert. Zur Bon-Erkennung wird das Foto an unseren Erkennungsdienst übertragen.“ (keine pauschale „bleibt auf dem Gerät“-Aussage).
2. Töpfe: Balken zeigt den verfügbaren Rest, Betrag mit „noch … von …“, Heute-Strich als erwarteter Rest; eigene Zustände für 0 € und überzogen.
3. Bon: Überschrift „Bon prüfen“, Hinweis „Von der KI erkannt. Bitte vor dem Buchen prüfen.“, Datum als Feld, Knopf „13,80 € buchen“, Vorschau „danach … pro Tag“.
4. Tippen: nach dem Buchen „… gebucht · Rückgängig“.
5. Fix: „berücksichtigt / fällig / bezahlt“ unterscheiden; als bezahlt markierte Fixkosten nie doppelt vom Monatsrest abziehen.
6. Monat: negativer Monatsrest als „Es fehlen … €“ statt negativem Tagesbetrag; Fixkosten bei großer Schrift untereinander.
7. Buchungen: Monatssumme beschriften („Dezember · Ausgaben …“).

## Runde 2 (abgeschlossen 15.12.2026 ca. 04:50 Wien)

Alle Varianten gleichberechtigt und blind: je Bildschirm unsere V2–V5 + Astras eigene a/b (Stil Tagspur), Grundstile: unsere 4 + Astras 3
(Tagspur, Höhenluft, Freizeile). Paket `astra-eingabe-v3/`, Schlüssel `astra-schluessel-v3.md`. Claude-Blindbewerter → `pruefer_runde2.json`;
Astra → `docs/qualitaet/gegenlesen/frage-prio-design-monatsrest-v3-1.md`.

### Runde 2 – Claude-Blindbewerter (15.12.2026 ca. 04:15 Wien, `pruefer_runde2.json`/`.md`, aufgelöst über `astra-schluessel-v3.md`)

| Bildschirm | Summen absteigend (V = Claude-Variante, Ziffer-Buchstabe = Astra) |
|---|---|
| Monat | V4 85 · Astra 1-a 85 · V2 84 · V5 79 · 1-b 73 · V3 72 |
| Tippen | V3 88 · V2 88 · 2-b 82 · 2-a 80 · V5 76 · V4 74 |
| Bon | V5 84 · V2 84 · 3-a 81 · V4 80 · 3-b 79 · V3 77 |
| Buchungen | V2 88 · 4-a 87 · 4-b 83 · V5 79 · V4 76 · V3 76 |
| Töpfe | **V3 91** · V4 80 · 5-a 79 · V2 76 · 5-b 66 · V5 58 |
| Fix | **V2 88** · V5 79 · 6-b 79 · 6-a 78 · V4 75 · V3 74 |
| Profil | **Astra 7-a 85** · V2 81 · V3 80 · V5 79 · V4 73 · 7-b 71 |
| Grundstil | **Tagspur (Astra, Violett) Platz 1**, Freizeile 2; Frühlicht: Verstoß „schwarzer Knopf als dunkles Grundmotiv“; Glashaus/Höhenluft: Grün |

Befund: Töpfe V3 und Fix V2 jetzt von allen drei Bewertungen bestätigt. Monat, Tippen, Bon, Buchungen: knappe Abstände (≤ 1–4 Punkte).
Grundstil kippt in Richtung Astra-Tagspur bzw. „Frühlicht ohne schwarzen Knopf“. Entscheidung nach Astras Runde-2-Antwort
(`frage-prio-design-monatsrest-v3-1`); bis dahin wird nichts umgebaut außer Töpfe V3 (einstimmig).
Rechenfehler in Entwürfen (für den Bau beachten): Fix V2 „bezahlt 879,19 €“ ≠ Posten 872,99 € (Haftpflicht fehlt); Buchungen V4 Topf-Summe.

### Runde 2 – Astra blind (`frage-prio-design-monatsrest-v3-1.md`, cznay1), aufgelöst

| Bildschirm | Astra Platz 1 | Claude-blind dazu | Astra zu Claude-Bester | Gemeinsam (Mittel) |
|---|---|---|---|---|
| Monat | Astra 1-a 95 | 85 | V2 74 | **1-a 90** vor V2 79 |
| Tippen | Astra 2-a 94 | 80 | V2 85 (Claude 88) | **2-a 87** ≈ V2 86,5 |
| Bon | Astra 3-a 94 | 81 | V2 58 / V5 64 | **3-a 87,5** vor V5 74 |
| Buchungen | Astra 4-a 94 | 87 | V2 74 (Claude 88) | **4-a 90,5** vor V2 81 |
| Töpfe | nicht entscheidbar (nur 1 von 6 Bildern übermittelt; V3 69 wegen Balken = Verbrauch) | V3 91 | – | **V3** bleibt (Runde 1 Astra Platz 1, Claude 87/91; Balken bereits auf „Rest“ umgebaut) |
| Fix | Astra 6-b 94 | 79 | V2 73 (Claude 88) | **6-b 86,5** vor V2 80,5 |
| Profil | Astra 7-a 96 | 85 | – | **7-a 90,5** |
| Grundstil | **Tagspur (stil-C)** | Tagspur Platz 1 | Frühlicht „Nein“ (schwarzer Knopf) | **Tagspur** – einstimmig |

## Ergebnis (gilt, wird ohne Rückfrage gebaut – SOLL.md 18:15/23:05)
Grundstil **Tagspur** (Astra: DM Sans + Manrope, Weiß #FFFFFF / #F6F7FB, Irisviolett, keine schwarzen Knöpfe). Bildschirme: Monat **Astra 1-a Tageslinie**,
Tippen **Astra 2-a Betrag zuerst**, Bon **Astra 3-a Prüfzeilen**, Buchungen **Astra 4-a Tagesjournal**, Töpfe **Claude V3 feine Balken (Balken = Rest)**,
Fix **Astra 6-b Terminspur**, Profil **Astra 7-a Mein Monat**. Pflicht-Änderungen aus Runde 1 (oben) gelten weiter.
Einschränkung: Blindheit in Runde 2 war durch den Stil teilweise erkennbar (Astra-Entwürfe violett); beide Bewerter wählten Tagspur dennoch unabhängig.
Knapp (≤ 1 Punkt): Tippen – aus V2 bleibt „danach … pro Tag“ als Vorschau. Keine dritte Runde nötig (Stil einstimmig, Bildschirme im Mittel klar vorn).
