# Text-Runde GainPlate (GP-0321 bis GP-0341)

Quelle: `origin/claude/gp-0341-zunehmen`, `Apps/GainPlate/Resources/{de,en}.lproj/Localizable.strings`.
Geprüft: 218 Schlüssel je Sprache (gp321–gp341 sowie gp291, gp295, gp298, gp300, gp302, gp309, gp315, z2.mealscore). gp310, gp312, gp316, gp322, gp325, gp326 gibt es auf dem Zweig nicht. Keine Schlüssel fehlen in einer Sprache.
Verwendung im Swift-Code mit `git grep` geprüft. Wichtig: `Z2Units.relabel` ersetzt nur das Zeichen „kcal“ (für kJ-Nutzer). Das Wort „Kalorien“ wird nicht umgestellt.
Die Vorschau-Schalter (gp324.section, gp327.*, gp328.balance.d, gp329.meals.rank*, gp330.balance.e, gp331.balance.f, gp332.profile.rank3, gp333.*, gp334.*, gp335.meals.rank3, gp336.toggle, gp337.*, gp338–gp341.toggle) sitzen auf `Z2PreviewPage`. Sie sind Testflächen und haben deshalb niedrige Priorität.

Schwere: **H** = hoch (Schutzfall/Inhalt), **M** = mittel (Einheitlichkeit, merkbar), **N** = niedrig (Feinschliff).

---

## 1. Du-Form (DE) / informelles „you“ (EN)

Ergebnis: Kein „Sie/Ihr“ in DE und durchgehend „you/your“ in EN. Es gibt nur kleine Stilpunkte.

| Schlüssel | DE jetzt | EN jetzt | Problem | Vorschlag DE | Vorschlag EN |
|---|---|---|---|---|---|
| gp302.weightRange (N) | Bitte gib ein Gewicht zwischen 35 und 180 kg an. | Please enter a weight between 35 and 180 kg. | Du-Form passt. Siehe aber Prüfung 5 (fest eingetragenes kg). | – | – |
| gp335.emptyTab (N) | Zu dieser Tageszeit hast du noch nichts eingetragen. | Nothing logged at this time of day yet. | EN ist unpersönlich, DE spricht direkt an. Das ist kein Fehler, nur leicht uneinheitlich. | – | You haven't logged anything for this time of day yet. |

## 2. Gleiche Sache, gleicher Name

### 2a. Begriffsliste (Ist-Zustand → Vorschlag)

