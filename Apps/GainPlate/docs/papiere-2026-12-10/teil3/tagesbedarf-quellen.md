# Tagesbedarf in GainPlate: was der Code rechnet und was die Quellen dazu sagen

Stand: 10.12.2026. Code gelesen auf `origin/claude/gp-0342-schutz` (mit `git show`, nichts geändert).

**Wichtig vorab: Kein Original-Volltext konnte geöffnet werden.** Die Arbeitsumgebung sperrt die Seiten:
- `curl` auf www.fao.org und pubmed.ncbi.nlm.nih.gov: vom Netzwerk abgelehnt (HTTP 403, „host not allowed“).
- `WebFetch` auf www.fao.org und efsa.onlinelibrary.wiley.com: Name nicht auflösbar (außerhalb der erlaubten Seiten).
- Danach keine weiteren Seiten versucht (Vorgabe der Umgebung). DGE-Seite und Mifflin-Volltext darum gar nicht geöffnet.
- Nur die Websuche lief. Sie liefert Trefferlisten und kurze Zusammenfassungen, also **keine** Belege im Sinne des Auftrags.

Damit die Quellen gelesen werden können, müssen diese Seiten in den Netzwerk-Einstellungen der Sitzung freigegeben werden:
`www.fao.org`, `efsa.onlinelibrary.wiley.com` (oder `www.efsa.europa.eu`), `www.dge.de`, `pubmed.ncbi.nlm.nih.gov`,
`pmc.ncbi.nlm.nih.gov`, `ajcn.nutrition.org` / `www.sciencedirect.com` (Mifflin 1990, vermutlich bezahlpflichtig).

---

## 1. Was der Code wirklich rechnet (mit Fundstelle)

### Grundumsatz (BMR)
`Apps/GainPlate/Sources/Plan.swift:124–132`, Kommentar „Grundumsatz nach Mifflin-St Jeor“:

```
base = 10 × Gewicht(kg) + 6,25 × Größe(cm) − 5 × Alter(Jahre)
männlich: base + 5
weiblich: base − 161
divers ("other"): base − 78
```
Alter: mindestens 18 (`Plan.swift:144`, `max(18, …)`). Ohne Antwort zum Geschlecht gilt „divers“ (`Plan.swift:142`).
Antwort-Text im Fragebogen: „Divers oder keine Angabe“ (`de.lproj/Localizable.strings:34`; Fragen in `Recipe.swift:195–199`
und `NewQuestionnaire.swift:205–209`).

**−78 ist genau der Mittelwert der beiden Konstanten** ((+5 + −161) / 2 = −78). Divers = Mittel aus Mann- und Frau-Formel.
Im Code steht dafür keine Quelle.

### Aktivitätsfaktor (Alltag)
`Plan.swift:173–179`:

| Antwort | Text im Fragebogen (DE) | Faktor |
|---|---|---|
| `low` | „Wenig aktiv“ – „Viel Sitzen, meist unter 5.000 Schritte am Tag“ | **1,35** |
| `medium` (und jede fehlende/andere Antwort, `default`) | „Etwas aktiv“ – „Etwa 5.000 bis 7.500 Schritte …“ | **1,5** |
| `high` | „Aktiv“ – „Etwa 7.500 bis 10.000 Schritte oder viel auf den Beinen“ | **1,7** |
| `veryHigh` | „Sehr aktiv“ – „Über 10.000 Schritte, harte körperliche Arbeit oder Leistungssport“ | **1,85** |

(Texte: `Localizable.strings:42–50` und `4376–4380`; Schrittgrenzen dort „nach Tudor-Locke und Bassett 2004“.)

**Die Annahme 1,4 / 1,6 / 1,8 + 0,3 stimmt nicht.** Der Code hat 1,35 / 1,5 / 1,7 / 1,85.

### Zuschlag für Training
`Plan.swift:180–181`:
```
training = Antwort "trainingDays" (Werte "0", "2", "4", "6"); ohne Antwort 3
Faktor = Aktivität + 0,05, wenn training ≥ 4, sonst + 0
```
Antworten: „Gar nicht“ = 0, „1 bis 2 Mal“ = 2, „3 bis 4 Mal“ = 4, „5 Mal oder öfter“ = 6 (`Recipe.swift:236–243`,
`Localizable.strings:51–55`). Also: **+0,05 ab „3 bis 4 Mal“**, sonst nichts. Höchster möglicher Faktor: 1,85 + 0,05 = **1,90**.
Es gibt keinen Zuschlag von 0,3.

Erhalt = BMR × Faktor (`Plan.swift:201`; ebenso `GoalModes.swift:304–306` `maintenanceKcal` und `Expenditure.swift:74`).

