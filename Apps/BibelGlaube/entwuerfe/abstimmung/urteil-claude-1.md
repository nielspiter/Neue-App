# Design-Prüfung „Bibel & Glaube“ – Urteil (blind, Claude)

Geprüft: `bibel-1.jpg` … `bibel-7.jpg`, `bibel-grau-1.jpg`, `bibel-grau-2.jpg`. Keine anderen Dateien gelesen.

**Wichtige Vorbemerkung zur Zählung „Abstand sichtbar“:** M ist in denselben Farben (Hellblau/Indigo) und Schriften
(Literata/Grotesk) nachgezeichnet wie die Entwürfe. Im Bild sind **Farbwelt und Schrift also bei allen Varianten gleich wie M**.
Ich zähle sie trotzdem als „anders“, weil der echte Marktführer schwarz-weiß mit eigener Groteskschrift auftritt. In Klammern steht
der **strenge Wert nur aus dem Bild** (ohne Farbe/Schrift). Wer streng zählt, muss alle 4 übrigen Punkte (Formen, Symbole,
Startanordnung, Wortwahl) treffen – das schaffen nur wenige Varianten (markiert in den Tabellen).

Gewichte: A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %. Summe = gewichteter Schnitt (max 5).
Spalten: A Hauptaufgabe · B lesbar · C ehrlich · D vertrauter Ablauf · E eigenständig · F baubar/robust.

---

## Bildschirm 1 – Startseite „Heute“

M: Avatar, Bildkarte „Vers des Tages“ mit Verlauf, Aktionsleiste, zwei Kacheln „Geführte Schrift/Gebet“, Plankarte, Freunde-Meldung, 5 Reiter.

| Var. | A | B | C | D | E | F | Summe | Sichtbar x/6 | Aufbau x/6 | KI-Muster | besteht |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A (großes Datum „14“, Vers mit Randlinie, Plan als Abhakliste, Weiterlesen-Leiste) | 4 | 4 | 5 | 4 | 4 | 4 | **4,15** | 5 (3) | 4 | 0 | ja |
| B (Reiter oben, dunkler Block „Weiter bei Psalm 23 – Jetzt lesen“, große 6) | 5 | 4 | 4 | 3 | 4 | 3 | **4,05** | 6 (4) | 6 | 0–1 | ja |
| C (Tageslauf Morgens/Tagsüber/Abends als Zeitleiste, mittiger Lesen-Knopf) | 5 | 4 | 5 | 3 | 5 | 4 | **4,50** | 6 (4) | 6 | 0 | **ja** |
| D (Titel „Heute“ + grauer Datums-Untertitel, Vers kursiv mittig, Plankarte mit Balken + Lesen, Symbolzeilen) | 5 | 5 | 5 | 5 | 3 | 4 | **4,50** | 4 (2) | 2 | 1 (Titel + grauer Untertitel) | **nein** (Aufbau: Vers oben → Plan mit Balken → Liste, 5 Reiter = wie M) |

**Platz 1: C (4,50).** D hat dieselbe Summe, fällt aber durch den Aufbau-Abstand (Grundgerüst = M ohne Bild).
Verbesserungen für C:
1. Der Tagesvers ist zu lang für den Platz „Morgens“ – auf 3 Zeilen kürzen mit „weiterlesen“, damit „Tagsüber/Abends“ ohne Wischen sichtbar sind (kleine iPhones, große Schrift).
2. Die Serie („6 Tage in Folge“) steht nur winzig unter dem Gebet – sichtbar, aber ruhig an einer festen Stelle zeigen (Gold laut Stil genau dafür).
3. Den Knopf „Psalm 23 lesen“ und den mittigen „Lesen“-Knopf klar trennen (einer = heutiger Plan, einer = letzte Stelle), sonst rätseln Nutzer, was der Unterschied ist.

---

## Bildschirm 2 – Lesen mit markiertem Vers

M: Fließtext, V.14 gelb, V.16 gestrichelt unterstrichen, unteres Blatt mit Farbpunkten + 6 Aktionen.