| Begriff | Gefundene Varianten DE (Schlüssel) | Gefundene Varianten EN | Vorschlag DE | Vorschlag EN |
|---|---|---|---|---|
| Kalorien-Spanne | **Sollbereich** (gp300.*, gp309.*, gp321.editRange, gp337.balance.footer). **Bereich** (gp302.before, gp302.saved, gp309.intro.text, gp300.progress.legend „✓ im Bereich“). **im Ziel** als Zone (gp291.delta.in, gp295.kcal.average, gp330.zone.in, gp330.toGo). **Zielbereich** (alt: insight.legend.band) | target range, range, „in range“, on target | **Sollbereich** (Kurzform im Satz: „im Sollbereich“) | **target range** („in your target range“) |
| Kalorien-Punktwert pro Tag | **Soll** (gp291.goal, gp291.delta.*, gp291.ax.goal). **Tagesziel** (gp302.target, gp302.before, gp309.intro.text, gp336.kcal.tick). **Ziel** (gp328.goal, gp328.over) | Target, target, daily target, **daily goal** (gp336.kcal.tick) | **Tagesziel** (118× in der App) | **daily target** (häufiger als „daily goal“, 67:48) |
| „Ziel“ allgemein | Ziel bedeutet dreierlei: Zielgewicht (gp295.journey.goal, gp324.strip.goal/left, gp336.*), Planrichtung (gp300.goal.change, gp302.goal, gp302.title) und Kalorien (gp328.goal, gp330 „im Ziel“) | Goal (Gewicht/Plan), Target (kcal), aber gp328.goal DE „Ziel“ = EN „Target“ | „Ziel“ nur für Gewicht und Plan. Für Kalorien: „Tagesziel“ oder „Sollbereich“. | goal = Gewicht/Plan, target = Kalorien |
| Energiebedarf | **Tagesbedarf** (gp300.range.surplus/deficit, gp300.goal.need, gp300.goal.warning, gp302.how.text, gp309.intro.text). **Bedarf** (gp300.range.need, gp300.goal.offsets, gp302.how.text). **Erhalt** (ältere Texte: ns.help3.science.energy, dec5.*, g29.*) | daily need, need, maintenance (alt) | **Tagesbedarf** | **daily need** |
| Gegessene Menge | **Zugeführt** (gp291.eaten, gp291.page.intake, gp291.ax.eaten, gp295.balance.intake). **gegessen** (gp328.eaten). **eingetragen** (gp300.meals.logged) | Eaten, logged | **Gegessen** („Zugeführt“ ist ein Fachwort) | **Eaten** |
| Was noch fehlt | **noch frei** (gp300.meals.room, gp300.meals.logged, gp321.mealShare). **Noch %@ kcal** (gp321.capsule). **(Noch) offen** (gp328.open, gp329.banner.title, gp331.open). **Rest** (gp329.banner.note, gp329.meals.rank2). **bis zum Soll** (gp291.delta.under*) | left, to go, still open, rest | **noch offen** („frei“ klingt nach Diät-Budget, siehe Prüfung 3) | **to go** („left“ klingt nach Budget) |
| Verbrauch | Verbraucht / Verbrauch (geschätzt) (gp291, gp295.balance.spent, gp336.spent.title) | Burned | einheitlich, bleibt | Burned → im Satz „calories burned“ |
| kcal / Kalorien | Nach Zahlen steht immer „kcal“. Als Wort steht „Kalorien“ (gp300.range.title, gp300.progress.month, gp295.kcal.title, gp336.kcal.title, gp300.range.floor). | kcal / calories. Bei gp330.toGo steht „more kcal“ als Hauptwort. | Regel: Zahl + „kcal“, sonst „Kalorien“. Das wird eingehalten. | Regel gleich. gp330.toGo umformulieren. |
| Zunehmen / Aufbauen | Zunehmen (gp300.goal.gain, gp341.toggle). **Aufbauen** (gp341.footer). „Muskeln aufbauen“ (gp341.footer). gp341.toggle schreibt „Ein einziges „Zunehmen““, gp341.footer schreibt „Ein einziges Zunehmen“ (ohne innere Anführungszeichen). | Gain, gain, building, Build muscle | **Zunehmen** für das Ziel, „Muskeln aufbauen“ nur für die Unterart | **Gain weight** (im Umschalter kurz „Gain“), „Build muscle“ |
| Mahlzeit / Gericht | Im Umfang nur „Mahlzeit(en)“ (z2.mealscore.*, gp324.meals, gp329.*). App-weit gibt es 154× Mahlzeit und 107× Gericht. | meal | Mahlzeit = Essen/Eintrag, Gericht = Rezept/Speise. Im Umfang ist das einheitlich. | meal / dish |
| Eintragen / Loggen | durchgehend „eintragen“, kein „loggen“ | logged. gp340.toggle hat „Log sheet“. | **eintragen** | **log** („Log sheet“ ersetzen) |
| Gesundheitswert | einheitlich (z2.mealscore.*, gp339.score.line) | Health score / health score (Groß- und Kleinschreibung passend) | bleibt | bleibt |
| Ballaststoffe | – | **fiber** (z2.mealscore.ex.fiber, 3×) gegen **fibre** (ns.help3.mealScore.body u. a., 10×) | – | **fibre** (Mehrheit in der App) |

### 2b. Befunde zur Einheitlichkeit

