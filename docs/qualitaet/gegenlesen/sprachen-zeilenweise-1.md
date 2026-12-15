# Gegenlesen: sprachen-zeilenweise-1

Stand: 2026-12-15 01:45 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/sprachen-zeilenweise-auftrag.md docs/qualitaet/gegenlesen/eingabe/sprachen-zeilenweise-texte.md · geschätzte Kosten: 0.45 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## Nur scheinbar übernommen

Die frühere Kritik und die Stellungnahme der Verfasser fehlen. Vorliegen der Prüfauftrag und der Textbestand aus dem Zweig `claude/uebersetzer-leitbild`. Ich kann deshalb nicht feststellen, welche Änderungen zugesagt wurden und welche davon tatsächlich umgesetzt sind.

Im vorliegenden Stand sind allerdings mehrere Probleme erkennbar, bei denen eine bloße Änderung einzelner Texte nicht ausreichen würde:

| Bereich | Befund im vorliegenden Text |
|---|---|
| Einheitliche Fachbegriffe | `demo.baptism.term` und `glossar.Hufner` erklären denselben Begriff in FR, ES, IT und PT mit unterschiedlichen Fachwörtern. |
| Sichere und unsichere Lesarten | `reading.honest` mahnt zur Prüfung. `badge.word_decided.d` behauptet dagegen, der Nutzer habe die **richtige** Lesart gewählt. |
| Datenschutz | `me.data.text` unterscheidet zwischen Lesedienst und iPhone, `q.welcome.foot` dagegen nicht. Dort steht uneingeschränkt, Fotos würden nicht gespeichert. |
| Zeichenbegrenzung | `home.empty.scan` und `q.finish` überschreiten in sämtlichen sieben Zielsprachen die vorgegebene Grenze von 22 Zeichen. |
| Historische Krankheiten | Die ausführliche Erklärung nennt mögliche Ursachen. Das Feld „heute“ macht daraus häufig eine eindeutige Diagnose. |
| Mengenangaben | Einige polnische Texte umgehen die Mehrzahl durch vorangestellte Bezeichnungen. In den übrigen Sprachen bleiben zahlreiche feste Mehrzahlformen stehen. |

Ob diese Punkte bereits Gegenstand der ersten Runde waren, bleibt offen.

## Ablehnungen, denen ich widerspreche (mit neuem Argument)

Keine Ablehnung ist anhand der vorliegenden Unterlagen nachprüfbar. Ich werde den Verfassern keine Begründungen zuschreiben, die mir nicht vorliegen.

Damit lässt sich auch nicht entscheiden, welche der folgenden Argumente gegenüber der ersten Runde tatsächlich neu sind.

## Ablehnungen, die ich akzeptiere

Keine dokumentierte Ablehnung liegt vor. Eine ausdrückliche Rücknahme früherer Einwände ist deshalb nicht möglich.

Für die weitere Prüfung grenze ich aber folgende Punkte ausdrücklich aus:

- **PT:** Die europäischen Formen `Partilhar`, `registo`, `aspeto` und `Chegámos` sind kein Übersetzungsfehler. Eine Umstellung auf brasilianisches Portugiesisch wäre ohne entsprechende Zielvorgabe unbegründet.
- **PL:** Eine unpersönliche Formulierung ist nicht automatisch unhöflich. Sie kann in einer polnischen App natürlicher sein als eine durchgehende förmliche Anrede.
- **EN:** Britische Schreibweisen wie `labourer`, `litres` und `recognising` sind kein Mangel.
- **Alle Sprachen:** Der deutsche Beispielsatz unter `home.empty.sample` muss nicht übersetzt werden. Er ist der Ausgangstext des gezeigten Übersetzungsbeispiels.
- **Alle Sprachen:** Historische deutsche Berufsbezeichnungen dürfen im Original stehen bleiben. Eine erzwungene Übersetzung kann fachlich falscher sein als ein erklärter deutscher Begriff.

## Neue gewichtige Einwände

Die folgenden Befunde beziehen sich auf den vorliegenden Stand. Ob sie durch die Überarbeitung entstanden sind, lässt sich nicht feststellen.