| Var. | A | B | C | D | E | F | Summe | Sichtbar x/6 | Aufbau x/6 | KI-Muster | besteht |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A (ein Vers je Block, Seitenleiste rechts mit Farben + Symbolen, Randnotiz kursiv) | 4 | 4 | 5 | 3 | 5 | 3 | **4,15** | 5 (3) | 4 | 0 | ja |
| B (Text abgedunkelt, Vers groß zitiert, große Farbflächen, Liste „Mit diesem Vers“) | 4 | 5 | 5 | 3 | 4 | 5 | **4,35** | 5 (3) | 5 | 0 | **ja** |
| C (Fließtext, V.16 mit Indigo-Randstrich, Werkzeugleiste direkt unter dem Vers, Kapitel-Blättern unten) | 5 | 5 | 5 | 4 | 3 | 4 | **4,40** | 4 (2) | 2 | 0 | **nein** (Aufbau zu nah an M) |
| D (Blocksatz, V.16 unterstrichen, feste Werkzeugleiste über den Reitern) | 4 | 3 | 5 | 5 | 2 | 3 | **3,55** | 3 (1) | 1 | 0 | nein |

**Platz 1: B (4,35).** C ist für den Alltag fast das Beste, ist aber im Aufbau M (Leiste bei der Stelle statt unten, sonst gleich). D: Blocksatz reißt große Lücken („Und  wie  Mose  in“) – schlecht für ältere Leser und für 8 Sprachen.
Verbesserungen für B:
1. Das Blatt nur halbhoch öffnen: Der Leser verliert sonst den Zusammenhang (Text oben ist fast unlesbar abgedunkelt).
2. Farbe antippen = sofort markiert und Blatt zu (ein Tipp statt zwei) – die häufigste Handlung muss am schnellsten sein.
3. Die Randnotiz-Idee aus A übernehmen: gespeicherte Notizen im Text sichtbar machen, nicht nur ein kleines Symbol.

---

## Bildschirm 3 – Stelle wählen

M: Bücherliste mit AT/NT-Umschalter, Johannes klappt auf, Kapitelgitter 5 Spalten.

| Var. | A | B | C | D | E | F | Summe | Sichtbar x/6 | Aufbau x/6 | KI-Muster | besteht |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A (zuletzt-Chips oben, zwei Spalten: Bücher links, Kapitel rechts) | 5 | 4 | 5 | 4 | 4 | 3 | **4,30** | 5 (3) | 4 | 0 | ja |
| B (sofort Kapitel des aktuellen Buchs, Chips, „Anderes Buch wählen“) | 4 | 4 | 5 | 4 | 3 | 4 | **3,95** | 5 (3) | 5 | 0 | ja |
| C („Wohin?“ Eingabefeld „Joh 3“, Kurzformen-Hinweis, Treffer, Zuletzt, „Oder blättern“) | 5 | 4 | 5 | 3 | 5 | 3 | **4,40** | 6 (4) | 6 | 0 | **ja** |
| D (Bücher als farbige Kürzel-Kacheln nach Gattung mit Legende) | 3 | 3 | 4 | 2 | 5 | 2 | **3,35** | 6 (4) | 6 | 0 | ja |

**Platz 1: C (4,40)**, knapp vor A.
Verbesserungen für C:
1. Kurzformen müssen in allen 8 Sprachen funktionieren („Joh“, „Jn“, „Ин“) – sonst bricht die Hauptfunktion; mit Tests absichern.
2. Für Ältere, die nicht tippen wollen, „Oder blättern“ höher holen bzw. das Zwei-Spalten-Blättern aus A dahinter legen.
3. Ein Treffer „Johannes 3,16 – Vers“ sollte den Versanfang zeigen, damit man sicher ist, das Richtige zu öffnen.

D-Hinweis: Gold für Gattungen verstößt gegen den eigenen Stil („Gold nur für Serie/Markierung“); Kürzel wie „Phlm“, „1Th“ sind für Laien schwer.

---

## Bildschirm 4 – Menüleiste

M: 5 Reiter Start · Bibel · Pläne · Entdecken · Mehr.