| Schlüssel | DE jetzt | EN jetzt | Problem | Vorschlag DE | Vorschlag EN |
|---|---|---|---|---|---|
| gp291.goal (M) | Soll | Target | Dieselbe Zahl heißt sonst „Tagesziel“. | Tagesziel | Daily target |
| gp291.delta.under (M) | Noch %@ kcal bis zum Soll | %@ kcal to go | „Soll“ statt „Tagesziel“ | Noch %@ kcal bis zum Tagesziel | %@ kcal to go |
| gp291.delta.under.ca (M) | Noch ca. %@ kcal bis zum Soll | About %@ kcal to go | wie oben | Noch ca. %@ kcal bis zum Tagesziel | About %@ kcal to go |
| gp291.delta.over (M) | %@ kcal über dem Soll | %@ kcal over target | wie oben | %@ kcal über dem Tagesziel | %@ kcal over your daily target |
| gp291.delta.over.ca (M) | Ca. %@ kcal über dem Soll | About %@ kcal over target | wie oben | Ca. %@ kcal über dem Tagesziel | About %@ kcal over your daily target |
| gp291.delta.in (M) | Im Ziel | On target | Zone heißt sonst „im Sollbereich“ | Im Tagesziel | On target |
| gp291.ax.goal (M) | Soll %@ kcal | target %@ kcal | wie oben | Tagesziel %@ kcal | daily target %@ kcal |
| gp328.goal (M) | Ziel %@ kcal | Target %@ kcal | „Ziel“ hier für Kalorien, DE und EN nicht deckungsgleich | Tagesziel %@ kcal | Daily target %@ kcal |
| gp328.over (M) | Über dem Ziel | Above the target | wie oben, EN mit überflüssigem „the“ | Über dem Tagesziel | Above daily target |
| gp330.zone.in (M) | im Ziel | on target | Zone, wie oben | im Sollbereich | in range |
| gp330.toGo (M) | Mit weiteren %1$@ bis %2$@ kcal liegst du heute im Ziel. | %1$@ to %2$@ more kcal would put you on target today. | „im Ziel“ statt „im Sollbereich“ | Mit weiteren %1$@ bis %2$@ kcal liegst du heute im Sollbereich. | Another %1$@–%2$@ kcal puts you in your target range today. |
| gp295.kcal.average (M) | Ø %1$@ kcal an Tagen mit Einträgen, %2$d von %3$d Tagen im Ziel | Avg %1$@ kcal on days with entries, %2$d of %3$d days on target | „im Ziel“, EN „Avg“ | … %2$d von %3$d Tagen im Sollbereich | Average %1$@ kcal on days with entries, %2$d of %3$d days in your target range |
| gp336.kcal.tick (M) | Strich: Tagesziel %@ kcal | Marker: daily goal %@ kcal | EN „goal“ statt „target“ | – | Line: daily target %@ kcal |
| gp300.range.need (M) | Bedarf %@ kcal | Need %@ kcal | Kurzform von „Tagesbedarf“ | Tagesbedarf %@ kcal | Daily need %@ kcal |
| gp300.goal.offsets (N) | Grenzen: %1$@ bis %2$@ kcal zum Bedarf | Limits: %1$@ to %2$@ kcal from your need | Kurzform | … kcal zum Tagesbedarf | Limits: %1$@ to %2$@ kcal from your daily need |
| gp302.before (N) | Bisher: Tagesziel %1$@ kcal, Bereich %2$@ bis %3$@ kcal | Before: daily target …, range … | „Bereich“ | …, Sollbereich %2$@ bis %3$@ kcal | Before: daily target %1$@ kcal, target range %2$@–%3$@ kcal |
| gp302.saved (N) | … behalten ihren alten Bereich … | … keep their old range … | „Bereich“ | … behalten ihren alten Sollbereich … | … keep their old target range … |
| gp300.progress.legend (N, siehe auch 3) | … ✓ im Bereich. | … ✓ in range. | „Bereich“ | … ✓ im Sollbereich. | … ✓ in your target range. |
| gp291.eaten, gp291.page.intake (M) | Zugeführt | Eaten | Fachwort, sonst „gegessen“ (gp328.eaten) | Gegessen | Eaten |
| gp291.ax.eaten (M) | zugeführt %@ kcal | eaten %@ kcal | wie oben | gegessen %@ kcal | – |
| gp295.balance.intake (M) | Ø zugeführt | Avg eaten | wie oben | Ø gegessen | Average eaten |
| gp341.toggle / gp341.footer (N) | Ein einziges „Zunehmen“ / „Ein einziges Zunehmen“ … Aufbauen rechnet dann … | A single “Gain” / “A single gain” … building then works … | Name des Schalters nicht gleich zitiert. „Aufbauen“ ist ein dritter Begriff für dasselbe Ziel. | Ein einziges „Zunehmen“ … (Footer): „Ein einziges „Zunehmen““ wirkt erst bei einem neuen Plan über „Fragen neu beantworten“: „Zunehmen“ rechnet dann wie „Muskeln aufbauen“, etwa 0,25 kg je Woche, ohne die Frage nach dem Tempo. … | A single “Gain” … (Footer): “A single ‘Gain’” only takes effect when you make a new plan via “Answer the questions again”. “Gain” then works like “Build muscle”: about 0.25 kg a week, with no pace question. An existing plan keeps its numbers; profile and plan details just say “Gain”. |
| gp340.toggle (N) | Eintragen: Foto als Hauptknopf | Log sheet: photo as main button | „Log sheet“ ist Entwicklersprache | – | Logging: photo as main button |
| z2.mealscore.ex.fiber (N) | – | If fiber is known: … | „fiber“ gegen „fibre“ in der übrigen App | – | If fibre is known: … |

