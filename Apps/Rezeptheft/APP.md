# CookTab (Ordner und Bundle-ID: Rezeptheft)

**Zweck:** Rezepte von Webseiten, aus Kochbüchern, Notizen und Beiträgen (wenn das Rezept als Text dabeisteht) sammeln, die Woche
planen und daraus eine Einkaufsliste bekommen, die gleiche Zutaten zusammenzählt. Alles auf dem iPhone, ohne Konto.

**Zielgruppe:** Menschen, die zu Hause kochen und Rezepte online sammeln (DACH, GB/IE, FR, ES, IT, PT, NL, PL).

**Leitbild:** ReciMe (Menü und Abläufe wie dort, Aussehen, Name und Texte eigen; `LEITBILD.md`, `SOLL.md`).

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.rezeptheft` |
| Proxy-ID | keine (keine KI-Auswertung, nichts verlässt das Gerät) |
| Abos | `rezeptheft.premium.yearly` 35,99 € (7 Tage Test), `rezeptheft.premium.monthly` 5,49 € (kein Wochenabo) |
| Gratis | 5 Importe pro Woche (nur gelungene zählen); von Hand schreiben, Kochbücher, Plan, Einkaufsliste, Kochmodus unbegrenzt |
| Plus | unbegrenzte Importe, Foto/Kochbuch-Seite und Bildschirmfoto lesen, Widget (später), eigene Gang-Reihenfolge (nach Gang ordnen ist gratis) |
| Aufbau | Bildsprache „Die Menge ist das Bild“ (`Sources/Logic/MengenBild.swift` rechnet, `Sources/Logic/MengenMaler.swift` zeichnet, `Sources/Views/ZutatView.swift` zeigt und merkt sich die Bilder): Jede Zutat liegt von oben und aufgeschnitten da, Stücke in echter Zahl, Loses als ein Zeichen je festem Gewicht (Reis: ein Korn je Gramm, höchstens 600), Flüssiges im Gefäß, auf der Farbe der Hauptzutat. Dasselbe Rezept ergibt immer dasselbe Bild. Kochen: voll = jetzt, blass = schon im Topf (erst nach dem letzten Schritt mit dieser Zutat), Umriss = kommt noch, auch ein Rest; am Ende das Gericht auf dem Teller. Unbekannte Zutaten sind ruhige Körner oder Würfel. Ein eigenes Foto (Mediathek, nur auf dem iPhone) ersetzt das Bild. |
| Farben | Weißer Grund, Schrift fast schwarz; bunt sind nur die Zutaten. Safran `#F59614` nur für den Strich unter dem heutigen Tag und den Timer-Ring; dunkel eigene Werte |
| Schrift | iOS-Systemschrift in normaler Breite, Titel halbfett, große Mengen leicht mit gleich breiten Ziffern |
| Bereiche | Start · Kochbücher · Plan · Einkauf · „+ Rezept“; Profil oben rechts |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL; Auswahl im Profil („Wie das iPhone“ + 8) |

## Eigener Nutzen (Apple 4.3)
- Einkaufsliste zählt gleiche Zutaten über Rezepte zusammen und rechnet Einheiten um (g/kg, ml/l, EL/TL, Tassen).
- „Habe ich immer“-Vorrat: Grundzutaten erscheinen nie wieder auf der Liste.
- Rezepte lesen ohne Server: Rezept-Daten der Webseite und Apple-Texterkennung auf dem iPhone.
- Einkauf merkt sich, was besorgt ist: Kommt nach dem Abhaken ein Rezept dazu, steht nur der fehlende Rest auf der Liste.
- Küchentimer aus dem Schritttext, mehrere zugleich, laufen weiter, wenn die App zu ist.

**Abgrenzung im eigenen Bestand** (CookTab ist die Sammlung eigener Rezepte mit Wochenplan und Einkauf, ohne KI und ohne Nährwerte):

| App | Ausgangspunkt dort | Nicht in CookTab |
|---|---|---|
| Restlos | Foto vom Kühlschrank, Ideen für Reste | Rezepte erfinden, Vorrat per Foto |
| Menuewahl | Speisekarte im Lokal, Gericht auswählen | Lokal, Speisekarte, Empfehlung |
| Gruenteller | vegane Ernährung, Nährstoffe | Nährstoffe, Ernährungsform |
| Ketoblick | Kohlenhydrate je Mahlzeit | Kohlenhydrate, Teller-Foto |
| GainPlate | Kalorien und Eiweiß für den Aufbau | Kalorien, Ziele, Verlauf |

