# Gegenlesen: frage-store-wegbuch-1

Stand: 2026-12-23 15:14 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/store-wegbuch-auftrag.md docs/qualitaet/gegenlesen/eingabe/store-wegbuch.md · geschätzte Kosten: 0.66 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# 1. Sprachprüfung und Fachbegriffe

**Gesamturteil: Noch nicht zur Einreichung freigeben.** Die Texte sind verständlich, aber die sechs nachträglich erstellten Übersetzungen übernehmen zu viele deutsche Satzmuster. Das größere Problem ist allerdings die Produktpositionierung: Die automatische Fahrterkennung wird als zentraler Nutzen verkauft, obwohl sie ausschließlich zu Premium gehört. Diese Einschränkung erfährt der Leser erst am Ende der Beschreibung.

**Kennzeichnung meiner Aussagen:**

- **[S] Sicher:** unmittelbar aus dem vorgelegten Text feststellbar, einschließlich der nachgezählten Zeichen.
- **[G] Gedächtnis:** bekannte Apple-Richtlinien und Store-Konventionen, ohne aktuellen Live-Abgleich mit Apple.
- **[E] Einschätzung:** sprachliches Urteil, Produktberatung, ASO-Empfehlung oder Risikobewertung. Keine behaupteten Suchvolumina oder Conversion-Daten.

Die tatsächliche Implementierung, die Steuerkonformität und die aktuellen App-Store-Connect-Einstellungen konnte ich nicht überprüfen.

## 1.1 Fachbegriffe, Namen und Untertitel

| Sprache | Bewertung [E] | Empfohlener Name | Empfohlener Untertitel |
|---|---|---|---|
| DE | „Fahrtenbuch“ ist eindeutig richtig. Die Markenzeile ist sprachlich gut, wiederholt allerdings das Hauptsuchwort. | Kilovia – Fahrtenbuch | Jede Fahrt. Ein Fahrtenbuch. |
| EN | „Mileage Log“ ist richtig und verständlich. „Mileage Tracker“ wäre eine mögliche Alternative, aber keine nachweislich bessere ohne Suchdaten. | Kilovia – Mileage Log | Every trip. One logbook. |
| FR | „Carnet de bord“ ist korrekt, aber unspezifisch. „Journal de bord“ ist ebenfalls mehrdeutig. „Carnet kilométrique“ stellt den automobilen Zweck klarer heraus. | Kilovia – Carnet kilométrique | Chaque trajet. Un carnet. |
| ES | „Kilometraje“ ist richtig. „Libro de viajes“ klingt dagegen nach Reisetagebuch. Für geschäftliche Fahrten ist „trayecto“ häufig präziser als „viaje“. | Kilovia – Kilometraje | Cada trayecto. Un registro. |
| IT | „Registro chilometrico“ ist fachlich treffend, passt aber zusammen mit der Marke nicht in das Namensfeld. „Registro viaggi“ ist verständlich, aber weniger präzise. | Kilovia – Registro chilometri | Ogni viaggio. Un registro. |
| PT | Der Text ist eindeutig europäisches Portugiesisch. „Quilometragem“ ist richtig. „Livro de viagens“ ist als Produktbezeichnung zu touristisch. | Kilovia – Quilometragem | Cada viagem. Um registo. |
| NL | „Rittenregistratie“ ist genau der passende Fachbegriff. Der Name ist einer der besten des Pakets. | Kilovia – Rittenregistratie | Elke rit. Eén logboek. |
| PL | „Ewidencja przebiegu“ ist eine sinnvolle Verkürzung von „ewidencja przebiegu pojazdu“. „Trasa“ bezeichnet eher die Strecke, „przejazd“ die einzelne Fahrt. | Kilovia – Ewidencja przebiegu | Przejazdy w jednej ewidencji |

**Widerspruch zum Entwurf:** Die Entscheidung, in ES und PT die Reisetagebuch-Begriffe aus dem Namen zu entfernen, war richtig. Dann muss sie aber auch in Untertitel und Beschreibung konsequent umgesetzt werden. Eine schlechte Übersetzung wird nicht dadurch besser, dass sie bereits in der App steht.

## 1.2 Wiederkehrende sprachliche Schwächen

| Problem | Bewertung | Konsequenz |
|---|---|---|
| „Fahrten kommen von selbst“ und wörtliche Übersetzungen | [E] In fast allen Sprachen künstlich, teilweise unfreiwillig komisch. | Funktionsorientierte Überschrift verwenden: automatische Fahrterkennung. |
| „Ohne dass Sie daran denken müssen“ | [S/E] Widerspricht dem erforderlichen Einordnen und Ergänzen von Fahrten. | Automatisierung konkret benennen, keine vollständige Sorglosigkeit versprechen. |
| „Fahrten reihen sich wie Tachostände aneinander“ | [E] Unklare Metapher, in Übersetzungen besonders schwach. | Direkt erklären, dass Kilometerstände verglichen und Lücken erkennbar werden. |
| „Sortieren“ statt „Einordnen“ | [E] Sortieren verändert gewöhnlich eine Reihenfolge; hier wird eine Kategorie zugewiesen. | EN *categorize*, FR *classer*, ES *clasificar*, IT *classificare*, PT *classificar*, NL *indelen*, PL *klasyfikować*. |
| „Frist“, „deadline“, „délai“ usw. | [S/E] Unklar, ob eine gesetzliche Frist, eine App-interne Frist oder eine Erinnerung gemeint ist. | Nur bei tatsächlich vorhandener, erklärbarer Frist verwenden. |
| „Ein Tipp genügt“, „mit einem Wisch“ | [S] Der Entwurf beschreibt zugleich „Wischen, bestätigen“. | Bedienablauf vereinheitlichen. Keine Ein-Gesten-Zusage bei zwei notwendigen Aktionen. |
| „Bericht fürs Finanzamt“ | [E] Klingt stärker nach steuerlicher Eignung als nötig. | Den tatsächlichen Nutzen nennen: Monats- und Jahresberichte mit Änderungsprotokoll. |
| „Anforderungen an ein Fahrtenbuch“ | [E] Ungeprüfte fachliche Aussage, insbesondere in sieben ausländischen Märkten. | Bis zur jeweiligen Prüfung vollständig streichen. |