## 3. Kein Heilversprechen, kein Diätdruck (Schutzfall Essstörung)

Ergebnis: Keine Heilversprechen. Kein „musst“, „schaffen“, „perfekt“, „Ziel verfehlt“ oder „gesund werden“ im Umfang. Das einzige „zu wenig“ steht in gp301.goal.locked (außerhalb des Umfangs) und ist dort als Schutzgrenze gemeint. Problematisch sind die Farbwertung, das Budget-Wort „frei“ und einzelne Wertungswörter.

| Schlüssel | DE jetzt | EN jetzt | Problem | Vorschlag DE | Vorschlag EN |
|---|---|---|---|---|---|
| gp300.progress.legend (**H**) | Von dunkelgrün (mitten im Sollbereich) bis rot (weit davon weg). − heißt darunter, + darüber, ✓ im Bereich. | From dark green (right in the target range) to red (far away). − means below, + above, ✓ in range. | Rot als Wertung für „weit weg“ (meist: zu wenig gegessen) wirkt im Schutzfall wie ein Urteil. Text und Farbe im Code (`Z2ProgressRangeCards.swift`) gehören zusammen. | Dunkelgrün: mitten im Sollbereich. Je heller, desto weiter davon weg. − heißt darunter, + darüber, ✓ im Sollbereich. (Farbskala ohne Rot, Code-Hinweis) | Dark green: right in your target range. The lighter the colour, the further away. − means below, + above, ✓ in your target range. |
| gp300.progress.notCloser (**H**) | Nicht näher am Sollbereich als in der Woche davor. | Not closer to the target range than the week before. | Der Satz meldet einen Rückschritt. Im Schutzfall soll das neutral bleiben oder ganz wegfallen. | Satz nicht zeigen (nur den positiven gp300.progress.closer). Sonst: „Ähnlich wie in der Woche davor.“ | Hide it. Otherwise: “Similar to the week before.” |
| gp300.meals.room (M) | Heute noch %@ kcal frei | %@ kcal left today | „frei“ und „left“ klingen nach Diät-Budget (Obergrenze statt Ziel) | Heute noch %@ kcal offen | %@ kcal to go today |
| gp300.meals.fits (M) | Passt noch in deinen Tag | Still fits into your day | Budget-Denken („darf ich das noch?“) | Hilft dir heute weiter | Helps you get there today |
| gp300.meals.logged (M) | %1$@ eingetragen. Noch %2$@ kcal frei. | %1$@ logged. %2$@ kcal left. | „frei“ | %1$@ eingetragen. Noch %2$@ kcal offen. | %1$@ logged. %2$@ kcal to go. |
| gp321.mealShare (M) | Deckt %d %% von dem, was heute noch frei ist | Covers %d%% of what is left today | „frei“ | Deckt %d %% von dem, was heute noch offen ist | Covers %d%% of what's still to go today |
| gp321.capsule (M) | Noch %@ kcal | %@ kcal left | „left“ als Budget | – | %@ kcal to go |
| gp295.balance.deficit (M) | Defizit von etwa %@ kcal am Tag | Deficit of about %@ kcal a day | „Defizit“ ist Diätsprache | Etwa %@ kcal am Tag unter deinem Verbrauch | About %@ kcal a day below what you burn |
| gp295.balance.surplus (N) | Überschuss von etwa %@ kcal am Tag | Surplus of about %@ kcal a day | passend zum obigen, aber neutral | Etwa %@ kcal am Tag über deinem Verbrauch | About %@ kcal a day above what you burn |
| gp300.range.deficit (N) | Minus %@ kcal zum Tagesbedarf | Minus %@ kcal under your daily need | „Minus“ wirkt wertend, EN doppelt („minus … under“) | %@ kcal unter deinem Tagesbedarf | %@ kcal below your daily need |
| gp300.range.surplus (N) | Plus %@ kcal zum Tagesbedarf | Plus %@ kcal over your daily need | Paar zu oben | %@ kcal über deinem Tagesbedarf | %@ kcal above your daily need |
| gp309.intro.text (N) | … Der laufende Tag wird erst gewertet, wenn er vorbei ist. … | … The current day is only rated once it is over. … | „gewertet / rated“ klingt nach Note | … Der laufende Tag zählt erst, wenn er vorbei ist. … | … Today only counts once it's over. … |
| z2.mealscore.* (N, Hinweis) | Gesundheitswert … kein Urteil … Weniger essen macht den Wert nicht besser. | Health score … not a verdict … | Gut abgesichert. Der Name „Gesundheitswert“ bleibt eine Wertung je Mahlzeit. Im Schutzmodus prüfen, ob er ausgeblendet wird (nicht Teil dieser Text-Runde). | – | – |

