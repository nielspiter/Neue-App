# Funktionsliste ReciMe – Abgleich mit Rezeptheft

Stand 14.12.2026 · Quellen: `internet.md` (H = Hilfe-Artikel, A = Store, C = Tests, K/L = Nutzerstimmen), `LEITBILD.md` (F1–F17),
`videos-neu.md`. Abgleich mit `SOLL.md` und dem Code in `Sources/Views` + `Sources/Logic` (Stand Zweig `claude/rezepte-leitbild`, 14.12.2026).
Bewertung: **haben wir** · **besser** (sichtbar besser als ReciMe) · **bewusst nicht** (mit Grund) · **fehlt noch**.
Zur Gegenlese durch Astra: Fehlt eine Funktion?

## 1. Vollständige Funktionsliste

### Sammeln / Import
| Nr. | Funktion ReciMe | Quelle | Gratis/Plus | Rezeptheft | Beleg im Code / Bemerkung |
|---|---|---|---|---|---|
| R1 | Teilen-Menü (Instagram, TikTok, Facebook, Pinterest, Browser) → ReciMe | H14, H16, F1 | 5/Woche | **fehlt noch** | keine Teilen-Erweiterung in `project.yml` (UEBERGABE: „erst Fassung 2“); Ersatz: Link aus Zwischenablage erkannt (`AddRecipeSheet`, `add.link.clipboard`) |
| R2 | Link einfügen | A1, F2 | 5/Woche | **haben wir** | `add.link`, Zwischenablage-Hinweis = 1 Tipp weniger |
| R3 | Rezept aus Webseite lesen | H16 | – | **besser** | `RecipeReader`: schema.org-Recipe auf dem Gerät, kein Server; Prüfansicht `ReviewRecipeView` |
| R4 | Video-Import aus Ton/Bild (Reels ohne Text) | H14, C (Pluck, WhistleOut 90 %) | 5/Woche | **bewusst nicht** | bräuchte KI-Server (Datenblatt); Frage `rezepte-ki-import` offen. Beschreibungstext (og:description) wird gelesen |
| R5 | YouTube-Import | H15 | 5/Woche | **teilweise** | nur Beschreibungstext über den Link; kein Ton |
| R6 | Bildschirmfoto importieren (Teilen oder +) | H17 | Plus | **haben wir** | `add.screenshot`, Apple-Texterkennung auf dem Gerät |
| R7 | Fotos aus Mediathek, bis 3 Bilder, Reihenfolge = Auswahl | H18 | Plus | **haben wir** | `photosPicker … maxSelectionCount: 3` |
| R8 | Kochbuch-Seite abfotografieren (auch Handschrift) | H19, F4 | Plus | **haben wir** | VisionKit-Dokumentkamera (`add.photo`) |
| R9 | Text einfügen (Notizen, Google Docs) | H20, F5 | Plus | **haben wir** | `add.text` |
| R10 | Von Hand schreiben, bearbeiten | H3, F6 | gratis | **haben wir** | `add.way.manual`, `detail.menu.edit` |
| R11 | Prüfansicht nach dem Import (Zeilen/Reihenfolge prüfen) | H17, H19 | – | **besser** | `ReviewRecipeView` markiert unsicher gelesene Zeilen (Sperrfehler X3); ReciMe verliert still (K3, K26) |
| R12 | Kurzbefehle (iOS Shortcuts) zum Speichern | Video 13 | ? | **fehlt noch** | App Intents fehlen |
| R13 | Massen-Import (Creator-Sammlungen) | H4 | Plus | **bewusst nicht** | Creator-Plattform des Anbieters, kein Nutzerbedarf belegt |
| R14 | Import aus anderen Apps (Paprika, Notizen, Google Docs) | A2 | ? | **fehlt noch** (teilweise) | Text einfügen geht; Datei-Import (Paprika-Export, CSV) fehlt |
| R15 | Auto-Übersetzen beim Import | H27 | ? | **bewusst nicht** (2. Schritt) | SOLL §7: Apple-Übersetzung auf dem Gerät prüfen; ReciMe-Fehler K25, K27 = Vorsicht |
| R16 | Gratis-Zähler 5 Importe/Woche, nur gelungene zählen | H5 | – | **haben wir** | `add.free.count`, `add.remaining`, `home.imports.short` |
| R17 | Mehrere Rezepte aus einem Beitrag/Karussell | H21, K15, K41 | – | **fehlt noch** | ReciMe kann es auch nicht → Chance |

