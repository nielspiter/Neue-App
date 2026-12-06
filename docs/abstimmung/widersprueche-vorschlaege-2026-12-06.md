# Textvorschläge zu den Widerspruchs-Funden (Paket DA-0005)

- Datum: 6.12.2026 · Verfasser: Zugang 2 (Opus 5.5) · Grundlage: `docs/abstimmung/widersprueche-2026-12-05.md`, Funde 1 bis 13 (Abschnitt A „Sofort wichtig für den Alltag“).
- Zweig aller genannten Dateien: `claude/project-thread-cznay1`. Zeilennummern = Stand `e8133f4c` (6.12.). In `koordination/STATUS.md` und `docs/abstimmung/auftraege.md` haben sich seit dem Fund-Bericht Zeilen verschoben; hier stehen die heutigen Nummern.
- Jeder Block „Alt“ ist wörtlich aus der Datei kopiert (ganze Zeilen, per `grep -F` geprüft). „Neu“ ist der Ersatz für genau diese Zeilen; „Einfügen nach Z. n“ heißt: Alt bleibt, Neu kommt darunter.
- An den Regelwerken selbst ist nichts geändert (einziger Schreiber: Zugang 1).
- Wo ein Fund eine Entscheidung braucht, steht „Entscheidung nötig“ mit zwei Varianten. Die Texte der Varianten sind erst nach der Entscheidung einzusetzen.

## Übersicht

| Fund | Thema | Ergebnis |
|---|---|---|
| 1 | Leitbild im Handbuch | Text fertig; Teilfrage „Zweitbild“: Entscheidung nötig |
| 2 | Modell-Regel, zwei Tabellen | Entscheidung nötig (Niels) |
| 3 | Paketprüfung gegen Punktzahl und Freigabe | Text fertig |
| 4 | Takt und leere Liste | Text fertig |
| 5 | Vorrat offener Pakete | Zahl: Entscheidung nötig (Niels); Teil `VORSCHLAG-`: Text fertig |
| 6 | Kontingent: Bremse und Ablesen | Text fertig |
| 7 | Ein Zugang je App | Text fertig; Zuteilung Zutatenklar und Habgut: Entscheidung nötig |
| 8 | Zweige für GainPlate und Puls | Text fertig |
| 9 | Aufträge gegen Paketdateien | Text fertig |
| 10 | Pull Request oder direkt hochladen | Text fertig |
| 11 | Einstieg zeigt auf `koordination/` | Text fertig |
| 12 | Dauerbetrieb gegen Karten und Anleitungen | Text fertig |
| 13 | Rangfolge kennt SOLL.md nicht | Entscheidung nötig (Niels) |

13 Vorschläge; 8 ganz ohne Entscheidung einsetzbar (3, 4, 6, 8, 9, 10, 11, 12), 5 brauchen eine Entscheidung: 2 und 13 ganz, 1, 5 und 7 nur in einer Teilfrage (Zweitbild, Zahl des Vorrats, Zuteilung Zutatenklar und Habgut). Die übrigen Teile von 1, 5 und 7 sind sofort einsetzbar.

Reihenfolge-Empfehlung: Fund 13 zuerst entscheiden. Wählt Niels dort Variante A, sind die Funde 2 und 5 mit entschieden (jeweils Variante A).

---

## Fund 1: Leitbild-Methode steht nicht im Handbuch

Begründung: Der Beschluss des Inhabers vom 4.12. abends (je App genau ein Leitbild, Bildschirm-Inventar, Bauplan „jetzt / später / nie“) steht nur in `docs/PORTFOLIO.md` Z. 9 und im Auftrag A-2026-12-05-5 (`docs/abstimmung/auftraege.md` Z. 180 bis 190). Handbuch, Messlatte und Schleife lehren weiter „zwei bis drei Vorlagen, Summe der Vorteile“. Der Beschluss ist jünger als Messlatte Nr. 34 (28.11.), Nr. 39 (30.11.) und Nr. 42 (3.12.) und kommt vom Inhaber, geht also nach der Rangfolge (Handbuch Z. 12 bis 15) vor. Eine Entscheidung braucht nur die Teilfrage „Zweitbild“ (1g). Wiederwert und Zutatenklar werden im Text nicht als Beispiel genannt, weil ihr Leitbild noch nicht abgenommen ist (Zutatenklar: TagHalal oder CodeCheck offen, `an-ersten-zugang.md` 5.12. 23:45).

### 1a `docs/BAUHANDBUCH.md`, Teil E „Geltende Entscheidungen“: neue Zeile

Einfügen vor Z. 374 (die Tabelle führt neueste oben; 4.12. abends ist jünger als alle 4.12.-Zeilen darunter).

**Alt** (`docs/BAUHANDBUCH.md`, Z. 374, bleibt stehen):
```text
| 4.12.2026 | Rechtsform: Start mit Einzelgewerbe (Anmeldung ab 16./17.12.), erste Tests beobachten, bei höherer Nachfrage zügig auf eine UG umbauen. Vorschlag des Projekts für die Schwelle: zwei Monate hintereinander über 500 € Einnahmen aller Apps. Verkäufer im Store ist bis dahin der Name des Inhabers. | Inhaber | – |
```

**Neu** (davor einfügen):
```text
| 4.12.2026 | **Leitbild-Methode** (abends): Jede App hat genau ein Leitbild, den Marktführer ihrer Kernleistung in Deutschland (GainPlate: Cal AI; die übrigen stehen in `Apps/<Name>/SOLL.md`). Vorarbeit je App: Bildschirm-Inventar des Leitbilds aus öffentlichen Quellen (jeder Bildschirm mit Zweck, Elementen und Weg dorthin, Hauptablauf vom ersten Start bis zum Ergebnis, Bezahlseite mit Preisen und Datum), daneben die Spalte „<App> heute“, je Bildschirm der Bauplan „jetzt / später / nie“ und die Liste „nie ähnlich“ (Farben, Bilder, Texte, Symbole, Namen des Leitbilds). Übernommen werden Funktionen und Abläufe, nie Aussehen oder Wortlaut (Messlatte, Abschnitt „Punktzahl“). Für Apps mit Leitbild ersetzt das die Methode „beste Vorlage“ (Messlatte Nr. 34: zwei bis drei Vorlagen, Summe der Vorteile) und das Vorlagen-Blatt. Quelle: `docs/PORTFOLIO.md` „Alle Apps heute“, Auftrag A-2026-12-05-5 in `docs/abstimmung/auftraege.md`. | Inhaber | – |
```

### 1b `docs/BAUHANDBUCH.md`, Vorrang-Tabelle: neue Zeile

Einfügen nach Z. 360 (letzte Zeile der Tabelle).

**Alt** (`docs/BAUHANDBUCH.md`, Z. 360, bleibt stehen):
```text
| Aktive Apps | `docs/PORTFOLIO.md`, Tabelle „Alle Apps heute“ (Vorrang GainPlate, Pilot der ersten Einreichung Wiederwert) | Kopf vom 28.11., `scripts/aktive_apps.txt` als Aussage über das Portfolio (die Datei steuert nur die CI); „alle 30 Apps“ (`docs/EINREICHEN.md`, `docs/KONZEPT.md`) und „danach Rotstift und GainPlate“ (`docs/SCHLEIFE.md`, 28.11.) |
```

**Neu** (darunter einfügen):
```text
| Methode je App | Leitbild-Methode (Teil E, „Geltende Entscheidungen“, 4.12. abends): ein Leitbild, Bildschirm-Inventar, „jetzt / später / nie“ | für Apps mit Leitbild: Messlatte Nr. 34 Punkte 1 und 2 und das Vorlagen-Blatt, Nr. 42 „Mittelweg aus mehreren“, Schritt 6 „Mittelweg aus drei bis fünf Vorbildern“, `docs/SCHLEIFE.md` „Oberste Priorität“, Spalte „Vorlage-Apps“ in `docs/PORTFOLIO.md` |
```

### 1c `docs/BAUHANDBUCH.md`, Teil B und Schritt 6

**Alt** (`docs/BAUHANDBUCH.md`, Z. 76):
```text
| **V** nach Vorbild | Es gibt einen Marktführer, dessen Umfang der Maßstab ist. | GainPlate (MacroFactor, Cal AI), Zutatenklar (Yuka, TagHalal), Fangbuch (Fishbrain) | Schritt 2 ist der Kern: Funktions- und Menükarte des Vorbilds. Darstellung, Namen und Abläufe eigenständig. |
```

**Neu**:
```text
| **V** nach Vorbild | Es gibt einen Marktführer, dessen Umfang der Maßstab ist. | GainPlate (Leitbild Cal AI), Zutatenklar (Yuka, TagHalal), Fangbuch (Fishbrain) | Schritt 2 ist der Kern: Bildschirm-Inventar des Leitbilds (Teil E, Leitbild-Methode). Abläufe nah am Leitbild; Darstellung und Namen eigenständig (Liste „nie ähnlich“). |
```

**Alt** (`docs/BAUHANDBUCH.md`, Z. 241):
```text
- **fest** Ruhig, Systemschrift, Farbe nur mit Bedeutung. Mittelweg aus drei bis fünf Vorbildern, nichts wirkt kopiert.
```

**Neu**:
```text
- **fest** Ruhig, Systemschrift, Farbe nur mit Bedeutung. Mittelweg aus drei bis fünf Vorbildern, nichts wirkt kopiert.
  *Überholt für Apps mit Leitbild (4.12. abends, Teil E):* Abläufe nah am einen Leitbild, Aussehen eigen nach der Liste „nie ähnlich“.
```

Nicht ändern: Z. 117, 130 und 322 (Video des Marktführers, „voller Umfang des Marktführers“) passen zur Leitbild-Methode.

