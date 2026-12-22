# Prüfung und Verbesserung aller Apps (Inhaber, 22.12.2026) – gilt gleich für Zugang 1 und Zugang 2
Niels: „Prüfe kritisch alle Funktionen … ob das wirklich umgesetzt wird, was es machen soll … in Emulatoren … alle Funktionen des Branchenführers, dazu ein oder zwei gute von Nr. 2 und 3 … Design absolut top und nicht KI … Aufgaben präzise definieren, umsetzen, am Ende mit einem Prüfer nachprüfen … autonom bis zum Ende.“
**Zwei getrennte Aufgaben:** A = TestFlight-Installation (liegt bei Apple, siehe protokoll/testflight-stand.md). B = diese Prüfung. B wartet nie auf A.

## Je App, am Stück
1. **Soll-Liste:** jede Funktion des Marktführers + 1–2 der besten von Nr. 2 und Nr. 3 + ausdrückliche Wünsche von Niels (entscheidungen/<id>.md). Eine Zeile je Funktion.
2. **Ist-Prüfung von der Taste bis zur Wirkung.** Stufen: geht · halb · **Schein** (Beispieldaten, Attrappe, Knopf ohne Wirkung, Text verspricht mehr) · fehlt.
   „geht“ gibt es nur mit Beleg aus dem Simulator (UI-Test, Bildschirmfoto oder Test der Wirkung). Quelltext allein = höchstens „halb“. Eigene Papiere der App sind kein Beleg.
   Auch prüfen: leerer Zustand, kein Netz, verweigerte Berechtigung, Neustart (Daten noch da?), lange Texte, 8 Sprachen, dunkel, große Schrift, Bezahlseite.
   Was der Simulator nicht kann (Kamera, Bluetooth, Hintergrund-GPS, echte Fremdseiten): nachbauen (Beispielfoto, Ersatzgerät, nachgebaute Seite) und als „am Gerät ungeprüft“ kennzeichnen.
3. **Design:** Blindprüfung der echten Bildschirmfotos durch einen frischen Unter-Agenten ohne Vorwissen, neben Bildern des Marktführers: leicht/modern? von Menschen gemacht oder KI? woran erinnert es? Maßstab koordination/DESIGN_STANDARD.md. Unter 9 von 10 = Aufgabe (Inhaber 22.12.: „8 von 10 reicht nicht“).
4. **Aufgaben** in `koordination/pruefung-apps/<App>.md`: ID, Problem, genaue Änderung (Datei), Abnahme (woran man es im Simulator erkennt), braucht Inhaber ja/nein. Schein zuerst, dann fehlende Kernfunktionen, dann Design, dann Feinheiten.
5. **Umsetzen** auf dem App-Zweig, je Funktion mit Test der Wirkung. Änderungen bündeln: ein Mac-Lauf je App und Runde.
6. **Unabhängiger Nachprüfer (Pflicht, beide Zugänge):** ein frischer Unter-Agent, der nicht gebaut hat. Er bekommt nur Aufgabenliste, Zweig, Testergebnis und **neue** Bildschirmfotos.
   a) Funktion: versucht jede Aufgabe zu widerlegen; je ID bestanden/durchgefallen mit Beleg.
   b) Design: vergibt die fünf Noten neu, ohne die alten zu kennen (`design/_AUFTRAG.md`). Ziel: jede Note mindestens **9**. Der Prüfer erfährt das Ziel nicht und begründet jede Note mit dem Bild, damit niemand Noten schönt.
   Nicht erreicht → **nächster Lauf**: neue Aufgaben, umsetzen, wieder ein anderer frischer Nachprüfer. So lange, bis erreicht (Inhaber 22.12.). Bringt ein Lauf bei einer Aufgabe keine Verbesserung mehr, den Weg wechseln statt wiederholen; geht es nur mit dem Inhaber weiter, genau das vermerken und mit der nächsten App weitermachen.
   Ergebnis jedes Laufs nach `nachpruefung/<App>.md` (Lauf-Nr., Datum, IDs, Noten vorher/nachher).