| Var. | A | B | C | D | E | F | Summe | Sichtbar x/6 | Aufbau x/6 | KI-Muster | besteht |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A (nur 3 Plätze: Heute · großer Lesen-Knopf · Ich) | 5 | 5 | 5 | 3 | 4 | 5 | **4,60** | 6 (4) | 5 | 0 | **ja** |
| B (5 Reiter, eigene Namen, Strich über aktivem Platz) | 4 | 4 | 5 | 5 | 2 | 4 | **3,85** | 4 (2) | 1 | 0 | nein |
| C (5 Reiter, Lesebändchen am aktiven Platz, Weiterlesen-Streifen) | 5 | 4 | 5 | 5 | 3 | 3 | **4,20** | 5 (3) | 2 | 0 | nein |
| D (keine Leiste, Menü klappt links auf) | 2 | 4 | 4 | 1 | 4 | 4 | **3,20** | 6 (4) | 6 | 0 | ja |

Auffällig: Bei B und C ist der Seiteninhalt „Entdecken“ eine 1:1-Kopie von M (Suchfeld, 6 Themen-Kacheln, Bekannte Stellen).

**Platz 1: A (4,60).**
Verbesserungen für A:
1. Der runde Mittelknopf ist ein bekanntes Muster (Instagram, Banking-Apps); mit dem Lesebändchen aus C als Form verbinden (z. B. Knopf als Band), dann wird es Markenzeichen.
2. Klar sagen, wo Pläne und Entdecken jetzt liegen (erste Nutzung: kurzer Hinweis einmalig) – sonst suchen Umsteiger vom Marktführer.
3. Knopf-Beschriftung „Lesen“ in allen Sprachen prüfen (z. B. „Читать“, „Leggere“) – im Kreis ist wenig Platz.

---

## Bildschirm 5 – Lesepläne

M: Reiter Meine Pläne/Pläne finden/Gespeichert/Fertig, Liste mit Bildern und Balken, Rückstand im „…“-Menü versteckt.

| Var. | A | B | C | D | E | F | Summe | Sichtbar x/6 | Aufbau x/6 | KI-Muster | besteht |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A (Plan-Chips, Tagesraster 1–30, Karte „Tag 5 lesen · etwa 6 Min.“) | 5 | 4 | 5 | 3 | 4 | 3 | **4,20** | 6 (4) | 6 | 0 | ja |
| B (2×2-Kacheln mit großer Prozentzahl + grauem Untertitel, Themen-Chips) | 3 | 4 | 3 | 3 | 2 | 4 | **3,10** | 5 (3) | 4 | 2 (2×2-Kacheln mit Zahl, Titel + grauer Untertitel) | **nein** |
| C („Heute fällig“ je Plan mit Lesen-Knopf, Rückstands-Karte „Kein Druck“ mit Verschieben/Nachlesen, Neuer Plan nach Länge) | 5 | 4 | 5 | 4 | 4 | 3 | **4,30** | 5 (3) | 4 | 0 | **ja** |
| D (Plankarten mit x/30 und Balken, Rückstand + Aufholen, Entdecken-Liste) | 4 | 4 | 5 | 5 | 2 | 4 | **3,85** | 4 (2) | 2 | 0 | nein |

**Platz 1: C (4,30)**, knapp vor A (A besteht auch streng, C nur mit der Farbe/Schrift-Zählung).
Verbesserungen für C:
1. Die Rückstands-Karte ist beige-gold – Gold ist laut Stil nur für Serie/Markierung; eigene, ruhige Farbe wählen.
2. Bildschirm ist dicht (zwei Plan-Zeilen, Karte, Umschalter, Liste, Weiterlesen-Streifen) – auf kleinem iPhone mit großer Schrift prüfen; „Neuer Plan“ ggf. nach unten oder eigener Bereich.
3. Das Tagesraster aus A als Detailansicht eines Plans übernehmen (bei 365 Tagen als Monatsraster).

---

## Bildschirm 6 – Tag geschafft

M: Verlaufsbild mit großem Haken, „Tag 5 abgeschlossen!“, Wochenreihe Mo–So, „Weiter zu Tag 6“, „Mit Freunden teilen“.

