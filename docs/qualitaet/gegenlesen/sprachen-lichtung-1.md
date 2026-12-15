# Gegenlesen: sprachen-lichtung-1

Stand: 2026-12-15 01:45 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/sprachen-lichtung-auftrag.md docs/qualitaet/gegenlesen/eingabe/sprachen-lichtung-texte.md · geschätzte Kosten: 0.36 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## Nur scheinbar übernommen

Nicht prüfbar. Die frühere Kritik und die Stellungnahme der Verfasser fehlen. Vorliegen nur der Prüfauftrag und die aktuelle Textsammlung. Damit lässt sich nicht feststellen, welche Änderungen zugesagt, aber nicht umgesetzt wurden.

Die folgenden Befunde beziehen sich auf den vorliegenden Stand. Ich kann nicht feststellen, ob sie schon in der ersten Runde genannt wurden.

## Ablehnungen, denen ich widerspreche (mit neuem Argument)

Keine belegbar. Ohne die Begründungen der Verfasser kann ich nicht zwischen einem bereits entkräfteten Einwand und einem neuen Gegenargument unterscheiden.

## Ablehnungen, die ich akzeptiere

Ebenfalls nicht feststellbar. Daraus folgt ausdrücklich nicht, dass ich an sämtlichen früheren Einwänden festhalte.

## Neue gewichtige Einwände

### 1. Die Anleitung zum endgültigen Löschen verschweigt den Umfang – hoch

`balance.explain` und `balance.step4` führen unmittelbar zu „Alle löschen“.

In „Zuletzt gelöscht“ können aber auch Fotos liegen, die unabhängig von Lichtung gelöscht wurden. Die Anleitung unterscheidet diese nicht von den gerade mit Lichtung gelöschten Bildern.

Wer der Anleitung folgt, kann deshalb weitere Fotos endgültig verlieren.

Das betrifft alle sieben Übersetzungen. Das Problem liegt bereits in der deutschen Vorlage. Eine wortgetreue Übersetzung übernimmt hier einen gefährlichen Fehler.

### 2. Der Löschknopf bezeichnet in sechs Sprachen die falsche Menge – hoch

`pass.deleteAll`:

| Sprache | Jetzt | Bedeutung |
|---|---|---|
| FR | tout supprimer | alles löschen |
| ES | borrar todo | alles löschen |
| IT | elimina tutto | alles löschen |
| PT | apagar tudo | alles löschen |
| NL | alles verwijderen | alles löschen |
| PL | usuń wszystko | alles löschen |

Gemeint ist ausschließlich der zuvor zusammengestellte Weg-Stapel. Gerade nach einem Durchgang durch einen ganzen Monat muss klar sein, welche Bilder betroffen sind.

Erschwerend kommt hinzu: In diesen sechs Sprachen fehlt auch in `pass.done.body` die ausdrückliche Bezeichnung des Weg-Stapels.

Im Polnischen heißt bereits die einzelne Sortieraktion `pass.away` „Usuń“ – also „Löschen“. Damit verwischt zusätzlich der Unterschied zwischen Vormerken und Löschen.

### 3. Nicht erkanntes Datum wird zu fehlendem Datum – hoch

`old.detail` behauptet in sämtlichen sieben Übersetzungen, die Screenshots hätten kein Datum.

Die deutsche Vorlage sagt dagegen ausdrücklich **ohne erkanntes Datum**.

Das ist bei einer App mit automatischen Löschvorschlägen ein entscheidender Unterschied. Ein Screenshot kann ein gültiges Datum enthalten, das die Texterkennung übersehen hat.

Im Italienischen besteht derselbe Fehler bereits in `detail.old`.

Außerdem widerspricht `expired.detail` möglicherweise dem Schlüssel `why.estimated`: Wenn auch geschätzte Fälle in dieser Liste erscheinen, darf die Überschrift nicht für alle ein erkanntes Datum behaupten. Das muss anhand der tatsächlichen Zuordnung geprüft werden.

### 4. Dateigröße und tatsächlich freier Speicher werden verwechselt – hoch

Drei Aussagen passen nicht zusammen:

- `start.footer`: Summe tatsächlicher Dateigrößen.
- `videos.icloud`: Löschen kann auf dem iPhone kaum Platz schaffen.
- `me.since`: Die angegebene Datenmenge wurde tatsächlich freigemacht.

Hinzu kommt `balance.nowFree`: Unmittelbar nach dem Löschen ist noch nichts frei.

