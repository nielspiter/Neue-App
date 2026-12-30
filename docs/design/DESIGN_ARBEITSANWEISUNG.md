# Arbeitsanweisung Design: gilt für jedes Softwareprojekt

Auftrag des Inhabers, 28.12.2026, dauerhaft. Gilt für jede neue und jede bestehende App, für Web-Projekte und sonstige Software, gleich ob Zugang 1, Zugang 2 oder ein anderer Chat arbeitet. Geht älteren Design-Regeln vor. Das jeweils neueste Wort des Inhabers geht dieser Datei vor.

**Vorrang und Maßstab (Inhaber, 30.12.2026, dauerhaft, auch für künftige Apps):** Messlatte sind preisgekrönte Apps in allen Gesichtspunkten. Vor dem Bau steht je App ein Sollplan, der auch mögliche Fehler und Probleme samt Vermeidung und Prüfung nennt. Prüfbare Regeln: `docs/design/MASSSTAB_PREISGEKROENTE_APPS.md`. Vorrang vollständig: `koordination/WUENSCHE_INHABER.md`, erster Abschnitt.

## 0. Was am meisten zählt: der Markt

Der Inhaber, 28.12.2026: Was bei den erfolgreichsten Apps nachweislich eine Rolle spielt, wiegt **höher** als seine eigenen, eher spontanen Beobachtungen in Abschnitt 1. „Am Ende entscheidet der Markt.“ Rangfolge bei Widerspruch:

1. Grenzen in Abschnitt 3 (Recht, Apple, Ehrlichkeit).
2. Erfolgsfaktoren der Marktführer mit Beleg: `koordination/design-elemente/ERFOLGSFAKTOREN.md`.
3. Maßstäbe und Eichung des Inhabers, Abschnitt 1.
4. Geschmack der Prüfer.

Ein Element zählt nur dann als Erfolgsfaktor, wenn es den Unterschied zu einem schwächeren Wettbewerber erklärt. Marketing, Zeitpunkt, Marke und Marktgröße werden getrennt ausgewiesen und nicht dem Design zugeschrieben. Bewertet wird die ganze App: Nutzenidee, Design, Umfang und Umsetzung der Funktionen, Bedienung, Zeit bis zum ersten Nutzen, Wiederkehr, Vertrauen und Bezahlseite.

**Funktion zuerst, Design ergänzend (Inhaber, 28.12.2026):** Die Funktion wird sofort und durchgehend an messbaren Kriterien verbessert, ohne Rückfragen. Das bestehende Design wird **nicht ersetzt**: Eine komplette Neuplanung kann mehr schaden als nutzen. Neue Gestaltungen entstehen parallel als zusätzliche Varianten zur Auswahl; über eine Umstellung wird später entschieden. Kleine, eindeutige Mängel (unlesbar, abgeschnitten, widersprüchlich, verwirrend) werden wie Fehler sofort behoben.

**Geben und Fordern:** Die App liefert früh viel, verlangt vom Nutzer aber auch etwas (Antworten, Fotos, Zeit), hält die Spannung und führt dann zur Bezahlseite. Dieser Bogen wird bei jeder App ausdrücklich geplant, ohne falsche Dringlichkeit und ohne erfundene Angaben.

**Schwächen der Marktführer werden unsere Vorteile (Inhaber, 28.12.2026, gilt für jedes Softwareprojekt):** Die Kernfunktion des Marktführers zu beherrschen ist nur die Grundlage. Je Projekt werden außerdem
1. die Nachteile des Marktführers über alle Kriterien klar und mit Beleg benannt (Ergebnis, schnell am Ziel, Verwirrung, Funktionen, Design, Wiederkommen, Bezahlseite, Vertrauen),
2. Vorteile **und** Nachteile von Marktführer, Platz 2 und Platz 3 nebeneinandergestellt, dazu ehrlich, wo wir stehen. Was sie besser machen, ist Anregung, keine Kopie; auch die Nachteile von Platz 2 und 3 werden möglichst zu eigenen Stärken; oft gibt es eine vierte, bessere Lösung,
3. daraus drei bis fünf eigene Vorteile festgelegt, jeder so genau, dass er baubar und messbar ist.