| Var. | A | B | C | D | E | F | Summe | Sichtbar x/6 | Aufbau x/6 | KI-Muster | besteht |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A (Karte mit abgehakten Psalmen + Stempel „GELESEN“, Fortschrittsstriche, Wochenreihe, Morgen/Erinnerung) | 5 | 4 | 5 | 4 | 4 | 3 | **4,30** | 5 (3) | 3 | 1 (Haken im gefüllten Kreis vor jeder Zeile) | ja |
| B („Ein Stück weiter“, Schlangen-Weg aus 30 Punkten mit „heute“, Fertig) | 5 | 4 | 5 | 3 | 5 | 3 | **4,40** | 6 (4) | 4 | 1 (Titel + grauer Untertitel) | **ja** |
| C (Vers „Der HERR ist mein Hirte“, Frage „Was nimmst du heute mit?“ mit Notizfeld, nur auf diesem iPhone) | 4 | 5 | 5 | 2 | 5 | 4 | **4,35** | 6 (4) | 5 | 0 | ja |
| D (Fortschrittsring „5 von 30“ als Hauptelement, Titel + grauer Satz, Wochenreihe) | 5 | 4 | 5 | 5 | 1 | 4 | **3,90** | 4 (2) | 3 | 2 (Fortschrittsring als Hauptelement, Titel + grauer Untertitel) | **nein** |

**Platz 1: B (4,40)**, praktisch gleichauf mit C.
Verbesserungen für B:
1. Der Weg funktioniert für 30 Tage, nicht für 365 – für lange Pläne nur den aktuellen Abschnitt (z. B. diese Woche/diesen Monat) zeigen.
2. Die Punkte sind klein und hellgrau gestrichelt – größer und kräftiger, sonst sehen Ältere den Unterschied „gelesen/offen“ kaum.
3. Die Frage „Was nimmst du heute mit?“ aus C als freiwillige Zeile darunter ergänzen – das ist echter eigener Nutzen statt reiner Belohnung.

---

## Bildschirm 7 – Profil „Ich“

M: großer Avatar, Name, Freunde/Pläne/Tage, „Profil bearbeiten“, Symbol-Liste.

| Var. | A | B | C | D | E | F | Summe | Sichtbar x/6 | Aufbau x/6 | KI-Muster | besteht |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A (Suche in Notizen/Markierungen, Nach Buch/Datum/Farbe, Bücher mit Farbpunkten, „Alles bleibt auf diesem iPhone · ohne Konto“) | 5 | 4 | 5 | 3 | 4 | 4 | **4,30** | 6 (4) | 5 | 0 | **ja** |
| B (Reiter oben, 2×3-Kacheln mit Symbol + großer Zahl + grauem Wort) | 3 | 4 | 4 | 3 | 1 | 4 | **3,05** | 5 (3) | 3 | 2 (Kacheln mit Zahl + Untertitel, Titel + grauer Untertitel) | **nein** |
| C (Zahlenreihe 48/12/9, Listen „Meine Sammlung“, Einstellungen, Abo und Texte) | 4 | 5 | 5 | 4 | 2 | 5 | **4,05** | 4 (2) | 3 | 1 (Zahl + grauer Untertitel) | ja (knapp) |
| D („Mein Weg“: Zeitleiste mit Datum links, Filter Alles/Markiert/Notizen/Gebete, „Gebet erhört“) | 4 | 4 | 5 | 2 | 5 | 4 | **4,15** | 6 (4) | 6 | 0 | ja |

**Platz 1: A (4,30).**
Verbesserungen für A:
1. Die „Mein Weg“-Zeitleiste aus D als dritte Sortierung „Nach Datum“ genau so gestalten – das ist der stärkste emotionale Moment („Gebet erhört nach 9 Tagen“).
2. Farbpunkte allein sind für Farbschwache nicht unterscheidbar – Anzahl je Farbe oder Farbname beim Antippen.
3. Der Datenschutz-Satz ist zu klein/grau für das wichtigste Vertrauensversprechen – größer, mit kurzer Erklärung beim Antippen.

---

## Aufgabe 4 – Graustufen-Paare

**bibel-grau-1.jpg**

