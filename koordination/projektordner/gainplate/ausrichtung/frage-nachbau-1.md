# Gegenlesen: frage-nachbau-1

Stand: 2026-12-04 19:27 UTC · Modell: gpt-6.2-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/frage-nachbau-1-auftrag.md · geschätzte Kosten: 0.17 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## Kurzurteil in fünf Sätzen

Der Inhaber hat das Symptom richtig erkannt, aber die falsche Reparatur gewählt: Es fehlt nicht an einer Leit-App, sondern an einem verbindlichen Hauptablauf.  
Cal AI als Referenz spart Recherche; Cal AI als Bauplan spart Entscheidungen nur scheinbar und verlagert sie in teure Nacharbeit.  
Der erste Build muss bereits einen eigenen Grund zur Wiederkehr haben: Eine Mahlzeit lässt sich schnell schätzen, bei einem erkennbaren Fehler korrigieren und verlässlich ins Tagebuch übernehmen.  
Ich würde auf der geprüften vorhandenen Logik eine schmale Oberfläche neu bauen, statt 52.000 Zeilen wegzuwerfen oder jeden bestehenden Bildschirm aufzuräumen.  
Über Weihnachten sollte der Inhaber diesen einen Ablauf auf echten iPhones testen; Januar ist ein möglicher Startmonat, kein Freigabekriterium.

## 1. Diagnose

**Wissensstand:** *Sicher aus dem Auftrag* sind der breite Funktionsumfang und das Urteil des Inhabers beim Durchklicken; ich habe weder Build noch Quellcode geprüft. *Aus dem Gedächtnis* stammen die unten genannten Rechts- und Review-Grundsätze, ohne Live-Abgleich zum 4.12.2026. Ursachen, Risikostufen und Aufwand sind *meine Einschätzung*; alle Zeitangaben sind Schätzungen. Marktführerschaft, Umsatz und Eigentümerwechsel von Cal AI sind hier nicht verifiziert und für die Entscheidung nicht nötig.

Das Kernproblem ist **Funktionsauswahl ohne Entscheidung über den täglichen Gebrauch**. Ein adaptives Ernährungsprogramm kann ein gutes Produkt sein, ebenso ein schneller Fotozähler. Das erste braucht verlässliche Verlaufsdaten und regelmäßige Auswertung; das zweite muss beim Mittagessen in Sekunden nützlich sein. Setzt man beides gleichrangig auf die Startseite, weiß der Nutzer nicht, ob er jetzt ein Essen erfassen, einen Plan befolgen oder eine Auswertung lesen soll. Ruhige Farben lösen diesen Konflikt nicht.

| Vermutete Ursache | Was tatsächlich fehlt |
|---|---|
| „Zu viele Konkurrenten“ | Mehrere Quellen sind für Recherche sinnvoll. Es fehlt die Regel, nach der auch eine gute Konkurrenzfunktion **draußen bleibt**. |
| Fehlende Leit-App oder Bildschirmliste | Ein Inventar hätte Doppelungen gezeigt. Entscheidend ist aber ein **eigenes** Inventar: Wozu kommt der Nutzer hierher, was kann er tun, wohin gelangt er danach, was passiert bei einem Fehler? |
| Zu viele Mitentscheider | Agenten dürfen Varianten vorschlagen. Nur der Inhaber entscheidet über Zweck, Umfang und Abnahme. Eine Sprachnachricht ist noch keine Freigabe. |
| Funktionsmenge vor Ablauf | Der erste kritische Durchlauf kam laut Auftrag erst nach erheblichem Bauaufwand. „Foto, Korrektur und Tagebuch vorhanden“ ist kein Beleg dafür, dass **dieselbe Mahlzeit** fehlerfrei durch alle drei läuft. |

„Abnehmen, halten, aufbauen“ ist dabei nicht zwingend zu breit: Drei Ziele können denselben Erfassungsvorgang nutzen. Zu breit wird es, wenn jedes Ziel schon in Version eins ein eigenes Programm verlangt.

## 2. Bewertung des Vorschlags (Tabelle: besser / schlechter)

*Einschätzung gegenüber dem bisherigen Vorgehen:*

