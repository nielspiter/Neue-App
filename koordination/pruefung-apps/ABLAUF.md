# Prüfung und Verbesserung aller Apps (Inhaber, 22.12.2026)
Niels: „Prüfe kritisch alle Funktionen … ob das wirklich umgesetzt wird, was es machen soll … in Emulatoren … alle Funktionen des Branchenführers, dazu ein oder zwei gute von Nr. 2 und 3 … Design absolut top und nicht KI … Aufgaben präzise definieren, umsetzen, am Ende mit einem Prüfer nachprüfen … autonom bis zum Ende.“
**Zwei getrennte Aufgaben:** A = TestFlight-Installation (liegt bei Apple, siehe protokoll/testflight-stand.md). B = diese Prüfung. B wartet nie auf A.

## Je App, am Stück
1. **Soll-Liste:** jede Funktion des Marktführers + 1–2 der besten von Nr. 2 und Nr. 3 + ausdrückliche Wünsche von Niels (entscheidungen/<id>.md). Eine Zeile je Funktion.
2. **Ist-Prüfung von der Taste bis zur Wirkung.** Stufen: geht · halb · **Schein** (Beispieldaten, Attrappe, Knopf ohne Wirkung, Text verspricht mehr) · fehlt.
   „geht“ gibt es nur mit Beleg aus dem Simulator (UI-Test, Bildschirmfoto oder Test der Wirkung). Quelltext allein = höchstens „halb“. Eigene Papiere der App sind kein Beleg.
   Auch prüfen: leerer Zustand, kein Netz, verweigerte Berechtigung, Neustart (Daten noch da?), lange Texte, 8 Sprachen, dunkel, große Schrift, Bezahlseite.
   Was der Simulator nicht kann (Kamera, Bluetooth, Hintergrund-GPS, echte Fremdseiten): nachbauen (Beispielfoto, Ersatzgerät, nachgebaute Seite) und als „am Gerät ungeprüft“ kennzeichnen.
3. **Design:** Blindprüfung der echten Bildschirmfotos durch einen frischen Unter-Agenten ohne Vorwissen, neben Bildern des Marktführers: leicht/modern? von Menschen gemacht oder KI? woran erinnert es? Maßstab koordination/DESIGN_STANDARD.md. Unter 8 von 10 = Aufgabe.
4. **Aufgaben** in `koordination/pruefung-apps/<App>.md`: ID, Problem, genaue Änderung (Datei), Abnahme (woran man es im Simulator erkennt), braucht Inhaber ja/nein. Schein zuerst, dann fehlende Kernfunktionen, dann Design, dann Feinheiten.
5. **Umsetzen** auf dem App-Zweig, je Funktion mit Test der Wirkung. Änderungen bündeln: ein Mac-Lauf je App und Runde.
6. **Nachprüfer:** ein frischer Unter-Agent, der nicht gebaut hat, bekommt nur Aufgabenliste + Zweig + Testergebnis und versucht jede Aufgabe zu widerlegen. Ergebnis je ID: bestanden/durchgefallen mit Beleg. Durchgefallen → zurück zu 5, höchstens 3 Runden, danach offen begründen.
7. Fertig = alle Aufgaben bestanden oder nur noch „braucht Inhaber“. Stand in der Tabelle unten, neue TestFlight-Fassung hochladen, nächste App.
Muster: Wiederwert (Zweig claude/project-thread-e4wcma, `qa/boersen-formulare.js`, `Tests/MarketWindowFormTests.swift`).

## Schon gefunden, gilt für alle
- **KI-Dienst:** kannte 17 neue App-Anweisungen nicht (nur auf App-Zweigen). Am 22.12. alle 49 veröffentlicht (Lauf 50921348570). Neue/geänderte Anweisungen künftig immer sofort auf hebc7k; prüfen mit `ki-dienst-pruefen.yml`.
- **OpenAI-Guthaben leer:** alle 49 antworten „paused“. Bis zum Aufladen (nur Niels) Foto-Abläufe mit Beispiel-Ergebnis prüfen und als „KI ungeprüft“ führen, nie als „geht“.
- **Bezahlseite nur DE/EN:** bei FR/ES/IT/PT/NL/PL erscheint sie deutsch. Kern-Texte (Packages/PhotoCore/…/Resources) in alle 8 Sprachen übersetzen. **Erste Aufgabe für Zugang 2**, danach Kern in alle App-Zweige.
- Kamera-/Foto-Hinweistext in allen Sprachen Pflicht (Apple lehnte Gradino deshalb ab).

## Reihenfolge und Verteilung
Zugang 2 macht die Hauptarbeit (voll nutzen, frisch wieder Sa 26.12. 11:00). Zugang 1 spart bis Mi 23.12. und steigt danach von **unten** in die Tabelle ein; Zugang 2 arbeitet von **oben**. Vor Beginn „in Arbeit Z2/Z1 + Zeit“ in die Zeile schreiben und pushen.
Ein Leit-Chat genügt: er arbeitet je 3–4 Apps gleichzeitig mit Unter-Agenten (Agent-Werkzeug, öffnet kein Fenster), je App eigener Arbeitsbaum.

## Stand