### Ordnen / Finden
| Nr. | Funktion | Quelle | Gratis/Plus | Rezeptheft | Bemerkung |
|---|---|---|---|---|---|
| R18 | Kochbücher (Ordner), Rezept in mehreren | F7, A2 | gratis | **haben wir** | `CookbooksView` (neu, umbenennen, löschen, entfernen) |
| R19 | Löschen aus einem Kochbuch ≠ überall löschen | K34 | – | **besser** | `books.removeFrom` getrennt von `detail.menu.delete` |
| R20 | Suche nach Titel | H29 | gratis | **haben wir** | `RecipeSearch` |
| R21 | Suche/Filter nach Zutat | H29 | gratis | **haben wir** (einfach) | Textsuche in Zutaten; kein „genaue Zutat wählen“ |
| R22 | Tags + Filter (Mahlzeit, Küche, Ernährungsform) | H29, A2, L17 | gratis | **fehlt noch** | kein Tag-Modell |
| R23 | Sortieren (alphabetisch, neueste) | K20 | – | **fehlt noch** | Wunsch aus Bewertungen |
| R24 | Favoriten | – | – | **fehlt noch** (UI) | Feld `favorite` im Modell, keine Ansicht |
| R25 | Entdecken-Feed / Creator-Rezepte | H3, A2 | gratis | **bewusst nicht** | eigene Rezeptdatenbank nötig; 4.3-Abstand |

### Rezeptseite / Kochen
| Nr. | Funktion | Quelle | Gratis/Plus | Rezeptheft | Bemerkung |
|---|---|---|---|---|---|
| R26 | Bild, Titel, Quelle, Link öffnen | F10 | gratis | **haben wir** | `detail.openLink` |
| R27 | Portionen ± (Mengen skalieren) | L6, F10 | gratis | **haben wir / besser (zu prüfen)** | `IngredientLine.scaled`; Deglaze: ReciMe nur 5/15 richtig (K41) → mit Test belegen |
| R28 | US ↔ metrisch, kein Volumen↔Gewicht | H28 | ? | **haben wir** | `units.metric/us`, NIST-Faktoren |
| R29 | Nährwerte automatisch + neu berechnen | H25, H26 | Plus | **bewusst nicht** | keine belegte Nährwerttabelle; ReciMe oft falsch (K14) |
| R30 | Kochmodus Schritt für Schritt, Bildschirm an | H2, F12 | Plus/gratis (widersprüchlich) | **haben wir** | `CookModeView`, `isIdleTimerDisabled`, Zutaten des Schritts (`cook.inStep`) |
| R31 | Ask ReciMe (KI-Fragen zum Rezept) | H30 | Plus | **bewusst nicht** | Daten verließen das Gerät |
| R32 | Notiz zum Rezept | – | – | **haben wir** | `detail.note` |
| R33 | Rezept teilen (Text, AirDrop, WhatsApp …) | F14, H1 | gratis | **haben wir** | `ShareLink` mit Rezepttext |
| R34 | PDF / Drucken (einzeln) | H34, Video 15 | Plus | **fehlt noch** | Wunsch DE: ganzes Kochbuch als PDF (K24) |
| R35 | Cooking Journal: „gekocht“ markieren, Kalender | A1 (8.6.1) | ? | **fehlt noch** (teilweise) | `lastCookedAt` wird gesetzt, keine Ansicht |
| R36 | Kochbuch gemeinsam bearbeiten (Zusammenarbeit) | H33 | ? | **bewusst nicht** (2. Schritt) | braucht Konto/iCloud-Teilen |