Wenn `me.since` lediglich die Dateigrößen gelöschter Medien summiert, ist die Aussage über den gewonnenen Speicher falsch. Das betrifft alle sieben Sprachen.

Die Verfasser müssen offenlegen, welche Größe tatsächlich gemessen wird. Davon hängt der richtige Wortlaut ab.

### 5. Drei Übersetzungen verschieben die Abholfrist – mittel

`why.parcelCode`:

| Sprache | Jetzt | Problem |
|---|---|---|
| FR | Retrait avant le %@ | vor dem genannten Tag |
| ES | Recoger antes del %@ | vor dem genannten Tag |
| NL | Ophalen vóór %@ | vor dem genannten Tag |

Ein Abholtermin bis einschließlich Freitag ist nicht dasselbe wie eine Abholung vor Freitag.

Das kann die Begründung eines Löschvorschlags um einen Tag verfälschen. Die Übersetzung sollte die Frist benennen, ohne ihre Bedeutung zu verändern.

### 6. Die Mengentexte funktionieren bei einer einzigen Kopie nicht – mittel

Das ist kein seltener Randfall. Bei zwei identischen Bildern gibt es genau eine zu löschende Kopie.

`dups.row` ergibt dann beispielsweise:

- EN: `2 identical · 1 copies go`
- FR: `2 identiques · 1 copies partent`
- ES: `2 iguales · 1 copias se van`
- IT: `2 uguali · 1 copie via`
- PT: `2 iguais · 1 cópias saem`
- NL: `2 gelijk · 1 kopieën weg`

Dasselbe Grundproblem besteht unter anderem bei `detail.duplicates`, `next.duplicates`, `balance.items` und `pass.stack`.

Im Polnischen reicht nicht einmal die Unterscheidung zwischen Einzahl und Mehrzahl. `pass.stack` ergibt beispielsweise `2 zdjęć` statt `2 zdjęcia`.

Die Vorgaben verlangen unveränderte Platzhalter, aber keine Prüfung der grammatischen Zahlenformen.

### 7. Die englische Bezeichnung „Monthly pass“ klingt nach einem kostenpflichtigen Angebot – mittel

Betroffen sind unter anderem:

- `me.reminder`
- `pass.kicker`
- `paywall.b.pass`
- `reminder.title`
- `start.pass`
- `tab.pass`

„Monthly pass“ bezeichnet im Englischen gewöhnlich eine Monatskarte oder eine monatliche Zugangsberechtigung. Auf einer Bezahlseite liegt diese Lesart besonders nahe.

Gemeint ist aber ein monatlicher Durchgang durch die Fotos. Dafür eignet sich „Monthly review“.

### 8. Die Längenvorgabe wird bereits ohne eingesetzte Werte verletzt – mittel

`access.settings`:

| Sprache | Jetzt | Zeichen |
|---|---|---:|
| FR | Autoriser dans Réglages | 23 |
| IT | Consenti in Impostazioni | 24 |
| PT | Permitir nos Definições | 23 |
| NL | Toestaan in Instellingen | 24 |

Im Portugiesischen ist zusätzlich der Artikel falsch: `nas Definições`, nicht `nos Definições`.

Noch wichtiger ist `limit.later`: Selbst kurze Vorlagen können mit einem ausgeschriebenen Datum deutlich über 22 Zeichen ergeben.

Eine Prüfung allein anhand der Übersetzungsdatei kann die Darstellung auf 375 Punkten nicht bestätigen.

### 9. Die Vorgabe zur iOS-Terminologie kann selbst falsche Übersetzungen erzeugen – mittel

Der Auftrag verlangt für „Serie“ dieselbe Bezeichnung wie iOS.

Lichtung scheint aber auch ähnliche, einzeln aufgenommene Fotos zu gruppieren. Die entsprechende iOS-Funktion für unmittelbar aufeinanderfolgende Aufnahmen ist nicht zwangsläufig dasselbe.

Im Englischen wäre „Bursts“ für solche selbst ermittelten Fotogruppen irreführend. „Series“ ist dagegen wenig natürlich.

Die Vorgabe muss zwischen einer tatsächlichen iOS-Funktion und einer eigenen Funktion von Lichtung unterscheiden.

### 10. Der Prüfauftrag nennt keine regionalen Sprachfassungen – mittel