## 4. „Nur zur Orientierung“ bei Nährwerten

Varianten, die gefunden wurden:

| Schlüssel | DE | EN |
|---|---|---|
| gp300.macros.note (Nährwert-Karte, auch `NewDaySheet` bei aktivem Sollbereich) | nur zur Orientierung | for orientation only |
| gp300.macros.value | %1$d g · Richtwert %2$d g | %1$d g · guide %2$d g |
| z2.mealscore.ex.what | … eine grobe Orientierung, kein Urteil. | … a rough guide, not a verdict. |
| z2.mealscore.ex.note | Nur ein grober Überblick über die Zusammensetzung. … | Only a rough overview of the mix. … |
| ns.help3.mealScore.body (außerhalb des Umfangs) | … nur eine grobe Orientierung, kein Urteil. | … only a rough guide, not a verdict. |
| nutrx.target.note (außerhalb) | Ein Richtwert ist eine Orientierung über mehrere Tage, kein Tagesziel. | – |
| p3.goals.footer / z2.goals.approx (außerhalb) | eine Orientierung, keine Pflicht / ca.-Richtwerte, kein Muss | – |

| Schlüssel | DE jetzt | EN jetzt | Problem | Vorschlag DE | Vorschlag EN |
|---|---|---|---|---|---|
| gp300.macros.note (M) | nur zur Orientierung | for orientation only | Steht als eigene Zeile, daher klein geschrieben. EN ist wörtlich aus dem Deutschen übersetzt. | Nur zur Orientierung | For guidance only |
| gp300.macros.value (M) | %1$d g · Richtwert %2$d g | %1$d g · guide %2$d g | EN „guide“ allein ist unklar. Sonst steht in der App „guide value“ (sources.intro). | – | %1$d g · guide value %2$d g |
| z2.mealscore.ex.what (N) | … eine grobe Orientierung, kein Urteil. | … a rough guide, not a verdict. | DE und EN sind in sich stimmig mit ns.help3. Als Kernformel „grobe Orientierung“ beibehalten. | – | – |
| z2.mealscore.ex.note (N) | Nur ein grober Überblick über die Zusammensetzung. Ersetzt keine ärztliche Beratung. | Only a rough overview of the mix. It does not replace medical advice. | dritte Formulierung | Nur zur Orientierung, kein Urteil. Ersetzt keine ärztliche Beratung. | For guidance only, not a verdict. It does not replace medical advice. |