| Kriterium | Besser durch eine Leit-App | Schlechter beim fast vollständigen Nachbau |
|---|---|---|
| Tempo | Sichtbare Beispiele beenden Diskussionen über Standardvorgänge wie Suche oder Bearbeiten. | Erst Nachbauen, dann Umbauen erzeugt zwei Durchgänge. „Nur 10–20 andere Funktionen“ ist für einen Einzelunternehmer bereits eine zweite Wunschliste. |
| Qualität | Eine zusammenhängende Referenz macht Übergänge verständlicher als Ausschnitte aus fünf Apps. | Ein Video zeigt den Erfolgsfall, nicht Datenqualität, Speicherfehler, abgelehnte Kamerarechte oder eine Wiederherstellung des Abos. Gerade dort entscheidet sich, ob die App funktioniert. |
| Planbarkeit für Agenten | Kleine sichtbare Ergebnisse lassen sich gut beauftragen und vergleichen. | „Wie Cal AI, aber anders“ hat kein eindeutiges Abnahmekriterium. Ein Agent kann die Ansicht perfekt treffen und beim erneuten Öffnen die korrigierte Portion verlieren. |
| Nutzerbindung | Vertraute Standardbedienung senkt die Lernhürde. | Ein langer Fragebogen und eine frühe Bezahlschranke können den ersten Nutzen verzögern. Eine Probeaktivierung ist keine Bindung. Der Umsatz des Vorbilds verrät nicht, welcher Bildschirm Nutzer hält. |

## 3. Risiken (Tabelle: darf ähnlich sein / nie ähnlich)

*Rechtsgrundsätze aus dem Gedächtnis; Risikoeinstufung ist meine Einschätzung, keine Rechtsberatung.* „Nie ähnlich“ ist als Rechtsregel falsch: Ähnlichkeit allein ist nicht verboten. Die rechte Spalte ist eine **interne rote Linie** für dieses Projekt.

| Bereich | Darf ähnlich sein | Nie ähnlich **nachbauen** bzw. nicht übernehmen |
|---|---|---|
| **Apple 4.1 – Copycats** | Aufgabe und üblicher Ablauf: Foto aufnehmen, Schätzung prüfen, speichern; native iOS-Bedienelemente. | Das erkennbare Gesamtpaket aus Fragefolge, Tier-Temposchieber, Vergleichsgrafik, Lade-Checkliste und anschließender gleich inszenierter Bezahlseite. Neue Farben machen daraus kein eigenes Produkt. |
| **Apple 4.3 – Spam** | Gemeinsamer technischer Kern für Produkte mit tatsächlich anderem Nutzen. | 27 Store-Einträge allein dadurch rechtfertigen, dass dieselbe Kamera eine andere Frage an die KI stellt. Wenn Eingabe, Ergebnis und nächste Handlung fast gleich sind, zuerst **eine** App mit mehreren Modi prüfen. |
| **Apple 5.2 / Urheber-, Marken- und weitere Schutzrechte** | Eigenständig implementierte Funktionen, übliche Begriffe wie „Tagebuch“, eigene oder passend lizenzierte Inhalte. | Fremden Code, individuelle Texte, Grafiken, Screenshots oder Datenbestände ohne geklärte Rechte verwenden; Namen oder Icons wählen, die eine offizielle Verbindung nahelegen. Eine öffentliche Aufnahme ist keine Nutzungslizenz. |
| **UWG § 4 Nr. 3** | Dieselbe Kundenaufgabe mit eigenem Auftritt lösen. Auch ein ähnlicher Ablauf ist nicht automatisch unlauter. | Bei einem Produkt mit wettbewerblicher Eigenart prägende Merkmale so bündeln, dass vermeidbare Herkunftstäuschung oder unangemessene Rufausnutzung naheliegt. Maßgeblich ist der Einzelfall, nicht die Zahl ausgetauschter Bilder. |

**Gefahrenschwelle:** Es gibt keine belastbare Prozentgrenze. Ein Kalorienring allein ist ein schwaches Warnsignal. Kann ein unabhängiger Tester dagegen ohne Logo die nächsten drei ungewöhnlichen Ansichten aus Cal AI vorhersagen, ist das für mich ein **Baustopp**, kein juristischer Test. Apple kann einen Nachbau ablehnen, ohne dass ein Gericht eine Rechtsverletzung festgestellt hat; auch spätere Updates werden geprüft. Vor Einreichung die dann gültigen [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) abgleichen.

**Ruf und Schritt 2:** „Cal-AI-Klon“ ist als Bewertung auch bei rechtlich zulässiger Ähnlichkeit plausibel und gibt Kunden keinen Wechselgrund. Das Risiko, dass Schritt 2 ausfällt, schätze ich **hoch** ein: Sobald der Nachbau läuft, konkurriert seine Überarbeitung mit Fehlerbehebung, Starttermin und App Nummer zwei. Deshalb darf Eigenständigkeit kein späteres Arbeitspaket sein.