### 1. Die App verspricht eine Sicherheit, die sie nicht belegen kann

**Gewicht: hoch · alle Sprachen**

Betroffene Schlüssel:

- `q.welcome.l2`
- `q.welcome.l2.detail`
- `badge.word_decided.d`

Die englische Fassung zeigt das Problem besonders deutlich:

> Uncertain words are marked, never guessed.  
> For unclear words you see every possible reading.  
> You chose the right reading for an uncertain word.

Das sind drei unterschiedliche und weitreichende Behauptungen:

1. Die App rät niemals.
2. Sie zeigt sämtliche möglichen Lesarten.
3. Sie erkennt, ob die Entscheidung des Nutzers richtig ist.

Keine dieser Eigenschaften ergibt sich aus der beschriebenen Funktion.

Gerade bei alten Familiennamen sind mehrere Schreibweisen möglich, die sich nicht allein aus dem Bild unterscheiden lassen. Eine weitere Urkunde kann eine bisher nicht angebotene Lesart nahelegen.

**Der entscheidende Einwand:** Die App zeichnet eine Entscheidung des Nutzers als sachlich richtig aus, obwohl sie zunächst nur weiß, welche Möglichkeit er gewählt hat. Dadurch kann eine falsche Namensform als bestätigte Erkenntnis im Stammbaum landen.

Das ist kein bloßes Problem des Werbetons.

### 2. Die Datenschutzaussage lässt offen, wo Fotos gespeichert werden

**Gewicht: hoch · alle Sprachen**

`q.welcome.foot`:

> Photos are not stored after the reading.

`doc.delete.confirm`:

> Delete this page and its photos from this iPhone?

Diese Texte erzeugen unterschiedliche Erwartungen. Der erste legt nahe, dass nach der Auswertung keine Fotos mehr vorhanden sind. Der zweite setzt voraus, dass zur Seite gehörende Fotos auf dem iPhone vorhanden sein können.

Die Unterscheidung zwischen Speicherung beim Lesedienst und Speicherung auf dem Gerät muss bereits beim ersten Hinweis verständlich sein.

Hinzu kommt `me.data.noConsent`: Die Übersetzungen sprechen überwiegend von der Zustimmung zu einem Lesedienst. Das erklärt nicht deutlich, dass Fotos zur Auswertung an einen externen Dienst übermittelt werden.

Bei privaten Briefen, Krankenangaben und Familienurkunden ist diese Unterscheidung wesentlich.

### 3. Zwei Löschbestätigungen können als Löschen sämtlicher Fotos verstanden werden

**Gewicht: hoch · PT, NL**

| Schlüssel | Jetzt | Problem |
|---|---|---|
| `doc.delete.confirm` PT | Apagar esta página e as fotos deste iPhone? | Kann „diese Seite und die Fotos dieses iPhones löschen“ bedeuten. |
| `doc.delete.confirm` NL | Deze pagina en de foto's van deze iPhone verwijderen? | Kann ebenfalls sämtliche Fotos des Geräts bezeichnen. |

Im Englischen steht ausdrücklich `its photos`. Diese Zuordnung fehlt in PT und NL.

Ein Nutzer sollte bei einer Löschbestätigung nicht überlegen müssen, ob möglicherweise seine gesamte Fotomediathek gemeint ist.

### 4. Das Wörterbuch kann aus einer Uhrzeit einen Todesfall machen

**Gewicht: hoch · alle Sprachen**

`glossar.p. m.` erklärt ausschließlich:

> After death (e.g. child born after the father died).

Das ist eine mögliche Auflösung von *post mortem*. Die Abkürzung kann aber auch *post meridiem* bedeuten, also nach Mittag.

Bei einem Geburtseintrag mit einer Uhrzeit wäre die ausschließliche Erklärung als „nach dem Tod“ sachlich falsch. Im Zusammenhang mit dem gewählten Beispiel könnte sogar der falsche Eindruck entstehen, der Vater sei vor der Geburt gestorben.

Gerade ein Wörterbuch für Kirchenbücher muss die Bedeutung vom Zusammenhang abhängig machen.

### 5. Historische Krankheitsnamen werden zu eindeutigen Todesursachen

**Gewicht: hoch · alle Sprachen**

