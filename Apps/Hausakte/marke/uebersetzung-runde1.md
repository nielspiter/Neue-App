# Folenda: Übersetzungen, Runde 1 (Astra-Prüfung frage-uebersetzung-folenda-1)

Stand: 15.12.2026. Quelle: `docs/qualitaet/gegenlesen/frage-uebersetzung-folenda-1.md` (Zweig `cznay1`).
Geändert: nur `Apps/Hausakte/Resources/<sprache>.lproj/Localizable.strings` (8 Sprachen, 389 Texte). Kein Swift-Code geändert.
`python3 scripts/check_strings.py`: „Übersetzungen OK“, keine Warnung für Folenda.

## Zählung (Tabellenzeilen der Prüfung)

- Haupttabelle: 373 Zeilen, davon 348 übernommen, 25 verworfen.
- Tabelle „Plural- und Formatfehler“: 39 Zeilen, davon 5 übernommen (`deadlines.meta` FR/ES/IT/PT, `me.meta` DE/FR/ES/IT/PT als „Wort: Zahl“), 34 zurückgestellt.
- Gesamt: **353 übernommen, 59 verworfen bzw. zurückgestellt.**
- „Aktenplan“ heißt jetzt in allen Sprachen „Mappenübersicht“ (EN Folders, FR Vos dossiers, ES Carpetas, IT Cartelle, PT Pastas, NL Mappenoverzicht, PL Teczki), für `archive.plan` und `archive.meta.plan`.
- Kleine Anpassungen: FR `kind.inspectionReport` mit der Kurzform aus der Prüfung („Rapport de contrôle technique“). FR `paywall.b.unlimited` heißt jetzt „Documents dans les archives“, passend zum neuen Tab-Namen „Archives“.
  FR/ES/PT `me.stamp.body` sagen jetzt auch „kein Folenda-Konto“, wie DE.

## Verworfen (je Zeile oder Gruppe ein Grund)

- `tab.emergency` (7 Zeilen, DE/EN/FR/ES/IT/PT/PL): Derselbe Text ist auch die Überschrift der Notfall-Seite (`EmergencyView`). Eine Kürzung würde die Überschrift mitkürzen. Dafür bräuchte es einen eigenen Schlüssel im Code. Das ist für eine spätere Runde vorgemerkt.
- `kind.contents` FR/ES/IT/PL (4): Die Hausratversicherung ist in diesen Ländern meist Teil der üblichen Wohnungsversicherung. Diese Namen kennen die Leute. Die Prüfung lässt das ausdrücklich offen. EN „Contents insurance“ ist übernommen.
- `kind.registration` EN „V5C“, `kind.inspectionReport` EN „MOT“, `kind.powerOfAttorney` EN „Lasting power of attorney“ (3): Das sind Begriffe nur aus Großbritannien. Die englische Fassung bleibt international.
- `kind.powerOfAttorney` PL (1): Zu lang für eine Zeile (55 Zeichen). Die Prüfung selbst sagt, man solle das vor Ort prüfen.
- `deadline.cancelBy` PT (1): Zu lang als Beschriftung vor einem Datum. „cancelável até“ ist verständlich.
- `doc.daysAgo` EN (1): Der Text gilt für alle Fristarten, auch für Kündigungsfristen. „expired“ passt dort nicht, „passed“ schon.
- `paywall.b.unlimited` (8): Auf der Bezahlseite steht in derselben Zeile schon „15“ gegen „∞“. Das ist genau die Bedingung, unter der die Prüfung die alte Fassung gelten lässt.
- Plural-Zeilen (32: `archive.meta.count`/`emergency.papers`/`me.papers`, `folder.meta`, `search.placeholder`, `search.results`, `folder.gaps`,
  `doc.pages`/`emergency.pages`/`filing.pages`, `emergency.pagesShort`, `emergency.share`, `filing.reading`, `deadlines.gap`, `lead.*`, `doc.inDays`,
  `doc.daysAgo`, Sammelzeile): Einzahl und Mehrzahl nach Anzahl brauchen eigene Pluraldateien (`.stringsdict`). `check_strings.py` müsste sie mitprüfen,
  und sie müssten auf dem Mac in der CI geprüft werden. Das wird ein eigener Schritt, nicht ein reiner Textaustausch. Bis dahin sieht man z. B. „1 Papiere“.
- `me.freeNote`/`paywall.free` Plural (1): Die Gratisgrenze ist fest 15, nie 1. Es gibt also keinen sichtbaren Fehler.
- IT Datumsanschluss `il`/`al` (1): Die App zeigt Daten nur in Ziffern (z. B. „08/03/2027“). Das Problem mit „l'8 marzo“ tritt nicht auf.

## Nur teilweise umgesetzt

- `sheet.out.2`: Der Text ist übernommen. Die vorgeschlagene eigene Überschrift „Käufe“ bräuchte eine Code-Änderung und folgt später.
- `paywall.b.deadlines`: Der Text ist übernommen. Den Schlüssel in `paywall.b.emergency` umzubenennen bräuchte eine Code-Änderung und unterbleibt.
- Der Name „Folenda“ steht jetzt in einigen Texten (`archive.noDeadlines`, `search.none`, `me.stamp.body`, `sheet.out.2`, FR `sheet.never.1`).
  Falls sich der Name ändert, müssen diese Texte mitgeändert werden.

## Mehrzahl (stringsdict)

Die zurückgestellten Plural-Zeilen sind jetzt umgesetzt. Neu ist je Sprache eine Datei `Resources/<sprache>.lproj/Localizable.stringsdict`
(DE, EN, FR, ES, IT, PT, NL, PL). Sie gilt vor der gleichnamigen Zeile in `Localizable.strings`, die als Rückfall stehen bleibt.
Am Code ändert sich nichts. Es gibt also kein „1 Papiere“ mehr.

- Abgedeckt (19 Schlüssel): `archive.meta.count`, `emergency.papers`, `me.papers`, `folder.meta`, `search.placeholder`, `search.results`,
  `folder.gaps`, `doc.pages`, `emergency.pages`, `filing.pages`, `emergency.pagesShort`, `emergency.share`, `filing.reading`,
  `deadlines.gap`, `lead.days`, `lead.weeks`, `lead.months`, `doc.inDays`, `doc.daysAgo`.
- Formen: Einzahl und Mehrzahl in DE, EN, ES, IT, PT, NL. Französisch zählt 0 und 1 als Einzahl („0 document“).
  Polnisch hat drei Formen (1 / 2–4 / 5 und mehr), z. B. „1 dokument“, „3 dokumenty“, „5 dokumentów“. Damit entfällt im Polnischen
  die Umgehung „Dokumenty: %d“; dort steht jetzt die Zahl vor dem Wort wie in den anderen Sprachen.
- ES/PT `emergency.pagesShort`: Mehrzahl „págs.“, Einzahl „pág.“ (wie von der Prüfung vorgeschlagen).
- Nicht aufgenommen: `me.freeNote`/`paywall.free`/`me.freeUsed` (Grenze fest 15), `days.left` (der Code zeigt bei 1 schon einen eigenen Text),
  `me.meta`, `deadlines.meta`, `archive.complete` (stehen schon in der zahlneutralen Form „Wort: Zahl“).
- Noch offen: Die Anzeige muss auf einem echten Gerät bzw. in der CI auf dem Mac nachgesehen werden. `check_strings.py` prüft die
  `.stringsdict`-Dateien nicht mit.