*Umsetzen:* jede reine Verbesserung für den Nutzer und jede einfache Zusatzfunktion mit klarem Mehrwert. *Weglassen und aufschreiben, warum:* was auch schaden kann (überfrachtet, verwirrt, bricht Konzept oder einheitlichen Stil), was kaum Mehrwert bringt oder extrem viel Aufwand kostet. Kein Wettlauf um die Zahl der Funktionen, keine Mischung von Stilen mehrerer Wettbewerber.
**Beschwerde ist nicht gleich Schwäche (Inhaber, 28.12.2026):** Jede Kritik an den Top 3 (Bewertungen, YouTube, soziale Medien) wird eingeordnet:
- *Echte Schwäche* (verwirrende Menüs, falsche Ergebnisse, Abstürze, schlechte Umsetzung): verbessern. Das bringt bessere Bewertungen und kostet keinen Umsatz.
- *Stört, bringt aber Geld* (frühe Bezahlseite, wenig gratis, Preis, Jahresabo, längerer persönlicher Einstieg): Bleiben die Nutzerzahlen trotz Kritik hoch, ist das wirtschaftlich ein Vorteil. Nicht als Mangel „beseitigen“, sondern in ehrlicher Form übernehmen oder testen. „Alles gratis“ ist kein Vorteil an sich.
- *Grenze* (täuschende Preise, versteckter Schließen-Knopf, erschwerte Kündigung, Abbuchung nach Kündigung): nie, auch wenn es Geld bringt. Apple entfernt solche Apps.
- *Unklar*: als Test aufschreiben.

Gratis bleiben immer: Sicherheits- und Gesundheitswarnungen, gesetzliche Fristen, die eigenen Daten ansehen und mitnehmen.

Ergebnis und Vorgehen: `koordination/design-elemente/VORTEILE.md`, Werkzeug: `koordination/werkzeuge/wettbewerb/`.

## 1. Was der Inhaber unter Top-Design versteht

- **Hochwertig.** Es sieht nach sorgfältiger Handarbeit aus, auf dem Niveau eines Designerpreises. Billig geht nicht.
- **Kein KI-Look („AI-Slop“).** Gemeint ist das, was eine KI gedankenlos als erste Fassung liefert und was Tausende so übernehmen. Der erste Entwurf einer KI ist deshalb nie der fertige. Abgewertet werden zum Beispiel: Farbverläufe auf Knöpfen und Symbolen, Funkelsterne, Leuchtkugeln, Symbol mit Überschrift und drei Häkchen, überall gleiche runde Karten, beliebige Standardsymbole.
- **Menschlich und originell.** Eine eigene Bildidee, die aus dem Thema der App kommt.
- **Tolles Benutzererlebnis und Spaß.** Sofort verständlich, angenehm zu bedienen, mit kleinen Momenten, die Freude machen.
- **Vielseitig.** Ein gutes Element trägt mehrere Aufgaben zugleich, etwa Bild, Messwert und Knopf.
- **Abwechslung.** Eine gute Idee darf sich innerhalb der App nicht totlaufen. Ein einziges Motiv (etwa eine Blume) für alles reicht nicht.
- **Echte Bilder**, wo das Thema sie hergibt.
- **Ein Guss.** Jede App hat einen stimmigen eigenen Stil, vom Einstieg bis zur Bezahlseite.
- **Ähnlichkeit ist erlaubt.** Ein Anklang an andere Apps oder an Cal AI in einer Nischen-App ist kein Mangel, wenn das Ergebnis hochwertig, menschlich und originell ist. Grenze: Apple darf die Veröffentlichung deshalb nicht ablehnen.

**Eichung an echten Beispielen (Urteil des Inhabers):**

| App | Urteil | Lehre |
|---|---|---|
| Quedo | wirkt billig und etwas nach KI | Weißer Grund, eine Farbe, dünne große Zahl und runder Knopf sind allein nicht hochwertig |
| Calendula | mittelmäßig bis gut, nicht genial (28.12., zweites Urteil, ersetzt „sehr gut“) | Kein KI-Look, weil eine eigene Idee dahintersteckt. Das allein ist noch keine Spitze. Nicht nur diese eine Blume: mehrere Formen und Einfälle |
| Estimaro | teilweise gut (Fotos der Fundstücke, Uhren) | Dieselbe Darstellung wiederholt sich zu oft |
| Pictolex | gut | Echte Fotos machen viel aus |

| Habgut-Entwürfe vom 28.12. (Tapetenmuster, bunter Comic-Stapel, Briefmarken) | „fürchterlich und billig“ | Laute Muster, dicke Comic-Striche, Plakatfarben, Bastel- und Retro-Kulissen und erzwungene Bildwelten sind falsch. Originell heißt nicht verkleidet. Die Prüfer hatten 7,5 bis 8,5 gegeben |

**Folge für jeden Entwurf:** Ausgangspunkt ist der echte Aufbau und die Ruhe der besten Apps am Markt: klare Ordnung, viel Sorgfalt bei Abständen und Schrift, echte Fotos, zurückhaltende Farben, präzise Bewegung. Eigenart entsteht aus Inhalt und Bedienung, nicht aus einer Kulisse. Kein Entwurf geht an den Inhaber, bevor er neben echten Bildschirmfotos der Vorbilder bestanden hat.

**Notenskala:** 9 bis 10 = genial, auf Augenhöhe mit den besten Apps der Welt. 7 bis 8 = gut. Calendula steht bei etwa 6,5 bis 7, Quedo bei höchstens 4,5. „Kein KI-Look“ ist die Mindestbedingung, nicht das Ziel.