7. Fertig = Nachprüfer hat alle Aufgaben bestanden gemeldet und alle Design-Noten sind mindestens 9, oder es fehlt nur noch, was „braucht Inhaber“ ist. Wer gebaut hat, darf nie selbst „bestanden“ eintragen. Stand in der Tabelle unten, neue TestFlight-Fassung hochladen, nächste App.
Muster: Wiederwert (Zweig claude/project-thread-e4wcma, `qa/boersen-formulare.js`, `Tests/MarketWindowFormTests.swift`).

## Schon gefunden, gilt für alle
- **KI-Dienst:** kannte 17 neue App-Anweisungen nicht (nur auf App-Zweigen). Am 22.12. alle 49 veröffentlicht (Lauf 50921348570). Neue/geänderte Anweisungen künftig immer sofort auf hebc7k; prüfen mit `ki-dienst-pruefen.yml`.
- **OpenAI-Guthaben leer:** alle 49 antworten „paused“. Bis zum Aufladen (nur Niels) Foto-Abläufe mit Beispiel-Ergebnis prüfen und als „KI ungeprüft“ führen, nie als „geht“.
- **Bezahlseite nur DE/EN:** bei FR/ES/IT/PT/NL/PL erscheint sie deutsch. Kern-Texte (Packages/PhotoCore/…/Resources) in alle 8 Sprachen übersetzen. **Erste Aufgabe für Zugang 2**, danach Kern in alle App-Zweige.
- **Fotoerkennung zählt nicht (Inhaber 22.12.):** Sie ist ein Dienst von OpenAI, nicht die App. Sie wird später einmal gesammelt nachgetestet und hält nie eine Aufgabe auf. Alles andere durchgehend prüfen und verbessern, kein Leerlauf.
- **Berechtigungen gehen beim Hochladen verloren:** `testflight.yml` baut unsigniert; Apple Health (Hausrunde), Apple Wetter (JagdKarte) u. a. fehlen dann sehr wahrscheinlich. Lösung steht auf vpn-leitbild, gehört nach hebc7k.
- **`Reminders.scheduleOnce` im Kern streicht die Sekunden:** Meldungen „gleich“ kommen fast nie an (Preiswacht).
- **Ohne TestFlight testen:** private Installationsseite `testapps/` auf hebc7k (Lauf „Test-Apps · bauen“). Adresse kennt nur der Inhaber und die Steuerung.
- Kamera-/Foto-Hinweistext in allen Sprachen Pflicht (Apple lehnte Gradino deshalb ab).

## Reihenfolge und Verteilung (Inhaber 22.12.: Zugang 2 bekommt mehr, er hat zu wenig zu tun)
- **Zugang 1: nur Nr. 1–8.**
- **Zugang 2: alles andere**: Nr. 9–59, dazu die weiteren Projekte (Repo nielspiter/apotheken-gehirn, Datei `aufgaben/ZUGANG2_AUFTRAG_2026-12-22.md`; dort, weil dieses Repo öffentlich ist).
- Zugang 2 arbeitet mit 3–4 Unter-Agenten gleichzeitig, je App ein eigener Arbeitsbaum. Vor Beginn „in Arbeit Z2 + Zeit“ in die Zeile schreiben und pushen; belegte Zeilen überspringen.
- Reihenfolge für Zugang 2: Nr. 10–18 (Funktionsbericht liegt vor, sofort umsetzen), dann 19–43 (Designbericht liegt vor, Funktion noch prüfen), dann 44–59 (alter Aufbau, neuer Grundstil).
- Kern-Verbesserungen vom 22.12. (8 Sprachen, Sofort-Erinnerungen) in jeden App-Zweig holen: Commit 4e7bac5b8 auf hebc7k (`git cherry-pick`, nur Packages/).
- Hilfen: `werkzeug/scan.py`, `werkzeug/holen.py` + `blatt.py` (Bildblätter), Aufträge für Prüfer `_AUFTRAG_FUNKTION.md`, `design/_AUFTRAG.md`.

