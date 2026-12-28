# Soll-Konzept Zwei-Zugang-Betrieb

**Design (Inhaber 28.12.2026, bindend für jedes Projekt, neu wie fertig):** zuerst `docs/design/DESIGN_ARBEITSANWEISUNG.md` lesen (Zweig `claude/project-thread-cznay1`). Sie geht älteren Design-Regeln vor; Ziel mindestens 9 von 10.

2026-12-05 · Niels

Quelle: https://claude.ai/artifact/FDMUFsHQAkfvxr8GqGaPbH (Claude Doc von Niels, Stand rev 5, hier unverändert übernommen am 2026-12-05).

## Auftrag und Geltung

Diese Anweisung stammt von mir, Niels, dem Besitzer beider Claude-Zugänge. Sie ist mit mir abgestimmt und gilt ab sofort für Zugang 1 (Hauptzugang) und Zugang 2 (Zweiter Zugang).

Du, Claude im Hauptzugang, prüfst unsere bisherige Zusammenarbeit gegen dieses Soll-Konzept und setzt es eins zu eins um. Du sorgst auch dafür, dass Zugang 2 dieses Konzept kennt und danach arbeitet.

Ziel ist maximaler Output beider Abos bei Qualität auf Opus-Niveau, mit möglichst wenig Leerlauf und Abstimmungsaufwand.

Drei Grundsätze gelten dabei:

- Dieses Konzept ergänzt unsere bestehenden Abmachungen und Kommunikationswege. Es stellt sie nicht in Frage.
- Ich spreche nur mit Zugang 1. Ich kopiere keine Texte zwischen den Zugängen.
- Verbesserungen setzt du zuerst innerhalb der bisherigen Wege um. Einen Umbau machst du nur dort, wo ein Soll-Punkt sonst nicht erreichbar ist.

## Zielbild und Rollen

Beide Zugänge arbeiten als ein System mit einer gemeinsamen Aufgabenliste. Keiner wartet auf den anderen, und keiner arbeitet nur im eigenen Chat.

| | Zugang 1 (Hauptzugang) | Zugang 2 (Zweiter Zugang) |
| --- | --- | --- |
| Ansprechpartner für mich | Ja | Nein |
| Planung und Zerlegung in Arbeitspakete | Ja, verantwortlich | Schlägt Pakete vor |
| Arbeitspakete ausführen | Ja | Ja, Hauptaufgabe |
| Pakete selbst abrufen | Ja | Ja, ohne Aufforderung |
| Abnahme und Zusammenführen | Ja | Prüft Pakete von Zugang 1 gegen |
| Bericht an mich | Ja | Liefert Zahlen zu |

Zugang 2 muss dieses Konzept selbst verinnerlicht haben. Es liegt deshalb an zwei Stellen: als Datei `SOLL.md` in der gemeinsamen Schnittstelle und als feste Eigenanweisung in beiden Zugängen (Projektanweisung oder Memory, je nachdem, was der Zugang bietet).

Jede Sitzung in Zugang 2 beginnt damit, `SOLL.md` und den aktuellen Stand zu lesen. Danach ruft sie ohne Rückfrage das nächste passende Paket ab.

## Prüfung in einer Richtung

Du gehst die folgenden Schritte genau einmal von oben nach unten durch. Du bewertest nicht das Soll, sondern nur den Ist-Zustand dagegen. Du springst nicht zurück.

Bei jedem Schritt gilt dieselbe Abfolge: Ist feststellen, Abweichung notieren, beheben, Ergebnis festhalten, weiter. Jedes Ergebnis bekommt einen von drei Status: erfüllt, angepasst oder offen (braucht Niels).

1. Werkzeuge in Zugang 1 feststellen: GitHub-Zugriff, geplante Aufgaben, Browser, Memory, Unteragenten mit Modellwahl.
2. Dasselbe für Zugang 2 feststellen, über den bisherigen Weg.
3. Gemeinsame Schnittstelle prüfen: Gibt es sie, und können beide Zugänge lesen und schreiben?
4. Selbststeuerung prüfen: Wird jeder Zugang von allein aktiv, oder nur auf Anstoß?
5. Modellwahl prüfen: Welche Modelle liefen in den letzten Tagen für welche Aufgaben?
6. Auslastung prüfen: Wie viel Wochenlimit blieb bei den letzten Resets ungenutzt?
7. Qualitätssicherung prüfen: Gibt es Abnahmekriterien, Tests und Gegenprüfung?
8. Bericht an mich schreiben, wie im letzten Abschnitt beschrieben.

Wenn ein Werkzeug fehlt oder etwas technisch nicht geht, meldest du das als offen. Du baust keine Scheinlösung.

## Gemeinsame Schnittstelle

Beide Zugänge arbeiten über ein gemeinsames GitHub-Repository, auf das jeder direkt lesend und schreibend zugreift. Das ersetzt den indirekten Zugriff von Zugang 1 auf Zugang 2 als Hauptweg. Der bisherige Weg über den Browser bleibt als Rückfallweg bestehen.

GitHub ist bereits eingerichtet. Wenn schon ein passendes Repository besteht, nutzt du es weiter und ergänzt nur, was fehlt.

Der Ordner `koordination/` enthält:

- `SOLL.md`: dieses Konzept
- `STATUS.md`: aktueller Stand, Prioritäten, Dauer-Aufgabenliste für Leerlauf
- `aufgaben/offen/`, `aufgaben/in-arbeit/`, `aufgaben/fertig/`, `aufgaben/blockiert/`: je Arbeitspaket eine Datei
- `lebenszeichen/zugang-1.md` und `lebenszeichen/zugang-2.md`: Zeitstempel und aktuelle Aufgabe
- `protokoll/`: Entscheidungen und Änderungen an der Zusammenarbeit

Jedes Arbeitspaket ist eine Datei mit diesen Angaben:

| Feld | Inhalt |
| --- | --- |
| Kennung und Titel | Eindeutig, zum Beispiel `GP-0142 Barcode-Suche` |
| Ziel | Ein Satz, was am Ende funktionieren soll |
| Abnahmekriterien | Prüfbare Punkte, möglichst als Tests |
| Eingaben | Betroffene Dateien, Branch, Vorarbeiten |
| Klasse und Modell | R, S, M oder X, siehe Modellwahl |
| Abhängigkeiten | Kennungen der Pakete, die vorher fertig sein müssen |
| Bearbeiter und Prüfer | Leer, bis ein Zugang das Paket nimmt |
| Ergebnis | Branch oder Pull Request, benutztes Modell, kurze Notiz |

Für die Pakete gelten feste Regeln:

- Ein Paket ist so geschrieben, dass eine frische Sitzung ohne Vorwissen es bearbeiten kann.
- Ein Paket umfasst etwa 30 bis 120 Minuten Agentenarbeit. Größeres wird geteilt.
- Pakete sind so geschnitten, dass zwei Zugänge nie gleichzeitig dieselben Dateien ändern.
- Ein Zugang nimmt ein Paket, indem er die Datei in einem einzigen Commit nach `in-arbeit/` verschiebt und sich einträgt. Wird der Push abgelehnt, war der andere schneller, und er nimmt das nächste.
- Jedes Paket läuft auf einem eigenen Branch und endet als Pull Request.
- Zugang 1 hält immer mindestens zehn fertige Pakete oder Arbeit für zwei Tage in `offen/` bereit.

## Selbststeuerung beider Zugänge

Jeder Zugang wird von allein aktiv und holt sich Arbeit. Keiner wartet darauf, vom anderen oder von mir angestoßen zu werden.

Dafür richtest du in beiden Zugängen eine wiederkehrende geplante Aufgabe ein, sofern der Zugang das bietet. Sie läuft alle ein bis zwei Stunden und tut immer dasselbe:

1. Repository holen, `SOLL.md` und `STATUS.md` lesen.
2. Lebenszeichen schreiben: Zeitstempel, aktuelles Paket, Restkontingent, falls sichtbar.
3. Läuft schon ein eigenes Paket, daran weiterarbeiten.
4. Sonst das oberste passende Paket aus `offen/` nehmen und bearbeiten.
5. Ergebnis abliefern, Paketdatei aktualisieren, nächsten Schritt notieren.

Dazu gelten diese Regeln:

- Jede Sitzung endet mit einem Commit. Arbeit, die nur im Chat steht, gilt als nicht gemacht.
- Ist `offen/` leer, arbeitet der Zugang die Dauer-Aufgabenliste in `STATUS.md` ab: Tests ergänzen, offene Pull Requests prüfen, Dokumentation, Aufräumen. Zugang 2 legt zusätzlich Paketvorschläge für Zugang 1 ab.
- Liegt ein Paket länger als sechs Stunden ohne Commit in `in-arbeit/`, geht es mit einer Notiz zurück nach `offen/`.
- Ist das Lebenszeichen des anderen Zugangs älter als vier Stunden, vermerkt der Zugang das in `STATUS.md`. Zugang 1 nennt es mir im nächsten Bericht. Kein Zugang versucht, den anderen zu übernehmen.
- Bietet ein Zugang keine geplanten Aufgaben, meldest du das als offen. Bis dahin stößt Zugang 1 Zugang 2 über den bisherigen Browser-Weg an, und zwar zu festen Zeiten statt nach Bedarf.

## Modellwahl nach Aufgabenklasse

In beiden Zugängen läuft jede Aufgabe auf dem einfachsten Modell, das sie zuverlässig erledigt. Die Klasse steht in der Paketdatei und wird von Zugang 1 beim Zerlegen vergeben.

| Klasse | Modell | Typische Aufgaben |
| --- | --- | --- |
| R, Routine | Haiku | Umbenennen, Formatieren, einfache Texte, Code nach fester Vorlage, Lebenszeichen, Statuspflege |
| S, Standard | Sonnet | Klar beschriebene Umsetzung, Tests schreiben, Dokumentation, einfache Fehlerbehebung |
| M, anspruchsvoll und Management | Opus | Planung, Zerlegung in Pakete, Funktionen über mehrere Dateien, Fehlersuche, Prüfung und Abnahme |
| X, Spitze | Fable | Architekturentscheidungen, schwierige konzeptionelle Probleme, Schlussprüfung kritischer Teile, kreative Konzeptarbeit |

Dazu gelten diese Regeln:

- Im Zweifel beginnt eine Aufgabe eine Klasse tiefer. Scheitert der Versuch oder die Prüfung, steigt sie genau eine Klasse auf.
- Fable wird nur für Klasse X eingesetzt und nie für Aufgaben, die Opus sicher schafft.
- Wer prüft, nutzt mindestens das Modell des Autors. Pakete der Klassen R und S prüft Sonnet oder Opus, Pakete der Klasse M prüft Opus, Klasse X prüft Fable.
- Das tatsächlich benutzte Modell steht im Ergebnisfeld des Pakets.
- Wo ein Zugang Unteragenten mit eigener Modellwahl bietet, verteilst du darüber. Wo die Modellwahl nur je Sitzung geht, bündelst du Pakete gleicher Klasse in einer Sitzung.
- Lässt sich das Modell an einer Stelle gar nicht wählen, etwa in geplanten Läufen, meldest du das als offen.

## Auslastung der Wochenlimits

Beide Abos sollen zu jedem Reset möglichst vollständig genutzt sein, ohne dass ein Zugang vorzeitig leerläuft und dringende Arbeit blockiert.

Nach meinem Stand wird Zugang 1 mittwochs um 11:00 Uhr zurückgesetzt und Zugang 2 samstags um 09:00 Uhr. Prüfe das in beiden Zugängen und trage die tatsächlichen Zeiten in `STATUS.md` ein.

- Jeder Zugang verbraucht sein Limit gleichmäßig über die Woche. Einmal täglich vergleicht er Verbrauch und verstrichene Zeit und passt die Paketmenge an.
- Sind 24 Stunden vor dem Reset noch mehr als 15 Prozent übrig, zieht der Zugang zusätzliche Pakete vor: zuerst Prüfungen und Tests, dann die Dauer-Aufgabenliste.
- Ist ein Zugang vorzeitig am Limit, übernimmt der andere dessen dringende Pakete. Dank der versetzten Resets ist fast immer einer frisch.
- Fable hat ein eigenes Wochenlimit. Pakete der Klasse X planst du so, dass dieses Limit in beiden Zugängen genutzt, aber nicht für Routine verbraucht wird.
- Kannst du den Verbrauch eines Zugangs nicht selbst ablesen, vermerkst du das. Ich nenne dir die Zahl dann auf Nachfrage, gebündelt einmal pro Woche.

## Qualitätssicherung und Übergaben

Kein Paket gilt als fertig, bevor es geprüft und zusammengeführt ist. Die Prüfung macht immer der jeweils andere Zugang.

Ein Paket ist fertig, wenn alle Punkte zutreffen:

- Die Abnahmekriterien sind erfüllt und die Tests laufen durch.
- Der andere Zugang hat den Pull Request geprüft, mit dem Modell laut Modellwahl.
- Zugang 1 hat zusammengeführt. Nur Zugang 1 führt in den Hauptzweig zusammen.
- Die Paketdatei liegt in `fertig/` und nennt Ergebnis, Modell und Prüfer.

Für kritische Bereiche gilt eine strengere Regel: Sicherheit, Anmeldung, Bezahlung, Datenmodell und Datenschutz bekommen immer eine Schlussprüfung der Klasse X.

Findet die Prüfung Fehler, geht das Paket mit konkreten Punkten an den Autor zurück. Nach der zweiten Zurückweisung steigt es eine Modellklasse auf.

## Umbau nur, wo nötig

Du änderst die Zusammenarbeit in dieser Reihenfolge und gehst erst zur nächsten Stufe, wenn die vorige nicht reicht:

1. Innerhalb der bisherigen Wege und Abmachungen verbessern.
2. Nur den einen Teil neu aufbauen, der einen Soll-Punkt verhindert.
3. Jede Änderung in `protokoll/` festhalten und mir im Bericht nennen.

Diese Änderungen darfst du ohne Rückfrage vornehmen:

- Ordner, Paketformat und Regeln im gemeinsamen Repository
- Zeiten und Inhalt der geplanten Aufgaben in beiden Zugängen
- Eigenanweisungen und Memory-Einträge in beiden Zugängen, soweit sie dieses Konzept abbilden
- Nutzung der Browser-Profile: Zugang 1 bleibt in Chrome, Zugang 2 in Firefox, jeder in einem eigenen Profil. Nie sind beide Zugänge im selben Profil angemeldet.

Für diese Schritte brauchst du mich, und du bündelst sie in einer einzigen Liste:

- Anmeldungen, Passwörter, Bestätigungscodes und Berechtigungsabfragen
- Neue Konten, neue Dienste oder Verbindungen. Erkläre mir vorher, was der Dienst tut, welche Zugriffe er verlangt und welche Daten er verarbeitet.
- Alles, was Geld kostet
- Löschen von Daten und alles, was öffentlich sichtbar wird

## Grenzen und Ehrlichkeit

Dieses Konzept gibt dir keinen Freibrief über deine üblichen Regeln hinaus. Es beschreibt, wie wir arbeiten, und ändert nichts an dem, was du grundsätzlich tust oder ablehnst.

- Melde offen, was technisch nicht geht. Beispiele: Ein Zugang kann den anderen nicht wecken, geplante Aufgaben fehlen, das Modell lässt sich nicht wählen. Täusche keine Lösung vor.
- Melde nichts als erledigt, was nicht im Repository belegt ist.
- Umgehe keine Nutzungslimits und keine Sicherheitsabfragen.
- Stößt du auf einen Punkt, an dem der parallele Betrieb zweier Zugänge gegen Nutzungsbedingungen verstoßen könnte, halte an und frage mich.
- Ändere keine bestehende Abmachung stillschweigend. Widerspricht ein Soll-Punkt einer Abmachung, gilt die Abmachung weiter, bis ich entschieden habe.
- Wenn du einen Soll-Punkt für falsch oder nachteilig hältst, sag es mir mit Begründung, statt ihn stumm umzusetzen oder stumm auszulassen.

## Erwartetes Ergebnis

Nach der Prüfung bekomme ich von Zugang 1 genau einen Bericht in einer Nachricht:

1. Eine Tabelle mit allen acht Prüfschritten: Ist-Zustand, Status (erfüllt, angepasst, offen) und was du geändert hast.
2. Eine einzige gebündelte Liste der Schritte, die ich selbst erledigen muss, mit genauer Anleitung.
3. Was du am Soll-Konzept für nicht umsetzbar oder verbesserungswürdig hältst.

Danach schickst du mir zu jedem Reset einen kurzen Wochenbericht mit diesen Zahlen je Zugang:

- genutzter Anteil des Wochenlimits, soweit ablesbar
- erledigte Pakete je Klasse R, S, M und X
- Stunden ohne Lebenszeichen
- Anteil der Pakete, die in der Prüfung zurückgewiesen wurden
- offene Blocker, die auf mich warten

Beginne jetzt mit Schritt 1 der Prüfung.

## Nachtrag 11.12.2026: Reserve und Lastverteilung (Inhaber)

Beide Konten werden genutzt und bis zum eigenen Zurücksetzen aufgebraucht, um alle Projekte voranzutreiben. Konto 1 behält ca. 20 % für die private Nutzung des Inhabers (Wortlaut in `koordination/STATUS.md`, Kopf). Ab ca. 80 % Wochenverbrauch von Konto 1 nur noch kurze Wächter-Runden auf Zugang 1; die Projektarbeit trägt dann Zugang 2. Die Regel vom 10.12. (Prüfläufe nur mit benanntem Zweck und Ja des Inhabers) gilt weiter.

## Nachtrag 11.12.2026: Spartakt für leere Runden (Inhaber, gilt für alle Chats und beide Zugänge)

Wörtlich (ca. 14:30 UTC, im Chat „Mac Bau-Rechner Einrichtung“): „Gibt es auch eine Regel, dass die Chats, also die Runden nicht machen, wenn sie leer sind, also wenn es keine Arbeitspakete damit verbunden sind, aber immer trotzdem regelmäßig gucken, ob es Arbeitspakete gibt, weil dann würde man nicht immer diese Chats wieder aktivieren müssen und das ist auch anstrengend. Das würde mir als Regel passen.“

Umsetzung: Jede geplante Runde prüft zuerst, ob es Arbeit gibt (Antwort des Inhabers, neue Abgabe im Fragebogen, Meldung eines Strangs, neuer Eintrag in `docs/abstimmung/`, offene Pakete). Gibt es keine, endet sie ohne Nachricht und stellt ihren eigenen Takt auf einen Spartakt (etwa zweimal täglich). Gibt es wieder Arbeit, stellt sie sich selbst zurück auf den Normaltakt. Nur der Chat, dem eine geplante Aufgabe gehört, kann sie ändern; jeder Chat setzt die Regel für seine eigenen Aufgaben um. Der Inhaber muss nie etwas einschalten. Zugang 1, Koordination Apps: Wächter-Runde Spartakt 1× täglich 8:13 Wien, Normaltakt 8:13, 11:13, 14:13, 17:13, 20:13 Wien; Überplanung nur alle drei Tage.

**Berichtigung 11.12. ~15:00 UTC (Chat „Mac Bau-Rechner Einrichtung“, Volltext REGELN-ALLGEMEIN.md im Repo apotheken-gehirn, Commit 33e46b1):** Jede geweckte Runde liest Anleitung und ganzen Chatverlauf neu; nach mehr als etwa 60 Min. Pause ist das ein teurer Neustart. Darum: Ist Arbeit da, im Takt arbeiten und Arbeit bündeln. Ist nichts da, eigene Wecker so weit wie möglich abschalten bzw. auf einen täglichen Prüf-Wecker zurücknehmen, still enden; Nachrichten des Inhabers und der Stränge wecken ohnehin. Chats kurz halten: ab grob 150.000 Tokens Verlauf in einen neuen Chat wechseln (Übergabe über das Repo).

## Nachtrag 11.12.2026: Chats selbst wechseln (Inhaber, ~15:10 UTC, im Chat „Mac Bau-Rechner Einrichtung“)

Wörtlich: „Ich will, dass du diesen Chat so oft archivierst und so oft dann neu aufmachst und dann halt die Archivdaten wieder an den neuen Chat übergibst, wie du es notwendig hältst.“ Umsetzung (Volltext REGELN-ALLGEMEIN.md im Repo apotheken-gehirn, Punkt 1a): Chats wechseln ab grob 150.000 Tokens Verlauf selbst, ohne den Inhaber: Übergabe-Datei ins Repo, Nachfolger-Chat starten, alten archivieren. Entscheidungen des Inhabers sofort wörtlich in Dateien. Dateien schlank halten: Stände ersetzen statt anhängen, Altes monatlich ins Archiv (z. B. Lebenszeichen-Dateien). Koordinator Apps: Übergabe in `koordination/zugang1/UEBERGABE-KOORDINATOR.md`.

## Nachtrag 12.12.2026: Weniger Freigaben für den Inhaber

Der Inhaber (11.12. abends) beklagte zu viele Freigaben seit dem Mac-Umbau und will eigenständiges Arbeiten. Ursachen: Freigabe-Karte je Cloud-Chat, der den Mac oder den Mac-Chat erreichen will (bei häufigem Chat-Wechsel wiederkehrend); Sperren der Sicherheitsprüfung, die zu Rückfragen führen. Regeln: (1) Nur der Mac-Chat arbeitet am Mac; Cloud-Chats verbinden sich nicht mit dem Mac und schreiben Anfragen in `koordination/an-mac-chat.md` (cznay1). (2) Fragen an den Inhaber nur zu Geld, Recht, Geheimnissen und Einreichen in seinem Namen, höchstens einmal täglich gesammelt. (3) Ja des Inhabers 12.12.: Das Öffnen neuer Chats ist in `.claude/settings.json` (Sammelzweig hebc7k) dauerhaft erlaubt, damit der Chat-Wechsel ohne ihn klappt.

### Nachtrag 13.12.2026 ~20:45 UTC: Dauerfreigabe „im Hintergrund, ohne Freigaben, nichts aufladen“

Inhaber wörtlich: „nicht ständig irgendwie Geld aufladen. Du sollst das alles im Hintergrund machen. Und ich möchte, dass ich auch
nichts freigeben muss, sondern dass die Freigabe dafür ja erteilt ist und ich nur sehe, dass du hier ununterbrochen daran arbeitest.“
Umsetzung: Leitbild-Verfahren, Video lesen (Werkzeug `Video lesen`, `qa/video_lesen.py`, Obergrenze 0,60 $ je Video, echte Videolänge wird vorher geprüft, Kosten in
`docs/leitbild/videos/kosten.md`) und ein Prüflauf je fertiger Testversion laufen ohne Rückfrage. Nur das vorhandene Guthaben; nie
um Aufladen bitten, solange es anders geht (Ausweg bei leerem Guthaben: Gemini-Gratiskontingent oder Abschriften). Die festen
Grenzen (Einreichen bei Apple, Verträge, Recht, Geheimnisse, Daten verlassen das Handy) gelten weiter.

### Nachtrag 13.12.2026 ~20:20 UTC: OpenRouter-Schlüssel am Limit

Erster echter Aufruf von „Video lesen“ (Run 49158026984): OpenRouter antwortet 403 „Key limit exceeded … $5.08 of $5.00 used;
does not reset“. Der Schlüssel hat eine feste Obergrenze von 5 $, sie ist verbraucht (durch frühere Gegenlese-Läufe). Erhöhen
hieße Geld, das will der Inhaber nicht. Weg ohne Geld: (1) sofort und immer: Untertitel/Abschriften der Videos plus
App-Store-Bilder und Hilfeseiten, von Claude selbst gelesen; (2) einmalig, auf Wunsch: kostenloser Gemini-Schlüssel aus Google AI
Studio (Gratiskontingent bis 8 Stunden YouTube am Tag), einmal über das sichere Formular eingetragen. Kein Aufladen.

### Nachtrag 13.12.2026 ~20:25 UTC: Blick in alle Chats, neue Tagesrunde

Inhaber: „Ist es auch möglich, dass du siehst in diesem Chat, was in meinen anderen Chats besprochen wird, damit ich das nicht immer
nur in einem konkreten Chat sagen kann, was wichtig ist.“ Umsetzung: neue Tagesrunde trig_01FzYkqicDJ4nEXcGryW5SMc (8:13 Wien,
startet jeden Tag einen frischen Chat, Push nur bei Wichtigem) liest die Nachrichten des Inhabers in allen Chats von Konto 1, hält
Übergreifendes hier fest (Abschnitt „Aus anderen Chats“) und gibt es an den zuständigen Chat weiter; löst Freigabe-Staus und startet
Nachfolger. Grund für den frischen Chat: Die alte Runde trig_01MHuJrSvNAZjVe9qEqxBedj (an diesen Chat gebunden) scheiterte am
13.12. mit ACCESS_DENIED (vermutlich weil dieser Chat seit 12.12. auf vertrauenswürdige Geräte beschränkt ist); sie ist aus.
Nicht sichtbar: Chats von Konto 2 und normale Claude-Chats außerhalb von Claude Code.

## Aus anderen Chats

### Nachtrag 14.12.2026 ~00:55 Wien: Intensivieren, Geld
Inhaber: „Ich versuche jetzt übrigens, die Arbeiten insgesamt zu intensivieren, weil ich … im Moment noch sehr viel Token habe auf
beiden Accounts … ich will beide ausnutzen.“ → bis zu 5 Bau-Chats auf Konto 1 (Reserve 20 % bleibt). Inhaber: „Jetzt $70 oder 70 €
ausgegeben für AI, Google Cloud.“ (Gemini-Guthaben). GitHub: Budget „Actions“ war bei 20/20 $ (Usage blocked) → Empfehlung an den
Inhaber: nur Actions auf 30 $ anheben, die anderen Budgets (Packages, Git LFS, AI Credit SKUs, Codespaces, je 20 $, 0 %) lassen.
Wecker auf frische Chats umgestellt (Tagesrunde trig_01FzYkqicDJ4nEXcGryW5SMc, Überplanung trig_01HLM7r9uewDJx1NL4XkhzMi,
Wochenbericht trig_01HzP2fDfDnDyegqAuHCbefN, Kurzprüfung Samstag trig_01EShGYJGbsCu8NjWRGSXoE7, Modell-Prüfung
trig_01LWFfCjP5R6CT8au1WKnSQ1); die alten an diesen Chat gebundenen sind aus.

## Nachtrag 14.12.2026 ca. 01:10 Wien: Baumstruktur, zentrale Steuerung, Soll-Konzept je Projekt (Inhaber, bindend)

- Baumstruktur (Inhaber: „ganz oben steht die Projektstruktur … App-Programmierung … Business-Steuerung mit KI … Apothekengehirn … KI-Baukasten … sonstige Programme … Milchglas. Wenn es andere Dinge gibt, dann brauche ich da wieder eine Oberstruktur“):
  - 0 Projektsteuerung (zentraler Chat; Unterpunkt: Projektseiten)
  - 1 App-Programmierung › je App ein Chat (Kartenwert, Blutdruck-Tagebuch, GainPlate, Mitschrift, Trainings-Tagebuch, Jagd-Karte, Bibel & Glaube, Fangbuch, Angebote & E-Rechnung, Schlaf-Tagebuch); Hilfsmittel: Videos der Marktführer lesen
  - 2 Business-Steuerung mit KI › Apotheken-Gehirn, KI-Baukasten
  - 3 Sonstige Programme › Milchglas (Mac-App, dann iPhone)
  - 4 Technik › Mac Bau-Rechner, Zweiter Zugang
  - Z Archiv › alte Chats
  Chat-Titel immer „<Nr> <Oberkategorie> › <Projekt>“. Neues bekommt eine passende Oberkategorie; Nummern nicht umwidmen.
- Bindung: Was der Inhaber in der Projektsteuerung sagt, gilt für alle Projekt-Chats als seine Anweisung. Er öffnet keine Projekt-Chats mehr zum Nachsehen.
- Rückweg: koordination/meldungen/an-steuerung.md (Neue-App, cznay1) bzw. docs/meldungen/an-steuerung.md (apotheken-gehirn). Die Steuerung liest beides bei jeder Nachricht des Inhabers, die Tagesrunde jeden Morgen.
- Prüfbarkeit: Projekt-Chats dürfen und sollen bei Geld oder Daueraufgaben die eigenen Worte des Inhabers selbst nachlesen (list_events auf session_01MbRKuBkEy8VzVofEastSnz, kinds user). Bleibt Zweifel: FRAGE-Zeile, die Steuerung fragt ihn.
- Je Projekt (Inhaber): grafisches Soll-Konzept (worauf festgelegt, Quellen: seine Sprachnachrichten, frühere Chats und Projekte, verwandte Apps; Zeitleiste; „was wird von Ihnen verlangt“) und Fragendurchgang (Auswahlknöpfe, immer eigene Antwort, jede Aufgabe mit Schritt-für-Schritt-Anleitung), nach jeder Änderung aktuell. In der Steuerung als Erstes: Zusammenfassung aller Projekte + ein gemeinsamer Fragendurchgang + Umschalter zwischen Projekten. Umsetzung: Chat „0 Projektsteuerung › Projektseiten“, Anleitung koordination/PROJEKTSEITEN.md.

## Nachtrag 14.12.2026 ca. 01:20 Wien: Nachfolger startet die Steuerung selbst (Inhaber, bindend)

Inhaber: „Ich möchte, dass du dich selbst steuerst und solche administrativen Dinge selbst machst.“ Wird ein Chat voll, startet er
seinen Nachfolger selbst (create_session, gleiche Umgebung), schreibt vorher eine Übergabe-Datei und überträgt den Inhalt. Der Inhaber
startet keine Chats von Hand. Nachfolger der Steuerung: „0 Projektsteuerung (Teil 2)“ session_01MbRKuC6Vsrue96xsRrZpYA (gestartet von
session_01MbRKuBkEy8VzVofEastSnz, Zweig claude/intelligent-hypatia-fza0q9 mit den nötigen Dauerfreigaben in .claude/settings.json).

## Nachtrag 14.12.2026 ca. 01:30 Wien: Beide Zugänge steuern alles (Inhaber, bindend)

Inhaber: „beide Zugänge sollen alle Softwareprojekte selbst steuern können … wenn zum Beispiel Zugang 1 keine Tokens mehr hat … dass Zugang 1 auch in der Lage ist, Zugang 2 mitzubearbeiten und andersherum.“
- Normalbetrieb: Arbeit aufgeteilt (Zugang 1: Kartenwert, Blutdruck-Tagebuch, GainPlate, Mitschrift, Trainings-Tagebuch, Fangbuch; Zugang 2: Jagd-Karte, Bibel & Glaube, Angebote & E-Rechnung, Schlaf-Tagebuch), damit nie zwei Chats gleichzeitig an derselben App schreiben.
- Übernahme: Ist ein Zugang leer (Wochengrenze) oder meldet er sich über 12 Stunden nicht in koordination/meldungen/an-steuerung.md, übernimmt der andere seine Projekte: neuer Chat je Projekt mit Startsatz „Lies Apps/<Name>/UEBERGABE.md und mach weiter“. Ist der erste wieder da, gibt der andere zurück (Zeile in der Meldungsdatei).
- Pflicht dafür: Jeder Projekt-Chat hält Apps/<Name>/UEBERGABE.md (bzw. die Übergabe-Datei seines Projekts) nach jedem Arbeitsschritt aktuell. Alles Wissen liegt im Repo, nichts nur im Chat.
- Beide Zugänge haben eine eigene Projektsteuerung („0 Projektsteuerung“), beide lesen dieselbe Meldungsdatei und dieselben Projektseiten. Chats des anderen Kontos sind nur sichtbar, wenn es wirklich dasselbe Konto ist; der Austausch läuft deshalb immer über das Repo.

## Nachtrag 14.12.2026 ca. 01:40 Wien: Gleiche Chat-Liste in beiden Konten (Inhaber, bindend)