### 1d `docs/MESSLATTE.md`, Nr. 34, 39, 42

**Alt** (`docs/MESSLATTE.md`, Z. 348):
```text
**34. Methode „beste Vorlage“ (Vorgabe des Inhabers, seine Pizza-Regel).** Keine App wird im leeren Raum entworfen.
```

**Neu**:
```text
**34. Methode „beste Vorlage“ (Vorgabe des Inhabers, seine Pizza-Regel).** Keine App wird im leeren Raum entworfen.
*Überholt für Apps mit Leitbild (Inhaber 4.12.2026 abends):* Dort gilt die Leitbild-Methode (Handbuch Teil E, „Geltende
Entscheidungen“): ein Leitbild statt zwei bis drei Vorlagen (Punkt 1), Übernahme nach dem Bauplan „jetzt / später / nie“
statt „Summe der Vorteile“ (Punkt 2), Bildschirm-Inventar statt Vorlagen-Blatt. Die Punkte 3 bis 5 gelten weiter.
```

**Alt** (`docs/MESSLATTE.md`, Z. 414 bis 415):
```text
1. **Eigenes Gesicht auf hohem Niveau:** ein Stil zwischen Apple und den besten Apps der jeweiligen Nische, keine
   Baukasten-Optik, keine 1:1-Kopie einer Vorlage (Nr. 34).
```

**Neu**:
```text
1. **Eigenes Gesicht auf hohem Niveau:** ein Stil zwischen Apple und den besten Apps der jeweiligen Nische, keine
   Baukasten-Optik, keine 1:1-Kopie einer Vorlage (Nr. 34). Für Apps mit Leitbild: Abläufe nah am Leitbild, Farben,
   Bilder, Texte, Symbole und Namen nie ähnlich (Handbuch Teil E, Leitbild-Methode).
```

**Alt** (`docs/MESSLATTE.md`, Z. 476 bis 477):
```text
MyFitnessPal, Fddb, Lifesum, MacroFactor): mindestens gleich gut im Kern, eigenständig im Aussehen (kein Nachbau
einer einzelnen App, Mittelweg aus mehreren), ehrlicher bei Preis und Daten. Der Marktbericht und der
```

**Neu**:
```text
MyFitnessPal, Fddb, Lifesum, MacroFactor): mindestens gleich gut im Kern, eigenständig im Aussehen (kein Nachbau
einer einzelnen App; *überholt 4.12. abends:* „Mittelweg aus mehreren“, es gilt das Leitbild Cal AI nach der
Leitbild-Methode, Handbuch Teil E), ehrlicher bei Preis und Daten. Der Marktbericht und der
```

### 1e `docs/SCHLEIFE.md`, „Reihenfolge“

Einfügen vor Z. 24.

**Alt** (`docs/SCHLEIFE.md`, Z. 24, bleibt stehen):
```text
**Oberste Priorität (Inhaber, 28.11. spät, Messlatte 3.2):** Gearbeitet wird nach der Methode „beste Vorlage“
```

**Neu** (davor einfügen, mit Leerzeile danach):
```text
*Überholt für Apps mit Leitbild (Inhaber 4.12.2026 abends):* Statt „beste Vorlage“ gilt dort die Leitbild-Methode
(Handbuch Teil E, „Geltende Entscheidungen“). Wo unten und in den Abschnitten „Dauerauftrag und Ende“ und „‚Fertig‘
heißt für die erste App“ (Punkt 1) das Vorlagen-Blatt steht, gilt für diese Apps das Bildschirm-Inventar des Leitbilds.
```

### 1f `docs/PORTFOLIO.md`, Abschnitt „Abstand zum Vorlagen-Blatt“

**Alt** (`docs/PORTFOLIO.md`, Z. 176):
```text
An keiner App wird angehalten.
```

**Neu**:
```text
An keiner App wird angehalten. Für Apps mit Leitbild (GainPlate: Cal AI; weitere laut `Apps/<Name>/SOLL.md`) ist die
Zeile hier Geschichte; dort gilt das Bildschirm-Inventar (Handbuch Teil E, Leitbild-Methode).
```

### 1g Entscheidung nötig: Darf es neben dem Leitbild ein „Zweitbild“ geben?

Anlass: Für Wiederwert ist Kleinanzeigen das Leitbild und Vinted ein „Zweitbild“ für Kleidung (`docs/abstimmung/auftraege.md` Z. 198 bis 199; `docs/branche/zugang2/Wiederwert-leitbild-inventar.md` Z. 14). Die Vorgabe des Inhabers sagt „je App EIN Leitbild“ (`auftraege.md` Z. 180).

**Alt** (`docs/abstimmung/auftraege.md`, Z. 198 bis 199; Bericht, bleibt unverändert, nur Beleg):
```text
Leitbild: Kleinanzeigen (alle drei Schritte Foto, Inserat, Preis; über 36 Mio. Nutzer im Monat laut Eigenangabe); Zweitbild
für Kleidung: Vinted (mehr Downloads, aber keine Foto-KI belegt). 20 Bildschirme erfasst (7 klar belegt, 11 teilweise oder nur
```

- **Variante A (erlaubt, eng begrenzt):** Satz am Ende der neuen Zeile 1a anhängen: „Ein Zweitbild ist nur für einen abgegrenzten Teilablauf erlaubt, den das Leitbild nicht abdeckt (Beispiel: Wiederwert, Vinted für das Einstellen von Kleidung); es steht mit eigenen Zeilen im Inventar und bekommt ebenfalls eine Liste „nie ähnlich“.“ Folge: Die Arbeit an Wiederwert (WW-0001 bis WW-0009) bleibt unverändert.
- **Variante B (kein Zweitbild):** Satz am Ende der neuen Zeile 1a anhängen: „Ein Zweitbild gibt es nicht. Einzelne Funktionen anderer Apps kommen nur als Zeile ‚Idee aus <App>‘ in den Bauplan, ohne eigenes Inventar.“ Folge: In `docs/branche/zugang2/Wiederwert-leitbild-inventar.md` und `Wiederwert-bauplan.md` werden die Vinted-Zeilen zu solchen Ideen-Zeilen umbenannt (kleines Paket für Zugang 2).
- Empfehlung Zugang 2: A, weil Kleidung vor allem über Vinted gehandelt wird (mehr Downloads laut Bericht A-2026-12-05-5) und die Begrenzung auf einen Teilablauf das „EIN Leitbild“ wahrt.

---

## Fund 2: Modell-Regel, zwei Tabellen

### Entscheidung nötig: Gilt die Klassen-Tabelle des Soll-Konzepts statt der Modell-Regel vom 4.12.?

Begründung: `docs/UEBERGABE.md` Z. 110 bis 124 (Inhaber 4.12., „verbindlich“) und `koordination/SOLL.md` Z. 113 bis 126 und 154 (Inhaber 5.12.) widersprechen sich in vier Punkten: kleinstes Modell Sonnet gegen Haiku, Zugang wählt selbst gegen Zugang 1 vergibt die Klasse, Code immer Opus gegen Sonnet bei klarer Umsetzung, Freigabe-Prüfung immer Fable gegen Schlussprüfung der Klasse X nur in kritischen Bereichen. `koordination/SOLL.md` Z. 188 sagt ausdrücklich, dass bei Widerspruch die alte Abmachung gilt, bis Niels entschieden hat. Darum kein Ersatztext ohne seine Entscheidung. Belegte Stellen:

**Alt** (`docs/UEBERGABE.md`, Z. 110 bis 118):
```text
### Modell-Regel für beide Zugänge (Inhaber 4.12.2026 20:07 UTC, verbindlich)

Beide Zugänge wählen das Modell nach der Arbeit, nicht aus Gewohnheit, und zwar ohne den Inhaber zu fragen:

| Arbeit | Modell |
|---|---|
| Verwaltung, Routine, Mengenarbeit: Auftragsdatei lesen, Status setzen, Berichte abschreiben, Suchen, Abgleichen, Übertragen, Übersetzen, Prüflisten, Recherche-Sammlung | Sonnet 5.5 |
| Steuern, Abwägen, Bauen: Code, Pakete schneiden, Leitbild wählen, Befunde bewerten, Handbuch pflegen | Opus 5.5 |
| Schwierigste Entscheidungen mit langer Wirkung: großer Mehr-App-Plan, Konzept einer neuen App, Freigabe-Prüfung vor dem Einreichen, Apple-Ablehnung | Fable 5.2, als kurzer eigener Lauf, danach zurück |
```

**Alt** (`koordination/SOLL.md`, Z. 113 und 117):
```text
In beiden Zugängen läuft jede Aufgabe auf dem einfachsten Modell, das sie zuverlässig erledigt. Die Klasse steht in der Paketdatei und wird von Zugang 1 beim Zerlegen vergeben.
| R, Routine | Haiku | Umbenennen, Formatieren, einfache Texte, Code nach fester Vorlage, Lebenszeichen, Statuspflege |
```

**Alt** (`docs/BAUHANDBUCH.md`, Z. 546 bis 547 und 461):
```text
  1. Modell (Claude wählt selbst, Inhaber 4.12. 14:17 UTC): laufende Pflege Opus 5.5; Mengenarbeit (Suchen,
     Abgleichen, Texte übertragen, Übersetzen, Prüfläufe) an Helfer mit Sonnet 5.5. Fable 5.2 nur, wo ein Fehler
- Modelle: stärkstes Modell für Kern, KI-Anweisungen, Urteile und Gewinner-Politur; günstigeres für Alltag und Menge.
```

**Alt** (`docs/abstimmung/auftraege.md`, Z. 29):
```text
(e) Modell-Regel unverändert (`docs/UEBERGABE.md`, „Modell-Regel für beide Zugänge“).
```

