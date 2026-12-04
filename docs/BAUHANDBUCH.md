# Bauhandbuch: so wird jede weitere App gebaut

Fassung 0.1 vom 4.12.2026 · gepflegt vom Strang „Apps zum Branchenführer optimieren“.
Auftrag des Inhabers (4.12.2026): festschreiben, wie jede künftige App gebaut wird, damit alles Gelernte (Design,
Bedienung, Ablauf, Projektführung) in jede neue App einfließt, auch wenn sie in einem anderen Projekt oder mit einem
zweiten Zugang gebaut wird.

Dieses Handbuch ist die Einstiegsseite. Es wiederholt die Regelwerke nicht, sondern sagt, in welcher Reihenfolge sie
gelten und wo sie stehen. Wer eine App beginnt, liest zuerst diese Seite, dann die verlinkten Dateien des Schritts.

## Wie das Handbuch wächst

- Nach jeder App, die „bereit zum Einreichen“ erreicht: Lehren in `docs/LEHREN.md` nachtragen, dann hier prüfen, ob ein
  Schritt, eine Dauer oder eine Regel sich ändert. Datum und App in der Tabelle „Stand“ unten eintragen.
- Nach den ersten Umsätzen: Schritte nach Wirkung auf Kauf und Bindung neu gewichten (Zahlen aus dem Store, keine
  Vermutungen).
- Erwartung: nach drei Apps brauchbar, nach zehn ausgereift. Bis dahin steht bei jedem Punkt, ob er **fest** (an einer
  App bewiesen) oder **vorläufig** (Annahme) ist.
- Zahlen stehen hier nur mit Quelle (Datei oder Messung). Ohne Quelle keine Zahl (Messlatte Nr. 38).

## Lesereihenfolge für einen neuen Strang oder einen zweiten Zugang

1. `CLAUDE.md` (Aufbau des Repos, Grundregeln)
2. diese Seite
3. `docs/LEHREN.md` (was an GainPlate gelernt wurde)
4. `docs/SCHLEIFE.md` und `docs/MESSLATTE.md` (Ablauf und Maßstab)
5. `docs/design/PREMIUM_LEITFADEN.md` und `docs/design/VORBILDER.md`
6. `docs/NEUE_APP_HINZUFUEGEN.md`, `docs/VARIANTEN.md`, `docs/PORTFOLIO.md`
7. Steckbrief und Soll der eigenen App: `Apps/<Name>/APP.md`, `Apps/<Name>/SOLL.md`

Alles, was eine App braucht, steht im Repo. Gedächtnis eines Projekts ist nur Abkürzung, nie die einzige Quelle. Was
nur im Gedächtnis steht und für andere Apps gilt, gehört hierher oder in `docs/LEHREN.md`.

## Der Weg einer App in zwölf Schritten

| Nr. | Schritt | Ergebnis | Regelwerk | Stand |
|---|---|---|---|---|
| 1 | Nische prüfen | Markt, Lücke, Risiko, grobe Kosten; Ja oder Nein des Inhabers | `docs/branche/`, `docs/NACHSCHUB.md` | fest |
| 2 | Konkurrenz erfassen | Funktions- und Menükarte des Marktführers und zweier Mitbewerber aus öffentlichen Quellen, Filmliste nur für die Lücken | `/mnt/project-files/konkurrenz-erfassen/` (Programm `qa/konkurrenz/karte.py`) | vorläufig |
| 3 | Soll-Konzept | Pflicht-Funktionen, drei eigene Akzente, Vermeiden-Liste, Datenblatt | `docs/SOLL_VORLAGE.md`, Kaskaden-Prinzip (Messlatte Nr. 41) | fest |
| 4 | Bezahlmodell und Tagesgrenze | Test, freie Wege, Grenze so, dass kein Abo ins Minus geht | `docs/PREISE.md`, Lehren Abschnitt 3 | fest |
| 5 | Bauen | Kern übernehmen, Rezept, app-eigene Seiten, eigene Aufbau-Variante | `docs/NEUE_APP_HINZUFUEGEN.md`, `docs/VARIANTEN.md` | fest |
| 6 | Design | 30-Fragen-Abnahme, eigener Akzent, ein Signatur-Moment | `docs/design/PREMIUM_LEITFADEN.md` | fest |
| 7 | KI-Messung | drei getrennte Fotosätze, Randfälle, Kosten je Foto | Lehren Abschnitt 2, `docs/qualitaet/` | fest |
| 8 | Prüfer und Gegenlesen | unabhängiger Prüfer mit eingefrorenen Kriterien, zweites Modell liest gegen | `docs/MESSLATTE.md`, `docs/qualitaet/gegenlesen/` | fest |
| 9 | Store-Auftritt | Texte DE und EN, Bilder, Datenschutz-Etikett, Altersfreigabe; Datenschutzseite stimmt mit dem Code überein | `docs/EINREICHEN.md`, `Apps/<Name>/STORE.md` | vorläufig |
| 10 | Test am iPhone | Prüfliste, Kauf im Testmodus, Rückmeldung des Inhabers | TestFlight-Prüfliste GainPlate | vorläufig |
| 11 | Freigabe | Freigaberegel der Messlatte (Fassung 3.1 Nr. 11) und Ja des Inhabers | `docs/MESSLATTE.md` | fest |
| 12 | Start und Pflege | Zahlen, Bewertungen, Abstürze; Updates im festen Takt | `docs/PRODUKTIONSSTRASSE.md` | vorläufig |

