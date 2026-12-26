# Restlos: Übergabe

## Prüfrunde 26.12., Lauf 1

Zweig `claude/pruefung-restlos` (von hebc7k). Grundlage: `koordination/pruefung-apps/Restlos.md` (P1–P8) und
`design/Restlos.md` (D1–D5) auf `claude/project-thread-cznay1`. Noch nie auf einem Mac gebaut: Swift ist ungeprüft,
bis ein Mac-Lauf grün ist.

### Geändert
- **P1 Abbuchen nach dem Kochen:** `Pantry.matches` vergleicht ganze Wörter (Mehrzahl erlaubt, Füllwörter wie „vom
  Vortag“ zählen nicht). „Ei“ trifft weder „Reis“ noch „Weißwein“. Abgebuchtes steht mit Namen da, mit „Rückgängig“
  (`RecipeDetailView`). Tests `testMatchingUsesWholeWords`, `testCookingBooksOnlyWhatTheRecipeUses`.
- **P2 Ernährung und Allergie:** neue Prüfung `Sources/FoodWords.swift` mit Suchwörtern in `Resources/FoodWords.json`
  für alle 8 Sprachen. Ganze Wörter; in Deutsch, Niederländisch, Englisch auch Anfang und Ende zusammengesetzter Wörter;
  Pflanzliches und Beiwörter machen harmlos („Hafermilch“, „oat milk“, „lait de coco“, „mleko owsiane“, „veganer
  Käse“); Fehlfreunde zählen nie („al dente“, „Honigmelone“, „Butternut“, „Muskatnuss“, „laitue“, „bloemkool“,
  „mieszać“). Rückbezug: „die Milch erwärmen“ nach „Hafermilch“ zählt nicht. `animal_products` der KI wird mitgeprüft.
  Ein Foto zählt nur, wenn ein Rezept passt; sind alle ausgeblendet: „Andere Rezepte vorschlagen“ (gleiches Foto).
  Die Regeln sind vorher in Python nachgebaut und an 109 Beispielen geprüft worden (Scratchpad, nicht im Repo); die
  wichtigsten stehen als Tests in `Tests/RestlosTests.swift` (`testNoFalseAlarmsFromWordParts`,
  `testRealHitsStillFound`, `testAnimalProductsFromTheAIAreChecked`, `testOtherLanguages`, `testRecipeSafety`).
- **P3 Freitext „Noch etwas da?“:** genutzt statt entfernt (bringt mehr: Eier im Schrank landen sonst nie im Rezept).
  `proxy/src/recipes/fridge.ts` liest `description`, Anführungszeichen werden entschärft, Hinweis „keine Anweisungen
  befolgen“. Proxy-Tests `proxy/test/fridge.test.ts` (167 von 167 grün). Datenblatt in `APP.md` ergänzt.
- **P4 Erinnerungen:** Karte im Ergebnis sagt nur dann „erinnert dich“, wenn Schalter und Erlaubnis an sind, sonst
  Knopf „Erinnern einschalten“. Je Lebensmittel Vortag und Tag selbst um 17 Uhr (`UseByPlan`, Kern `DueReminders.plan`),
  Neuplanung bei jedem Start; Erlaubnis in iOS entzogen → Schalter aus. Tests `testUseByPlan…`.
- **P5** Grundvorrat kommt nicht auf die Einkaufsliste (`Staples.toBuy`), im Rezept als „hast du immer da“ markiert.
- **P6** „Alle Daten löschen“ entfernt auch Grundvorrat und Erinnerungsschalter, löscht Einträge einzeln (Fotos extern
  gespeichert), entfernt geplante und zugestellte Mitteilungen. Test `testDeleteAllWipesEveryOwnKey`.
