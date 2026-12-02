# Gegenlesen: frage-arbeitsweise-2

Stand: 2026-12-02 14:01 UTC · Modell: gpt-6.2-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/arbeitsweise-auftrag-2.md docs/qualitaet/gegenlesen/eingabe/arbeitsweise-auftrag.md docs/qualitaet/gegenlesen/frage-arbeitsweise-1.md docs/qualitaet/gegenlesen/eingabe/arbeitsweise-claude-sicht.md · geschätzte Kosten: 0.17 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## A. Die sechs Unterschiede

**S** = aus euren Angaben oder daraus berechnet. **E** = aus dem Gedächtnis, nicht aktuell verifiziert. **H** = Urteil, Schätzung oder Empfehlung; auch die Rangfolge in C ist **H**.

1. **Stränge – Kompromiss.** Dauerhaft ein Baustrang **inklusive Kern** und ein unabhängiger Prüfer, der auch Messungen verantwortet; Koordinator auf Abruf. Claude hat beim vierten Strang recht, **solange** er das MacBook einrichtet: Sobald ein lokaler Build gelingt und die CI bei ausgeschaltetem Mac übernimmt, endet der Auftrag. Ein Messskript braucht keinen eigenen Dauerstrang.
2. **Messlauf – ich gebe nach.** Bei drei anstehenden Läufen auf dem kritischen Pfad lohnt begrenzte Parallelität; gemessen sind **41 Minuten seriell**, nicht fünf Minuten parallel (**S**). Laufzeit, Fehlversuche und Kosten vergleichen; Testfälle und Wertung unverändert lassen, damit der Tempovergleich nicht den Modellvergleich verfälscht.
3. **Externe TestFlight-Gruppe – ich gebe nach.** 5–10 passende Personen **rekrutieren**, sobald Erfassen, Korrigieren und Tagesplan am Gerät funktionieren; die Gruppe selbst bringt keine Tester. **E:** Der erste für externe Tester eingereichte Build durchläuft gewöhnlich Apples Beta-Prüfung – nicht schon das Anlegen der Gruppe; das ist weder eine Store-Freigabe noch ein Zahlungsnachweis.
4. **Fragebogen, Bezahlseite, Store – Kompromiss.** Ich habe Wiederkehr stärker gewichtet und den Weg *bis zum ersten Test* unterschätzt. Store-Entwurf jetzt mit Zielnutzern prüfen; „kurzer Fragebogen → persönlicher Plan → Bezahlseite“ gegen einen kürzeren Einstieg testen, bei beiden Preis und Testbedingungen klar zeigen. Dass gerade der Fragebogen Cal AIs Wachstum verursacht oder GainPlate hilft, ist nicht belegt.
5. **Nächste Apps – Kompromiss.** Markt- und Videosichtung jetzt zulassen, begrenzt auf **eine Seite je Idee** mit Zielgruppe, Kaufgrund und offenem Gegenargument; kein Code, kein neuer Strang. Kein automatischer Baustart Mitte Dezember: Technikerfahrung ist übertragbar, Erfahrung mit Zahlung und Verlängerung liegt dann noch nicht vollständig vor.
6. **Fotokosten – ich gebe beim Einwand zu neuen Bildern nach.** Nach eurer Präzisierung betrifft der Cache den festen Anweisungstext; die rund **0,5 Cent** wurden mit unterschiedlichen Fotos gemessen. Bei diesem Stückpreis kosten 14 voll genutzte Testtage rund **0,35 €**, 30 volle Abo-Tage rund **1,20 €** allein für Fotos (**S**, bedingte Rechnung); offen ist die **Abo-Marge** nach Nettoerlös und Kosten der nicht konvertierten Tests, nicht die Bildvielfalt.

## B. Was beiden Sichten fehlt

- **Gesundheitliche Grenze des Plans.** Eine leicht korrigierbare Portion genügt nicht: Für wen ist eine automatische Zielanpassung überhaupt vertretbar? **H:** Zunächst Erwachsene mit freiwilligem Zunahmeziel ansprechen; bei ungeklärtem Gewichtsverlust keine automatische Steigerung empfehlen, bei zu wenigen Gewichtsdaten das Ziel unverändert lassen und erklären, warum.
- **Betrieb nach dem Fehler.** Ein Proxy-Limit schützt das Budget, nicht den zahlenden Nutzer. Am Gerät prüfen: Timeout → erneuter Versuch ohne doppelten Tagebucheintrag; Budget erschöpft → verständlicher Hinweis und manuelle Erfassung; App-Update → vorhandenes Tagebuch bleibt lesbar.
- **Ein Weg zu unbekannten Kunden.** Store-Bilder helfen erst, wenn jemand die Seite sieht. Einen konkreten unbezahlten Zielgruppenkanal ausprobieren und dessen Ergebnis getrennt von persönlich eingeladenen Testern auswerten. **E:** TestFlight-Käufe sind Testtransaktionen; echte Zahlungsbereitschaft zeigt sich erst im Verkauf.

