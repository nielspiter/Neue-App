# Gegenlesen: frage-design-wortlaut-4

Stand: 2026-12-23 15:14 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wortlaut-4-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wortlaut-4/Abschrift.jpg docs/qualitaet/gegenlesen/eingabe/design-wortlaut-4/Aufnahme.jpg docs/qualitaet/gegenlesen/eingabe/design-wortlaut-4/Bezahl.jpg docs/qualitaet/gegenlesen/eingabe/design-wortlaut-4/Ich.jpg docs/qualitaet/gegenlesen/eingabe/design-wortlaut-4/Logo-dunkel.png docs/qualitaet/gegenlesen/eingabe/design-wortlaut-4/Logo-hell.png docs/qualitaet/gegenlesen/eingabe/design-wortlaut-4/Ordner.jpg docs/qualitaet/gegenlesen/eingabe/design-wortlaut-4/Start.jpg docs/qualitaet/gegenlesen/eingabe/design-wortlaut-4/Suche.jpg · geschätzte Kosten: 0.30 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Blindtest nach Projektstandard

**Bewertungsgrundlage:** die sieben vorliegenden Bildschirmfotos und beide Logofassungen. Kein bedienbarer Prototyp, kein tatsächlicher Nutzertest. Ein vollständig unbeeinflusster Blindtest ist wegen der mitgelieferten Beschreibung nicht möglich.

**Kennzeichnung:** **[S]** sicher am Bild erkennbar oder rechnerisch überprüfbar · **[G]** aus dem Gedächtnis, insbesondere Apple-Vorgaben und Wettbewerbsvergleich · **[E]** Experteneinschätzung, keine empirische Messung.

| Prüffrage | Urteil | Begründung |
|---|---|---|
| **a) Leicht, modern, hochwertig wie eine Spitzen-App?** | **Nein, noch nicht.** | Leicht und modern: eindeutig ja. Hochwertig: überwiegend. Für Spitzenniveau fehlen typografische Souveränität, größere Bedienelemente und konsequentere Hierarchien. Besonders Abschrift, Suche und Ich wirken noch wie sehr gute Entwürfe statt wie ausgereifte Produkte. [E] |
| **b) Menschliches Design-Studio statt KI-Standard?** | **Ja.** | Die wiederkehrende Zeitspalte, die vertikale Tintenlinie, die Sprecherspuren und der eigenständige Aufnahmezustand bilden eine erkennbare Gestaltungsidee. Keine austauschbaren Farbverläufe, Kartenstapel oder dekorativen Illustrationen. Lediglich die Bezahlseite fällt etwas ins übliche Vorlagenmuster zurück. [E] |
| **c) Otter-nah?** | **Ja.** | Gesprächsliste, sprecherbezogene Abschrift, synchronisierter Abspielbereich, Markierungen und Fundstellen entsprechen der Produktlogik eines ernsthaften Transkriptionswerkzeugs. Optisch eigenständig genug: ruhiger, redaktioneller und weniger nach Geschäftsanwendung. Vergleich aus der Erinnerung, nicht mit einer aktuell geöffneten Otter-Version. [G/E] |

### Einzelbewertung

| Bildschirm | Gestaltung [E] | Eindruck |
|---|---:|---|
| Start v3 | 8,4/10 | Eigenständig, sofort verständlich |
| Aufnahme v4 | 8,8/10 | Stärkster Bildschirm, nahezu fertig |
| Abschrift v2 | 7,3/10 | Gute Grundidee, zu kleinteilig |
| Ordner v4 | 8,0/10 | Sauberes, etwas konventionelles iOS-Handwerk |
| Suche v2 | 7,4/10 | Funktional stark, visuell zu gedrängt |
| Bezahl v5 | 7,7/10 | Vertrauenswürdig, aber noch keine überzeugende Kaufargumentation |
| Ich v2 | 7,5/10 | Starke Datenschutzidee, schwache Einstellungshierarchie |
| **Gesamt** | **8,0/10** | **Eigenständiges Produktdesign mit professioneller Grundlage** |