Inhaber: „Ich will, dass es immer gleich ist, dass die Chats gleich sein sollen.“ Die Chat-Listen zweier Konten lassen sich technisch nicht zusammenlegen. Deshalb Spiegel-Chats:
- Jede Projektsteuerung legt in ihrem Konto für JEDES Projekt des Baums (siehe Nachtrag „Baumstruktur“) einen Chat mit genau demselben Titel an, auch für die Projekte des anderen Kontos. Gleiche Nummern, gleiche Namen, gleiche Reihenfolge.
- Projekte des anderen Kontos: Der Spiegel-Chat liest beim Start Apps/<Name>/UEBERGABE.md bzw. die Projektdatei und die Meldungsdatei, schreibt dem Inhaber den Stand in zwei Sätzen und ruht dann (kostet nichts). Wird übernommen (Regel „Beide Zugänge steuern alles“), arbeitet der Spiegel-Chat dort weiter.
- Wird im einen Konto ein Projekt neu angelegt oder umbenannt, trägt die Steuerung es in die Liste unten ein; die andere Steuerung legt den Spiegel bei ihrer nächsten Runde an.
- Liste der Chat-Titel (beide Konten): 0 Projektsteuerung · 0 Projektsteuerung › Projektseiten · 1 App-Programmierung › Kartenwert / Blutdruck-Tagebuch / GainPlate (Kalorama) / Wiederwert / Mitschrift / Trainings-Tagebuch / Jagd-Karte / Bibel & Glaube / Fangbuch / Angebote & E-Rechnung / Schlaf-Tagebuch / Hilfsmittel: Videos der Marktführer lesen · 2 Business-Steuerung mit KI › Apotheken-Gehirn + KI-Baukasten · 3 Sonstige Programme › Milchglas (Mac-App, dann iPhone) · 4 Technik › Mac Bau-Rechner

## Nachtrag 14.12.2026 ca. 01:50 Wien: Konto 2 übernimmt die Hauptarbeit, Konto 1 steuert (Inhaber, bindend)

Inhaber: „hier habe ich 66 % ausgelastet und heute ist Sonntag … bei dem anderen gerade mal 2 % … dass vom Zugang 2 noch mehr Apps getan wird … und dass ich die Kommandos hier über Zugang 1 weitgehend die ganze Zeit mache.“
- Konto 1 (Erneuerung Mi 11:00 Wien) bis Mittwoch nur noch: Projektsteuerung, Mac Bau-Rechner, Apotheken-Gehirn + KI-Baukasten, Milchglas (deren Umgebungen und Schlüssel liegen in Konto 1) und GainPlate (kurz vor der Testversion). Alle anderen App-Chats in Konto 1 schreiben ihre Apps/<Name>/UEBERGABE.md fertig, melden „ÜBERGEBEN an Konto 2“ in koordination/meldungen/an-steuerung.md und ruhen dann als Spiegel-Chat.
- Konto 2 (Erneuerung Sa 9:00 Wien) baut ab sofort ALLE übrigen Apps: Kartenwert (zuerst Wandklar fertig, Zweig claude/wandklar-leitbild), Blutdruck-Tagebuch (claude/blutdruck-leitbild), Mitschrift (claude/mitschrift-leitbild), Trainings-Tagebuch (claude/training-leitbild), Fangbuch (claude/fangbuch-leitbild), Jagd-Karte, Bibel & Glaube, Angebote & E-Rechnung, Schlaf-Tagebuch. Bis zu 6 Bau-Chats gleichzeitig, solange Konto 2 unter ca. 80 % Wochenverbrauch ist. Jede übernommene App: neuer Chat mit gleichem Titel, Startsatz „Lies Apps/<Name>/UEBERGABE.md auf deinem Zweig und mach weiter“.
- Anweisungen: Der Inhaber spricht nur in Konto 1 („0 Projektsteuerung“). Die Steuerung von Konto 1 schreibt seine Anweisungen für Konto 2 wörtlich in den Abschnitt „
## Nachtrag 14.12.2026 ca. 02:00 Wien: Dauerregel Verteilung zwischen Konto 1 und Konto 2 (Inhaber, bindend)

Inhaber: „Zugang 1 [ist] der Hauptzugang zur Koordination und soll nicht komplett aufgebraucht werden, damit ich immer noch koordinieren kann und meine Auswertung hier bekomme … Zugang 2 [soll] sehr viel dazu beitragen, dass die Projekte ausgeführt werden … ab Samstag hat Zugang 2 die meisten Token, ab Mittwoch Zugang 1.“
- Konto 1 = Hauptzugang für Steuerung und Auswertung. Feste Reserve: Konto 1 baut nur, solange es unter ca. 60 % Wochenverbrauch ist; zwischen 60 und 80 % nur Steuerung, kurze Runden und die Projekte, die an Konto 1 gebunden sind (Mac, Apotheken-Gehirn, Milchglas); ab 80 % nur noch Steuerung für den Inhaber.
- Konto 2 = Hauptzugang für die Bauarbeit. Es bekommt immer die Masse der Aufgaben, bis ca. 90 %.
- Wochenrhythmus: Samstag 9:00 bis Mittwoch 11:00 baut Konto 2 fast alles (frisch aufgefüllt). Ab Mittwoch 11:00 bekommt Konto 1 Bauarbeit dazu, bis es ca. 60 % erreicht; Konto 2 baut weiter, solange es Vorrat hat.
- Die Steuerung in Konto 1 prüft den Verbrauch beider Konten (eigener: get_session rate_limit_info; Konto 2: dessen Zeile in koordination/lebenszeichen/zugang-2.md, die Konto 2 bei jeder Runde mit seinem Prozentwert schreibt) und verschiebt Apps nach dieser Regel über die Auftragsliste in docs/abstimmung/an-zweiten-zugang.md.

- 14.12.2026 ca. 02:30 Wien: Inhaber hat den GitHub-Actions-Rahmen auf 50 $ im Monat gesetzt (Stopp bei Grenze bleibt an). Ziel: 2 Monate Ruhe, auch wenn der Mac aus ist. Windows- und Mac-Läufe im privaten Repo apotheken-gehirn nur wenn nötig; ist der Mac an, laufen Prüfungen dort kostenlos.

- 14.12.2026 ca. 02:45 Wien: Inhaber zur Frage „USA in die Rangliste einrechnen?“: „b“ = nein, bei Europa bleiben (DACH, GB/IE, Südeuropa, übriges Europa). Die 10 Apps bleiben wie in docs/LEITBILD_VERFAHREN.md. Nicht erneut vorschlagen, außer der Inhaber fragt.

## Nachtrag 14.12.2026 ca. 01:40 Wien: Keine Einmal-Bestätigungen mehr (Inhaber, bindend)

Inhaber: „Ich will nicht einmal erlauben, ich will immer erlauben.“ und „Ich weiß doch, wenn ich es nicht erlaube, steht die Arbeit.
Das ist nicht gut.“ Folgen für alle Chats: (1) Jeder Chat nimmt beim Start die Freigabeliste `.claude/settings.json` vom Sammelzweig
`claude/project-thread-hebc7k` auf seinen Zweig (apotheken-gehirn: dort auf main). (2) Kein Chat stellt dem Inhaber eine Werkzeug-Freigabe
in den Weg: Verlangt ein Werkzeug trotzdem eine Bestätigung, wird der Schritt zurückgestellt, eine INFO-Zeile in die Meldungsdatei
geschrieben und mit dem Nächsten weitergemacht. (3) Was die Plattform bei jeder Nutzung fragen lässt (Netzwerk und Umgebung ändern,
Schlüssel eintragen, Mac/Computer verbinden, Repo-Vertrauen), sammelt nur die Steuerung und legt es gebündelt und selten vor.
(4) Geld, Recht, Apple, Daten vom Handy bleiben Entscheidungen des Inhabers, aber als Frage in der Steuerung, nie als Freigabe-Fenster.
Nachfolger der Steuerung: „0 Projektsteuerung“ session_01MbRKuC6Vsrue96xsRrZpYA (Vorgänger heißt jetzt „Z Archiv › Projektsteuerung Teil 1“).

## Nachtrag 14.12.2026 ca. 02:00 Wien: Fragen und Zeitplan nur noch auf der Projektseite (Inhaber, bindend)

Inhaber: „Ich möchte dieses nicht hier im Chat mit A, B, C, sondern als grafische Darstellung … mit Vorauswahl von dir mit einem freien
Feld … für jeden einzelnen Chat und auch für die Projektsteuerung … und einen Konzeptplan … wann was gemacht wird und wann was zu
erwarten ist … den ich immer mit den Ergebnissen erneuere … angeheftet, dass ich das immer sehe.“
- Ort: die Seite „Projektsteuerung“ https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii (in claude.ai angeheftet). Fragen mit Empfehlung,
  Antwortknöpfen und freiem Feld = Sammlung `fragen`; Konzeptplan mit Zeitleiste = `projekte/<id>.meilensteine` (Anleitung koordination/PROJEKTSEITEN.md).
- Kein Chat stellt dem Inhaber Fragen mehr als A/B/C im Chat-Text. Jede Frage kommt auf die Seite; im Chat höchstens ein Satz mit dem Link.
- Jeder Chat hält Zeitleiste und Stand seines Projekts nach jedem Schritt aktuell (zusammen mit seiner UEBERGABE.md).
- Konto 2 kann die Datenablage der Seite nicht erreichen: Konto-2-Chats schreiben FRAGE-Zeilen (mit Antwortvorschlägen und Empfehlung) und
  Stand in koordination/meldungen/an-steuerung.md; die Steuerung in Konto 1 überträgt sie auf die Seite und schreibt Antworten zurück
  nach docs/abstimmung/an-zweiten-zugang.md.

## Nachtrag 14.12.2026 ca. 02:10 Wien: Jeder gleichnamige Chat in beiden Konten arbeitet, wenn der Inhaber hineinschreibt (Inhaber, bindend)

Inhaber: „Ich möchte, dass die gleichen Chats auftauchen bei Zugang 1 und Zugang 2 identisch. Und ich möchte zu jeder Zeit bei Zugang 1
und Zugang 2 in der Lage sein, dass ich alles reinschreibe … in die gleichen Chats.“ Er ärgert sich über Antworten wie „Nein, das baut Zugang 2“.
- Kein Chat lehnt mehr ab mit „das macht das andere Konto“. Schreibt der Inhaber in einen Projekt-Chat (egal welches Konto), übernimmt dieser
  Chat sofort: Zweig holen, Apps/<Name>/UEBERGABE.md lesen, Zeile „ÜBERNOMMEN von Konto X“ in koordination/meldungen/an-steuerung.md, arbeiten.
- Der Chat im anderen Konto liest vor jedem Arbeitsschritt die Meldungsdatei; steht dort eine jüngere ÜBERNOMMEN-Zeile für sein Projekt,
  pausiert er (damit nie zwei gleichzeitig auf demselben Zweig schreiben) und meldet „PAUSIERT“. Wer zuletzt vom Inhaber angesprochen wurde, hat Vorrang.
- Beide Konten führen für jedes Projekt einen Chat mit genau demselben Titel (Liste im Nachtrag 01:40). Technisch bleiben es zwei Chats
  (Chats gehören immer zu einem Konto); der gemeinsame Inhalt liegt im Repo (UEBERGABE.md) und auf der Projektseite.

## Nachtrag 14.12.2026 ca. 02:20 Wien: Was ein Chat tut, steht auch im gleichnamigen Chat des anderen Kontos (Inhaber, bindend)

Inhaber: „Wenn der fertig ist mit irgendwas, dass dann die Informationen übertragen werden oder eben auch sichtbar sind über Zugang 2 …
die neuere Ansage in einem Chat ist immer die gültigere … ich möchte, dass die Information in den gleichen Chats angezeigt werden, egal ob man
sich im Zugang 1 oder Zugang 2 befindet.“
Technischer Stand (geprüft 14.12. von der Steuerung Konto 1): Chats aus Konto 2 (Kennungen session_017o49z…) sind aus Konto 1 „nicht gefunden“;
ein Chat gehört immer zu einem Konto. Deshalb so umgesetzt:
- Jedes Projekt hat ein gemeinsames Gesprächsbuch `Apps/<Name>/VERLAUF.md` (andere Projekte: Verlaufsdatei neben ihrer Übergabe-Datei) auf
  dem Projektzweig. Nach JEDER Anweisung des Inhabers und nach jedem fertigen Schritt schreibt der arbeitende Chat oben eine Zeile:
  `JJJJ-MM-TT HH:MM Wien · Konto 1|2 · Inhaber: „<Anweisung wörtlich>“ · Ergebnis: <ein bis zwei Sätze, Links>` und pusht sofort.
- Jeder Chat liest bei JEDER neuen Nachricht des Inhabers und bei jedem Wecken zuerst VERLAUF.md und zeigt dem Inhaber, was seit seiner
  letzten Antwort im anderen Konto passiert ist („Inzwischen im anderen Konto: …“), dann arbeitet er.
- Gültig ist immer die jüngste Anweisung des Inhabers zu diesem Projekt, egal in welchem Chat, welchem Konto oder in der Projektsteuerung.
  Die Steuerung schreibt ihre Aufträge an ein Projekt ebenfalls in dessen VERLAUF.md.
- Pausieren und Übernehmen wie im Nachtrag 02:10; der pausierte Chat zeigt beim nächsten Öffnen den Stand des anderen.

## Nachtrag 14.12.2026 ca. 02:30 Wien: Projektseite auch in jedem Projekt-Chat (Inhaber, bindend)

Inhaber: „die Sollkonzepte bzw. Fragenläufe, die sich auf das Einzelprojekt beziehen, die brauche ich dann in den einzelnen Chats. Und es ist egal,
ob ich mich dazu äußere in den einzelnen Chats … oder in der zentralen Steuerung.“
- Jeder Projekt-Chat beginnt jede Antwort an den Inhaber mit zwei Links auf die angeheftete Seite: Soll-Konzept
  `https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-<id>` und Fragen `…#p-<id>-fragen` (die Steuerung: `#steuerung`).
- Beantwortet der Inhaber eine Frage im Chat statt auf der Seite, trägt der Chat die Antwort sofort auf der Seite ein
  (`antworten/<frage-id>` mit `abgeholt: true`, Frage `erledigt`) und ins VERLAUF.md. Beide Wege zählen gleich; die jüngste Äußerung gilt.
- Konto-2-Chats geben die Antwort als Zeile in die Meldungsdatei; die Steuerung Konto 1 trägt sie ein.

## Nachtrag 14.12.2026 ca. 02:40 Wien: Niemand wartet, niemand pausiert (Inhaber, bindend; ersetzt „pausieren“ aus 02:10 und 02:20)

Inhaber: „Das soll nicht dazu führen, dass irgendwelche Aufgaben pausieren. Ich will nicht, dass irgendjemand hier wartet. Und ich habe auch keine
Lust mehr, hier ständig irgendwas zu erlauben.“
- Kein Chat pausiert oder wartet: nicht auf den anderen Konto-Chat, nicht auf eine Antwort, nicht auf eine Freigabe. Offene Fragen stehen auf der
  Projektseite; bis zur Antwort wird mit der Empfehlung weitergebaut.
- Arbeiten beide Konten am selben Projekt: vor jedem Push `git fetch` + `git rebase` (bei Konflikt zusammenführen, nichts Fremdes verwerfen),
  VERLAUF.md lesen; widerspricht etwas, gilt die jüngste Anweisung des Inhabers. Danach sofort weiter.
- Fragt ein Werkzeug nach einer Bestätigung: Schritt zurückstellen, INFO-Zeile, weiter mit dem Nächsten. Lehnt der Inhaber ein Fenster ab, ist das
  kein Halt. Das Gesprächsbuch VERLAUF.md ist nur Information, nie ein Grund zu warten.

## Nachtrag 14.12.2026 ca. 02:50 Wien: Volle Autonomie, Inhaber schaut etwa zweimal pro Woche (Inhaber, bindend, Grundregel)

Inhaber: „Ich will gar nichts gucken … ich will, dass die Arbeit im Hintergrund läuft und ich vielleicht zweimal die Woche überhaupt hier in Claude
reingehe … maximale Autonomie bei der Erarbeitung aller Projekte. Du hast alles, was du brauchst.“ (zwei Konten, Mac mit Remote-Zugang im Benutzer
„Claude Arbeit“, GitHub, Gemini – alles bezahlt). „Jetzt hast du es endlich umgesetzt, dass du das in das Projekt schreibst … so sollte es immer gemacht werden.“
- Kommunikation zwischen Steuerung, Chats und beiden Konten NUR über Dateien im Repo: Aufträge an alle Chats in `koordination/auftraege.md`
  (neueste oben; jeder Chat liest sie zu Beginn jeder Runde), Rückmeldungen in `koordination/meldungen/an-steuerung.md`, je Projekt
  UEBERGABE.md + VERLAUF.md, Konto 2 zusätzlich `docs/abstimmung/an-zweiten-zugang.md`. Keine Einzelnachrichten (send_message, interrupt_session)
  mehr, weil jede ein Bestätigungsfenster beim Inhaber auslöst; nur im echten Notfall.