---

# 2. Längenprüfung nach App-Store-Grenzen

## 2.1 Vorliegender Entwurf

**[S]** Nachgezählt einschließlich Leerzeichen, Bindestrich/Gedankenstrich, Satzzeichen und Kommas, ohne Markdown-Auszeichnungen. Die vorgegebenen Grenzen von 30/30/170 werden eingehalten.

| Sprache | Name / 30 | Untertitel / 30 | Werbetext / 170 | Stichwörter / 100 | Ergebnis |
|---|---:|---:|---:|---:|---|
| DE | 21 | 28 | 142 | 100 | ✓ Vollständig |
| EN | 21 | 24 | 125 | 94 | ✓ Vollständig |
| FR | 24 | 25 | 152 | — | ⚠ Stichwörter fehlen |
| ES | 21 | 21 | 137 | — | ⚠ Stichwörter fehlen |
| IT | 25 | 26 | 138 | — | ⚠ Stichwörter fehlen |
| PT | 23 | 22 | 135 | — | ⚠ Stichwörter fehlen |
| NL | 27 | 22 | 136 | — | ⚠ Stichwörter fehlen |
| PL | 29 | 29 | 132 | — | ⚠ Stichwörter fehlen |

**Ergebnis:** Kein vorhandenes Feld überschreitet die angegebene Zeichengrenze. Die Behauptung „alle in der Grenze“ ist trotzdem als Fertigmeldung zu großzügig: Sechs von acht lokalisierten Stichwortfeldern fehlen im vorgelegten Paket.

### Wichtige Korrektur zu den Stichwörtern

**[G]** Apple verwendet in seinen Veröffentlichungen sowohl die Formulierung „100 characters“ als auch in der technischen App-Store-Connect-Dokumentation meines Wissens „100 bytes“. Diesen Unterschied würde ich nicht ignorieren.

**Empfehlung:** Intern beide Grenzen prüfen und vorsichtshalber maximal 100 UTF-8-Bytes zulassen. Das betrifft insbesondere FR, ES, PT und PL. Bei den vorhandenen DE- und EN-Listen sind alle Zeichen ASCII, daher besteht dort kein Unterschied.

## 2.2 Empfohlene Ersatzfassungen aus Abschnitt 4

Auch die vorgeschlagenen Namen, Untertitel und Werbetexte passen in die Grenzen.

| Sprache | Name | Untertitel | Werbetext | Stichwörter: Zeichen / UTF-8-Bytes |
|---|---:|---:|---:|---:|
| DE | 21 | 28 | 144 | 99 / 99 |
| EN | 21 | 24 | 123 | 75 / 75 |
| FR | 29 | 25 | 154 | 75 / 77 |
| ES | 21 | 27 | 155 | 64 / 66 |
| IT | 29 | 26 | 140 | 61 / 61 |
| PT | 23 | 24 | 150 | 71 / 74 |
| NL | 27 | 22 | 126 | 71 / 72 |
| PL | 29 | 28 | 152 | 60 / 61 |

Die Stichwortfelder müssen nicht um jeden Preis ausgeschöpft werden. Relevanz geht vor künstlichem Auffüllen.

## 2.3 Beschreibungen

**[S]** Keine der vorgelegten Beschreibungen liegt erkennbar in der Nähe der 4.000-Zeichen-Grenze. Die sechs angegebenen Python-Zählergebnisse habe ich nicht separat reproduziert; die Größenordnung ist plausibel.

**[G]** App-Store-Beschreibungen werden als Klartext behandelt. Die Markdown-Fettmarkierungen `**` deshalb vor der Übertragung entfernen. Ebenso gehören die internen Zeichenzahlhinweise selbstverständlich nicht in die Store-Felder.

---

# 3. Risiken: Apple, Steuerrecht und Datenschutz

## 3.1 Freigaberelevante Risiken

| Priorität | Stelle | Bewertung | Erforderliche Korrektur |
|---|---|---|---|
| **P0** | Funktionen laut Entwurf gebaut, noch nicht kompiliert | [S] Keine belastbare Bestätigung der beworbenen Funktionen. [G] Risiko unter Apple 2.3 und gegebenenfalls 2.1. | Erst nach erfolgreichem Build und Funktionstest einreichen. |
| **P0** | Automatische Erkennung in allen Werbetexten und am Anfang der Beschreibungen | [S] Kostenpflichtigkeit erst am Ende erkennbar. [G] Risiko unter 2.3.2. | Premium direkt bei der erstmaligen Erwähnung nennen. Auch auf den entsprechenden Screenshots. |
| **P0** | „Nach den gängigen Anforderungen …“ in allen acht Sprachen | [S] Laut Unterlagen noch nicht fachlich geprüft. | In sämtlichen Sprachen entfernen. Keine pauschale internationale Übertragung deutscher Annahmen. |
| **P0** | „Nur Start und Ziel“ | [S] Beschriebenes Sollverhalten, aber technisch nicht verifiziert. | Tatsächliche Karten-, Standort- und Netzwerkzugriffe prüfen. Bis dahin „nur“ vermeiden. |
| **P0** | „Keine Analyse“, „No analytics“ usw. | [S] Nicht anhand des Codes oder der eingebundenen Bibliotheken belegbar. | SDKs, Diagnoseübermittlung und eigene Telemetrie prüfen. Aussage präzisieren oder entfernen. |
| **P1** | „Jede Änderung bleibt sichtbar“ | [E] Sehr starke Vollständigkeitszusage. | Löschen, Zusammenführen, Aufteilen, Rückgängig, Nachbearbeitung und Export testen. |
| **P1** | „Das Foto wird nicht gespeichert“ | [E] Technisch stärker als „nicht dauerhaft aufbewahrt“. | Kamera-, OCR-, Cache- und Dateiverhalten prüfen. |
| **P1** | „Lesen und Export immer“ | [E] Unbegrenzte Leistungszusage, auch nach Abo-Ende. | Konkret benennen, was ohne Premium sowie nach Kündigung möglich ist. |
| **P1** | „Unbegrenzt Fahrten“ | [E] Nur zulässig, wenn keine relevanten tariflichen Begrenzungen bestehen. | Im Zweifel „ohne monatliches Fahrtenlimit“. |
| **P1** | Monatserinnerung am ersten Werktag | [E] „Werktag“ ist nicht in allen Märkten gleich definiert. Berechtigungen und Feiertage spielen ebenfalls eine Rolle. | Wenn nicht landesspezifisch umgesetzt: „Erinnerung zu Monatsbeginn“. |
| **P1** | „1%-regel“, „deduction“ in Stichwörtern | [E] Möglicherweise Erwartung konkreter Steuerberechnungen oder steuerlicher Absetzbarkeit. | Entfernen, sofern diese Funktionen nicht tatsächlich vorhanden sind. |
| **P2** | „gps“ | [E] Kann lückenlose GPS-Streckenaufzeichnung erwarten lassen. | Nur verwenden, wenn die tatsächliche Funktion diese Erwartung erfüllt. |