Die Bewertungen sind subjektive Qualitätsurteile, keine Messwerte.

**Das Hauptproblem von Hellzeile v10 ist nicht mehr die Gestaltungsidee, sondern der Maßstab.** Die App behandelt zu viele wesentliche Informationen wie Kleingedrucktes. Auf den Bildern ist reichlich Weißraum vorhanden, während gleichzeitig an Schriftgröße und Bedienkomfort gespart wird.

Für eine App, die auch ältere Menschen nach einem Arztgespräch verwenden sollen, ist das die falsche Priorität.

---

## 2. Akzent „Kopiertinte“ #8C1C9A

**Ja, übernehmen. Keine weitere Farbsuche.**

| Kriterium | Bewertung |
|---|---|
| Vertrauen | Dunkel genug, um seriös zu wirken. Weniger institutionell als Versicherungsblau. [E] |
| Ältere Zielgruppe | Sehr guter rechnerischer Kontrast. Die tatsächliche Schwäche liegt in den kleinen grauen Schriften, nicht im Violett. [S/E] |
| Arzttermine | Geeignet, weil weder Alarmrot noch klinisches Krankenhausblau. [E] |
| Eigenständigkeit | Hoch. Gute Verbindung zwischen Tinte, Sprache und geschriebenem Wort. [E] |
| Wiedererkennbarkeit | Bereits auf mehreren Bildschirmen deutlich vorhanden. [S/E] |
| Langfristige Wirkung | Weniger modisch als pastelliges Lavendel oder ein leuchtender Violettverlauf. [E] |

### Kontrastprüfung

Berechnet nach der WCAG-Formel für relative Leuchtdichte, aus den angegebenen Hexwerten.

| Kombination | Kontrast [S] | Bewertung |
|---|---:|---|
| `#8C1C9A` auf `#FAFAFB` | ca. **7,3:1** | Sehr gut |
| Weiß auf `#8C1C9A` | ca. **7,6:1** | Sehr gut |

Damit übertrifft die Farbkombination auch den WCAG-AAA-Kontrastwert für normalen Text von 7:1. [G] Das ist keine Aussage über die Barrierefreiheit des gesamten Bildschirms.

### Verbindliche Farbdisziplin

| Element | Empfehlung |
|---|---|
| Hintergrund | `#FAFAFB` beibehalten |
| Hauptaktion | `#8C1C9A` |
| Aktive Aufnahme | `#8C1C9A` |
| Zeitlinie und Sprecherspur | `#8C1C9A` |
| Aktiver Navigationsbereich | Dunkle Schrift oder Kopiertinte, konsequent einheitlich |
| Sekundärtext | Als Zielwert `#565C68` auf dem hellen Hintergrund |
| Suchtreffer | Sehr helle Tintenfläche, dunkle Schrift |
| Löschen | Separates Rot |
| Erfolgszustände | Nicht automatisch eine weitere Akzentfarbe einführen |

**Widerspruch zum derzeitigen Entwurf:** Die Zeitspalte ist nicht durchgehend in Kopiertinte gestaltet. Die Zeiten selbst sind überwiegend dunkel, lediglich die vertikale Linie ist violett. [S]

Das ist sogar besser. **Zeiten dunkel lassen.** Eine vollständig violette Zeitspalte würde mit den eigentlichen Aktionen konkurrieren.

Was ich ausdrücklich nicht empfehlen würde: den Farbton aufgrund vermuteter Vorlieben älterer Menschen in Richtung Blau zu verschieben. Dafür gibt es hier keine belastbare Grundlage. Vertrauen entsteht in diesem Produkt vor allem durch verständliche Zustände, zuverlässige Speicherung und glaubwürdige Datenschutzversprechen. [E]

---

## 3. Logo C2

**Ja, übernehmen. Beide Fassungen.**