## Neue Gestaltung zum Testen
Startseite zusätzlich in einer neuen Fassung: Fehlt für heute etwas, ist jede fehlende Zutat im Bild ein gestrichelter Platz mit der blassen Zutat darin; ein Schild („Fehlt: 2 Zitronen“, höchstens drei, auf dem SE zwei) zeigt mit kurzer Linie und Punkt auf genau diesen Platz (`Sources/Logic/LueckenSchilder.swift`). Hat nicht jede ein Schild oder zeigt das Rezept ein eigenes Foto, stehen alle Namen unter „Es fehlen noch 3 Zutaten“. Darunter „Zum Einkauf“ neben „Jetzt kochen“.
Die Woche hat größere Kacheln mit Abstand, nur Bild (nah an der Hauptzutat) und Tag; hervorgehoben ist allein heute. Unter „Einkauf der Woche“ steht wofür („Für Shakshuka am Samstag“), nur wenn es
für alle offenen Zeilen stimmt. Rechnung: `Sources/Logic/Luecken.swift`. Sehr große Schrift: bisheriger Aufbau. Umschalten: Einstellungen, App, letzte Zeile, nur in Testversionen
(`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
In beiden Fassungen: Die Brühe ist in hellen Reisgerichten cremig statt orange (`MengenBild.helleBruehe`).

## Datenblatt
Gespeichert nur auf dem iPhone. An uns oder eine KI geht **nichts**. Beim Import eines Links lädt das iPhone nur diese eine
Webseite und ihr Rezeptbild (wie ein Browser). Texterkennung mit Apple Vision auf dem Gerät. Eigene Rezeptfotos wählt der Nutzer aus der Mediathek (ohne Freigabe der ganzen Mediathek); sie werden verkleinert im Rezept gespeichert. Timer-Mitteilungen plant das iPhone selbst (kein Server). Käufe über Apple.
Datenschutz-Angabe im App Store: „Keine Daten erfasst“.

## Offene Punkte (Niels)
- Name „CookTab“: amtliche Markenprüfung vor dem Start.
- Kontaktangaben in Datenschutz und Hilfe (`docs/rezeptheft/`).
- App-ID, App in App Store Connect und die zwei Abos anlegen (`docs/EINRICHTUNG.md`), erst bei der Einreichung.

## Standardabfrage (koordination/INNOVATIONS_CHECKLISTE.md, beantwortet 17.12.2026)

### A. Fragen des Inhabers
1. **Worum geht es?** CookTab sammelt Rezepte von Webseiten, aus Kochbüchern, Notizen und Beiträgen an einem Ort, plant damit die Woche und macht daraus eine Einkaufsliste.
2. **Problem:** Rezepte liegen verstreut (Bildschirmfotos, Lesezeichen, Kochbücher). Wer die Woche planen will, schreibt Einkaufslisten von Hand und vergisst Zutaten oder kauft doppelt.
3. **Schwierigkeiten:** Rezepte stehen in jeder Quelle anders; Mengen und Einheiten sind uneinheitlich („1 Zitrone“, „2 Zitronen“, „200 g“, „0,5 kg“); Videos haben oft keinen Text.
4. **Wen betrifft es?** Menschen, die zu Hause regelmäßig kochen, besonders Familien und Paare, die online Rezepte sammeln.
5. **Was muss gelöst werden?** Rezepte zuverlässig lesen (ohne Server), Zutaten in Menge, Einheit, Zutat zerlegen, gleiche Zutaten über mehrere Rezepte zusammenzählen.
6. **Fehler und Unsicherheiten:** Eine Zutat wird falsch gelesen oder geht verloren; Zusammenzählen bei verschiedenen Einheiten (EL und g); Seiten ohne lesbares Rezept. Abhilfe: unsichere Zeilen werden markiert und bleiben sichtbar, nichts wird still verworfen.
7. **Lösung:** Rezeptdaten der Webseite und Apple-Texterkennung direkt auf dem iPhone; Einkaufsliste rechnet Mengen um und zählt zusammen („3 Zitronen · aus 2 Rezepten“); „Habe ich immer“-Vorrat.
8. **Wer profitiert?** Kochende Haushalte (weniger Zeit, weniger doppelte Einkäufe, weniger Verschwendung).
9. **Aufwand:** mittel; erste Fassung ist gebaut und geprüft (Stand 17.12.), etwa 3–4 Chat-Tage.
10. **Kosten:** keine laufenden Kosten je Nutzer (keine KI, kein Server); nur Apple-Entwicklerkonto und Arbeitszeit.
11. **Dauer:** bis Testversion ca. 22.12.2026, bis App Store ca. 5.2.2027 (Schätzung).

### B. Ergänzungen (Innovation, kurz)
12. **Neu:** Zusammenzählen und Umrechnen in der Einkaufsliste plus „alles auf dem iPhone, ohne Konto“ – der Marktführer ReciMe kann das Zusammenzählen nicht (größte Klage seiner Nutzer). Kein großer Schutz vor Nachbau; Vorsprung ist Sorgfalt.
13. **Markt:** ReciMe (führend), SevenCooks/KptnCook, mise, Notizen-App. Schwächen: Liste fasst nicht zusammen, Abo-Druck, Konto nötig.
14. **Marktgröße:** laut Rangliste US ca. 97 Mio. $ im Jahr, DE gut versorgt; Nutzer zahlen heute 40–50 € im Jahr.
15. **Wer zahlt:** Nutzer, Abo 35,99 €/Jahr oder 5,49 €/Monat; Grundfunktionen gratis.
16. **Erste 100 Nutzer:** App-Store-Suche („Rezepte Wochenplan“), Bekannte, Kochgruppen in sozialen Netzen.
17. **Recht:** kein Medizinprodukt, keine Gesundheitsdaten; Daten nur auf dem Gerät; Rezepttexte bleiben privat beim Nutzer.
18. **Schlimmster Fall:** falsche Menge auf der Liste → nur ein Einkaufsfehler; unsichere Zeilen werden markiert.
19. **Daten:** nur, was der Nutzer selbst speichert; bleibt auf dem iPhone. Beim Link-Import lädt das iPhone nur die eine Webseite.
20. **Test mit Nutzern:** TestFlight mit dem Inhaber und wenigen Testern; Zielfrage: Ist die zusammengezählte Liste richtig?
21. **Erfolg:** nach 3 Monaten ≥ 2 % Abo-Abschlüsse der aktiven Nutzer; nach 12 Monaten Bewertung ≥ 4,5.
22. **Förderung:** keine (Verbraucher-App ohne Forschungsanteil).
23. **Team:** keine Lücke für die erste Fassung.
24. **Risiken:** Apple 4.3 (zu ähnlich) → eigener Nutzen und eigenes Aussehen; Leseprobleme bei Webseiten → Text-Einfügen als Ausweg.
25. **Wachstum:** weitere Sprachen, Webversion mit Anmeldung über Apple-ID und Abgleich über die eigene iCloud des Nutzers.