Das Grundproblem liegt im Zusammenspiel von ausführlicher Erklärung und Kurzfassung.

| Begriff | Einschränkung in der Erklärung | Kurzfassung EN |
|---|---|---|
| Auszehrung | mostly tuberculosis | tuberculosis |
| Nervenfieber | mostly typhoid or typhus | typhoid fever |
| Wassersucht | often heart or kidney disease | oedema, heart failure |
| Schlagfluss | mostly a stroke | stroke |
| Bräune | often diphtheria | diphtheria |

Bei `Nervenfieber` verschwindet sogar eine ausdrücklich genannte zweite Krankheit.

Bei `Wassersucht` werden ein sichtbares Krankheitszeichen und eine mögliche Ursache nebeneinandergestellt, als wären sie gleichbedeutend. Eine mögliche Nierenerkrankung verschwindet.

In ES und PT wird die Aussage zusätzlich verschärft:

- `meist` → `casi siempre`
- `meist` → `quase sempre`

„Fast immer“ ist stärker als „meist“.

**Für Familienforscher ist das folgenreich:** Wer nur die Kurzfassung übernimmt, trägt unter Umständen eine medizinisch nicht belegte Todesursache ein.

Es genügt nicht, die ausführliche Erklärung vorsichtig zu formulieren. Auch die Kurzfassung muss die Unsicherheit bewahren.

### 6. Die polnische Fassung verengt Namen auf Vornamen

**Gewicht: hoch · PL**

| Schlüssel | Jetzt | Besser |
|---|---|---|
| `folder.facts` | Imiona i daty | Imiona, nazwiska i daty |
| `paywall.b.people` | Imiona i daty do drzewa genealogicznego | Imiona, nazwiska i daty do drzewa genealogicznego |
| `reading.honest` | Imiona i daty prosimy zawsze sprawdzać w oryginale. | Imiona, nazwiska i daty należy zawsze sprawdzać w oryginale. |
| `glossar.NN` | Imię nieznane. | Imię lub nazwisko nieznane. |

`Imię` bezeichnet den Vornamen, nicht den Namen insgesamt.

Besonders problematisch ist der Prüfhinweis. Ausgerechnet die Familiennamen, bei denen bereits ein einzelner Buchstabe für die weitere Forschung entscheidend sein kann, werden dort nicht ausdrücklich genannt.

`doc.person.placeholder` verwendet bereits `Imię i nazwisko`. Die App verfügt also über die passende Formulierung, verwendet sie aber nicht durchgehend.

### 7. Historische Maße werden mit unterschiedlichen Maßarten verwechselt

**Gewicht: hoch · besonders IT, außerdem alle Sprachen**

`glossar.Klafter` IT:

> Braccio: apertura delle braccia, circa 1,8–1,9 m; anche una catasta di legna.

Das italienische historische Maß `braccio` ist kein verlässliches Gegenstück zur deutschen Klafter. Es bezeichnete regional unterschiedliche, häufig deutlich kürzere Längen.

Überdies ist eine Holzklafter nicht einfach ein Holzstapel. Sie bezeichnet ein historisches Raummaß für geschichtetes Holz.

Die Kurzfassung aller Sprachen nennt ausschließlich eine Länge von ungefähr 1,8 Metern. Bei einem Eintrag über mehrere Klafter Brennholz ist diese Angabe unbrauchbar.

Ein ähnliches Problem besteht bei `glossar.Scheffel`: Die Erklärung bindet die ungefähr 55 Liter an Preußen. In der Kurzfassung fehlt diese Einschränkung.

**Die Einheit darf nicht aus ihrem historischen und örtlichen Zusammenhang gelöst werden.**

### 8. Der Hufner wird mit zu großer Sicherheit als Eigentümer beschrieben

**Gewicht: hoch · alle Sprachen**

Ein Hufner war nicht zwangsläufig Eigentümer seines Hofes und des bewirtschafteten Landes im heutigen rechtlichen Sinn.

Die Fassungen behaupten jedoch ausdrücklich Eigentum:

- EN: `owning his farm`
- FR: `possédant sa ferme`
- ES: `dueño de su granja`
- IT: `proprietario del podere`
- PT: `dono da sua quinta`