### Planen
| Nr. | Funktion | Quelle | Gratis/Plus | Rezeptheft | Bemerkung |
|---|---|---|---|---|---|
| R37 | Wochenplan Tag × Frühstück/Mittag/Abend | H23, F8 | gratis | **haben wir** | `PlanView`, Mahlzeiten einstellbar (`settings.meals`) |
| R38 | Von der Rezeptseite „Planen“ | H23 | gratis | **haben wir** | `detail.plan`, Tag/Mahlzeit wählen |
| R39 | Portionen je Planeintrag | – (ReciMe unklar) | – | **besser** | `plan.entry.more/less` |
| R40 | Freitext-Eintrag ohne Rezept („Reste“) | – | – | **besser** | `plan.add.free` |
| R41 | Plan teilen (Text) | – | – | **besser** | `plan.share` |
| R42 | Drag-and-drop / verschieben | C (Recipe One), K36 | gratis | **fehlt noch** | nur löschen + neu |
| R43 | Magic Meal Plan (automatischer Wochenvorschlag) | H23, A4 | Plus | **fehlt noch / später** | ohne Server machbar aus eigenen Rezepten (Zufall + Regeln); Entscheidung nötig |
| R44 | Planen im Web | H23 (nur Handy) | – | **bewusst nicht** (2. Schritt) | SOLL §7 |

### Einkaufen
| Nr. | Funktion | Quelle | Gratis/Plus | Rezeptheft | Bemerkung |
|---|---|---|---|---|---|
| R45 | Liste aus dem Plan | H2, F9 | gratis | **besser** | berechnet aus dem Plan (`ShoppingBuilder`), folgt Änderungen; ReciMe getrennt (K40, K43) |
| R46 | Sortiert nach Gang oder nach Rezept | A2, H2 | gratis | **haben wir** | `shop.byAisle` / `shop.byRecipe` |
| R47 | Gleiche Zutaten zusammenzählen | K17, K42 vs. L11 | gratis | **besser** (V1) | `Ingredients.merge` inkl. Einheiten-Umrechnung, Rest „prüfen“. Achtung: WhistleOut sagt, ReciMe fasse inzwischen zusammen → Vorsprung per Video Nr. 14 prüfen |
| R48 | Abhaken, Erledigte löschen | F9 | gratis | **haben wir** | `shop.check`, `shop.clearDone` |
| R49 | Eigene Einträge, mehrere Zeilen | F9 | gratis | **haben wir** | `shop.add`, `shop.add.hint` |
| R50 | Vorrat „habe ich immer“ | – | – | **besser** (V3) | `PantryStaple` |
| R51 | Eigene Reihenfolge der Gänge | C (PtE: nicht anpassbar) | – | **besser** | `settings.aisles.own` |
| R52 | Liste teilen / exportieren | K16 | – | **fehlt noch** | kein `ShareLink` in `ShoppingView` |
| R53 | Grocery Checkout / Instacart | H24, A1, L11 | Plus/gratis | **bewusst nicht** | kein Partner in DE, Datenweitergabe |
| R54 | Haushalt: gleiche Liste auf mehreren Geräten | H31, H32 | – | **bewusst nicht** (2. Schritt) | iCloud des Nutzers geplant |
| R55 | Widget Einkaufsliste | Wunsch (LEITBILD §3) | – | **fehlt noch** (V4 „später“) | – |