### Weitere Stellen, die den Bedarf ändern
- **Trainingstag-Zuschlag in kcal** (`Plan.swift:37–41`, `GoalModes.swift:526–560` `TrainingBudget`): nur, wenn die Person
  selbst Trainingstage und einen Betrag einstellt (`GoalFineTuneView.swift:177`). Kein Wert ab Werk; die 250 kcal in
  `ScreenshotSupport.swift:127` sind nur für Bildschirmfotos.
- **Schritte statt Fragebogen** (`PlanOptions.swift:95–103`, Schalter ab Werk aus, nie im Schutzfall):
  unter 5.000 → 1,35; unter 7.500 → 1,5; unter 10.000 → 1,65; unter 12.500 → 1,75; darüber → 1,85.
  Achtung: hier 1,65 statt 1,7 für 7.500–10.000 Schritte – weicht von der Fragebogen-Stufe „Aktiv“ (1,7) ab.
- **Untergrenze** `KcalFloor` (`GoalModes.swift:218–239`): BMR × 1,2 (Standard), 1,35 oder 1,5; dazu feste Grenze je
  Geschlecht `LoseRules.absoluteFloor` (`GoalModes.swift:141–147`): Frau 1.200, Mann 1.500, divers **1.350** (Mitte;
  Kommentar „Prüfer-Empfehlung 3.12.2026“).
- **Verbrauch aus Daten** (`Expenditure.swift`): sobald Waage und Tagebuch genug Daten liefern, ersetzt der gemessene
  Verbrauch die Formel (`GoalModes.swift:303`).
- `P8Questionnaire.adjust` (`P8Questionnaire.swift:52–68`): ändert **nicht** die Kalorien, nur Fett (Ausdauer 25 % statt 28 %)
  und Eiweiß (±0,2 g/kg).
- `Z2Science.swift:46–55`: nennt als Quelle nur „Mifflin-St Jeor“; `NumberSources.swift` hat keinen Eintrag zu BMR oder
  Aktivitätsfaktoren. In `SOLL.md:238` und `:775` steht „Mifflin u. a., Am J Clin Nutr 1990“.
  **Für die Aktivitätsfaktoren und für „divers“ steht im ganzen App-Ordner keine Quelle.**

---

## 2. Original-Quellen: was gelesen werden konnte

| Quelle | Stand des Lesens |
|---|---|
| Mifflin MD, St Jeor ST et al. 1990, Am J Clin Nutr 51:241–247 | **Volltext nicht geöffnet**, auch Abstract nicht (PubMed gesperrt). |
| FAO/WHO/UNU 2001 (veröff. 2004), Human energy requirements, Kap. 5 / Tabelle 5.1 | **Volltext nicht geöffnet** (fao.org gesperrt). Die Websuche bestätigte nur, dass Kapitel 5 auf `fao.org/4/y5686e/y5686e07.htm` liegt und Lebensstil-Gruppen wie „Sedentary or light activity lifestyle“ nennt; die PAL-Spannen selbst zeigte sie nicht. |
| D-A-CH / DGE Referenzwerte Energie (PAL-Tabelle) | **Volltext nicht geöffnet** (nicht versucht, nachdem zwei Seiten gesperrt waren). |
| EFSA NDA Panel 2013, DRVs for energy, EFSA Journal 11(1):3005 | **Volltext nicht geöffnet** (Wiley gesperrt). |

Darum hier **kein Zitat, keine Seitenzahl, keine Tabellennummer als Beleg**. Was ich über diese Quellen aus dem Gedächtnis
weiß (z. B. FAO-Spannen für PAL, EFSA-PAL-Stufen, Mifflin-Konstanten), ist bewusst nicht als Beleg eingetragen und muss am
Original geprüft werden.

Einziges, das gegengeprüft werden kann, ohne die Quelle zu lesen: die Code-Formel entspricht der allgemein so zitierten
Mifflin-Form (10 / 6,25 / 5 / +5 / −161). Ob genau so im Original (Koeffizienten, Rundung, Einheiten) – **nicht am Original
geprüft**.

---

## 3. Geschlecht „divers“: was veröffentlichte Quellen empfehlen

**Keine belastbare Empfehlung gefunden** – und kein Volltext gelesen. Die Websuche (nur Trefferliste mit Kurzfassung) zeigte:
- ein Protokoll für eine systematische Übersicht, JMIR Research Protocols 2026, e82482
  (`researchprotocols.org/2026/1/e82482`): Laut Suchzusammenfassung fragt es, ob Formeln mit zwei Geschlechtern auf
  intergeschlechtliche und trans Personen übertragbar sind; **Ergebnisse gibt es noch nicht**.
- eine Übersicht zur Ernährung von trans und nicht-binären Personen (PMC5867535): Laut Suchzusammenfassung berücksichtigen
  die üblichen Formeln diese Gruppe nicht, Fachleute greifen auf Standardformeln zurück.