| Kriterium | Urteil [E] |
|---|---|
| Eigenständige Silhouette | Sehr gut |
| Verbindung zur Kopiertinte | Sehr gut |
| Übergang von Sprache zu Schrift | Gut |
| Verständlichkeit ohne Erklärung | Befriedigend bis gut |
| Wiedererkennbarkeit bei kleiner Darstellung | Voraussichtlich gut, praktisch prüfen |
| Dunkelfassung | Gelungen, deutlich genug vom Hintergrund getrennt |
| App-Store-Tauglichkeit | Gestalterisch ja |

Die Entscheidung für **einen Wellenzug, der in eine Schriftzeile übergeht**, war richtig. Mehr Wellen hätten ein gewöhnliches Audio-App-Symbol ergeben.

### Letzte Korrektur

Der einzige ernsthafte Einwand: **Tropfen plus Kurve kann als Blutstropfen mit medizinischer Messkurve gelesen werden.** Gerade im Zusammenhang mit den gezeigten Arztgesprächen ist diese Assoziation naheliegend. [E]

| Änderung | Umsetzung |
|---|---|
| Wellenzug etwas schriftartiger machen | Den Übergang zur waagerechten Linie fließender und weniger technisch ausführen. |
| Weißen Innenzug optisch ausbalancieren | Probeweise die gesamte weiße Form um 2–3 % der Iconhöhe nach oben verschieben. [E] |
| Kleine Darstellungen prüfen | Auf tatsächlichen iPhone-Symbolgrößen sowie verkleinert bei 20, 29 und 40 pt gegenprüfen. |
| Dunkelfassung | Helleres Violett beibehalten. |
| Außenform | Unverändert lassen. |

**Keine weiteren Elemente.** Kein Mikrofon, keine zusätzliche Textzeile, kein Buchstabe W, kein Verlauf, kein Schatten.

Die Verschiebung ist eine optische Testkorrektur, keine zwingende geometrische Verbesserung. Wenn das Original in kleiner Darstellung ausgewogener wirkt, bleibt das Original.

**Logo-Freigabe: Ja. 8,6/10. [E]**

---

## 4. Die fünf wichtigsten Mängel je Bildschirm

Nach Gewicht innerhalb des jeweiligen Bildschirms geordnet.

**Priorität:** P0 = vor Veröffentlichung klären · P1 = vor Veröffentlichung verbessern · P2 = Feinschliff.

Die konkreten Größenangaben sind Gestaltungsempfehlungen [E], keine behaupteten Apple-Pflichtwerte. Als Orientierung dienen die aus Apples Gestaltungsempfehlungen erinnerten 44 × 44 pt Mindestbedienfläche und Dynamic Type. [G] Tatsächliche Bedienflächen lassen sich aus den Bildschirmfotos nicht zuverlässig bestimmen.

### 4.1 Start v3 – Gespräche

| Rang | Prio | Mangel | Konkrete SwiftUI-Korrektur |
|---:|:---:|---|---|
| 1 | P1 | **Zwei konkurrierende Aufnahmeaktionen.** Große Startkarte und dauerhaft hervorgehobener Aufnahmebutton unten. | Startkarte als einen vollständigen `Button` bauen. Unteren Aufnahmebutton auf diesem Bildschirm optisch zurücknehmen; zentrale Position beibehalten. |
| 2 | P1 | Gesprächstitel und Metadaten wirken für die Hauptinhalte zu klein. | Titel `17 pt semibold`, Metadaten `15 pt`, Zeitangaben `15 pt`. Zeilen großzügiger machen. |
| 3 | P1 | Die farbigen Sprecherspuren sind ohne Erklärung schwer verständlich. Sie könnten Fortschritt oder Lautstärke darstellen. | Zeitanteile wirklich proportional darstellen. Beim ersten Auftreten kurze Erklärung „Sprechanteile“; aussagekräftiges `accessibilityLabel`. |
| 4 | P1 | „38“ oben rechts hängt bedeutungslos im Raum. „Alle ansehen“ steht weit entfernt davon. | „38 Gespräche“ als gemeinsame Verwaltungsinformation darstellen. „Alle ansehen“ in die Zeile „Zuletzt“ verschieben. |
| 5 | P2 | „Nur auf diesem iPhone“ wirkt wie eine Fußnote der letzten Gesprächszeile. | Datenschutzinformation in die Startkarte integrieren, etwa „Deutsch · Verarbeitung auf diesem iPhone“. Doppelung vermeiden. |

