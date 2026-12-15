# Übersetzungs-Kritik Astra (frage-uebersetzung-boerse-1): was übernommen wurde

Stand 15.12.2026. Quelle: `docs/qualitaet/gegenlesen/frage-uebersetzung-boerse-1.md` (gpt-6.3-astra, 322 Tabellenzeilen).
Geändert: `Resources/*.lproj/Localizable.strings`, `Resources/*.lproj/InfoPlist.strings` (8 Sprachen), `STORE.md`. Kein Swift geändert.
Prüfung: `scripts/check_strings.py` meldet „Übersetzungen OK“, keine Warnung zu Boerse.

## Ergebnis

- **307 von 322 Zeilen übernommen**, davon 13 in angepasster Form (siehe unten), **15 verworfen**.
- Alle S-Punkte übernommen (Ausnahme: FR `field.amount`, siehe unten). P-Punkte im Code geprüft, G-Punkte nur, wo sie einen Fehler beheben oder vorsichtiger sind.
- Zusätzlich ohne eigene Zeile bei Astra: Block „Teil 5“ (Astra nicht vorgelegt) in IT auf Lei-Form, in PL auf neutrale Form gebracht; in allen Sprachen `glossary.own.ter.x` wie `analysis.xray.funds` berichtigt („still“, „auf keiner Abrechnung“ gestrichen); EN dort „holding“ und „trade confirmation“, IT „portafoglio“ statt „deposito“, NL „documenten“ statt „papieren“; gerade Apostrophe in FR durch ’ ersetzt.
- Durchgehend vereinheitlicht: NL „portefeuille“ statt „depot“ (alle Stellen), ES „distribuciones“ statt „repartos“ (alle Stellen), IT „conferma dell’operazione“ statt „fissato bollato“, PL „kwota wolna“ statt „ulga“, DE „Anschaffungswert“ statt „Einstand“, „Kostenübersicht“ statt „Kosten-Beleg“, „Steuerübersicht“ statt „Freibetrag-Zählwerk“.
- Bildschirmnamen bleiben (Design-Entscheidung): `tab.knowledge` („Wissen“ …) und `tab.me` („Ich“ …). Stattdessen `paywall.b.glossary` und `paywall.free` angeglichen (DE „Wissen“, NL „Begrippen“).

## In angepasster Form übernommen

| Zeile | Grund |
|---|---|
| tab.knowledge / paywall.b.glossary DE | Tab „Wissen“ bleibt; die Bezahlseite heißt jetzt ebenfalls „Wissen“ statt „Wörterbuch“. |
| q.goal.allowance | „Nur bei DE zeigen“ geht nicht ohne Swift; stattdessen eine für DE, AT und CH passende Frage („Wie stehe ich bei den Steuern?“). |
| plan.goal.allowance | Wird auch für AT/CH gezeigt, daher neutral „Steuerübersicht für dieses Jahr, geschätzt“. |
| analysis.clusters.none | Aussage bleibt, aber mit „In den erfassten Daten:“ eingeschränkt. |
| position.pieces | Ohne Swift keine Mehrzahlregeln; zahlenunabhängig (EN „Units: %@“, FR/ES „Quantité/Cantidad : %@“, IT „%@ unità“, PT „%@ unid.“); DE/NL/PL unverändert. |
| position.edit.footer | Code setzt beim Kursändern das Kursdatum auf heute; Text sagt das jetzt und bittet um einen aktuellen Kurs. |
| capture.tip2 | Dokument-Kamera nimmt mehrere Seiten in einem Durchgang auf; Hinweis „nacheinander in einem Durchgang“. |
| NSCameraUsageDescription ES/PT, capture.intro ES/PT | Grammatik- und Bezugsfehler behoben, aber bewährte Begriffe „liquidación“ / „nota de execução“ behalten (wie überall sonst in der App). |
| capture.photos NL | Nur „Foto’s“ großgeschrieben, Infinitiv wie die anderen Schaltflächen. |
| tab.depot NL, tab.payouts ES | Nur übernommen, weil überall einheitlich umgestellt. |
| glossary.prepay.t | Deutscher Originalbegriff „Vorabpauschale“ auch in FR und PL ergänzt. |