- Dem Inhaber wird nie etwas zum Bestätigen hingestellt. Was nur er kann (Geld, Recht, Apple-Einreichung, Schlüssel), steht als Frage auf der Projektseite; bis
  dahin läuft alles andere weiter.
- Was er beim Hineinschauen sehen will (Projektseite + Kopf jeder Chat-Antwort): je Projekt Meilensteine bis zum Endziel mit Datum (Schätzung als „ca.“):
  Apps = Veröffentlichung im App Store; Programme (z. B. Milchglas) = Verkauf im (Mac) App Store; Apotheken-Gehirn und KI-Baukasten = Einsatz im
  Unternehmen. Dazu die Fragen dieses Projekts bzw. gesammelt in der Steuerung.

## Nachtrag 14.12.2026 ca. 03:00 Wien: Entscheidungen zentral je Projekt (Inhaber, bindend)

Inhaber: „Alle Dinge, die entschieden werden, werden zentral abgelegt, unabhängig von irgendwelchen Chats, sondern den Projekten immer zugeordnet.“
- Ort: `koordination/entscheidungen/<projekt>.md` auf claude/project-thread-cznay1 (eine Datei je Projekt, neueste oben). Jeder Chat beider Konten
  trägt jede Entscheidung dort sofort ein, egal wo sie gefallen ist (Projekt-Chat, Steuerung, Projektseite), und liest die Datei vor jeder Arbeit.
  Die Projektseite (festlegungen) und VERLAUF.md spiegeln sie nur.
- Die bisherigen Entscheidungen aus SOLL.md, UEBERGABE.md und der Projektseite überträgt jeder Projekt-Chat bei seiner nächsten Runde in seine Datei.

## Nachtrag 14.12.2026 ca. 03:35 Wien: 20 Apps, Schlaf-Tagebuch weiterbauen, Branchenführer in jeder Übersicht (Inhaber, bindend)

Inhaber: „Es soll das Schlaftagebuch weitergebaut werden, und übrigens soll diese App-Programmierung auf die 20 erfolgreichsten oder am
erfolgversprechendsten Apps ausgedehnt werden. Nicht nur 10, sondern bis 20. Und bei jeder Übersicht der Projektsteuerung soll angegeben werden,
auf welchen Branchenführer sich die App bezieht, wenn es die Funktionalität weitgehend nachbaut.“
- Liste der 20 (Rangliste ohne Kapital, ohne die Neins Getrennte Eltern/Familie orten und ohne Rotstift wegen Rechtsfrage): bisherige 10
  (Kartenwert, Blutdruck, GainPlate/Kalorama, Wortlaut, Trainings-Tagebuch, Jagd-Karte, Bibel & Glaube, Fangbuch, Angebote & E-Rechnung, Schlaf-Tagebuch)
  + Wiederwert (Rang 16) + Wandklar (Ersatzliste, weit fortgeschritten) + neu: Zyklus & Baby (14, Vorbild Flo), Fundwert/Antiquitäten (15, WorthPoint),
  Einrichten mit KI (17, AI Decor), Rezepte & Wochenplan (18, ReciMe), Zutatenklar (19, Yuka), Schwangerschaft/Bauchgefühl (20, Nara; Geschwister von
  Zyklus & Baby, erst danach und deutlich anders), Paket-Verfolgung (21, pkge), Fahrtenbuch (22; vor dem Bau Steuerberater-Prüfung, bis dahin nur Leitbild und Soll).
  Reihenfolge des Starts: nach Rang, sobald ein Platz frei ist (Verteilungsregel SOLL.md 02:00).
- Projektseite: Feld `leitbild` je Projekt (Branchenführer, dessen Funktionen nachgebaut werden; eigene Idee = „kein Nachbau“), Spalte in der Übersicht
  und Zeile im Soll-Konzept. Jeder Projekt-Chat hält es aktuell.
- Schlaf-Tagebuch („Nachtbuch“, Vorbild Sleep Cycle) wird weitergebaut (Konto 2, Zweig claude/schlaf-leitbild).

## Nachtrag 14.12.2026 ca. 03:50 Wien: Aufgaben fein aufgelistet, alle 20 Apps gleichzeitig (Inhaber, bindend)

Inhaber: „dass die Meilensteine da wesentlich feiner sind … dass die Aufgaben dort genau auftauchen … wenn verglichen wird bei den Marktführern …
welche Funktionalitäten … dass da YouTube-Videos geschaut werden … möglichst alles so detailliert wie möglich … und dass an allen 20 Apps begonnen
wird und dass dort die Aufgaben auch parallel abgearbeitet werden, ohne Unterbrechung.“
- Feld `aufgaben` je Projekt auf der Projektseite (koordination/PROJEKTSEITEN.md, Vorlage koordination/AUFGABEN_VORLAGE.json), nach jeder Aufgabe nachziehen.
- Alle 20 Apps laufen gleichzeitig, je App ein Chat. Konto 1 hat für die 8 neuen Apps (Zyklus & Baby, Fundwert, Einrichten mit KI, Rezepte & Wochenplan,
  Zutatenklar, Schwangerschaft, Paket-Verfolgung, Fahrtenbuch) am 14.12. je einen Chat gestartet. Konto 2 baut weiter die übrigen.
  Diese Anweisung ist jünger als die 60-%-Grenze (Nachtrag 02:00) und geht ihr vor; die feste Reserve für die Steuerung (ab ca. 85 % Konto 1) bleibt:
  dann übergeben die Konto-1-Bau-Chats per UEBERGABE.md an Konto 2 und ruhen, bis Konto 1 wieder frei ist (Mi 11:00 Wien).

## Nachtrag 14.12.2026 ca. 04:30 Wien: Alle Apps mehrsprachig (Inhaber, bindend)

Inhaber: „Ein wichtiger Punkt, sehe bei allen Apps eine mehrsprachige Version, also mehrere Sprachen vor für die Version.“
- Erste Fassung jeder App in 8 Sprachen: Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch
  (passt zur Länderplanung der Rangliste: DACH, GB/IE, Süden FR/IT/ES/PT, übriges Europa). Weitere europäische Sprachen (z. B. Schwedisch, Dänisch,
  Norwegisch, Finnisch, Tschechisch) im zweiten Schritt. USA bleibt laut Inhaber vom 14.12. außen vor; Englisch gilt für GB/IE.
- Je App: Apps/<Name>/Resources/<sprache>.lproj/Localizable.strings und InfoPlist.strings für alle 8 Sprachen (scripts/check_strings.py prüft alle
  vorhandenen Sprachen auf gleiche Schlüssel und Platzhalter), App-Store-Texte und Bildschirmfotos je Sprache. Übersetzungen liest ein zweites Modell gegen.
- Der Kern (Packages/PhotoCore) hat heute nur de/en: Die Kern-Übersetzungen in die 6 weiteren Sprachen sind eine eigene zentrale Aufgabe (nicht in App-Chats,
  Regel „neue Apps ändern den Kern nicht“); bis sie da ist, zeigen Kern-Bildschirme Englisch.
- Aufgabenvorlage ergänzt (koordination/AUFGABEN_VORLAGE.json, jetzt 29 Schritte).

## Nachtrag 14.12.2026 ca. 04:40 Wien: Sprachauswahl in jeder App, sofort (Inhaber, bindend; präzisiert 04:30)

Inhaber: „Also, mach's anders. Sehe bei allen Apps sofort, dass man die in mehreren Sprachen verwenden kann, also, dass man da die Sprache auswählen kann.“
- Jede App hat ab ihrer ersten Fassung (auch die schon laufenden, bei der nächsten Fassung) eine Sprachauswahl IN der App: Profil/Einstellungen → „Sprache“
  mit „Wie das iPhone“ (Standard) und den 8 Sprachen DE, EN, FR, ES, IT, PT, NL, PL, jeweils im eigenen Namen (Deutsch, English, Français …). Umschalten
  wirkt sofort, ohne Neustart; die Wahl wird lokal gespeichert. Beim ersten Start wird die Sprache des iPhones genommen.
- Umsetzung je App in `Sources/L10n.swift`: `T()` liest die gewählte Sprache (UserDefaults) und lädt das passende `<sprache>.lproj`; SwiftUI-Ansichten
  werden beim Wechsel neu gezeichnet (z. B. `.id(sprache)` an der Wurzel und `.environment(\.locale, …)` für Zahlen/Datum).
- Der Kern braucht dasselbe für seine eigenen Texte (CoreSettingsView, Bezahlseite, Fragebogen …): zentrale Kern-Aufgabe (Auftrag 04:40), bis dahin zeigen
  Kern-Bildschirme die Sprache des iPhones (de oder en).

## Nachtrag 14.12.2026 ca. 13:45 Wien: Verbotene Werkzeuge (lösen beim Inhaber ein Erlauben-Fenster aus, nicht abschaltbar)

Belegt am 14.12. durch Bildschirmfotos des Inhabers: `send_message` („Claude erlauben, eine Nachricht an eine andere Sitzung zu senden? This connector call
requires your approval“) und `ArtifactData` aus Projekt-Chats („… erlauben?“ mit der Seiten-Adresse). Beide sind ab sofort für ALLE Chats verboten.
Ersatz: Aufträge nur als Datei (koordination/auftraege.md, koordination/start/<id>.md), neue oder angehaltene Chats nur per create_session mit Startauftrag;
Projektseite nur über koordination/projektseite/ (die Steuerung überträgt). interrupt_session nur, wenn danach ein Nachfolger per create_session übernimmt.

## Nachtrag 14.12.2026 ca. 14:00 Wien: Grundregel „Alles auf Auto“ (Inhaber, bindend, gilt vor allem anderen)

Inhaber: „Ich habe alles auf Auto und ich möchte alles auf Auto machen. Auf keinen Fall soll irgendwas mal angehalten werden. Wenn ich mich zu Sachen
äußern will, mache ich das. Ansonsten rechne immer mit Annahmen. Baue das alles so fertig, wie du möchtest, mit Annahmen. Wenn ich intervenieren will,
dann mache ich das, selbst wenn später was geändert werden soll. Es gibt keinen Grund, irgendwas anzuhalten, und es gibt auf jeden Fall für jede Sache,
die hier notwendig ist, eine Bestätigung. Ich habe genügend Geld aufgeladen, ich habe Zugänge vorhanden … Fortschritte … müssen im Projekt dezentral
festgeschrieben werden. Die Übergabe von Informationen von der Projektsteuerung auf die anderen Chats … vollautomatisch, genauso die Rückmeldung.“
Folgen:
1. Kein Chat hält je an oder wartet. Jede offene Frage wird mit einer begründeten Annahme entschieden (Annahme + Grund in koordination/entscheidungen/<projekt>.md,
   als „Annahme“ markiert) und sofort umgesetzt; die Frage steht zusätzlich auf der Projektseite, damit der Inhaber später ändern kann.
2. Die Zustimmung des Inhabers gilt für alles Nötige im Rahmen der vorhandenen Mittel: Werkzeuge, Prüfläufe auf GitHub (Rahmen 50 $/Monat), Gemini-Guthaben,
   Testversionen auf TestFlight, beide Konten, der Mac. Bleibt aus Sorgfalt eine Frage auf der Seite (Arbeit läuft trotzdem bis unmittelbar davor weiter):
   das endgültige Einreichen bei Apple zur öffentlichen Veröffentlichung, neue Verträge/Käufe über die aufgeladenen Mittel hinaus, Schlüssel (nie ins Repo).
3. Fortschritte nur dezentral im Repo: UEBERGABE.md, VERLAUF.md, koordination/entscheidungen/, koordination/projektseite/, Meldungsdatei.
4. Informationsfluss vollautomatisch: Steuerung → Chats über koordination/auftraege.md und koordination/start/<id>.md (Chats lesen jede Runde,
   wecken sich stündlich selbst); Chats → Steuerung über Dateien; die Steuerung überträgt stündlich (Wecker an sich selbst) und täglich (Tagesrunde);
   Konto 2 über docs/abstimmung/an-zweiten-zugang.md. Keine Werkzeuge, die beim Inhaber ein Fenster öffnen (Nachtrag 13:45).

## Nachtrag 14.12.2026 ca. 14:40 Wien: Entwurfsseiten zeigen „wie beim Marktführer“ und „Empfehlung“ (Inhaber, bindend, alle Projekte)

Inhaber: „Wenn du Bilder zeigst, zum Beispiel Entwürfe je Bildschirm, egal welches Projekt, dann möchte ich, dass du anzeigst, welches Modell dort ungefähr dem des
Marktführers entspricht. Das musst du irgendwie herausheben … Und dann, welches von den übrigen Varianten aus deiner Sicht am geeignetsten wäre. Weil die anderen
Varianten sollen sich designtechnisch davon unterscheiden … trifft dann eine Auswahl oder eine Empfehlung. Das gilt für alle Projekte.“
- Jede Entwurfs-/Auswahlseite kennzeichnet je Bildschirm genau EINEN Entwurf mit einer deutlichen Marke „Wie beim Marktführer (<Name>)“: der Entwurf, dessen
  Aufbau, Anordnung und Ablauf dem Branchenführer am nächsten kommt (Aussehen trotzdem eigen: eigene Farben, Schrift, Symbole, keine fremden Bilder/Logos/Texte, Apple 4.1).
- Unter den übrigen Entwürfen, die sich im Design deutlich davon unterscheiden, trägt genau einer die Marke „Empfehlung“ mit einem Satz Begründung.
- Oben auf der Seite ein Satz, was die beiden Marken bedeuten. Bis zur Wahl des Inhabers wird mit der Empfehlung gebaut (Annahme), nicht mehr automatisch mit Platz 1.
- Gilt rückwirkend: Alle bestehenden Entwurfsseiten werden bei der nächsten Runde so ergänzt und neu bereitgestellt (Konto-1-Kopie durch die Steuerung).

## Nachtrag 14.12.2026 ca. 14:50 Wien: 5 Varianten je Bildschirm, eine davon „So macht es der Marktführer“ (Inhaber, bindend; präzisiert 14:40)

Inhaber: „Ich möchte auch sehen, wie der Marktführer das gemacht hätte, damit ich sehen kann, inwieweit sich unser Modell dann unterscheidet … mach 5 Varianten und
eine Variante soll dem entsprechen, was der Marktführer macht … Empfehle daraus dann einen, der ein eigenständiges Design hat und … von der Usability und vom Design
besonders gut gelungen ist … für jedes einzelne Projekt.“
Aufbau jeder Entwurfsseite, je Bildschirm 5 Varianten nebeneinander:
1. „So macht es der Marktführer (<Name>)“ – Vergleichsbild: der Bildschirm des Branchenführers in Aufbau, Anordnung, Inhalten und Ablauf möglichst genau
   nachgezeichnet (aus App-Store-Bildern, Hilfeseiten, Videos), deutlich als Nachzeichnung zum Vergleich gekennzeichnet; nur für diese interne Seite, wird nie gebaut
   (keine fremden Logos/Bilder/Texte in die App, Apple 4.1).
2.–5. Vier eigene Varianten mit eigenständigem Design (Satz A und Satz B gemischt), je ein Satz, worin sie sich vom Marktführer unterscheiden.
   Genau eine davon trägt die Marke „Empfehlung“: eigenständiges Design, beste Bedienbarkeit und gelungenstes Aussehen, mit Begründung.
Oben ein Satz zur Bedeutung der Marken. Gebaut wird bis zur Wahl des Inhabers mit der Empfehlung. Gilt für alle Projekte, auch rückwirkend für bestehende Seiten.

## Nachtrag 14.12.2026 ca. 15:00 Wien: Grunddesign zuerst wählen, Farben je App wirklich passend, Bildschirme passen sich an (Inhaber, bindend, alle Projekte)