**Besonders wichtig:** Die Startkarte ist grundsätzlich gut. Sie sollte nicht durch einen gewöhnlichen runden Mikrofonbutton ersetzt werden. Gerade die ausgeschriebene Aktion macht die App zugänglich.

---

### 4.2 Aufnahme v4

| Rang | Prio | Mangel | Konkrete SwiftUI-Korrektur |
|---:|:---:|---|---|
| 1 | P0 | **„Alle Beteiligten einverstanden?“ erscheint während der laufenden Aufnahme.** Als erste Erinnerung wäre das zu spät. | Erinnerung vor Beginn auslösen, sofern aktiviert. Im laufenden Zustand durch den tatsächlichen Speicher- oder Aufnahmestatus ersetzen. |
| 2 | P0 | „Stopp“ dominiert stark, aber das Ergebnis der Aktion bleibt unklar. | „Aufnahme beenden“ oder „Stoppen & sichern“. Aufnahme unmittelbar und zuverlässig sichern. Kein routinemäßiger Bestätigungsdialog. |
| 3 | P1 | Die große Uhr beansprucht viel Fläche, während wesentliche Zusatzinformationen klein bleiben. | Uhr auf etwa 72–80 pt begrenzen, `.monospacedDigit()` verwenden. Platz für eine weitere Textzeile oder größere Sprecherinformationen gewinnen. |
| 4 | P1 | „Wer spricht – bis jetzt“ samt Farben setzt eine zuverlässige Live-Sprecherzuordnung voraus. Die dunkle Spur und der graue Legendeneintrag stimmen optisch nicht ausreichend überein. | Einheitliche Farbwerte, unbekannte Sprecher separat behandeln. Bei noch unsicherer Zuordnung neutrale Bezeichnungen statt scheinbar sicherer Namen. |
| 5 | P1 | „Markieren“ vermittelt keinen sichtbaren Erfolg oder bisherigen Markierungsstand. | Nach Betätigung kurze Rückmeldung „Markierung gesetzt · 07:42“, dezente Haptik und optional Zähler „Markieren · 3“. |

**Beibehalten:** freie Fläche, große Zeit, zweistufige Bedienung, sichtbare Live-Abschrift, weißes Quadrat auf violettem Stoppbutton.

Kein roter pulsierender Aufnahmekreis nötig. Der Zustand ist bereits deutlich.

---

### 4.3 Abschrift v2

| Rang | Prio | Mangel | Konkrete SwiftUI-Korrektur |
|---:|:---:|---|---|
| 1 | P1 | **Der wichtigste Inhalt der gesamten App ist zu klein gesetzt.** Gleichzeitig bleibt unten viel Platz. | Abschrift standardmäßig `17–18 pt`, Sprecher `15 pt`, Zeilenabstand etwa 4–6 pt. Gantari mit `relativeTo: .body` skalieren. |
| 2 | P1 | Abspielsteuerung wirkt zu klein. Die beiden Kreis-Pfeile erklären die Sprungweite nicht. | `gobackward.15`, `goforward.15`, größerer Wiedergabeknopf, mindestens 44 pt Bedienfläche. |
| 3 | P1 | Die aktuell abgespielte Passage bei 07:36 ist nicht deutlich genug vom übrigen Text unterschieden. | Aktuellen Absatz mit sehr heller Tintenfläche und kräftigerer Zeitmarke kennzeichnen. Suchtreffer und Wiedergabezustand visuell unterscheiden. |
| 4 | P1 | „Wer?“ und „2 Sprecher + 1 unbekannt“ wirken unfertig. Die Möglichkeit zur Korrektur ist nicht erkennbar. | „Unbekannt“ bzw. „Person 3“ verwenden. Antippbare Sprecherbezeichnung mit `confirmationDialog` oder Sheet zur Zuordnung. |
| 5 | P1 | Drei kleine Register, Zeitachse, Markierungsstriche und Fähnchen konkurrieren um Aufmerksamkeit. | Register auf mindestens 15 pt vergrößern. „Markiert (3)“. Zeitachsenmarkierungen vereinfachen, bei großen Schriftgrößen horizontal scrollbar machen. |

