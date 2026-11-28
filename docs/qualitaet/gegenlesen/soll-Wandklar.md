# Gegenlesen: soll-Wandklar

Stand: 2026-11-28 18:37 UTC · Modell: gpt-6.2-astra · Dateien: Apps/Wandklar/SOLL.md docs/MESSLATTE.md · geschätzte Kosten: 0.21 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## Die fünf wichtigsten Einwände (nach Schwere geordnet)

1. **Wandklar kann Entwarnung geben, ohne die nötigen Tatsachen zu kennen.**  
   **Stelle:** `Apps/Wandklar/SOLL.md`, §§ 3–5 (P1, P2, P4, V1, F5); `docs/MESSLATTE.md`, „Genauigkeit der KI“.  
   Ohne Maßstab kann derselbe Fleck je nach Abstand einen anderen Teil des Bildes füllen. Eine feste Regel bei 0,5 m² macht eine unzuverlässige Flächenschätzung nicht zuverlässig. Die 14 Tests können zeigen, dass `Rules.swift` bei einem eingegebenen Wert richtig schaltet. Sie zeigen nicht, dass dieser Wert an einer echten Wand stimmt. Ebenso wenig belegen neun Antworten die Feuchtequelle. Trotzdem gelten P4 und V1 als erfüllt.  
   **Änderung:** Sichtbare Beobachtung, Nutzerangabe und unbekannte Ursache getrennt ausgeben. Ohne belastbares Maß keine flächenbasierte Entwarnung; ohne vergleichbare Aufnahmen keine Wachstumskurve. Vor Freigabe die *Handlungsempfehlung* an unabhängig fachlich beurteilten Fällen prüfen. Falsche Entwarnung, unnötiger Alarm und „nicht beurteilbar“ getrennt zählen. Bis dahin nur Dokumentation und Meldung anbieten, nicht die Ampel als Entscheidungshilfe.

2. **„Nutzerdaten nur lokal“ und die tatsächliche Auswertung schließen einander aus.**  
   **Stelle:** `Apps/Wandklar/SOLL.md`, § 6 (A17, A21) und § 7 Nr. 4–5; `docs/MESSLATTE.md`, A17 und A21.  
   Laut Soll verlässt das Wohnungsfoto das iPhone, während die App das Gegenteil sagt. Ein neuer Satz und eine Zustimmung machen die Übertragung nicht lokal. Die Messlatte setzt den Versand sogar als Normalfall voraus. Unklar bleibt, welche Bilddaten, Metadaten und Fragebogenangaben tatsächlich beim Proxy und beim KI-Dienst ankommen. Der Befund betrifft den gemeinsamen Kern, nicht nur Wandklars Begrüßung.  
   **Änderung:** Vor weiteren Foto-Tests mit Nutzerdaten entscheiden: Gilt die lokale Verarbeitung als feste Vorgabe, muss die Analyse auf dem Gerät laufen oder entfallen. Soll die Vorgabe geändert werden, erst den vollständigen Datenweg samt Protokollen, Aufbewahrung und Dienstleisterbedingungen prüfen. Dann Texte und Zustimmung daran ausrichten. Den tatsächlichen Netzwerkverkehr auch bei Ablehnung und im Fehlerfall prüfen.

3. **Die 72,3 Punkte verstoßen gegen die eigenen Belegregeln.**  
   **Stelle:** `Apps/Wandklar/SOLL.md`, Kopf, §§ 6 und 8; `docs/MESSLATTE.md`, „Punktzahl“ und „Belegfotos“.  
   Die Addition ist nicht das Problem. A1 verlangt einen Rundgang bis zum Ergebnis, A20 einen Bildvergleich mit einer Schwester-App. Beides fehlt, beides ist „erfüllt“. F2 bewertet den Ton anhand der Anweisung, nicht anhand eines erzeugten Befunds. Das Soll nennt Messlatte 1.1, die vorgelegte Messlatte ist 2.2 und verlangt für das Grundniveau Code **und** Fotos. Die Zahl 72,3 darf deshalb weder als bestandenes Grundniveau noch als Ausgangswert für Verbesserungen dienen.  
   **Änderung:** Im Verlauf „nicht nach Fassung 2.2 bewertet; nicht freigabefähig“ eintragen. Pro Kriterium Prüfart, App-Build und Beleg festhalten. Fehlende Prüfung und nachgewiesenen Fehler getrennt ausweisen; beides darf einen Sperrpunkt nicht freigeben. Einen Laufzeitnachweis nicht durch einen Screenshot und einen Screenshot nicht durch eine Codezeile ersetzen.