### Konto, Einstieg, Bezahlen, Profil
| Nr. | Funktion | Quelle | Rezeptheft | Bemerkung |
|---|---|---|---|---|
| R56 | Konto-Pflicht, Abgleich über Server | H10, H32 | **bewusst nicht** (V2) | ReciMe-Klagen Datenverlust beim Abmelden (K5, K6, K31) = unsere Chance |
| R57 | Fragebogen (7 bzw. 19 Schritte) + Mitteilungs-Bitte | screensdesign, F17 | **haben wir, kürzer** | Kern `OnboardingFlow`, ≤ 5 Fragen (P11) |
| R58 | Weiche Bezahlseite, 7 Tage Test | H6, F17 | **haben wir, ehrlicher** | Bezahlseite erst nach 1. Rezept, Test freiwillig (X1, X2) |
| R59 | Kündigen-Hilfe, Rezepte bleiben nach Abo-Ende | H7 | **haben wir** | alles lokal, Gratis-Grenze gilt nur für neue Importe |
| R60 | Sprache + Auto-Übersetzen | H27 | **haben wir (Sprache)** | 8 Sprachen sofort wirksam (`settings.language`) |
| R61 | Konto löschen | H11 | **haben wir** | „Alles löschen“ (`profile.deleteAll`) |
| R62 | Gelöschte Rezepte wiederherstellen | H13 | **fehlt noch** | Papierkorb/Rückgängig nicht vorhanden |
| R63 | Sicherung/Export aller Rezepte | K38 (Wunsch) | **fehlt noch** | Datei-Export (z. B. JSON/Text) – Vertrauen ohne Konto |
| R64 | Web-App (Beta) | Olivi, H23 | **bewusst nicht** (2. Schritt) | – |

**Zählung:** 64 Funktionen · haben wir 24 · besser 12 (inkl. „kürzer/ehrlicher“) · bewusst nicht 12 · fehlt noch 16 (davon 3 teilweise: R5, R14, R35).

## 2. Bedienwege-Karte ReciMe (soweit belegt; „?“ = durch Videos zu klären)

```
Menüleiste (Reihenfolge offen, Video Nr. 16/17): Start/Entdecken? · Kochbücher · [+] · My Meal Plan · Groceries   (Profil: oben rechts?)
                                       ⚠ Menüleiste verschwindet auf der Rezeptseite (Deglaze)

[+] Plus-Knopf
 ├─ Link einfügen ─────────────► Ladeanzeige ► Rezeptkarte ► (Kochbuch wählen?) ► gespeichert
 ├─ Import from Camera ────────► Foto/Mediathek (≤ 3) ► Zeilen prüfen ► „Import“ oben rechts
 ├─ Text einfügen (Paste) ─────► Text ► „Import“
 └─ Von Hand ──────────────────► Formular

Fremd-App ► Teilen ► (TikTok: nach rechts ► „Mehr“) ► ReciMe ► Rezeptkarte ► gespeichert
   Tipps: ca. 3 (Instagram) bis 4 (TikTok) – vermutet, Video Nr. 8/9 zählt nach

Rezeptseite: Bild · Titel · Quelle · Portionen ± · US/metrisch · Zutaten · Schritte · Nährwerte · [Kochmodus] · [Ask ReciMe] · Menü (Planen, Kochbuch, Teilen, PDF, Bearbeiten → Nährwerte neu)
My Meal Plan: Woche ► Tag ► Mahlzeit ► Rezept aus Kochbüchern (3 Tipps) · Magic Meal Plan (Plus) · Cooking Journal (gekocht, Kalender)
Groceries: (aus Plan bzw. „zur Liste“ – Verbindung strittig) ► nach Gang | nach Rezept ► abhaken ► eigene Einträge ► Grocery Checkout/Instacart
Profil ► Einstellungen ► Sprache (Auto-Übersetzen) · Kontoeinstellungen (Konto löschen) · My Subscription · Abmelden
Einstieg: Fragebogen (7 Schritte laut screensdesign, früher 19) ► Mitteilungs-Bitte ► Bezahlseite „Unlock Pro“ mit 7 Tagen Test ► wegklickbar
```

Rezeptheft zum Vergleich: Start · Kochbücher · [+] · Plan · Einkauf, Profil oben rechts (`RootView`). Speichern per Link: + ► (Zwischenablage erkannt)
„Link holen“ ► Prüfansicht ► Speichern = 3 Tipps; über das Teilen-Menü noch **nicht** möglich (R1).