Feste Formel: DE **„Nur zur Orientierung“**, EN **„For guidance only“**. Die Zahl heißt DE „Richtwert“, EN „guide value“.

## 5. Natürliches Englisch, Schreibweise, Einheiten, Zahlen

| Schlüssel | DE jetzt | EN jetzt | Problem | Vorschlag DE | Vorschlag EN |
|---|---|---|---|---|---|
| gp302.weightRange (**H**) | Bitte gib ein Gewicht zwischen 35 und 180 kg an. | Please enter a weight between 35 and 180 kg. | Die App kennt Pfund (lb). Die Grenzen sind fest in kg eingetragen. | Bitte gib ein Gewicht zwischen %1$@ und %2$@ an. (mit `Units.massText`) | Please enter a weight between %1$@ and %2$@. |
| gp341.footer (M) | … etwa 0,25 kg je Woche … | … about 0.25 kg a week … | festes kg (nur Vorschau) und EN holprig (siehe 2b) | %@ je Woche | about %@ a week |
| gp295.journey.percent (N) | %d %% | %d %% | EN schreibt Prozent ohne Leerzeichen (vgl. gp321.mealShare „%d%%“) | – | %d%% |
| gp295.kcal.average, gp295.balance.intake (N) | Ø … | Avg … | „Avg“ im Satz ist abgekürzt | – | Average … |
| gp300.progress.below/inside/above (N) | Ø %@ kcal: … | Avg %@ kcal: … | wie oben | – | Average %@ kcal: … |
| gp295.journey.title (N) | Weg zum Zielgewicht | Way to your goal weight | wörtlich übersetzt | – | Road to your goal weight |
| gp295.journey.change, gp300.numbers.change, gp324.strip.change (N) | Seit dem Start … | Since the start … | wörtlich übersetzt | – | Since you started … / %@ since you started |
| gp295.balance.note (N) | Der Verbrauch ist … geschätzt … | Burned is estimated from … | Satz ohne Subjekt | – | Calories burned are estimated from your entries and weigh-ins, not measured. |
| gp300.range.below (N) | Noch %@ kcal bis zum Sollbereich | %@ kcal to go to the target range | „to go to“ | – | %@ kcal to reach your target range |
| gp300.range.floor (N) | … auf die Mindestmenge an Kalorien angehoben … | The lower limit is raised to the minimum amount of calories. … | holprig | – | The lower limit is set to the minimum calorie level. The app doesn't recommend going lower. |
| gp300.goal.warning (N) | … auch aus gesundheitlichen Gründen … | … also for health reasons … | „also“ ist wörtlich übersetzt | – | … partly for health reasons. You can still set it; the minimum calorie level still applies. |
| gp300.progress.legend (N) | … | … to red (far away) … | siehe 3 | – | siehe 3 |
| gp302.footer (N) | GainPlate rechnet wie nach den Fragen am Anfang. … Dein Starttag und deine eigenen Einstellungen bleiben. | GainPlate calculates the same way as after the questions at the start. … Your start date and your own settings stay. | wörtlich übersetzt, „stay“ ohne Ergänzung | – | GainPlate uses the same calculation as when you first answered the questions. … Your start date and your own settings stay the same. |
| gp302.loseBlocked (N) | Abnehmen ist hier gerade nicht möglich. GainPlate rechnet deshalb mit Halten. | … so GainPlate calculates with maintaining. | „calculates with“ ist Deutsch-Englisch | – | Losing weight isn't available here right now, so GainPlate uses Maintain instead. |
| gp302.saved (N) | Übernommen. … der Wochen-Abgleich beginnt neu. | Done. … the weekly check starts again. | – | – | Saved. Earlier days keep their old target range, and the weekly check starts over. |
| gp302.bmr, gp302.how.text (N) | Grundumsatz | Resting energy | „Resting energy“ ist der Begriff aus Apple Health, nicht der gängige Begriff für Grundumsatz | – | Basal metabolic rate (BMR) / „BMR (Mifflin-St Jeor): …“ |
| gp309.intro.text (N) | … | … The current day is only rated once it is over. … | siehe 3 | – | siehe 3 |
| gp324.strip.left (N) | noch %@ bis zum Ziel | %@ left to your goal | Budget-Wort | – | %@ to go to your goal |
| gp330.title (N) | Wo du heute stehst | Where you are today | – | – | Where you stand today |
| gp331.title vs gp291.scale.title (N) | Bilanz heute / Bilanz heute | Balance today / Today's balance | gleicher DE-Text, zwei EN-Texte | – | beide: Today's balance |
| gp331.open (N) | offen | left | Budget-Wort | – | to go |
| gp328.over (N) | Über dem Ziel | Above the target | siehe 2b | – | Above daily target |
| gp324.section (N, Vorschau) | Platz 1 der Auswahl | Rank 1 of the selection | wörtlich übersetzt | – | Rank 1 pick |