## 4. Bessere Fassung

**Schritt 1: Aufgaben vergleichen, einen eigenen vollständigen Ablauf bauen.** Aus dem Konkurrenzvideo eine neutrale Liste erstellen: „Ziel festlegen“, „Mahlzeit erfassen“, „Schätzung korrigieren“, „Tagesstand prüfen“. Nicht übernehmen: Bildschirmfolge, Wortlaut und visuelle Inszenierung. Zu jeder Aufgabe entscheidet der Inhaber: **jetzt, später oder nie**. „Das Vorbild hat es“ ist keine Begründung.

Für diese App lautet die erste Produkthypothese: **Wer im DACH-Alltag per Foto protokolliert, bleibt eher dabei, wenn eine falsche Portion leicht zu entdecken und zu ändern ist.** Das ist kein erwiesener Vorteil. Es ist eine überprüfbare Entscheidung, die den Bau lenkt:

| Zustand | Verbindliche Entscheidung für Build eins |
|---|---|
| Heute | Primäre Handlung: Mahlzeit erfassen. Ziele abnehmen, halten und aufbauen ändern den Zielwert, nicht die Navigation. |
| Fotoergebnis | Erkannte Lebensmittel und Portionen als **Schätzung** zeigen. Falschen Bestandteil ändern oder entfernen; bei unbrauchbarem Foto manuell fortfahren. |
| Gespeichert | Eine Mahlzeit, ein Tagebucheintrag, entsprechend geänderter Tagesstand. Erneutes Öffnen zeigt die korrigierten Werte. |
| Aboentscheidung | Eigenen Zeitpunkt festlegen, nicht den der Referenz erben. Preis, Abrechnungszeitraum und gegebenenfalls Probeende samt Folgepreis verständlich zeigen; Kaufen und Wiederherstellen testen. |

**Schritt 2: Am Gerät prüfen und streichen, nicht „entfremden“.** Bekannte sollen ohne Anleitung eine reale Mahlzeit erfassen, eine falsche Menge ändern und den Eintrag später wiederfinden. Über mehrere Tage getrennt beobachten: Wer schafft den ersten Eintrag? Wer kehrt ohne Erinnerung zurück? Was verhindert den nächsten Eintrag? Der kleine Bekanntenkreis findet Bedienfehler; er belegt weder Marktnachfrage noch langfristige Bindung.

**Einreichung erst nach diesem Prüfschritt:** eigenständiger Ablauf erkennbar, Kernaufgaben bestanden, Datenverarbeitung und Rechte geklärt, Abo getestet. Keine Klon-Zwischenfassung veröffentlichen.

## 5. Umgang mit der vorhandenen App

**Entscheidung: Oberfläche neu auf geprüfter Logik.** Ein Komplettneubau vernichtet möglicherweise funktionierende Arbeit; flächiges Aufräumen bindet Zeit an Bildschirme, die niemand braucht. Zuerst den heutigen Stand sichern und einen dünnen Durchstich bauen: **Foto → Korrektur → Speicherung → Tageswert → Neustart**. Erst dieser Test zeigt, ob sich die vorhandene Logik tatsächlich von der alten Oberfläche trennen lässt.

| Schicht | Entscheidung |
|---|---|
| **1 – Startprodukt** | Kamera, Schätzung, manuelle Korrektur und Ersatz-Eingabe, Tagebuch, Tagesziel, knappe Einrichtung und Aboverwaltung. Datenmodell, Speicherung, Berechnungen, Kaufstatus und Designbausteine nur nach Prüfung wiederverwenden. Datenschutz, verständlicher Umgang mit KI-Fotos und grundlegender Schutz vor schädlichen Zielvorgaben gehören **jetzt** hinein. |
| **2 – nach beobachtetem Bedarf** | Barcode und lokale Produktsuche, wenn wiederkehrende verpackte Lebensmittel im Test bremsen; danach gegebenenfalls gespeicherte Mahlzeiten, Rezepte, Gewichtsverlauf oder adaptiver Verbrauch. Nicht als Paket aktivieren. |
| **3 – parken, ohne Lieferzusage** | Mikronährstoffe, Wochenbudget, Essenspläne, Health, Uhr, Widgets und umfangreiche Berichte. Einen „Arztbericht“ nicht ohne gesonderte Prüfung von Zweck, Aussagekraft und Erwartungen anbieten. |
| **Aus dem aktiven Produkt entfernen** | Doppelte Eingabewege ohne eigenen Zweck, konkurrierende Startseiten, dekorative Ladefolgen und unverständliche Menüpunkte. Serien und Abzeichen streichen, solange kein konkreter Nutzerbedarf erkennbar ist. Archivieren genügt; kein Löschprojekt starten. |

