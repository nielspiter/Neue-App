# Gegenlesen: soll-Haarbild

Stand: 2026-11-28 18:37 UTC · Modell: gpt-6.2-astra · Dateien: Apps/Haarbild/SOLL.md docs/MESSLATTE.md · geschätzte Kosten: 0.19 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## Die fünf wichtigsten Einwände (nach Schwere geordnet)

1. **Haarbild kann seinen Kernnutzen noch nicht belegen: Erkennt die App eine Veränderung am Haar oder nur eine Veränderung am Foto?**  
   **Stelle:** `Apps/Haarbild/SOLL.md`, §§ 1, 3 P1, 4 V1/V2 und 10 A9; `docs/MESSLATTE.md`, „Genauigkeit der KI“.  
   Ein identisches Foto zweimal auszuwerten prüft die Wiederholbarkeit der Software. Der Nutzer macht aber zwei *verschiedene* Fotos. Schon beim zweiten Foto am selben Tag können Scheitel, Abstand und Licht anders sein. Ein gespeichertes Ergebnis, eine Warnkarte und ein Test der Trendschwelle belegen nicht, dass die App diese Fälle auseinanderhält. Umgekehrt könnte sie mit „unverändert“ fast jeden Stabilitätstest bestehen und echte Veränderungen verpassen. Ein Zielwert für Haarbild fehlt im vorgelegten Soll.  
   **Änderung:** Vor einer Freigabe drei Arten von Bildpaaren getrennt prüfen: neue Aufnahmen derselben Person am selben Tag, absichtlich nicht vergleichbare Paare und echte Verlaufsserien mit unabhängig beurteiltem sichtbarem Unterschied. Vorab festlegen, wie viele falsche Trends, verpasste Veränderungen und unnötige Ablehnungen tragbar sind. Auch messen, wie oft Nutzer *allein* ein brauchbares Paar aufnehmen können. Besteht die App das nicht, nur den Bildvergleich anbieten – kein KI-Trendurteil.

2. **„Nutzerdaten nur lokal“ und der beschriebene Betrieb schließen sich aus.**  
   **Stelle:** `Apps/Haarbild/SOLL.md`, § 3 P4, § 6 A17/A18, § 7 und § 10 A21; `docs/MESSLATTE.md`, A17/A21.  
   Nicht nur das Foto verlässt das iPhone. Laut P4 erhält die KI auch Behandlungskontext. „Verlauf und alles andere bleiben auf dem iPhone“ ist damit nicht haltbar. „Nicht gespeichert“ ist ebenfalls nicht durch einen Satz vor der Kamera belegt. Hinzu kommt ein unklarer Lieferstand: Laut Haarbild fehlt die Zustimmung im Kern, laut Messlatte ist sie dort vorhanden. Keiner der beiden Sätze belegt das Verhalten des konkreten Builds.  
   **Änderung:** Ist „nur lokal“ eine feste Vorgabe, muss die Auswertung auf dem Gerät laufen oder entfallen. Ist Übertragung zulässig, die Produktvorgabe ausdrücklich ändern. Am Release-Build prüfen, welche Felder an wen gehen, auch bei Wiederholung und Fehlern; Protokollierung, Aufbewahrung und zugesagte Löschung beim Dienst prüfen. Ohne Zustimmung darf keine Anfrage abgehen. Ein Bildschirmfoto reicht dafür nicht.

3. **Die App kann zur Einreichung kommen, bevor ein einziger Mensch ihren wiederkehrenden Nutzen bestätigt hat.**  
   **Stelle:** `docs/MESSLATTE.md`, „Punktzahl“, „Erlebnis-Zahl“ und „Abwägung, die erst echte Zahlen entscheiden“; `Apps/Haarbild/SOLL.md`, § 3 P3 und § 10 A1.  
   Der erste Check zeigt gerade nicht das Produktversprechen: einen Verlauf. Bei zwei Gratis-Checks im Vierwochentakt steht der reguläre dritte Termin erst nach etwa acht Wochen an. Eine Umwandlungsrate bis Tag 35 aus anderen Abo-Apps beantwortet die Preisfrage hier nicht. Auch eine Vorliebe im Blindvergleich ist kein Kauf. Bei 30 Apps kann das Team lange Oberflächen verbessern, ohne zu erfahren, ob jemand für den zweiten Vergleich bezahlt.  
   **Änderung:** Erst einen deutschen Pilotversuch finanzieren. Haarbild gegen „iPhone-Album plus Kalendererinnerung“ und gegen die tatsächlich stärkste verfügbare Alternative testen. Einen echten Preis nennen; Rückkehr zum zweiten Termin, brauchbaren Vergleich und bezahlte Weiternutzung am nächsten fälligen Termin getrennt zählen. Einmalpreis als Alternative prüfen. **Vorher** festlegen, bei welchem Ergebnis das Team ausbaut, vereinfacht oder aufhört.

