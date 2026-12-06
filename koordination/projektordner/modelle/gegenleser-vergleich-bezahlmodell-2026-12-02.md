# Gegenleser-Vergleich an einer reinen Textaufgabe: Astra, Ergo, Kimi

Stand 2.12.2026, Test-Strang. Aufgabe: frage-bezahlmodell-1 (Bezahlmodell GainPlate, nur zwei Texte, keine Bilder). Astras Antwort stammt vom 30.11. Kimi und Ergo liefen am 2.12. (Lauf 46979929524) mit derselben Eingabe.

## Kurz

| Modell | Kosten | Ergebnis | Fand Stichhaltiges, das Astra fehlte? |
| --- | --- | --- | --- |
| Astra (gpt-6.2-astra), 30.11. | lag schon vor (damals ca. 0,31 $) | gründlichste Antwort, mit eigenen Nachrechnungen | – |
| Kimi K3.1 Pro | 0,11 $ (von OpenRouter abgerechnet) | brauchbar, kommt in Gliederung und Urteilen fast zum selben Ergebnis wie Astra | **ja, drei kleinere Punkte** (siehe unten), nichts Grundlegendes |
| Amazon Ergo 1.0 | vermutlich nahe 0 (dreimal leere Antwort) | **keine Antwort** | nicht beurteilbar |

## Was Kimi zusätzlich fand (stichhaltig)

1. **Bindung als Kennzahl.** Kimi schlägt vor zu messen, wie viele Gratis-Nutzer in Woche 4 noch an mindestens zwei Tagen aktiv sind, mit Schwellen von 10 % und 20 %. Astras drei Kennzahlen messen nur Downloads, Käufe und Deckungsbeitrag. Ohne Bindung gibt es keine Mundpropaganda, die Ergänzung ist also sinnvoll.
2. **Annahmen sind zu optimistisch.** Die Obergrenze von 45 Zahlern je 1.000 Downloads liegt praktisch bei den besten Apps der Branche. Auch 3 bis 6 % Zahler sind für eine enge Zunehm-Nische ohne Werbebudget nicht vorsichtig gerechnet. Astra kritisiert die Paarung der Szenarien, nicht aber die Höhe dieser Werte.
3. **Verbreitung.** Laut Kimi fehlen eine starke Store-Seite (Bilder, Video, Suchbegriffe) und eine freiwillige Bitte um Bewertung zum passenden Zeitpunkt. Außerdem warnt Kimi: Diagnose- oder Behandlungsversprechen könnten die App zum Medizinprodukt machen. Astra fordert allgemein einen „wiederholbaren Zugang“, nennt aber die Store-Seite nicht.

## Was Kimi schwächer machte als Astra

- Kimi übersieht, dass ein Zähler auf dem Gerät nach einer Neuinstallation keinen harten Kostenschutz bietet. Astra weist darauf hin.
- Kimi rechnet die KI-Kosten zahlender Nutzer nicht nach. Astra schätzt sie auf 130–260 € im ersten Jahr.
- Die Zahlen zu Apples Angebotscodes übernimmt Kimi fast unkritisch („entspricht meinem Verständnis“). Astra trennt sie genauer und warnt, dass ein Code kein dauerhafter Gründerpreis ist.
- Kimi schlägt als Start-Aktion 300 Codes für 30 Tage Premium vor. Astra rät von zusätzlichen Gratis-Zeiträumen ab und ist hier näher an Niels' Kostenregeln.
- Beim stärksten Kaufgrund widersprechen sich die beiden. Kimi nennt den automatischen Wochen-Abgleich. Astra warnt dagegen, den Wochen-Abgleich ganz hinter die Bezahlschranke zu stellen, und setzt auf den Wochenplan mit Einkaufsliste. Das ist eine Ansichtsfrage, kein Fehler.

## Ergo

Ergo gab dreimal eine leere Antwort. Wahrscheinliche Ursache: Ergo kommt mit der neuen Denk-Grenze (`reasoning.max_tokens`) nicht zurecht. Mit der alten Angabe (`reasoning.effort`) antwortete Ergo am Nachmittag normal.

Behoben in 3eas0q 38c8694b: Der letzte Versuch läuft jetzt ohne Denk-Angabe. Ein zweiter Ergo-Aufruf kostet etwa 2–3 Cent. Er ist nicht gestartet.

## Einschätzung

- **Kimi als Mitleser:** Für etwa 11 Cent je Aufgabe bringt Kimi einige brauchbare Zusatzpunkte, aber nichts, was Astras Urteil umwirft. Als zweite Meinung an wichtigen Stellen ist das vertretbar, als Ersatz für Astra nicht.
- **Ergo:** noch offen. Ein Wiederholungslauf mit derselben Aufgabe nur für Ergo kostet unter 0,05 €.
- **Kostengrenze:** Kimi kam auf 0,11 $ statt der geplanten 0,10 $, weil die Grenze über eine geschätzte Token-Zahl gesteuert wird. Für eine harte Obergrenze sollte man 0,08 $ einstellen.

## Nachtrag 22:40 UTC: Ergo-Wiederholung (Lauf 46983784451)

Ergo gab wieder dreimal eine leere Antwort, auch beim Versuch ganz ohne Denk-Angabe. Verdacht: Ergo nimmt keine Ausgabegrenze über 30.000 Token an. Am Nachmittag lief Ergo mit 30.000 Token und Denkstufe „high“ normal. Bei dieser Aufgabe war die Grenze aber auf 32.000 Token gesetzt.

Geändert in 3eas0q f8d6a4eb:
- Ausgabe höchstens 30.000 Token.
- Denkstufe wieder über `reasoning.effort`.
- Fehler, die mitten in der Antwort ankommen, stehen jetzt im Protokoll.
- Harte Grenze jetzt 8 Cent je Aufruf (GEGENLESE_MAX_USD=0.08).

Kosten der Wiederholung: vermutlich nahe 0. Leere Antworten liefern keine Abrechnungszahl, nachgeprüft ist das nicht.

**Ergo ist an dieser Aufgabe also weiter nicht beurteilt.** Ein dritter Versuch kostet unter 0,05 €. Er ist nicht gestartet.

## Nachtrag 22:55 UTC: dritter und letzter Ergo-Versuch (Lauf 46986186490)

Ergo antwortete wieder leer, alle drei Male. Der Probe-Aufruf davor klappte, und mitten in der Antwort kam keine Fehlermeldung. Die Ausgabegrenze von 30.000 Token war also nicht die Ursache.

Noch ungeprüfte Vermutungen:
- Am Nachmittag ging die Ausgabegrenze als `max_completion_tokens` mit, heute als `max_tokens`. Vielleicht wertet Ergo nur die erste Angabe richtig.
- Oder Ergo schreibt bei dieser Aufgabe alles ins Nachdenken und gibt keinen Text aus.

**Nach der Regel des Anforderungs-Strangs bleibt Ergo bis zur Modell-Prüfung am 15.12. unbeurteilt. Es gibt keine weiteren Versuche.** Die Kosten aller drei Ergo-Läufe liegen vermutlich nahe 0, weil leere Antworten keine Abrechnungszahl liefern. Nachgeprüft ist das nicht.