## 3. Design-Merkmale ReciMe (belegt bzw. vermutet)
- Bild-lastige Rezeptkarten, helle Marke; seit 5.2.8 (25.5.2026) neues Logo, „brighter new brand“, Abläufe unverändert (A5).
- Mittiger Plus-Knopf als Einstieg für alle Import-Wege (H19 „tap the + button“).
- Import-Prüfschritt mit „Import“ oben rechts (H17, H19) – Prüfen statt blindes Speichern.
- Weiche Bezahlseite nach kurzem Fragebogen, Sterne + Stimmen, Test-Schalter (screensdesign, LEITBILD).
- Englische Bereichsnamen mit Besitzanzeige („My Meal Plan“), Store-Namen je Land unterschiedlich (A1).
- Schwäche Gestaltung: Liste „optisch rückständig“ (K43), Menüleiste verschwindet in der Rezeptseite (K41).
- Unser Gegenentwurf: Grundstil „Bonschiene“ (SOLL §12), eckig, Bon-Optik, Mengen in Monoschrift – bewusst nicht ReciMe-Look (X5).

## 4. Schwächen ReciMe = unsere Chancen

| Schwäche (Beleg) | Chance für Rezeptheft | Stand |
|---|---|---|
| Datenverlust bei Abmelden/Update/Abo-Wechsel (K5, K6, K31, H10) | ohne Konto, alles auf dem iPhone; dazu **Sicherung als Datei** (R63) | teils (Export fehlt) |
| Plan und Liste getrennt (K40, K43) | Liste wird aus dem Plan berechnet (R45) | haben wir |
| Duplikate/Einheiten nicht zusammengefasst (K17, K37, K42) | Zusammenzählen mit Umrechnung (R47) – per Video 14 prüfen, ob ReciMe nachgezogen hat | haben wir |
| Skalieren ungenau (K41: 5/15) | Test mit 15 Beispielen in `Tests` als Beleg | offen (Test anlegen) |
| Import verliert still Teile (K3, K26) | Prüfansicht markiert Unsicheres (R11) | haben wir |
| Deutsche Seiten schlecht erkannt (K23, K25) | Zerlegung in 8 Sprachen, deutsche Einheiten (EL, TL, Prise) | haben wir (Zielwert 95 % prüfen) |
| Abo-Ärger: verschwiegen, Abbuchung trotz Kündigung, Erinnerung fehlt (K1, K30, K33) | Bezahlseite `.calm`, Abbuchungstag sichtbar, Test freiwillig | haben wir |
| Liste nicht teilbar (K16) | Liste als Text teilen (R52) – kleiner Aufwand | fehlt noch |
| Mehrere Rezepte in einem Beitrag/Karussell (K15, K41) | Text mit mehreren Rezepten trennen | fehlt noch |
| Nährwerte falsch (K14) | keine Zahlen ohne Quelle (bewusst) | bewusst nicht |
| Sortierung/Zutaten ausschließen fehlt (K17, K20) | Sortieren + „ohne Zutat“-Filter | fehlt noch |

## 5. Die 5 wichtigsten Lücken („fehlt noch“)
1. **Teilen-Erweiterung** (R1) – der Hauptweg des Leitbilds; ohne sie ist Speichern aus Instagram/TikTok umständlicher.
2. **Einkaufsliste teilen/exportieren** (R52) – Haushalte mit zwei Einkaufenden; kleine Arbeit.
3. **Sicherung/Export und Import aus anderen Apps** (R63, R14) – Vertrauen ohne Konto, Umzug von Paprika/ReciMe.
4. **Tags, Filter und Sortierung** (R22, R23, R24 Favoriten-Ansicht) – Ordnen ab ca. 50 Rezepten.
5. **Gekocht-Verlauf / Planen verschieben** (R35, R42) – ReciMe hat seit 8.6.1 ein Koch-Tagebuch; wir speichern `lastCookedAt`, zeigen es nicht.
Danach: Kurzbefehle (R12), Papierkorb (R62), PDF (R34), Widget (R55), Wochenvorschlag (R43, Inhaber-Entscheidung).