KI-Prüfer geben zu gute Noten, für schlichte leere Seiten ebenso wie für eine einzelne nette Bildidee. Deshalb bekommt jeder Prüfer diese Eichung vorab, und eigene Bilder werden gemischt mit echten Bildern der Vorbilder bewertet, ohne Hinweis auf die Herkunft.

## 2. Ablauf für jedes Projekt

1. **Vorbilder festlegen und ihren Erfolg erklären.** Je Vorbild die Erfolgsfaktoren in und außerhalb der App, im Vergleich mit einem schwächeren Wettbewerber. Marktführer der Nische, dazu mindestens zwei Apps mit herausragendem Design, auch aus fremden Branchen.
2. **Vorbilder im Detail ansehen.** Echte Bildschirmfotos (App Store) für das Aussehen, Videos (YouTube) für Bewegung, Bedienung und Rückmeldung. Eigene Nachbauten zählen nicht als Beleg. Jede Beobachtung mit Quelle.
   Dazu Schwächen des Marktführers und Stärken von Platz 2 und 3 mit echten Nutzerbewertungen belegen (Abschnitt 0).
3. **Elemente einzeln bewerten**, 1 bis 10, sortiert nach Zweck: Schaltflächen, Zahlen, Diagramme, Listen, Eingabe, Fotos, Navigation, Einstieg, Bezahlseite, Zustände, Symbole, Schrift, Farben, Bewegung. Zu jedem Element: warum stark oder schwach.
4. **Mit der Sollbeschreibung abgleichen** (`koordination/design-elemente/SOLL_ELEMENTE.md`). Neue Erkenntnisse dort ergänzen.
5. **Varianten entwerfen.** Für jedes wichtige Element mehrere deutlich verschiedene Fassungen. Eine Fassung unter Anspruchsniveau kommt nicht in den Vorrat.
6. **Blind prüfen.** Claude und ChatGPT bewerten unabhängig, ohne die Note des anderen und ohne zu wissen, was alt oder neu ist. Gemini nur mit bestehender Freigabe.
7. **Einen Stil je App zusammenstellen** und bauen. Nicht die besten Einzelteile mischen, sondern die passenden.
8. **Soll und Ist je App abgleichen** nach `koordination/design-elemente/SOLL_KRITERIEN.md`: Funktion, Bedienung, klarer nächster Schritt, Spaß, Design, Bezahlseite. Größte Wirkung zuerst umsetzen.
9. **Weitere Runden, bis mindestens 9 von 10** erreicht sind, am echten Bildschirmfoto des neuesten Baus gemessen. Gegen die Vorbilder vergleichen, nicht nur gegen die eigene alte Fassung.
10. **Fertige Projekte beobachten.** Bei jeder größeren Änderung und mindestens einmal im Vierteljahr: Vorbilder neu ansehen, eigene App neu bewerten. Fällt sie zurück, geht sie wieder in Schritt 5.

„Fertig“ heißt: Funktion geprüft **und** Design bei mindestens 9 von 10. Das Urteil des Inhabers zählt mehr als jede Prüfernote. Weicht er ab, wird die Eichung oben ergänzt.

## 3. Grenzen

- Muster lernen, nichts kopieren: keine fremden Bilder, Logos, Texte, Namen oder unverwechselbaren Figuren.
- Fremde Bildschirmfotos nie offen in dieses öffentliche Repo, höchstens verschlüsselt für einen Prüflauf.
- Keine erfundenen Bewertungen, Nutzerzahlen, Preise oder Siegel. Schönheit darf eine Angabe nie undeutlicher machen.
- Geld, Verträge, Recht, Geheimnisse, Einreichen bei Apple und Daten, die das Handy verlassen: nur mit Ja des Inhabers.
- Sparsam arbeiten: Modell nach Schwierigkeit wählen, keine Prüfung doppelt.

## 4. Wo was steht (alles auf `claude/project-thread-cznay1`)

| Datei | Inhalt |
|---|---|
| `koordination/design-elemente/ERFOLGSFAKTOREN.md` | Warum Marktführer erfolgreich sind |
| `koordination/design-elemente/SOLL_KRITERIEN.md` | Zwölf Kriterien mit Prüffragen; danach wird jede App gemessen |
| `koordination/design-elemente/REIHENFOLGE.md` | Reihenfolge der Überarbeitung |
| `koordination/design-elemente/AUFTRAG_INHABER.md` | Stufenplan der laufenden Verbesserung |
| `koordination/design-elemente/ELEMENTE_EIGENE.md` | Liste 1: Elemente der eigenen Apps |
| `koordination/design-elemente/ELEMENTE_VORBILDER.md` | Liste 2: Elemente der Branchenführer |
| `koordination/design-elemente/SOLL_ELEMENTE.md` | Sollbeschreibung je Zweck |
| `koordination/design-elemente/REFERENZEN.md` | Vorbild je App |

Noch offen: Videos des Inhabers zu gutem Design und KI-Look. Sobald sie da sind, auswerten und die Abschnitte 1 und 4 ergänzen.