**Hier liegt der größte gestalterische Nachholbedarf.** Eine Transkriptions-App darf ihre Abschrift nicht wie eine Metadatenansicht behandeln.

Ich würde außerdem die Grundentscheidung **gegen Chatblasen** ausdrücklich verteidigen. Die Zeitspalte mit durchgehender Linie ist die bessere und eigenständigere Lösung.

---

### 4.4 Ordner v4

| Rang | Prio | Mangel | Konkrete SwiftUI-Korrektur |
|---:|:---:|---|---|
| 1 | P1 | **„Neuer Ordner“ sieht deaktiviert aus.** Grau, klein, ohne klare Aktionshierarchie. | `Label("Neuer Ordner", systemImage: "plus")` in Kopiertinte, mindestens 44 pt Zeilenhöhe. |
| 2 | P1 | Ordnernamen und Zusatzinformationen sind unnötig klein. | Namen `17 pt semibold`, Zusatzinformationen `15 pt`. Zeilenhöhe etwa 64–68 pt, dynamisch wachsend. |
| 3 | P1 | Die einzelnen Symbolkästchen wirken wie separate kleine Buttons, obwohl die ganze Zeile eine Aktion sein sollte. | Gesamte Zeile als `NavigationLink`, `contentShape(Rectangle())`. Symbolrahmen entfernen oder deutlich zurücknehmen. |
| 4 | P2 | Zeitpunkt und Zweck der Ordnerreihenfolge bleiben unklar. | Manuelle Reihenfolge über `EditButton` und `.onMove` ermöglichen. Bei automatischer Sortierung ein entsprechendes Menü anbieten. |
| 5 | P2 | „Bearbeiten“ erklärt nicht, welche Ordnerfunktionen verfügbar sind. | Zusätzlich `swipeActions` und `contextMenu` für Umbenennen, Verschieben und Löschen. Beim Löschen die Auswirkung auf enthaltene Gespräche eindeutig erklären. |

**Nicht künstlich aufwerten.** Keine bunten Ordnerkarten und keine zusätzlichen Statistiken. Dies ist ein Verwaltungsbildschirm; er darf schlicht bleiben.

---

### 4.5 Suche v2

| Rang | Prio | Mangel | Konkrete SwiftUI-Korrektur |
|---:|:---:|---|---|
| 1 | P1 | **„5 Stellen in 3 Gesprächen“, sichtbar sind nur vier Fundstellen.** Auch der verbleibende Platz liefert keinen Hinweis auf eine fünfte. [S] | Trefferzahl und dargestellte Liste aus derselben Datenquelle erzeugen. Bei eingeklappten Ergebnissen „1 weitere Stelle“ anbieten. |
| 2 | P1 | Das winzige, wiederholte „Zur Stelle ›“ ist unnötig und erschwert die Bedienung. | Gesamte Fundstelle als `Button` gestalten. Sprung zur jeweiligen Zeitmarke; rechts allenfalls ein dezenter Chevron. |
| 3 | P1 | Unterschiedliche Gespräche sind nicht ausreichend getrennt. Die durchgehende Linie suggeriert eine einzige Aufnahme. | Pro Gespräch eigene `Section`, 20–24 pt Gruppenabstand, Tintenlinie je Gespräch neu beginnen. |
| 4 | P1 | Die Filter „Alle“, „Gesundheit“, „Wohnung“, „Zeitraum“ vermischen Ordner und Zeitlogik. Weitere vorhandene Ordner sind nicht ersichtlich. | Separate Filter „Alle Ordner ▾“ und „Zeitraum ▾“; aktive Filter eindeutig anzeigen und einzeln zurücksetzbar machen. |
| 5 | P1 | Fundstellentexte und insbesondere Sprecher sowie Datum sind zu klein. | Auszüge `17 pt`, Zeit und Sprecher `15 pt`, Datum mindestens als gut lesbarer Sekundärtext. Suchbegriff zusätzlich durch Schriftgewicht hervorheben. |

