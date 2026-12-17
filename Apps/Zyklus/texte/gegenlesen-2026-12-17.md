# Calendula – Übersetzungen gegengelesen (17.12.2026)

Geprüft: alle 326 Texte in fr, es, it, pt (PT-PT), nl, pl gegen DE/EN aus `de_en.py`.
Korrigiert nur in `uebersetzt.json` (Werte), danach `gen_strings.py` + `check_strings.py` → „Übersetzungen OK“.
Gesamt: 63 Korrekturen. Platzhalter alle erhalten, keine " im Text. Anrede überall einheitlich informell
(tu / tú / tu / tu / je / ty, weibliche Formen wo die Sprache sie verlangt). Keine Verhütungs- oder Diagnose-Versprechen gefunden.
Fachbegriffe (Eisprung, fruchtbare Tage, Lutealphase, Basaltemperatur, LH-Test, Schmierblutung, Frauenärztin) stimmen in allen Sprachen.

## Französisch – 10
- q.goal.title: „Pourquoi veux-tu utiliser Calendula ?“ (= *warum*) → „Que veux-tu faire avec Calendula ?“
- today.late / phase.late(.d): „plus tard qu’estimé“ (holprig) → „plus tard que prévu“
- ruler.a11y.*: „Règle du cycle“ (règles = Periode, missverständlich) → „Réglette du cycle“
- report.footer: Bezug auf „Prévisions“ (Mehrzahl) → „elles ne conviennent pas à la contraception“
- tile.phase.none „Aucunes règles notées…“ → „Pas encore de règles notées“; report.spread → „Du cycle le plus court au plus long“; entry.keepEditing „Continuer“ → „Continuer à modifier“

## Spanisch – 7
- ruler.a11y.*: „Regla del ciclo“ (regla = Periode!) → „Escala del ciclo“
- paywall.b.patterns: „alrededor de tu periodo“ (sonst überall „regla“) → „Patrones en torno a tu regla“
- report.footer: „no apto“ → „no aptas“ (bezieht sich auf „Previsiones“)
- today.entries / today.entries.none / cal.upcoming.none: „anotaciones/anotado“ → „registros/registrado“ (einheitlich mit „Registrar“)

## Italienisch – 15
- q.welcome.sub, paywall.b.log: „registra ciclo“ (sollte Periode sein) → „registra mestruazioni“
- cal.upcoming.start: „Inizio del ciclo“ → „Inizio delle mestruazioni“; hist.gap: „manca un ciclo“ → „mancano delle mestruazioni non registrate“
- today.late / phase.late(.d): „più tardi della stima“ → „più tardi del previsto“
- me.report: „Rapporto“ → „Report“ (sonst überall „Report“); paywall.b.patterns einheitlich „intorno alle mestruazioni“
- entry.no.flow + entry.tristate.hint: „nessun sanguinamento“ → „nessun flusso“ (passt zu „Flusso“, kürzer)
- phase.fertile.d: „più perdite sono normali“ → „è comune avere più perdite“; „annotato/annotazioni“ → „registrato/registrazioni“ an 3 Stellen

## Portugiesisch (PT-PT) – 4
- me.rem.period / rem.period.title: „dentro de 2 dias“ → „daqui a 2 dias“ (europ. üblich, wie today.inAbout)
- paywall.b.patterns: „à volta do período“ → „à volta da menstruação“
- report.footer: „não adequado“ → „não adequadas“ (Previsões)

## Niederländisch – 6
- hist.patterns.locked: „Hoe vaak, over je laatste cycli, met Premium“ (wörtlich aus EN) → „Frequenties over je laatste cycli met Premium“
- plan.s1.d: „voeg haar toe“ → „voeg die toe“; me.report „Verslag“ → „Rapport“ (einheitlich); report.format „Vorm“ → „Formaat“
- today.entries „Laatste notities“ → „Laatste invoer“; cal.upcoming.none „genoteerd“ → „ingevoerd“

## Polnisch – 21
- Mehrzahl bei %d: report.preview.more „i jeszcze %d cykli“ (falsch bei 2–4, 22…) → „… i więcej cykli: %d“;
  report.preview.pdf „%d cykli z …“ → „Cykle (%d): …“. Übrige %d-Stellen geprüft: „%d dni“ und Genitiv nach „z/w … z“ („z %d cykli“, „z %d okresów“) sind korrekt.
- „Szacunek“ (heißt auch *Respekt*) als „geschätzt“ → „Szacunkowo / szacunkowa / Wartość szacunkowa“ (note.estimate, q.welcome.b2, rem.*.body, cal.day.estimate, me.display.note, today.reason.few)
- Einheitlich „okres“ statt Wechsel mit „miesiączka“ (6 Stellen, z. B. cal.upcoming.start, hist.gap, hist.bar.a11y)
- q.goal.title „używać Calendula“ (falscher Fall) → „używać aplikacji Calendula“; report.subtitle → „w aplikacji Calendula“
- entry.note.placeholder „Zapisz coś“ (= Speichern) → „Napisz coś“; sym.pillTaken „tabletka wzięta“ → „tabletka przyjęta“

## Offene Zweifel
- **today.late („%d Tage später als geschätzt“) kann bei 1 Tag erscheinen** (`lateDays > 0`, Ruler.swift:148): dann „1 Tage“ / „1 days“ / „1 jours“ usw. – betrifft auch DE/EN, daher nur gemeldet, nicht geändert. Polnisch umgeht es schon („Później niż szacowano (dni: %d)“). Vorschlag: eigener Text für 1 Tag oder Stringsdict.
- Gleiches gilt theoretisch für „%d dni“ in PL bei genau 1 (z. B. report.preview.csv); in der Praxis selten.
- Länge: today.first.button (auch als Titel der Navigationsleiste) ist in fr/it/pt/nl 26–28 Zeichen (DE 24, EN 15) – kann in der schmalen Titelzeile abgeschnitten werden. arc.next it „prossime mestruazioni“ (21) / nl „volgende menstruatie“ (20) am Zyklusbogen prüfen, sobald Bildschirmfotos vorliegen.
- fr report.format.pdf „PDF pour ta gynéco“ ist umgangssprachlich (passt zur Du-Anrede), bewusst gelassen.
- „Spotting“ in fr/it/pt/nl ist in Zyklus-Apps dieser Länder üblich; gelassen.
- pl Frauenärztin als „ginekolog“ (männliche Grundform, im Polnischen üblich); hist.varying.note nutzt „ginekolożka“ – bewusst nicht vereinheitlicht.