4. **Der Prozess prüft Zahlungsbereitschaft erst, nachdem fast alles gebaut ist.**  
   **Stelle:** `Apps/Wandklar/SOLL.md`, §§ 1–4, § 6 (B6.4), § 7; `docs/MESSLATTE.md`, „Punktzahl“ und „Abwägung, die erst echte Zahlen entscheiden“.  
   Wer einen Fleck einmal dokumentieren und melden will, hat nach einem guten Schreiben möglicherweise keinen weiteren Bedarf. Das wäre ein Produkterfolg, aber kein Grund für ein Jahresabo. Die genannten Umwandlungsraten anderer Apps beantworten diese Frage nicht. Zugleich verbrauchen Nachkontrollen Gratis-Befunde; tägliche Gratis-Scans als Gegenmittel können wiederum mehr kosten, als sie einbringen. Bei 30 Apps vervielfacht sich diese Wette.  
   **Änderung:** Zunächst **eine** Nische testen. Personen mit einem aktuellen Schaden eine nutzbare Fallakte anbieten und beobachten, ob sie dafür tatsächlich zahlen – pro Fall oder im Abo. Als Alternative auch Handyfotos plus kostenloses Musterschreiben zulassen. Vorab festlegen, welcher Erlös nach Store-Anteil, Auswertungen, Erstattungen, Support und Kundengewinnung pro Fall übrig bleiben muss. Ohne tragfähiges Ergebnis nicht die nächste App finanzieren.

5. **„Besser als die beste App“ wird weder gegen den richtigen Gegner noch unabhängig geprüft.**  
   **Stelle:** `Apps/Wandklar/SOLL.md`, § 2; `docs/MESSLATTE.md`, „Punktzahl“, „Erlebnis-Zahl“ und „Genauigkeit der KI“.  
   Eine US-Store-Bewertung, drei Rezensionen einer weiteren App und ein Raumluftsensor ergeben keinen belastbaren Vergleich für einen deutschen Mieter. „Nicht gefunden“ bedeutet nicht „Marktlücke“. Ein zweites Modell kann dieselbe plausible, aber falsche Begründung akzeptieren wie das erste. Auch der Abstand zwischen zwei simulierten Nutzerurteilen wird dadurch nicht zum Nutzerurteil. Am Ende reicht laut höchster Stufe sogar ein Ergebnis über dem **Median**, obwohl der **Beste** die Messlatte sein soll.  
   **Änderung:** Vor dem Ausbau wenige echte Betroffene dieselbe Aufgabe mit Wandklar, der stärksten verfügbaren Alternative und ihrem bisherigen Verfahren lösen lassen. Reihenfolge wechseln. Messen: brauchbare Meldung ohne Hilfe, Zeit, gefährliche Missverständnisse und tatsächliche Wahl bei sichtbarem Preis. Die fachliche Richtigkeit separat und ohne Kenntnis des Produkts prüfen lassen. Simulierte Nutzer dürfen Fehler suchen, aber keinen Marktsieg bescheinigen.

## Weitere Einwände (nummerierte Liste; je Einwand: Stelle im Text, Problem, konkreter Änderungsvorschlag)

1. **Freigabe vor Genauigkeitstest.** **Stelle:** `docs/MESSLATTE.md`, „Punktzahl“ und „Genauigkeit der KI“; `Apps/Wandklar/SOLL.md`, § 7. **Problem:** Testfotos gelten für jede App, aber eine gemessene Zielerreichung wird erst *über* 85 verlangt. Wandklar nennt keinen eigenen Zielwert; in der nächsten Runde steht das PDF auf der Liste, ein fachlicher Ergebnistest nicht. **Änderung:** Für Apps mit möglichen Schadensfolgen fachliche Mindestleistung als Sperrpunkt *vor* Einreichung festlegen. PDF-Ausbau nachordnen.

2. **Die 20 Fotos werden zum Trainingsziel der Agenten.** **Stelle:** `docs/MESSLATTE.md`, „Genauigkeit der KI“. **Problem:** Wer jede Promptänderung an denselben bekannten Fällen auswählt, optimiert auf diese Bilder. Auch null falsche Entwarnungen bei wenigen kritischen Fällen sind kein Beleg für ein kleines Risiko. **Änderung:** Entwicklungsfälle von verdeckten Prüffällen trennen, unterschiedliche Wohnungen statt Varianten desselben Fotos verwenden. Fallzahlen je Fehlerart angeben. Fachlich nicht feststellbare Ursachen nicht mit einer erfundenen „richtigen“ Antwort bewerten.