4. **Die 83,0 sind rechnerisch nachvollziehbar, aber kein belastbarer Abstand zur Freigabe bei 85.**  
   **Stelle:** `Apps/Haarbild/SOLL.md`, Kopf, §§ 3–5 und 10; `docs/MESSLATTE.md`, „Punktzahl“ und „Belegfotos“.  
   Haarbild rechnet nach 1.2, die vorgelegte Messlatte ist 2.2. „Erfüllt (Anweisung), Test steht aus“ bringt im eigenen Soll Punkte für Verhalten, das niemand beobachtet hat. Die aktuellen Belegregeln erlauben das so nicht. Die Sperrliste ist sogar nach der eigenen Tabelle unvollständig: **A20 ist mit ⛔ markiert und nur teilweise erfüllt**, fehlt aber im Kopf und in der Liste unter der Summe. Die Erlebnis-Zahl für die aktuelle Einreichschwelle fehlt ebenfalls.  
   **Änderung:** Status für diesen Stand: **nicht freigabefähig; aktuelle Punktzahl nicht festgestellt**. Aus einer einzigen Tabelle mit Regelversion, Build, Beleg und Prüfer sowohl Ergebnis als auch Sperrliste erzeugen. „Nicht geprüft“ von „durchgefallen“ unterscheiden; keines von beiden darf als bestanden gelten. Erst nach Prüfung neu rechnen, nicht die fehlenden zwei Punkte suchen.

5. **Ein plausibel formulierter Gesundheitsbefund kann die Prüfung bestehen, obwohl er falsch ist.**  
   **Stelle:** `Apps/Haarbild/SOLL.md`, § 3 P4–P6, § 4 V3, § 5 F2/F4 und § 10 A7/A12; `docs/MESSLATTE.md`, A7/A8/A12 und „Fünf Blickwinkel“.  
   Ein Modell kann eine falsche Stufe nennen und dazu einen überzeugenden „weil“-Satz schreiben. Ein zweites Modell kann denselben Fehler plausibel finden. „Schätzung“ behebt das nicht. Besonders heikel: Die KI kennt die Behandlung. Ein positiver Trend nach Behandlungsbeginn kann als Wirksamkeitsurteil verstanden werden, selbst wenn das Wort „wirkt“ nie fällt. „Sicher“ verstärkt diesen Eindruck und steht in Spannung zu A12.  
   **Änderung:** Bildurteil zunächst ohne Behandlungsdaten erzeugen; das Protokoll separat anzeigen. Auf identischen Bildern testen, ob geänderter Behandlungskontext das Urteil verschiebt. Unabhängige fachkundige Personen sollen Bildaussagen und Grenzen prüfen; Zielnutzer sollen in eigenen Worten erklären, was das Ergebnis für sie bedeutet. Ohne tragfähigen Nachweis keine Stufe oder Sicherheitsangabe anzeigen. Zweckbestimmung, Werbung und mögliche medizinprodukterechtliche Folgen vor dem Start fachlich prüfen lassen.

## Weitere Einwände (nummerierte Liste; je Einwand: Stelle im Text, Problem, konkreter Änderungsvorschlag)

1. **Stelle:** `Apps/Haarbild/SOLL.md`, Kopf, §§ 2 und 8. **Problem:** Wenige US-Store-Seiten belegen weder den besten Konkurrenten in Deutschland noch „die größte Lücke im Markt“. Eine nicht beworbene Kamera-Funktion kann in der App vorhanden sein. **Änderung:** Deutsche Angebote mit Versionsstand und Europreis erfassen, führende Apps installieren und denselben Aufnahme- und Vergleichsauftrag ausführen. Nicht getestete Eigenschaften als „unbekannt“ kennzeichnen.