Das kann bei der Auswertung eines Taufeintrags zu falschen Schlüssen über die Vermögensverhältnisse und den rechtlichen Status einer Familie führen.

Hinzu kommt ein eigenständiger französischer Grammatikfehler: Es heißt **`un manse`**, nicht `une manse`.

Die bessere Lösung ist, die historische Bezeichnung beizubehalten und die bewirtschaftete Hofstelle zu erklären, ohne Eigentum zu unterstellen.

### 9. Die Mehrzahlfehler betreffen auch das Guthaben und die Sprachausgabe

**Gewicht: mittel bis hoch · alle Sprachen**

Beispiele bei einem verbleibenden Stück:

| Schlüssel | Fehlerhafte Ausgabe |
|---|---|
| `me.pages.pack` EN | 1 pack pages left |
| `me.pages.pack` FR | 1 pages du forfait restantes |
| `me.pages.pack` ES | Quedan 1 páginas del paquete |
| `me.pages.pack` IT | 1 pagine del pacchetto rimaste |
| `me.pages.pack` PT | Restam 1 páginas do pacote |
| `me.pages.pack` NL | Nog 1 pagina's uit het pakket |
| `me.pages.left` PL | Pozostało 1 z 10 bezpłatnych stron |

Weitere betroffene Schlüssel:

- `folder.pages`
- `reading.readings`
- `word.readings`
- `ruler.a11y`
- `ruler.sure`
- `ruler.unsure`
- `ruler.illegible`

`ruler.a11y` ist besonders schwierig: Drei voneinander unabhängige Zahlen stehen in einem Satz. Eine einzige Mehrzahlregel für den gesamten Satz löst das Problem nicht.

Ob die App bereits zusätzliche Mehrzahlformen außerhalb des vorgelegten Textbestands enthält, ist nicht ersichtlich. Der Prüfauftrag muss deren Nachweis verlangen.

### 10. Der Auftrag zur Längenprüfung wird durch die Texte selbst verletzt

**Gewicht: mittel · alle Sprachen**

`home.empty.scan` und `q.finish`:

| Sprache | Jetzt | Zeichen |
|---|---|---:|
| EN | Photograph your first page | 26 |
| FR | Photographier la première page | 30 |
| ES | Fotografiar la primera página | 29 |
| IT | Fotografa la prima pagina | 25 |
| PT | Fotografar a primeira página | 28 |
| NL | Eerste pagina fotograferen | 26 |
| PL | Sfotografuj pierwszą stronę | 27 |

Keiner dieser Texte erfüllt die Vorgabe.

Auch `me.offers` ist in NL mit `Alle aanbiedingen bekijken` und in PL mit `Zobacz wszystkie oferty` zu lang.

Allerdings ist die reine Zeichenzahl kein ausreichender Nachweis für die Darstellung auf einem 375-pt-Bildschirm. Die tatsächliche Schriftart, der verfügbare Platz und die eingestellte Schriftgröße entscheiden.

Die Zielgruppe macht eine Prüfung mit vergrößerter Schrift besonders wichtig.

### 11. Weitere sprachspezifische Befunde

**Gewicht: mittel**