- **Variante A: Die Klassen-Tabelle des Soll-Konzepts ersetzt die Modell-Regel vom 4.12.** Einzusetzen:
  - `docs/UEBERGABE.md` Z. 110, neue Überschrift: `### Modell-Regel für beide Zugänge (Inhaber 4.12.2026 20:07 UTC; überholt 5.12.2026 durch koordination/SOLL.md „Modellwahl nach Aufgabenklasse“)`; darunter neue Zeile: `*Überholt:* Es gilt die Klassen-Tabelle R (Haiku), S (Sonnet), M (Opus), X (Fable) in koordination/SOLL.md; die Klasse vergibt Zugang 1 in der Paketdatei. Freigabe-Prüfung vor dem Einreichen und Apple-Ablehnung zählen zu Klasse X. Die Tabelle unten ist Geschichte.`
  - `docs/BAUHANDBUCH.md` nach Z. 546 Punkt 1 als neue Zeile: `     *Überholt 5.12.2026:* Modellwahl nach Klassen R, S, M, X (koordination/SOLL.md); Fable nur Klasse X.`; Z. 461 am Zeilenende anhängen: ` *Ergänzt 5.12.:* Klassen nach koordination/SOLL.md.`
  - `docs/abstimmung/auftraege.md` Z. 29 ersetzen durch: `(e) Modellwahl: Klasse in der Paketdatei (koordination/SOLL.md „Modellwahl nach Aufgabenklasse“, 5.12.).`
  - `docs/BAUHANDBUCH.md` Vorrang-Tabelle neue Zeile: `| Modellwahl | Klassen R Haiku, S Sonnet, M Opus, X Fable; Klasse vergibt Zugang 1; Prüfer mindestens Modell des Autors; kritische Bereiche Schlussprüfung X (koordination/SOLL.md, 5.12.) | docs/UEBERGABE.md „Modell-Regel für beide Zugänge“ (4.12.), Kontingent- und Modell-Regel Punkt 1 (4.12.) |`
- **Variante B: Die Modell-Regel vom 4.12. bleibt; die Klassen sind nur ein Feld der Paketdatei.** Einzusetzen:
  - `docs/UEBERGABE.md` nach Z. 124 neue Zeile: `Paketdateien (koordination/) tragen die Klasse R, S, M oder X. Sie wird nach dieser Tabelle gelesen: R und S = Sonnet 5.5, M = Opus 5.5, X = Fable 5.2. Haiku wird nicht eingesetzt (Inhaber, Datum).`
  - `koordination/SOLL.md` bleibt unverändert (Wortlaut von Niels); `koordination/aufgaben/VORLAGE.md` Z. „Klasse und Modell“: `R (Sonnet) · S (Sonnet) · M (Opus) · X (Fable)`.
- Empfehlung Zugang 2: A. Der Betrieb folgt schon dem Soll-Konzept (Vorlage, Pakete DA-0001 bis DA-0006 tragen Klassen); A spart Kontingent durch Haiku bei Routine.

---

## Fund 3: Paketprüfung gegen Punktzahl und Freigabe

Begründung: Beide Regeln gelten nebeneinander, wenn man zwei Ebenen trennt: die Paketprüfung (Pull Request gegen die Abnahmekriterien, `koordination/SOLL.md` Z. 145 bis 152) und die Bewertung (Punktzahl, Freigabe, nur der unabhängige Prüfer von Zugang 1, `docs/UEBERGABE.md` Z. 274 bis 275, `docs/SCHLEIFE.md` Z. 162, `docs/MESSLATTE.md` Z. 524, Handbuch Z. 262). Keine Entscheidung nötig, nur Klarstellung. SCHLEIFE Z. 162, MESSLATTE Z. 524 und Handbuch Z. 262 bleiben unverändert.

**Alt** (`docs/UEBERGABE.md`, Z. 49, bleibt stehen):
```text
| Freigabe-Prüfung (Gegenprüfer, zweites Modell) | führt aus, auch für Apps des zweiten Zugangs | bereitet vor |
```

**Neu** (darunter einfügen):
```text
| Paketprüfung (Pull Request gegen die Abnahmekriterien des Pakets, `koordination/SOLL.md`) | prüft Pakete von Zugang 2 | prüft Pakete von Zugang 1 |
```

**Alt** (`docs/UEBERGABE.md`, Z. 274 bis 275):
```text
3. **Eine Messlatte, ein Prüfer.** Punktzahl und Freigabe vergibt nur der unabhängige Gegenprüfer des ersten Zugangs.
   Der zweite Zugang bewertet seine Apps nicht selbst.
```

**Neu**:
```text
3. **Eine Messlatte, ein Prüfer.** Punktzahl und Freigabe vergibt nur der unabhängige Gegenprüfer des ersten Zugangs.
   Der zweite Zugang bewertet seine Apps nicht selbst. Davon getrennt ist die Paketprüfung (`koordination/SOLL.md`
   „Qualitätssicherung“): Jeden Pull Request prüft der jeweils andere Zugang gegen die Abnahmekriterien des Pakets
   (Tests, Bau, Texte). Das ist weder Punktzahl noch Freigabe; Zugang 2 prüft also auch Pakete von Zugang 1.
   Ist das Kontingent von Zugang 1 fast leer, warten die Pakete von Zugang 2 auf seine Prüfung; bis dahin stapelt
   Zugang 2 sie auf einem eigenen Sammelzweig (Beispiel `claude/zugang2-wiederwert-nah`, `koordination/STATUS.md`).
   Punktzahl, Freigabe und Zusammenführen in den Sammelzweig `hebc7k` warten auf Zugang 1.
```

**Alt** (`docs/BAUHANDBUCH.md`, Z. 371; nur das Satzende ändert sich, ganze Zeile zum Ersetzen):
```text
| 5.12.2026 | **Soll-Konzept Zwei-Zugang-Betrieb** (20:10 UTC): `koordination/SOLL.md` auf `cznay1` gilt für beide Zugänge und ergänzt die bisherigen Abmachungen (bei Widerspruch gilt die Abmachung, bis der Inhaber entscheidet). Arbeit als Paketdateien in `koordination/aufgaben/offen/` (Klasse R Haiku, S Sonnet, M Opus, X Fable), mindestens 10 offen; Lebenszeichen in `koordination/lebenszeichen/`; Prüfung immer durch den anderen Zugang, nur Zugang 1 führt zusammen. | Inhaber | – |
```

**Neu**:
```text
| 5.12.2026 | **Soll-Konzept Zwei-Zugang-Betrieb** (20:10 UTC): `koordination/SOLL.md` auf `cznay1` gilt für beide Zugänge und ergänzt die bisherigen Abmachungen (bei Widerspruch gilt die Abmachung, bis der Inhaber entscheidet). Arbeit als Paketdateien in `koordination/aufgaben/offen/` (Klasse R Haiku, S Sonnet, M Opus, X Fable), mindestens 10 offen; Lebenszeichen in `koordination/lebenszeichen/`; Paketprüfung immer durch den anderen Zugang, nur Zugang 1 führt zusammen; Punktzahl und Freigabe bleiben beim Prüfer von Zugang 1 (`docs/UEBERGABE.md` Abschnitt 5 Nr. 3). | Inhaber | – |
```

Hinweis: Hängt Fund 2 oder 5 an einer Entscheidung, die „Klasse R Haiku“ oder „mindestens 10“ ändert, diese Zeile dann ebenfalls anpassen.

---

## Fund 4: Takt und Verhalten bei leerer Liste

Begründung: Der Dauerbetrieb (Inhaber 5.12. 16:25 UTC, „vor allen anderen Regeln“, `docs/UEBERGABE.md` Z. 209) und „Den Wecker immer am ANFANG einer Runde setzen“ (Inhaber 5.12. 19:06, Z. 218) sind jünger als der 4-Stunden-Takt (Inhaber 4.12. 17:03) und die Kontingent-Regel (4.12. 14:16). Nach der Rangfolge (Handbuch Z. 12 bis 15) gelten die jüngeren. Den Takt führen künftig nur `koordination/STATUS.md` („Wachsein“) und `koordination/SOLL.md` Z. 95 ff.; die übrigen Stellen verweisen dorthin. Keine Entscheidung nötig.

**Alt** (`docs/UEBERGABE.md`, Z. 166 bis 169):
```text
2. **Abholen:** Im zweiten Konto läuft eine geplante Aufgabe alle 4 Stunden (nicht nachts 22 bis 7 Uhr Wien). Sie
   holt `cznay1`, nimmt den offenen Auftrag mit der kleinsten Reihenfolge, setzt ihn auf
   `in Arbeit (Zugang 2, Datum)` und lädt das sofort hoch. Gibt es keinen offenen Auftrag, endet die Runde ohne
   Arbeit (spart Kontingent).
```

**Neu**:
```text
2. **Abholen** *(überholt 5.12.2026, Dauerbetrieb)*: Takt und Verhalten bei leerer Liste stehen nur noch in
   `koordination/STATUS.md` („Wachsein“, „Dauer-Aufgabenliste“) und `koordination/SOLL.md` „Selbststeuerung“:
   eigener Wecker am Anfang jeder Runde, stündliche geplante Aufgabe als Netz, rund um die Uhr; ist
   `koordination/aufgaben/offen/` leer, folgt die Dauer-Aufgabenliste. Früher: alle 4 Stunden, nicht nachts, ohne
   Auftrag Ende der Runde.
```

**Alt** (`docs/UEBERGABE.md`, Z. 121 bis 122):
```text
dort genannten Modell, Teilarbeit geht an Helfer mit dem kleineren Modell. Die geplante Runde selbst (Datei lesen,
Auftrag wählen, Status setzen) ist Verwaltung: Ist kein Auftrag offen, endet sie sofort. Jeder Bericht nennt in einer
```