Schritte 1 bis 4 brauchen keinen Bau-Rechner und laufen für mehrere Apps gleichzeitig. Ab Schritt 5 gilt: höchstens
so viele Apps im Bau, wie Bau-Rechner und Kontingent ohne Stopp tragen.

## Feste Regeln, die für jede App gelten

- Nutzerdaten nur auf dem iPhone. Übertragen wird nur, was im Datenblatt der App steht. Ausnahmen entscheidet nur der
  Inhaber.
- Ehrliche Bezahlseite, keine erfundenen Nutzerzahlen, Bewertungen oder Auszeichnungen, kein Genauigkeits-Versprechen.
- Jede App hat eigenen Nutzen und eigene Aufbau-Variante (Apple-Regel 4.3). Höchstens zwei Einreichungen je Woche.
- Der gemeinsame Kern wird von App-Strängen nicht geändert. Wünsche an den Kern gehen gesammelt an den Strang, der ihn
  führt.
- Schutz nach Wirkung, nicht nach Namen (Messlatte Nr. 42): Was wie Abnehmen wirkt, wird wie Abnehmen geschützt.
- Jede Zahl in der App hat eine Quelle in einer Datei. Tabellen werden aus der Quelle erzeugt, nicht getippt.
- Geld, Verträge, Recht, Geheimnisse und das Einreichen bleiben beim Inhaber. Fragen an ihn laufen gebündelt über den
  Durchlauf (Fragebogen), jede Karte mit Empfehlung, Link und Klick-Anleitung.
- Zeit und Kosten zuerst messen: je Runde den größten Zeitfresser beseitigen (`docs/SCHLEIFE.md`).

## Was der Inhaber je App tut

Auftakt (Vorlage, Name, Preis), gezielt filmen nach Filmliste, Richtung ankreuzen, Testfassung am iPhone prüfen,
Rechtliches und Preise bestätigen, Ja zum Einreichen und zum Veröffentlichen. Zeiten und Kalender stehen im
Portfolio-Plan des Projekts; hier werden sie nachgetragen, sobald sie an drei Apps gemessen sind.

## Noch nicht entschieden (Stand 4.12.2026)

- Schmaler erster Stand (Kernfunktion in Marktführer-Qualität, Rest als Update im Zwei-Wochen-Takt) statt vollem Umfang
  vor dem Start. Liegt dem Inhaber im Durchlauf 6 vor. Bis dahin gilt für den Kalorienzähler der volle Umfang.
- Wie Lehren zwischen zwei getrennten Projekten laufen (zweiter Zugang): nur über Dateien im Repo, siehe
  Lesereihenfolge.

## Stand

| Datum | App | Was sich am Handbuch geändert hat |
|---|---|---|
| 2026-12-04 | GainPlate (im Bau) | erste Fassung aus `docs/LEHREN.md`, `docs/SCHLEIFE.md` und dem Portfolio-Plan |