**Aufwandsschätzung:** Arbeitstage eines koordinierten KI-Bauteams **mit täglicher Abnahme durch den Inhaber**, nicht addierte Agentenstunden: 2–3 Tage für Bestandsprüfung und Durchstich, 4–7 für die schmale Oberfläche, 3–5 für Integration, Geräteprüfung und Fehlerbehebung. **Insgesamt 9–15 Arbeitstage bis zu einem brauchbaren Testbuild**, falls Kamera, Speicherung und Berechnung tragfähig sind. Ein grüner CI-Build ersetzt keinen Test auf dem iPhone. Scheitert schon der Durchstich an enger Kopplung, Aufwand neu schätzen statt parallel weitere Ansichten bauen zu lassen.

**Weihnachten:** Der untere Teil der Spanne erlaubt einen begrenzten Test; Verteilung auf die Geräte früh erproben und bei externem TestFlight-Test mögliche Prüfzeit einplanen. Bei Verzug den Umfang des Tests verkleinern, nicht die Prüfung der gespeicherten Daten. **Januar:** Für Auswertung, Korrekturen, Kauf-/Wiederherstellungstests, Datenschutzangaben und Store-Unterlagen schätze ich weitere **5–10 Arbeitstage**, zuzüglich unplanbarer Review-Zeit. Bei verlorenen Einträgen, unklarer Fotoverarbeitung oder fehlerhaftem Kaufstatus nicht starten.

## 6. Regel für alle Apps

**Ja zur Referenzanalyse, nein zum Nachbau als Familienregel.**

1. Vor Baubeginn einen Satz freigeben: „Für wen führt welche Eingabe zu welchem nützlichen Ergebnis und welcher nächsten Handlung?“
2. Eine Leit-App für den Vergleich wählen, **nicht** als Spezifikation. Weitere Referenzen nur für eine benannte offene Frage heranziehen.
3. Aus Videos ein Aufgabeninventar erstellen; anschließend ein eigenes Bildschirminventar mit Zweck, Hauptaktion, Ergebnis und Fehlerfall schreiben.
4. Nur einen wiederkehrenden Hauptablauf freigeben. Jede Zusatzfunktion braucht einen benannten Nutzerbedarf; nicht die Abweichung vom Konkurrenten ist begründungspflichtig, sondern der zusätzliche Bau.
5. Eigene Gestaltung, Texte, Datenrechte und fachliche Qualitätskriterien ab dem ersten Build festlegen.
6. Agenten bauen jeweils einen vollständigen Vorgang. Der Inhaber nimmt ihn auf einem echten Gerät ab, bevor der nächste beginnt.
7. Vor jeder weiteren Familien-App prüfen: Unterscheiden sich Nutzungssituation, Ergebnis und Folgehandlung ausreichend für ein eigenes Produkt? Wenn nein, zusammenlegen oder streichen.
8. Erst veröffentlichen, wenn Kernablauf, Fehlerfälle, Käufe und Datenschutz geprüft sind. Kein Start allein wegen Kalender oder fertiger Code-Menge.

## 7. Rückmeldung des Inhabers

1. **Ein Ticket pro Beobachtung:** Build, Gerät, Bildschirm, Aufgabe, Handlung, Ist, Soll. Beispiel: „Portion von 200 auf 120 g geändert; nach Neustart stehen wieder 200 g. Erwartet: 120 g und entsprechend korrigierter Tageswert.“
2. **Beleg anhängen:** markierter Screenshot für ein sichtbares Problem, kurzer Clip für einen Ablauf. Sprache darf Rohmaterial sein; gebaut wird erst nach schriftlicher Bestätigung des Tickets.
3. **Priorität entscheiden:** „blockiert Test/Start“, „stört Kernaufgabe“ oder „Idee für später“. Ideen ändern keinen laufenden Auftrag.
4. **Widersprüche selbst auflösen:** Agenten dürfen Optionen nennen; der Inhaber wählt eine und hält die verworfene Alternative knapp fest.
5. **Am Gerät erneut prüfen:** „Erledigt“ heißt, dass der Inhaber denselben Fall im neuen Build erfolgreich wiederholt hat – nicht, dass ein Agent eine Änderung meldet.