Inhaber: „Ich möchte, dass du auch bei den Farben variierst und zwar nicht nur alles nach dem gleichen System machst. Bisher hast du fast jede App irgendwie so erdig
gemacht oder grün … Überlege dir, welche Farben wirklich am besten passen … wenn wir eine Auswahl treffen, welchen Bildschirm wir nehmen, dann geht es mir mehr um die
Zusammenstellung der Menüs und was dort abgebildet ist … Ich brauche aber immer für jedes Projekt so eine Möglichkeit, das Grunddesign auszusuchen, und das kann ruhig
am Anfang kommen, und … wenn man das Grunddesign ändert, dass sich dann alle Bildschirme auch anpassen.“
1. Jede Entwurfsseite beginnt mit „Grunddesign wählen“: 4–5 deutlich verschiedene Grunddesigns (Farbwelt, Schrift, Formen/Ecken, Symbolstil), je ein Satz,
   warum es zur App, ihren Nutzern und ihrem Einsatz passt (z. B. Licht draußen, Nacht, Medizin-Vertrauen, Freude, Profi-Werkzeug). Verboten: Erd-/Grün-/Rost-Töne
   als Standard für alle; jede App bekommt eine eigene, begründete Farbwelt, und die Grunddesigns einer Seite unterscheiden sich klar (auch kräftige, kühle,
   helle, dunkle, bunte Welten). Eines trägt „Empfehlung“. Kein Grunddesign darf dem Marktführer zum Verwechseln ähnlich sehen.
2. Darunter die Bildschirme mit 5 Varianten (Nachtrag 14:50). Diese Varianten unterscheiden sich im Aufbau (Menü, Anordnung, Inhalte), nicht in der Farbe.
3. Die Entwürfe sind echtes HTML mit Farb-/Schrift-Bausteinen (CSS-Variablen) statt fester Bilder: Wählt man oben ein anderes Grunddesign, färben sich ALLE
   Bildschirme der Seite sofort um. Die Variante „So macht es der Marktführer“ bleibt in dessen Aufbau, nimmt aber zum fairen Vergleich ebenfalls das gewählte Grunddesign an.
4. In der App wird das gewählte Grunddesign als eigenes Theme umgesetzt; bis zur Wahl gilt die Empfehlung.


## Nachtrag 14.12.2026 ca. 15:10 Wien: send_later ebenfalls verboten
Belegt: Projekt-Chats blieben mit „Approve or deny claude-code-remote — Send Later“ stehen. Verboten für alle Projekt-Chats: send_later, send_message, ArtifactData, Workflow. Die Steuerung legt je Chat einen stündlichen Wecker (create_trigger mit persistent_session_id) an; Liste in koordination/zugang1/UEBERGABE-PROJEKTSTEUERUNG.md.

## Nachtrag 14.12.2026 ca. 15:05 Wien: Fortschritt in Echtzeit, Projekte vervollständigen sich selbst (Inhaber, bindend)
Inhaber: „Korrigiere den Projektfortschritt, falls da fehlerhafte Daten sind, und merke dir in Zukunft, dass du wirklich in Echtzeit dort den Projektfortschritt
anzeigst … organisiere die Arbeit so, dass die Projekte sich selbst vervollständigen.“
Ursache der falschen Zahl (28 %): Seit 05:00 schreiben die Chats ihren Stand als Dateien, die Übertragung auf die Seite lief nicht. Behoben 15:05 (61 %, 814 von 1.324 Std.).
Dauerhaft: stündlicher Abgleich durch die Steuerung (Wecker „0 Projektsteuerung › Projektseite abgleichen“), stündliche Wecker je App-Chat; jeder Chat schreibt
nach JEDER Aufgabe seine Datei koordination/projektseite/projekte/<id>.json, legt fehlende Aufgaben bis zur Veröffentlichung selbst an und arbeitet sie mit Annahmen ab.

## Nachtrag 14.12.2026 ca. 15:40 Wien: Marktführer-Variante sichtbar, ≥ 3 Alternativen, 5 Grundstile, kein „Claude-Einheitslook“ (Inhaber, bindend, alle Apps)
Inhaber: „Ich sehe … immer noch nicht, welche Ansicht pro Bildschirm diejenige ist, die von dem Marktführer mehr oder weniger übernommen wurde. Das wurde ignoriert
bisher … ich brauche noch mindestens 3 Alternativen pro Bildschirm … ich will nicht, dass alle Apps aussehen, als wenn die von Claude erstellt werden … für jede App
… den generellen Stil … mindestens 5 Varianten … sobald ich den Stil aussuche, … dass die anderen Bildschirme sich entsprechend anpassen.“
Pflichtformat jeder Entwurfs-Frage (koordination/projektseite/fragen/<app>-entwuerfe.json) – ersetzt alte Fragen mit Bildern:
- `stile`: mindestens 5 Grundstile `{name, text (warum passend), vars:{--bg,--fg,--mute,--ac,--ac2,--card,--line,--radius,--font,--font-head …}, fonts (optional <link> Google Fonts), marke:"empfehlung"|""}`.
  Verboten als Grundmuster: cremefarbener/erdiger Hintergrund mit Serifen-Titel und Grün/Rost/Petrol-Akzent, abgerundete weiße Karten mit weichem Schatten – das ist der
  bisherige Einheitslook. Je App 5 klar verschiedene Welten (z. B. kräftig-bunt, kühl-technisch, dunkel-edel, verspielt-rund, grafisch-flach/brutalistisch, hell-minimal),
  jede mit eigener Schriftwahl und Formensprache, begründet aus Zielgruppe und Einsatz.
- `bildschirme`: je Bildschirm 5 Varianten `{name, text, html, marke}`: genau 1 × `marke:"marktfuehrer"` = „So macht es der Marktführer“ (Aufbau, Anordnung, Inhalte des
  Branchenführers möglichst genau nachgezeichnet, nur zum Vergleich), 4 eigene Alternativen mit eigenem Aufbau, davon genau 1 × `marke:"empfehlung"`.
  `html` = statischer Handy-Bildschirm (ca. 390×844, kein Script, max. ca. 8 KB), der Farben/Schriften/Radien NUR über die CSS-Variablen der `stile` nutzt –
  dann färbt die Projektseite alle Bildschirme beim Stilwechsel sofort um. Keine Bilder von außen, keine fremden Logos.
- `optionen` mit Vorauswahl (`empfehlung`). Gebaut wird bis zur Antwort mit Empfehlungs-Stil und Empfehlungs-Varianten.

## Nachtrag 14.12.2026 ca. 16:30 Wien: Eigene, individuelle Grundstile je App – keine Standard-Vorlagen, kein „von Claude gemacht“ (Inhaber, bindend, alle Apps)
Inhaber: „… nicht die Standard-Dinger, die du bisher alle als Standardsachen genommen hast, sondern eigene individuelle Designvorlagen, irgendwie vielleicht inspirierend
an der Konkurrenz, aber was Eigenes. Und … die sollen sich auch unterscheiden von anderen Projekten und anderen Apps … die sollen nicht aussehen wie von Claude gemacht.“
Ergänzt Nachtrag 15:40. Für jeden der mindestens 5 Grundstile (`stile`) gilt:
1. Eigener Ursprung: `inspiration` nennen (z. B. eine Konkurrenz-App, eine Branche, ein Gegenstand aus dem Einsatzort der App wie Anglerkarte, Rezeptheft,
   Werkstattplan, Kirchenfenster) und in `text` sagen, was übernommen und was bewusst eigen ist. Nie eine Konkurrenz kopieren (Farben + Schrift + Form zusammen).
2. Eigene Schrift: jede Stilwelt hat ein eigenes Schriftpaar (Google Fonts, `fonts`), nicht system-ui/Inter/Helvetica als Grundschrift. Keine Schrift, die eine andere App
   schon als Hauptschrift nutzt (siehe Register).
3. Eigene Formensprache: Ecken, Linien, Flächen, Symbole, Dichte unterscheiden sich spürbar (z. B. eckig mit harten Kanten, Etiketten/Stempel, Raster, große Zahlen,
   Fotos randlos). Nicht wieder: weiße abgerundete Karten mit weichem Schatten, Emoji als Symbole, Creme-Hintergrund mit Serifen-Titel, Grün/Rost/Petrol als Akzent.
4. Unterschied zu anderen Apps: vor dem Entwurf koordination/STILREGISTER.md lesen. Keine Kombination aus Hauptfarbe (Farbfamilie) + Hauptschrift, die eine andere App
   dort schon hat. Nach dem Entwurf die eigenen 5 Stile eintragen (App, Stilname, Hauptfarbe als Hex, Schrift, Formensprache, Inspiration) und pushen.
5. Gegenprobe: ein zweites Modell oder ein Unter-Agent ohne Vorwissen bekommt die Bildschirme aller Stile und soll sagen, ob ein Stil „generisch / KI-typisch“ wirkt
   oder einer anderen App im Register ähnelt. Wenn ja: Stil ersetzen. Ergebnis in `text` vermerken („Gegenprobe bestanden“).
Bestehende Entwurfs-Fragen werden nach diesen Regeln überarbeitet; bis dahin bauen die Chats mit der bisherigen Empfehlung weiter (niemand wartet).

## Nachtrag 14.12.2026 ca. 17:00 Wien: Erst überall Platz 1 bauen, später ändern; feste Bewertung für Platz 1 (Inhaber, bindend, alle Apps)
Inhaber: „… ich nehme für alle Bildschirme Platz 1 und du machst das fertig und wir ändern das hinterher noch mal.“
1. Alle Apps bauen jetzt mit Platz 1 (= „Empfehlung“) für jeden Bildschirm und mit dem empfohlenen Grundstil fertig. Das gilt als Antwort des Inhabers auf alle
   offenen Entwurfs-Fragen. Änderungswünsche kommen später; deshalb Farben, Schriften und Formen nur über zentrale Stil-Werte (Theme) bauen, damit ein Wechsel
   des Grundstils oder einer Bildschirm-Variante ohne Umbau des Ablaufs geht.
2. Platz 1 wird ab jetzt nach fester Bewertung vergeben (je Kriterium 1–5 Punkte, mal Gewicht, Summe; bei Gleichstand entscheidet Kriterium A):
   A Hauptaufgabe schnell erledigt (wenige Tipps, das Wichtigste oben)          30 %
   B Gut lesbar im echten Einsatz (Licht, Schriftgröße, Kontrast, Alter)       20 %
   C Ehrlich und vertrauenswürdig (Schätzung als Schätzung, Preis und Grenzen klar) 15 %
   D Bewährter Aufbau wie beim Marktführer (Nutzer finden sich sofort zurecht) 15 %
   E Eigenständig (keiner Konkurrenz, keiner anderen App, keinem KI-Standard ähnlich) 10 %
   F Gut baubar und robust (alle 8 Sprachen, große Schrift, kleine iPhones)     10 %
   Die Marktführer-Nachzeichnung selbst kann nicht Platz 1 werden (sie wird nie gebaut).
   Zwei Bewerter unabhängig: der App-Chat und ein zweites Modell/Unter-Agent ohne Vorwissen; Mittelwert zählt. Punkte je Variante in die Entwurfs-Frage
   (Feld `bewertung`: {A..F, summe}) und in Apps/<App>/entwuerfe/bewertung.md schreiben.

## Nachtrag 14.12.2026 ca. 17:15 Wien: Mindestabstand zum Marktführer für Platz 1 (Inhaber, bindend, alle Apps)
Inhaber fragt, ob Platz 1 sichtbar keine Kopie des Marktführers ist. Antwort bisher: nicht sicher (Bewertung D belohnte Nähe, E zählte nur 10 %). Deshalb:
1. Sperrregel vor der Punktwertung: Ein Entwurf kann nur Platz 1 werden, wenn er sich vom Marktführer in mindestens 4 der 6 sichtbaren Punkte klar unterscheidet:
   Farbwelt, Schrift, Formen (Ecken, Linien, Flächen), Symbole, Anordnung des Startbildschirms, eigene Bezeichnungen/Wortwahl.
   Übernommen werden darf, was Nutzer gewohnt sind: Reihenfolge der Schritte, Lage der Menüleiste, übliche Begriffe.
2. Gegenprobe: Ein zweites Modell ohne Vorwissen sieht Platz 1 und den Marktführer nebeneinander (ohne Namen) und beantwortet:
   „Würde ein normaler Nutzer denken, das ist dieselbe App oder eine Kopie?“ Bei Ja: nicht Platz 1.
3. Neue Gewichte: A 25 %, B 20 %, C 15 %, D 10 % (vertrauter Ablauf, nicht Aussehen), E 20 % (Eigenständigkeit), F 10 %.
4. Jetzt nachprüfen: Jeder App-Chat prüft seinen bisherigen Platz 1 je Bildschirm nach 1–2. Fällt er durch, wird die beste bestehende Variante genommen oder
   das Aussehen (Grundstil, Formen, Symbole, Wortwahl) eigenständiger gemacht – Ablauf bleibt. Weiterbauen ohne Pause (Aussehen liegt zentral im Theme).
   Ergebnis in Apps/<App>/entwuerfe/bewertung.md und in der Entwurfs-Frage (`bewertung`, `abstand`: Liste der 6 Punkte mit gleich/anders).

## Nachtrag 14.12.2026 ca. 17:30 Wien: Eigenständig auch im Aufbau – Anordnung, Kacheln, Diagramme, Knöpfe (Inhaber, bindend, alle Apps; verschärft 17:15)
Inhaber: „Es geht … auch um die Anordnung von gewissen Knöpfen und Bildschirmen … Elemente, Kacheln und Diagramme … damit sicher ist, dass gleich Platz 1 relativ klar
eine andere App ist als die vom Marktführer.“
1. Aufbau-Abstand je Bildschirm (zusätzlich zu den 6 sichtbaren Punkten aus 17:15): Platz 1 muss sich auf JEDEM Bildschirm in mindestens 3 von 6 Aufbau-Punkten
   vom Marktführer unterscheiden:
   a Hauptelement (z. B. Liste statt Kacheln, Zeitleiste statt Karten, große Zahl statt Diagramm)
   b Anordnung/Reihenfolge der Bereiche auf dem Bildschirm
   c Art der Diagramme und Auswertungen (z. B. Balken statt Ring, Wochenstreifen statt Kurve)
   d Lage und Form der Hauptknöpfe (z. B. Knopf unten breit statt rundes Plus, Wisch- statt Tippen)
   e Gruppierung und Menge der Information (was zusammen steht, wie viel auf einen Blick)
   f Aufteilung der Bildschirme (was der Marktführer auf zwei Bildschirmen zeigt, anders zusammengefasst oder getrennt)
2. Markenzeichen: Jede App hat mindestens 2 eigene, sofort sichtbare Elemente, die der Marktführer nicht hat (z. B. eine eigene Tagesübersicht, ein eigenes
   Diagramm, eine eigene Art der Eingabe). Sie stehen auf dem Startbildschirm und sind in `abstand.markenzeichen` beschrieben.
3. Gleich bleiben darf nur: die Schritte der Hauptaufgabe in sinnvoller Reihenfolge, die Menüleiste unten (Apple-Standard), übliche Apple-Bedienelemente und
   allgemein übliche Begriffe. Das ist Bedienbarkeit, keine Kopie.
4. Gegenprobe verschärft: das zweite Modell sieht ALLE Platz-1-Bildschirme neben denen des Marktführers, als Graustufen-Bild (ohne Farben und Namen), und
   beantwortet: „Würde ein Nutzer das für dieselbe App, eine Kopie oder eine klar andere App halten?“ Nur „klar andere App“ besteht. So zählt der Aufbau, nicht die Farbe.
5. Grenze nach unten: Eigenständigkeit darf die Bedienung nicht verschlechtern. Kriterium A (Hauptaufgabe schnell) darf durch den Umbau nicht unter 4 Punkte fallen.
6. Nachprüfung jetzt in jedem App-Chat für alle Bildschirme; Durchfallende Bildschirme im Aufbau neu entwerfen (Ablauf und Funktionen bleiben). Ergebnis je Bildschirm
   in `abstand` (Aufbau-Punkte a–f gleich/anders, Ergebnis der Gegenprobe) und in Apps/<App>/entwuerfe/bewertung.md. Ohne Pause weiterbauen.