Die portugiesischen Texte sind erkennbar auf Portugal ausgerichtet, etwa durch „ecrã“, „ficheiro“, „comboio“ und die Anrede mit „tu“.

Auch die spanische Fassung deutet auf Spanien hin.

Ohne ausdrücklich festgelegte Zielregionen lässt sich die geforderte Übereinstimmung mit den iOS-Bezeichnungen nicht zuverlässig beurteilen. Das gilt besonders für die Anleitung zum endgültigen Löschen.

## Vorschläge im Wortlaut

### 1. Endgültiges Löschen

`balance.explain` – neue deutsche Referenzfassung:

> Gelöschte Bilder bleiben bis zu 30 Tage in „Zuletzt gelöscht“. Lichtung hat darauf keinen Zugriff. Wenn du sofort Platz schaffen möchtest, öffne den Ordner und prüfe die Auswahl. Dort können auch Bilder liegen, die du außerhalb von Lichtung gelöscht hast. Endgültig gelöschte Bilder lassen sich nicht wiederherstellen.

`balance.step4`:

> Auswahl prüfen und endgültig löschen

„Alle löschen“ darf nicht mehr als notwendiger letzter Schritt erscheinen.

Englische Fassung von `balance.explain`:

> Deleted photos stay in Recently Deleted for up to 30 days. Lichtung can’t access this folder. To free up space now, open it and check your selection. It may also contain photos you deleted outside Lichtung. Permanently deleted photos can’t be recovered.

### 2. Gesammeltes Löschen

`pass.deleteAll`:

| Sprache | Neuer Wortlaut |
|---|---|
| EN | Delete selection |
| FR | Supprimer la sélection |
| ES | Borrar selección |
| IT | Elimina selezione |
| PT | Apagar seleção |
| NL | Selectie verwijderen |
| PL | Usuń zaznaczone |

Alle sieben Vorschläge bleiben innerhalb der Grenze von 22 Zeichen.

Zusätzlich:

| Schlüssel | Sprache | Neuer Wortlaut |
|---|---|---|
| `pass.away` | PL | Do usunięcia |
| `pass.away.button` | PL | ← Do usunięcia |
| `pass.done.body` | EN | Delete the photos you marked for removal. iOS will ask you to confirm. |
| `pass.done.body` | PL | Usuń zdjęcia zaznaczone do usunięcia. iOS poprosi o potwierdzenie. |

### 3. Nicht erkanntes Datum

`old.detail`:

| Sprache | Neuer Wortlaut |
|---|---|
| EN | %d screenshots over a year old, no date detected · tap to keep |
| FR | %d captures de plus d’un an sans date détectée · touche pour garder |
| ES | %d capturas de más de un año sin fecha detectada · toca para conservar |
| IT | %d screenshot di oltre un anno senza data rilevata · tocca per conservare |
| PT | %d capturas com mais de um ano sem data detetada · toca para manter |
| NL | %d screenshots ouder dan een jaar, geen datum herkend · tik om te bewaren |
| PL | Zrzuty starsze niż rok bez wykrytej daty: %d · stuknij, aby zachować |

Die erforderlichen Einzahlformen sind zusätzlich anzulegen.

### 4. Gespeicherte Bilanz

Falls die App die Dateigrößen gelöschter Medien summiert, sollte `me.since` keine Speicherfreigabe behaupten.

| Sprache | Neuer Wortlaut |
|---|---|
| EN | %1$@ deleted since %2$@ |
| FR | %1$@ supprimés depuis le %2$@ |
| ES | %1$@ eliminados desde el %2$@ |
| IT | %1$@ eliminati dal %2$@ |
| PT | %1$@ apagados desde %2$@ |
| NL | %1$@ verwijderd sinds %2$@ |
| PL | Od %2$@ usunięto %1$@ |

Die Datumsformen sind mit den tatsächlich eingesetzten Werten zu prüfen.

### 5. Abholfrist

`why.parcelCode`:

| Sprache | Neuer Wortlaut |
|---|---|
| FR | Date limite de retrait : %@ – colis récupéré ? |
| ES | Fecha límite de recogida: %@ – ¿ya lo recogiste? |
| NL | Uiterste afhaaldatum: %@ – al opgehaald? |

### 6. Englischer Monatsdurchgang