## Stand

| Nr. | App | Zweig claude/… | Auffällig (automatische Zählung 22.12., kein Urteil) | Stand |
|---|---|---|---|---|
| 1 | Wiederwert | project-thread-e4wcma | 2 abgeschaltete Teile | **Z1** · Lauf 1 umgesetzt (4ccde28ef, Mac-Lauf 50927794960 grün), nachgeprüft: noch nicht bestanden, Noten neue Oberfläche noch nicht benotet ([Bericht](nachpruefung/Wiederwert.md)) → **in Arbeit Z1 (Lauf 2)** · Einstellen bei Börsen neu gebaut 22.12., Mac-Lauf 50922007132; Rest der Funktionen offen · Design bewertet ([Bericht](design/Wiederwert.md)) |
| 2 | Startbahn | flugtracker-leitbild | – | **Z1** · Lauf 1 umgesetzt (0750d8787, Mac-Lauf 50965197709 grün), nachgeprüft: noch nicht bestanden, Noten 8/7/7/7/6 ([Bericht](nachpruefung/Startbahn.md)) → **in Arbeit Z1 (Lauf 2)** · geprüft 22.12. (Bericht [Startbahn.md](Startbahn.md)): 7 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Startbahn.md)) |
| 3 | Paketlotse | paket-leitbild | wenig Tests (12) | **Z1** · Lauf 1 umgesetzt (09088d2fe, Mac-Lauf 50928072617 grün), nachgeprüft: noch nicht bestanden, Noten 7/7/7/8/5 ([Bericht](nachpruefung/Paketlotse.md)) → **in Arbeit Z1 (Lauf 2)** · geprüft 22.12. (Bericht [Paketlotse.md](Paketlotse.md)): 8 Aufgaben offen, umsetzen · Design offen (keine Bilder) |
| 4 | Preiswacht | preisalarme-leitbild | – | **Z1** · Lauf 1 umgesetzt (f856523c2, Mac-Lauf 50931053200 grün, danach kleine Änderung), nachgeprüft: noch nicht bestanden, Noten 8/8/8/6/6 ([Bericht](nachpruefung/Preiswacht.md)) → **in Arbeit Z1 (Lauf 2)** · geprüft 22.12. (Bericht [Preiswacht.md](Preiswacht.md)): 8 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Preiswacht.md)) |
| 5 | Boerse | boerse-leitbild | – | **Z1** · Lauf 1 umgesetzt (bd773082c, Mac-Lauf 50960770748 grün), nachgeprüft: noch nicht bestanden, Noten 8/7/7/8/7 ([Bericht](nachpruefung/Boerse.md)) → **in Arbeit Z1 (Lauf 2)** · geprüft 22.12. (Bericht [Boerse.md](Boerse.md)): 8 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Boerse.md)) |
| 6 | Heimtunnel | vpn-leitbild | – | **Z1** · Lauf 1 umgesetzt (f244577aa, Mac-Lauf 50956022027 grün), nachgeprüft: noch nicht bestanden, Noten 8/8/8/8/7 ([Bericht](nachpruefung/Heimtunnel.md)) → **in Arbeit Z1 (Lauf 2)** · geprüft 22.12. (Bericht [Heimtunnel.md](Heimtunnel.md)): 7 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Heimtunnel.md)) |
| 7 | Schaltpult | fernbedienung-leitbild | Text „noch nicht möglich“ | **Z1** · Lauf 1 umgesetzt (80a03c83b, Mac-Lauf 50956081195 grün), nachgeprüft: noch nicht bestanden, Noten 8/7/8/8/6 ([Bericht](nachpruefung/Schaltpult.md)) → **in Arbeit Z1 (Lauf 2)** · geprüft 22.12. (Bericht [Schaltpult.md](Schaltpult.md)): 8 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Schaltpult.md)) |
| 8 | Hausrunde | laufen-leitbild | – | **Z1** · Lauf 1 umgesetzt (30ac13626, Mac-Lauf 50939148732 grün), nachgeprüft: noch nicht bestanden, Noten 8/9/9/8/7 ([Bericht](nachpruefung/Hausrunde.md)) → **in Arbeit Z1 (Lauf 2)** · geprüft 22.12. (Bericht [Hausrunde.md](Hausrunde.md)): 8 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Hausrunde.md)) |
| 9 | JagdKarte | jagdkarte-leitbild | wenig Tests (9) | **Z2** · **noch nicht bestanden, weiter in Arbeit Z2** (Design-Noten unter 9; Nachprüfung 3 Runden, Design R3 8/7/8/7/6 → D13–D17 umgesetzt; CI 50958651921 grün, 15 Tests) · braucht Inhaber: P5 Jagdzeiten (Netzfreigabe), App-Eintrag für TestFlight · nur am Gerät: P2, P3, D3 · Kern D7/D10 gemeldet ([Bericht](JagdKarte.md)) · Design ([R1](design/JagdKarte.md), [R2](design/JagdKarte-runde2.md), [R3](design/JagdKarte-runde3.md)) |
| 10 | Hausakte | scanner-leitbild | 1 abgeschaltete Teile | **Z2** · **in Arbeit Z2, Stand 22.12. 08:20 Wien, Chat „Alle Apps zu TestFlight (Konto 2)“** · umgesetzt 22.12. (laut Bauer P1–P7, P8 ohne Unterschrift, D1–D5; CI 50950355855 grün, 39 Tests), Nachprüfung Lauf 1: **nicht bestanden** (Noten 8 · 7,5 · 8 · 7,5 · 6,5; P1, P7, D2 halb, 8 weitere Fehler, [Bericht](nachpruefung/Hausakte.md)), **Lauf 2 in Arbeit** · geprüft 22.12. (Bericht [Hausakte.md](Hausakte.md)): 8 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Hausakte.md)) |
| 11 | Lichtprobe | fotobearbeitung-leitbild | wenig Tests (14) | **Z2** · **in Arbeit Z2, Stand 22.12. 08:20 Wien, Chat „Alle Apps zu TestFlight (Konto 2)“** · umgesetzt 22.12. (laut Bauer P1–P8, D1–D5; CI 50979594191 grün; Fotos 50983776463), Nachprüfung Lauf 1: **nicht bestanden** (Noten 8,5 · 8 · 8,5 · 7,5 · 7,5; Hell/Dunkel und Horizont schlagen bei guten Fotos falsch an, [Bericht](nachpruefung/Lichtprobe.md)), **Lauf 2 in Arbeit** · geprüft 22.12. (Bericht [Lichtprobe.md](Lichtprobe.md)): 8 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Lichtprobe.md)) |
| 12 | Lichtung | speicher-leitbild | – | **Z2** · **in Arbeit Z2, Stand 22.12. 08:20 Wien, Chat „Alle Apps zu TestFlight (Konto 2)“** · umgesetzt 22.12. (laut Bauer P1–P8, D1–D6; CI 50960147661 grün, 65 + 2 Tests; Fotos 50960683259), Nachprüfung Lauf 1: **nicht bestanden** (Noten 8,5 · 8 · 8 · 7,5 · 7; Wege zum ungewollten Löschen, nicht öffentliches iOS-Feld, [Bericht](nachpruefung/Lichtung.md)), **Lauf 2 in Arbeit** · geprüft 22.12. (Bericht [Lichtung.md](Lichtung.md)): 8 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Lichtung.md)) |
| 13 | Wortlaut | mitschrift-leitbild | wenig Tests (11) | **Z2** · **in Arbeit Z2, Stand 22.12. 08:20 Wien, Chat „Alle Apps zu TestFlight (Konto 2)“** · geprüft 22.12. (Bericht [Wortlaut.md](Wortlaut.md)): 8 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Wortlaut.md)) |
| 14 | Monatsrest | haushaltsbuch-leitbild | – | **Z2** · geprüft 22.12. (Bericht [Monatsrest.md](Monatsrest.md)): 8 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Monatsrest.md)) |
| 15 | Notenpult | instrument-leitbild | – | **Z2** · geprüft 22.12. (Bericht [Notenpult.md](Notenpult.md)): 7 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Notenpult.md)) |
| 16 | Restitu | sammelklagen-leitbild | Programm liegt in Apps/Restitu | **Z2** · **in Arbeit Z2 seit 22.12. 01:20 Wien** · umgesetzt 22.12.: P1, P3–P6, D1–D4, P2/D5 teilweise (CI 50933979250 grün, 63 Tests); Fotos-Lauf 50934340087 wartet auf Mac, dann Nachprüfung · P7 braucht Inhaber · geprüft 22.12. (Bericht [Sammelklagen.md](Sammelklagen.md), App-Ordner Restitu): 7 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Restitu.md)) |
| 17 | Zeilenweise | uebersetzer-leitbild | wenig Tests (12) | **Z2** · **in Arbeit Z2 seit 22.12. 08:16 Wien (3 Prüfung › Nr. 17–21)** · geprüft 22.12. (Bericht [Zeilenweise.md](Zeilenweise.md)): 7 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Zeilenweise.md)) |
| 18 | Handfest | handfest-erechnung | 1 abgeschaltete Teile, Text „noch nicht möglich“ | **Z2** · **in Arbeit Z2 seit 22.12. 08:16 Wien (3 Prüfung › Nr. 17–21)** · geprüft 22.12. (Bericht [Handfest.md](Handfest.md)): 8 Aufgaben offen, umsetzen · Design bewertet ([Bericht](design/Handfest.md)) |
| 19 | Astrologie | astrologie-leitbild | – | **Z2** · **in Arbeit Z2 seit 22.12. 08:16 Wien (3 Prüfung › Nr. 17–21)** · Design bewertet ([Bericht](design/Astrologie.md)) |
| 20 | Autolupe | fahrzeugcheck-leitbild | Text „noch nicht möglich“ | **Z2** · **in Arbeit Z2 seit 22.12. 08:16 Wien (3 Prüfung › Nr. 17–21)** · Design bewertet ([Bericht](design/Autolupe.md)) |
| 21 | Bauchgefuehl | schwangerschaft-leitbild | – | **Z2** · offen · Design bewertet ([Bericht](design/Bauchgefuehl.md)) |
| 22 | BibelGlaube | bibel-leitbild | – | **Z2** · **in Arbeit Z2 seit 22.12. 08:16 Wien (3 Prüfung › Nr. 22–28)** · Funktionsprüfung und Umsetzung · Design bewertet ([Bericht](design/BibelGlaube.md)) |
| 23 | Blattkunde | pflanzen-leitbild | wenig Tests (10) | **Z2** · **in Arbeit Z2 (Lauf 3)** · Lauf 2 (Code bfb0edac9, CI 50974448084 grün, 23 Tests): bestanden P1 P3 P5 P6 P7 P8 D1 D2 D4 D5 D6 D7 D10 D11 D12, teilweise P2 (Kern) P4 D3 (Kern) D8 D9 (größtenteils Kern), Noten 7,5/7/7,5/7,5/7 → Lauf 3 (D13–D17, Rest P4/D8) · Lauf 1: Noten 8/7/7,5/7,5/6,5 ([Nachprüfung](nachpruefung/Blattkunde.md)) · P2/D3/D9/D10 brauchen Kern |
| 24 | Fangbuch | fangbuch-leitbild | 2 abgeschaltete Teile | **Z2** · **in Arbeit Z2 (Lauf 2) seit 22.12. 12:24 Wien (3 Prüfung › Nr. 22–28)** · Lauf 1 (8d8c236cc, CI 51001827821 grün, 83 Tests) nachgeprüft: nicht bestanden, P1 durchgefallen, P2/P5/P8 teilweise, Bilder fehlen ([Nachprüfung](nachpruefung/Fangbuch.md)) · braucht Inhaber: P7 Karte (neuer Datenweg), P15 Netzfreigabe für amtliche Regel-Seiten ([Bericht](Fangbuch.md)) · Design bewertet ([Bericht](design/Fangbuch.md)) |
| 25 | Fundwert | fundwert-leitbild | – | **Z2** · **in Arbeit Z2 seit 22.12. 08:16 Wien (3 Prüfung › Nr. 22–28)** · Funktionsprüfung und Umsetzung · Design bewertet ([Bericht](design/Fundwert.md)) |
| 26 | GainPlate | gp-0356-auswahl | 8 abgeschaltete Teile, Text „noch nicht möglich“ | **Z2** · **in Arbeit Z2 seit 22.12. 08:17 Wien (3 Prüfung › Nr. 22–28)** · Funktionsprüfung und Umsetzung · Design bewertet ([Bericht](design/GainPlate.md)) |
| 27 | Haltungscheck | training-leitbild | – | **Z2** · offen · Design bewertet ([Bericht](design/Haltungscheck.md)) |
| 28 | Kartenwert | kartenwert-leitbild | – | **Z2** · offen · Design bewertet ([Bericht](design/Kartenwert.md)) |
| 29 | MedizinWissen | medizinwissen-leitbild | wenig Tests (8) | **Z2** · offen · Design bewertet ([Bericht](design/MedizinWissen.md)) |
| 30 | Nachgefragt | kichat-leitbild | – | **Z2** · offen · Design bewertet ([Bericht](design/Nachgefragt.md)) |
| 31 | Pendelplan | eltern-leitbild | 2 abgeschaltete Teile | **Z2** · vorgemerkt 22.12. 08:20 Wien für Chat „Alle Apps zu TestFlight (Konto 2)“, noch nicht begonnen · Design bewertet ([Bericht](design/Pendelplan.md)) |
| 32 | Pulsbuch | blutdruck-leitbild | wenig Tests (12) | **Z2** · vorgemerkt 22.12. 08:20 Wien für Chat „Alle Apps zu TestFlight (Konto 2)“, noch nicht begonnen · Design bewertet ([Bericht](design/Pulsbuch.md)) |
| 33 | Rezeptheft | rezepte-leitbild | – | **Z2** · vorgemerkt 22.12. 08:20 Wien für Chat „Alle Apps zu TestFlight (Konto 2)“, noch nicht begonnen · Design offen (keine Bilder) |
| 34 | Rotstift | hausaufgaben-leitbild | Text „noch nicht möglich“ | **Z2** · **in Arbeit Z2 seit 22.12. 01:15 Wien (Prüfung, Chat Hausaufgaben Teil 2)** · Design bewertet ([Bericht](design/Rotstift.md)) |
| 35 | SchlafTagebuch | schlaf-leitbild | wenig Tests (11) | **Z2** · **in Arbeit Z2 seit 22.12. 08:16 Wien (3 Prüfung › Nr. 35–43 Schlaf bis Zyklus)** · Design bewertet ([Bericht](design/SchlafTagebuch.md)) |
| 36 | Verabredet | partnersuche-leitbild | – | **Z2** · **in Arbeit Z2 seit 22.12. 08:16 Wien (3 Prüfung › Nr. 35–43 Schlaf bis Zyklus)** · Design bewertet ([Bericht](design/Verabredet.md)) |
| 37 | Vorfahrt | fuehrerschein-leitbild | wenig Tests (10) | **Z2** · **in Arbeit Z2 seit 22.12. 08:16 Wien (3 Prüfung › Nr. 35–43 Schlaf bis Zyklus)** · Design bewertet ([Bericht](design/Vorfahrt.md)) |
| 38 | Wandklar | wandklar-leitbild | – | **Z2** · **in Arbeit Z2 seit 22.12. 08:16 Wien (3 Prüfung › Nr. 35–43 Schlaf bis Zyklus)** · Design bewertet ([Bericht](design/Wandklar.md)) |
| 39 | Wegbuch | fahrtenbuch-leitbild | 1 abgeschaltete Teile | **Z2** · offen · Design bewertet ([Bericht](design/Wegbuch.md)) |
| 40 | Wohnidee | einrichten-leitbild | wenig Tests (5), Text „noch nicht möglich“ | **Z2** · offen · Design bewertet ([Bericht](design/Wohnidee.md)) |
| 41 | Wortfang | sprachen-leitbild | – | **Z2** · offen · Design bewertet ([Bericht](design/Wortfang.md)) |
| 42 | Zutatenklar | zutatenklar-leitbild | 1 abgeschaltete Teile | **Z2** · offen · Design bewertet ([Bericht](design/Zutatenklar.md)) |
| 43 | Zyklus | zyklus-leitbild | – | **Z2** · offen · Design bewertet ([Bericht](design/Zyklus.md)) |
| 44 | Briefklar | pruefung-briefklar | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · **in Arbeit Z2 seit 22.12. 08:17 Wien (3 Prüfung › Nr. 44–51 ältere Apps)** · Design bewertet ([Bericht](design/Briefklar.md)) |
| 45 | Entdeckerfuchs | pruefung-entdeckerfuchs | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · **in Arbeit Z2 seit 22.12. 08:17 Wien (3 Prüfung › Nr. 44–51 ältere Apps)** · Design bewertet ([Bericht](design/Entdeckerfuchs.md)) |
| 46 | Farbsaison | pruefung-farbsaison | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · **in Arbeit Z2 seit 22.12. 08:17 Wien (3 Prüfung › Nr. 44–51 ältere Apps)** · Design bewertet ([Bericht](design/Farbsaison.md)) |
| 47 | Formwerk | pruefung-formwerk | nur DE/EN, wenig Tests (11), alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · **in Arbeit Z2 seit 22.12. 08:18 Wien (3 Prüfung › Nr. 44–51 ältere Apps)** · Design bewertet ([Bericht](design/Formwerk.md)) |
| 48 | Gruenteller | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · offen · Design bewertet ([Bericht](design/Gruenteller.md)) |
| 49 | Haarbild | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · offen · Design bewertet ([Bericht](design/Haarbild.md)) |
| 50 | Habgut | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · offen · Design bewertet ([Bericht](design/Habgut.md)) |
| 51 | Ketoblick | project-thread-hebc7k | nur DE/EN, wenig Tests (13), alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · offen · Design bewertet ([Bericht](design/Ketoblick.md)) |
| 52 | Laechelcheck | project-thread-hebc7k | nur DE/EN, wenig Tests (12), alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · offen · Design bewertet ([Bericht](design/Laechelcheck.md)) |
| 53 | Leichtraum | project-thread-hebc7k | nur DE/EN, wenig Tests (8), alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · offen · Design bewertet ([Bericht](design/Leichtraum.md)) |
| 54 | Menuewahl | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · offen · Design bewertet ([Bericht](design/Menuewahl.md)) |
| 55 | Pfotencheck | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · offen · Design bewertet ([Bericht](design/Pfotencheck.md)) |
| 56 | Rasenrat | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · offen · Design bewertet ([Bericht](design/Rasenrat.md)) |
| 57 | Restlos | project-thread-hebc7k | nur DE/EN, wenig Tests (12), alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · offen · Design bewertet ([Bericht](design/Restlos.md)) |
| 58 | Spurenfrei | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · offen · Design bewertet ([Bericht](design/Spurenfrei.md)) |
| 59 | Stilfaden | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | **Z2** · offen · Design bewertet ([Bericht](design/Stilfaden.md)) |

Verkaufsklar ist in Wiederwert aufgegangen (PORTFOLIO.md) und wird nicht einzeln geprüft.

Hinweis zu den Stand-Texten: „Design bewertet“ heißt nur bewertet. Umgesetzt ist erst, was hier mit Nachprüfung „bestanden“ steht.
Budget (Inhaber 22.12.): Zugang 1 behält 15 % seines Wochenkontingents übrig. Bleibt eine Zeile von Nr. 1–8 bis Mi 23.12. liegen, darf Zugang 2 sie übernehmen.