| Sprache | Schlüssel | Jetzt | Besser | Grund |
|---|---|---|---|---|
| EN | `me.appLanguage.hint` | Some system texts change only after the next start. | Some system messages change only after you reopen the app. | Unnatürliche Übertragung von „Systemtexte“ und „Start“. |
| EN | `ruler.a11y` | lines sure | lines read with confidence | Im Zusammenhang mit Texterkennung unnatürlich. |
| FR | `action.save` | Au dossier | Ajouter au dossier | Die Handlung ist nicht eindeutig. |
| FR | `glossar.Küster` | tenant des registres paroissiaux | chargé de tenir les registres paroissiaux | Natürlichere Beschreibung der Tätigkeit. |
| ES | `glossar.Kätner` | Dueño de una pequeña choza | Persona que poseía una pequeña casa rural | `Choza` legt eine primitive Hütte nahe. |
| ES | `paywall.b.pages` | Páginas leídas | Lectura de páginas | Die bisherige Fassung bezeichnet bereits gelesene Seiten, nicht die angebotene Funktion. |
| IT | `demo.baptism.role` | Figlio dello Hufner | Figlio di Peter Hansen, Hufner, e di Anna Maria Petersen | Vermeidet die unsichere Artikelwahl beim deutschen Fremdwort. |
| IT | `me.price.honest` | Disdicibile in qualsiasi momento | Può annullare l’abbonamento in qualsiasi momento | Verständlicher und weniger verwaltungssprachlich. |
| PT | `action.save` | Na pasta | Guardar na pasta | Handlung und bestätigter Zustand haben bisher denselben Text. |
| PT | `word.zoom` | aproxime com dois dedos | afaste dois dedos para ampliar | Die bisherige Anweisung kann als Zusammenführen der Finger verstanden werden. |
| NL | `paywall.headline` | Verder lezen zonder grens | Onbeperkt verder lezen | Wörtliche und unübliche Übersetzung. |
| NL | `glossar.Hufner` | volle boer | boer met een volledige hoeve | Die Kurzfassung erklärt den historischen Status nicht verständlich. |
| PL | `action.read` | Odczytaj | Czytaj na głos | `Odczytaj` kann auch das Entziffern bezeichnen. |
| PL | `doc.person.hint` | Pod tym imieniem strona pojawi się w teczce. | W teczce strona pojawi się pod podanym imieniem i nazwiskiem. | Die Zuordnung erfolgt nicht nur über den Vornamen. |

Bei `paywall.b.pages` muss die tatsächliche Funktion in der Oberfläche geprüft werden. Falls der Schlüssel eine Verbrauchsstatistik und keine angebotene Leistung bezeichnet, wäre die bisherige Übersetzung richtig.

## Vorschläge im Wortlaut

### A. Überarbeiteter Prüfauftrag: sachliche Verlässlichkeit

Diesen Abschnitt würde ich neu aufnehmen:

> **Sachliche Verlässlichkeit**
>
> Prüfen Sie nicht nur, ob die Übersetzung dem deutschen Text entspricht. Prüfen Sie auch, ob die Aussage selbst fachlich richtig ist.
>
> Melden Sie Fehler der deutschen Ausgangsfassung gesondert, wenn sie in die Übersetzungen übernommen wurden.
>
> Achten Sie besonders auf folgende Punkte:
>
> - Eine vorgeschlagene Lesart ist keine bestätigte Lesart.
> - Eine vom Nutzer gewählte Lesart ist nicht automatisch richtig.
> - Historische Krankheitsnamen erlauben häufig keine eindeutige heutige Diagnose.
> - Historische Maße und Münzen hängen von Ort und Zeit ab.
> - Berufsbezeichnungen belegen nicht ohne Weiteres Eigentumsverhältnisse oder einen bestimmten Rechtsstatus.
> - Abkürzungen können je nach Zusammenhang unterschiedliche Bedeutungen haben.
>
> Prüfen Sie bei jedem Wörterbucheintrag die Erklärung und die Kurzfassung getrennt. Die Kurzfassung darf keine Gewissheit behaupten, die in der Erklärung eingeschränkt wird.

### B. Ehrliche Darstellung unsicherer Lesarten

Ersatz für `q.welcome.l2`, `q.welcome.l2.detail` und `badge.word_decided.d`:

| Sprache | `q.welcome.l2` | `q.welcome.l2.detail` |
|---|---|---|
| EN | Uncertain words are marked | You can compare suggested readings with the original. |
| FR | Les mots incertains sont signalés | Vous pouvez comparer les lectures proposées à l’original. |
| ES | Se señalan las palabras dudosas | Puede comparar las lecturas propuestas con el original. |
| IT | Le parole incerte sono segnalate | Può confrontare le letture proposte con l’originale. |
| PT | As palavras incertas são assinaladas | Pode comparar as leituras propostas com o original. |
| NL | Onzekere woorden worden gemarkeerd | U kunt de voorgestelde lezingen vergelijken met het origineel. |
| PL | Niepewne słowa są zaznaczone | Proponowane warianty odczytu można porównać z oryginałem. |

`badge.word_decided.d`:

| Sprache | Neuer Wortlaut |
|---|---|
| EN | You chose a reading for an uncertain word. |
| FR | Vous avez choisi une lecture pour un mot incertain. |
| ES | Ha elegido una lectura para una palabra dudosa. |
| IT | Ha scelto una lettura per una parola incerta. |
| PT | Escolheu uma leitura para uma palavra incerta. |
| NL | U hebt een lezing gekozen voor een onzeker woord. |
| PL | Wybrano wariant odczytu niepewnego słowa. |

### C. Eindeutige Löschbestätigung

`doc.delete.confirm`:

| Sprache | Neuer Wortlaut |
|---|---|
| PT | Apagar deste iPhone esta página e as respetivas fotografias? |
| NL | Deze pagina en de bijbehorende foto's van deze iPhone verwijderen? |

### D. Datenschutz

Für die deutsche Ausgangsfassung schlage ich folgende Formulierungen als verbindliche Grundlage der Übersetzungen vor. Voraussetzung ist, dass sie dem tatsächlichen technischen Verhalten entsprechen.

**`q.welcome.foot`**

> %d Seiten sind kostenlos. Der Lesedienst speichert Ihre Fotos nach der Auswertung nicht.

**`scan.privacy`**

> Das Foto wird zur Auswertung an den Lesedienst gesendet. Der Dienst speichert es danach nicht.

**`me.data.text`**

> Der Lesedienst erhält Ihre Fotos nur zur Auswertung und speichert sie danach nicht. Ihre gespeicherten Seiten und die zugehörigen Fotos bleiben auf diesem iPhone.

**`me.data.noConsent`**

> Sie haben der Übermittlung Ihrer Fotos an den Lesedienst noch nicht zugestimmt. Zeilenweise fragt Sie vor dem ersten Foto.

Die Aussage über die lokale Speicherung muss vor der Freigabe anhand der tatsächlichen App geprüft werden.

### E. Historische Wörterbucheinträge

Die folgenden englischen Fassungen können nach fachlicher Prüfung als zweite Übersetzungsgrundlage dienen.

| Schlüssel | Neue Erklärung | Neue Kurzfassung |
|---|---|---|
| `glossar.Hufner` | Farmer who held and worked a farm traditionally measured in Hufen. The size and legal status of the holding varied by region. | farmer with a Hufe holding |
| `glossar.Auszehrung` | Gradual wasting and weight loss. Tuberculosis was one possible cause. | wasting illness, possibly tuberculosis |
| `glossar.Nervenfieber` | Historical term for a fever accompanied by confusion. It could refer to typhoid fever, typhus or other illnesses. | fever with confusion |
| `glossar.Wassersucht` | Swelling caused by fluid accumulation, sometimes associated with heart or kidney disease. | fluid retention (oedema) |
| `glossar.Schlagfluss` | Historical term for sudden collapse, paralysis or death, sometimes caused by a stroke. | possible stroke |
| `glossar.Bräune` | Historical term for severe throat inflammation with breathing difficulties. It could refer to diphtheria or other illnesses. | severe throat inflammation |
| `glossar.Klafter` | A measure of length based on the span of outstretched arms, often about 1.8–1.9 m. For stacked firewood, it was a measure of volume. | measure of length or stacked wood volume |
| `glossar.Scheffel` | Historical dry measure for grain. Its capacity varied by region; in Prussia it was about 55 litres. | about 55 litres in Prussia |
| `glossar.p. m.` | Depending on context, post meridiem (after noon) or post mortem (after death). | after noon or after death |

Für `glossar.Klafter` IT ausdrücklich:

> Antica misura di lunghezza corrispondente all’apertura delle braccia, spesso circa 1,8–1,9 m. Per la legna accatastata indicava invece una misura di volume.

Kurzfassung:

> misura di lunghezza o di volume per la legna

### F. Kürzere Knopftexte

Gemeinsamer Ersatz für `home.empty.scan` und `q.finish`:

| Sprache | Neuer Wortlaut | Zeichen |
|---|---|---:|
| EN | Photograph a page | 17 |
| FR | Photographier la page | 21 |
| ES | Fotografiar la página | 21 |
| IT | Fotografa la pagina | 19 |
| PT | Fotografar a página | 19 |
| NL | Pagina fotograferen | 19 |
| PL | Sfotografuj stronę | 18 |