3. **Speichern wird mit Wiederholbarkeit verwechselt.** **Stelle:** `Apps/Wandklar/SOLL.md`, § 6, A9; `docs/MESSLATTE.md`, A9. **Problem:** Ein gespeicherter Befund bleibt gleich, auch wenn das Modell beim nächsten Aufruf das Gegenteil sagen würde. Eine 20-%-Schwelle für den Verlauf misst weder das eine noch das andere. **Änderung:** Drei getrennte Tests: gespeicherten Befund wieder öffnen, identisches Foto ohne Zwischenspeicher neu auswerten, dieselbe unveränderte Stelle neu fotografieren. Besonders Wechsel der Dringlichkeit ausweisen.

4. **Die Mängelanzeige suggeriert rechtliche Passung für drei Länder.** **Stelle:** `Apps/Wandklar/SOLL.md`, §§ 1, 4–6 (V2, F4, B6.2–3). **Problem:** Eine lokal berechnete Frist von 7, 14 oder 21 Tagen ist rechnerisch eindeutig, aber nicht deshalb sachlich angemessen. „Muster“ und ein Haftungshinweis lösen das nicht. **Änderung:** Zuerst Deutschland und den Anwendungsfall *Mieter meldet beobachteten Schaden* abdecken. Muster fachlich prüfen lassen. Ohne geprüfte Grundlage keine Frist empfehlen und keine vermutete Ursache als Tatsache in den Brief übernehmen.

5. **Die Punkte belohnen dieselbe Funktion mehrfach.** **Stelle:** `Apps/Wandklar/SOLL.md`, §§ 3–6 (P1/A15, P5/A1, V2/B6.1); `docs/MESSLATTE.md`, „Punktzahl“. **Problem:** Eine Verlaufansicht bringt Punkte im eigenen Soll und im allgemeinen Teil. Das Schreiben gilt in B6.1 als fertig und in V2 als teilweise fertig. 40 Punkte hängen davon ab, welche und wie viele Kriterien der App-Strang selbst formuliert. **Änderung:** Vor dem Bau wenige unabhängige Nutzeraufgaben mit Abnahmetest festlegen. Überschneidungen verlinken, aber den Nutzen nur einmal werten.

6. **Vergleichbarkeit über Runden fehlt.** **Stelle:** `docs/MESSLATTE.md`, Einleitung und „Punktzahl“; `Apps/Wandklar/SOLL.md`, § 8. **Problem:** Wenn jede Fassung strenger wird und nicht passende B-Punkte aus dem Nenner fallen, kann sich die Zahl ändern, obwohl die App unverändert blieb. **Änderung:** Pro Runde beide Builds nach derselben Fassung vergleichen. Änderungen an Kriterien, Gewichtung oder Beleglage getrennt von Produktverbesserungen berichten.

7. **Die Wochenabo-Regeln widersprechen sich im praktischen Test.** **Stelle:** `docs/MESSLATTE.md`, A4; `Apps/Wandklar/SOLL.md`, V4 und A4. **Problem:** A4 verbietet ein *vorausgewähltes* Wochenabo, V4 jedes Wochenabo. Wandklar bemängelt bei A4 bereits das Angebot. Die Wochenumrechnung des Jahrespreises ist nochmals ein anderes Problem. **Änderung:** Getrennt prüfen: angebotene Laufzeiten, Vorauswahl, tatsächlich fälliger Gesamtbetrag. Angebot, Testberechtigung, Abbuchung und Wiederherstellung mit Store-Testkonten prüfen, nicht nur auf einem Bild.

8. **Eigenständigkeit wird am falschen Ort erzwungen.** **Stelle:** `docs/MESSLATTE.md`, A20 und „Fehlerliste“; `Apps/Wandklar/SOLL.md`, § 6, A20. **Problem:** 30 verschieden aussehende Zustimmungs- oder Kaufdialoge schaffen 30 Wartungsfälle, aber keinen zusätzlichen Kundennutzen. Umgekehrt beweist ein Eintrag in `VARIANTEN.md` keine eigenständige App. **Änderung:** Gemeinsame Schutz- und Kaufabläufe zentral testen. Eigenständigkeit am gelösten Problem prüfen; ähnliche Angebote zusammenlegen, wenn Nutzer keinen Grund für eine zweite App haben.

9. **Ein Foto ist nicht der maßgebliche Beleg für jeden Test.** **Stelle:** `docs/MESSLATTE.md`, „Belegfotos“; `Apps/Wandklar/SOLL.md`, Einleitung und § 7 Nr. 1. **Problem:** Das Soll sucht Bilder in `docs/screenshots/`, die Messlatte fordert sie in `docs/qualitaet/<App>/`. Ein Bild der Zustimmung belegt außerdem nicht, dass vorher kein Versand stattfand. Nach jeder noch so kleinen Codeänderung alle Bilder neu zu erzeugen bindet das knappe Budget. **Änderung:** Einen Belegort pro Build festlegen. Sichtbares mit Bildern, Abläufe mit Ausführungstests und Datenübertragung mit Netzwerkprüfung belegen. Betroffene Tests anhand der Änderung wiederholen.