Zahlenformate: Dezimaltrennzeichen DE „6,25 / 0,25“ und EN „6.25 / 0.25“ sind richtig. Gedankenstrich-Spannen „%1$@–%2$@“ sind in beiden Sprachen gleich. Groß- und Kleinschreibung in EN ist ansonsten stimmig (Titel groß, Sätze und Bedienhilfe-Texte klein).

## 6. Platzhalter DE gegen EN

Geprüft per Skript für alle 218 Schlüssel: **keine Abweichung** in Anzahl, Typ (`%@`, `%d`) oder Nummerierung.

| Schlüssel | DE jetzt | EN jetzt | Problem | Vorschlag DE | Vorschlag EN |
|---|---|---|---|---|---|
| gp309.report.inRange (N) | Im Sollbereich an %d von %d Tagen mit Einträgen. | In your target range on %d of %d days with entries. | Als einziger Text mit mehreren Platzhaltern ohne Nummer. Das ist heute richtig, bricht aber bei einer späteren Umstellung der Satzreihenfolge. | Im Sollbereich an %1$d von %2$d Tagen mit Einträgen. | In your target range on %1$d of %2$d days with entries. |

---

## Vorbereitete Korrektur-Bündel (nur vorbereitet, nichts gebaut)

**Bündel A: Schutzfall und Budget-Sprache (zuerst, H/M)**
gp300.progress.legend (+ Farbskala im Code `Z2ProgressRangeCards.swift` ohne Rot), gp300.progress.notCloser (ausblenden oder neutral), gp300.meals.room, gp300.meals.fits, gp300.meals.logged, gp321.mealShare, gp321.capsule (EN), gp324.strip.left (EN), gp331.open (EN), gp295.balance.deficit, gp295.balance.surplus, gp300.range.deficit, gp300.range.surplus, gp309.intro.text, gp302.weightRange (mit Code-Änderung auf `Units.massText` und zwei Platzhaltern).

**Bündel B: Begriffe vereinheitlichen (Tagesziel / Sollbereich / Tagesbedarf / Gegessen)**
gp291.goal, gp291.delta.in, gp291.delta.under, gp291.delta.under.ca, gp291.delta.over, gp291.delta.over.ca, gp291.ax.goal, gp291.eaten, gp291.page.intake, gp291.ax.eaten, gp295.balance.intake, gp295.kcal.average, gp328.goal, gp328.over, gp330.zone.in, gp330.toGo, gp336.kcal.tick, gp300.range.need, gp300.goal.offsets, gp302.before, gp302.saved, gp300.macros.note, gp300.macros.value, z2.mealscore.ex.note, z2.mealscore.ex.fiber.

**Bündel C: Englisch-Feinschliff und Vorschau-Texte (N)**
gp295.journey.percent, gp295.journey.title, gp295.journey.change, gp300.numbers.change, gp324.strip.change, gp295.balance.note, gp300.progress.below, gp300.progress.inside, gp300.progress.above, gp300.range.below, gp300.range.floor, gp300.goal.warning, gp302.footer, gp302.loseBlocked, gp302.bmr, gp302.how.text, gp330.title, gp331.title, gp335.emptyTab, gp309.report.inRange (Nummern), gp340.toggle, gp341.toggle, gp341.footer, gp324.section.

Nach jedem Bündel: `scripts/check_strings.py` laufen lassen und danach die CI prüfen.