Dass es sich um die erste Seite handelt, ergibt sich aus dem jeweiligen Bildschirm. Der Knopf muss diese Information nicht wiederholen.

### G. Verbindliche Prüfung von Zahlen, Platzhaltern und Bildschirmgrößen

Ersatz für Punkt 4 des Prüfauftrags:

> **4. Platzbedarf, Zahlen und technische Prüfung**
>
> Prüfen Sie alle Knopftexte auf die Grenze von 22 Zeichen. Zählen Sie Leerzeichen und Satzzeichen mit.
>
> Prüfen Sie außerdem die tatsächliche Darstellung auf einem 375-pt-Bildschirm mit normaler und vergrößerter Schrift. Melden Sie abgeschnittene Texte, unverständliche Umbrüche und nicht vollständig lesbare Knöpfe.
>
> Prüfen Sie alle Mengenangaben mindestens mit den Werten 0, 1, 2, 5, 11, 21, 22 und 25, soweit diese Werte in der App vorkommen können. Berücksichtigen Sie die Mehrzahlregeln der jeweiligen Sprache.
>
> Prüfen Sie bei mehreren Zahlen in einem Satz auch unterschiedliche Kombinationen, beispielsweise eine sichere, zwei unsichere und eine unlesbare Zeile.
>
> Prüfen Sie die gesprochenen Texte für VoiceOver getrennt von den sichtbaren Kurztexten.
>
> Vergleichen Sie die Platzhalter je Schlüssel nach Anzahl, Datentyp und Argumentposition. Eine sprachlich notwendige Umstellung ist zulässig, sofern die Zuordnung zu den Argumenten erhalten bleibt.
>
> Kennzeichnen Sie Prüfungen, die ohne laufende App oder ohne vollständigen Sprachkatalog nicht möglich sind, ausdrücklich als „nicht geprüft“.

### H. Ergänzung zur Bewertung

Die bisher verlangte einzelne Schulnote pro Sprache reicht nicht aus.

> Geben Sie je Sprache getrennte Bewertungen für sprachliche Natürlichkeit, fachliche Richtigkeit und technische Verwendbarkeit ab.
>
> Kennzeichnen Sie jeden Befund mit „hoch“, „mittel“ oder „niedrig“.
>
> Ein Befund mit Gewicht „hoch“ darf nicht durch eine gute Gesamtnote ausgeglichen werden. Nennen Sie am Ende ausdrücklich, welche Befunde einer Freigabe entgegenstehen.

## Urteil: Gibt es noch Einwände mit Gewicht "hoch"? (ja/nein, welche)

**Ja.**

| Nr. | Einwand | Betroffene Sprachen |
|---:|---|---|
| 1 | Unbelegte Zusagen zur Vollständigkeit und Richtigkeit von Lesarten | Alle |
| 2 | Unklare Abgrenzung zwischen Speicherung beim Lesedienst und auf dem iPhone | Alle |
| 3 | Missverständliche Löschbestätigungen | PT, NL |
| 4 | Ausschließliche Deutung von `p. m.` als „nach dem Tod“ | Alle |
| 5 | Historische Krankheitsbezeichnungen werden zu scheinbar gesicherten Diagnosen | Alle |
| 6 | Verengung von Personennamen auf Vornamen | PL |
| 7 | Verwechslung von Längen- und Raummaßen bei der Klafter | Alle, besonders IT |
| 8 | Unbelegte Eigentumsverhältnisse beim Hufner | Alle |

**Freigabeurteil: nicht freigabereif.**

Die schwersten Probleme liegen nicht in einzelnen unnatürlichen Formulierungen. Sie liegen in Aussagen, die Familienforscher zu falschen historischen Schlussfolgerungen führen können, und in unklaren Angaben zum Umgang mit ihren persönlichen Dokumenten.

Ob diese Einwände bereits erhoben, zurückgewiesen oder angeblich erledigt wurden, kann erst nach Vorlage der früheren Kritik und der Stellungnahme beurteilt werden.