Beide **nicht geöffnet** – nur Suchtreffer, kein Beleg. Für „Mittelwert aus Mann und Frau“, „Geburtsgeschlecht“,
„Hormonstatus“ oder „eigene Wahl“ habe ich **keine Fundstelle gelesen**.

---

## 4. Ergebnis-Tabelle

| Unser Wert | Quelle | Fundstelle | Bewertung |
|---|---|---|---|
| BMR = 10·kg + 6,25·cm − 5·Jahre, +5 Mann / −161 Frau (`Plan.swift:126–129`) | Mifflin et al. 1990 | nicht gelesen | **nicht belegbar** (Original nicht geöffnet) |
| divers = −78 (Mittel) (`Plan.swift:130`) | keine | – | **nicht belegbar** |
| Faktor „Wenig aktiv“ 1,35 (`Plan.swift:175`) | FAO/WHO/UNU, D-A-CH, EFSA | nicht gelesen | **nicht belegbar** |
| Faktor „Etwas aktiv“ 1,5 (`Plan.swift:178`) | dto. | nicht gelesen | **nicht belegbar** |
| Faktor „Aktiv“ 1,7 (`Plan.swift:176`) | dto. | nicht gelesen | **nicht belegbar** |
| Faktor „Sehr aktiv“ 1,85 (`Plan.swift:177`) | dto. | nicht gelesen | **nicht belegbar** |
| +0,05 ab 3–4 Trainings/Woche (`Plan.swift:181`) | keine | – | **nicht belegbar** (wohl eigene Festlegung) |
| Schritte 7.500–10.000 → 1,65 (`PlanOptions.swift:99`) | keine | – | **weicht intern ab** von Fragebogen „Aktiv“ = 1,7 |
| Untergrenze BMR × 1,2 / 1,35 / 1,5 (`GoalModes.swift:225–227`) | keine im Code | – | nicht Teil dieses Auftrags, ebenfalls ohne Quelle |
| Feste Untergrenze divers 1.350 (`GoalModes.swift:146`) | „Prüfer-Empfehlung 3.12.2026“ (intern) | – | **nicht belegbar** (Mittelwert, eigene Festlegung) |

### Vorschläge
1. **Quellen erst lesen, dann entscheiden.** Netz für die oben genannten Seiten freigeben lassen und FAO Kapitel 5
   (Tabelle 5.1), EFSA 2013 (PAL-Abschnitt), DGE-Referenzwerte Energie und Mifflin 1990 (mindestens Abstract) wörtlich lesen.
   Bis dahin in der App nur „Mifflin-St Jeor“ als Quelle nennen (wie jetzt), keine Behauptung „nach FAO/EFSA“.
2. **Faktoren:** Nach dem Lesen entweder die Werte an die gelesene Tabelle angleichen (eine Quelle wählen, die zu den
   Antworttexten passt) oder sie offen als eigene Festlegung kennzeichnen und in `NumberSources.swift` mit Begründung
   eintragen. Nicht aus dem Gedächtnis auf 1,4/1,6/1,8 umstellen.
3. **+0,05 Trainingszuschlag:** als eigene Festlegung kennzeichnen oder durch eine gelesene Quelle ersetzen.
4. **Schritte-Stufe 1,65 vs. 1,7:** angleichen (gleiche Grenze 7.500–10.000 → gleicher Faktor) oder den Unterschied
   begründen; sonst ändert der Schritte-Schalter den Bedarf ohne erkennbaren Grund um rund 3 %.
5. **divers −78 und 1.350 kcal:** Mittelwert ist nachvollziehbar, aber ohne gelesene Quelle. Im Text der App ehrlich
   sagen („Mittelwert aus den Formeln für Männer und Frauen, eigene Festlegung“) und ggf. anbieten, die Formel für Mann
   oder Frau zu wählen. Eine Quelle dafür habe ich nicht gefunden.

### Nicht geöffnete Volltexte (vollständige Liste)
- Mifflin MD, St Jeor ST et al. 1990, Am J Clin Nutr 51:241–247 (auch Abstract nicht).
- FAO/WHO/UNU, Human energy requirements, Food and Nutrition Technical Report Series 1, Rom 2004 (Kapitel 5, Tabelle 5.1).
- DGE / ÖGE / SGE, D-A-CH-Referenzwerte für die Nährstoffzufuhr, Abschnitt Energie (PAL-Tabelle).
- EFSA NDA Panel, Scientific Opinion on Dietary Reference Values for energy, EFSA Journal 2013;11(1):3005.
- JMIR Res Protoc 2026, e82482, und PMC5867535 (nur Suchtreffer).