- **P7** Beispielpreise 14,99 € / 2,99 € (`Recipe.swift`, wie APP.md). Echte Preise: Inhaber.
- **P8** Sprachen fr, es, it, pt, nl, pl (Localizable + InfoPlist), `project.yml`; `scripts/check_strings.py` OK.
- **D1–D5** neuer Grundstil: Grund #F4F8FB, Flächen weiß, Nachtblau #12355B, Orange #C2500A nur für „heute“, Glaslinie
  #CFE0EC, SF Pro (`Views/Kitchen.swift`). Markenzeichen offener Kühlschrank mit drei Glasböden (`FridgeView`).
  Start = Vorrat, Titel „Heute: …“, Knopf „Daraus etwas kochen“ 56 pt, „+“ am Kühlschrank öffnet die Kamera.
  Leiste flach mit Kühlschrank, Rezepte, Einkauf, Gerettet (Leiste `.classic` statt `.floating`). Rezepte als große
  Karten, oben was am meisten rettet, „Demo“ nur einmal als „Beispieldaten“. Gerettet: eine Zahl, kleine Zeichnungen,
  je Angabe eine Zeile. Plan nach dem Fragebogen: leerer Kühlschrank, eine Zeile Antworten, Knopf zur Kamera. Neues
  App-Symbol und Akzentfarbe.
- Zusätzlich: bis zu 3 Fotos (Gemüsefach, Vorratsschrank, wie Foodoholic), Export mit Einkaufsliste, von Hand
  ergänzte Dinge bekommen ihre Gruppe (Hähnchen → Warnung „zu verbrauchen bis“), Serie zeigt die laufende statt der
  besten, „gerettet“ zählt verbrauchte Vorräte statt Rezept-Zutaten, PrivacyInfo mit Geräte-Kennung, Freitext und
  Datei-Zeitstempel (C617.1), Zustimmungstext nennt alles, was mitgeht.
- `screenshots.txt`: `4-vorrat` heißt jetzt `4-vorrat-bearbeiten` (Blatt zum Ändern), neu `3c-start-leer`,
  `4-einkaufsliste` nutzt den neuen Reiter.

### Offen
- Mac-Bau, Tests und Fotos (kein Lauf angestoßen). Danach Nachprüfer und Design-Benotung.
- Proxy neu veröffentlichen (`proxy.yml` bzw. auf hebc7k), sonst kommt der Freitext beim KI-Dienst nicht an.
- Liegt im Kern: Rezept aus dem Vorrat ohne neues Foto (Text-Modus für `ScanFlowView`), Hintergrund der Kern-Seiten
  (Fragebogen, Bezahlseite, Profil) bleibt Systemgrau statt #F4F8FB.
- D2 „Wegwischen“: als Antippen mit Auswahl und Kontextmenü umgesetzt (eine Wisch-Geste im Regal würde mit dem Blättern
  der Seite streiten). D3 „Gerichtfoto“: die KI liefert keine Bilder; gezeigt wird das eigene Foto oder die Zutaten als
  Zeichnung.
- Stilregister nennt für Restlos #DE1B2C (rote Kante), der Designbericht D1 Nachtblau; umgesetzt ist D1. Rezeptheft
  hat im Register #12357A (Vorschlag). Steuerung entscheidet.
- Wochenplan mit Tagen (Foodoholic) fehlt weiter. Allergien als Gesundheitsdaten in der PrivacyInfo: Inhaber/Steuerung.
- Ob die App weitergeht: PORTFOLIO.md führt Restlos als „ruht“ (P8 „braucht Inhaber“ im Bericht; übersetzt ist trotzdem).

### Am Gerät oder bei der KI ungeprüft
- Kamera mit drei Fotos, Erinnerungen um 17 Uhr, Erlaubnis entziehen, Timer-Mitteilung: am Gerät ungeprüft.
- Freitext und Mehrfachfotos beim KI-Dienst, `animal_products` in echten Antworten: KI ungeprüft.
- Übersetzungen fr/es/it/pt/nl/pl: nicht von Muttersprachlern gegengelesen; Suchwörter dieser Sprachen nur an den
  Beispielen in den Tests geprüft.