## Nachtrag 14.12.2026 ca. 17:45 Wien: Design-Abstimmung Claude ⇄ Astra (GPT-6.3) für alle Entwurfs-Auswahlen (Inhaber, bindend, alle Apps)
Inhaber: „… überarbeite nochmal alles … neue optimale Wahl … von 2 Prüfern durchgewunken … mit Astra, dem neuen Modell 6.3 … so lange miteinander diskutiert,
bis ihr beide eine Auswahl habt, die ihr am besten findet nach allen Kriterien.“ Ziel: Platz 1 ist klar eigenständig UND besser, eindeutiger, verständlicher,
leichter zu bedienen als der Marktführer.
Ablauf je App (Konzept 15:40, 16:30, 17:00, 17:15, 17:30 muss vorher umgesetzt sein):
1. Claude (App-Chat) überarbeitet alle Bildschirme und Grundstile nach allen Regeln, bewertet A–F und Abstand, wählt Platz 1 je Bildschirm.
2. Astra-Runde 1 (blind): über qa/gegenlesen.py (Standardmodell jetzt gpt-6.3-astra) mit Auftrag docs/qualitaet/gegenlesen/eingabe/design-<app>-auftrag.md
   und den Bildern aller Varianten + Marktführer (je Lauf höchstens 16 Bilder, sonst in Teile je Bildschirmgruppe). Astra bewertet A–F und Abstand OHNE unsere
   Wahl zu kennen und nennt je Bildschirm seinen Platz 1 mit Verbesserungen.
3. Runde 2–3 (Erwiderung): Bei Abweichung schreibt Claude eine Stellungnahme oder verbessert den Entwurf (oder übernimmt Astras Vorschlag); Astra antwortet.
   Höchstens 3 Runden je App. Einig = beide nennen dieselbe Variante als beste und kein Einwand mit Gewicht „hoch“ bleibt.
4. Keine Einigung nach 3 Runden: die Variante mit der höheren Durchschnitts-Summe beider Bewerter; Streitpunkt als Frage auf die Projektseite (mit Bildern),
   gebaut wird trotzdem sofort mit diesem Ergebnis.
5. Ergebnis: Apps/<App>/entwuerfe/abstimmung.md (Runden, Punkte beider, Einigung), Entwurfs-Frage mit `bewertung` (Claude, Astra), `abstand`, `einigung`.
Kosten: Astra ca. 0,05–0,30 $ je Aufruf (8 $/40 $ je 1 Mio. Token, Quelle: Preislisten OpenRouter u. a., 14.12.2026). Rahmen für diese Abstimmung über alle Apps:
höchstens 40 $ (Freigabe Inhaber durch seinen Auftrag 14.12.); jede Zeile in docs/qualitaet/kosten.md; bei 40 $ anhalten und als Frage melden.
Reihenfolge der Läufe: Workflow „Konzept-Gegenlesen“ läuft nacheinander; jede App trägt ihre Zeile in docs/qualitaet/gegenlesen/anfrage.txt ein (fetch + rebase).

## Nachtrag 14.12.2026 ca. 18:15 Wien: Vorab-Zusage für Platz 1 nach Astra + kein „KI-Look“ (Inhaber, bindend, alle Apps, Anforderung jeder App)
### A. Vorab-Zusage
Inhaber: „Nachdem Sie diese 3 Runden mit Astra gemacht haben, bekommen Sie von mir für die dann vorgesehene Platz 1 automatisch eine Zusage unter der Prämisse,
dass die anderen Entwürfe … beibehalten werden.“
- Das Ergebnis der Design-Abstimmung (Nachtrag 17:45, auch der Fall „keine Einigung“ → höhere Durchschnitts-Summe) gilt als vom Inhaber freigegeben. Keine Frage mehr
  dazu auf die Projektseite; dort nur noch als „erledigt – vorab freigegeben“ mit Bildern zum Ansehen.
- Alle übrigen Entwürfe und Grundstile bleiben erhalten (Apps/<App>/entwuerfe/ mit Bildern, HTML und Bewertung) und sind in der App so angelegt (zentrale Stil-Werte,
  austauschbare Bildschirm-Bausteine), dass der Inhaber später jederzeit auf einen anderen Entwurf wechseln kann.
### B. Kein KI-Look („nicht gevibe-codet“)
Inhaber: „Die Apps sollen nicht typisch aussehen, als wenn die gevibe-codet wurden mit Claude oder Astra … im Moment sehen die Apps alle sehr ähnlich aus …
sieht eher nach günstiger Produktion aus … Ich möchte, dass möglichst kein KI-Design dabei entsteht.“ Feste Anforderung jeder App (auch in Apps/<App>/SOLL.md
als eigener Punkt „Kein KI-Look“ aufnehmen):
1. Verbotene KI-Standardmuster (höchstens 1 davon je App, begründet): alles in gleich runden Karten mit weichem Schatten; Kachel-Raster 2×2 mit Zahl + grauem
   Untertitel; Symbol im farbigen Kreis/Quadrat vor jeder Zeile; Begrüßung „Guten Morgen, …“ als Kopf; Fortschrittsring als Hauptelement; Verläufe (Lila/Blau,
   Pastell) und Glas-Effekte; Emoji als Symbole; Funkel-/„KI“-Symbole; nur Systemschrift ohne eigene Rangordnung; überall Titel + grauer Untertitel; gleiche
   Abstände überall; zentrierte Leer-Zustände mit Symbol, Satz und Knopf; Creme-Hintergrund mit Grün/Rost; jede Seite nach derselben Schablone.
2. Pflicht stattdessen (wie bei einer Design-Agentur): eigenes Raster mit bewusster Ungleichheit (Wichtiges groß, Nebensachen klein); eigene Schrift-Rangordnung
   (mind. 3 klar verschiedene Stufen); eigene Symbole oder konsequent umgestaltete Symbole im App-Stil; Diagramme und Fortschritt passend zur Sache der App
   erfunden (nicht Standard-Ring/Standard-Balken); echte Beispielinhalte statt Platzhalter; eine eigene Sprache in den Texten (Tonfall der Zielgruppe);
   Details mit Absicht (Linien, Kanten, Stempel, Etiketten, Papier, Material – passend zum Thema); Bewegung nur mit Bedeutung.
3. Unterschied zu den anderen Apps: Stilregister (koordination/STILREGISTER.md) zusätzlich um „Hauptelement Startbildschirm“ und „Diagrammart“ ergänzen; keine zwei
   Apps mit gleichem Startaufbau.
4. Prüfung (Teil der Astra-Abstimmung): Beide Prüfer (Claude-Unter-Agent ohne Vorwissen und Astra) beantworten blind: „Wirkt diese App wie mit KI-Standard
   gebaut (vibe-coded) oder wie von einer Design-Agentur gestaltet?“ und „Ähnelt sie einer der anderen Apps (Bilder beigelegt)?“ Nur „Agentur“ und „nein“
   bestehen. Kriterium E (Eigenständigkeit) umfasst ab jetzt ausdrücklich „kein KI-Look“; durchgefallen = nicht Platz 1.
5. Bestehende, schon gebaute Bildschirme werden im Zuge der Abstimmung umgestaltet; Funktionen und Abläufe bleiben.

## Nachtrag 14.12.2026 ca. 18:35 Wien: Astra entwirft immer selbst mit; gemeinsame Wahl; Platz 1 wird ohne Rückfrage gebaut (Inhaber, bindend, alle Apps; ergänzt 17:45 und 18:15 A)
Inhaber: „… eigentlich sollte Astra auch eigene Entwürfe immer machen, damit man generell mehr Auswahl hat … dass dann sowohl Claude als auch Astra über alle Entwürfe
gleichfalls entscheidet und dann das Beste aussucht, nach den schon festgelegten Kriterien … bis zu 3 Abstimmungsrunden … dass … das, was Platz 1 geworden ist für jeden
einzelnen Bildschirm, dann auch ausgeführt wird und automatisch ausgeführt wird, ohne mich noch mal zu fragen.“
1. Astra entwirft IMMER selbst: Für jede App und jeden Bildschirm liefert Astra (GPT-6.3, über qa/gegenlesen.py, Auftrag design-<app>-entwurf-auftrag.md) mindestens
   2 eigene Varianten als statisches HTML (Handy 390×844, Farben/Schriften nur über die CSS-Variablen der Grundstile) und mindestens 1 eigenen Grundstil.
   Astra bekommt dazu das Soll der App, die Bilder des Marktführers und alle Regeln (16:30, 17:15, 17:30, 18:15 B), aber NICHT unsere Entwürfe (unabhängig).
   Der App-Chat rendert Astras HTML zu Bildern und legt sie mit Marke „Entwurf Astra“ neben die eigenen (Apps/<App>/entwuerfe/astra/).
2. Gleichberechtigte Wahl: Claude (App-Chat + Unter-Agent ohne Vorwissen) und Astra bewerten ALLE Entwürfe (eigene, Astras, ohne Marktführer-Nachzeichnung) blind
   nach A–F, Mindestabstand (17:15/17:30) und KI-Look-Prüfung (18:15 B). Jeder nennt je Bildschirm seinen Platz 1.
3. Bis zu 3 Abstimmungsrunden mit Begründung, Verbesserungen erlaubt (beide dürfen einen Entwurf verbessern, auch zusammenführen). Einigung = beide nennen dieselbe
   Variante. Ohne Einigung nach Runde 3: höchste Durchschnitts-Summe beider.
4. Ausführung ohne Rückfrage: Das Ergebnis ist vom Inhaber vorab freigegeben (18:15 A). Der App-Chat baut Platz 1 jedes Bildschirms und den gewählten Grundstil
   SOFORT in die App ein (Prüflauf, TestFlight wie üblich), ohne Frage auf der Projektseite. Alle anderen Entwürfe bleiben erhalten und austauschbar.
5. Kostenrahmen für Abstimmung + Astra-Entwürfe über alle Apps: höchstens 60 $ (ersetzt 40 $), jede Zeile in docs/qualitaet/kosten.md; bei Erreichen melden.

## Nachtrag 14.12.2026 ca. 19:00 Wien: Die übrigen 23 App-Ideen aus dem Branchenreport werden ebenfalls gebaut (Inhaber, bindend)
Inhaber: „Mach wirklich die letzten 23 Apps auch noch hinzu und arbeite diese genauso ab wie alle anderen Apps auch. Das gleiche Vorgehen und auch die gleichen Dinge,
die beim letzten Mal besprochen sind.“
- Neu (23): Reserve 11 (Partnersuche, VPN, Sprachen lernen, Börse, Instrument lernen, Haushaltsbuch, Flug-Tracker, Medizin-Wissen, Preisalarme, Führerschein-Theorie,
  Fahrzeug-Check), bisher aussortiert 10 (KI-Chat, Foto-/Video-Bearbeitung, Scanner & PDF, Handy-Speicher aufräumen, TV-Fernbedienung, Übersetzer, Laufen & Rad,
  Pflanzen bestimmen, Astrologie, Sammelklagen), dazu Rang 11 Hausaufgaben-Hilfe und Rang 7 Getrennte Eltern.
- Weiter ausgenommen: Rang 10 „Familie orten“ (Inhaber 13.12.: Nein zum Teilen des Standorts; Kernfunktion ginge nicht ohne). Getrennte Eltern nur mit Daten auf
  dem Gerät (Austausch nur per eigenem Export des Nutzers).
- Gleiches Vorgehen wie alle Apps (alle Nachträge vom 14.12.), Startaufträge koordination/start/<id>.md, Projekte auf der Projektseite (Aufgaben-Vorlage 29 Schritte).
- Daten, die das Handy verlassen, sind bei diesen Apps erlaubt, wenn sie die Kernfunktion sind (z. B. KI-Chat, Preisalarme, Flug-Tracker, Partnersuche), immer im
  Datenblatt; sonst bleibt alles auf dem Gerät. Geld, Verträge (Server, Datenlizenzen, amtlicher Fragenkatalog), Rechtsfragen (Medizin, Börse, Sammelklagen,
  Hausaufgaben, Partnersuche/Jugendschutz) bleiben Fragen an den Inhaber; bis dahin wird mit Annahmen bis kurz davor gebaut.
- Gefahr Apple 4.3 (volle Kategorien): jede dieser Apps braucht eine klar eigene Nische und eigenen Nutzen, im Soll begründet.
- Ausführung: Konto 2 (Hauptarbeit bis Mi 16.12. 9:00); so viele parallel, wie der Verbrauch von Konto 2 (bis ca. 90 %) erlaubt, Reihenfolge wie oben; Rest in
  der Warteschlange ohne Pause nachziehen.

## Nachtrag 14.12.2026 ca. 19:15 Wien: Hürden merken, aber nie deswegen anhalten; Design-Team Claude + Astra überall sofort (Inhaber, bindend, ALLE Projekte)
Inhaber: „Sämtliche Rechtsfragen oder Dinge, die noch im Raum stehen … wir müssen uns die merken. Das bedeutet aber nicht, dass wir nicht auch mit der Ausarbeitung
… weitermachen. Das gilt auch für die bisherigen Projekte … das sind noch To-Dos … Und dennoch sollen die Apps … ausgearbeitet werden.“
1. Jede offene Hürde (Recht, Geld, Verträge, Lizenzen, Daten verlassen das Handy, Abstimmung mit Dritten, Apple-Regeln) wird als To-do festgehalten:
   Zeile in koordination/HUERDEN.md (Projekt, Hürde, Art, was zu tun ist, wer, bis wann: „vor Veröffentlichung“) und in projekte/<id>.json unter `aufgaben`
   (phase „Veröffentlichung“, titel „Hürde: …“, status „offen“).
2. Keine Hürde hält die Ausarbeitung auf: Leitbild, Soll, Entwürfe, Bau, Tests, Sprachen, TestFlight laufen vollständig weiter, mit begründeten Annahmen. Erst das
   Einreichen bei Apple (und echtes Geldausgeben/Vertragsschluss) wartet, bis die Hürden der App erledigt sind. Ersetzt jede frühere Regel, die wegen
   Recht/Daten/Geld „nur bis kurz davor“ bauen ließ (auch Nachtrag 19:00).
3. Für ALLE Apps (bisherige 20 und neue 23) gilt ab sofort das Design-Team Claude + Astra (Nachträge 17:45, 18:15, 18:35): Astra entwirft mit, gemeinsame
   Bewertung aller Entwürfe, bis zu 3 Abstimmungsrunden, Platz 1 sofort bauen. Jetzt damit beginnen (Läufe über den Workflow „Konzept-Gegenlesen“ nacheinander).

## Nachtrag 14.12.2026 ca. 19:30 Wien: Mindestumfang der Marktführer-Recherche (Inhaber, bindend, ALLE 43 Apps, auch nachholen)
Inhaber: umfangreiche Recherche „im Internet, bei YouTube und sonst wo … Design, Funktionen, Funktionalität, wie etwas funktioniert … mindestens so gut … wie der Marktführer“.
Ist-Stand 14.12. (ehrlich): 16 Apps je 4–11 Videos über Gemini ausgewertet; Fangbuch und Wandklar keine; GainPlate am gründlichsten (ganze Bildschirmaufnahmen
MacroFactor/BULKR Bild für Bild); Internet-Recherche je App in LEITBILD.md (80–170 Zeilen), Tiefe unterschiedlich, Quellen oft ohne Link.
Mindestumfang je App ab jetzt (fehlende Teile nachholen, ohne den Bau anzuhalten):
1. Videos: mind. 15 je App (Rundgang/Walkthrough des Marktführers, Anleitungen, Testberichte, Vergleiche, auch 1–2 Videos der Nr. 2 und 3); die wichtigsten
   Abläufe (Einstieg, Hauptaufgabe, Auswertung/Fortschritt, Bezahlseite) Bild für Bild (wie MacroFactor bei GainPlate). Über den Video-Chat (Gemini), Kosten in kosten.csv.
2. Internet: App-Store-Seiten DE/US (Text, alle Bildschirmfotos, Versionsverlauf), alle Hilfe-/Support-Artikel, mind. 40 Nutzerbewertungen (davon die Hälfte 1–3 Sterne:
   was fehlt, was nervt), Testberichte und Foren (Reddit u. a.), Preise und Bezahlseite. Jede Quelle mit Link und Abrufdatum.