## Verworfen

| Zeile(n) | Grund |
|---|---|
| tab.payouts EN („Distributions“) | „Payouts“ ist für Einsteiger verständlicher; die App nutzt es durchgehend einheitlich. |
| tab.payouts PL („Wypłaty z inwestycji“) | Zu lang für die Menüleiste; die Überschriften erklären den Zusammenhang. |
| tab.me alle („Profil“) | Design-Entscheidung: Bildschirmname „Ich“ bleibt. |
| depot.total / depot.sincebuy | `depot.total` wird nicht angezeigt; „Seit Kauf“ steht direkt neben Wert und Datumspille, die Kurse ausdrücklich als Stand ausweist. |
| depot.asof („zuletzt erfasst“) | Der Code zeigt das älteste Kursdatum aller Positionen; „Stand“ ist damit vorsichtig richtig, „zuletzt erfasst“ wäre falsch. |
| allowance.of FR („€ utilisés“) | Der eingesetzte Betrag enthält schon das Währungszeichen; „€“ davor wäre doppelt. |
| analysis.by.provider / position.provider | Feld enthält Fondsgesellschaft (iShares, Vanguard) oder Unternehmen (Siemens, Allianz); das ist jeweils der Emittent, „Émetteur/Emisor/…“ passt. |
| glossary.spread.t FR | Glossar erklärt „Diversification“ ausdrücklich mit „répartition“; kein Fehler. |
| capture.pdf NL („foto“) | Die App nimmt beliebige Bilddateien an, nicht nur Fotos. |
| capture.tip3 (alle) | Im Code geprüft: Bilder, PDFs und erkannter Text werden nicht gespeichert, nur die geprüften Felder; Aussage stimmt. Nur PL „imię“ → „imię i nazwisko“ berichtigt. |
| field.amount FR | „Montant brut“ ist der übliche Begriff auf dem avis d’opéré; die zwei Felder erscheinen nie gleichzeitig. |
| profile.lock.footer alle (P) | Code nutzt `deviceOwnerAuthentication`: Face ID oder Touch ID mit Gerätecode als Rückfall; der Text stimmt. |
| booking.corporate NL | „Corporate action“ ist im NL-Bankwesen üblich; der Vorschlag „Wijziging in uw positie“ ist ungenauer. |
| Zeile 333 (% und %%) | Geprüft: `T(key)` ohne Argumente gibt den Text unverändert aus, `T(key, …)` formatiert; die Mischung ist richtig und bleibt so. |
| Zeile 334 / profile.sub.manage | „Abo verwalten oder kündigen“ bleibt: Kündigen soll sichtbar sein (ehrliche Bezahlseite); die anderen langen Beschriftungen wurden gekürzt. |

## Noten von Astra (Fassung vor den Korrekturen, 1 = sehr gut, 5 = mangelhaft)

| Sprache | Note |
|---|---|
| DE | 3 |
| EN | 3 |
| FR | 3 |
| ES | 3 |
| IT | 4 |
| PT | 3 |
| NL | 3 |
| PL | 4 |

Gesamturteil Astra: noch nicht freigabefähig, vor allem wegen sprachübergreifender Steueraussagen (`allowance.note`, `allowance.at.text`, `glossary.acc.x`, `glossary.prepay.x`, `glossary.isin.x`, `capture.corporate.footer`) und pauschaler Datenschutzsätze. Diese Stellen sind jetzt alle berichtigt. Nächster Schritt: zweite Runde Gegenlesen mit der neuen Fassung (einschließlich Teil 5), am besten mit Bildschirmfotos für die Zeilenlängen.