2. **Stelle:** `Apps/Haarbild/SOLL.md`, § 3 P1, §§ 7–8. **Problem:** Vier Soll-Punkte, drei gebaute Zonen und ein Kern für „bis zu vier Fotos“ sind drei verschiedene Dinge. Eine Vorlage *vor* dem Kamerabild führt die nächste Aufnahme nicht. „Deckungsgleich“ hat zudem keine festgelegte Toleranz. **Änderung:** Zonen verbindlich festlegen. Voransicht und eingeblendete Vorlage daran vergleichen, wie oft insbesondere der Wirbel ohne fremde Hilfe wieder aus brauchbarem Winkel aufgenommen wird.

3. **Stelle:** `docs/MESSLATTE.md`, „Punktzahl“, A15 und B3; `Apps/Haarbild/SOLL.md`, P2/P3 und F5. **Problem:** Verlauf und Erinnerung zahlen in mehrere Töpfe ein. F5 vergibt nochmals Anerkennung für Eigenschaften, die bereits unter V4, P3 und P6 stehen. Das belohnt die Zahl der Formulierungen statt den Nutzen. **Änderung:** Jede Produkteigenschaft nur einmal werten; an anderen Stellen darauf verweisen. Vergleichbarkeit bei Haarbild zur Freigabebedingung machen, nicht zum ausgleichbaren Teilpunkt.

4. **Stelle:** `docs/MESSLATTE.md`, „Genauigkeit der KI“. **Problem:** Wer nach jeder Promptänderung dieselben 20 bekannten Fotos prüft und Verschlechterungen verwirft, baut für genau diese Fotos. Bei 20 Fällen verändert ein einziger Treffer das Ergebnis um fünf Prozentpunkte. **Änderung:** Entwicklungsfälle und verdeckte Prüffälle nach **Person**, nicht nur nach Foto trennen. Modellversion festhalten, Fehlertypen und Fallzahlen berichten, neue Geräte, Haarstrukturen und Lichtverhältnisse gezielt nachtesten.

5. **Stelle:** `docs/MESSLATTE.md`, „Erlebnis-Zahl“ und „Punktzahl“. **Problem:** Eine gemessene eigene Bedienzeit gegen eine aus einem geschnittenen Store-Video geschätzte Zeit ergibt keinen belastbaren Sieg. Und „besser als der Median“ über 96 ist ein anderes Ziel als „besser als die beste App“. **Änderung:** Dieselbe Aufgabe auf demselben Gerät unter gleichen Startbedingungen vergleichen. Fehlende Konkurrenzdaten als unbekannt stehen lassen. Markttragfähigkeit und belegten Vorsprung getrennt ausweisen.

6. **Stelle:** `docs/MESSLATTE.md`, A20; `Apps/Haarbild/SOLL.md`, § 7. **Problem:** „Keine Stelle sieht aus wie bei einer Schwester-App“ treibt ausgerechnet bei Zustimmung, Kündigung und Kauf die Kosten hoch. Anders gestaltete Standarddialoge belegen keinen eigenständigen App-Nutzen. **Änderung:** Den gemeinsamen Kern für diese Abläufe einheitlich prüfen. Eigenständigkeit an Zielgruppe, Aufgabe und Ergebnis nachweisen. Wo zwei Apps dieselbe Aufgabe lösen, Zusammenlegung statt einer weiteren Oberflächenvariante prüfen.

7. **Stelle:** `Apps/Haarbild/SOLL.md`, § 6 A11, § 10 A11 und „Nächste Runde“. **Problem:** Beschreibung vor dem Scan ersetzt keine Korrektur eines falschen Ergebnisses. Offen bleibt, was mit Trend und exportiertem Bericht nach einer Korrektur passiert. **Änderung:** Einen gespeicherten Check von „trocken“ auf „nass“ ändern; prüfen, dass betroffene Vergleiche neu beurteilt oder zurückgezogen werden und ein neu erzeugtes PDF kein altes Urteil zeigt.