## C. Gemeinsame Liste, nach erwarteter Wirkung

| Vorschlag | Horizont | Wer | Umkehrbar | Einigkeit |
|---|---|---|---|---|
| 1. Dezemberumfang als endliche Abnahmeliste festlegen; unbekannte Konkurrenzfunktionen sind kein prüfbares Endkriterium. | Heute | Inhaber | Ja | einig |
| 2. Externe Beta: 5–10 Zielnutzer mit eigener Mahlzeit beobachten. Können sie ohne Hilfe Menge korrigieren und Tagesrest erklären? Kommen sie ohne Erinnerung wieder? | Kurz | Inhaber rekrutiert, Prüfer wertet aus | Ja | einig |
| 3. Portionskorrektur bis in Tagebuch **und** Plan prüfen; keine weiteren Prompt-Runden für denselben bekannten Fehler. | Sofort | Bau + Prüfer | Ja | einig |
| 4. Gesundheitsgrenzen festlegen; unsichere Plananpassung, API-Ausfall und Erhalt des Tagebuchs als Freigabetests aufnehmen. | Vor externer Beta | Inhaber + Prüfer | Ja | nur Astra |
| 5. Foto-Datenweg samt Logs und Aufbewahrung beim Anbieter prüfen; Hinweise und Store-Angaben danach formulieren, nicht pauschal „nur lokal“ versprechen. | Vor externer Beta | Bau; Inhaber bestätigt | Angaben ja, Übermittlung nein | einig |
| 6. Store-Bilder, Einstieg und Bezahlseite früh zusammen testen: Versteht der Nutzer **vor** Testbeginn Nutzen, späteren Preis und Fotolimit? | Kurz | Bau + Zielnutzer | Ja | Kompromiss |
| 7. Eine Preisrechnung statt einzelner Kostenfragen: Nettoerlös, Fotokosten der Zahler und erfolglosen Tests. Testrest **10,87 €**, Monatsgrenze **50 €** technisch absichern. | Kurz | Agenten rechnen, Inhaber setzt Preis | Preis für Neukunden ja | nur Astra |
| 8. Stränge wie in A1 reduzieren; Zweistundenschleife durch konkrete Auslöser ersetzen. MacBook nutzen, wenn an; CI als Rückfallweg, kein Hardwarekauf. | Sofort | Koordinator + Bau | Ja | Kompromiss |
| 9. Je Auftrag Ergebnis und Kontingentstand notieren; parallelen Verbrauch nicht scheinpräzise zuordnen. 20 % Reserve schützen, ein Tagesbogen, fünf Berichtszeilen, kein Vollgutachten ohne Streitfrage. | Sofort | Koordinator | Ja | einig |
| 10. Messaufrufe begrenzt parallelisieren; Prüfer hält Testfälle und verdeckte Wertung vom Bau getrennt. | Nächster Messlauf | Prüfer | Ja | einig |
| 11. Nach Start für den ersten Zielgruppenkanal Downloads, Teststarts, Zahlungen und Verlängerungen getrennt betrachten; keine Essensdaten dafür sammeln. | Start bis Q1 | Inhaber + Agenten | Ja | einig beim Messziel |
| 12. Wiederwert und Zutatenklar: begrenzte Vorarbeit jetzt; Baufreigabe nach beobachteter GainPlate-Nutzung oder bewusstem Stopp, nicht nach Kalender. | Jetzt / nach Beta | Inhaber | Ja | Kompromiss |

## D. Vier Entscheidungen des Inhabers

| Frage | Empfehlung | Alternative mit Folge |
|---|---|---|
| **Was hat Vorrang: Dezember oder Vollparität?** | Dezember **anstreben**, mit festem Kern: Mahlzeit erfassen, korrigieren, Tagesrest verstehen, Verlauf sicher speichern. Bei Sicherheits- oder Datenfehlern nicht einreichen. | Vollparität behalten → Dezembertermin streichen und zuerst den Vergleichsumfang endlich definieren. |
| **Wem geben wir automatische Planempfehlungen?** | Enger Start für Erwachsene mit freiwilligem Zunahmeziel; Grenzen wie in B. | Breitere Zielgruppe → fachliche Prüfung vor Freigabe; bis dahin nur dokumentieren, nicht automatisch nachsteuern. |
| **Welches Angebot testen wir?** | Gratisumfang und 14 Tage zunächst lassen; **einen konkreten Anschlusspreis** nach der Gesamtrechnung festlegen und schon im Nutzertest zeigen. Für einen Eurobetrag fehlt die Grundlage. | Preis erst nach Bedien-Tests festlegen → Nutzbarkeit wird prüfbar, der Kaufgrund zum konkreten Preis bleibt offen. |
| **Dürfen App 2 und 3 Mitte Dezember in den Bau?** | Kein Datumsautomatismus; jetzt nur die begrenzte Vorarbeit aus A5. | Parallelbau ausdrücklich freigeben → dafür einen GainPlate-Auftrag benennen, der entfällt; sonst wird dieselbe Wochenkapazität zweimal verplant. |
