# JagdKarte Nachprüfung Runde 2 · c0a63b34a (gegen 2f57862a8) · nur Quelltext
Kompilierbarkeit: 5891b8ea0 (enthält 7690cdd8f + D3) baute im Fotolauf 50935932950 (success). Neu nur in c0a63b34a: Forms/PlanView/ProfileScreen/Recipe – kein Kompilierfehler gefunden (Canvas CGFloat×Double implizit ok, Section{}footer:{} ok, Button(String) ok). CI 50940946105 läuft noch. Keine Änderung an Packages/, proxy/, .github/.

| ID | Urteil | Beleg | was fehlt |
|---|---|---|---|
| R1-D6 Speichern ohne Wildart | bestanden | Forms.swift:160 `.disabled(coord == nil \|\| !speciesPicked)`; Bearbeiten setzt speciesPicked (Forms.swift:181) | – |
| R1-P2a Bearbeiten behält Ort | bestanden | Forms.swift:193-199 (editing → h.coord, nur anderer Sitz ändert) | – |
| R1-D4 Kirrung/Kamera | bestanden | MapScreen.swift:375-376 Sichtung ohne Sitz (facilityID nil); Menü-Sichtung nur an Sitzen :387 | – |
| R1-P4a/D5 Uhr läuft mit | bestanden, Randfall | SitView.swift:70-76 (60-s-Takt, followNow) | Vorab gewählter „morgen“ wird nach Mitternacht heute, followNow bleibt false → Uhr/Restzeit eingefroren auf alter Uhrzeit (onChange feuert nicht). Rückkehr aus Hintergrund bis 60 s alt |
| R1-P4b Stundenwind bei Handwind | bestanden | WindStore.swift:123-124 wantHourly unabhängig von Handwert; :132 Handwert nicht überschrieben | – |
| R1-P3a Fehlertext beim Ausschalten | bestanden | MapScreen.swift:563 → WindStore.forecastSwitchedOff() :150 | – |
| R1-P6 AT/CH an Strecke | bestanden | LogView.swift:17, 127-130 | siehe P6-neu |
| R1-P7 Anlagedatum | bestanden | ProfileScreen.swift Backup R/F `created`, restore :191/:200; Test JagdKarteTests.swift:135-147 | – |
| R1-D3 Namen überdecken | nur am Gerät | MapScreen.swift:75 `let hidden = hiddenNames(proxy)`, :407-419; Sitze/passend zuerst | Breite geschätzt (7,5 pt/Zeichen); Neuberechnung nur bei Body-Neuaufbau |
| R1-D1 Beige | offen (begründet) | – | unverändert |
| D8 Abschuss | durchgefallen (Foto) / Code teils | Titel JKFont.heading(28)=Semibold (Forms.swift:73, Fonts.swift:11); Etikett weg :79; Sitz·Zeit 17 pt + Koord. 13 pt :127-136; Knopf-Grund deckend :163 | (1) Foto 4-abschuss: RootView.swift:80 öffnet ohne Sitz/Ort → coord = Reviermitte (DemoData 50.5050/9.2400), nächster Sitz Bachsitz ~300 m >150 m (Forms.swift:225) → Zeile zeigt „Ort · heute …“ + Koordinaten, nicht Sitzname. (2) `@State date = Date()` (Forms.swift:51) statt ScreenshotSupport.now → Foto zeigt weiter echte CI-Uhrzeit (z. B. 0:58) neben 9:41. (3) „— kg“ steht links vom Stepper, nicht zwischen − und +. (4) deaktiviert = accent 40 % (Kern Components.swift:73), nicht #C9CCD1 |
| D9 Plan | bestanden (Code), Bild nur am Gerät | PlanView.swift: keine Karten/Symbole/Nummernkreise; Canvas 220 pt, Ecken 20, Fahnen 40°/28-17-8 %; Zahl 15 Semibold ink, Text 17; Datenschutz 13 pt direkt über Knopf | Canvas-Grund fest #EEF3F1 → im Dunkelmodus heller Block auf Schwarz; kein ScrollView (kleines Gerät + große Schrift ungeprüft); Sitzpunkte sind weiß mit Farbring |
| D11 Bundesland-Liste | bestanden (durch Entfernen) | Recipe.swift:140-156 nur welcome+role; screenshots.txt:3 1-fragebogen-rolle | Abnahme (16 Länder, 13 sichtbar) gegenstandslos; Auswahl nur noch Picker in Ich (ProfileScreen.swift:67) ohne Erklärung |
| D12 Ich | bestanden (Code), Bild nur am Gerät | keine Section-Header (ProfileScreen.swift:29-100); Sichern/Einlesen als Zeilen mit Pfeil :71-76, rowLabel :130; Fußtext me.backup.short; kein Stern :85; 7-ich hell (screenshots.txt:11), dunkel zusätzlich 9-ich-dunkel | „Premium ansehen“, „Abo wiederherstellen“ in AccentColor #C84A00 (Assets AccentColor), nicht #111214 |
| D7/D10 Kern | nicht verschlechtert | keine Datei unter Packages/ geändert | – |
| Texte neu | bestanden | form.todayAt, me.backup.short in allen 8 Localizable.strings + strings_gen.py:200-201 + i18n/*.json | „— kg“ fest im Code (Forms.swift:109), unkritisch |
| P6-neu Region still Hessen | durchgefallen (Rückschritt) | Region-Frage weg; Standard HuntingRegion.he (SitView.swift:16, LogView.swift:17) | Nutzer in AT/CH sehen law.deOnly nur, wenn sie selbst in Ich umstellen; Region wirkt für alle 16 DE-Länder nichts (Zeile ohne Wirkung, P6-Titel) |
| Versprechen: Rolle | durchgefallen (alt, jetzt einzige Frage) | q.role.sub „Damit die App passend startet.“ (strings_gen.py:152); Antwort „role“ nirgends gelesen (git grep: nur Recipe.swift:148) | Wirkung einbauen oder Satz/Frage streichen |
| Versprechen: STORE.md | durchgefallen | STORE.md:26 und :457 „für die Jagd in DE, AT und CH gebaut (Bundesland/Land-Auswahl, § 19 BJagdG)“ | AT/CH nach deutschem Recht (law.deOnly); Satz überzieht |
| Veraltete Doku | Hinweis | BEGRUENDUNG.md:139 „Fragebogen: Begrüßung, Bundesland, Anzahl Reviere“; BEGRUENDUNG.md:125 „Sichern / Einlesen nebeneinander“ | anpassen |
| Altersklassen je Land | bestanden | kein Nutzertext verspricht es; nur Code-Kommentar Game.swift:308 | Kommentar „für Altersklassen-Bezeichnungen“ stimmt nicht |
| VORSTELLUNG.md | bestanden | :13 Altersklasse je Wildart (gebaut), :23 Jagdzeiten als offen | – |
