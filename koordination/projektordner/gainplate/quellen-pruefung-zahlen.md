# GainPlate: Zahlen ohne nachprüfbare Quelle (Messlatte Nr. 38), Stand 3.12.2026

Prüfung aller Nährwert- und Umrechnungszahlen in Apps/GainPlate (nur gelesen). Stufen: A = aus Quelldatei erzeugt oder gegen sie geprüft; B = Quelle genannt, Werte von Hand; C = keine Quelle.

| # | Stelle | Was | Anzahl | Stufe | Weg |
|---|---|---|---|---|---|
| 1 | Sources/WeekPlan.swift:31-165 | Gerichte (kcal, Makros) für Aufbau/Halten | 64 | B (fast C) | aus Zutaten neu rechnen, Zutatentabelle aus USDA-Erzeuger |
| 2 | WeekPlan.swift:166-191, WeekPlanDishesLight.swift | leichte Gerichte | 44 | B | Rechnung geprüft, Grundtabelle von Hand → wie 1 |
| 3 | Tests/LeanWeekPlanTests.swift:8-25 | je 100 g, 38 Zutaten | 38 | B | durch USDA-Erzeuger ersetzen (weicht teils von BasicFoods.json ab) |
| 4 | Sources/Estimate.swift:352-370 FillUpFood.all | Ideen je Portion | 17 | C | Estimate.swift ist gesperrt: Werte in eigene Datei verlegen braucht Freigabe, sonst Ideen aus Quelle-Tabelle |
| 5 | Sources/BudgetFoods.swift FillUpFood.light | leichte Ideen | 8 | B | aus USDA-Erzeuger mit Portion |
| 6 | Views/QuickAddView.swift:1124-1129 quick.preset.* | Extras | 4 | C | wie 4 |
| 7 | Estimate.swift:423-434 PlateBoost | Zusätze | 11 | C | Estimate.swift gesperrt, wie 4 |
| 8 | Estimate.swift:313-330 HiddenFat | 1 EL Öl = 90 kcal / 10 g | 3 | C | USDA-Öl je 100 g × 10 g; Datei gesperrt |
| 9 | P1Entry.swift:55-72 Haushaltsmaße | EL 15, TL 5, Tasse 240, Glas 200 | 4 | C | USDA food_portion bzw. US-Messmaße (FDA 21 CFR 101.9) als Quelle nennen |
| 10 | Views/PlanText.swift:16-19 | Ei = 55 g | 1 | C | USDA-Portion „1 large egg“ |
| 11 | Everyday.swift:27 | Glas Wasser 250 ml (änderbar) | 1 | C, klein | Voreinstellung, kein Nährwert |
| 12 | Exercise.swift:95-150 ExerciseMET | MET 8 Arten × 3 | 24 | B | Compendium-Codes je Zeile ergänzen, Test gegen Code-Liste |
| 13 | GoalModes.swift:125-130 | kcal-Untergrenzen 1200/1500/1350 | 3 | B/C | Schutzregel (Prüfer), Literatur nennen |
| 14 | Nutrients.swift:352-380 | Referenzwerte DGE/EFSA | ca. 20 | B | Tabelle mit Fundstelle je Zeile |
| 15 | BasicFoods.json | 467 Grundlebensmittel | 467 | B (von Hand) | hinter Schalter aus; Erzeuger aus USDA-CSV im Bau |

Demo- und Bildschirmfoto-Werte (PlateViews.swift:216-218, Widget, Watch, TaskScreenshots, DecisionScreenshots) erreichen keinen Nutzer, solange sie nur im Vorführmodus stehen.