P0 = vor Einreichung zwingend klären; P1 = vor Veröffentlichung korrigieren oder belegen; P2 = Optimierung.

## 3.2 Steuerliche Aussagen

**[S] Positiv:** Ich finde im vorgelegten Text keine ausdrückliche Zusage „finanzamtsicher“, „GoBD-konform“, „behördlich anerkannt“ oder eine entsprechende unmittelbare Übersetzung.

**[E] Negativ:** Der Entwurf versucht trotzdem, die ungeprüfte steuerliche Eignung indirekt zu vermitteln. Besonders problematisch ist die Kombination aus:

1. „Bericht fürs Finanzamt“,
2. „nach den gängigen Anforderungen aufgebaut“,
3. Änderungsprotokoll und Prüfsumme,
4. anschließendem relativierenden Hinweis auf die Steuerberatung.

Der letzte Satz macht die vorherige Tatsachenbehauptung nicht automatisch belastbar.

**Eine Prüfsumme ist kein Beleg für steuerrechtliche Ordnungsmäßigkeit.** Sie ist zunächst eine technische Eigenschaft. Ebenso beweist ein Änderungsprotokoll allein keine vollständige oder manipulationssichere Dokumentation.

| Sprache | Zu streichende oder abzuschwächende Formulierung | Neutraler Ersatz |
|---|---|---|
| DE | Bericht fürs Finanzamt | Monats- und Jahresberichte |
| EN | Reports for your taxes | Monthly and annual reports |
| FR | Un rapport pour le fisc | Rapports mensuels et annuels |
| ES | Informe para Hacienda | Informes mensuales y anuales |
| IT | Report per il fisco | Report mensili e annuali |
| PT | Relatório para as Finanças | Relatórios mensais e anuais |
| NL | Rapport voor de belasting | Maand- en jaarrapporten |
| PL | Raport dla urzędu skarbowego | Raporty miesięczne i roczne |

Die neutrale Variante verhindert auch unnötige Länderbindung: *Hacienda* und *Finanças* sind beispielsweise deutlich regionaler als die jeweiligen Sprachversionen des Stores.

## 3.3 Apple-Richtlinien

**[G] Aus dem Gedächtnis, nicht aktuell live abgeglichen:**

| Richtlinie | Bedeutung für Kilovia |
|---|---|
| **2.3 – Accurate Metadata** | Metadaten müssen den tatsächlichen Funktionsumfang zutreffend wiedergeben. |
| **2.3.2 – In-App Purchases** | Wenn hervorgehobene Funktionen einen zusätzlichen Kauf bzw. ein Abo erfordern, muss das hinreichend deutlich werden. |
| **2.3.7 – Name und Metadaten** | Keine irreführenden Suchbegriffe, unberechtigte Verwendung fremder Marken oder irrelevante Keyword-Manipulation. |
| **5.1.1 – Data Collection and Storage** | Datenschutzinformationen, Zweckbindung und erforderliche Berechtigungen müssen zum tatsächlichen Datenverhalten passen. |
| **5.1.2 – Data Use and Sharing** | Datenverwendung und Weitergabe müssen den offengelegten Zwecken entsprechen. |
| **5.1.5 – Location Services** | Standortverwendung muss für die Funktion relevant und für Nutzer nachvollziehbar sein. |
| **3.1.2 – Subscriptions** | Premium-Angebot, Abo-Leistung und Kaufbedingungen müssen transparent dargestellt werden. |

**Korrektur einer zu pauschalen internen Regel:** Apple 2.3.7 bedeutet nicht, dass in einer Beschreibung keinerlei fremde Marke vorkommen darf. Die sachliche Benennung von iPhone, Siri oder Apples Kartendienst ist etwas anderes als das Einschleusen eines Konkurrentennamens in Suchbegriffe. Die jeweilige Markenverwendung muss dennoch korrekt sein.

**[S]** Im Entwurf stehen keine erkennbaren Namen konkurrierender Fahrtenbuch-Apps.

Dass Siri nur in DE und EN beworben wird, ist bei entsprechend begrenzter Sprachunterstützung richtig. Nicht aus Gründen der Textsymmetrie in die anderen sechs Sprachen übernehmen.

Maßgebliche Originalquellen für den abschließenden Abgleich:

- [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Apple App Store Connect – Platform version information](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)
- [Apple App Privacy Details](https://developer.apple.com/app-store/app-privacy-details/)

## 3.4 Datenschutz: Was vor der Freigabe nachgewiesen werden muss

Die Trennung zwischen lokal gespeicherten Fahrten und der Übermittlung von Start und Ziel ist grundsätzlich richtig. Die derzeitigen Texte sind trotzdem zu absolut.

| Aussage | Vor Freigabe prüfen |
|---|---|
| Fahrten bleiben auf dem iPhone | iCloud-Backups, CloudKit, Synchronisierung, Gerätewechsel, Diagnoseprotokolle, Exporte. |
| Nur Start und Ziel werden übertragen | Geocoding, Routensuche, Kartendarstellung, Zwischenpunkte, zusätzliche Standortanfragen und SDK-Kommunikation. |
| Foto wird nicht gespeichert | Temporäre Dateien, Bildbibliothek, Cache und OCR-Verarbeitung. |
| Keine Analyse | Eigene Nutzungsanalyse, eingebundene SDKs, Absturzberichte und Diagnosefunktionen auseinanderhalten. |
| Kein Konto | Tatsächlich kein separates Kilovia-Konto und keine Registrierungspflicht. |
| Automatische Erkennung | Hintergrundstandort, Bewegungsdaten, erforderliche Berechtigungen und Verhalten bei deaktivierter Erlaubnis. |

**[E] Empfohlene deutsche Grundfassung auf Basis des beschriebenen Sollverhaltens:**

> Kilovia speichert Fahrten, Kilometerstände und Orte auf Ihrem iPhone. Für die Adresssuche und die Berechnung von Streckenlängen übermittelt Kilovia Start- und Zielpunkte an Apples Kartendienst. Sie benötigen kein Kilovia-Konto.

Nach technischem Nachweis ergänzbar:

> Keine Werbung. Keine Analyse Ihres Nutzungsverhaltens durch Kilovia.

Die Aussage „Keine Analyse“ allein würde ich nicht verwenden. Die App analysiert schließlich ausdrücklich frühere Fahrten, Orte und Arbeitszeiten, um Vorschläge zu erzeugen. Gemeint ist offenbar keine **Nutzungsanalyse durch den Anbieter**. Das ist etwas anderes.

Aus der lokalen Speicherung folgt außerdem nicht automatisch, dass in den App-Store-Datenschutzangaben „Keine Daten erfasst“ gewählt werden darf. Das muss anhand der tatsächlichen Datenflüsse und der Apple-Definitionen entschieden werden.

---

# 4. Ergebnis – konkrete Korrekturen je Sprache

Die folgenden Ersatztexte sind redaktionelle Empfehlungen **[E]**. Sie setzen voraus, dass die jeweils genannten Funktionen bei der technischen Prüfung bestätigt werden. Die Stichwörter sind Relevanzvorschläge, keine datenbasiert ermittelten ASO-Rankings.

## 4.1 DE – Deutsch

| Stelle | Problem | Ersatz |
|---|---|---|
| Name und Untertitel | Sprachlich richtig. | **Kilovia – Fahrtenbuch** / **Jede Fahrt. Ein Fahrtenbuch.** |
| Werbetext | Finanzamtsbezug, Premium-Vorteil nicht gekennzeichnet, Ein-Wisch-Zusage. | Geschäftlich oder privat? Ordnen Sie Fahrten ein und exportieren Sie Berichte als PDF oder CSV. Mit Premium erkennt Kilovia Fahrten automatisch. |
| Einstieg | „Ohne dass Sie daran denken müssen“ verspricht zu viel. | Mit Kilovia erfassen Sie private und geschäftliche Fahrten und erstellen Berichte als PDF oder CSV. |
| Fahrten kommen von selbst | Werblich, aber unpräzise. | **Automatische Fahrterkennung mit Premium** – Auf Wunsch erkennt Kilovia Ihre Fahrten automatisch und fragt nach dem Parken, ob Sie geschäftlich oder privat unterwegs waren. |
| „Kilometern aus der Route oder vom Tacho“ | Der Tacho misst umgangssprachlich die Geschwindigkeit; fachlich ist der Kilometerzähler gemeint. | Die Strecke übernehmen Sie aus der Routenberechnung oder ermitteln sie anhand der Kilometerstände. |
| „Die älteste mit Frist oben“ | Holprig und fachlich unklar. | Noch nicht eingeordnete Fahrten finden Sie im Eingang, die älteste zuerst. |
| „Fahrten reihen sich wie Tachostände aneinander“ | Unnatürlicher Vergleich. | Anhand der Kilometerstände erkennen Sie Lücken zwischen aufeinanderfolgenden Fahrten. |
| Bericht | „Direkt an Steuerberater oder Buchhaltung teilen“ ist schlechtes Deutsch. | **Monats- und Jahresberichte** – Exportieren Sie Ihre Fahrten als PDF oder CSV, mit Änderungsprotokoll und Prüfsumme. Teilen Sie den Bericht mit Ihrer Steuerberatung oder Buchhaltung. |
| Datenschutz | Zu absolute Formulierungen. | Kilovia speichert Fahrten, Kilometerstände und Orte auf Ihrem iPhone. Für die Adresssuche und die Berechnung von Streckenlängen übermittelt Kilovia Start- und Zielpunkte an Apples Kartendienst. |
| Gratis/Premium | Telegrammstil; „Lesen und Export immer“ ist zu absolut. | **Kostenlos:** 15 neue Fahrten pro Monat. Gespeicherte Fahrten können Sie auch ohne Premium ansehen und exportieren. **Kilovia Premium:** automatische Fahrterkennung und kein monatliches Fahrtenlimit. |
| Schlusssatz | Ungeprüfte Anforderungserfüllung. | Ob das Fahrtenbuch für Ihre steuerlichen Zwecke geeignet ist, klären Sie bitte mit Ihrer Steuerberatung. |
| Stichwörter | `1%-regel` suggeriert Steuerfunktion; `gps` möglicherweise falsche Erwartung. | `kilometer,dienstwagen,firmenwagen,steuer,km,reisekosten,fahrtkosten,tachostand,bericht,pdf,csv,auto` |

**Anmerkung:** Für Österreich ist „Kilometerstand“ ebenfalls die bessere überregionale Formulierung. Für die Schweiz wäre bei eigener Lokalisierung zusätzlich die Schweizer Rechtschreibung zu beachten.

## 4.2 EN – Englisch

| Stelle | Problem | Ersatz |
|---|---|---|
| Name und Untertitel | Beides idiomatisch und verständlich. | **Kilovia – Mileage Log** / **Every trip. One logbook.** |
| Werbetext | „Sort“ ist fachlich ungenau; „trips live on your iPhone“ klingt bemüht. | Business or personal? Categorize trips and export reports as PDF or CSV. With Premium, Kilovia detects trips automatically. |
| Einstieg | „Without you having to think about it“ übertreibt. | Keep track of business and personal mileage and export your trip records as PDF or CSV. |
| Trips arrive by themselves | Deutlich übersetzt, nicht idiomatisch. | **Automatic trip detection with Premium** – Kilovia can detect drives automatically and ask you to categorize them after you park. |
| Manual trips are just as quick | Unbelegte Gleichwertigkeit. | Add trips manually using the calculated route distance or your odometer readings. |
| Open trips wait in the inbox | „Open trips“ kann noch laufende Fahrten bedeuten. | Trips that still need a category appear in your inbox, oldest first. |
| Tap the reason and the contact | „Reason“ und „contact“ sind unpräzise. | Select the purpose of your trip and the business contact instead of typing them in. |
| A log that holds together | Unnatürliche Überschrift. | **Spot gaps in your mileage log** – Compare consecutive odometer readings to identify gaps between trips. |
| A month or a year as PDF and CSV | Satzfragment; fehlender Artikel. | **Monthly and annual reports** – Export a month or a year of trip records as a PDF or CSV file, including a change log and checksum. |
| Datenschutz | „Live“ und „only“ vermeiden. | Kilovia stores trips, odometer readings and places on your iPhone. To look up addresses and calculate route distances, Kilovia sends start and end points to Apple’s mapping service. |
| Gratis/Premium | „Reading and export always“ ist kein natürliches Englisch. | **Free:** Add up to 15 trips per month. You can view and export saved trips without Premium. **Kilovia Premium:** Automatic trip detection and no monthly trip limit. |
| Schlusssatz | „Whether it meets yours“ ist vage; keine einheitlichen internationalen Anforderungen. | Ask your tax adviser whether these records meet your specific tax requirements. |
| Stichwörter | `logbook` und `trips` überschneiden sich mit dem Untertitel; `deduction` ist unnötig steuerlastig. | `tracker,business,car,tax,odometer,drive,report,pdf,csv,expense,work,vehicle` |

**Marktentscheidung:** Der Entwurf vermischt international verständliches Englisch mit US-dominierten Begriffen. Die Ersatzfassung orientiert sich an US-Englisch. Für en-GB wären unter anderem *categorise* und gegebenenfalls *tax adviser* konsequent zu verwenden.

## 4.3 FR – Französisch

| Stelle | Problem | Ersatz |
|---|---|---|
| Name | „Carnet de bord“ ist nicht falsch, aber wenig spezifisch. | **Kilovia – Carnet kilométrique** |
| Untertitel | Funktioniert sprachlich. | **Chaque trajet. Un carnet.** |
| Werbetext | Aneinandergereihte Imperative, Steuerbezug, fehlender Premium-Hinweis. | Trajet professionnel ou personnel ? Classez vos trajets et exportez vos rapports en PDF ou CSV. Avec Premium, Kilovia détecte automatiquement vos trajets. |
| Einstieg | Allgemeines „carnet de bord“ und Überautomatisierung. | Avec Kilovia, enregistrez vos trajets professionnels et personnels et suivez les kilomètres parcourus. |
| Les trajets arrivent tout seuls | Wörtliche deutsche Übersetzung. | **Détection automatique avec Premium** – Kilovia peut détecter vos trajets et vous demander, après le stationnement, s’il s’agit d’un déplacement professionnel ou personnel. |
| Un toucher dans la notification | Unnatürlich. | Il suffit d’appuyer sur la notification. |
| Kilovia lit le chiffre | „Chiffre“ bezeichnet streng genommen eine einzelne Ziffer. | Kilovia lit le kilométrage affiché directement sur votre iPhone. |
| Classé en quelques secondes | Unklarer Singular ohne eindeutigen Bezug. | **Classez vos trajets en quelques secondes.** |
| Un carnet qui se tient | Umgangssprachlich und mehrdeutig. | **Repérez les écarts de kilométrage** – Comparez les relevés du compteur entre deux trajets successifs. |
| Rapport pour le fisc | „Le fisc“ ist umgangssprachlich; „vous rappelle le rapport“ unidiomatisch. | **Rapports mensuels et annuels** – Exportez vos trajets au format PDF ou CSV, avec l’historique des modifications et une somme de contrôle. Kilovia vous rappelle de préparer votre rapport en début de mois. |
| Datenschutz | „Restent chez vous“ klingt nach Aufenthalt zu Hause. | Kilovia enregistre vos trajets, les relevés du compteur et vos lieux sur votre iPhone. Pour rechercher des adresses et calculer les distances, Kilovia transmet les points de départ et d’arrivée au service cartographique d’Apple. |
| Gratis/Premium | Holpriger Telegrammstil. | **Gratuit :** jusqu’à 15 nouveaux trajets par mois. La consultation et l’exportation des trajets enregistrés restent accessibles sans Premium. **Kilovia Premium :** détection automatique et nombre de trajets illimité. |
| Schlusssatz | Unbelegte allgemeine Anforderungen. | Demandez à votre conseiller fiscal si ces relevés conviennent à votre situation. |
| Stichwörter | Fehlen. | `voiture,kilomètres,compteur,déplacement,professionnel,rapport,pdf,csv,frais` |

**Regional:** Französisches Steuer- und Spesenrecht nicht mit kanadischen oder belgischen Anforderungen gleichsetzen. „Indemnités kilométriques“ würde ich nur einsetzen, wenn tatsächlich Kilometervergütungen berechnet werden.

## 4.4 ES – Spanisch

| Stelle | Problem | Ersatz |
|---|---|---|
| Name | „Kilometraje“ ist richtig. | **Kilovia – Kilometraje** |
| Untertitel | „Un libro“ ist hier zu unspezifisch und erinnert an ein Reisetagebuch. | **Cada trayecto. Un registro.** |
| Werbetext | „Viajes“ weniger präzise; Premium fehlt. | ¿Por trabajo o por motivos personales? Clasifica tus trayectos y exporta informes en PDF o CSV. Con Premium, Kilovia detecta los trayectos automáticamente. |
| Einstieg | „Libro de viajes“ ist der falsche Produktbegriff. | Con Kilovia puedes registrar tus trayectos profesionales y personales y llevar un control del kilometraje. |
| Los viajes llegan solos | Unnatürlich. | **Detección automática con Premium** – Kilovia puede detectar tus trayectos y preguntarte al aparcar si han sido por trabajo o por motivos personales. |
| ¿Trabajo o personal? | Grammatisch nicht parallel. | ¿Es un trayecto profesional o personal? |
| Kilómetros de la ruta o del cuentakilómetros | Schwerfällig. | Introduce la distancia calculada para la ruta o utiliza las lecturas del cuentakilómetros. |
| Los viajes pendientes esperan | Unnötige Personifizierung. | Los trayectos pendientes de clasificar aparecen en la bandeja de entrada, empezando por el más antiguo. |
| Un libro coherente | Klingt nach einem literarischen Werk. | **Detecta posibles lagunas en el registro** – Compara las lecturas del cuentakilómetros entre trayectos consecutivos. |
| Informe para Hacienda | Stark auf Spanien festgelegt. | **Informes mensuales y anuales** – Exporta tus trayectos en PDF o CSV con un historial de cambios y una suma de comprobación. |
| Datenschutz | „Solo“ ohne technische Bestätigung entfernen. | Kilovia guarda tus trayectos, las lecturas del cuentakilómetros y tus lugares en el iPhone. Para buscar direcciones y calcular distancias, envía los puntos de origen y destino al servicio de mapas de Apple. |
| Gratis/Premium | „Consultar y exportar, siempre“ wirkt künstlich. | **Gratis:** hasta 15 trayectos nuevos al mes. Puedes consultar y exportar los trayectos guardados sin Premium. **Kilovia Premium:** detección automática y trayectos ilimitados. |
| Schlusssatz | „Requisitos habituales de un libro de viajes“ ist fachlich schwach und ungeprüft. | Consulta con tu asesor fiscal si estos registros se ajustan a tu situación. |
| Stichwörter | Fehlen. | `coche,kilómetros,cuentakilómetros,trabajo,informe,gastos,pdf,csv` |

**Regional:** Die vorhandene Sprachfassung ist es-ES. Insbesondere *aparcar*, *coche*, *cuentakilómetros* und *gestoría* sind keine neutrale Lokalisierung für alle lateinamerikanischen Märkte.

## 4.5 IT – Italienisch

| Stelle | Problem | Ersatz |
|---|---|---|
| Name | „Registro viaggi“ ist verständlich, wirkt aber allgemeiner als erforderlich. | **Kilovia – Registro chilometri** |
| Untertitel | Gut. | **Ogni viaggio. Un registro.** |
| Werbetext | „Per le tasse“ ist umgangssprachlich; Premium fehlt. | Per lavoro o per motivi personali? Classifica i viaggi ed esporta i report in PDF o CSV. Con Premium, Kilovia rileva i viaggi in automatico. |
| Einstieg | „Registro chilometrico“ ist hier richtig und sollte bleiben. | Con Kilovia puoi tenere un registro chilometrico dei tuoi viaggi di lavoro e personali. |
| I viaggi arrivano da soli | Deutsche Satzstruktur. | **Rilevamento automatico con Premium** – Kilovia può rilevare automaticamente i tuoi viaggi e chiederti, dopo aver parcheggiato, se si tratta di un viaggio di lavoro o personale. |
| Lavoro o privato? | Stilistisch nicht parallel. | Per lavoro o per motivi personali? |
| Chilometri dal percorso | Unidiomatisch. | Usa la distanza calcolata per il percorso oppure inserisci le letture del contachilometri. |
| Ordinati in pochi secondi | „Ordinare“ legt Sortieren nahe. | **Classifica i viaggi in pochi secondi.** |
| Partner visitato | Fremd und unpersönlich. | Seleziona il motivo del viaggio e il cliente o il contatto di lavoro. |
| Un registro coerente | Vage. | **Individua le differenze di chilometraggio** – Confronta le letture del contachilometri tra un viaggio e il successivo. |
| Report per il fisco | Unnötige steuerliche Positionierung. | **Report mensili e annuali** – Esporta i viaggi in PDF o CSV con la cronologia delle modifiche e il checksum. |
| Datenschutz | Formulierung präzisieren. | Kilovia salva sul tuo iPhone i viaggi, le letture del contachilometri e i luoghi. Per cercare gli indirizzi e calcolare le distanze, invia i punti di partenza e di arrivo al servizio di mappe di Apple. |
| Gratis/Premium | „Consultazione ed esportazione sempre“ ist kein guter Satz. | **Gratis:** fino a 15 nuovi viaggi al mese. Puoi consultare ed esportare i viaggi salvati anche senza Premium. **Kilovia Premium:** rilevamento automatico e viaggi illimitati. |
| Schlusssatz | Ungeprüfte Anforderungen. | Chiedi al tuo commercialista se il registro è adatto alle tue esigenze fiscali. |
| Stichwörter | Fehlen. | `auto,contachilometri,trasferta,lavoro,percorso,report,pdf,csv` |

**Wichtig:** `Kilovia – Registro chilometrico` hätte **31 Zeichen** und ist deshalb trotz des fachlich passenden Begriffs keine zulässige Namensfassung.

## 4.6 PT – Portugiesisch (Portugal)

| Stelle | Problem | Ersatz |
|---|---|---|
| Name | „Quilometragem“ ist richtig. | **Kilovia – Quilometragem** |
| Untertitel | „Um livro“ ist zu allgemein. | **Cada viagem. Um registo.** |
| Werbetext | Deutlicher Anredewechsel: „Deteta“, „classifica-as“, „partilha“ gegenüber „seu“. | Viagem profissional ou pessoal? Classifique as viagens e exporte relatórios em PDF ou CSV. Com o Premium, o Kilovia deteta as viagens automaticamente. |
| Einstieg | „Livro de viagens“ klingt touristisch. | Com o Kilovia, pode registar as suas viagens profissionais e pessoais e acompanhar os quilómetros percorridos. |
| As viagens chegam sozinhas | Unnatürliche wörtliche Übersetzung. | **Deteção automática com o Premium** – O Kilovia pode detetar automaticamente as suas viagens e perguntar, depois de estacionar, se a viagem foi profissional ou pessoal. |
| Quilómetros do percurso ou do conta-quilómetros | Holprige Konstruktion. | Utilize a distância calculada para o percurso ou introduza as leituras do conta-quilómetros. |
| As viagens por classificar esperam | Künstliche Personifizierung. | As viagens por classificar aparecem na caixa de entrada, começando pela mais antiga. |
| Parceiro visitado | Unnatürlich und potenziell missverständlich. | Selecione o motivo da viagem e o cliente ou contacto profissional. |
| Um livro coerente | Kein guter Fachbegriff. | **Identifique diferenças na quilometragem** – Compare as leituras do conta-quilómetros entre viagens consecutivas. |
| Relatório para as Finanças | Portugiesische Behördenassoziation. | **Relatórios mensais e anuais** – Exporte as viagens em PDF ou CSV, com o histórico de alterações e uma soma de verificação. |
| Datenschutz | „Apenas“ nicht ungeprüft verwenden. | O Kilovia guarda as viagens, as leituras do conta-quilómetros e os locais no seu iPhone. Para procurar moradas e calcular distâncias, envia os pontos de partida e de chegada ao serviço de mapas da Apple. |
| Gratis/Premium | Unnatürlicher Telegrammstil. | **Grátis:** até 15 novas viagens por mês. Pode consultar e exportar as viagens guardadas mesmo sem o Premium. **Kilovia Premium:** deteção automática e viagens ilimitadas. |
| Schlusssatz | Unbelegte allgemeine Anforderungen. | Confirme com o seu contabilista se estes registos são adequados à sua situação fiscal. |
| Stichwörter | Fehlen. | `carro,quilómetros,conta-quilómetros,trabalho,percurso,relatório,pdf,csv` |

**Wichtiger Lokalisierungsfehler:** Dies ist **pt-PT**, nicht pt-BR. Für Brasilien wären unter anderem *registro*, *quilômetros*, *detecção*, *compartilhar* und *contador* zu prüfen. Die bestehende Fassung nicht unverändert als brasilianisches Portugiesisch veröffentlichen.

## 4.7 NL – Niederländisch

| Stelle | Problem | Ersatz |
|---|---|---|
| Name und Untertitel | Sehr gute Fachterminologie. | **Kilovia – Rittenregistratie** / **Elke rit. Eén logboek.** |
| Werbetext | „Sorteer“ ist semantisch unpräzise; „voor de belasting“ klingt übersetzt. | Zakelijk of privé? Deel je ritten in en exporteer rapporten als pdf of csv. Met Premium herkent Kilovia je ritten automatisch. |
| Einstieg | Zu starke Sorglosigkeitszusage. | Met Kilovia houd je zakelijke en privéritten bij en maak je eenvoudig een rittenoverzicht. |
| Ritten komen vanzelf | Verständlich, aber wenig konkret. | **Automatische ritherkenning met Premium** – Kilovia kan je ritten automatisch herkennen en vraagt na het parkeren of je zakelijk of privé hebt gereden. |
| Kilometers uit de route | Unidiomatisch. | Gebruik de berekende routeafstand of voer de kilometerstanden in. |
| Open ritten | Kann noch nicht beendete Fahrten bedeuten. | Ritten die je nog moet indelen, staan in je inbox. De oudste rit staat bovenaan. |
| De reden van de rit en de zakenpartner tik je aan | Holprig. | Kies het ritdoel en de zakelijke contactpersoon zonder ze opnieuw te hoeven invoeren. |
| Ritten sluiten op elkaar aan zoals kilometerstanden | Unnatürlicher Vergleich. | **Ontdek ontbrekende ritten** – Door opeenvolgende kilometerstanden te vergelijken, zie je waar verschillen ontstaan. |
| Rapport voor de belasting | Sprachlich schwach und steuerlich unnötig. | **Maand- en jaarrapporten** – Exporteer je ritten als pdf of csv, inclusief een wijzigingslogboek en controlesom. |
| Datenschutz | „Geen analyse“ ist zu umfassend. | Kilovia bewaart je ritten, kilometerstanden en locaties op je iPhone. Om adressen op te zoeken en afstanden te berekenen, stuurt Kilovia de begin- en eindpunten naar de kaartendienst van Apple. |
| Gratis/Premium | „Onbeperkt ritten“ ist in dieser Konstruktion ungrammatisch. | **Gratis:** maximaal 15 nieuwe ritten per maand. Je kunt opgeslagen ritten ook zonder Premium bekijken en exporteren. **Kilovia Premium:** automatische ritherkenning en een onbeperkt aantal ritten. |
| Schlusssatz | „Gangbare eisen“ kann an die konkreten niederländischen Behördenanforderungen denken lassen. | Vraag je belastingadviseur of deze rittenregistratie geschikt is voor jouw fiscale situatie. |
| Stichwörter | Fehlen. | `auto,kilometers,kilometerstand,zakelijk,privé,rapport,pdf,csv,leaseauto` |

**Zusätzlich:** „Ontdek ontbrekende ritten“ nur verwenden, wenn tatsächlich fehlende Fahrten identifizierbar sind. Erkennt die App lediglich abweichende Kilometerstände, lautet die sicherere Überschrift **Verschillen in kilometerstanden**.

## 4.8 PL – Polnisch

| Stelle | Problem | Ersatz |
|---|---|---|
| Name | „Ewidencja przebiegu“ ist als verkürzter Fachbegriff akzeptabel. | **Kilovia – Ewidencja przebiegu** |
| Untertitel | „Trasa“ ist die Strecke, nicht unbedingt die protokollierte Fahrt. | **Przejazdy w jednej ewidencji** |
| Werbetext | „Sortuj“ ist Sortieren statt Klassifizieren; Premium fehlt. | Przejazd służbowy czy prywatny? Oznaczaj przejazdy i eksportuj raporty w formacie PDF lub CSV. W wersji Premium Kilovia automatycznie wykrywa przejazdy. |
| Einstieg | Den vollständigen Fachbegriff wenigstens einmal ausschreiben. | Kilovia pomaga prowadzić ewidencję przebiegu pojazdu i rejestrować przejazdy służbowe oraz prywatne. |
| Przejazdy pojawiają się same | Klingt, als würden Fahrten ohne Zutun entstehen. | **Automatyczne wykrywanie przejazdów w wersji Premium** – Po zaparkowaniu Kilovia może zapytać, czy przejazd był służbowy, czy prywatny. |
| Z kilometrami z trasy | Schwerfällige Wiederholung. | Skorzystaj z odległości obliczonej na podstawie trasy lub wprowadź wskazania licznika. |
| Przypisane w kilka sekund | Unklar, was wem zugewiesen wird. | **Klasyfikuj przejazdy w kilka sekund.** |
| Otwarte przejazdy | Kann laufende Fahrten meinen. | Przejazdy wymagające sprawdzenia znajdziesz na liście, od najstarszego do najnowszego. |
| „i wyjaśnia dlaczego“ | Zeichensetzung und Satzbau verbessern. | Kilovia proponuje cel przejazdu na podstawie odwiedzanych miejsc, wcześniejszych przejazdów i godzin pracy. Wyjaśnia też, skąd wynika sugestia. |
| Przejazdy łączą się ze sobą jak kolejne stany licznika | Wörtlich übersetzter Vergleich. | **Wykrywaj luki w ewidencji** – Porównaj kolejne wskazania licznika, aby zauważyć różnice między przejazdami. |
| Raport dla urzędu skarbowego | Suggeriert eine speziell behördliche Verwendbarkeit. | **Raporty miesięczne i roczne** – Eksportuj przejazdy do plików PDF lub CSV wraz z historią zmian i sumą kontrolną. |
| Datenschutz | „Bez analityki“ ist technischer Jargon; Satz zur Standortweitergabe ist schwerfällig. | Kilovia zapisuje przejazdy, wskazania licznika i miejsca na Twoim iPhonie. Aby wyszukiwać adresy i obliczać długość trasy, przekazuje punkty początkowe i końcowe do usługi map Apple. |
| Gratis/Premium | „Przeglądanie i eksport zawsze“ ist unnatürlich. | **Bezpłatnie:** do 15 nowych przejazdów miesięcznie. Zapisane przejazdy możesz przeglądać i eksportować również bez wersji Premium. **Kilovia Premium:** automatyczne wykrywanie przejazdów i brak miesięcznego limitu. |
| Schlusssatz | „Jest zbudowana zgodnie z typowymi wymaganiami“ ist schwerfällig und ungeprüft. | Zapytaj doradcę podatkowego, czy taka ewidencja jest odpowiednia w Twojej sytuacji. |
| Stichwörter | Fehlen. | `samochód,kilometry,licznik,trasa,firma,raport,pdf,csv,pojazd` |

**Fachlicher Hinweis:** „Kilometrówka“ ist ein naheliegender umgangssprachlicher Suchbegriff, kann aber auch Kilometervergütung beziehungsweise deren Abrechnung bezeichnen. Ich würde ihn erst nach Prüfung der tatsächlichen Produktfunktion und der polnischen Suchintention aufnehmen.

---

## Gesamtnoten je Sprache

**[E] Bewertung des eingereichten Entwurfs, nicht der hier vorgeschlagenen Überarbeitung.** Bewertet werden sprachliche Natürlichkeit, fachliche Präzision, Verständlichkeit des Angebots, Store-Risiken und Vollständigkeit. Es handelt sich um redaktionelle Urteile, nicht um prognostizierte Conversion-Raten.

| Sprache | Note / 10 | Stärken | Wesentlicher Abzug |
|---|---:|---|---|
| **DE** | **7,5** | Klarer Produktbegriff, gute Funktionsabdeckung, vollständige Metadaten. | Premium zu spät, ungeprüfte Steuer- und Datenschutzaussagen, einzelne schlechte Formulierungen. |
| **EN** | **7,0** | Guter Name, gut verständlicher Aufbau. | Mehrere erkennbare Germanismen, unnatürlicher Telegrammstil und unpräzise Steuerpositionierung. |
| **FR** | **6,5** | Grundsätzlich verständlich, solide Fachbasis. | Zu wörtlich übersetzt, unspezifischer Name, fehlende Stichwörter. |
| **ES** | **6,0** | Passender Hauptbegriff im Namen. | Reisetagebuch-Terminologie in der Beschreibung, regionale Behördenbindung, fehlende Stichwörter. |
| **IT** | **6,5** | „Registro chilometrico“ in der Beschreibung ist richtig. | Inkonsistente Fachbegriffe, übersetzter Satzbau, fehlende Stichwörter. |
| **PT** | **5,5** | Grundsätzlich korrektes europäisches Portugiesisch. | Anredewechsel, ungeeignete Buchmetapher, zu wörtliche Übersetzung, fehlende Stichwörter. |
| **NL** | **7,0** | Sehr guter Produktname und klare Fachterminologie. | Einzelne Grammatikfehler, deutsche Satzmuster, steuerliche Erwartung, fehlende Stichwörter. |
| **PL** | **6,5** | Richtiger verkürzter Fachbegriff im Namen. | Einige unnatürliche Konstruktionen, steuerliche Erwartung, fehlende Stichwörter. |

**Gesamtnote: 6,6/10. Freigabe: Nein.**

Die wichtigste Verbesserung ist nicht die nächste Übersetzungsrunde, sondern die ehrliche Darstellung des Geschäftsmodells: **15 neue Fahrten monatlich kostenlos, automatische Fahrterkennung mit Premium, gespeicherte Fahrten auch ohne Premium ansehen und exportieren.** Wenn diese Leistungsaufteilung technisch stimmt, ist sie bereits ein gutes Verkaufsargument. Sie muss nicht hinter einer Sorglosigkeits- oder Steuerzusage versteckt werden.