**Neu**:
```text
dort genannten Modell, Teilarbeit geht an Helfer mit dem kleineren Modell. Die geplante Runde selbst (Datei lesen,
Auftrag wählen, Status setzen) ist Verwaltung: Ist kein Paket offen, folgt die Dauer-Aufgabenliste in
`koordination/STATUS.md` (überholt 5.12.: „endet sie sofort“). Jeder Bericht nennt in einer
```

**Alt** (`docs/abstimmung/auftraege.md`, Z. 22 bis 24):
```text
(b) Nach einem fertigen Auftrag sofort den nächsten offenen nehmen. Am Ende jeder Runde, solange noch ein Auftrag offen
ist, mit `send_later` einen eigenen Wecker in 2 Minuten setzen („weiter“), damit die Sitzung ohne Pause weiterarbeitet;
ist nichts mehr offen, endet die Kette.
```

**Neu**:
```text
(b) Nach einem fertigen Paket sofort das nächste offene nehmen. Am Anfang jeder Runde (Inhaber 5.12. 19:06 UTC)
mit `send_later` einen eigenen Wecker in 2 Minuten setzen („weiter“), damit die Sitzung ohne Pause weiterarbeitet;
ist nichts mehr offen, folgt die Dauer-Aufgabenliste in `koordination/STATUS.md` (überholt: „endet die Kette“).
```

**Alt** (`docs/abstimmung/auftraege.md`, Z. 33):
```text
gerade nichts offen ist (dann in 30 Minuten, um neue Aufträge abzuholen). Das ist kein neuer Zeitplan. Wird auch das
```

**Neu**:
```text
gerade nichts offen ist (dann zuerst die Dauer-Aufgabenliste; erst wenn auch die erschöpft ist, Wecker in 30 Minuten,
um neue Pakete abzuholen). Das ist kein neuer Zeitplan. Wird auch das
```

**Alt** (`docs/BAUHANDBUCH.md`, Z. 551):
```text
  2. Sparen: automatische Runden so selten wie möglich; fertige Stränge ruhen; keine Doppelarbeit (ein Strang je
```

**Neu**:
```text
  2. Sparen (*überholt 5.12.: „automatische Runden so selten wie möglich“*; Takt nach `koordination/STATUS.md`
     „Wachsein“, Teil E „Dauerbetrieb ohne Inhaber“): fertige Stränge ruhen; keine Doppelarbeit (ein Strang je
```

**Alt** (`docs/SCHLEIFE.md`, Z. 280 bis 281):
```text
**Takt überholt:** Die Schleife läuft nicht mehr alle zwei Stunden, sondern um 7:21 und 13:21 Wien, dazu die tägliche
Prüfung um 18:37 Wien (`docs/ERFAHRUNG.md` „Verweise“, Handbuch Teil E „Fertigungsstraße“).
```

**Neu**:
```text
**Takt überholt (5.12.2026, Dauerbetrieb):** Den Takt beider Zugänge regelt nur noch `koordination/STATUS.md`
(„Wachsein“). Für den führenden Strang bleiben die tägliche Prüfung um 18:37 Wien und die große Überplanung (Handbuch
Teil E „Fertigungsstraße“). Früher: alle zwei Stunden, danach 7:21 und 13:21 Wien. Der Absatz unten ist Geschichte.
```

---

## Fund 5: Vorrat offener Pakete

### 5a Entscheidung nötig: eine Zahl für den Vorrat

Begründung: Vier Zahlen stehen nebeneinander. `koordination/SOLL.md` Z. 89 (Inhaber 5.12.) widerspricht `docs/UEBERGABE.md` Z. 179 (Inhaber 4.12., höchstens 5); nach `koordination/SOLL.md` Z. 188 gilt bis zu Niels' Entscheidung die alte Abmachung. Gelebt wird `koordination/STATUS.md` Z. 21 (Zugang 1, 6.12.).

**Alt** (`koordination/SOLL.md`, Z. 89):
```text
- Zugang 1 hält immer mindestens zehn fertige Pakete oder Arbeit für zwei Tage in `offen/` bereit.
```

**Alt** (`docs/UEBERGABE.md`, Z. 179):
```text
   Aufträge. Höchstens 5 offene Aufträge gleichzeitig, damit der zweite Zugang nie Veraltetes abarbeitet. Den Status
```

**Alt** (`docs/UEBERGABE.md`, Z. 219, Auszug der Zeile: „Vorrat dort mindestens 5, eher 8“):
```text
- Kontingent-Ausgleich: Konto 1 wird mittwochs 11:00 Wien zurückgesetzt, Konto 2 samstags 09:00 Wien. Ziel: beide Kontingente gleichmäßig bis zum jeweiligen Zurücksetzen aufbrauchen, durch mehr Arbeit, nicht durch teurere Modelle. Ist ein Konto fast leer, macht es nur noch, was nur es kann (Zugang 1: Zusammenführen, Kern, gemeinsame Dateien, CI-Fehler, knapper Koordinator); alle anderen Pakete, auch von GainPlate (Vertretungsregel Abschnitt 2), gehen als Aufträge an das andere Konto, Vorrat dort mindestens 5, eher 8. Danach Arbeit nach der verbleibenden Zeit bis zum jeweiligen Zurücksetzen verteilen. Claude kann Kontingente nicht ablesen; Anzeichen „Grenze erreicht“: Sitzungen enden mit Limit-Fehler, dann wechselt alle Arbeit zum anderen Konto.
```

**Alt** (`docs/abstimmung/auftraege.md`, Z. 30):
```text
Zugang 1 hält immer mindestens 3 offene Aufträge bereit. (f) Siehst du weniger als 3 offene Aufträge, sofort eine Zeile in `an-ersten-zugang.md` („Vorrat niedrig: n offen“) und weiterarbeiten; Zugang 1 füllt nach (Inhaber 5.12.: ununterbrochen arbeiten).
```

**Alt** (`koordination/STATUS.md`, Z. 21):
```text
- Vorrat zählt nur sofort nehmbare Pakete (Abhängigkeiten erfüllt); Zugang 1 hält mindestens 5 davon bereit (6.12.).
```

- **Variante A: Zahl des Soll-Konzepts.** Mindestens 10 sofort nehmbare Pakete oder Arbeit für zwei Tage. Einzusetzen:
  - `koordination/STATUS.md` Z. 21: `- Vorrat zählt nur sofort nehmbare Pakete (Abhängigkeiten erfüllt); Zugang 1 hält mindestens 10 davon oder Arbeit für zwei Tage bereit (koordination/SOLL.md, Niels <Datum>).`
  - `docs/UEBERGABE.md` Z. 179: `   Aufträge. *Überholt <Datum>:* „Höchstens 5 offene Aufträge“; Vorrat nach koordination/SOLL.md (mindestens 10 sofort nehmbar). Den Status`
  - `docs/UEBERGABE.md` Z. 219: „Vorrat dort mindestens 5, eher 8“ ersetzen durch „Vorrat dort nach `koordination/STATUS.md`“.
  - `docs/abstimmung/auftraege.md` Z. 30: `Vorrat: koordination/STATUS.md (sofort nehmbare Pakete). (f) Siehst du weniger, als dort steht, sofort eine Zeile in an-ersten-zugang.md („Vorrat niedrig: n offen“) und weiterarbeiten; Zugang 1 füllt nach (Inhaber 5.12.: ununterbrochen arbeiten).`
- **Variante B: Zahl wie gelebt.** Mindestens 5 sofort nehmbare Pakete, eher 8 (wie `docs/UEBERGABE.md` Z. 219); die 10 aus dem Soll-Konzept ist Ziel, nicht Pflicht. Einzusetzen: dieselben Stellen wie A, mit „mindestens 5, eher 8 sofort nehmbar“ statt „mindestens 10 oder Arbeit für zwei Tage“; `koordination/SOLL.md` Z. 89 bleibt (Wortlaut von Niels), dazu in der Vorrang-Tabelle des Handbuchs die Zeile `| Vorrat | mindestens 5, eher 8 sofort nehmbare Pakete (Niels <Datum>) | koordination/SOLL.md „mindestens zehn“, UEBERGABE „höchstens 5“, auftraege.md „mindestens 3“ |`.
- In beiden Varianten entfällt „höchstens 5 offene Aufträge“ (UEBERGABE Z. 179), weil beide Zahlen darüber liegen oder daran stoßen.
- Empfehlung Zugang 2: B. Zugang 1 schneidet die Pakete aus seinem knappen Kontingent, und schon 5 sofort nehmbare wurden am 6.12. zeitweise nicht erreicht (Meldung 6.12. 02:35 UTC in `an-ersten-zugang.md`: „Frei für Zugang 2 ist damit nichts mehr ohne Abhängigkeit“); eine Pflicht von 10 wäre dauerhaft verletzt.

### 5b `VORSCHLAG-`-Dateien zählen nicht (ohne Entscheidung)

Begründung: Vorschläge von Zugang 2 liegen in `offen/` und könnten den Vorrat zählen oder vom anderen Zugang genommen werden. Zugang 1 darf Regeln im gemeinsamen Repository ohne Rückfrage ändern (`koordination/SOLL.md` Z. 168).

**Alt** (`koordination/STATUS.md`, Z. 38):
```text
4. Zugang 2: Paketvorschläge für Zugang 1 als Datei in `aufgaben/offen/` mit Präfix `VORSCHLAG-`.
```

**Neu**:
```text
4. Zugang 2: Paketvorschläge für Zugang 1 als Datei in `aufgaben/offen/` mit Präfix `VORSCHLAG-`. Sie zählen nicht zum Vorrat und werden von keinem Zugang genommen; Zugang 1 macht daraus Pakete oder legt sie nach `blockiert/`.
```

