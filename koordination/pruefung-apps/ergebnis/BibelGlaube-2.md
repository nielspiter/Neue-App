# BibelGlaube (Lucevia), Lauf 2: V1 bis V7

| Was | Stand |
|---|---|
| Zweig / Commit | `claude/bibel-leitbild`, 49dd036ddecfb5081232d1c9ab68a1e951eb7570 |
| Mac-Lauf zu diesem Stand | laut Hauptstrang 113 Tests, 0 Fehler (Protokoll nicht selbst gesehen) |
| GitHub-Lauf zu diesem Stand | CI **52189963067**, läuft, Ergebnis offen (Prüfzweig `claude/pruef-bibel1`, bd0ca1240, App-Code gleich 49dd036dd). Davor 52178479275, rot wegen V2 |
| Fotolauf, voller Satz | **52189962092**, läuft, Ergebnis offen (gleicher Stand) |
| Tests | 105 → 113, keiner entfernt oder abgeschwächt |
| Linux-Probe | Eingabe-, Speicher-, Entwurf- und Vorlese-Regeln: 0 Fehler. Speicher nachgebaut, **ohne Oberfläche**. Die Bildschirm-Dateien sind nur auf Schreibfehler geprüft, nicht übersetzt |
| Texte | `check_strings.py`: „Übersetzungen OK“, 3 neue Texte in 8 Sprachen |

## Punkte

| Nr. | Änderung | Test |
|---|---|---|
| V1 | Alles nach dem ersten Vers wird angenommen („-18“, „–18“, „f“, „ff“, „.18“, „, 19“, „16a“), auch „Joh 3-4“; es geht zum ersten Vers. Bücher mit einem Kapitel: Zahl über 1 ist der Vers. „Diese Stelle gibt es nicht“ nur bei erkanntem Buch, sonst „Das habe ich nicht verstanden. Beispiel: …“ | `testVerseRangesOpenTheFirstVerse`, `testSingleChapterBooks`, `testFailureTellsMissingFromUnclear`, je in 8 Sprachen |
| V2 | Sortiert nach Zeitpunkt, dann alter Stelle, dann Anlagedatum. Der rote Test ist inhaltlich unverändert und nennt im Fehlerfall jetzt die gespeicherten Zeitpunkte | `testUpgradeJoinsNotesInFixedOrder` (beide Einfüge-Reihenfolgen, drei Zeitlagen) |
| V3 | „Hc“ (es) und „Js“ (nl) ergänzt. Kürzel nur aus einer anderen Sprache: „Welche Stelle meinst du?“ statt Sprung. Ganze deutsche und englische Namen („John 3:16“) öffnen weiter direkt | `testForeignShortFormsAreAskedNotOpened` |
| V4 | Alle genannten Namen, Ordnungszahlen (1st, First, 1ère, 2e, Eerste, 1ª …) und ae/oe/ue | `testLongNamesOrdinalsAndUmlauts` |
| V5 | Entwurf bei jeder Änderung gemerkt, nicht erst im Hintergrund; auch für den Gedanken auf „Tag geschafft“ (kommt zur Notiz dazu). Nächster Start fragt „Angefangene Notiz zu … fortsetzen?“ | `testEveryFieldKeepsItsDraft` |
| V6 | Gesperrt nur, solange vorgelesen wird | `testReadingOnWhilePausedCounts` |
| V7 | Angefangenes Gebet steht wieder im Feld | in `testEveryFieldKeepsItsDraft` |

Gegenprobe unter Linux: Mit der alten Sortierung und der alten Sperre scheitern die Tests zu V2 und V6. Für die übrigen neuen Tests ist sie nicht gelaufen; sie prüfen Eingaben, die der Prüfer als abgelehnt belegt hat, oder neue Funktionen.
Rundlauf unter Linux: 31.872 von der App gedruckte Stellen (alle Ausgaben, 8 Sprachen, Stichprobe) wieder eingetippt. 8 weichen ab, alle dieselbe Stelle: Jesaja 63,19 der Segond-Bibel ist doppelt gedruckt (auch 64,1).

## Entscheidungen

- Mehrere Notizen auf einem Vers: ältere zuerst, wie vorgegeben.
- Nachfrage beim Start hat zwei Knöpfe (Fortsetzen, Änderungen verwerfen), kein „Später“.
- „1 M 2“ und „Sg 3“ (französisch) meinen Bücher, die in der App fehlen (Makkabäer, Weisheit). Die App bietet Genesis und Hoheslied zur Wahl an, statt sie zu öffnen; einen Hinweis „nicht enthalten“ gibt es nicht.