10. **„Alle Fotos ins PDF“ ist kein sinnvoller Abnahmetest.** **Stelle:** `Apps/Wandklar/SOLL.md`, V2 und § 7 Nr. 3. **Problem:** Ein vollständiges PDF kann private Bildteile unnötig offenlegen und zu groß zum Versenden sein. Briefkopf und Fotozahl sagen wenig darüber, ob der Empfänger Ort, Zeitpunkt und Anliegen versteht. **Änderung:** Fotoauswahl, Vorschau, lesbare Beschriftung und überschaubare Dateigröße prüfen. Der Test endet beim verständlichen, tatsächlich versendbaren Schreiben, nicht beim Erzeugen einer PDF-Datei.

## Was fehlt ganz

| Wo es fehlt | Was ergänzt werden muss |
|---|---|
| `Apps/Wandklar/SOLL.md`, §§ 3–5 | Ein sicherer Ausweg bei unbrauchbarem Foto, unbekannter Fläche oder widersprüchlichen Antworten. „Nicht beurteilbar“ muss zu einem brauchbaren nächsten Schritt führen, ohne einen weiteren kostenpflichtigen Scan zu erzwingen. |
| `Apps/Wandklar/SOLL.md`, § 4, V3 | Eine Prüfung der Eingaben des Lüftungsplans: Welche Größen sind gemessen, welche angenommen? Aus Raumwerten allein folgt nicht die tatsächliche Temperatur einer kalten Ecke. Den Plan auch darauf testen, ob er fälschlich den Bewohner für einen Bauschaden verantwortlich erscheinen lässt. |
| `docs/MESSLATTE.md`, A17/A19 | Ein Datenverlusttest: App-Update, Gerätewechsel, Löschung, Abo-Ende und Export einer vollständigen Fallakte. Bei lokaler Speicherung kann der Verlust des Telefons den gesamten Verlauf kosten. |
| `docs/MESSLATTE.md`, „Kennzahlen“ | Ein datensparsamer Messplan mit Nennern und Zeiträumen: Anteil brauchbarer Befunde, abgeschlossener Meldungen und bezahlter Fälle. Bei Wandklar auch den erfolgreich **beendeten** Fall zählen, nicht nur Wiederkehr. |
| `docs/MESSLATTE.md`, „Kennzahlen“ und „Fehlerliste“ | Betrieb nach der Freigabe: verantwortliche Person für Schadensmeldungen, Verfahren bei Modellwechsel, erneute Prüfung und Möglichkeit, fehlerhafte Empfehlungen in allen betroffenen Apps schnell abzuschalten. |
| `docs/MESSLATTE.md`, „Punktzahl“ | Eine Entscheidung gegen den Weiterbau: Wer stoppt eine Nische bei fehlender Nachfrage, zu hohen Kosten oder nicht prüfbarer Kernleistung? Ohne diese Regel kann jede gescheiterte Idee als „nächste Optimierungsrunde“ weiterlaufen. |

## Was ich streichen würde

- **„Genau 72,3“ und „Grundniveau erreicht“** in `Apps/Wandklar/SOLL.md`, Kopf und § 6. An ihre Stelle gehört der Status: *Kein Rundgang, keine fachliche Ergebnismessung, Sperrpunkte nicht bestanden.*
- **Exakte Ursachenprozente, „Sehr sicher“ und automatische Größenentwicklung ohne Maßstab** in `Apps/Wandklar/SOLL.md`, P1, V1 und F5. Auch „wahrscheinlich“ ist keine ehrliche Ersatzformulierung, wenn die Grundlage fehlt.
- **Die Erlebnis-Zahl als zweite Freigabewährung** in `docs/MESSLATTE.md`, „Erlebnis-Zahl“. Aufgabenerfolg, Fehlentscheidungen, Zeit und bezahlte Nutzung getrennt zeigen. Gute Bedienung darf gefährliche Ergebnisse nicht verrechnen.
- **„Keine Stelle sieht aus wie bei einer Schwester-App“** in `docs/MESSLATTE.md`, A20. Nutzer brauchen unterscheidbare Leistungen, nicht künstlich verschiedene Schließen-Knöpfe.
- **Tägliche Gratis-Auswertungen als allgemeines Nischenideal** in `docs/MESSLATTE.md`, B6.4. Für Wandklar ist entscheidend, ob jemand *einen Schadensfall vollständig dokumentieren und melden* kann. Der Kalendertag ist dafür die falsche Einheit.