| Paar | Marktführer | Entwurf wirkt für normale Nutzer wie … |
|---|---|---|
| X1/Y1 (Startseite) | **X1** | **eine klar andere App** – großes Datum und Abhakliste statt Bildkarte; nur die Reiterleiste ähnelt. |
| X2/Y2 (Lesen) | **Y2** | **dieselbe App** – Kopfzeile, Fließtext, Farbpunkt-Reihe und Symbolzeile sind in Grau kaum zu unterscheiden. |
| X3/Y3 (Stelle wählen) | **X3** | **eine Kopie** – zwei Spalten sind anders, aber Kapitelgitter, Umschalter AT/NT und Schrift wirken gleich. |
| X4/Y4 (Entdecken/Menüleiste) | **Y4** | **dieselbe App** – Seiteninhalt identisch, nur der Hinweistext und das Band unten unterscheiden sich. |

**bibel-grau-2.jpg**

| Paar | Marktführer | Entwurf wirkt wie … |
|---|---|---|
| X1/Y1 (Pläne) | **X1** | **eine klar andere App** – „Heute fällig“ mit Knöpfen und Rückstands-Karte statt Bilderliste. |
| X2/Y2 (Tag geschafft) | **Y2** | **eine klar andere App**, aber mit einem Kopie-Rest: die Wochenreihe Mo–So mit Haken ist identisch. |
| X3/Y3 (Profil) | **X3** | **eine klar andere App** – kein Avatar, Suche und Sammlung nach Buch. |

Folgerung: Ohne Farbe hängt die Eigenständigkeit fast nur am Aufbau. Die gemeinsame Schrift-/Flächensprache (flache hellgraue
Rechtecke, Haarlinien, Serifenschrift) ist in Grau **nicht** markenbildend. Die beiden „dieselbe App“-Paare sind genau die
Entwürfe, die auch bei mir am Aufbau-Abstand durchfallen (Lesen C, Menüleiste C).

---

## Aufgabe 5 – Gesamturteil

**Wirkt die App vibe-coded oder agenturgestaltet?** In den Siegervarianten: **eher wie von einer Agentur durchdacht – kein KI-Look,
aber knapp.**

Für „Agentur“ spricht: Es gibt echte eigene Ideen mit Nutzen statt Deko – Tageslauf Morgens/Tagsüber/Abends (passend zu „Laudes“),
„Wohin? Joh 3“ als Schnelleingabe, „Kein Druck: Plan verschieben/Nachlesen“, der Stempel „GELESEN“, die Randnotiz, der Weg-Pfad,
„Mein Weg“ mit „Gebet erhört“, der klare Satz „Alles bleibt auf diesem iPhone · ohne Konto“. Keine Verläufe, kein Glas, keine Emoji,
keine Funkel-Symbole, kein „Guten Morgen, Maria“.

Dagegen (ehrlich): 
- Die Bildsprache ist sehr zurückhaltend und überall gleich (Großbuchstaben-Überzeile mit Sperrung → Titel → Haarlinien-Liste mit
  Pfeil). Das grenzt an „jede Seite nach derselben Schablone“. In Graustufen ist die Marke kaum erkennbar.
- Mehrere Varianten zeigen typische KI-Muster deutlich (Fortschrittsring D/6, 2×2-Zahlenkacheln B/5 und B/7, Titel + grauer
  Untertitel D/1, D/6) – diese dürfen nicht durchrutschen.
- Die Sieger mischen **vier verschiedene Navigationen** (Reiter oben bei B/C, 3 Plätze mit Mittelknopf bei A, 5 Reiter, Klappmenü).
  Vor dem Bauen muss genau eine gewählt werden (Empfehlung: A, 3 Plätze), sonst wirkt die App zusammengestückelt.
- Gold ist an zwei Stellen (Gattungen D/3, Rückstand C/5) gegen die eigene Stilregel eingesetzt.

**Die 2 stärksten eigenen Markenzeichen auf der Startseite (Sieger C):**
1. **Der Tageslauf Morgens · Tagsüber · Abends** als senkrechte Zeitleiste – eigenständig, passt zur Idee „Laudes – Morgenlicht“.
2. **Der große runde „Lesen“-Knopf in der Mitte** der nur dreiteiligen Leiste – führt immer zur letzten Stelle.

Was noch fehlt: ein **sichtbares Bildzeichen**, das man auch in Grau erkennt (z. B. das Lesebändchen aus Menüleiste C als
durchgehende Form für „aktiv / weiterlesen / Serie“). Farbe und Schrift allein tragen die Marke derzeit nicht.