Ein weiterer sichtbarer Konsistenzfehler: Auf Start heißt ein Gespräch „Übergabe Lindenstraße 12“, in der Suche „Wohnungsübergabe Lindenstr. 12“. [S] Falls dasselbe Gespräch gemeint ist, muss der Titel identisch sein.

**Die Suche könnte nach diesen Änderungen ein Verkaufsargument werden.** Eine konkrete Stelle aus einem Monate zurückliegenden Arztgespräch wiederzufinden ist wertvoller als eine weitere allgemeine Zusammenfassungsfunktion. [E]

---

### 4.6 Bezahl v5 – Wortlaut Plus

| Rang | Prio | Mangel | Konkrete SwiftUI-Korrektur |
|---:|:---:|---|---|
| 1 | P0 | **Keine sichtbaren Zugänge zu Kaufwiederherstellung, Nutzungsbedingungen und Datenschutz.** Für eine Abo-App ein unnötiges Prüfungsrisiko. [G] | Unterhalb der Alternativaktion gut erreichbar „Käufe wiederherstellen · Datenschutz · Nutzungsbedingungen“. StoreKit-2-Wiederherstellung und funktionierende Links. |
| 2 | P0 | „7 Tage testen“ und „Erinnerung an Tag 5“ werden uneingeschränkt versprochen. Weder Testberechtigung noch Benachrichtigungsfreigabe sind aus dem Entwurf ersichtlich. | Testangebot abhängig von Produkt und individueller Berechtigung anzeigen. Erinnerung nur versprechen, wenn sie tatsächlich eingerichtet werden kann. Sonst „Erinnerung einrichten“. |
| 3 | P0 | „Bleibt alles auf Ihrem iPhone“ und „nichts wird hochgeladen“ sind absolute technische Versprechen, aber kein spezifischer Plus-Vorteil. | Datenschutz als separate Vertrauenszeile außerhalb der Plus-Leistungsliste. Aussage auf nachprüfbare Verarbeitung beschränken, etwa „Ton und Abschrift werden auf dem iPhone verarbeitet“. |
| 4 | P1 | Die Jahresauswahl zeigt den Preis, aber nicht den entscheidenden wirtschaftlichen Vorteil. Die Karte wirkt eher umrandet als ausgewählt. | Ausgewählte Karte mit Kopiertinte, Häkchen und dezenter Fläche. „44 % günstiger als monatlich“ ergänzen, sofern die tatsächlichen Store-Preise dies ergeben. |
| 5 | P1 | Die Leistungsliste beschreibt Funktionen statt des Nutzens. „Gratis: 3 pro Woche“ kann wie ein weiterer Plus-Vorteil gelesen werden. | Klare Gegenüberstellung von Gratis und Plus. Nutzenorientierte Überschrift und konkretere Texte. |

### Preisprüfung

| Tarif | Rechnung | Ergebnis |
|---|---|---:|
| Monat | 5,99 € × 12 | 71,88 € |
| Jahr | Einmal jährlich | 39,99 € |
| Monatlicher Gegenwert des Jahresabos | 39,99 € ÷ 12 | 3,33 € |
| Jährliche Ersparnis | 71,88 € − 39,99 € | 31,89 € |
| Relative Ersparnis | 31,89 € ÷ 71,88 € | 44,37 % |

