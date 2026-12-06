# Abgleich mit Cal AI, Nachzählung 6.12.2026 vormittags (nach D215–D221)

Zusammenfassung (Z1, gerechnet mit den Zahlen aus abgleich-calai-6-12.md):
- Vorher (6.12. früh): 43 ähnlich, 35 anders, 11 fehlt, 20 absichtlich anders. 89 Bildschirme sollen nachgebaut werden.
- Jetzt (vorsichtig gezählt): **49 ähnlich, 29 anders, 11 fehlt**. Dazu gehören:
  - +5 aus D215–D221 (Nr. 62, 64, 67, 44, 46),
  - +1 Nr. 74, weil Befund B behoben ist: die Stufe-2-Stellen lesen jetzt den Ab-Werk-Wert.
- Anteil ähnlich: 49 von 89 = 55 % (vorher 48 %). Vorhanden (ähnlich + anders): 78 von 89 = 88 %.
- Die fehlenden 11 Bildschirme sind:
  - die Fragebogen-Seiten Nr. 3, 8, 12, 15 und 18 (sie liegen im Kern, D213 ist nur ein Vorschlag),
  - Nr. 2, 23, 45, 81, 96 und 104 (Nr. 23 und 81 warten auf Niels: D47 bzw. D7).

Darunter der Bericht von Zugang 2 (docs/abgleich-z2.md, Paket GP-0052), unverändert:

---

# Abgleich mit dem Leitbild nach D215–D221 (D222, Paket GP-0052)

Stand: 6.12.2026, Zweig `claude/project-thread-rszyxa`, Kopf `454e1496` (enthält PR 116, 117, 118, 119, 120, 122, 123;
geprüft mit `git log`). Zugang 1 legt diese Datei als neue Fassung des Abgleichs im Projektordner ab.

## Wichtige Vorbemerkung: alte Datei nicht erreichbar

Der alte Abgleich vom 6.12. liegt nur im Projektordner des GainPlate-Strangs, nicht im Repo (auf keinem Zweig, auch nicht
in der Arbeitsumgebung von Zugang 2). Damit fehlen hier die vollständige Bildschirmliste (Inventar Nr. 1 bis etwa 105),
die alte Einstufung jedes Bildschirms und die alten Summen. Diese Zählung macht darum nur, was ohne die Datei sicher geht:

1. **Neu gezählt** werden die Bildschirme, die D215–D221 ändern sollten. Ihre alte Einstufung ist aus `AUFGABEN.md`
   bekannt: Der Abschnitt „Nachschub Z2 (6.12. 08:25 UTC)“ nennt sie ausdrücklich „„anders“ gezählte Bildschirme“.
2. **Summen** werden als Änderung gegenüber dem alten Stand angegeben (alt → alt ± Änderung). Zugang 1 setzt die alten
   Zahlen aus der Datei vom 6.12. ein.
3. Alle übrigen Bildschirme bleiben wie im alten Abgleich, außer bei Befund B (Schalter greift ab Werk nicht).

## Zählregel (vorsichtigste Auslegung)

- **ähnlich**: Ablauf und Bestandteile des Leitbild-Bildschirms sind da (eigene Gestaltung und eigene Texte, wie die
  Leitbild-Methode verlangt) **und** sie wirken in der TestFlight-Fassung **ab Werk**, ohne Startargument und ohne
  gespeicherten Schalter. Grundlage: `SurfaceStyle.current(defaults:)` mit `stage2Default` (SurfaceStyle.swift:183–190)
  und `NewSurface.isOn` (NewSurface.swift:26).
- **anders**: Der Bildschirm ist da, weicht aber in Ablauf oder Bestandteilen ab, oder das Neue wirkt nur mit
  Startargument bzw. rohem Schalter.
- **fehlt**: Es gibt keinen entsprechenden Bildschirm.
- Ist die Zuordnung zu einer Inventar-Nummer nicht sicher, zählt der vorsichtige Wert; der günstige Wert steht daneben.
- Bildpaare gab es für D215–D221 nicht (kein Mac). Belege sind darum Code-Stellen, nicht Bilder.

## Je Bildschirm (D215–D221)