| Nr. | App | Zweig claude/… | Auffällig (automatische Zählung 22.12., kein Urteil) | Stand |
|---|---|---|---|---|
| 1 | Wiederwert | project-thread-e4wcma | 2 abgeschaltete Teile | Einstellen bei Börsen neu gebaut 22.12., Mac-Lauf 50922007132; Rest der Funktionen offen |
| 2 | Startbahn | flugtracker-leitbild | – | Funktionsprüfung läuft (Z1, 22.12.) |
| 3 | Paketlotse | paket-leitbild | wenig Tests (12) | Funktionsprüfung läuft (Z1, 22.12.) |
| 4 | Preiswacht | preisalarme-leitbild | – | Funktionsprüfung läuft (Z1, 22.12.) |
| 5 | Boerse | boerse-leitbild | – | Funktionsprüfung läuft (Z1, 22.12.) |
| 6 | Heimtunnel | vpn-leitbild | – | Funktionsprüfung läuft (Z1, 22.12.) |
| 7 | Schaltpult | fernbedienung-leitbild | Text „noch nicht möglich“ | Funktionsprüfung läuft (Z1, 22.12.) |
| 8 | Hausrunde | laufen-leitbild | – | Funktionsprüfung läuft (Z1, 22.12.) |
| 9 | JagdKarte | jagdkarte-leitbild | wenig Tests (9) | Funktionsprüfung läuft (Z1, 22.12.) |
| 10 | Hausakte | scanner-leitbild | 1 abgeschaltete Teile | Funktionsprüfung läuft (Z1, 22.12.) |
| 11 | Lichtprobe | fotobearbeitung-leitbild | wenig Tests (14) | Funktionsprüfung läuft (Z1, 22.12.) |
| 12 | Lichtung | speicher-leitbild | – | Funktionsprüfung läuft (Z1, 22.12.) |
| 13 | Wortlaut | mitschrift-leitbild | wenig Tests (11) | Funktionsprüfung läuft (Z1, 22.12.) |
| 14 | Monatsrest | haushaltsbuch-leitbild | – | Funktionsprüfung läuft (Z1, 22.12.) |
| 15 | Notenpult | instrument-leitbild | – | Funktionsprüfung läuft (Z1, 22.12.) |
| 16 | Sammelklagen | sammelklagen-leitbild | **kein Programm vorhanden** | Funktionsprüfung läuft (Z1, 22.12.) |
| 17 | Zeilenweise | uebersetzer-leitbild | wenig Tests (12) | Funktionsprüfung läuft (Z1, 22.12.) |
| 18 | Handfest | handfest-erechnung | 1 abgeschaltete Teile, Text „noch nicht möglich“ | Funktionsprüfung läuft (Z1, 22.12.) |
| 19 | Astrologie | astrologie-leitbild | – | offen |
| 20 | Autolupe | fahrzeugcheck-leitbild | Text „noch nicht möglich“ | offen |
| 21 | Bauchgefuehl | schwangerschaft-leitbild | – | offen |
| 22 | BibelGlaube | bibel-leitbild | – | offen |
| 23 | Blattkunde | pflanzen-leitbild | wenig Tests (10) | offen |
| 24 | Fangbuch | fangbuch-leitbild | 2 abgeschaltete Teile | offen |
| 25 | Fundwert | fundwert-leitbild | – | offen |
| 26 | GainPlate | gp-0356-auswahl | 8 abgeschaltete Teile, Text „noch nicht möglich“ | offen |
| 27 | Haltungscheck | training-leitbild | – | offen |
| 28 | Kartenwert | kartenwert-leitbild | – | offen |
| 29 | MedizinWissen | medizinwissen-leitbild | wenig Tests (8) | offen |
| 30 | Nachgefragt | kichat-leitbild | – | offen |
| 31 | Pendelplan | eltern-leitbild | 2 abgeschaltete Teile | offen |
| 32 | Pulsbuch | blutdruck-leitbild | wenig Tests (12) | offen |
| 33 | Rezeptheft | rezepte-leitbild | – | offen |
| 34 | Rotstift | hausaufgaben-leitbild | Text „noch nicht möglich“ | offen |
| 35 | SchlafTagebuch | schlaf-leitbild | wenig Tests (11) | offen |
| 36 | Verabredet | partnersuche-leitbild | – | offen |
| 37 | Vorfahrt | fuehrerschein-leitbild | wenig Tests (10) | offen |
| 38 | Wandklar | wandklar-leitbild | – | offen |
| 39 | Wegbuch | fahrtenbuch-leitbild | 1 abgeschaltete Teile | offen |
| 40 | Wohnidee | einrichten-leitbild | wenig Tests (5), Text „noch nicht möglich“ | offen |
| 41 | Wortfang | sprachen-leitbild | – | offen |
| 42 | Zutatenklar | zutatenklar-leitbild | 1 abgeschaltete Teile | offen |
| 43 | Zyklus | zyklus-leitbild | – | offen |
| 44 | Briefklar | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 45 | Entdeckerfuchs | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 46 | Farbsaison | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 47 | Formwerk | project-thread-hebc7k | nur DE/EN, wenig Tests (11), alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 48 | Gruenteller | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 49 | Haarbild | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 50 | Habgut | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 51 | Ketoblick | project-thread-hebc7k | nur DE/EN, wenig Tests (13), alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 52 | Laechelcheck | project-thread-hebc7k | nur DE/EN, wenig Tests (12), alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 53 | Leichtraum | project-thread-hebc7k | nur DE/EN, wenig Tests (8), alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 54 | Menuewahl | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 55 | Pfotencheck | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 56 | Rasenrat | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 57 | Restlos | project-thread-hebc7k | nur DE/EN, wenig Tests (12), alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 58 | Spurenfrei | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |
| 59 | Stilfaden | project-thread-hebc7k | nur DE/EN, alter Aufbau, nie nach neuem Maßstab überarbeitet | offen |

Verkaufsklar ist in Wiederwert aufgegangen (PORTFOLIO.md) und wird nicht einzeln geprüft.