Alle Ergebnisse sind rechnerisch sicher. [S]

**39,99 € jährlich und 5,99 € monatlich würde ich für den Start beibehalten.** [E] Ob das die umsatzoptimalen Preise sind, lässt sich ohne echte Kauf- und Verlängerungsdaten nicht seriös beurteilen.

Die Preisabstufung ist nachvollziehbar. Der tatsächliche jährliche Gesamtpreis steht bereits ausreichend prominent da. Das sollte so bleiben.

### Empfohlener Wortlaut

| Position | Text |
|---|---|
| Überschrift | **Wortlaut Plus** |
| Nutzenzeile | Kein Gespräch mehr nachzählen. |
| Vorteil 1 | **Unbegrenzt aufnehmen** |
| Erklärung | Statt 3 Gesprächen pro Woche |
| Vorteil 2 | **Gespräche mitnehmen** |
| Erklärung | Als PDF, Text oder Untertitel mit Zeitmarken |
| Vorteil 3 | **Wichtiges schneller wiederfinden** |
| Erklärung | Wichtige Sätze und Zusammenfassungen |
| Vertrauenszeile | Verarbeitung auf Ihrem iPhone – auch mit Plus |
| Jahresauswahl | 39,99 € pro Jahr · 44 % günstiger |
| Hauptaktion bei Testberechtigung | **7 Tage kostenlos testen** |
| Alternative | Gratis weiter nutzen |

„Unbegrenzt“ nur verwenden, wenn keine wesentlichen, verschwiegenen Nutzungslimits bestehen.

**Wichtiger Einwand zum Geschäftsmodell:** Drei kostenlose Gespräche pro Woche können für gelegentliche Arzttermine bereits dauerhaft ausreichen. [E] Die Bezahlseite wird deshalb nicht allein durch eine schönere Jahreskarte erfolgreich. Export, Wiederfinden und Zusammenfassungen müssen einen eigenständigen, glaubwürdigen Mehrwert liefern.

**Regelhinweis [G]:** Die Hinweise zu StoreKit, Wiederherstellung und Abo-Transparenz beruhen auf meiner Erinnerung an Apples App Review Guidelines und StoreKit-Dokumentation, nicht auf einer aktuellen Live-Prüfung. Das Fehlen im Screenshot beweist auch nicht, dass entsprechende Funktionen in der App insgesamt fehlen.

---

### 4.7 Ich v2

| Rang | Prio | Mangel | Konkrete SwiftUI-Korrektur |
|---:|:---:|---|---|
| 1 | P0 | **„Nirgendwohin.“ und „Übertragen 0 Byte“ behaupten mehr, als die Oberfläche belegen kann.** Backups, Exporte, Diagnosedaten und Systemdienste müssen sauber abgegrenzt sein. | Statt pauschaler Aussage klar benennen, welche Daten lokal verarbeitet werden. Byte-Zähler nur anzeigen, wenn technisch belastbar und eindeutig definiert. |
| 2 | P0 | „Alle Gespräche löschen“ befindet sich unmittelbar zwischen gewöhnlichen Einstellungen. Bei potenziell sensiblen Gesundheitsaufnahmen ist das zu riskant. | Eigener Abschnitt mit Abstand. `Button(role: .destructive)` und Bestätigungsdialog mit Anzahl und tatsächlicher Löschwirkung. |
| 3 | P1 | Der Einwilligungshinweis ist abschaltbar, erklärt aber weder Zeitpunkt noch Konsequenz ausreichend. | Eigener `Toggle("Vor der Aufnahme an Einwilligung erinnern")` mit erklärender Fußzeile. Standardmäßig aktiv. |
| 4 | P1 | Rechtsbündige linke Beschriftungen und linksbündige Inhalte ergeben ein unruhiges Formulargitter. | Native `Form`-/`List`-Struktur: Bezeichnung links, Wert rechts. Mehrzeilige Einstellungen ohne starre Spaltenbreite. |
| 5 | P1 | „Abo Gratis · 2 von 3 diese Woche“ ist eine wichtige Information, wird aber wie eine nebensächliche Einstellung behandelt. Außerdem bleibt unklar, ob zwei genutzt oder verfügbar sind. | Eigener Abschnitt „Ihr Tarif“ mit „2 von 3 Gesprächen genutzt“, Rücksetzzeitpunkt und dezentem Zugang zu Plus beziehungsweise Abo-Verwaltung. |