| Inventar | Bildschirm | alt (6.12.) | neu | Beleg (rszyxa 454e1496) |
| --- | --- | --- | --- | --- |
| Nr. 62 | Mengen-Blatt (Mengen und Bestandteile) | anders | **ähnlich** | D215: je Bestandteil Gramm-Feld in der Zeile, Schnellwahl Weniger/Passt/Mehr, Summenzeile rechnet mit: `Views/MealResultView.swift:828–871`; Schalter über `current`: `MealResultView.swift:920`, `Z2ItemAmounts.swift:8–9`. Portionen in ½-Schritten und Änderungs-Plakette waren schon da (D53, D56). |
| Nr. 61 | Lebensmittel-Detail | anders | anders (günstig: ähnlich) | D215 sitzt nur im Foto-Ergebnis (`Views/Z2ItemAmountViews.swift:3`). Das Mengen-Blatt eines einzelnen Lebensmittels aus der Suche ändert D215 nicht. Ob der alte Abgleich Nr. 61 wegen der fehlenden Bestandteil-Liste als „anders“ zählte, ist ohne die alte Datei unklar. |
| Nr. 63 | Mahlzeit-Detail, Zahl antippen | anders | anders (günstig: ähnlich) | Wie Nr. 61: D215 ändert diesen Bildschirm nicht selbst. „Zurücksetzen auf den Ursprungswert“ fehlt weiter (D55: Ursprungswert wird nicht gespeichert). |
| Nr. 64 | Eigene Mahlzeit | anders | **ähnlich** | D217: Karten-Formular, Felder mit Einheit, Hauptknopf unten: `Views/OwnDishViews.swift:267` (Schalter), `:308` (neues Formular); Regeln `OwnFormRules.swift:8–9` über `current`. |
| Nr. 67 | Eigenes Lebensmittel | anders | **ähnlich** | D217: `Views/OwnFoodViews.swift:394–399` (Schalter, neues oder altes Formular), `:449` (neues Formular). |
| Nr. 74 | Eintrag-Detail (Antippen auf Heute) | anders | anders (mit Schalter: ähnlich) | Kopf mit kcal und Makros `Views/DiaryView.swift:993`, Bestandteile `:1065` (beides schon vorher da). Neu D216: „Werte geändert · Rückgängig“ `DiaryView.swift:1183, 1198, 1214, 1228` → `Z2EntryDetail.swift:18–24`. **Ab Werk unsichtbar:** die Meldung geht an die eine Rückgängig-Leiste, die nur mit rohem Schalter erscheint (`UndoBar.swift:56`, `Views/MealUndoOverlay.swift:15`); Löschen fällt auf die alte Leiste zurück (`MealCorrections.swift:228`). Siehe Befund B. |
| Nr. 44 | Hilfe / häufige Fragen | anders | **ähnlich** | D218: aufklappbare Fragen unter den Themen-Knöpfen, Antwort aus vorhandenen Artikeln: `Views/HelpCenterView.swift:37–60`; Schalter über `current`: `HelpFAQ.swift:29–36`. |
| Nr. 46 | Weitere Nährwerte (Heute, Karte 2) | anders | **ähnlich** | D219: drei kleine Ringe Ballaststoffe, Zucker, Natrium; im Schutzfall ohne Richtwerte: `Views/NewTodayPages.swift:58–62, 83`; Schalter über `current`: `Z2MicroRings.swift:9–10`. |
| Stufe-2-Nr. 16 (Inventar-Nr. im Repo nicht genannt) | Tagesübersicht (Antippen des Kalorienbereichs) | anders | anders (bewusst) | D220: je Wert „erreicht“/„noch offen“ mit Haken, ohne Punktzahl: `Views/NewDaySheet.swift:79–80`, `NewDayStatus.swift:25–26`, geöffnet aus `Views/NewTodayView.swift:172–173`. Das Leitbild zeigt eine Punktzahl; die fehlt hier mit Absicht (Schutz vor Druck, D30). Darum vorsichtig weiter „anders“, aber näher dran. |
| Stufe-2-Nr. 5 (Heute, erste Karte) | Ring bzw. „Teller“ | unverändert | unverändert | D221: nur mit eigenem Startargument `-z2Plate YES`, ab Werk aus, auch in TestFlight: `Z2Plate.swift:6–15`, `Views/NewTodayView.swift:435–446`. Ab Werk bleibt der Ring; die Einstufung ändert sich nicht. |

## Befund B: sechs Stufe-2-Stellen greifen ab Werk nicht

Diese Stellen lesen `stage2DefaultsKey` roh. Ohne gespeicherte Wahl ergibt das „aus“, obwohl Stufe 2 in TestFlight ab Werk
an ist (`SurfaceStyle.swift:183–190`). Was sie zeigen sollen, ist ab Werk also nicht zu sehen. Vorsichtig gezählt wird es
nicht als Annäherung an das Leitbild.

| Stelle | Betroffener Bildschirm | Folge für den Abgleich |
| --- | --- | --- |
| `UndoBar.swift:56` | Heute, Eintrag-Detail (Nr. 74), Suche, eigene Lebensmittel, Gewichtsliste | Die eine Rückgängig-Leiste (D199, D216) erscheint ab Werk nicht; es bleibt die alte Leiste. Nr. 74 bleibt darum „anders“. |
| `Views/NewProgressView.swift:65` | Fortschritt | „Tage mit Einträgen“ (D196) erscheint ab Werk nicht; weil `NewProgressSummary.showsStreaks` aus ist (`NewProgressSummary.swift:65`), zeigt die Seite ab Werk weder Serie noch Tage. D196 sollte Inventar Nr. 45 schließen: falls der alte Abgleich Nr. 45 deshalb als „ähnlich“ zählte, ist das ab Werk nicht gedeckt (vorsichtig: zurück auf „anders“, siehe Summen). |
| `Views/NewProfileView.swift:186` | Profil | Gruppen, einheitliche Symbole und Datenkarte (GP-0026) ab Werk aus (`@AppStorage` mit `false`). |
| `Z2SearchOrigin.swift:38` | Suche, Trefferliste | Herkunfts-Etikett (GP-0023) ab Werk aus (`Views/NewSearchSheet.swift:532`). |
| `Z2PhotoRange.swift:9` | Foto-Ergebnis | Spanne und Herkunft unter der großen Zahl (D197) ab Werk aus (`Views/MealResultView.swift:582`). |
| `Design/Stage2Wording.swift:20` | Texte vieler Bildschirme (u. a. Hilfe) | Stufe-2-Wortwahl ab Werk aus; es gelten die Texte der Stufe 1. |