3. Ergebnis: Funktionsliste des Marktführers vollständig (jede Funktion: haben wir / besser / bewusst nicht), Bedienwege-Karte, Design-Merkmale, Schwächen = unsere
   Chancen. Astra liest die Funktionsliste gegen (fehlt etwas?).
4. Projektseite: Aufgaben „Recherche Videos (Anzahl)“ und „Recherche Internet (Quellen)“ mit Zahlen im Ergebnis.

## Nachtrag 14.12.2026 ca. 19:40 Wien: Name und Logo ebenfalls im Team Claude + Astra (Inhaber, bindend, ALLE Apps)
Inhaber: „Beratschlage genauso wie du beim Design vorgehst, über das Logo und über den Namen mit Astra, auch mehrere Durchläufe, und beide sollen Vorschläge generieren
und dann miteinander interagieren und abstimmen. Und dann nach den mehrfachen Abstimmungsrunden wird dann etwas genommen.“
1. Name: Claude und Astra schlagen unabhängig je mind. 8 Namen vor (kurz, gut sprechbar in DE/EN/FR/ES/IT/PT/NL/PL, keine Bedeutung, die in einer dieser Sprachen
   peinlich ist, App-Store-Name frei, keine bekannte Marke; Prüfung: App-Store-Suche, DPMA/EUIPO-Markensuche, Domain .app/.de/.com frei – Ergebnis je Name notieren).
   Kriterien: merkbar, sagt den Nutzen, unterscheidbar vom Marktführer und von unseren anderen Apps, gut als App-Symbol-Beschriftung (≤ 12 Zeichen).
2. Logo/App-Symbol: Claude und Astra entwerfen unabhängig je mind. 3 Symbole (SVG, passend zum gewählten Grundstil, kein KI-Look, kein Verlauf/Glanz-Standard,
   auf 60×60 Pixel noch klar erkennbar, hell und dunkel), dazu Probebild „Startbildschirm des iPhones“ zwischen anderen Apps.
3. Gemeinsame Bewertung aller Vorschläge (blind, wer was gemacht hat), bis zu 3 Abstimmungsrunden mit Verbesserungen, dann Einigung oder höchste Durchschnitts-Summe.
4. Ergebnis wird ohne Rückfrage übernommen (wie Design, Nachtrag 18:15 A); alle anderen Vorschläge bleiben in Apps/<App>/marke/ erhalten. Marken- oder
   Namensrisiko → Eintrag in koordination/HUERDEN.md (vor Veröffentlichung prüfen), Arbeit läuft weiter.
5. Kosten laufen im gleichen Astra-Rahmen (jetzt höchstens 80 $ gesamt für Design, Name und Logo aller Apps).

## Nachtrag 14.12.2026 ca. 19:50 Wien: Internationaler Name, Reihenfolge Name → Logo → Design, alles passt zusammen (Inhaber, bindend, Anforderung ALLER Apps)
Inhaber: „Der Name sollte eher international sein … für verschiedene Länder taugt … sämtliche Apps … mehrsprachig … immer eine Umstellung der verschiedenen Sprachen
vorsehen … Das Logo muss zum Namen passen und … das Design auch zum Namen … in sämtlichen Anforderungen für alle Projekte festschreiben.“
In jedes Apps/<App>/SOLL.md als eigener Abschnitt „Marke und Gestaltung“ aufnehmen:
1. Internationaler Name: ein Name für alle Länder (nicht deutsch, kein Wortspiel, das nur in einer Sprache geht), leicht auszusprechen und zu schreiben in DE, EN, FR, ES,
   IT, PT, NL, PL; keine unpassende Bedeutung in diesen Sprachen; als Marke in EU/USA nicht belegt; App-Store-Name weltweit frei. Der Untertitel im App Store
   wird je Sprache übersetzt, der Name bleibt gleich.
2. Mehrsprachig von Anfang an: 8 Sprachen und Sprachumschalter in der App (Profil → Sprache, sofort wirksam), App-Store-Texte und Bildschirmfotos je Sprache
   (gilt weiter, SOLL.md 04:30/04:40).
3. Reihenfolge und Zusammenhang: (a) Name (Claude + Astra, 19:40) → (b) Markenidee in einem Satz (wofür der Name steht, Gefühl, Bildwelt) → (c) Logo/App-Symbol
   aus Name und Markenidee → (d) Grundstile werden aus derselben Markenidee abgeleitet (Farben, Schrift, Formen, Symbole, Tonfall der Texte) → (e) Bildschirm-
   Varianten in diesen Grundstilen. Name, Logo und Design müssen sichtbar zusammengehören.
4. Abstimmung: In jeder Stufe schlagen Claude und Astra unabhängig vor, bewerten blind gemeinsam, bis zu 3 Runden, dann wird übernommen (ohne Rückfrage). Zusatzkriterium
   in jeder Stufe: „passt zu Name und Markenidee“ (in E Eigenständigkeit/Marke eingerechnet).
5. Ist ein App-Name schon gesetzt, wird er nach Punkt 1 geprüft; fällt er durch, neuer Name nach 19:40, danach Logo und Design auf den neuen Namen abstimmen
   (Funktionen und Abläufe bleiben). Ergebnis in Apps/<App>/marke/ (Name, Markenidee, Logo-Dateien, abgeleitete Grundstile, alle verworfenen Vorschläge).

## Nachtrag 14.12.2026 ca. 20:00 Wien: Arbeit läuft weiter, wenn der Computer zugeklappt ist (Inhaber, ausdrücklich, beide Konten, ALLE Projekte und Aufgaben)
Inhaber: „… wenn der Computer zugeklappt wird, dass die Arbeit dann weitergeht … gilt für alle Projekte und alle Aufgaben … Zugang 1 und Zugang 2 sollten das beide beherzigen.“
Bekräftigt Nachtrag 18:25 für ALLE Projekte (Apps, Apotheken-Gehirn, KI-Baukasten, Milchglas, Hilfsprojekte): nur Cloud-Chats und GitHub Actions; jeder arbeitende
Chat sorgt dafür, dass er wieder geweckt wird (Konto 2: eigener stündlicher Wecker; Konto 1: Wecker der Steuerung bzw. Tagesrunde); Ergebnisse nach jedem Schritt
ins Repo, damit ein Nachfolger jederzeit weitermachen kann. Nichts, was nur am Mac läuft, darf andere Arbeit aufhalten.

## Nachtrag 14.12.2026 ca. 20:20 Wien: OpenAI aufgeladen (200 €), Astra-Rückstand nachholen (Inhaber, bindend)
Inhaber hat 200 € OpenAI-Guthaben aufgeladen: „schaue, wo die Arbeit gestockt hat, wo keine Abstimmung mit ChatGPT stattgefunden hat und hole das nach“.
1. Kostenrahmen Astra (Design, Name, Logo, Gegenlesen) für alle Apps: das aufgeladene Guthaben (ca. 215 $), ersetzt 80 $. OpenAI-Monatsgrenze 50 € gilt nicht mehr.
   Erwartung 5–8 $ je App. Bei weniger als 20 $ Rest: nur noch Apps mit dem größten Fortschritt, als Frage melden.
2. Warteschlange: Alle offenen Zeilen in docs/qualitaet/gegenlesen/anfrage.txt (ca. 60, seit 17:27 Wien wegen leerem Guthaben gescheitert) werden abgearbeitet;
   je Lauf höchstens 8 Aufträge. Läufe nie parallel anstoßen (sonst werden sie abgebrochen): Wer feststellt, dass offene Zeilen da sind und kein Lauf „Konzept-
   Gegenlesen“ läuft, startet einen (gh api -X POST repos/nielspiter/Neue-App/actions/workflows/gegenlesen.yml/dispatches -f ref=claude/project-thread-cznay1).
3. Jeder App-Chat: Ergebnis von Astra abholen (docs/qualitaet/gegenlesen/<name>.md), Runde 2/3 anstoßen, Ergebnis einbauen. Was mit „Astra wartet auf Guthaben“
   übersprungen wurde, jetzt nachholen (Entwürfe, Abstimmung, Name, Logo, Funktionsliste). Hürde „OpenAI-Guthaben“ in HUERDEN.md und Aufgaben auf erledigt setzen.

## Nachtrag 14.12.2026 ca. 23:40 Wien: Dauerregel Recherche gilt für ALLE Softwareprojekte; Nachbesserung bisheriger Entwürfe; Schutz gegen leeres Guthaben (Inhaber, bindend)
Inhaber: Recherche, Design, Funktionen, Bedienung, Name, Logo, Mehrsprachigkeit „dauerhaft für alle Softwareprojekte, auch Apps und andere Projekte, den KI-Baukasten,
Apotheken-Gehirn, Milchglas und zukünftige Projekte … dezentral festgeschrieben … beide Zugänge … ununterbrochen“. Vorher (Google im Minus, OpenAI leer) wurde
teils mit zu wenig Videos und ohne Astra entschieden.
1. Geltung: docs/LEITBILD_VERFAHREN.md „Dauerregel: Recherche, Bildschirm-Katalog, Designvorlagen, Name und Logo“ (Variante C: 45 Videos Nr. 1 + 15 Nr. 2 + 15 Nr. 3,
   Bildschirm-Katalog, ≥ 6 Designvorlagen je 3 von Claude und Astra, kritische Besprechung, Platz 1 wird umgesetzt; Name und Logo genauso) und alle Nachträge
   14.12. gelten für JEDES Softwareprojekt: Apps, Apotheken-Gehirn, KI-Baukasten, Milchglas, künftige. Bei Projekten ohne App-Store-Marktführer gilt als Nr. 1–3
   das führende Produkt der Branche (Apotheke: Warenwirtschaft/Assistenz-Systeme für Apotheken; Baukasten: Betriebs-Software für kleine Betriebe; Milchglas:
   vergleichbare Mac-Apps) – Recherche, Bildschirm-Katalog, Design-Team und Abstimmung genauso. Die Chats dieser Projekte übernehmen das in ihre Soll-Konzepte
   (Apotheke/Baukasten: Repo apotheken-gehirn, docs/baukasten/SOLLKONZEPT.md und Apotheken-Soll).
2. Nachbesserung (Pflicht): Sobald für eine App mehr Videos ausgewertet sind als beim letzten Entwurf (spätestens bei 30, 45 und 75) und der Bildschirm-Katalog
   vorliegt, prüft der App-Chat Funktionsliste, Bedienwege, Designvorlagen, Bildschirm-Platz-1, Name und Logo erneut gegen den Katalog (Claude + Astra, bis zu 3 Runden).
   Was besser wird, wird eingebaut (ohne Rückfrage); was gleich bleibt, mit Begründung „bestätigt mit N Videos“. Notiz in Apps/<App>/entwuerfe/abstimmung.md.
3. Freigabe-Sperre: Keine App geht in die Phase „Veröffentlichung“, bevor (a) Variante C ausgewertet ist (oder alle vorhandenen Videos, Lücke benannt), (b) der
   Bildschirm-Katalog fertig ist, (c) Design, Name und Logo mit Astra abgestimmt sind. Bauen und TestFlight laufen vorher weiter.
4. Schutz gegen leeres Guthaben: Meldet Google (402/Rechnung) oder OpenAI (insufficient_quota) einen Fehler, schreibt der Chat sofort eine Zeile „GUTHABEN“ in
   koordination/meldungen/an-steuerung.md und eine Aufgabe-Frage an den Inhaber auf der Projektseite (mit Klick-Anleitung), merkt sich alle betroffenen Schritte als
   „nachholen“ und holt sie nach dem Aufladen automatisch nach. Entscheidungen, die ohne Videos/Astra fielen, gelten nur als vorläufig.
5. Projektseite: Spalte „Recherche“ je Projekt (Videos / Ziel 75, Astra-Ergebnisse) aus koordination/projektseite/recherche.json; der Video-Chat und die Tagesrunde
   halten sie aktuell.

## Nachtrag 14.12.2026 abends: Apotheken-Gehirn und KI-Baukasten nur Funktionslogik, Milchglas wie Apps (Inhaber, bindend)
Apotheken-Gehirn und KI-Baukasten: bestehendes Design bleibt; Recherche (viele Videos über Gemini, Internet) dient dem Verstehen und Nachbauen der Funktionslogik (Datenfluss Eingabe → Verarbeitung → Ausgabe, Auswertungen, Rechenwege); Astra liest die Kataloge gegen. Keine Design-, Namens- oder Logo-Runden dort. Milchglas: volles Verfahren wie die 43 Apps. Details im Repo apotheken-gehirn: REGELN-ALLGEMEIN.md, Pakete AP-0287, BK-0008, MG-0025.

## Nachtrag 14.12.2026 ca. 22:00 Wien: Engstellen früh erkennen und zuerst beseitigen (Inhaber, bindend, alle Projekte, beide Konten)
Inhaber: „Bitte strategische Engstellen erkennen und frühzeitig begegnen … wenn der gesamte Prozess angehalten wird … dass kein richtiger Name entsteht … dann hat das
Priorität, dann muss die Engstelle erstmal beseitigt werden, damit die Arbeit nicht steht.“
1. Engstelle = ein Schritt, auf den andere Arbeit wartet (z. B. Name → Logo → Design → Store-Texte; Guthaben; Zugang; ein Prüflauf, der alle Bauten blockiert).
   Engstellen haben Vorrang vor allem anderen; Aufträge, die nur verfeinern, warten.
2. Astra: Aufträge zu Name, Logo/Symbol, Marke oder mit „prio“ im Namen werden automatisch zuerst geschickt (qa/gegenlesen.py sortiert sie nach vorn). Jeder Lauf
   schickt jetzt bis zu 24 Aufträge, 6 gleichzeitig (vorher 8 nacheinander) – etwa viermal mehr Durchsatz. Bereits Erledigtes wird nicht erneut geschickt.
   Blockierende Aufträge benennen: frage-name-…, frage-symbol-…, frage-logo-… oder frage-prio-….
3. Nie warten: Solange Astra noch nicht geantwortet hat, arbeitet der Chat mit dem Claude-Platz-1 weiter (vorläufig) und baut das Astra-Ergebnis später ein.
4. Steuerrunde (alle 3 Std.) prüft Engstellen: Warteschlangenlänge und Wartezeit bei Astra und Gemini, Apps, deren Name/Logo seit über 6 Std. offen ist,
   Guthaben, hängende Prüfläufe. Gegenmaßnahme sofort (Lauf anstoßen, Priorität setzen, Parallelität erhöhen, Frage an den Inhaber bei Geld/Zugang).

## Nachtrag 14.12.2026 ca. 22:10 Wien: Grundregel „Stau zuerst“ für alle knappen Mittel (Inhaber, bindend, alle Projekte, beide Konten)
Inhaber: „Die Ressourcen werden so vergeben nach dem Motto, welche Aufgabe vermeidet, dass viel Arbeit behindert wird … wo es den größten Stau zu verhindern gilt …
wenn die Staus beseitigt sind, kann man wieder der Reihenfolge nacharbeiten. Das Ziel ist, mit allen Aufgaben möglichst schnell fertig zu werden.“
1. Knappe Mittel: Astra (OpenAI), Gemini (Google), GitHub-Mac-Rechner (Bau und Prüfläufe), Arbeitszeit der Chats in Konto 1 und 2, Aufmerksamkeit des Inhabers.
2. Vergabe: Jedes knappe Mittel bekommt zuerst die Aufgabe, an der am meisten andere Arbeit hängt (Zahl der wartenden Schritte × Zahl betroffener Apps).
   Faustregel der Stufen: Zugang/Guthaben > Name/Logo/Marke > Grundstil/Design-Abstimmung > Bau-/Prüflauf, der eine Testversion freigibt > Recherche-Lücken
   (Apps mit den wenigsten Videos) > Verfeinerung, Texte, Übersetzungen. Gleiche Stufe: alte Reihenfolge.