8. **Stelle:** `docs/MESSLATTE.md`, A3/A4 und „Belegfotos“; `Apps/Haarbild/SOLL.md`, § 10 A2–A6. **Problem:** Ein Foto belegt einen angezeigten Preis, aber keine tatsächliche Abbuchung, Wiederherstellung oder Freischaltung. „Kein Wochenprodukt“ löst nur einen Teil von A4. **Änderung:** Im deutschen Test-Store Kauf, Abbruch, Wiederherstellung und Ablauf durchspielen; Produktkennung, angezeigten Gesamtpreis und Testtransaktion abgleichen. Zugriff auf eigene Bilder und Export nach Abo-Ende prüfen.

## Was fehlt ganz

- **Eine Rechnung pro zahlendem Kunden** (`docs/MESSLATTE.md`, „Abwägung“): Nettoerlös nach Steuer, Store-Gebühr und Erstattungen den Kosten für Gewinnung, Gratis-Checks, Wiederholungen, KI, Support und Pflege gegenüberstellen. Entscheidend ist, wie viele bezahlte Monate die Kosten tatsächlich decken – nicht der Anteil der Nutzer, die einmal kaufen.
- **Eine Auswahlregel für das Portfolio** (`docs/MESSLATTE.md`, „Punktzahl“): Welche der 30 Ideen bekommt den nächsten Euro? Vor jedem Ausbau Nachfrage, Risiko, erreichbare Zielgruppe und Kosten der nötigen Belege vergleichen. Ein günstiges Experiment darf auch mit „App nicht bauen“ enden.
- **Ein Datenverlust- und Löschtest** (`Apps/Haarbild/SOLL.md`, § 6 A16/A17): Was passiert bei Gerätewechsel, Deinstallation, Backup und Löschung? Ein PDF ersetzt keinen wiederherstellbaren Verlauf. Für Nutzer vor dem ersten mehrmonatigen Protokoll verständlich angeben, was wiederherstellbar ist und was nicht.
- **Ein praktikabler Messplan ohne heimliche Nutzungsüberwachung** (`docs/MESSLATTE.md`, „Im Markt bestätigt“): Herkunft und Nenner von Kauf-, Rückkehr- und Kündigungszahlen festlegen. Für lokale Verläufe beispielsweise eine freiwillige Testgruppe über mehrere Termine begleiten; aggregierte Store-Zahlen davon trennen.
- **Verantwortung nach dem Start** (`docs/MESSLATTE.md`, „Kennzahlen“; `Apps/Haarbild/SOLL.md`, „Nächste Runde“): Wer nimmt falsche Trendmeldungen entgegen, prüft sie und darf die Auswertung abschalten? Bei Änderungen am gemeinsamen Kern oder KI-Dienst zuerst wenige Apps neu prüfen; einen Rückweg zur reinen Fotodokumentation vorsehen.

## Was ich streichen würde

- **Die Dezimalnote im Kopf von `Apps/Haarbild/SOLL.md`.** Dort gehören Build, Prüfstand, unbelegte Kernbehauptung und vollständige Sperrliste hin.
- **„Erfüllt (Anweisung)“ in § 3 P5 und § 5 F2.** Ein Prompt ist eine Bauvorgabe, kein Ergebnisprotokoll.
- **Abzeichen, Serien und tägliches Abhaken als Standard aus § 7.** Bei einem Vierwochenprodukt zählt die nächste brauchbare Aufnahme, nicht das häufige Öffnen der App.
- **Die Pflicht zu einem Pflegetipp in § 5 F4 und § 6 A14.** Wenn das Foto keine Handlung begründet, soll die App nichts empfehlen. „Nächster Vergleich am …“ genügt.
- **Die zweite 100-Punkte-Zahl in `docs/MESSLATTE.md`, „Erlebnis-Zahl“.** Stattdessen die Ergebnisse getrennt zeigen: Schaffen Nutzer das Folgefoto? Erhalten sie einen zutreffenden Vergleich? Verstehen sie dessen Grenzen? Kommen sie wieder und zahlen sie? Keine dieser Antworten wird besser, wenn man sie mittelt.