Ob der alte Abgleich diese Stufe-2-Teile bei Profil, Suche, Foto-Ergebnis und Fortschritt mitgezählt hat, steht nicht im
Repo. Wenn ja, sind die betroffenen Zeilen vorsichtig um eine Stufe zurückzunehmen; Zugang 1 kann das mit der alten Datei
prüfen. Die Behebung (alle sechs Stellen über `SurfaceStyle.current(defaults:)` lesen) ist kein Teil dieses Pakets.

## Summen (alt → neu)

Alte Summen: aus der Datei vom 6.12. einzusetzen (hier „Ä“ = ähnlich, „A“ = anders, „F“ = fehlt).

| Zählung | ähnlich | anders | fehlt |
| --- | --- | --- | --- |
| vorsichtig (gilt) | Ä → **Ä + 5** | A → **A − 5** | F → **F** |
| günstig (obere Grenze) | Ä → Ä + 8 | A → A − 8 | F → F |
| vorsichtig, falls alt Nr. 45 als „ähnlich“ gezählt | Ä → Ä + 4 | A → A − 4 | F → F |

- Vorsichtig neu „ähnlich“: Nr. 62, 64, 67, 44, 46 (5 Bildschirme).
- Günstig zusätzlich: Nr. 61, 63 (Zuordnung von D215 unklar) und Nr. 74 (nur mit Schalter, Befund B).
- Bleiben „anders“: Nr. 61, 63, 74, Tagesübersicht (bewusst ohne Punktzahl).
- „fehlt“ ändert sich nicht: D215–D221 bauen keinen neuen Bildschirm. Aus `AUFGABEN.md` bekannt als „fehlt“: die
  Fragebogen-Seiten Nr. 3, 8, 12, 15, 18 (D213: nur Vorschlag, liegen im Kern).

## Größte verbleibende Lücken

1. **Befund B**: sechs Stufe-2-Stellen greifen ab Werk nicht. Größter Hebel, weil eine kleine Änderung gleich mehrere
   Bildschirme betrifft (Nr. 74, Fortschritt/Nr. 45, Profil, Suche, Foto-Ergebnis, Texte).
2. Fehlende Fragebogen-Seiten Nr. 3, 8, 12, 15, 18 (Kern; nur Vorschlag nach D213).
3. Weiter „anders“ mit offenem Paket (Abschnitt „Nachschub Z2 (6.12. 09:35 UTC)“, D229–D236, alle noch offen): Nr. 1
   Willkommen, 16 Wöchentliches Tempo, 30 Fertiger Plan, 48 Wasser, 79 vor dem ersten Fortschrittsfoto, 84 BMI-Erklärung,
   94 Erscheinungsbild, 101 Ringfarben im Profil.
4. Nr. 61 und 63: Bestandteile mit Gramm-Feld nur im Foto-Ergebnis, nicht im Lebensmittel- und Mahlzeit-Detail;
   „Zurücksetzen auf den Ursprungswert“ fehlt (D55).
5. Wartet auf Niels, darum nicht gezählt: D7 (Verbrauch zum Tagesziel), D20 (deutsche Lebensmittel-Liste), D47
   (Fragebogen-Seite „Verbrannte Kalorien zum Tagesziel?“).

## Unklarheiten

- Die alte Datei mit Methode, Bildschirmliste und Summen ist im Repo nicht vorhanden. Darum nur Änderungen statt
  absoluter Summen, und vorsichtige Auslegung: „ähnlich“ nur, wenn es ab Werk in TestFlight wirkt.
- D215 nennt Nr. 61–63 zusammen, baut aber nur im Foto-Ergebnis. Welche der drei Nummern davon betroffen sind, ist ohne
  alte Datei nicht sicher; vorsichtig zählt nur Nr. 62.
- Die Tagesübersicht (Stufe-2-Nr. 16) hat im Repo keine Inventar-Nummer; sie ist darum nur als Zeile geführt.
- Ob die alte Zählung die TestFlight-Fassung ab Werk oder die Fassung mit eingeschaltetem Schalter meinte, steht nicht im
  Repo. Mit eingeschaltetem Schalter wäre Nr. 74 „ähnlich“ (dann günstige Zeile).
- Ohne Bildpaare ist „ähnlich“ nur am Code geprüft, nicht am Bild.