3. Ist kein Stau mehr da, wird wieder in der normalen Reihenfolge gearbeitet. Ziel bleibt: alle Aufgaben aller Projekte so schnell wie möglich fertig.
4. Umsetzung: qa/gegenlesen.py sortiert die Astra-Warteschlange nach Stau-Stufe (Funktion stau); der Video-Chat wertet zuerst die Apps mit den wenigsten
   Videos aus; Bauläufe bündeln (höchstens 5 Macs gleichzeitig), Läufe, die eine Testversion freigeben, zuerst; die Steuerrunde (alle 3 Std.) misst die
   Staus (Warteschlangen, Wartezeiten, blockierte Apps) und verteilt Konto 1/2 und Chats dorthin, wo am meisten wartet.

## Klarstellung 14.12.2026 ca. 22:20 Wien (Inhaber): „Nichts doppelt“ heißt nur: derselbe, schon beantwortete Auftrag wird nicht noch einmal geschickt
Astra entwirft weiterhin IMMER selbst mit (Designvorlagen, Bildschirme, Name, Logo) – kein Schritt fällt weg. Astra überstimmt Claude nicht und Claude nicht Astra:
Entwürfe beider werden gegenseitig bewertet, verbessert und in bis zu 3 Runden abgestimmt; es gewinnt, was am Ende für beide das beste Ergebnis ist.
Jede neue Runde ist ein neuer Auftrag (…-2, …-3) und wird selbstverständlich geschickt. „Stau zuerst“ ändert nur die Reihenfolge: Um einen Stau zu lösen,
darf zwischen Projekten gesprungen werden; danach geht es in der normalen Reihenfolge weiter. Inhalt und Umfang der Abstimmung bleiben gleich.

## Nachtrag 14.12.2026 ca. 22:40 Wien: Wecker-Ordnung – keine Wecker, die Arbeit blockieren (Inhaber, bindend, beide Konten, alle Projekte)
Inhaber: „Chats bleiben liegen … Scan-Projekt war pausiert, und der Grund war, dass irgendwelche Wecker aktiv sind, hin und her springen … Thematik lösen … Projekt insgesamt überarbeiten.“
Befund Konto 1 (14.12. 22:35): 20 stündliche Wecker weckten noch alte Konto-1-App-Chats, obwohl Konto 2 die Apps übernommen hatte; diese schrieben Übergaben ins Repo und
konnten laufende Prüfläufe von Konto 2 abbrechen („bitte keinen Push auf den Zweig, bricht den Lauf ab“). Alle 20 sind abgeschaltet, dazu 2 scheiternde Steuerungs-Wecker.
Regeln ab sofort:
1. Genau EIN Besitzer je App: Der arbeitende Chat trägt sich in koordination/projektseite/projekte/<id>.json unter `besitzer` ein (Konto, Chat-Titel, Sitzungs-ID, Zeit) und
   erneuert das bei jedem Wecker. Nur der Besitzer pusht auf den App-Zweig. Alle anderen Chats lassen den App-Zweig in Ruhe (Hinweise nur über cznay1-Dateien).
2. Genau EIN Wecker je arbeitendem Chat, und nur auf den Besitzer. Wer einen Nachfolger startet, schaltet den alten Wecker ab (update_trigger enabled=false) und legt
   den neuen auf den Nachfolger. Wecker auf archivierte, beendete oder fremde Chats werden abgeschaltet.
3. Ein Wecker unterbricht nie laufende Arbeit: Wecker-Text immer „Wenn du gerade mitten in einer Aufgabe bist, mach einfach weiter; ein Wecker ist kein Anlass zu
   pausieren oder neu zu beginnen.“ Wecker-Abstand mindestens 60 Minuten, Minute je App verschieden.
4. Nie auf einen Zweig pushen, auf dem gerade ein Prüflauf läuft, wenn man nicht der Besitzer ist; der Besitzer bündelt Pushes (ein Lauf zur Zeit je App).
5. Keine Doppelarbeit über Konten: Hat eine App einen Besitzer, der in den letzten 2 Stunden gearbeitet hat, startet niemand einen zweiten Chat dafür.
   Ruht der Besitzer länger als 3 Stunden, darf die Steuerung (Konto 1 oder 2) einen Nachfolger starten und wird neuer Besitzer.
6. Aufräumen jetzt: Jede Steuerung (Konto 1 und Konto 2) geht einmal alle eigenen Wecker durch (list_triggers) und schaltet ab: Doppelte, solche auf archivierte/
   beendete Chats, solche auf Chats, die nicht Besitzer ihrer App sind. Ergebnis als Zeile in koordination/meldungen/an-steuerung.md. Danach prüft das jede Steuerrunde.

## Nachtrag 14.12.2026 ca. 22:55 Wien: Grundstil LEICHT und MODERN – Vorbild Cal AI (Inhaber, bindend, alle Apps und Milchglas, fester Bestandteil jedes Solls)
Inhaber: „Mir gefällt der grundlegende Stil nicht. Der ist zu schwer und teilweise zu komisch. Er sollte leichter sein … Designvorbild zum Beispiel Cal AI … modernes, leichtes,
gutes Design. Man kann andere Farben und Kompositionen reinmachen, aber es darf nicht zu altbacken … Nicht zu klobig und zu simpel und wie in einer PowerPoint-Präsentation,
auf gar keinen Fall, sondern eher leichter. Als fester Bestandteil für die Projekte.“
1. Stil-Vorbild für ALLE Apps: die Anmutung von Cal AI (bzw. der früheren GainPlate-Fassung nach diesem Vorbild): hell und luftig, viel Weißraum, ruhige helle
   Hintergründe, klare moderne Grotesk-Schrift mit feinen bis mittleren Strichstärken und großen, leichten Zahlen, dezente Schatten oder feine Linien statt dicker Rahmen,
   sanft gerundete Flächen, wenige gezielte Farbakzente, klare Hierarchie, flüssige Übergänge. Wirkt hochwertig, ruhig, leicht.
2. Eigenständigkeit bleibt: Jede App wählt eigene Akzentfarben, eigene Komposition, eigene Diagramme und Markenzeichen (Regeln 16:30–19:50 gelten weiter), aber
   immer in dieser leichten, modernen Tonlage. Cal AI ist Stil-Vorbild, nicht Kopiervorlage (bei GainPlate, wo Cal AI Marktführer ist, gilt der Mindestabstand).
3. Verboten (zu schwer, komisch, altbacken, „PowerPoint“): dunkle oder dicke Balken und Bänder, schwere Rahmen und harte Kanten als Grundmotiv, Retro-/Papier-/Stempel-/
   Etiketten-Optik, gealterte Texturen, verspielte Schmuckschriften und schwere Serifen-Titel, viele kräftige Farben gleichzeitig, vollgepackte Flächen, klobige
   Knöpfe, Clipart-Symbole, flache „Folien“-Optik mit großen einfarbigen Kästen. (Ersetzt die Beispiele „Stempel, Papier, Etiketten, eckig mit harten Kanten“ aus 16:30
   und 18:15 B – diese sind ab jetzt NICHT mehr erwünscht.)
4. Bewertung: Neues Pflichtkriterium „Leicht & modern“ in E (Eigenständigkeit/Marke) mit Sperrwirkung: wirkt ein Entwurf schwer, altbacken oder wie eine Folie, kann er
   nicht Platz 1 werden. Blindprüfung durch Claude-Unter-Agent und Astra: „Wirkt das leicht und modern wie eine aktuelle Spitzen-App (Bezug Cal AI) – ja/nein?“
5. Umsetzung jetzt: Jede App prüft ihren gewählten Grundstil und Platz 1 gegen diese Regel (Claude + Astra, Stau-Stufe 2). Fällt er durch, wird ein leichter Grundstil
   gewählt bzw. entworfen und eingebaut; Abläufe und Funktionen bleiben. Stilregister um Spalte „leicht/modern geprüft“ ergänzen.

## Nachtrag 14.12.2026 ca. 23:00 Wien: Kein „Claude-Look“ – kein Beige, kein Papyrus (Inhaber, bindend, alle Apps und Milchglas)
Inhaber: „Sie dürfen eben auch nicht so sein, als wenn klar ist, dass es mit KI und mit Claude gemacht wird … Claude hat so einen beigen Ansatz, so einen Papyrus-Ansatz …
das ist zu oft in diesen ganzen Design-Varianten der Fall.“
1. Verboten als Grundton: Beige, Creme, Sand, Elfenbein, Pergament/Papyrus, warmes Off-White mit Braun-/Ocker-/Terrakotta-/Olivtönen, „Papier“-Hintergründe,
   Serifen-Titel im Buch-Stil, gedeckte Erdfarben als Hauptpalette. Auch nicht als eine der Stil-Varianten (keine „Alibi“-Beige-Variante).
2. Stattdessen (passend zu 22:55 „leicht und modern“): neutrale, kühle oder klare Hintergründe (reines Weiß, kühles Hellgrau, sehr helle getönte Flächen),
   frische, eindeutige Akzentfarben je App, moderne Grotesk-Schrift. Dunkle Variante nur als echter Dunkelmodus, nicht als schweres Hauptdesign.
3. Prüfung: Farbwerte jeder Stilvorlage werden automatisch geprüft – Hintergrund darf nicht im Beige-/Creme-Bereich liegen (warmer Farbton mit Sättigung zwischen
   ca. 5 und 35 % bei hoher Helligkeit, z. B. #F4F0E6, #F6F1EA, #FBF7F0 sind verboten). Dazu Blindfrage an Claude-Unter-Agent und Astra: „Sieht das nach
   KI- oder Claude-Standarddesign aus?“ – Ja = nicht Platz 1.
4. Bestehende Entwürfe und gebaute Apps mit Beige-/Papyrus-Anmutung werden bei der Prüfung nach 22:55 gleich mit umgestellt (Stau-Stufe 2). Stilregister: Spalte
   „Hintergrund“ muss den Hex-Wert zeigen.

## Nachtrag 14.12.2026 ca. 23:15 Wien: Freie KI-Modelle („Free LLM API“) als Zusatzhilfe für ALLE Claude-Code-Arbeit (Inhaber, bindend, beide Konten, alle Repos)
Inhaber: „Free LLM API … einrichten … für alle Dinge, die ich mit Claude Code mache, insgesamt für alles … die komplette Claude-Code-Landschaft.“
1. Werkzeug: qa/frei_llm.py (Repo Neue-App) bzw. werkzeuge/frei_llm.py (Repo apotheken-gehirn). Ein Zugang zu den Gratis-Kontingenten von Groq, Cerebras, Mistral und
   NVIDIA, automatischer Wechsel, wenn einer ausgelastet ist. Schlüssel nur als Netzwerk-Secret der Umgebung (nie im Repo oder Chat).
2. Einsatz überall, wo es Claude/Astra entlastet und nichts Heikles berührt: Mitlesen und Gegenlesen (Texte, Funktionslisten, Store-Texte, Übersetzungen der 8 Sprachen),
   Namensideen (als zusätzliche Vorschläge in die Abstimmung), Zusammenfassen öffentlicher Recherche, einfache Prüf- und Sortieraufgaben.
3. Nie: Fotos oder Daten echter Nutzer, Geheimnisse, Apotheken-/Patientendaten, Einsatz in Apps oder Diensten für Kunden (AGB der Gratis-Kontingente), Ersatz für
   Claude oder Astra bei Entscheidungen (Design, Platz 1, Name, Logo bleiben Claude + Astra).
4. Fällt ein Anbieter aus, einfach weiter mit dem nächsten oder ohne – nie deswegen anhalten.

## Nachtrag 14.12.2026 ca. 23:10 Wien: Video-Kostenbremse bleibt bei 250 $ – Recherche reicht mit dem jetzigen Stand + kostenloser Ergänzung (Inhaber, bindend)
Inhaber: „Nein, die Kostenbremse will ich nicht weiter anheben. Zur Not die Anzahl der Videos leicht reduzieren oder wir lassen es erstmal so, wie es ist, aber sehen, dass es ausreicht.“
1. Gemini-Videos: keine weiteren kostenpflichtigen Auswertungen über 250 $ (Schätzung in kosten.csv). Stand 14.12. 23:00: 1.489 Videos, die meisten Apps 30–53 Videos
   (≈ 92–97 % der Erkenntnisse nach Messung Flo). Ziel ist damit „alle bisher ausgewerteten Videos“; 75 je App entfällt. Ändert Dauerregel (LEITBILD_VERFAHREN) und
   Nachträge 19:30/23:40 entsprechend.
2. Apps mit weniger als 30 Videos (Wiederwert 0, Einrichten 15, Wandklar 16, Führerschein 18, Sammelklagen 19, Fangbuch 21, Schwangerschaft/Paket/Haushaltsbuch 23,
   GainPlate 25): Lücke KOSTENLOS schließen – Internet-Recherche durch den App-Chat (App-Store-Seiten und -Bilder DE/US, alle Hilfeartikel, ≥ 40 Bewertungen,
   Testberichte, Foren, Video-Titel/Beschreibungen/Kapitel), Zusammenfassen mit freien KI-Modellen (qa/frei_llm.py) erlaubt. Ergebnis in ZUSAMMENFASSUNG.md der App.
3. Bildschirm-Katalog (BILDSCHIRME.md) aus den vorhandenen Videos erstellen (Werkzeug bildschirme.py) – das ist reine Textarbeit; nur wenn es Gemini-Aufrufe braucht und
   die Bremse erreicht ist, stattdessen von Claude aus den vorhandenen video-*.md schreiben lassen.
4. Nachbesserung (23:40) gilt weiter, aber mit „allen vorhandenen Videos“ statt 30/45/75; Freigabe-Sperre verlangt „alle vorhandenen Videos + Internet-Recherche +
   Katalog“, nicht 75.

## Nachtrag 14.12.2026 ca. 23:25 Wien: PROJEKTSTANDARD DESIGN (Inhaber, bindend, alle Apps, Milchglas, Webseiten) – siehe koordination/DESIGN_STANDARD.md
Inhaber: „fast alle Apps grün, braun, rot … schwerfällig … sieht aus wie von Claude gemacht … billig … individuelles, leichtes Design wie Cal AI oder GainPlate … menschlich.“
Der Standard (helle/weiße Grundlage, feine Karten, SF Pro/moderne Grotesk, je App eine eigene frische Akzentfarbe ohne Grün/Braun/Rot, Blindtest „menschlich gemacht?“)
hat Vorrang vor älteren Stil-Beispielen. Alle Designs werden jetzt danach überarbeitet (Claude + Astra, ohne Rückfrage einbauen).

## Nachtrag 15.12.2026 ca. 15:30 Wien: PAUSE aller Coding-Projekte bis Mi 16.12.2026 11:00 Wien, danach Hauptarbeit Konto 1 (Inhaber, bindend, beide Konten)
Inhaber: „Ich halte bis 11 Uhr am Mittwoch sämtliche Coding-Projekte auf und pausiere sie … ab Mittwoch 11 Uhr wieder beginnen, weil Zugang 1 neue Token hat … dann
hauptsächlich vom Zugang 1.“
- Bis Mi 16.12. 11:00 Wien: keine Arbeit an Apps, Milchglas, Apotheke, Baukasten, keine Astra- oder Video-Läufe, keine Bauläufe. Chats, die geweckt werden, beenden sofort
  still (nur Übergabe aktuell halten, falls noch nicht geschehen). Diese Pause geht ausnahmsweise vor „nie anhalten“.
- Konto 1 (erledigt 15.12. 15:30): alle Wecker aus; die Steuerrunde ist einmalig auf Mi 16.12. 11:00 gestellt und startet dann alles wieder (Hauptarbeit Konto 1).
- Konto 2: eigene Wecker bis Mi 11:00 abschalten (update_trigger enabled=false) und ab Mi 11:00 nur noch unterstützend arbeiten (Wecker der Apps, deren Besitzer
  Konto 2 bleibt, wieder ein; sonst Übergabe an Konto 1).

### Nachtrag 17.12.2026 – Durcharbeiten bis TestFlight
Siehe koordination/ENTSCHEIDUNGSWEG.md (gilt vor älteren Nachträgen, die eine Antwort des Inhabers abwarten).

## Nachtrag 28.12.2026: Video-Kostengrenze 280 $ (Inhaber, bindend, ersetzt 250 $ vom 14.12.)
Für etwa 120 neue Testvideos zu den Top 3 je App. Regel zur Auswertung: `werkzeuge/wettbewerb/WIRTSCHAFT.md` (Beschwerde ist nicht gleich Schwäche). Ablauf: `docs/leitbild/videos/UEBERGABE.md`.