---

## Fund 6: Kontingent: Bremse und Ablesen

Begründung: Der Kontingent-Ausgleich (Inhaber 5.12. 19:06 bis 19:09 UTC, `docs/UEBERGABE.md` Z. 219; Teil E Z. 372) ist jünger als die Bremse (Inhaber 4.12. 14:16 UTC) und ersetzt sie sachlich: „gleichmäßig aufbrauchen“ statt „ab 50 % bremsen“, „fast leeres Konto macht nur Eigenes“ statt „nur was der Inhaber anstößt“. Er sagt auch „Claude kann Kontingente nicht ablesen“; das bestätigen `koordination/STATUS.md` Z. 9 bis 10 und `koordination/protokoll/pruefung-2026-12-05.md` (Schritt 6). „Auftrag mit Vermerk Inhaber“ ist im Dauerbetrieb nicht mehr vorgesehen. Rangfolge: jüngerer Teil-E-Eintrag geht vor. Keine Entscheidung nötig.

**Alt** (`docs/BAUHANDBUCH.md`, Z. 554 bis 563):
```text
  3. Bremse: Steht das Wochenkontingent vor der Wochenmitte bei 50 % oder mehr, läuft bis zur Erneuerung nur noch
     Pflichtarbeit an den Prioritäts-Apps (`docs/PORTFOLIO.md`) und das, was der Inhaber selbst anstößt. Ab 80 %
     nur noch, was er anstößt. Prioritäts-Apps: `docs/PORTFOLIO.md`, Tabelle „Alle Apps heute“. Den Stand liest
     Konto 1 selbst im Chrome-Profil „Apps“ ab (Einstellungen, „Nutzung“; dort steht auch, wann die Woche neu
     beginnt, die Wochenmitte ist die Hälfte bis dahin); der zweite Zugang schreibt seinen Stand aus get_session in
     jeden Bericht (`docs/UEBERGABE.md` Abschnitt 3). get_session liefert die Sitzungsdaten; steht dort kein Wert für
     das Kontingent, meldet Zugang 2 „kein Wert“, und Konto 1 liest den Stand für beide Konten ab (Konto 1 im
     Chrome-Profil „Apps“, Konto 2 liest der Inhaber in Firefox). „Was der Inhaber anstößt“ heißt für Zugang 2: ein
     Auftrag mit dem Vermerk „Inhaber“ in `docs/abstimmung/auftraege.md`. Nennt der Inhaber eine Zahl, gilt sie sofort
     für alle Stränge.
```

**Neu**:
```text
  3. Bremse *(überholt 5.12.2026 durch den Kontingent-Ausgleich, „Geltende Entscheidungen“ oben)*: Beide Konten
     werden gleichmäßig bis zum jeweiligen Zurücksetzen aufgebraucht, durch mehr Arbeit, nicht durch teurere Modelle.
     Ist ein Konto fast leer, macht es nur noch, was nur es kann; alles andere geht als Paket an das andere Konto.
     Den Verbrauch kann Claude nicht ablesen (`koordination/STATUS.md` „Wochenlimits“); Anzeichen „Grenze erreicht“
     sind Sitzungen, die mit Limit-Fehler enden. Die Zahl nennt der Inhaber auf Nachfrage, gebündelt einmal je Woche
     (`koordination/SOLL.md` „Auslastung der Wochenlimits“). Nennt der Inhaber eine Zahl, gilt sie sofort für alle
     Stränge. Früher: Bremse bei 50 % vor der Wochenmitte und bei 80 %, Ablesen im Chrome-Profil „Apps“.
```

**Alt** (`docs/BAUHANDBUCH.md`, Z. 524 bis 526):
```text
  Verbrauch: Konto 1 liest den Stand selbst im Chrome-Profil „Apps“ ab (Einstellungen, „Nutzung“); der zweite
  Zugang meldet seinen Stand aus get_session. Geht das Ablesen nicht, wird eine Schätzung gemeldet und als solche
  gekennzeichnet.
```

**Neu**:
```text
  Verbrauch: Claude kann den Stand nicht ablesen (5.12., `koordination/STATUS.md` „Wochenlimits“); gemeldet wird
  eine Schätzung, als solche gekennzeichnet. Die echte Zahl nennt der Inhaber auf Nachfrage, gebündelt einmal je
  Woche (`koordination/SOLL.md` „Auslastung der Wochenlimits“).
```

**Alt** (`docs/BAUHANDBUCH.md`, Z. 358):
```text
| Stand des Kontingents | Konto 1 liest ihn selbst ab, Zugang 2 meldet ihn aus get_session (Kontingent-Regel unten) | „den Stand kann nur der Inhaber ablesen“ |
```

**Neu**:
```text
| Stand des Kontingents | Claude kann ihn nicht ablesen (5.12.); Schätzung melden, die Zahl nennt der Inhaber auf Nachfrage einmal je Woche (`koordination/SOLL.md` „Auslastung der Wochenlimits“) | „Konto 1 liest ihn selbst ab“ (4.12.); Bremse bei 50 % und 80 % (Kontingent-Regel Punkt 3, überholt durch den Kontingent-Ausgleich 5.12.) |
```

**Alt** (`docs/UEBERGABE.md`, Z. 183 bis 189):
```text
6. **Kontingent-Bremse** (Handbuch Teil E, Kontingent-Regel) gilt für jedes Konto getrennt. Konto 1 liest seinen
   Stand selbst im Chrome-Profil „Apps“ ab; der zweite Zugang schreibt seinen Stand aus get_session in jeden Bericht.
   get_session liefert die Sitzungsdaten. Steht dort kein Wert für das Kontingent, schreibt Zugang 2 „kein Wert“;
   dann liest Konto 1 den Stand für beide ab (Konto 1 im Chrome, Konto 2 liest der Inhaber in Firefox).
   Bremse an Zugang 2 melden: Konto 1 schreibt oben in `auftraege.md` die Zeile „Bremse Zugang 2: aus | 50 % | 80 %“
   (mit Datum). Zugang 2 liest sie zu Beginn jeder Runde: bei 50 % nur Aufträge an Prioritäts-Apps, bei 80 % nur
   Aufträge mit Vermerk „Inhaber“. Fehlt die Zeile, gilt „aus“.
```

**Neu**:
```text
6. **Kontingent** *(überholt 5.12.2026: Bremse und Ablesen)*: Es gilt der Kontingent-Ausgleich unten („Dauerbetrieb
   ohne Inhaber“) und `koordination/SOLL.md` „Auslastung der Wochenlimits“. Zugang 2 schreibt in sein Lebenszeichen,
   was get_session zeigt (Stand 5.12.: nur die 5-Stunden-Grenze), sonst „kein Wert“.
```

**Alt** (`docs/UEBERGABE.md`, Z. 180 bis 181):
```text
   „wartet“ auf „offen“ setzt nur Zugang 1. Ein Auftrag mit dem Vermerk „Inhaber“ gilt als vom Inhaber angestoßen
   (wichtig für die Kontingent-Bremse). Prüfung und Freigabetest fordert Zugang 2 nicht eigens an: Status „geliefert“
```

**Neu**:
```text
   „wartet“ auf „offen“ setzt nur Zugang 1. Prüfung und Freigabetest fordert Zugang 2 nicht eigens an: Status „geliefert“
```

**Alt** (`docs/abstimmung/auftraege.md`, Z. 40):
```text
Bremse Zugang 2: aus (Stand 2026-12-04 abends, gesetzt von Zugang 1; Bedeutung: `docs/UEBERGABE.md` Abschnitt 3 Nr. 6)
```

**Neu**:
```text
Bremse Zugang 2: abgeschafft (5.12.2026, Kontingent-Ausgleich des Inhabers; `docs/UEBERGABE.md` „Dauerbetrieb ohne Inhaber“).
```

Dazu `docs/ERSTER_TAG.md` Z. 70 (Begriff „Auftrag“ mit Vermerk „Inhaber“): Ersatz steht unter Fund 9.

---

## Fund 7: Ein Zugang je App: Weg A steht noch daneben

Begründung: `docs/UEBERGABE.md` Z. 62 bis 69 (Inhaber 4.12. abends) ersetzt ausdrücklich den Wechsel bei der Test-Fassung; die älteren Absätze (Weg A) stehen aber ohne Kennzeichnung daneben. Das Kennzeichnen braucht keine Entscheidung. Offen bleibt, wer Zutatenklar und Habgut verantwortet (7e).

**Alt** (`docs/UEBERGABE.md`, Z. 48):
```text
| Apps (Weg A, Regelfall) | baut neue Apps bis zur Test-Fassung | verbessert fertige Apps: Branchenvergleich, Nachbessern, Updates; laut `docs/PORTFOLIO.md`, Spalte „Zugang“ |
```

**Neu**:
```text
| Apps | führt die Apps, die er verantwortet (Spalte „Zugang“ in `docs/PORTFOLIO.md`), von Anfang bis Ende | ebenso; an Apps von Zugang 1 nur Pakete (Weg B) oder Aufträge mit neuen Dateien |
```

**Alt** (`docs/UEBERGABE.md`, Z. 52, bleibt stehen):
```text
Grund für Weg A (Inhaber 4.12.2026 17:01 UTC): Eine App gehört zu jedem Zeitpunkt genau einem Zugang. So gibt es
```

**Neu** (davor einfügen):
```text
*Geschichte: Der folgende Absatz (Weg A, Wechsel mit der Test-Fassung) ist überholt durch „Ein Zugang je App von
Anfang bis Ende“ weiter unten (Inhaber 4.12.2026 abends). Weiter gilt daraus nur: eine App gehört genau einem Zugang.*
```