### Datenschutzkarte: unbedingt behalten, aber ehrlicher formulieren

Das ist eine der besten Produktideen des gesamten Entwurfs. Die derzeitige absolute Formulierung macht sie jedoch unnötig angreifbar.

| Bisher | Empfehlung |
|---|---|
| Wohin gehen Ihre Gespräche? | Wo werden Ihre Gespräche verarbeitet? |
| Nirgendwohin. | **Auf diesem iPhone.** |
| Ton – auf diesem iPhone | Aufnahme – lokal gespeichert |
| Abschrift – auf diesem iPhone | Spracherkennung – auf dem Gerät |
| Übertragen – 0 Byte | Keine Übertragung an unsere Server |

Die letzte Aussage selbstverständlich nur verwenden, wenn sie technisch nachweislich zutrifft.

---

### Gesamtpriorität für die Endfassung

Aus den 35 Einzelpunkten ergeben sich fünf übergreifende Änderungen mit dem größten Nutzen.

| Rang | Änderung | Wirkung |
|---:|---|---|
| **1** | Schriftgrößen, Dynamic Type und Bedienflächen systematisch überarbeiten | Lesbarkeit, ältere Zielgruppe, Qualitätsanmutung |
| **2** | Datenschutzversprechen technisch absichern und präzisieren | Vertrauen, Glaubwürdigkeit, Prüfungsrisiko |
| **3** | Abschrift und Suche großzügiger und eindeutiger gestalten | Produktkern, täglicher Nutzen |
| **4** | Bezahlseite einschließlich Testberechtigung und Wiederherstellung vervollständigen | Kaufvertrauen, Conversion, App-Store-Prüfung |
| **5** | Aufnahmebeginn, Einwilligung und sichere Speicherung eindeutig machen | Sicherheit im wichtigsten Nutzungsmoment |

### Endentscheidung

| Bestandteil | Freigabe |
|---|---|
| Hellzeile als Designrichtung | **Ja** |
| Hintergrund #FAFAFB | **Ja** |
| Gantari | **Ja, mit größerem Schriftmaß und Dynamic Type** |
| Kopiertinte #8C1C9A | **Ja** |
| Haarlinien statt Schatten | **Ja** |
| Zeitspalte und Sprecherspur | **Ja** |
| Logo C2 | **Ja** |
| Preise 39,99 € / 5,99 € | **Ja, als Startpreise** |
| Aktuelle sieben Bildschirme unverändert implementieren | **Nein** |
| Noch eine grundlegende Designrunde | **Nein** |

**Mein Schlussurteil:** Hellzeile v10 hat eine eigene Identität gefunden. Das ist die schwierigste gestalterische Aufgabe, und sie ist gelöst. Jetzt keine neue Farbe, keine neue Schrift, keine neue Logoidee und keine neue Designsprache mehr suchen.

Die nächste Fassung sollte **v10.1 – Lesbarkeit, Vertrauen und Bedienung** heißen. Danach in SwiftUI umsetzen und auf echten Geräten mit großen Systemschriftgrößen prüfen. Die verbleibende Strecke zum Spitzenprodukt besteht überwiegend aus Produkt- und Detailarbeit, nicht aus Art Direction.