| Schlüssel | Neuer Wortlaut |
|---|---|
| `me.reminder` | Monthly review |
| `pass.kicker` | Monthly review |
| `paywall.b.pass` | Monthly review |
| `reminder.title` | Monthly review |
| `start.pass` | Monthly review: %1$d left in %2$@ |
| `tab.pass` | Review |
| `tab.pass.label` | Start monthly review |

### 7. Einstellungen öffnen

`access.settings`, sofern der Knopf tatsächlich die Einstellungen öffnet und nicht selbst die Berechtigung erteilt:

| Sprache | Neuer Wortlaut |
|---|---|
| FR | Ouvrir Réglages |
| IT | Apri Impostazioni |
| PT | Abrir Definições |
| NL | Open Instellingen |

Damit beschreibt der Knopf die unmittelbar ausgeführte Handlung.

### 8. Überarbeiteter Prüfauftrag

Ich würde den bisherigen Abschnitt mit den drei Prüfpunkten durch folgenden Wortlaut ersetzen:

> Prüfe alle sieben Zielsprachen. Lege vorher für jede Sprache die Zielregion und die unterstützten iOS-Versionen fest.
>
> **1. Bedeutung und Vollständigkeit**
>
> Prüfe jeden Schlüssel gegen die deutsche Ausgangsfassung. Die englische Fassung ist eine zweite Referenz, keine verbindliche Vorlage. Melde auch sachliche Fehler der Ausgangsfassung getrennt von Übersetzungsfehlern.
>
> Unterscheide besonders zwischen:
>
> - zum Löschen vorgemerkt und tatsächlich gelöscht,
> - gelöscht und endgültig gelöscht,
> - Dateigröße und tatsächlich freiem Speicher,
> - fehlendem, nicht erkanntem und geschätztem Datum,
> - bestätigter und nur vermuteter Gültigkeit.
>
> **2. Sprache und Begriffe**
>
> Prüfe Grammatik, Rechtschreibung, natürliche Ausdrucksweise, Anrede und einheitliche Begriffe. Verwende die offiziellen lokalisierten iOS-Bezeichnungen für tatsächlich vorhandene iOS-Funktionen. Benenne eigene Funktionen von Lichtung nach ihrer tatsächlichen Bedeutung.
>
> **3. Platzhalter und Zahlenformen**
>
> Erhalte sämtliche Platzhalter einschließlich ihrer Positionsnummern und Datentypen. Prüfe die fertigen Texte mindestens mit den Zahlen 0, 1, 2, 5, 12, 21, 22 und 150 sowie mit echten Datums-, Monats- und Größenangaben. Melde notwendige sprachabhängige Zahlenformen.
>
> **4. Darstellung**
>
> Sichtbare Knopfbeschriftungen dürfen höchstens 22 Zeichen einschließlich eingesetzter Werte haben. Unterscheide sichtbare Beschriftungen von reinen VoiceOver-Texten. Prüfe kritische Texte auf einem 375 Punkte breiten Bildschirm. Wenn keine Bildschirmprüfung möglich ist, kennzeichne die Befunde als Längenrisiko statt als bestätigten Darstellungsfehler.
>
> **5. Ergebnis**
>
> Berichte je Sprache nur Schlüssel mit Befund: Schlüssel | jetzt | besser | Grund | Gewicht. Verwende die Gewichte hoch, mittel und niedrig. Sachliche Fehler der gemeinsamen Vorlage kommen in einen eigenen Abschnitt. Vergib anschließend je Sprache eine Note von 1 bis 10.

## Urteil: Gibt es noch Einwände mit Gewicht "hoch"? (ja/nein, welche)

**Ja. Vier.**

| Nr. | Einwand | Erforderliche Klärung |
|---|---|---|
| 1 | Endgültiges Löschen fremder, nicht von Lichtung ausgewählter Bilder | Anleitung ändern und vor dem Umfang ausdrücklich warnen. |
| 2 | Unklarer Umfang des gesammelten Löschens | Auswahl und tatsächliches Löschen sprachlich eindeutig trennen. |
| 3 | Nicht erkanntes Datum wird als fehlendes Datum dargestellt | Erkennungsunsicherheit in allen sieben Sprachen erhalten. |
| 4 | Dateigröße wird möglicherweise als tatsächlich freigewordener Speicher ausgegeben | Messgrundlage nachweisen oder Aussage ändern. |

Die ersten drei Befunde ergeben sich unmittelbar aus den Texten. Der vierte bleibt bis zur technischen Klärung offen. Eine abschließende Freigabe würde ich vorher nicht erteilen.