**Alt** (`docs/UEBERGABE.md`, Z. 269 bis 273):
```text
2. **Erste App als Probe (Weg A).** Der zweite Zugang übernimmt zuerst eine einzige fertige App (Test-Fassung,
   Abschnitt 2) und verbessert sie bis „bereit zum Einreichen“. Der erste Zugang prüft sie mit derselben Messlatte und
   demselben Gegenprüfer. Erst wenn sie die Freigaberegel besteht, übernimmt der zweite Zugang mehrere Apps
   nebeneinander. Neue Apps baut er nicht. (Nicht zu verwechseln mit dem Piloten der ersten Einreichung, Wiederwert,
   `docs/PORTFOLIO.md`.)
```

**Neu**:
```text
2. **Erste App als Probe.** Die erste App, die Zugang 2 verantwortet, ist Wiederwert (Neuaufbau ab etwa 9.12.,
   Abschnitt 2 „Ein Zugang je App“); sie ist zugleich der Pilot der ersten Einreichung (`docs/PORTFOLIO.md`). Der erste
   Zugang prüft sie mit derselben Messlatte und demselben Gegenprüfer. *Überholt 4.12. abends:* „übernimmt zuerst eine
   einzige fertige App (Test-Fassung)“ und „Neue Apps baut er nicht“. Welche weiteren Apps Zugang 2 verantwortet, steht
   in der Spalte „Zugang“ von `docs/PORTFOLIO.md`.
```

**Alt** (`docs/PORTFOLIO.md`, Z. 21 bis 22):
```text
Status, nur ein Vorschlag des Gegenlesers (Tabelle weiter unten). Zugang: welcher Zugang die App führt
(`docs/UEBERGABE.md` Abschnitt 2, Weg A); ein Wechsel zu Zugang 2 wird hier eingetragen.
```

**Neu**:
```text
Status, nur ein Vorschlag des Gegenlesers (Tabelle weiter unten). Zugang: welcher Zugang die App von Anfang bis Ende
verantwortet (`docs/UEBERGABE.md` Abschnitt 2, „Ein Zugang je App“); ein vorübergehender Vertreter steht in der Bemerkung.
```

**Alt** (`docs/ERSTER_TAG.md`, Z. 66):
```text
| Test-Fassung | eine Fassung der App bei TestFlight (RUNDEN, Durchlauf 4). Ab welchem Stand eine App zu Zugang 2 wechselt: offen, entscheidet der Inhaber über den Fragebogen |
```

**Neu**:
```text
| Test-Fassung | eine Fassung der App bei TestFlight (RUNDEN, Durchlauf 4); GainPlate: Termin 20.12. (`koordination/STATUS.md`). Ein Wechsel des Zugangs bei der Test-Fassung entfällt (Inhaber 4.12. abends: ein Zugang je App von Anfang bis Ende, `docs/UEBERGABE.md` Abschnitt 2) |
```

### 7e Entscheidung nötig: Wer verantwortet Zutatenklar und Habgut?

Anlass: `docs/PORTFOLIO.md` nennt Zutatenklar = Zugang 1 und Habgut = „der zuerst freie“; `koordination/STATUS.md` Z. 17 reiht Zutatenklar ohne Zugang hinter Wiederwert ein. Tatsächlich hat Zugang 2 am 5./6.12. die Leitbild-Vorarbeit und erste Pakete beider Apps geliefert (ZK-0002, ZK-0003, ZK-0008; HG-0001 bis HG-0007, Sammelzweige `claude/zugang2-zutatenklar-nah` und `claude/zugang2-habgut-nah`). Zuteilen darf Niels oder, als planender Zugang, Zugang 1 (`koordination/SOLL.md` Z. 28).

**Alt** (`docs/PORTFOLIO.md`, Z. 28):
```text
| Zutatenklar | pausiert bis ca. 9.12. | 4.12. abends (Inhaber) | 1 | marktreif bis 31.12.; Auftrag A-2026-12-04-2 an Zugang 2 offen (nur neue Datei) |
```

**Alt** (`docs/PORTFOLIO.md`, Z. 34):
```text
| Habgut | ruht | 3.12.; 4.12. abends (Inhaber) | der zuerst freie | folgt gestaffelt nach Wiederwert |
```

**Alt** (`koordination/STATUS.md`, Z. 17):
```text
2. Wiederwert ab ca. 9.12. (Zugang 2 verantwortlich), dann Zutatenklar.
```

- **Variante A: beide an Zugang 2 (wie gelebt).** Einzusetzen:
  - PORTFOLIO Z. 28: `| Zutatenklar | pausiert bis ca. 9.12. | 4.12. abends (Inhaber); Zugang <Datum> | 2 | marktreif bis 31.12.; Leitbild-Vorarbeit und Pakete ZK-… durch Zugang 2 (koordination/aufgaben/); Auftrag A-2026-12-04-2 überholt |`
  - PORTFOLIO Z. 34: `| Habgut | ruht | 3.12.; 4.12. abends (Inhaber); Zugang <Datum> | 2 | folgt gestaffelt nach Wiederwert; Bauplan und Pakete HG-… durch Zugang 2 |`
  - STATUS Z. 17: `2. Wiederwert ab ca. 9.12., dann Zutatenklar, dann Habgut (alle drei Zugang 2 verantwortlich).`
- **Variante B: Zutatenklar bleibt bei Zugang 1, Habgut geht an Zugang 2.** Einzusetzen:
  - PORTFOLIO Z. 28: `| Zutatenklar | pausiert bis ca. 9.12. | 4.12. abends (Inhaber) | 1 (Zugang 2 nur Pakete, Weg B) | marktreif bis 31.12.; Pakete ZK-… in koordination/aufgaben/; Auftrag A-2026-12-04-2 überholt |`
  - PORTFOLIO Z. 34: wie Variante A.
  - STATUS Z. 17: `2. Wiederwert ab ca. 9.12. (Zugang 2 verantwortlich), dann Zutatenklar (Zugang 1, Pakete auch für Zugang 2); Habgut: Zugang 2.`
- Empfehlung Zugang 2: A. Nach der Regel „Kontext geht bei einer Übergabe verloren“ (UEBERGABE Z. 64) sollte der Zugang, der Leitbild und Bauplan geschrieben hat, die App auch führen; Zugang 1 ist bis Mi 9.12. 11:00 Wien auf Eigenes beschränkt.

---

## Fund 8: Zweige für GainPlate, Puls und Sammelzweige von Zugang 2

Begründung: UEBERGABE Z. 243 sagt „maßgeblich sind nur die [Zweige] in Abschnitt 0“, dort fehlen aber `rszyxa` (GainPlate-Neuaufbau, lebende `Apps/GainPlate/AUFGABEN.md` laut `koordination/STATUS.md` Z. 16), die Puls-Zweige und die Sammelzweige von Zugang 2. Zweige per `git ls-remote` am 6.12. geprüft: `claude/project-thread-rszyxa`, `claude/puls-z1`, `claude/puls-z2`, `claude/zugang2-wiederwert-nah`, `claude/zugang2-habgut-nah`, `claude/zugang2-zutatenklar-nah` bestehen; `claude/zugang2-puls` besteht nicht (nur Rückfall laut `auftraege.md` Z. 17). `Apps/GainPlate/AUFGABEN.md` liegt auf `rszyxa` und `hebc7k`. Keine Entscheidung nötig.

**Alt** (`docs/UEBERGABE.md`, Z. 20, bleibt stehen):
```text
| Kern und alle Apps, gesammelt | `claude/project-thread-hebc7k` (Sammelzweig) |
```

**Neu** (darunter einfügen):
```text
| GainPlate-Neuaufbau (Code und lebende `Apps/GainPlate/AUFGABEN.md`) | `claude/project-thread-rszyxa`; Zugang 1 führt nach `hebc7k` zusammen |
| Sammelzweige von Zugang 2 bis zum gesammelten Zusammenführen durch Zugang 1 (Stand 6.12.) | `claude/zugang2-wiederwert-nah`, `claude/zugang2-habgut-nah`, `claude/zugang2-zutatenklar-nah` (je von `hebc7k`; `koordination/STATUS.md`) |
| Puls des Wächters (nur `[skip ci]`-Commits, nie einmischen) | `claude/puls-z1`, `claude/puls-z2` (Rückfall `claude/zugang2-puls`) |
```

**Alt** (`docs/UEBERGABE.md`, Z. 76 bis 77):
```text
1. **Gemeinsame Aufgabenliste im Code:** `Apps/<Name>/AUFGABEN.md` liegt beim Code der App auf dem Sammelzweig (anders
   als die Abstimmung, die auf `cznay1` liegt), eine Zeile je Paket:
```

**Neu**:
```text
1. **Gemeinsame Aufgabenliste im Code:** `Apps/<Name>/AUFGABEN.md` liegt beim Code der App auf deren Bau-Zweig
   (GainPlate: `rszyxa`, Abschnitt 0; sonst der Sammelzweig) und nicht auf `cznay1`, eine Zeile je Paket:
```

**Alt** (`docs/PORTFOLIO.md`, Z. 9; nur „auf dem Sammelzweig“ nach `AUFGABEN.md` ändert sich, ganze Zeile zum Ersetzen):
```text
**Beschluss des Inhabers 4.12.2026 abends:** Bis etwa 9.12. sind alle Apps außer GainPlate pausiert. GainPlate wird neu aufgebaut mit Cal AI als Leitbild (Weg B, beide Zugänge, Aufgabenliste `Apps/GainPlate/AUFGABEN.md` auf dem Sammelzweig, Fassung 1 = Commit 454eb830, vermerkt in `docs/gainplate-fassungen.md` auf dem Sammelzweig). Danach startet Zugang 2 mit Wiederwert nach derselben Leitbild-Methode, Habgut folgt gestaffelt. Die CI baut bis dahin nur GainPlate (`scripts/aktive_apps.txt` auf dem Sammelzweig, 78d5a94e); der tägliche Wiederwert-TestFlight ist ausgesetzt.
```