## Offen

- **V2:** Ursache des GitHub-Fehlers nicht gefunden. Die neue Reihenfolge hilft, wenn beide Einträge dort denselben Zeitpunkt hatten; das ist eine Vermutung. Belegt ist es erst mit einem grünen GitHub-Lauf, der Mac war schon vorher grün (laut Hauptstrang 40-mal, alt wie neu). Wird 52189963067 dort wieder rot: Erwartung nicht ändern, die ausgegebenen Zeitpunkte lesen und im Test den Zeitpunkt erst nach dem Einfügen setzen, so wie die App es tut.
- Oberfläche der neuen Nachfrage, des Gedanken-Felds und der Meldung: nur am Quelltext geprüft, kein Test tippt sie an, kein Foto.
- Fotolauf 52183204055 (Stand Lauf 1) ist abgebrochen. Fotos aus 52189962092 sind noch einzusammeln und anzusehen; die neuen Meldungen stehen in keinem Bild der Liste.
- Kürzel und Texte in FR, ES, IT, PT, NL, PL: kein Muttersprachler hat sie gelesen, Nachschlagequellen waren im Netz gesperrt.
- Am iPhone zu prüfen: App während des Tippens beenden, neu starten, Notiz fortsetzen.
- K2 (Name, Anschrift, E-Mail auf den Hilfeseiten) wartet auf den Inhaber.
- W1 bis W6 der Nachprüfung sind nicht gebaut, sie kommen mit den Design-Punkten (Vorgabe).

## Nachtrag 28.12.: Prüflauf 52189963067 (rot, 112 von 113)

**Fehler in der App, nicht im Test.** Beim Upgrade geht kein Notiztext verloren, aber das Datum der letzten Änderung (`VerseMark.updated`): Auf dem GitHub-Mac kam immer Wert 0 zurück, der 1.1.2001. Dadurch waren alle Einträge gleich alt, und die Reihenfolge war nicht mehr die nach Datum.
- Betroffen waren dort nicht nur alte Notizen: auch die Sortierung nach Datum, die jüngste Markierung unter „Ich“ und das angezeigte Datum.
- Eingegrenzt: Andere Datumsfelder überleben dort (`testReadingAgainRenewsDate` ohne Fehler). Daten vor 2001 allein erklären es nicht, sonst wäre der erste rote Lauf (52178479275) richtig sortiert gewesen.
- Wahrscheinliche Ursache: Der Speicher von Apple hat selbst ein `isUpdated`, das den Feldnamen `updated` verdeckt. Belegt ist das erst mit dem neuen Lauf.
- Der Mac des Inhabers zeigt es nicht. Ob ein iPhone betroffen wäre, ist nicht geprüft.

| Was | Stand |
|---|---|
| App-Commit | 22623613ac070606c4a435a7fb53ea77db8c9d49 auf `claude/bibel-leitbild` |
| Änderung | Feld heißt `changedAt`, alter Name für die Übernahme angegeben. Ein Übergang von einem echten alten Speicher ist nicht getestet |
| Neue Tests (113 → 115) | `testMarkKeepsItsDates`, `testNoStoredFieldHidesBehindCoreData` (scheitert mit dem alten Namen auf jedem Mac). Die Erwartung des roten Tests ist unverändert |
| Laufzeit | Linux, 19 Text- und Eingabe-Tests: 197 → 58 Sekunden. Jeder Bibeltext wird nur einmal gelesen, Muster werden im ganzen Text statt je Vers gesucht; keine Prüfung entfällt. Zeit auf dem GitHub-Mac offen, Bild-Tests hier nicht messbar |
| Prüflauf | CI **52260406386**, `claude/pruef-bibel2` (1723797ed), läuft, Ergebnis offen. Das Protokoll zeigt dort 700 statt 120 Zeilen, damit die Zeit je Test zu sehen ist |
| Fotolauf 52189962092 | wartet noch, nicht angefasst. Er hat den alten Stand: Das Bild „15-markierungen“ könnte den 1.1.2001 zeigen und wäre dann neu zu machen |

**Andere App:** `GainPlate`, `ProductCorrection.updated` (`Apps/GainPlate/Sources/ProductCorrection.swift:18`), hat denselben Feldnamen. Gelesen wird er bei mehreren Berichtigungen zu einem Strichcode und in der Sicherung. Nicht geändert. Weitere Apps nur auf diesem Zweig durchsucht.