**Neu**:
```text
**Beschluss des Inhabers 4.12.2026 abends:** Bis etwa 9.12. sind alle Apps außer GainPlate pausiert. GainPlate wird neu aufgebaut mit Cal AI als Leitbild (Weg B, beide Zugänge, Aufgabenliste `Apps/GainPlate/AUFGABEN.md` auf dem GainPlate-Zweig `claude/project-thread-rszyxa`, Fassung 1 = Commit 454eb830, vermerkt in `docs/gainplate-fassungen.md` auf dem Sammelzweig). Danach startet Zugang 2 mit Wiederwert nach derselben Leitbild-Methode (Handbuch Teil E), Habgut folgt gestaffelt. Die CI baut bis dahin nur GainPlate (`scripts/aktive_apps.txt` auf dem Sammelzweig, 78d5a94e); der tägliche Wiederwert-TestFlight ist ausgesetzt.
```

Nicht ändern: `CLAUDE.md` Z. 21 (Basis `hebc7k` für neue Apps) stimmt weiter.

---

## Fund 9: Aufträge in `auftraege.md` gegen Paketdateien

Begründung: Seit 5.12. 20:10 UTC kommt neue Arbeit nur als Paketdatei (`docs/UEBERGABE.md` Z. 207, `koordination/STATUS.md` Z. 24 bis 25); alle offenen Aufträge sind verschoben (`auftraege.md` Z. 208 bis 228). UEBERGABE Abschnitt 3 Punkt 1 bis 5 beschreibt aber noch den alten Weg. Das Wort für eine Arbeitseinheit wird „Paket“ (wie `koordination/SOLL.md`); Kennungen wie `A-2026-12-05-13` erfüllen SOLL Z. 73 („eindeutig, zum Beispiel …“). Keine Entscheidung nötig. `docs/ERSTER_TAG.md` Z. 43 bleibt: Fragen gehen weiter an `an-ersten-zugang.md` (STATUS Z. 26).

**Alt** (`docs/UEBERGABE.md`, Z. 151, bleibt stehen):
```text
### Steuerung des zweiten Zugangs durch den ersten (Inhaber 4.12.2026 17:03 UTC)
```

**Neu** (darunter einfügen, mit Leerzeile davor und danach):
```text
*Seit 5.12.2026 20:10 UTC (Soll-Konzept):* Neue Arbeit kommt nur noch als Paketdatei in
`koordination/aufgaben/offen/` (Format `koordination/aufgaben/VORLAGE.md`); genommen wird sie durch Verschieben nach
`in-arbeit/` in einem Commit, fertig ist sie in `fertig/` mit Ergebnis, Modell und Prüfer. Die Punkte 1 bis 5 unten
sind Geschichte: `docs/abstimmung/auftraege.md` hält nur noch die Dauerbetrieb-Regeln und die älteren Aufträge.
Das Wort für eine Arbeitseinheit ist „Paket“.
```

**Alt** (`docs/abstimmung/auftraege.md`, Z. 3):
```text
Nur der erste Zugang legt Aufträge an. Jeder Auftrag nennt sein Modell (Regel: `docs/UEBERGABE.md`, „Modell-Regel für beide Zugänge“). Form und Ablauf: `docs/UEBERGABE.md`, Abschnitt 3 „Steuerung des zweiten Zugangs“.
```

**Neu**:
```text
Seit 5.12.2026 20:10 UTC keine neuen Aufträge mehr hier: Neue Arbeit steht als Paketdatei in `koordination/aufgaben/offen/` (Klasse und Modell in der Datei). Diese Datei hält nur noch die Dauerbetrieb-Regeln und die älteren Aufträge (Geschichte).
```

**Alt** (`docs/ERSTER_TAG.md`, Z. 70):
```text
| Auftrag | Block in `docs/abstimmung/auftraege.md`; „Inhaber“ im Auftrag heißt: vom Inhaber angestoßen |
```

**Neu**:
```text
| Paket | Arbeitseinheit als Datei in `koordination/aufgaben/` (offen, in-arbeit, fertig, blockiert), Kennung wie `GP-0003` oder `A-2026-12-05-13`. „Auftrag“ meint die älteren Blöcke in `docs/abstimmung/auftraege.md` (seit 5.12. Geschichte) |
```

**Alt** (`docs/PORTFOLIO.md`, Z. 27):
```text
| Wiederwert (mit Verkaufsklar, Kaufradar) | pausiert bis ca. 9.12., **Pilot** (erste Einreichung) | 4.12. abends (Inhaber) | 2 ab ca. 9.12. | danach Neuaufbau nach Leitbild-Methode durch Zugang 2; marktreif bis 31.12.; Auftrag A-2026-12-04-1 an Zugang 2 offen (nur neue Datei, `docs/UEBERGABE.md` Abschnitt 2) |
```

**Neu**:
```text
| Wiederwert (mit Verkaufsklar, Kaufradar) | pausiert bis ca. 9.12., **Pilot** (erste Einreichung) | 4.12. abends (Inhaber) | 2 ab ca. 9.12. | Neuaufbau nach Leitbild-Methode durch Zugang 2; marktreif bis 31.12.; Vorarbeit geliefert (A-2026-12-05-5, WW-0001), Pakete WW-0002 bis WW-0009 in `koordination/aufgaben/`; Auftrag A-2026-12-04-1 ersetzt |
```

PORTFOLIO Z. 28 (Zutatenklar): Bemerkung wird mit Fund 7e ersetzt (beide Varianten enthalten „Auftrag A-2026-12-04-2 überholt“).

---

## Fund 10: Pull Request oder direkt hochladen

Begründung: `koordination/SOLL.md` Z. 88 verlangt für jedes Paket einen eigenen Zweig und Pull Request; die bestehende Abmachung (`docs/UEBERGABE.md` Z. 104 bis 108) erlaubt Zugang 2 direktes Hochladen auf `cznay1` für Meldungen, Status und ausdrücklich genannte Ergebnis-Dateien. Nach SOLL Z. 188 gilt die Abmachung weiter; Zugang 1 darf Regeln im gemeinsamen Repository ohne Rückfrage festlegen (SOLL Z. 168). Der Vorschlag schreibt die gelebte Trennung fest: Text und Koordination direkt, Code immer per Pull Request. Nach SOLL Z. 189 sollte Zugang 1 diese Abweichung von SOLL Z. 88 im nächsten Bericht an Niels nennen. Keine Entscheidung nötig.

**Alt** (`docs/UEBERGABE.md`, Z. 106 bis 108):
```text
Zugang einmischt. Auf den Sammelzweig lädt er nie direkt hoch. Ausnahmen, die er direkt auf `claude/project-thread-cznay1` schreibt und hochlädt (das geht, am 4.12. erprobt):
`docs/abstimmung/an-ersten-zugang.md` (anhängen) und in `docs/abstimmung/auftraege.md` nur Status und Bericht seines
Auftrags. Eine Ergebnis-Datei direkt auf `cznay1` nur, wenn der Auftrag das ausdrücklich sagt (Beispiel A-2026-12-04-0).
```

**Neu**:
```text
Zugang einmischt. Auf den Sammelzweig lädt er nie direkt hoch. Ausnahmen, die er direkt auf `claude/project-thread-cznay1` schreibt und hochlädt (das geht, am 4.12. erprobt):
`docs/abstimmung/an-ersten-zugang.md` (anhängen), `docs/abstimmung/zugang2-takt.md`, unter `koordination/` sein
Lebenszeichen und die Paketdateien, die er nimmt oder abschließt. Eine Ergebnis-Datei direkt auf `cznay1` nur, wenn
das Paket das ausdrücklich sagt (Beispiel DA-0005). Regel für beide Zugänge (ergänzt `koordination/SOLL.md` „Jedes Paket
… endet als Pull Request“): Text und Koordination (`docs/abstimmung/`, `koordination/`, Berichte) direkt auf `cznay1`;
Code und alles unter `Apps/`, `Packages/`, `proxy/` immer auf eigenem Zweig mit Pull Request.
```

---

## Fund 11: Einstieg zeigt nicht auf `koordination/`

Begründung: `koordination/SOLL.md` Z. 36 und `docs/UEBERGABE.md` Z. 207 verlangen, dass jede Sitzung zuerst `SOLL.md` und `STATUS.md` liest; die Einstiegsseiten nennen sie nicht. Beide Dateien liegen nur auf `cznay1`. Keine Entscheidung nötig. Hinweis: `CLAUDE.md` gibt es auch auf dem Sammelzweig `hebc7k`; dort gleich nachziehen.

**Alt** (`CLAUDE.md`, Z. 37):
```text
Zweiter Zugang (zweites Abo, eigenes Projekt am selben Repo): zuerst `docs/ERSTER_TAG.md`, dann `docs/UEBERGABE.md`. Absprache zwischen den Zugängen nur über `docs/abstimmung/`.
```

**Neu**:
```text
Zweiter Zugang (zweites Abo, eigenes Projekt am selben Repo): zuerst `koordination/SOLL.md` und `koordination/STATUS.md`, dann `docs/ERSTER_TAG.md` und `docs/UEBERGABE.md`. Absprache zwischen den Zugängen über `koordination/` (Pakete, Lebenszeichen) und `docs/abstimmung/` (Meldungen); beides liegt nur auf `claude/project-thread-cznay1`.
```

**Alt** (`docs/BAUHANDBUCH.md`, Z. 47):
```text
Für einen zweiten Zugang gilt die ausführlichere Reihenfolge in `docs/UEBERGABE.md` Abschnitt 4.
```

**Neu**:
```text
Für einen zweiten Zugang gilt die ausführlichere Reihenfolge in `docs/UEBERGABE.md` Abschnitt 4. Jede Sitzung beider
Zugänge liest davor `koordination/SOLL.md` und `koordination/STATUS.md` (nur auf `cznay1`).
```

**Alt** (`docs/UEBERGABE.md`, Z. 248):
```text
Gleiche Reihenfolge wie Handbuch A3, ergänzt um diese Seite und die Rundenliste.
```

**Neu**:
```text
Gleiche Reihenfolge wie Handbuch A3, ergänzt um diese Seite und die Rundenliste. Davor liest jede Sitzung
`koordination/SOLL.md` und `koordination/STATUS.md` (Zweig `cznay1`, Abschnitt „Soll-Konzept“ oben).
```

**Alt** (`docs/ERSTER_TAG.md`, Z. 14):
```text
- Lesereihenfolge: `docs/UEBERGABE.md` Abschnitt 4.
```

**Neu**:
```text
- Jede Sitzung zuerst: `koordination/SOLL.md` und `koordination/STATUS.md` (nur auf `cznay1`). Danach Lesereihenfolge: `docs/UEBERGABE.md` Abschnitt 4.
```

---

## Fund 12: Dauerbetrieb gegen Karten und Klick-Anleitungen

Begründung: Der Dauerbetrieb (Inhaber 5.12. 16:25 UTC, „vor allen anderen Regeln“) macht jede Meldung an den Inhaber zur reinen Information; nur Geld, Recht, Geheimnisse, Einreichen und Handeln in seinem Namen warten (`docs/UEBERGABE.md` Z. 211 bis 215). Die Karten- und Anleitungsregeln (Handbuch Z. 415 ff., 486 bis 499) bleiben als Form gültig, wenn der Inhaber etwas tun soll. Der STATUS-Vermerk (heute Z. 44, im Fund-Bericht Z. 39) ist bereits als „ERLEDIGT“ markiert und ein Protokoll; er bleibt unverändert, weil Vermerke nicht umgeschrieben werden. Keine Entscheidung nötig.

**Alt** (`docs/UEBERGABE.md`, Z. 124):
```text
Weicht das Modell der geplanten Runde ab, meldet Zugang 1 das dem Inhaber gebündelt mit einer Klick-Anleitung.
```

**Neu**:
```text
Weicht das Modell der geplanten Runde ab, meldet Zugang 1 das dem Inhaber gebündelt mit einer Klick-Anleitung, nur als
Information (Dauerbetrieb 5.12.: keine Arbeit wartet darauf).
```

**Alt** (`docs/UEBERGABE.md`, Z. 191):
```text
### Einmalige Einrichtung des zweiten Kontos durch den Inhaber (etwa 20 Minuten)
```

**Neu**:
```text
### Einmalige Einrichtung des zweiten Kontos durch den Inhaber (etwa 20 Minuten; erledigt am 4.12.2026, Geschichte)
```

**Alt** (`docs/BAUHANDBUCH.md`, Z. 415):
```text
- Fragen und Erledigungen für den Inhaber laufen gebündelt über den Durchlauf. Der Durchlauf hat drei Teile
```

**Neu**:
```text
- Seit 5.12.2026 (Dauerbetrieb, „Geltende Entscheidungen“) ist jede Karte nur Information: Keine Arbeit wartet auf
  eine Antwort, außer dem einzelnen Schritt mit Geld, Recht, Geheimnissen, Einreichen oder Handeln in seinem Namen.
  Fragen und Erledigungen für den Inhaber laufen gebündelt über den Durchlauf. Der Durchlauf hat drei Teile
```

**Alt** (`docs/SCHLEIFE.md`, Z. 244 bis 245):
```text
Vorgabe des Inhabers (28.11.): Die Arbeit läuft aus eigener Initiative weiter und stoppt nicht von selbst; er wird
ein- bis zweimal am Tag kurz informiert, was neu dazugekommen ist.
```

**Neu**:
```text
Vorgabe des Inhabers (28.11.): Die Arbeit läuft aus eigener Initiative weiter und stoppt nicht von selbst; er wird
einmal am Tag kurz informiert, was neu dazugekommen ist (Tagesbericht unten; *überholt:* „ein- bis zweimal“). Seit
5.12. ist das nur Information, nichts wartet darauf (Handbuch Teil E, „Dauerbetrieb ohne Inhaber“).
```

---

## Fund 13: Rangfolge kennt `koordination/SOLL.md` nicht

### Entscheidung nötig: Wo steht das Soll-Konzept in der Rangfolge?

Begründung: Die Rangfolge (Handbuch Z. 12 bis 15 und 333 bis 336) nennt `koordination/SOLL.md` und `STATUS.md` nicht. `koordination/SOLL.md` Z. 188 („gilt die Abmachung weiter, bis ich entschieden habe“) ist Niels' eigener Wortlaut; nur er kann ihn aufheben. Variante B schreibt nur den heutigen Zustand fest und darf, falls Niels nicht antwortet, als Zwischenstand eingesetzt werden.

**Alt** (`docs/BAUHANDBUCH.md`, Z. 12 bis 15):
```text
**Rangfolge bei Widerspruch (4.12.2026):** 1. Wort des Inhabers im Moment. 2. Datierte Einträge in Teil E dieses
Handbuchs; ein neuerer Eintrag geht einem älteren vor. 3. `docs/MESSLATTE.md`. 4. Alle übrigen Dateien. Ein Eintrag
„Von: Projekt“ in Teil E geht der Messlatte nur vor, wenn er datiert und neuer als die betroffene Messlatten-Stelle ist;
sonst gilt die Messlatte. Gleiche Regel in Teil E „Vorrang bei Widersprüchen“.
```

**Alt** (`docs/BAUHANDBUCH.md`, Z. 333 bis 336):
```text
Rangfolge (4.12.2026, gilt für alle Dateien): 1. Wort des Inhabers im Moment. 2. Datierte Einträge in diesem Teil E;
ein neuerer geht einem älteren vor. 3. `docs/MESSLATTE.md`. 4. Alle übrigen Dateien (`SCHLEIFE`, `PORTFOLIO`,
`VARIANTEN`, `ERFAHRUNG`, `LEHREN`, `UEBERGABE` und andere). Ein Eintrag „Von: Projekt“ geht der Messlatte nur vor,
wenn er datiert und neuer als die betroffene Messlatten-Stelle ist; sonst gilt die Messlatte. Bekannte Fälle:
```

**Alt** (`koordination/SOLL.md`, Z. 188):
```text
- Ändere keine bestehende Abmachung stillschweigend. Widerspricht ein Soll-Punkt einer Abmachung, gilt die Abmachung weiter, bis ich entschieden habe.
```

- **Variante A: Das Soll-Konzept geht vor.** Nach Z. 15 und nach Z. 336 jeweils einfügen: `Das Soll-Konzept koordination/SOLL.md (Inhaber 5.12.2026) zählt als Wort des Inhabers (Stufe 1) und geht widersprechenden älteren Stellen vor (Entscheidung des Inhabers <Datum>; damit ist der Vorbehalt in SOLL „Grenzen und Ehrlichkeit“ für die bekannten Fälle erledigt). koordination/STATUS.md gibt nur Stand und Ausführung wieder; wo es eine Regel nennt, gilt deren Quelle.` Folge: Funde 2 und 5 sind damit im Sinn ihrer Variante A entschieden; die dort genannten Stellen bekommen „Überholt <Datum>“.
- **Variante B: Das Soll-Konzept ergänzt nur.** Nach Z. 15 und nach Z. 336 jeweils einfügen: `Das Soll-Konzept koordination/SOLL.md (Inhaber 5.12.2026) steht wie ein datierter Eintrag in Teil E (Stufe 2). Widerspricht es einer bestehenden Abmachung, gilt die Abmachung, bis der Inhaber im Einzelfall entschieden hat (SOLL „Grenzen und Ehrlichkeit“); entschiedene Fälle stehen in der Tabelle unten. koordination/STATUS.md gibt nur Stand und Ausführung wieder; wo es eine Regel nennt, gilt deren Quelle.` Folge: Funde 2 und 5 bleiben einzeln zu entscheiden.
- Empfehlung Zugang 2: A, weil der Betrieb seit 5.12. ohnehin dem Soll-Konzept folgt und B jeden weiteren Widerspruch einzeln zu Niels trägt, obwohl er laut Dauerbetrieb nicht Teil des Betriebs sein soll.

### 13b Klarstellung in der Messlatte (ohne Entscheidung)

Begründung: MESSLATTE Z. 197 bis 198 („geht allen älteren Stellen vor, auch … `CLAUDE.md`“) liest sich wie ein Vorrang vor allem; gemeint ist nach der Rangfolge nur der Vorrang vor älteren Stellen der Stufen 3 und 4.

**Alt** (`docs/MESSLATTE.md`, Z. 197 bis 198):
```text
`vorgaben-antwort-2.md`. Diese Regeln gehen allen älteren Stellen vor, auch in `docs/SCHLEIFE.md`,
`docs/ERLEBNIS_KENNZAHLEN.md` und `CLAUDE.md`.
```

**Neu**:
```text
`vorgaben-antwort-2.md`. Diese Regeln gehen allen älteren Stellen vor, auch in `docs/SCHLEIFE.md`,
`docs/ERLEBNIS_KENNZAHLEN.md` und `CLAUDE.md`. Ausgenommen sind das Wort des Inhabers und jüngere datierte Einträge in
Handbuch Teil E (Rangfolge im Kopf von `docs/BAUHANDBUCH.md`).
```
