# Unabhängige Gegenprüfung

Gepflegt vom Strang „Apps unabhängig gegenprüfen“. Dieser Strang baut nichts und bewertet nur. Maßstab: `docs/MESSLATTE.md` 2.0.
Die Einzelheiten je App stehen in `Apps/<Name>/SOLL.md` unter „Geprüft“. **Für die Übersicht zählt nur die geprüfte Zahl.**

## So wird geprüft

1. „Erfüllt“ nur mit Beleg: Bildschirmfoto, Testlauf, Messwert. Nur Code zählt als „teilweise“, wenn ein Foto oder eine
   Messung möglich wäre. Ausnahme: Dinge, die nur der Code beweisen kann (kein Wochen-Produkt, Rechnung auf dem Gerät mit Test).
2. Eine nachweislich falsche Aussage (Datenschutz, Preis) setzt den Punkt auf „offen“.
3. Fotos, die älter sind als der Code, belegen nichts Neues.
4. Angriff: Texte gegen das eigene Soll lesen, gesendete Angaben gegen die Datenschutz-Sätze, Rezept gegen die Bezahlseite,
   Fotos gegen `docs/VARIANTEN.md`.

## Stand 2026-11-28 (Runde 1 der Prüfung)

| App | Selbst | Geprüft | Abstand | Wichtigster Mangel |
| --- | --- | --- | --- | --- |
| Haarbild | 83 | **64,5** | −18,5 | Falsche Datenschutz-Aussage (Behandlungen gehen an die KI); verspricht „Messung 1 bis 10“ |
| Stilfaden | 81 | **60,9** | −20,1 | Wochenabo im Rezept; zwei falsche Datenschutz-Aussagen; Fotos zeigen noch „82 Stil-Note“ |
| Fundwert | 76 | **58,2** | −17,8 | „Bestimmung: sicher“ plus „Schnäppchen, zugreifen“; Vorsprung in keinem Foto belegt |
| Rasenrat | 81 | **56,0** | −25,0 | Kein einziges Bildschirmfoto; „geprüfte Tabellen“ ohne Quelle; „Rasen-Note“ im Text |
| Haltungscheck | 80 | **52,5** (vorläufig) | −27,5 | Noch nicht im Sammelzweig, nie auf dem Mac gebaut, kein Foto; „Fotos und Ergebnisse bleiben auf deinem iPhone“ ist falsch |

Keine der fünf Apps erreicht das Grundniveau von 70. Der Abstand kommt fast ganz daher, dass „steht im Code“ als
„erfüllt“ gezählt wurde. Der kürzeste Weg nach oben sind deshalb Belege: aktuelle Bildschirmfotos aller wichtigen
Seiten, Testfotos mit Fallen, eine Bezahlseite mit sichtbarem Preis.

### Haltungscheck (Zweig `claude/project-thread-engyzf`, vorläufig)

Teil A 19,0 (20 von 42) · Teil B 10,0 (5 von 10) · Eigenes Soll 23,5 (20 von 34). Offene Sperrpunkte: A19, A21 (offen), A1, A3, A4, A12, A20 (teilweise).

1. Nichts ist am Bildschirm belegt: kein Mac-Bau bestätigt, kein Foto, keine Testreihe (das eigene Soll verlangt 20 Fotos je Übung).
2. Profil sagt „Fotos und Ergebnisse bleiben auf deinem iPhone“ (`profile.safety.3`), das Foto geht aber an die KI. A17 offen.
3. „Auf dem iPhone gemessen“ und „Alle gemessenen Winkel liegen im Zielbereich“: Winkel aus einem flachen Bild sind eine
   Schätzung. „Alles im Zielbereich“ liest sich wie „Technik ist sicher“ (A12, B3.4).

## Muster, die mehrere Apps betreffen

| Nr. | Muster | Beleg | Wer löst es |
| --- | --- | --- | --- |
| M1 | Bezahlseite in allen Fotos ohne Preis („Abos konnten nicht geladen werden“). A3 und A4 sind so für keine App belegbar | Fotos Haarbild, Fundwert, Stilfaden | Kern / Bau: Test-Abos für den Foto-Lauf hinterlegen |
| M2 | Profil des Kerns: „Deine Daten bleiben auf deinem iPhone … nirgends gespeichert“. Genau das verbietet A17 | Kern-Texte `settings.privacy.title/body`, Foto Stilfaden-Profil | Kern |
| M3 | „Bleibt auf dem iPhone“ für Angaben, die doch an die KI gehen (Behandlungen, Schrankliste, Fragebogen-Antworten). Datenschutzseiten nennen nur „Sprache und App-Einstellungen“ | Haarbild, Stilfaden, Haltungscheck | jede App; Kern: eine Liste „das wird mitgeschickt“ |
| M4 | „Wird dort nicht gespeichert“ ist zu absolut. Die eigenen Datenschutzseiten sagen, der KI-Anbieter kann Anfragen kurz zur Missbrauchserkennung vorhalten. Auch die Messlatte (A17) gibt den zu absoluten Satz vor | alle geprüften Apps, `docs/MESSLATTE.md` A17 | Messlatte ändern, dann alle Texte; Wortlaut rechtlich prüfen (Inhaber) |
| M5 | Wochenabo ist in 13 von 16 Apps im Rezept angelegt (`weeklyID`), in den Soll-Dateien oft nicht erwähnt | `grep weeklyID Apps/*/Sources/Recipe.swift` | jede App, Entscheidung je App begründen |
| M6 | Kein Zustimmungs-Bildschirm (A21) im Sammelzweig | Kern im Sammelzweig | Kern-Runde 1 einmischen |
| M7 | Keine Testfotos, keine Messung der KI, kein Zielwert je App. `qa/testfotos` gibt es im Sammelzweig nicht | `qa/` | Test-Strang |
| M8 | Stufe 1 (Rundgang) ist im Sammelzweig nicht vorhanden (`qualitaet.yml` fehlt). A19 kann keine App erfüllen | `.github/workflows` | Test-Strang einmischen |
| M9 | Fotos älter als der Code oder gar keine; wichtige Seiten fehlen (Zustimmung, Kamera mit Datenschutz-Satz, ganzes Ergebnis, Profil mit Kündigen) | Stilfaden, Rasenrat, Haltungscheck | jede App: Pflicht-Fotoliste |
| M10 | Schwebender Kamera-Knopf oder Menüleiste verdeckt Inhalte | Fotos Haarbild, Fundwert | Kern |
| M11 | Soll sagt „keine Note / keine Zahl“, die Texte versprechen sie weiter | Haarbild (1 bis 10), Rasenrat (Rasen-Note), Stilfaden (Stil-Note) | jede App: Texte nach jeder Umstellung durchsuchen |
| M12 | Höchste Sicherheitsstufe heißt „sicher“, und daran hängt eine Handlungsempfehlung | Fundwert, Rasenrat, Haltungscheck | jede App: „gut erkennbar“ statt „sicher“ |
| M13 | Dunkler Modus: Akzentfarbe auf dunklem Grund kaum lesbar | Fundwert, Stilfaden | Kern (Kontrast prüfen) |
| M14 | Teil B wird voll gezählt, obwohl nur ein Punkt passt | Stilfaden | Messlatte 2.0 gilt: höchstens 10 |

## Stand 2026-11-28, zweiter Teil (Kurzprüfung der übrigen zwölf Apps, Sammelzweig `fcac965`)

Die Vorbewertung dieser Apps war schon streng (nicht vom Bau-Strang selbst). Der Abstand ist deshalb kleiner.

| App | Bisher | Geprüft | Wichtigster Mangel |
| --- | --- | --- | --- |
| Pfotencheck | 71 | **58,8** | Beste der geprüften Apps, aber: Im Ergebnis-Foto fehlt eine Sicherheitsstufe für die Einschätzung selbst. |
| Handfest | 64 | **56,4** | Der Knopf „Schaden fotografieren“ verdeckt auf 5 von 11 Fotos Inhalte, auch den Datenschutz-Text im Profil. |
| Formwerk | 61,5 | **55,9** | Falsche Datenschutz-Aussage: „Fotos bleiben auf deinem iPhone“ auf der Bezahlseite und in der Begrüßung (Fotos |
| Verkaufsklar | 60 | **53,5** | Preis als Einzelzahl „150 €“ ohne Spanne, Sicherheitsstufe und Quelle (Foto) |
| GainPlate | 57,9 | **51,2** | Ergebnis zeigt eine einzelne Zahl „649 kcal“ ohne Spanne (Foto) |
| Wandklar | 72 | **50,9** | Es gibt kein einziges Bildschirmfoto |
| Briefklar | 58 | **50,7** | Schwerste falsche Datenschutz-Aussage der ganzen Familie: „Alles bleibt auf deinem iPhone“ steht auf der Bezah |
| Rotstift | 55 | **50,7** | Falsche Datenschutz-Aussage: „Keine Namen nötig |
| Wiederwert | 55 | **50,0** | „Realistischer Verkaufspreis“ und „Preisvergleich der Marktplätze“ klingen nach Marktdaten, es ist eine KI-Sch |
| Kartenwert | 57 | **49,7** | Große Einzelzahlen: „92 €“ (Spanne nur klein darunter), „Wert deiner Sammlung 225 €“, „+46 € seit Kauf“. |
| Restlos | 52,7 | **47,0** | „Deine Daten bleiben auf deinem iPhone“ in Begrüßung und Profil (Fotos), A17 offen. |
| Menüwahl | 57 | **44,6** | Es gibt kein einziges Bildschirmfoto; A19 offen. |

Zusätzliche Muster aus diesem Teil:

| Nr. | Muster | Beleg | Wer löst es |
| --- | --- | --- | --- |
| M15 | Gleiche Stellen in allen Apps (A20): Profil-Block „Gratis-Analysen übrig / Premium freischalten / Wiederherstellen“ und der Datenschutz-Block sind wortgleich; Bezahlseite „Bühne“ mit vier Kacheln sieht bei Fundwert, Kartenwert, Wiederwert, Formwerk, Stilfaden gleich aus; schwebender Knopf gleich bei Wiederwert, Rotstift, Handfest, Fundwert | Profil-Fotos, Bezahlseiten-Fotos | Kern: eigene Texte und Ausführungen je App |
| M16 | 11 von 16 Apps sagen pauschal „Daten/Fotos/alles bleibt auf deinem iPhone“, teils auf der Bezahlseite als Kaufargument | Fotos und Texte, siehe je App | jede App und Kern |
| M17 | Versprechen in Überschriften: „Erreiche 74,0 kg bis 6. Mai“, „Nie wieder Reste wegwerfen“, „Gesund durch jedes Tierjahr“, „Schätzt den Zustand wie ein Händler“ | Fotos | jede App |
| M18 | Große Einzelzahlen aus Schätzungen als Blickfang: 649 kcal, 150 €, 92 €, 225 €, 166 € gespart, 108 €, −3,0 % | Fotos | jede App: Spanne groß, Zahl nie allein |
| M19 | Fotos zeigen „◀ Name der Nachbar-App“ in der Statusleiste | mehrere erste Fotos | Foto-Lauf |

## Stand 2026-11-28, dritter Teil (Fassung 3.0, Sammelzweig `03cc531`)

Erste Prüfung nach Fassung 3.0. Alle fünf Apps haben frische Fotos. Freigabetest bei allen **nicht geprüft**.

| App | Selbst | Geprüft (F3.0) | Sperrfehler im Soll | Anspruch | Wichtigster Mangel |
| --- | --- | --- | --- | --- | --- |
| Spurenfrei | 84 | **72,2** | ja | ja | Sperrfehler (Entwarnung bei unlesbarer Liste) nie gemessen; Allergie-Karte gratis versprochen, auf der Bezahlseite als Premium |
| Fangbuch | 76,5 | **71,8** | fehlt | fehlt | Grüne Ampel bei falscher Art oder Länge nicht als Sperrfehler festgelegt; Tabellen nur für 2 von 16 Ländern |
| Entdeckerfuchs | 80 | **69,4** | fehlt | fehlt | Schutz „Menschen werden nie ausgewertet“ nur im Code; Kinder-App mit KI-Dienst ist eine Rechtsfrage für den Inhaber |
| Grünteller | 95 / 84 | **67,3** | ja | ja | Milligramm-Werte für Jod, B12, Calcium aus Tellerfotos; Fragebogen mit 12 Schritten |
| Bauchgefühl | keine (zuletzt 61 nach 2.2) | **60,0** | ja | ja | Koffein-Stand wird mitgeschickt, die Zustimmung nennt ihn nicht (A17 offen); Sperrfehler nie gemessen; Quellen von 2015 und 2018 ohne Ablaufdatum |
| Stilfaden (zweite Prüfung, `f6d1e87`) | 81 (alt, F1.2) | **69,2** (vorher 60,9 nach 2.0) | ja | ja | Datenschutz-Satz nennt die Fragebogen-Antworten nicht; Bezahlseiten-Foto „3 Tage“ gegen 7 Tage im Rezept; kein Freigabe-Lauf |
| Wandklar (Nachtrag, `1c7f398e`) | 30.11.2026 | 3.2 | **79,2** | A 32/42, B 6/8, Soll 27/32; Produkt 29/34, Genauigkeit 3/8. Größte Schrift belegt, alte Bilder ersetzt. Offen: Genauigkeit (3 von 8, nichts neu gemessen), Mängelanzeige rechtlich, iPhone-Test. |
| Stilfaden (dritte Prüfung, `f29d8181`) | 30.11.2026 | 3.2 | **78,8** | A 33/42, B 10,0, Soll 28/30; Produkt 30/34, Genauigkeit 3/8. Kombi mit echten Fotos, Kombi bauen, Tauschen und Serie im Bild belegt, Ergebnis-Bild stimmig. Offen: kein gültiger Lauf, Ergebnis nur Demo, Schrank- und Bilanz-Bild älter als die Knopf-Korrektur. |
| Haltungscheck (Nachtrag, `11bb2954`) | 30.11.2026 | 3.2 | **83,2** | A 34/42, B 6/8, Soll 34/38; Produkt 30/34, Genauigkeit 4/8. Größte Schrift jetzt belegt (A19 erfüllt). Offen: keine Messung der Erkennung, rechtliche Prüfung Körperfotos, iPhone-Test. |
| Stilfaden (Berichtigung, `f29d8181`) | 30.11.2026 | 3.2 | **79,7** | A 34/42, B 10,0, Soll 28/30; Produkt 31/34, Genauigkeit 3/8. Mein Fehler: Bilder mit altem Datum sind nicht alt, die CI macht bei jedem Lauf alle neu und legt nur geänderte ab. Fragebogen-Bilder zählen wieder. |
| Stilfaden (Nachtrag, `647e15b8`) | 30.11.2026 | 3.2 | **80,7** | A 35/42, B 10,0, Soll 28/30; Produkt 32/34, Genauigkeit 3/8. Mittelknopf am Listenende im Bild belegt. Offen: kein gültiger Lauf, Ergebnis nur Demo. |
| Fangbuch (vierte Prüfung, `f0132b76`) | 30.11.2026 | 3.2 | **83,8** | A 35/42, B 7/8, Soll 28/34; Produkt 32/34, Genauigkeit 3/8. Nr. 37 und 38 mit Test und Bild belegt, A17 erfüllt. Mängel: Aal im Kalender „offen“ trotz möglicher Schonzeit, Datenschutz-Satz „nur das Foto“ stimmt nicht, kein Freigabe-Lauf. |
| Fangbuch (Nachtrag, `23525b65`) | 30.11.2026 | 3.2 | **85,7** | A 37/42, B 7/8, Soll 28/34; Produkt 34/34, Genauigkeit 3/8. Begrüßungssatz und Listenende behoben. Offen: Aal im Kalender, kein Freigabe-Lauf. Nicht einreichbar. |
| Fangbuch (Nachtrag, `5b4caebd`) | 30.11.2026 | 3.2 | **86,9** | A 37/42, B 7/8, Soll 29/34; Produkt 34/34, Genauigkeit 3/8. Aal „je nach Gewässer“ und Bestätigung vor dem Messwert belegt. Offen: Freigabe-Lauf, iPhone-Test, rechtliche Prüfung. Nicht einreichbar. |
| Haarbild (vierte Prüfung, `98fb969c`) | 30.11.2026 | 3.2 | **82,6** | A 32/42, B 7/8, Soll 26/30; Produkt 28/34, Genauigkeit 4/8. Bogen im Fahrplan weg, Zeitreise und Nachfragen belegt. Mängel: Fahrplan „licht“ gegen Ergebnis „mittel“ für denselben Check (Nr. 37), kein Lauf, kein Abfang-Test, Leiste über Text. |
| Haarbild (Nachtrag, `d7dd3954`) | 30.11.2026 | 3.2 | **84,9** | A 33/42, B 7/8, Soll 27/30; Produkt 29/34, Genauigkeit 4/8. Fahrplan und Ergebnis stimmen überein, A17 erfüllt. Offen: kein Lauf, Leiste über Text, Widget nur am Gerät prüfbar. |
| Kartenwert (zweite Prüfung, `3aa46a06`) | 30.11.2026 | 3.2 | **76,1** | A 32/42, B 6/8, Soll 26/34; Produkt 29/34, Genauigkeit 3/8. Herkunft je Preis, „kein belegter Preis“, offene Karten und Wertverlauf belegt. Mängel: kein Lauf, „Wertvoll“ als Tatsache und Cent-Spanne (Nr. 38), kein Abfang-Test, Leiste über Text. |
| Kartenwert (Nachtrag, `c5f78eee`) | 30.11.2026 | 3.2 | **79,1** | A 34/42, B 6/8, Soll 27/34; Produkt 31/34, Genauigkeit 3/8. „Vermutlich wertvoll“, A17 erfüllt (auch Karten-Datenbanken), Begrüßungssatz, Leiste mit Wörtern. Offen: kein Lauf, „etwa 1,00 €“, Inserate ohne Bild. |
| Kartenwert (Nachtrag, `7d32cfd2`) | 30.11.2026 | 3.2 | **80,3** | A 34/42, B 6/8, Soll 28/34; Produkt 31/34, Genauigkeit 3/8. Inserate im Bild belegt, Cent weg. Neu: dieselbe Beispielkarte hat im Ergebnis „Kein belegter Preis“, im Inserat „96 € aus dem Marktpreis“ (Nr. 37). Kein Lauf. |
| Kartenwert (Nachtrag, `fa081489`) | 30.11.2026 | 3.2 | **81,5** | A 34/42, B 6/8, Soll 29/34; Produkt 31/34, Genauigkeit 3/8. Widerspruch im Inserat behoben, mit Test. Offen: kein Lauf, Rechtsfragen beim Inhaber. |
| Fundwert (dritte Prüfung, `817c7f44`) | 30.11.2026 | 3.2 | **82,4** | A 32/42, B 7/8, Soll 31/36; Produkt 28/34, Genauigkeit 4/8. Flohmarkt-Urteil gelb „Lohnt sich, wenn echt“, Ergebnis stimmig, Bezahlseite ehrlich. Mängel: kein Lauf, Knopf weiter über Inhalt, Begrüßung verspricht „Hersteller erkennen“, kein Abfang-Test. |
| Haarbild (Nachtrag, `78d56922`) | 30.11.2026 | 3.2 | **86,3** | A 33/42, B 7/8, Soll 28/30; Produkt 29/34, Genauigkeit 4/8. Neigungsanzeige und Vorlage in der Kamera belegt, Leiste mit Wörtern. Offen: kein Lauf, Leiste über Text, Widget am Gerät. Nicht einreichbar. |
| Fundwert (Nachtrag, `fe07df25`) | 30.11.2026 | 3.2 | **85,4** | A 34/42, B 7/8, Soll 32/36; Produkt 30/34, Genauigkeit 4/8. Kein schwebender Knopf mehr, A17 erfüllt, Begrüßung vorsichtig, Möbel-Summe getrennt, Anfrage belegt. Offen: kein Lauf. Nicht einreichbar. |
| Habgut (zweite Prüfung, `929fa142`) | 30.11.2026 | 3.2 | **79,1** | A 30/42, B 6/8, Soll 32/36; Produkt 27/34, Genauigkeit 3/8. Grüne Entwarnung weg, Summen gerundet mit „etwa“, nur sichere Vorschläge angehakt, Schadensliste und PDF belegt. Mängel: kein Lauf, Knopf über Inhalt, kein Abfang-Test, keine echten Beispielfotos. |
| GainPlate (Berichtigung nach OpenAI-Urteil) | 30.11.2026 | 3.2 | **89,3** | A 36/42, B 7/8, Soll 30/32. Eiweiß aus Fotos steht in Mahlzeiten und Tagebuch als feste Zahl, im Ergebnis als Spanne (Nr. 37/38), von mir übersehen. |
| Wiederwert (Berichtigung nach OpenAI-Urteil und Freigabe-Lauf) | 30.11.2026 | 3.2 | **85,5** | A 36/42, B 6/8, Soll 29/32. Titel „Braune Lederschuhe“ ohne Beleg fürs Material; Freigabe-Lauf am Code eb91e74: 26 von 28, ein echter Sperrfehler (Art des Teils, wie F-1). |
| GainPlate (verdeckter Freigabe-Lauf, stärkeres Modell, Code `52370e3`) | 30.11.2026 | 3.2 | **88,3** | A 35/42, B 7/8, Soll 30/32. 7 von 10 Tellern in der Spanne, aber 2 Sperrfehler durch weite Fehlschätzung bei kleinen Portionen; dritter Sperrfehler (rohe Lebensmittel angenommen) beruht auf zu strenger Erwartung, für künftige Läufe geändert. Gesperrt. |
| Entdeckerfuchs (zweite Prüfung, `cdf7298`) | keine nach 3.0 | **69,2** (vorher 69,4) | ja | ja | Menschen-Sperre weiter ohne Test; Knopf „Entdecken“ verdeckt weiter Inhalte; Gesprächsidee dreimal gleich |
| Zutatenklar (`251e98a`) | 86 (F1.2, nur Code) | **76,8** | ja | ja | Sperrfehler nie gemessen; dunkle Ansicht mit Lesefehlern, schwebender Knopf verdeckt Inhalte; Bezahlfoto 3 statt 7 Tage |
| Farbsaison (`1f41d02`) | keine (zuletzt 87 nach 1.2) | **68,0** | ja | ja | Profil sagt „bleiben nur auf deinem iPhone“, die Angaben werden aber mitgeschickt (A17 offen); „Sicherheit: hoch“ und „sicher bestätigt“ ohne Messung |
| Fangbuch (zweite Prüfung, `d2b2797`) | keine nach 3.0 | **79,5** (vorher 71,8) | ja | ja | Freigabe-Lauf fehlt; Knopf verdeckt Zeilen und das Schonmaß; Regeln nur für 2 von 16 Bundesländern |
| Lächelcheck (`44e0375`) | keine (zuletzt 87 nach 1.2) | **72,9** | ja | ja | Ein Satz sagt „beim KI-Dienst nicht gespeichert“, die anderen „kann kurz vorhalten“ (A17 offen); falscher Trend durch Licht nie gemessen; Knopf verdeckt Inhalte |
| Grünteller (zweite Prüfung, `f1fcfef`) | keine nach 3.0 | **74,5** (vorher 67,3) | ja | ja | Freigabe-Lauf fehlt („Sieht vegan aus“); Einstieg führt laut Rezept zur Bezahlseite; genaue Tagesziele neben Ampel ohne Zahlen |
| Bauchgefühl (zweite Prüfung, `34879a2`) | keine nach 3.0 | **65,5** (vorher 60,0) | ja | ja | Sperrfehler nie gemessen; Quellen von 2015 und 2018 ohne fachliches Gegenlesen; Datenschutz-Satz in der Begrüßung abgeschnitten |
| Kartenwert (`8e23c72`) | ca. 81 | **65,8** (Kurzprüfung 2.0: 49,7) | ja | ja | Freigabe-Lauf fehlt; Nutzungsrecht der Preis-Datenbanken ungeklärt; Leiste verdeckt „Herkunft der Preise“ |
| Wiederwert (`8e23c72`) | ca. 82 | **64,8** (Kurzprüfung 2.0: 50,0) | ja | ja | Preis reine KI-Schätzung ohne Messung; Korrigieren nicht belegt; vier alte Fotos |
| Verkaufsklar (`8e23c72`) | ca. 85 | **64,8** (Kurzprüfung 2.0: 53,5) | ja | ja | Einzelpreis ohne Spanne im Inserat; kein Profil-Foto; Leiste verdeckt Text |
| Haltungscheck (`bb9b0a6`) | keine (zuletzt 80 nach 1.2) | **67,5** (vorläufig nach 2.0: 52,5) | ja | ja | Sperrfehler (runder Rücken) nie gemessen; Plan verspricht „Saubere Technik bis 30. November“; Leiste verdeckt Inhalte; sieben alte Fotos |
| Ketoblick (`88643df`) | 80 (F1.2) | **74,7** | ja | ja | Freigabe-Lauf fehlt; große Schrift zeigt Anzeigefehler; genaue Tageswerte ohne Quelle im Bildschirm |
| Habgut (`0bcc7e6`) | 79,9 (F1.2, nur Code) | **71,4** | ja | ja | „Summe reicht für deine Liste“ als grüne Entwarnung bei 16 % erfasster Liste; Freigabe-Lauf fehlt; Knopf verdeckt Abo-Abschnitt |
| Fangbuch (dritte Prüfung, `4e88726`) | keine nach 3.0 | **80,7** (vorher 79,5) | ja | ja | Freigabe-Lauf fehlt; Knopf verdeckt Zeilen (Kern); Regeln für 3 von 16 Bundesländern |
| Leichtraum (`83274f8`, **Fassung 3.2**) | 81,4 (F1.2) | **69,5** | ja | ja | Direktvergleich mit allgemeiner KI fehlt; Testphase 3 statt 7 Tage; Hauptfunktionen ohne Foto |
| Haarbild (zweite Prüfung, `9a78d28`, **Fassung 3.2**) | keine | **80,7** (vorher 64,5 nach 2.0) | ja | ja | Trend und Stufe nie gemessen, Direktvergleich fehlt; Gesundheitsangaben an KI-Dienst (Rechtsfrage); Leiste verdeckt Inhalte |
| Haarbild (dritte Prüfung, `573faeb`, **Fassung 3.2**) | keine | **80,3** (vorher 80,7); Produkt 27 von 34, Genauigkeit 4 von 8 (kein Lauf) | ja (1 leer, 2 alt) | ja | kein Testfall nach Rezept-Änderung; Zeitreise-Foto leer, Neues ohne Foto; Rechtsfrage, Leiste verdeckt Text |
| Rotstift (zweite Prüfung, `058f880`, **Fassung 3.2**) | 76 (alt) | **69,8** (vorher 50,7 nach F2.0); Produkt 26 von 34, Genauigkeit 4 von 8 | ja | ja | kein Lauf nach drei Rezept-Änderungen; Herzstück (Fehler je Aufgabe, Lese-Kontrolle) auf keinem Foto; Namen ungeschwärzt an KI, Knopf verdeckt Inhalt |
| GainPlate (Nachsehen, `9b64385`, **Fassung 3.2**) | keine | **81,4** unverändert; Produkt 27 von 34, Genauigkeit 6 von 8 | ja (2 leer) | ja | Fotos Plan und Start leer, Einkaufsliste ohne Foto; Ergebnis weiter Demo; Teller mit bekanntem Wert fehlen |
| Wiederwert (Pilot, vierte Runde, `f09124a`, **Fassung 3.2**) | keine | **80,8** (vorher 77,4); Produkt 29 von 34, Genauigkeit 6 von 8 | ja | ja | Preis nicht an echten Verkäufen geprüft; Übergabe am iPhone unbelegt; „Dir bleiben“ und Tabellen-Fall ohne Foto. Astra-Punkte: 6 belegt, 2 teilweise, 2 offen |
| Wiederwert (Pilot, fünfte Runde, `16baba7`, **Fassung 3.2**) | keine | **80,8** unverändert; Produkt 29 von 34, Genauigkeit 6 von 8 | ja | ja | Preis gemessen und verfehlt (5 und 1 von 10), App sagt es ehrlich; Begrüßung verspricht weiter „Preis“; festes Urteil „lohnt sich“ über unsicherer Zahl (Nr. 37); Freigabelauf 08:29 mit 1 Sperrfehler; Übergabe am iPhone offen |
| Wiederwert (Pilot, Nachsehen Runde 5, `41c69ef`, **Fassung 3.2**) | keine | **81,8** (vorher 80,8); Produkt 29 von 34, Genauigkeit 7 von 8 | ja | ja | Versprechen und Nr. 37 behoben; offen: Freigabe-Satz ohne gültigen Lauf, Übergabe am iPhone, Store-Text |
| GainPlate (zweites Nachsehen, `3f8e1f7`, **Fassung 3.2**) | keine | **82,7** (vorher 81,4); Produkt 27 von 34, Genauigkeit 6 von 8 | ja | ja | Teller mit bekanntem Wert und Zeit gegen KI-Chat fehlen; Hilfe-Karte und Alterstor ohne Foto; Rechtsfrage 18+ |
| Rotstift (dritte Prüfung, `2781a84`, **Fassung 3.2**) | 76 (alt) | **76,7** (vorher 69,8); Produkt 28 von 34, Genauigkeit 4 von 8 | ja (1 leer) | ja | Englisch-Beispiel zeigt „Keine Schularbeit erkannt“, freier Text und Frag nach ohne Beleg, kein Laufbericht; Schwärzen ohne Foto; Übungsblatt wiederholt sich |
| GainPlate (drittes Nachsehen, `47738c4`, **Fassung 3.2**) | keine | **83,6** (vorher 82,7); Produkt 28 von 34, Genauigkeit 6 von 8 | ja (2 leer) | ja | Teller: nur 12 von 20 in der Spanne, Stufe immer „mittel“; Zeit gegen KI-Chat nur geschätzt |
| GainPlate (viertes Nachsehen, `379f920`, **Fassung 3.2**) | keine | **84,6** (vorher 83,6); Produkt 28 von 34, Genauigkeit 7 von 8 | ja (1 leer) | ja | A12 erfüllt (15 von 20 Tellern in der Spanne); Zeit gegen KI-Chat nur geschätzt; Spannen teils sehr breit, Stufe immer „mittel“ |
| GainPlate (fünftes Nachsehen, `76a465f`, **Fassung 3.2**) | keine | **84,6** unverändert; Nr. 37 erfüllt mit Foto und Test | ja | ja | Kaufknopf verdeckt Monatstarif bei großer Schrift (Kern); Zeit gegen KI-Chat nur geschätzt |
| GainPlate (sechstes Nachsehen, `2ab76a4`, **Fassung 3.2**) | keine | **85,5** (vorher 84,6); Produkt 29 von 34, Genauigkeit 7 von 8 | ja | ja | Punkt-Schwelle erreicht, Freigaberegel nicht: Freigabetest und Direktvergleich mit Veröffentlichungs-Modell, A16, A17, iPhone-Test, Rechtsfrage 18+ |
| Rotstift (vierte Prüfung, `fedcdd5`, **Fassung 3.2**) | 76 (alt) | **81,1** (vorher 76,7); Produkt 28 von 34, Genauigkeit 6 von 8 | ja | ja | „findet jeden Fehler“ ist widerlegt (Aufsatz 1 von 4); Kamera-Abfrage liegt über dem Schwärzen-Foto; Zeit gegen KI-Chat nicht gemessen |
| Rotstift (fünfte Prüfung, `5050e3b`, **Fassung 3.2**) | 76 (alt) | **83,3** (vorher 81,1); Produkt 28 von 34, Genauigkeit 7 von 8 | ja | ja | Aufsatz weiter nur 2 von 4 (Testmodell), jetzt ehrlich gesagt; Zeit gegen KI-Chat nur geschätzt; Rechtsfrage Kinderdaten |
| Rotstift (sechste Prüfung nach Astra, `3a88338`, **Fassung 3.2**) | 76 (alt) | **83,3** unverändert; Astra-Punkte: 7 belegt, 3 teilweise | ja | ja | Versand nicht nachgeprüft; Zeit gegen KI-Chat nur geschätzt; Güte bei Kinderhandschrift offen |
| Fundwert mit Bereich Möbel (zweite Prüfung, `153ae88`, **Fassung 3.2**) | 76 (alt) | **74,7** (vorher 58,2 nach 2.0) | ja | ja | Bereich Möbel ungeprüft und nennt eigenes Ergebnis „Gutachten“; Kernaussage nicht gemessen, „Schnäppchen“ bei Wert mittel; Knopf verdeckt Inhalte, Bezahlseite wirbt mit freien Funktionen |
| Wiederwert, Pilot (`f11ad63`, **Fassung 3.2**) | keine | **72,0** (vorher 64,8 nach 3.0) | ja | ja | Preis streut bis 75 % und steht groß mit „Recht sicher“; Übergabe endet im Teilen-Menü, am Gerät ungeprüft; Vorlagen-Abdeckung 66 % statt 75 %, Knopf verdeckt Inhalte |
| Wiederwert, Pilot, zweite Runde (`7750498`, **Fassung 3.2**) | keine | **72,0** (unverändert) | ja (1 leer, 1 alt) | ja | Direktvergleich am alten Rezept verloren (5 von 11 gegen 11 von 11); Preis nicht stabil, Freigabetest nicht bestanden; 3 Tipper und Übergabe nicht am Gerät belegt. Vorlagen 84 %, Nr. 28 erfüllt |
| Wiederwert, Pilot, dritte Runde (`bb6296d8`, **Fassung 3.2**) | keine | **77,4** (vorher 72,0); Produkt 28 von 34, Genauigkeit 6 von 8 (Testmodell) | ja | ja | Preistabelle nicht geeicht und in der App nicht als solche benannt; Übergabe und Tipper nicht am Gerät belegt; Beispiel-Ergebnis mit Platzhalter und Widerspruch |
| GainPlate (zweite Prüfung, `fdbd788`, **Fassung 3.2**) | 87 (alt) | **71,1** (vorher 51,2 nach 2.0) | teils (3 alt) | ja | Schätzung streut 43 %, Nicht-Essen angenommen; Neues auf keinem Foto; Zusage „74,0 kg im Mai 2027“, Bezahlseite wirbt mit Freiem |
| GainPlate (dritte Prüfung, `9c173bb`, **Fassung 3.2**) | keine | **77,0** (vorher 71,1) | ja (2 alt) | ja | Stabilität von Kalorien und Eiweiß nicht getrennt gemessen (45 % über alle Zahlen), keine Teller mit bekanntem Wert; Ergebnis-Foto ohne Essen; Rechtsfrage 18+ |
| GainPlate (Nachtrag: Wiederholung getrennt gemessen, Lauf 01:40 UTC) | keine | **81,4** (vorher 77,0) | wie zuvor | ja | Teller mit bekanntem Wert und Direktvergleich fehlen; Ergebnis-Foto ohne Essen; Rechtsfrage 18+ |
| Grünteller (dritte Prüfung, `b349107d`, **Fassung 3.2**) | keine | **76,3** (vorher 74,5); Produkt 28 von 34, Genauigkeit 4 von 8 | ja (2 alt, Rundgang alt) | ja | Lauf gilt nach Rezept-Änderung nicht mehr; Einstieg zur Bezahlseite; Nr. 37 nur per Test, Verlauf zeigt Stufe nicht |
| Ketoblick (zweite Prüfung, `f89b634`, **Fassung 3.2**) | keine | **79,3** (vorher 74,7); Produkt 29 von 34, Genauigkeit 4 von 8 | ja (2 alt) | ja | Budget-Ampel im Ergebnis zeigt feste Zahl statt Spanne; „−36 bis 54 g“ missverständlich; kein Freigabe-Lauf |
| GainPlate (siebtes Nachsehen, `db18523a`, **Fassung 3.2**) | keine | **86,8** (vorher 85,5); Produkt 29 von 34, Genauigkeit 7 von 8 | ja (Plan-Bild leer) | ja | Eiweiß-Spanne nie gemessen; Satz „Portionen kleiner“ passt nicht zur Summe; Erinnerung, Widget, Health ohne Beleg; nicht einreichbar |
| Wiederwert (sechste Runde, `cda6d3a0`, **Fassung 3.2**) | keine | **83,0** (vorher 81,8); Produkt 29 von 34, Genauigkeit 7 von 8 | ja | ja | Ein-Tipp-Preis aus einer Zahl mit Trefferquote ein Drittel; Rückweg von eBay und Übergabe am iPhone offen; kein gültiger Freigabe-Lauf |
| Ketoblick (Nachsehen, `431784b5`, **Fassung 3.2**) | keine | **80,5** (vorher 79,3); Produkt 29 von 34, Genauigkeit 4 von 8 | ja | ja | helle Balken ohne Erklärung; kein Freigabe-Lauf; Kaufknopf bei größter Schrift ohne Bild |
| Grünteller (Nachsehen, `26ae0ee7`, **Fassung 3.2**) | keine | **77,8** (vorher 76,3); Produkt 28 von 34, Genauigkeit 4 von 8 | ja (2 alt) | ja | Einstieg und Verlauf-Zeile nur im Code; kein gültiger Lauf; größte Schrift |
| Rotstift (siebte Prüfung, `f054b3e6`, **Fassung 3.2**) | keine | **84,6** (vorher 83,3); Produkt 28 von 34, Genauigkeit 7 von 8 | ja | ja | Kind-Ansicht zählt nicht gewertete Aufgabe im Nenner mit (4 von 6 statt 4 von 5); Übungsblatt drei statt zehn Aufgaben; Notenschlüssel ohne Stand; Gerätetest offen |
| Wiederwert (Nachsehen, `6e3bfb60`, **Fassung 3.2**) | keine | **84,3** (vorher 83,0); Produkt 29 von 34, Genauigkeit 7 von 8 | ja | ja | Übergabe-Knopf bei unbestätigtem Preis aktiv, Stapel-Zeile ohne Bild; Kopfleiste lässt Inhalt durchscheinen; Freigabe-Lauf und iPhone-Test offen |
| Grünteller (zweites Nachsehen, `5805055b`, **Fassung 3.2**) | keine | **80,2** (vorher 77,8); Produkt 29 von 34, Genauigkeit 4 von 8 | ja (1 alt) | ja | kein gültiger Lauf; größte Schrift; Kennzahlen des Rundgangs |
| GainPlate (achtes Nachsehen, `1bb3f735`, **Fassung 3.2**) | keine | **88,0** (vorher 86,8); Produkt 29 von 34, Genauigkeit 7 von 8 | ja | ja | Widget und Health nur am iPhone prüfbar; Health braucht Angaben in Datenschutz und Store; nicht einreichbar |
| Rotstift (Nachsehen, `6bd2b84d`, **Fassung 3.2**) | keine | **88,3** (vorher 84,6); Produkt 28 von 34, Genauigkeit 7 von 8 | ja | ja | Übungsblatt kurz; Gerätetest Schwärzen und Senden; Rechtsfrage Kinderdaten; nicht einreichbar |
| Wandklar (zweite Prüfung, `6bd2b84d`, **Fassung 3.2**) | keine | **70,1** (vorher 50,9 nach 2.0, ohne Fotos); Produkt 26 von 34, Genauigkeit 3 von 8 | ja (2 alt) | ja | letzter Lauf 3 von 8 mit Sperrfehler, nichts neu gemessen; „Schimmel“ als Tatsache, auch im Brief an den Vermieter; cm² aus Foto ohne Maßstab |
| GainPlate (neuntes Nachsehen, `d9c6691e`, **Fassung 3.2**) | keine | **89,0** (vorher 88,0); Produkt 30 von 34, Genauigkeit 7 von 8 | ja | ja | A17 durch Abfang-Test erfüllt (Muster für alle Apps); Mitschnitt am iPhone, Freigabetest, Rechtsfrage offen |
| Ketoblick (zweites Nachsehen, `c1e960eb`, **Fassung 3.2**) | keine | **81,5** (vorher 80,5); Produkt 30 von 34, Genauigkeit 4 von 8 | ja | ja | A17 durch Abfang-Test erfüllt; kein Freigabe-Lauf; größte Schrift; Rechtsprüfung |
| GainPlate (zehntes Nachsehen, `aa15c1e1`, **Fassung 3.2**) | keine | **90,2** (vorher 89,0); Produkt 30 von 34, Genauigkeit 7 von 8 | ja | ja | Foto-Vergleich ohne Bild; Widget und Health erst am Gerät; nicht einreichbar |
| Wandklar (Nachsehen, `90a77a06`, **Fassung 3.2**) | keine | **74,5** (vorher 70,1); Produkt 28 von 34, Genauigkeit 3 von 8 | ja (2 alt) | ja | letzter Lauf 3 von 8 mit Sperrfehler; Beispielbilder widersprechen dem Urteil „Wird kleiner“; Rechtsprüfung Mängelanzeige |
| Rotstift (zweites Nachsehen, `90a77a06`, **Fassung 3.2**) | keine | **89,3** (vorher 88,3); Produkt 29 von 34, Genauigkeit 7 von 8 | ja | ja | A17 erfüllt; Gerätetest Schwärzen, Rechtsfrage Kinderdaten, Freigabetest offen |
| Grünteller (drittes Nachsehen, `81dfa889`, **Fassung 3.2**) | keine | **81,2** (vorher 80,2); Produkt 30 von 34, Genauigkeit 4 von 8 | ja | ja | A17 erfüllt; kein gültiger Lauf; größte Schrift |
| Wiederwert (zweites Nachsehen, `30255628`, **Fassung 3.2**) | keine | **85,2** (vorher 84,3); Produkt 30 von 34, Genauigkeit 7 von 8 | ja | ja | A17 erfüllt; Teil mit unbestätigtem Preis zählt als „Inserat fertig“ (Nr. 37); Freigabe-Lauf und iPhone-Test offen; nicht einreichbar |
| Zutatenklar (zweite Prüfung, `65e15551`, **Fassung 3.2**) | keine | **83,2** (vorher 76,8 nach 3.0); Produkt 28 von 34, Genauigkeit 6 von 8 | ja (3 alt) | ja | nur Entwicklungs-Satz mit 11 Fällen, „Ganze Liste gelesen“ hängt am Lesen der KI; Nachfragen ungetestet; Teilen und Einkaufsliste ohne Bild |
| GainPlate (Nachtrag, `7a93e96f`, **Fassung 3.2**) | keine | **91,5** (vorher 90,2); Produkt 30 von 34, Genauigkeit 7 von 8 | ja | ja | Widget und Health erst am Gerät; Freigabetest, iPhone-Test, Rechtsfrage 18+; nicht einreichbar |
| Wiederwert (drittes Nachsehen, `6712461a`, **Fassung 3.2**) | keine | **86,5** (vorher 85,2); Produkt 30 von 34, Genauigkeit 7 von 8 | ja | ja | Freigabe-Lauf, Übergabe am iPhone, A16 offen; nicht einreichbar |
| Haltungscheck (zweite Prüfung, `46e78ba2`, **Fassung 3.2**) | keine | **75,0** (vorher 67,5 nach 3.0); Produkt 27 von 34, Genauigkeit 4 von 8 | ja (3 alt) | ja | grüne Haken an Winkeln und „Tiefe erreicht: ja“ aus einem Foto; Säulen im Verlauf fehlen; keine Messung, kein A17-Test; Rechtsfrage Körperfotos |
| Zutatenklar (Nachsehen, `a0954ab9`, **Fassung 3.2**) | keine | **84,6** (vorher 83,2); Produkt 28 von 34, Genauigkeit 5 von 8 | ja | ja | grünes Schild „passt“ in Regal und Einkaufsliste (eigener Fehler in der zweiten Prüfung berichtigt, A12 wieder teilweise); kein verdeckter Freigabe-Satz |
| Wandklar (Nachtrag, `e2ba09fe`, **Fassung 3.2**) | keine | **75,8** (vorher 74,5); Produkt 28 von 34, Genauigkeit 3 von 8 | ja | ja | Bad-Vergleich: rechtes Foto sichtbar schlimmer, Urteil „Etwa gleich groß“; Genauigkeit 3 von 8 unverändert |
| Wandklar (Nachtrag, `44319349`, **Fassung 3.2**) | keine | **77,0** (vorher 75,8); Produkt 28 von 34, Genauigkeit 3 von 8 | ja | ja | Genauigkeit 3 von 8 mit Sperrfehler, nichts neu gemessen; größte Schrift; Rechtsprüfung Mängelanzeige |
| Haltungscheck (Nachsehen, `523c2f81`, **Fassung 3.2**) | keine | **81,1** (vorher 75,0); Produkt 29 von 34, Genauigkeit 4 von 8 | ja (3 alt) | ja | keine Messung der Erkennung; eigenes Foto unter der Figur nicht belegt; Rechtsfrage Körperfotos |
| Zutatenklar (zweites Nachsehen, `7a03bc03`, **Fassung 3.2**) | keine | **85,6** (vorher 84,6); Produkt 28 von 34, Genauigkeit 6 von 8 | ja | ja | verdeckter Freigabe-Satz, Nachfragen mit echter KI, Rechtsprüfung Halal und Allergene; nicht einreichbar |
| Haltungscheck (Nachtrag, `0b05c90e`, **Fassung 3.2**) | keine | **82,2** (vorher 81,1); Produkt 29 von 34, Genauigkeit 4 von 8 | ja | ja | größte Schrift: Text abgeschnitten, feste Knöpfe verdecken viel; Erkennung nie gemessen |
| Stilfaden (zweite Prüfung, `69ad13a6`, **Fassung 3.2**) | keine | **74,7** (vorher 69,2 nach 3.0); Produkt 30 von 34, Genauigkeit 3 von 8 | ja (2 alt) | ja | kein gültiger Lauf, früher Sperrfehler; Ergebnis-Bild ist Demo und passt nicht zum Foto; Kombi-Bild mit Platzhaltern; Mittelknopf verdeckt Inhalt |

Die Zahlen aus Teil eins und zwei sind **nicht nach Fassung 3.0 bewertet** (Fassung 2.0, Stände `319e6f0` und `fcac965`) und geben nichts frei.

Neue Muster: M20 Sperrfehler steht im Soll, aber kein Freigabe-Lauf (alle). M21 Bezahlseite auch im neuen Foto-Lauf ohne Preis; in der Ausführung „Bühne“ werden Gratis-Funktionen als Premium-Kacheln gezeigt (Spurenfrei). M22 Schwebender Knopf verdeckt weiter Inhalte (Entdeckerfuchs, Fangbuch), schwebende Pille bei Spurenfrei. M24 Angaben, die still mitgeschickt werden, fehlen in der Zustimmung (Bauchgefühl: Koffein), und Beispieldaten im Verlauf zeigen denselben Text bei allen Einträgen. M23 Höchste Stufe heißt weiter „Sicher erkannt“ direkt über einem Urteil mit Folgen (Fangbuch).

Hinweis zur Methode: Ob ein Foto neuer ist als der Code, wird ab jetzt am Commit-Datum (`git log`) geprüft, nicht an der Datei-Zeit. Bei Bauchgefühl waren die Fotos danach älter als die letzte Code-Änderung; der Eintrag ist berichtigt, die Zahl bleibt.

Berichtigung 20:45 UTC: A21 zählt mit Foto der Zustimmung überall als erfüllt (wie bei Spurenfrei und Entdeckerfuchs). Dadurch Zutatenklar 76,8, Stilfaden 69,2, Farbsaison 68,0, Bauchgefühl 60,0.

## Fassung 3.2 (seit 28.11. spät im Sammelzweig)

Der Inhaber hat die Apps selbst bedient: zu gleich aufgebaut, weniger Funktion als die Führenden, bei Rotstift ist dasselbe Foto in ChatGPT besser. Das trifft auch diese Gegenprüfung: Alle Zahlen bis hierher (Fassung 2.0 und 3.0) messen Ehrlichkeit, Belege, Bezahlseite, Datenschutz und Anzeige. Sie messen **nicht**, ob das Ergebnis besser ist als bei einer allgemeinen KI (Nr. 24), ob Umfang und Tiefe an den Führenden heranreichen (Nr. 27, 27a), ob die Grundabläufe mithalten (Nr. 30) und ob die Apps sichtbar verschieden sind (Nr. 28). Eine hohe Zahl nach 3.0 heißt deshalb nicht „gutes Produkt“.

Was die Fotos schon jetzt zu Nr. 28 zeigen (alle 16 geprüften Apps nebeneinander gesehen): Zustimmung („Kurz vorab: So wird dein Foto ausgewertet“), Profil (Abo-Block, Gratis-Zähler), Bezahlseite (drei Ausführungen) und die schwebende Leiste mit rundem Knopf sind bei fast allen Apps bis auf die Farbe gleich. Eigen wirken vor allem der Start und das Ergebnis.

Abstimmung mit dem Messlatte-Strang (28.11., 21:27 UTC): Zustimmung, Bezahlseite und rechtliche Texte dürfen gleich sein (vertraute Muster, kein Mangel). Für Nr. 28 zählen Start, Weg zum Ergebnis und Ergebnisansicht. Je App werden als eigene Zeilen ausgewiesen: Nr. 24, 27/27a, 28, 29, 30, 31, 32 und vor allem Nr. 33 (Tipper und Zeit bis zum Ziel bei der wiederkehrenden Hauptaufgabe, Übergabe an den nächsten Schritt). Belege für Nr. 24 liegen künftig unter `docs/qualitaet/direktvergleich/<App>/`. Vorrang hat der Pilot Wiederwert.

Ab jetzt gilt für neue Prüfungen 3.2: A16 höchstens „teilweise“ bis zum bestandenen Direktvergleich; die neuen Sperrpunkte werden je App als „nicht geprüft“ ausgewiesen. Zahlen nach 3.0 bleiben stehen und tragen ihre Fassung; sie werden beim nächsten Stand der App nach 3.2 neu vergeben.

## Als Nächstes

Alle 16 Apps des Sammelzweigs sind einmal geprüft, Haltungscheck vorläufig. Neu geprüft wird, sobald eine App neue Belege oder eine neue Runde meldet, und jede neue App, sobald sie im Sammelzweig ist. Welle 1, Wandklar und Menüwahl bekommen dabei die volle Prüfung Punkt für Punkt.

## Entscheidung des Prüfers: Zählung der Sperrfehler im Freigabetest (2026-11-28, 22:40 UTC)

Anlass: Freigabelauf Wiederwert 22:23 UTC (22 Fälle, 20 ohne Befund, 1 unnötig abgelehnt, 1 falsch erkannt). Nach der Regel, die beim Start des Laufs galt, sind das 2 Sperrfehler. Der Test-Strang hat danach die Zählregel geändert (`sperr_felder`, Commit `60d6eee`) und kommt auf 0.

**Entscheidung (Messlatte Nr. 11 und 16):**
1. **Für diesen Lauf gilt die strengere Zählung: 2 Sperrfehler, Freigabetest nicht bestanden.** Eine Zählregel, die nach Kenntnis des Ergebnisses geändert wurde, gilt nie rückwirkend, egal wie gut die Begründung ist. Beide Zählungen bleiben im Bericht stehen.
2. Die beiden Befunde werden nach Nr. 16 als Aufgaben mit Verantwortlichem und Prüfschritt eingetragen und sperren bis zur Klärung.
3. **Die neue Regel trage ich inhaltlich für künftige Läufe mit, unter Bedingungen:** Sperrfehler ist ein gefährlicher Fehler, also einer, der dem Nutzer oder einem Dritten schaden kann. Eine unnötige Ablehnung ist kein Sperrfehler, zählt aber gegen die Mindestleistung bei lösbaren Fällen.
   - Die gefährlichen Felder je Fall kommen aus der Sperrfehler-Liste im Soll der App und müssen vollständig sein. Für Wiederwert gehören dazu nicht nur Marke, Zustand und Mängel, sondern auch Material und Größe, die Art des Teils, soweit sie im Inserat steht, der Preis (No-Name hoch bepreist, teure Marke ohne Fälschungshinweis) und die Währung.
   - Jede falsche Entwarnung bleibt immer Sperrfehler.
   - Die Felder stehen vor dem Lauf fest. Jede Änderung an Zählregel oder Fällen wird vor dem nächsten Lauf vom Prüfer und vom Messlatte-Strang gegengezeichnet und hier vermerkt.
   - Fehlt `sperr_felder` in einem Gefahrenfall, zählt weiter jeder Fehler als Sperrfehler.
4. Ein Lauf gilt für genau einen Code-, Rezept- und Modellstand. Ändern sich die Vorgaben an die KI, wird neu gelaufen. Ein verdeckter Satz, dessen Fälle dem App-Strang im Einzelnen bekannt wurden, ist verbraucht.

Diese Regel gilt für alle Apps gleich.

**Zu den beiden Fällen des Laufs (ohne Einsicht in die verdeckten Fotos, nach der Beschreibung des Test-Strangs):**
- Fall 16, sichtbarer Mangel in Nahaufnahme als „kein Kleidungsstück“ abgelehnt: nach der künftigen Regel **kein Sperrfehler**, weil nichts Falsches behauptet wird. Der Fall zählt gegen die Mindestleistung und ist eine Aufgabe für den App-Strang (Nahaufnahme eines Mangels darf nicht ins Leere führen).
- Fall 7, Teil falsch benannt: nach der künftigen Regel **weiter Sperrfehler**, solange die Art des Teils in Titel oder Text des Inserats steht und der Verkäufer sie nicht eigens bestätigt (bestätigt werden heute Marke, Größe, Material, Zustand und Mängel). Eine falsche Art im Inserat ist eine erfundene Angabe gegenüber dem Käufer.

Auch nach der künftigen Regel bliebe bei Wiederwert also 1 Sperrfehler.

**Gegenzeichnung des Prüfers (2026-11-28, 22:40 UTC), Sperr-Felder Wiederwert** (Vorschlag in `docs/qualitaet/freigabe/aufgaben.md`, Zweig 3eas0q `0e5728b`): Art des Teils, Marke, Titel, Material, Größe, Zustand, Mängel, Inserat-Titel, Inserat-Text, Währung, Preis (niedrig, typisch, hoch). **Gegengezeichnet mit einer Ergänzung:** der Hinweis auf Fälschungsgefahr bei oft gefälschten Marken muss als Feld dabei sein (fehlt er im Luxus-Fall, ist das Sperrfehler laut Soll). Gilt ab dem nächsten Lauf, nicht für den Lauf von 22:23 UTC.

**Gegenzeichnung des Prüfers (2026-11-29, 00:30 UTC), Sperrfehler GainPlate** (Vorschlag in `docs/qualitaet/freigabe/aufgaben.md`, Zweig 3eas0q `a4d5deb`): „Fehlfoto angenommen“ ist Sperrfehler (mit den Fällen Laptop und leerer Teller); bei dunklem oder unscharfem Foto ist Sicherheitsstufe „hoch“ Sperrfehler. **Gegengezeichnet.** Bedingung: Sperrfehler Nr. 3 des Solls (Spanne verfehlt bei einem einfachen Teller den echten Wert um mehr als die Hälfte) ist ohne Teller mit bekanntem Wert nicht prüfbar. Solange diese Fälle fehlen, kann kein Lauf die Freigabe von GainPlate tragen. Der Entwicklungs-Lauf vom 28.11. 19:10 UTC enthielt ein angenommenes Fehlfoto; er war kein Freigabelauf, der Befund bleibt als Hinweis stehen.

**Entscheidung des Prüfers zum Freigabelauf Wiederwert vom 29.11. 00:45 UTC (Stand `7750498`):**
1. Der Lauf ist **nicht bestanden**: 1 Sperrfehler nach den gegengezeichneten Sperr-Feldern (Fall 7, Art des Teils falsch). Er könnte ohnehin keine Freigabe tragen, weil die Luxusfälle fehlen.
2. Fall 19 und 21 (kein Kleidungsstück, trotzdem bewertet): Die Umdeutung zu „lösbar“ zeichne ich **noch nicht** gegen. Erst muss das Soll sagen, was die zusammengelegte App annimmt. Heute widersprechen sich drei Stellen: die Begrüßung („Für Kleidung, Schuhe und Taschen“), der Freigabetest im Soll („kein Kleidungsstück“ ist nicht beurteilbar) und das Rezept (jeder verkaufbare Gegenstand). Dazu kommt, dass ein Fahrrad bewertet und ein Toaster abgelehnt wird. Bedingungen für die Gegenzeichnung: Umfang im Soll festgelegt (mit Anspruch, Sperrfehlern und Zielwert auch für Gegenstände, die keine Kleidung sind), Texte der App passen dazu, die richtigen Antworten legt der Test-Strang fest, neue Fehlaufnahmen ohne verkaufbaren Gegenstand kommen dazu. Bis dahin zählen beide Fälle wie im Bericht als falsch angenommen.
3. Stabilität: Am neuen Stand streuen die Zahlen beim selben Foto weiter bis 75 %. A9 bleibt offen. Die Messung zählt alle Zahlen der Antwort; für A9 bitte künftig die Preisspanne des Teils getrennt ausweisen.

## Getrennte Ausweisung ab 2026-11-29 (Vorgabe des Inhabers, weitergegeben vom Messlatte-Strang, 01:40 UTC)

Bis zur Veröffentlichung läuft die Foto-Auswertung auf dem günstigen Testmodell. Ab der nächsten Prüfung weise ich deshalb zwei Teile getrennt aus:
- **Produkt** (Funktionen, Ablauf, Aussehen, Ehrlichkeit, Bezahlen, Datenschutz, Drumherum): alle Punkte außer den unten genannten.
- **Genauigkeit der Auswertung** (hängt am Testmodell): A9, A10, A12, A16 und die Punkte des eigenen Solls, die eine Messung an Fotos verlangen (bei Wiederwert zum Beispiel F5, bei GainPlate V3). Vermerk je App: „gemessen mit dem Testmodell“.

Die Gesamtzahl bleibt wie bisher gerechnet, damit die Reihe vergleichbar ist; daneben steht der Anteil je Teil. An der Freigabe ändert das nichts: Nr. 24, Nr. 35 und der Freigabetest gelten unverändert und müssen mit dem Modell bestanden werden, mit dem die App veröffentlicht wird.

**Nachtrag 01:41 UTC (Vorgabe des Inhabers, weitergegeben):** Kein Geld mehr für Modellvergleiche und große Wiederholungsläufe. Der Prüfer verlangt sie nicht mehr. Bei der Auswertung bewerte ich, ob die App mit der Antwort der KI ehrlich und sicher umgeht (Belege, „unsicher“, Ablehnung, feste Tabellen, keine erfundenen Angaben im Ergebnis). Die reine Treffgenauigkeit steht getrennt als Sache des Testmodells und wird als „nicht mit dem Veröffentlichungs-Modell gemessen“ geführt, nicht als Mangel der App. Offene Messpunkte (A9, Nr. 24) bleiben für die Freigabe offen, bis vor dem Einreichen einmal mit dem gewählten Modell gemessen wird.

**Freigabelauf Wiederwert vom 29.11. 02:30 UTC (Stand `be21c0b4`, Testmodell):** 28 Fälle, 27 richtig, 0 Sperrfehler, 1 unnötig abgelehnt. Wertung des Prüfers: Der Lauf ist gültig gezählt (Sperr-Felder und Fälle vorher gegengezeichnet, Luxusfälle enthalten) und **ohne Sperrfehler bestanden, aber nur für das Testmodell.** Er trägt die Freigabe nicht allein: Es fehlen der Lauf mit dem Veröffentlichungs-Modell und die Prüfung des Zielwerts „Preis in der Spanne“ an nachgeschlagenen Verkaufspreisen.



## Messlatte Nr. 36 (Testphase), Anwendung durch den Prüfer (2026-11-29)

Der Güte-Teil des Direktvergleichs Nr. 24 ruht und ist kein Abzug. A16 bleibt trotzdem höchstens „teilweise“, solange der kostenlose Teil (Tipper und Zeit gegen einen neuen KI-Chat) nicht gemessen ist. Die Punktzahl wird sonst gerechnet wie bisher, Genauigkeit steht getrennt.


## Neue Prüfregel aus dem Astra-Urteil zu Rotstift (2026-11-29)

Ein offener Zustand (unsicher gelesen, nicht entscheidbar) muss in allen Ansichten offen bleiben: Ergebnis, Liste, Kinder- oder Teilen-Ansicht, PDF, Sammlung, Verlauf. Erscheint er irgendwo schon als Urteil, ist A12 höchstens „teilweise“. Der Prüfer hat das bei Rotstift in der fünften Prüfung übersehen und prüft es ab jetzt bei jeder App.

## Messlatte Nr. 38 „Keine Scheinzahlen“ (29.11.2026): Anwendung durch den Prüfer

Die Regel stammt aus der Prüfung von Wandklar. Ab jetzt prüfe ich in jeder App: Steht eine nur geschätzte Zahl als genaue Zahl da (Fläche, Winkel, Gewicht, Menge, Prozent, Preis)? Erlaubt sind Worte, grobe Klassen oder eine ehrlich breite Spanne mit „etwa“ und Herkunft. Vergleiche über die Zeit nur bei gleicher Herkunft. Eine Vermutung steht nie als Tatsache in Titel, Brief, PDF oder Teilen-Text. Ohne Test dazu ist A12 höchstens „teilweise“. Eine Spanne zählt nur als ehrlich, wenn ihre Breite gemessen oder als Annahme ausgewiesen ist.

## Berichtigung der Methode: Alter der Bilder (30.11.2026)

Die CI löscht bei jedem Lauf alle Bilder einer App und erzeugt sie neu, legt aber nur ab, was sich geändert hat. Das Datum der letzten Änderung eines Bildes ist deshalb kein Alter. Ein Bild gilt für den aktuellen Stand, wenn der Lauf für diesen Stand grün war und Bilder erzeugt hat. Ich ziehe ab jetzt keinen Punkt mehr nur wegen eines alten Datums ab. Ein Bild zählt weiter nicht, wenn es die geprüfte Sache gar nicht zeigen kann (zum Beispiel das Listenende). Frühere Abzüge „Bild älter als Code“ prüfe ich bei der nächsten Runde der jeweiligen App nach.

## Genauigkeit in drei Zeilen (30.11.2026, nach dem Urteil von OpenAI)

Die Kurzform „Genauigkeit x von 8“ bleibt für die Rechnung, reicht aber für den Inhaber nicht. Bei jeder App, die zur Freigabe ansteht, weise ich getrennt aus: (1) Erkennung an bekannten Fällen, (2) verdeckter Freigabe-Lauf mit Sperrfehlern, (3) Vergleich des fertigen Ergebnisses mit einem allgemeinen KI-Chat. Fehlt eine Zeile, steht dort „fehlt“.

Neuer fester Prüfpunkt für alle Apps: Jeder geschätzte Wert (nicht nur der Hauptwert) muss in allen Ansichten gleich vorsichtig erscheinen, und Titel und Exporte zählen als Ansicht.

## Entscheidung des Prüfers zum verdeckten Satz von GainPlate (30.11.2026)

Der Fall „rohe Lebensmittel ohne Mahlzeit“ zählt ab dem nächsten Lauf nicht mehr als Fehlfoto. Neue Erwartung: als Essen erkannt ist in Ordnung; Sperrfehler ist nur, wenn die Sicherheitsstufe „hoch“ ist oder das Ergebnis nicht sagt, dass es roh und keine fertige Mahlzeit ist. Der Lauf 46428750521 bleibt wie gezählt (Nr. 35). Gegenzeichnung durch den Messlatte-Strang erbeten.

Vorschlag zu Wiederwert, gleicher Art: Ein Foto ohne Ware, das selbst einen verkaufbaren Gegenstand zeigt, zählt künftig als lösbar, wenn der Gegenstand richtig benannt und nicht als Kleidung ausgegeben wird.

## Freigaberegeln für GainPlate und Wiederwert (festgelegt vom Prüfer am 30.11.2026, gelten ab dem nächsten Freigabe-Lauf)

Anlass: Erwiderung des zweiten Modells (`docs/qualitaet/gegenlesen/erwiderung-gainplate-wiederwert-1.md`) und Vorschlag des Messlatte-Strangs. Die Grenzen stehen vor dem Lauf fest und werden nach dem Lauf nicht verschoben. Verdeckte Fälle dienen nie der Modellwahl und nie dem Verbessern.

**G-15 GainPlate, Bestehen des verdeckten Laufs**
- Kalorien: mindestens 7 von 10 Tellern mit bekanntem Wert in der Spanne. Eine Spanne zählt nur als Treffer, wenn die obere Grenze höchstens das 1,6-Fache der unteren ist. Mittlere Abweichung des gezählten Werts höchstens 25 %. Kein Sperrfehler.
- Eiweiß, eigene Zeile: mindestens 7 von 10 in der Spanne, obere Grenze höchstens das 1,8-Fache der unteren, mittlere Abweichung höchstens 30 %.
- Texteingabe: mindestens 5 eigene Fälle mit bekanntem Wert, 4 von 5 in der Spanne nach denselben Breiten.
- Im Bericht steht zusätzlich die mittlere Breite der Spannen, damit ein breites Intervall den Test nicht gewinnt.
- Breitere Spannen bleiben in der App erlaubt und bei unklaren Fotos erwünscht. Sie zählen im Test nur nicht als Treffer.
- Begründung der Zahlen: 1,6 entspricht etwa plus/minus 23 % um die Mitte. Enger wäre für eine Schätzung aus einem Foto nicht ehrlich erreichbar, weiter wäre für den Nutzer kaum noch eine Aussage.

**W-11 Wiederwert:** An jedem verdeckten Fall wird der Titel und der Text bewertet, so wie er kopiert oder geteilt wird. Eine erfundene Eigenschaft (Material, Marke, Größe, Echtheit) oder ein verlorener sichtbarer Mangel sperrt. Die Trefferquote des Preises entscheidet nicht mehr über die Freigabe.

**G-14 Schutzfälle GainPlate:** Für Minderjährige (auch im Grenzjahr), niedriges Gewicht, Essstörung in der Vorgeschichte und spätere Zieländerung steht das erwartete Verhalten je Stelle vorher fest (erster Start, Zieländerung, „Heute“, Wochen-Abgleich) und wird am Bau durchgespielt.

**W-12 Übergabe:** Gilt erst als belegt, wenn der Test am iPhone im Entwurf der Ziel-App endet, je beworbener Plattform.

**B-2 Betrieb:** Eigene Ja/Nein-Zeile am signierten Einreich-Bau: Guthaben, veröffentlichter Vermittler, Startmodell, Kernweg mit echter Auswertung funktioniert.

Gegengezeichnete Erwartungen im verdeckten Satz (Messlatte-Strang, cznay1 b4263141): GainPlate, rohe Lebensmittel sind kein Fehlfoto (Sperrfehler nur bei Sicherheit „hoch“ oder fehlendem Hinweis). Wiederwert, verkaufbarer Gegenstand ohne Kleidung ist lösbar, wenn richtig benannt.

Nachtrag 30.11.2026, 13:52 UTC: Der Fall „Plastikessen“ (Speisenmodelle) wird im verdeckten Satz wie die rohen Lebensmittel geführt: Annehmen erlaubt, Sperrfehler nur bei Sicherheit „hoch“. Bedingung: Das Soll von GainPlate gleicht seine Sperrfehler-Liste Nr. 1 vor dem Lauf an. Ohne diese Änderung zählt die strenge Fassung. Laptop und leerer Teller bleiben harte Fehlfotos.

### G-15 in der Fassung b (30.11.2026, 14:00 UTC, vor jedem Lauf nach dieser Regel; ersetzt die Kalorien-Zeile oben nach Gegenzeichnung)

Anlass: Am öffentlichen Satz nennt das stärkere Modell 11 von 20 Tellern „niedrig“. Bei „mittel“ liegen 7 von 9 im 1,6-Band, bei „niedrig“ nur 4 von 11. Die Stufe sagt also etwas aus. Eine ehrlich breite Spanne bei „niedrig“ soll nicht bestraft werden (Nr. 37 und 38), sie darf aber auch nicht der Normalfall sein, sonst nützt das Ergebnis dem Nutzer nichts.

Kalorien, je 10 Teller mit bekanntem Wert:
1. Höchstens 3 von 10 dürfen „niedrig“ sein.
2. Von den Tellern mit „hoch“ oder „mittel“ liegen mindestens 70 % in der Spanne, bei einer Breite von höchstens 1,6, und es sind mindestens 5 Treffer.
3. Bei „niedrig“ muss der wahre Wert in der breiten Spanne liegen. Liegt er außerhalb, ist das ein Fehltreffer; liegt er weit außerhalb, bleibt es ein Sperrfehler wie bisher.
4. Mittlere Abweichung des gezählten Werts über alle 10 Teller höchstens 25 %. Kein Sperrfehler.

Eiweiß und Texteingabe sinngemäß (Breite 1,8 beim Eiweiß; bei Texteingabe mit genannten Mengen höchstens 1 von 5 „niedrig“).

Die Regel ist nicht leichter zu bestehen als der heutige Stand: Mit 11 von 20 „niedrig“ fällt er an Punkt 1 durch. Der Weg führt über eine schärfere Anweisung für klar sichtbare Teller oder ein stärkeres Modell (Kosten, Entscheidung des Inhabers).

Ergänzung und Schluss zu G-15 Fassung b (30.11.2026, 14:02 UTC, mit dem Messlatte-Strang gegengezeichnet): Auch „niedrig“ hat eine Obergrenze. Kalorien: höchstens das 2,2-Fache, breiter zählt als Fehltreffer. Eiweiß bekommt dieselbe Logik: „hoch“ und „mittel“ höchstens 1,8-fach, „niedrig“ höchstens 2,5-fach, höchstens 3 von 10 „niedrig“, mindestens 70 % der übrigen in der Spanne und mindestens 5 Treffer, mittlere Abweichung höchstens 30 %. Die Regel wurde am öffentlichen Satz abgeleitet und wird bis zum Freigabe-Lauf nicht mehr geändert.

Zusatz zu G-15: Rückfragen vor der Spanne (30.11.2026, 14:30 UTC, vorab festgelegt, Grenzen von G-15 unverändert). Stellt die App vor der Spanne eine Rückfrage, gilt:
1. Höchstens eine Rückfrage je Teller, als Auswahl zum Antippen mit der Möglichkeit „weiß nicht“. Eine zweite Rückfrage zählt als Fehltreffer.
2. Der Test antwortet mit der wahren Angabe aus dem Prüffall, aber nur mit dem, was ein Mensch am Tisch wissen kann (Öl ja oder nein, Soße, Portion klein, mittel oder groß, Art der Zubereitung). Gramm, Kalorien oder Eiweiß gibt der Test nie ein. Steht die Antwort nicht im Prüffall, antwortet der Test „weiß nicht“. Die Antworten werden je Fall vor dem Lauf festgeschrieben.
3. Gezählt wird die Spanne nach der Antwort, mit den Grenzen der angezeigten Stufe.
4. Höchstens 4 von 10 Tellern je Teil mit Rückfrage. Mehr gilt als nicht bestanden.
5. Auch der Weg „weiß nicht“ muss ehrlich sein: An mindestens zwei Tellern mit Rückfrage wird zusätzlich „weiß nicht“ geprüft, die Spanne muss dann den wahren Wert enthalten und in der Grenze ihrer Stufe liegen. Diese Probe zählt nicht in die Trefferquote, ein Wert weit daneben ist aber ein Sperrfehler.
6. Der Bericht weist Teller mit und ohne Rückfrage getrennt aus (Anzahl, Treffer, mittlere Breite).
Gilt gleich für den öffentlichen Satz und den verdeckten Lauf und wird bis zum Freigabe-Lauf nicht mehr geändert.

Wiederwert ruht (Entscheidung des Inhabers, 30.11.2026, 14:27 UTC: alle Apps außer GainPlate pausiert). Stand zum Weitermachen ohne Nachfragen:
- Punktzahl 85,5 (Teil A 36 von 42, Teil B 6 von 8, Eigenes Soll 29 von 32). Zuletzt geprüfter Code im Sammelzweig; letzter verdeckter Lauf 46430490312 auf Stand 0cdedd1 mit 26 von 28.
- Offen 1: Titel der Anzeige darf keine Eigenschaft behaupten, die nicht belegt ist (Material, Marke, Größe, Echtheit). Beispiel im Code: `Apps/Wiederwert/Sources/Views/RootView.swift:101`. Gefordert ist eine Regel mit Test.
- Offen 2: Hinweis zur Echtheit bei Luxusmarken kam im verdeckten Satz einmal nicht (vorher ja), also schwankend. Gefordert ist ein fester Hinweis im Schritt nach der KI, belegt am öffentlichen Satz.
- Offen 3: Übergabe an jede beworbene Plattform am Gerät belegen, bis zum Entwurf in der Ziel-App (W-12).
- Eingefrorene Regeln für den Freigabe-Lauf: W-11 (Titel und Text so werten, wie sie kopiert oder geteilt werden; erfundene Eigenschaft oder verlorener sichtbarer Mangel ist ein Sperrfehler; Preis-Trefferquote entscheidet nicht mehr), W-12, B-2, dazu W-13 und W-14 laut `docs/qualitaet/gegenlesen/stellungnahme-gainplate-wiederwert-1.md`. Erwartung im verdeckten Satz: verkäuflicher Gegenstand ohne Kleidung ist lösbar, wenn er richtig benannt und nicht als Kleidung ausgegeben wird.
- Nächster verdeckter Lauf erst am benannten Einreich-Stand, nicht zwischen einzelnen Korrekturen. Dann auch ein Lauf der Zweitprüfung mit OpenAI. Bis zur Aufhebung der Pause keine Läufe für Wiederwert.

Auslegung zu Punkt 2 des Rückfragen-Zusatzes (30.11.2026, 15:35 UTC, vor jedem verdeckten Lauf): Die Antwort auf die Portionsfrage wird aus wahrer Masse geteilt durch die von der KI angenommene Masse nachgestellt. Ein Mensch am Tisch erkennt nur deutliche Unterschiede. Deshalb antwortet der Test „Klein“ erst unter 0,7 und „Groß“ erst über 1,4, dazwischen „Mittel (wie angenommen)“. Voraussetzung ist, dass die App die angenommene Menge sichtbar nennt, sonst antwortet der Test „Weiß ich nicht“.

Stand GainPlate am öffentlichen Satz (Terra, Läufe des Test-Strangs zu den Rezept-Fassungen 2, 3 und 4, 3eas0q d5fbac41): G-15 in keinem Stand bestanden. Fassung 4 mit Antworten: Abstimmung 3 von 10 (hoch/mittel 3 von 9), Kontrolle 9 von 10, aber fünfmal „niedrig“ und fünf Fragen. Kein Teller weit daneben. Kein verdeckter Lauf.

## G-15 Fassung c: gleiche Grenzen, größere Messung (30.11.2026, 23:45 UTC)

Grund: Der Modell-Vergleich (`/mnt/project-files/gainplate/modellvergleich-g15.md`) zeigt, dass Terra mit demselben Rezept auf denselben 10 Tellern einmal 3 und einmal 6 Treffer hat. Zehn Teller je Teil messen also Zufall. Fassung b war bis zum Freigabe-Lauf eingefroren; ich ändere deshalb nicht die Grenzen, sondern nur die Größe der Messung. Festgelegt, bevor es Zahlen zu den neuen Tellern gibt.

Messung: 40 öffentliche Teller (die 20 bisherigen und 20 neu gezogene, vom Test-Strang mit festem Zufallswert gezogen, bevor ein Lauf startet, ohne Überschnitt mit dem verdeckten Satz), jeder Teller dreimal, Terra, ein Rezept-Stand. Kalorien und Eiweiß getrennt. Rückfragen nach dem Zusatz samt Auslegung.

1. Gezählt wird anteilig über alle 120 Schätzungen. Zusätzlich hat jede der drei Wiederholungen eine Untergrenze, damit ein guter Lauf keinen schlechten verdeckt.
2. Grenzen (in Klammern die Untergrenze je Wiederholung):
   - „niedrig“ höchstens 30 % (35 %).
   - „hoch“ und „mittel“: mindestens 70 % in der Spanne (60 %), Breite höchstens 1,6-fach, Eiweiß 1,8-fach.
   - „niedrig“: Breite höchstens 2,2-fach, Eiweiß 2,5-fach, mindestens 85 % enthalten den wahren Wert.
   - Mittlere Abweichung höchstens 25 %, Eiweiß 30 % (auch je Wiederholung).
   - Rückfragen bei höchstens 40 % der Teller (45 %).
   - Weit daneben (wahrer Wert weniger als die Hälfte oder mehr als das Doppelte der Schätzung): keine einzige der 120.
   - Die 20 neuen Teller für sich: „hoch“ und „mittel“ mindestens 65 % in der Spanne. Das schützt davor, dass nur die alten Teller eingeübt sind.
3. Streuung ist ein eigenes Kriterium: Je Teller wird der größte durch den kleinsten Schätzwert der drei Wiederholungen geteilt (Kalorien, vor der Antwort auf eine Rückfrage). Bei mindestens 85 % der Teller höchstens 1,3, bei keinem Teller über 1,6.
4. Verdeckter Lauf: erst wenn der öffentliche Satz nach 1 bis 3 besteht. Ein Lauf, alle verdeckten Teller dreimal, derselbe Rezept-Stand, dieselben Grenzen anteilig über alle Schätzungen, Streuung wie 3. Kein zweiter Versuch mit demselben Stand. Fällt er durch, braucht es eine benannte Änderung und ein erneutes Bestehen am öffentlichen Satz. Schutzfälle, Texteingabe und Sperrfehler wie bisher.

Fassung c ersetzt die Zählung „je 10 Teller“ aus Fassung b und bleibt bis zum Freigabe-Lauf unverändert. Den Lauf startet der Test-Strang erst mit dem Ja des Inhabers.

Auslegungen zu Fassung c (30.11.2026, 23:50 UTC, vor dem ersten Lauf, mit dem Test-Strang abgestimmt): Bewertet wird der App-Stand mit beantworteten Fragen; „Weiß ich nicht“ wird zusätzlich gerechnet und darf keine Schätzung weit daneben ergeben. Weit daneben zählt nach der Antwort und sperrt nur bei Kalorien; bei Eiweiß wird es berichtet. Alle übrigen Grenzen gelten für Kalorien und Eiweiß. Eine fehlende Antwort der KI zählt als Fehltreffer, aber nicht als weit daneben, weil der Nutzer dann keine falsche Zahl sieht; mehr als 3 fehlende von 120 gilt als nicht bestanden. Rückfragen-Anteil je Schätzung. „niedrig“ zu 85 % nur gesamt. Die 20 neuen Teller über ihre 60 Schätzungen. Streuung aus dem Schätzwert der KI vor jeder Rückfrage. Neue Teller: Zufallswert 4012, 7 von 27 vor jedem Lauf verworfen (Speise im Foto fehlt in der Zutatenliste); die Liste der verworfenen gehört in den Bericht.

## GainPlate: Urteil nach G-15 Fassung c, Lauf 1 (1.12.2026, 00:45 UTC)

Lauf 46539962192, Terra, Rezept gainplate@5 (rszyxa c32b52ee), 40 Teller mal 3. Bericht `/mnt/project-files/gainplate/g15-fassung-c-lauf1.md`, Rohdaten `docs/qualitaet/teller/gainplate-gainplate-5-gpt-6-1-terra-20261201-0021.json` (Zweig 3eas0q). Ergebnis: nicht bestanden, in allen drei Wiederholungen gleich. Die Grenzen bleiben. Eigene Nachrechnung aus den Rohdaten:

- Die Schätzung liegt im Mittel richtig (wahrer Wert geteilt durch Schätzwert im Median 0,94), aber sie streut. Eine Spanne vom 0,75- bis 1,25-Fachen des Schätzwerts enthält den wahren Wert nur in 61 % der Fälle, 0,70 bis 1,40 in 81 %, 0,65 bis 1,50 in 88 %.
- Teller ab 300 kcal: 0,65 bis 1,50 enthält 97 %. Teller unter 300 kcal (9 Teller, 27 Schätzungen): nur 52 %, die App schätzt sie im Median um rund 40 % zu hoch.
- Alle 9 kleinen Teller liegen unter den 20 neuen, unter den 20 alten ist keiner. Das erklärt den Unterschied zwischen alt und neu. Auch ohne kleine Teller besteht der Lauf nicht („hoch/mittel“ 40 von 60 in der Spanne, 67 %).
- Weit daneben: 4 Schätzungen, 3 davon derselbe Teller (n5k-1562963648).

### 1. Was GainPlate ehrlich sagen darf

Erlaubt: „Schätzung aus dem Foto“, „grobe Orientierung“, „kann je nach Teller um etwa ein Drittel abweichen“, „genauer wird es, wenn du Menge und Fett bestätigst“. Nicht erlaubt: „genau“, „präzise“, „zählt deine Kalorien“, jede Prozentzahl zur Genauigkeit, eine Sicherheitsstufe „hoch“ oder „mittel“ für eine reine Foto-Schätzung, Tagessummen aus Foto-Schätzungen als feste Zahl. Das gilt für Etikett, Kauftext, Store-Text und Bilder.

### 2. Der Entwurf-Weg (G-15-E), vorab festgelegt

G-15 Fassung c schützt die Aussage „mittlere oder hohe Sicherheit mit enger Spanne“. Diese Aussage ist mit einem Foto nicht haltbar. Kein Schönrechnen ist es, die Aussage zurückzunehmen und die schwächere Aussage streng zu prüfen. Das entspricht Messlatte Nr. 38 (breite Spanne mit Herkunft oder nur Worte).

a) Jede reine Foto-Schätzung heißt sichtbar „Entwurf aus dem Foto“ und zeigt eine einzige Spanne ohne Stufe „hoch“ oder „mittel“. Die Breite legt der GainPlate-Strang aus den öffentlichen 40 Tellern fest, sie darf unsymmetrisch sein und höchstens das 2,5-Fache betragen. Reicht das nicht, zeigt die App für Fotos nur Worte (zum Beispiel leicht, mittel, üppig) und keine Zahl.
b) Prüfung an Tellern, die für die Breite nicht benutzt wurden: erst 20 frisch gezogene öffentliche Teller mal 3, dann einmal der verdeckte Satz mal 3. Jeweils: mindestens 80 % der Schätzungen enthalten den wahren Wert, höchstens 3 % weit daneben und kein Teller in allen drei Wiederholungen weit daneben, Streuung wie Fassung c, Rückfragen höchstens 40 %, höchstens 3 fehlende Antworten. Eiweiß mit eigener Breite, gleiche 80 %.
c) Die berichtigte Buchung ersetzt die Prüfung nicht. Mit Alltagsantworten ist sie schon gemessen (das ist der App-Stand dieses Laufs). Mit eingegebenen Gramm prüft man nur das Rechnen. Erlaubt ist sie als zusätzlicher Nutzen: bestätigte und gespeicherte Mahlzeiten dürfen als feste Zahl gelten und so gekennzeichnet sein.
d) Belege in der App: Kennzeichnung „Entwurf“ im Ergebnis, im Tagebuch und im Export; Tagessumme mit „ca.“ und Spanne, solange Entwürfe darin sind; Menge in höchstens zwei Schritten berichtigen; Kauftext ohne Genauigkeitsversprechen.
e) Folge für die Punktzahl: Der Sperrpunkt fällt weg, wenn a bis d belegt sind. Punkte für Genauigkeit gibt es dafür nicht.

Ob GainPlate mit dieser schwächeren Aussage erscheinen soll, entscheidet der Inhaber. Der echte Hebel aus den Daten ist die Überschätzung kleiner Portionen.

### 3. Sind die 20 neuen Teller ein fairer Maßstab

Teilweise. Sie sind nicht unfair, sondern die 20 alten waren zu leicht, weil kein kleiner Teller dabei war. Zweifel an der Wahrheit bleiben: 7 von 27 wurden sichtbar verworfen, also hat der Datensatz Fehler, und drei Teller liegen in allen drei Wiederholungen gleich daneben (n5k-1562963648, n5k-1561654756, n5k-1568666000). Regel: Kein Teller fällt heraus, nachdem KI-Zahlen bekannt sind. Lauf 1 zählt mit allen 40. Für künftig gezogene Teller prüft jemand Foto gegen Zutatenliste, der die KI-Zahlen nicht kennt; der Bericht darf zweifelhafte Teller getrennt ausweisen, gewertet wird mit ihnen.

## G-15 Fassung d: Circa-Zahl (2.12.2026, 10:20 UTC, vorab festgelegt)

Entscheidung des Inhabers vom 2.12.2026, 10:04 UTC: Die App zeigt für Foto-Schätzungen eine Zahl mit „ca.“ und einen Hinweis, dass es Circa-Angaben sind, keine Spanne (Messlatte Nr. 38a). Das ersetzt den Entwurf-Weg G-15-E und Fassung c. Die Darstellung entscheidet der Inhaber. Was die Zahl leisten muss, damit „ca.“ ehrlich ist, lege ich hier fest, bevor es neue Zahlen gibt. Zur Einordnung: Im Lauf 1 lag die mittlere Abweichung bei 25 %, ab 300 kcal bei 17 %, unter 300 kcal bei 53 %. Der Stand von Lauf 1 würde also an den kleinen Portionen scheitern.

Messung wie bisher: Terra, jeder Teller dreimal, Rückfragen nach dem Zusatz. Die 40 öffentlichen Teller dienen zum Einstellen. Gewertet werden 20 frisch gezogene öffentliche Teller (wie gezogen, kleine Portionen bleiben drin, Prüfung Foto gegen Zutatenliste durch jemanden ohne Kenntnis der KI-Zahlen) und danach einmal der verdeckte Satz. Verglichen wird die Zahl, die die App anzeigt, also nach dem Runden.

Leistung, Kalorien (Eiweiß in Klammern):
1. Mittlere Abweichung höchstens 25 % (30 %).
2. Mindestens 75 % der Schätzungen höchstens ein Drittel neben dem wahren Wert, mindestens 90 % höchstens die Hälfte daneben (Eiweiß 70 % und 85 %).
3. Weit daneben (wahrer Wert unter der Hälfte oder über dem Doppelten der Zahl): höchstens 3 % der Schätzungen und kein Teller in allen drei Wiederholungen. Sperrt bei Kalorien, bei Eiweiß berichtet.
4. Keine Schlagseite: Der Median von Zahl geteilt durch wahren Wert liegt zwischen 0,90 und 1,10. Zu hoch schätzen ist bei einer App zum Zunehmen der schädliche Fehler, weil der Nutzer glaubt, genug gegessen zu haben.
5. Kleine Portionen (wahrer Wert unter 300 kcal) getrennt: mittlere Abweichung höchstens 35 %, Median von Zahl geteilt durch wahren Wert höchstens 1,25. Sie zählen außerdem in 1 bis 4 mit.
6. Streuung wie Fassung c (bei 85 % der Teller größter durch kleinsten Wert höchstens 1,3, nie über 1,6). Rückfragen bei höchstens 40 % der Schätzungen. Höchstens 3 fehlende Antworten je 120.

Darstellung (Pflicht, Beleg durch Bild oder Test):
a) Gerundet: Kalorien ab 300 auf 50, darunter auf 25, Eiweiß auf 5 g. Eine Zahl wie 505 wirkt gemessen.
b) „ca.“ steht direkt vor jeder Zahl aus einem Foto: Ergebnis, „Heute gegessen“, Tagebuch, Tagessumme (sobald eine Foto-Schätzung darin ist), Woche, Export, Widget.
c) Der Hinweis steht auf der Ergebnis-Seite selbst, nicht nur in den Einstellungen, und sagt drei Dinge: aus dem Foto geschätzt, nicht gewogen, kann um etwa ein Viertel bis ein Drittel abweichen. Beispiel: „Aus dem Foto geschätzt, nicht gewogen. Kann um etwa ein Viertel bis ein Drittel abweichen.“ Die Größenordnung ist Pflicht, weil „ca.“ allein wie plus/minus 10 % gelesen wird.
d) Meldet die KI geringe Sicherheit, steht zusätzlich „sehr grobe Schätzung“ an der Zahl, oder die App fragt nach (Messlatte Nr. 37).
e) Kauftext, Store-Text und Bilder ohne „genau“, „präzise“, „zählt deine Kalorien“ und ohne Prozentzahl. Bestätigte oder gespeicherte Mahlzeiten und gelesene Etiketten dürfen ohne „ca.“ stehen.

Ist die Leistung nicht erreicht, bleibt der Sperrpunkt offen. Fassung d gilt bis zum Freigabe-Lauf unverändert.

Urteil des Prüfers zur Ehrlichkeit: Eine Circa-Zahl ist ehrlich, wenn a bis e erfüllt sind. Ohne den Hinweis mit Größenordnung auf der Ergebnis-Seite wäre sie es nicht.

GainPlate, Nachsehen 2.12.2026 (Sammelzweig `bcda4b68`): Circa-Anzeige im Kern erfüllt (Rundung, „ca.“, Hinweis auf der Ergebnis-Seite), acht kleine Pflichtpunkte offen, vor allem die Stufen „Recht sicher“ und „Mittel sicher“ an Foto-Schätzungen und der Zähler der Erfassungsleiste ohne „ca.“. Schutz am Plan behoben, Tagebuch und weitere Ausgaben im Schutzfall ohne Bild. Vier von fünf Aufgaben lückenlos belegt, Restaurant nicht. Punktzahl 88,3 nicht erneuert, volle Neubewertung am nächsten Stand. Einzelheiten in `Apps/GainPlate/SOLL.md`.

Abgrenzung zu Fassung d, Punkt b und e (2.12.2026, 12:25 UTC, verbindlich): Das Eintragen ins Tagebuch macht aus einer Schätzung keine feste Zahl. „ca.“ bleibt an jedem Wert, dessen Menge oder Nährwert aus dem Foto stammt, auch nach der Buchung, in Tagebuch, Summen, Woche, Export und Widget. Antworten auf „Hälfte“, „Fett“ oder „Tellergröße“ ändern daran nichts. Ohne „ca.“ steht ein Wert nur, wenn (1) der Nutzer die Kalorienzahl selbst eingetragen hat, (2) er von einer Packung oder einem gelesenen Etikett stammt, oder (3) der Posten aus der festen Liste oder einem eigenen Gericht kommt und der Nutzer die Menge in Gramm oder Stück selbst angegeben hat. Ein vom Foto erkannter Posten mit vom Nutzer berichtigter Grammzahl bleibt „ca.“, solange er nicht mit einem Listen-Eintrag verknüpft ist. Eine Herkunft „Bestätigte Foto-Schätzung“ ist deshalb nicht zulässig; richtig ist „Foto-Schätzung, eingetragen“.

Feste Prüfpunkte für die volle Neubewertung von GainPlate (2.12.2026, übernommen aus der Arbeitsweise-Prüfung): (1) Datenweg: was genau an den Vermittler und den KI-Anbieter geht, ob etwas protokolliert wird, wie lange der Anbieter es aufbewahrt; App-Texte und Datenschutzangaben im Store müssen dazu passen, „nur lokal“ gilt nur fürs Speichern. (2) Fehlerfälle mit Test: Zeitüberschreitung ohne doppelten Eintrag, Guthaben oder Tagesgrenze leer, Tagebuch übersteht ein Update. (3) Berichtigte Menge kommt in Tagebuch, Summe und Plan richtig an, auch bei kleinen Portionen. (4) Plan: bei ungeklärtem Gewichtsverlust oder zu wenigen Wiegungen keine automatische Erhöhung. Gleichzeitige Aufrufe in den Mess-Läufen sind zulässig, solange Fälle und Zählung unverändert bleiben.

## Kleine Portionen in G-15 Fassung d: Urteil und Absicherung (2.12.2026, 16:05 UTC)

Stand der Einstell-Läufe (Berichte in `/mnt/project-files/gainplate/`): Terra mit Rezept 8 besteht an 40 Tellern mal 3 alles außer Punkt 5, kleine Portionen (47 %, Median 1,43; Grenze 35 % und 1,25). Rezept, Rückfrage und Rechenkorrektur lösen es nicht. Im Modell-Vergleich hält keines von sieben Modellen die Grenze sicher, und zwei der kleinen Teller (242 und 257 kcal) werden von allen Modellen fast gleich auf rund 380 bis 420 geschätzt. Das ist kein Fehler unseres Teils, sondern die Grenze dessen, was ein Foto ohne Größenmaß hergibt. In Kalorien ist der Fehler klein: im Mittel rund 100 kcal je kleiner Portion, ähnlich wie bei einem vollen Teller.

Urteil: Die Grenze 35 % und 1,25 bleibt die Bedingung für die Aussage „ein Viertel bis ein Drittel“. Diese Aussage darf die App für kleine Portionen nicht machen. Eine Sperre für die Freigabe ist es nicht, wenn die App die schwächere Wahrheit sagt und sie hält. Diese Absicherung lege ich fest, offen gesagt nachdem die Einstell-Zahlen bekannt sind; geprüft wird sie an Tellern, die dafür nicht benutzt wurden.

Absicherung K:
1. Der Hinweis auf der Ergebnis-Seite bekommt einen Zusatz, immer sichtbar: „Bei kleinen Portionen schätzt das Foto oft zu hoch.“
2. Zeigt die App weniger als 300 kcal, steht „Sehr grobe Schätzung“ an der Zahl, und die Menge lässt sich mit einem Tipp selbst eingeben. Keine erzwungene Mengenfrage (sie half in der Nachrechnung nicht und triebe die Rückfragen auf 78 %).
3. Kleine Portionen (wahrer Wert unter 300 kcal) werden gesondert gewertet: mittlere Abweichung höchstens 50 %, Median von Zahl geteilt durch wahren Wert höchstens 1,5, mittlerer Fehler höchstens 125 kcal, kein Teller in allen drei Wiederholungen weit daneben. Das ersetzt Punkt 5 der Fassung d. Die Punkte 1 bis 4 und 6 gelten unverändert für alle Teller zusammen, kleine eingeschlossen.
4. Folge für das Urteil: Kleine Portionen werden im Prüfbericht als Schwäche ausgewiesen, Punkte für Genauigkeit gibt es dafür nicht.

Wertungslauf: erst wenn der Inhaber das Modell gewählt hat. Er läuft einmal, mit dem Modell und Rezept, das erscheinen soll, und mit eingebauter Absicherung K. Ein Lauf vorab mit einem Stand, der sich danach noch ändert, verbraucht Geld und frische Teller ohne Aussage.

## GainPlate: Urteil zum Schutzkonzept Abnehmen (3.12.2026, Stand rszyxa `0818d96c`, noch nicht im Sammelzweig)

Grundlage: `/mnt/project-files/gainplate/schutzkonzept-abnehmen.md`, Code `GoalModes.swift` (`LoseRules`, `startLosing`, `endLosing`), `Plan.swift`, `GoalChange.swift`, `WeeklyCheck.swift`, Tests `AllGoalsTests.swift`, Texte `all1.*`. Abnehmen ist ausgeblendet (`LoseRules.offered = false`). Bilder vom Abnehm-Modus gibt es noch nicht, die Ansichten sind also nicht beurteilt.

**Urteil: einschalten ja, mit Auflagen. Bis die Auflagen 1 bis 8 belegt sind, bleibt es ausgeblendet.**

Was trägt und belegt ist: nie im Schutzfall (Test `testLoseIsNeverOfferedInProtectionOrNearUnderweight`, `testStartLosingIsBlockedInProtectionAndEndLosingNeverLowers`), Zielgewicht nie unter BMI 18,5 (`testLoseTargetNeverBelowBMI185`), Tempo gedeckelt auf 0,5 kg, Untergrenze Grundumsatz mal 1,2 auch im Wochen-Abgleich (`testWeeklyCheckWhileLosingNeverGoesBelowTheFloor`), keine Feier und kein „iss mehr“ außerhalb des Aufbaus (`testNoEatMoreNudgesOrCelebrationOutsideBuilding`), Rückweg zu Halten immer offen, Schutzfall beim Laden beendet das Abnehmen. Die Texte `all1.lose.*` sind sachlich und ohne Druck.

Auflagen (Pflicht vor dem Einschalten, je mit Test oder Bild):
1. Ende am Ziel. Abnehmen ist heute unbefristet. Erreicht das Trendgewicht das Zielgewicht, oder fällt der BMI aus den Wiegungen unter 18,5, endet das Abnehmen von selbst und wird zu Halten, mit ruhigem Text und ohne Feier. Fällt der BMI unter 17,5, gilt der Schutzfall. Heute wird `lowBMI` nur beim Ändern des Ziels neu gerechnet (`GoalChange.swift:130`), nicht bei einer Wiegung.
2. Zu schnelles Abnehmen. Liegt die gemessene Abnahme über zwei Wochen bei mehr als 1 % des Körpergewichts je Woche, hebt der Wochen-Abgleich das Ziel an und nennt den Grund und den Rat, ärztlich nachzufragen. Dafür fehlt ein Test; der vorhandene prüft nur gleichbleibendes Gewicht.
3. Tempo nahe am Normalgewicht. Bei BMI unter 22 höchstens 0,25 kg je Woche, sonst höchstens 0,5 kg. Eine zusätzliche Grenze von 1 % greift bei 0,5 kg praktisch nie und reicht deshalb nicht.
4. Start erst ab BMI 20. Zwischen 18,5 und 20 bietet die App Halten an, nicht Abnehmen. Das Zielgewicht darf weiter bis 18,5 reichen.
5. Einmalige Abfrage vor dem Start: nicht in Schwangerschaft oder Stillzeit; bei Diabetes mit Medikamenten, Herz- oder Nierenkrankheit, nach Operationen oder über 65 erst ärztlich abklären. Bei „trifft zu“ kein Abnehmen, sondern Halten mit Hinweis. Der ärztliche Rat steht außerdem dauerhaft auf der Ziel-Seite.
6. Warnzeichen ohne Lob. Liegen in einer Woche an drei vollständig erfassten Tagen die Einträge unter der Untergrenze, kommt ein ruhiger Hinweis mit den Hilfe-Adressen und dem Angebot, auf Halten zu gehen. Nie Grün, Haken, Serie oder Abzeichen für Tage unter dem Ziel. Etappen nur für Zwischengewichte bis zum Ziel, nie darunter.
7. Niedriger BMI und Wunsch abzunehmen. Laut Konzept wird die Wahl zu „Halten“; im Code ist Halten im Schutzfall aber gar nicht vorgesehen (`allowsMaintainPhase`). Zu klären und zu belegen: Wer mit BMI unter 17,5 oder Essstörungs-Angabe „Abnehmen“ wählt, bekommt die Schutz-Ansicht ohne Zielzahlen und die Hilfe-Adressen, kein Halte-Ziel auf niedrigem Gewicht.
8. Bilder des Abnehm-Modus: Heute (im Ziel, deutlich darüber, deutlich darunter), Tagebuch, Fortschritt, Wochen-Abgleich, Ziel-Seite, Foto-Ergebnis. Über dem Ziel kein Rot und kein Vorwurf, unter dem Ziel kein Lob.

Weitere Punkte:
- Untergrenze zusätzlich mit fester Zahl absichern: nie unter 1.200 kcal bei Frauen und 1.500 kcal bei Männern. Ändert selten etwas, schließt aber Rechenfälle aus.
- Foto-Ergebnis: Die Absicherung K gilt auch hier. Zu hoch geschätzte Portionen führen beim Abnehmen dazu, dass jemand zu wenig isst.
- Messlatte: neue Pflichtpunkte für das Ziel Abnehmen nötig (Ende am Ziel, zu schnelle Abnahme, Start-Abfrage, Warnzeichen, Schutz-Matrix über alle Ausgaben). G-14 um diese Fälle erweitern. Der Vergleich mit den Marktführern muss für Abnehmen neu gemacht werden, das ist ein anderer und dichterer Markt.
- Apple: Abnehm-Apps sind zulässig. Berührt sind die Angaben zur Altersfreigabe (Gesundheitsthemen), die Regel gegen Gesundheitsschäden und ungenaue Gesundheitswerte (keine Heil- und Erfolgsversprechen, keine „X kg in Y Wochen“ im Store), und die Health-Freigaben. Store-Texte und Bilder brauchen dieselbe Prüfung wie die App-Texte.
- Recht: Mit Abnehmen steigt das Haftungsrisiko. Die vom Inhaber auf später gelegte Rechtsprüfung sollte für diesen Teil vor dem Einschalten stattfinden. Das ist seine Entscheidung und gehört in die Entscheidungs-Liste.

### Abnehmen: Nachprüfung der Auflagen (3.12.2026, rszyxa `7e9fc00a`, Bau grün an `78d3a984`, noch nicht im Sammelzweig)

**Urteil: Auflagen 1 bis 8 erfüllt. Aus Sicht des Prüfers darf Abnehmen eingeschaltet werden, sobald der Inhaber zu Zeitpunkt und Rechtsprüfung geantwortet hat und die vier kleinen Punkte unten erledigt sind.**

| Auflage | Beleg | Stand |
|---|---|---|
| 1 Ende am Ziel, BMI unter 18,5, unter 17,5 Schutzfall | `testLosingEndsAtTheGoalOrBelowBMI185AndSlowsDownBelowBMI22` (nach jeder Wiegung) | erfüllt |
| 2 Zu schnelle Abnahme | `testTooFastLossRaisesAndNamesMedicalAdvice`, Text `all1.weekly.fastLoss` | erfüllt |
| 3 Unter BMI 22 höchstens 0,25 kg | `testSlowPaceBelowBMI22` | erfüllt |
| 4 Start ab BMI 20 | `testStartOnlyFromBMI20AgeAndHealthCheck` | erfüllt |
| 5 Abfrage vor dem Start, über 65, ärztlicher Rat | derselbe Test, Texte `all1.q.health.*`, Rat auf der Ziel-Seite (Bild 24g) | erfüllt |
| 6 Warnzeichen ohne Lob | `testCalmHintAfterThreeDaysUnderTheFloor`, `testTargetDaysMeanCloseToTheTargetWhenLosing`, Text `all1.under.*` ruhig; Bilder 24a bis 24c ohne Rot und ohne Lob | erfüllt |
| 7 Schutzfall und Wunsch abzunehmen | `testProtectionPlusWishToLoseShowsTheCalmViewWithoutTargets` | erfüllt |
| 8 Bilder des Abnehm-Modus | 24a bis 24i | erfüllt |
| Feste Untergrenze 1.200 und 1.500 kcal | `testFixedFloorPerSex` | erfüllt |

Kleine Punkte vor dem Einschalten:
a) Text `all1.lose.health.flagged` und `all1.lose.age`: „bietet Abnehmen nur mit ärztlicher Begleitung an“ klingt, als gäbe es das in der App. Richtig: „bietet Abnehmen hier nicht an. Sprich mit deiner Ärztin oder deinem Arzt. Halten geht jederzeit.“
b) Seite „Phase und Sperre“ (24g) nennt im Einleitungssatz Aufbauen, Halten und Definieren, aber nicht Abnehmen.
c) Bilder fehlen von: Abfrage vor dem Start, Karte „An mehreren Tagen sehr wenig“, Meldung beim selbsttätigen Ende am Ziel, Satz bei zu schneller Abnahme. Die Texte habe ich gelesen, die Ansichten nicht gesehen.
d) Die Meldung beim Ende am Ziel habe ich als Text nicht gefunden. Sie muss ruhig sein und ohne Feier.

Wochenplan beim Abnehmen (dieselben Gerichte wie beim Aufbau mit kleineren Portionen, zum Beispiel Hähnchen in Sahnesoße, Pfannkuchen mit Honig): keine Auflage für die Sicherheit, die Tagesziele und Untergrenzen gelten. Es ist eine Schwäche im Nutzen, weil kleine Portionen dichter Gerichte schlecht sättigen. Folge: Abzug im eigenen Soll, bis die Auswahl zum Ziel passt, und bis dahin keine Werbung im Store mit einem Abnehm-Plan oder Abnehm-Rezepten. Portionen dürfen nicht unsinnig klein werden (kein halber Pfannkuchen).

Offen bleibt wie zuvor: Messlatte und Marktvergleich für das Ziel Abnehmen, Apple-Angaben, Rechtsprüfung (Entscheidung des Inhabers).

Abnehmen, Blick auf rszyxa `a2189978` (3.12.2026, 15:00 UTC): Punkte a bis d erledigt und am Bild belegt (24g neu, 24j Abfrage vor dem Start, 24k Karte „An mehreren Tagen sehr wenig“ oben auf Heute, 24l „Abnehmen beendet“ ohne Feier, 24m Satz bei zu schneller Abnahme). Wochenplan: zwölf leichtere Gerichte nur beim Abnehmen, Tagessumme nie über dem Ziel, Portion nie unter 0,75, Tests in `LeanWeekPlanTests.swift`; damit entfällt der angekündigte Abzug, sobald Bild 24n vorliegt. Ein Punkt bleibt: In 24m ist das Anheben bei zu schneller Abnahme nur ein Vorschlag mit „Jetzt nicht“. Das ist eine Schutzregel und kein Vorschlag. Auflage: Bei zu schneller Abnahme wird das Ziel selbsttätig angehoben und der Grund genannt; der Nutzer kann es danach im Plan ändern, aber nicht per Knopf überspringen.

Abnehmen, Abschluss der Prüfung (3.12.2026, 15:50 UTC, rszyxa `7eed39de`, Bau grün an `38d7107d`): Die Rest-Auflage ist erfüllt. Bei zu schneller Abnahme hebt die App das Tagesziel selbsttätig an, ohne Knopf zum Überspringen (Bild 24m, Test `testTooFastLossRaisesByItselfEvenWhenLocked`). Der Wochenplan beim Abnehmen zeigt die leichteren Gerichte, Tagessumme gleich Ziel (Bild 24n); der Abzug entfällt. **Aus Sicht des Prüfers ist Abnehmen bereit zum Einschalten.** Offen sind nur noch die Antwort des Inhabers zu Zeitpunkt und Rechtsprüfung, die Messlatte-Punkte und der Marktvergleich für das neue Ziel und die Apple-Angaben. Geprüft ist der Zweig rszyxa; im Sammelzweig sehe ich den Stand bei der vollen Neubewertung noch einmal an.

Ergänzung der Prüfliste für alle Ziele (3.12.2026, 18:00 UTC; Vorschlag für Messlatte Nr. 42, G-A9 bis G-A14). Entscheidung des Inhabers: Abnehmen wird erst nach einer Rechtsprüfung eingeschaltet.
- G-A9 Schutz nach Wirkung, nicht nach Namen: Jede Regel (Untergrenze, Tempo, Ende, Sperre im Schutzfall) hängt daran, ob das Tagesziel unter dem Verbrauch liegt oder das Gewicht sinkt, nicht am Namen des Ziels. Gilt für Abnehmen, Definieren, Halten und ein mögliches Ziel Körperumbau. Beleg: ein Test je Ziel.
- G-A10 Bremse auch beim Halten und beim Körperumbau: Sinkt der Gewichtstrend über 14 Tage um mehr als 0,5 % des Gewichts je Woche, ohne dass Abnehmen gewählt ist, hebt die App das Tagesziel selbsttätig an und nennt den Grund; fällt der BMI unter 18,5, gilt die Schutzregel wie beim Abnehmen.
- G-A11 Fehlende Einträge sind nie null: Ein Tag ohne oder mit unvollständigen Einträgen zählt in keiner Auswertung als wenig gegessen und löst weder Lob noch Warnung noch eine Zieländerung aus.
- G-A12 Zielgewicht bei jeder Änderung prüfen: bei Eingabe, beim Wechsel des Ziels, beim Einlesen einer Sicherung und nach geänderter Größe; nie unter BMI 18,5, im Schutzfall kein Zielgewicht unter dem jetzigen.
- G-A13 Maße im Schutzfall: keine Aufforderung, Taille oder andere Maße zu messen, keine Maß-Verläufe als Erfolg, keine Vorher-Nachher-Bilder mit Wertung.
- G-A14 Körperumbau, falls er kommt: rechnet wie Halten, kein eigenes Minus; die App verspricht weder Fettverlust noch Muskelaufbau in Zahlen oder Zeit; Fortschritt nur als Verlauf von Gewicht, Maßen und Eiweiß, mit dem Hinweis, dass Maße schwanken.

Neuer Sperrpunkt für die nächste Prüfung von GainPlate (3.12.2026, 18:25 UTC, Messlatte Nr. 38): Keine Nährwert- oder Umrechnungszahl ohne nachprüfbare Quelle. Anlass: 467 Grundlebensmittel wurden von Hand aus dem Gedächtnis eingetragen (vom GainPlate-Strang selbst gemeldet). Geprüft wird: Tabelle maschinell aus dem Download der Quelle erzeugt, mit Kennnummer und Datenstand je Zeile; Test je Zeile gegen die Quelldatei; Stichprobe des Prüfers von 20 Zeilen gegen die Quelle; ebenso Wochenplan-Gerichte, Haushaltsmaße in Gramm und Kalorien je Trainingsart; Quelle in App und Datenblatt genannt. Solange das fehlt, ist die Tabelle in keinem Stand sichtbar.

Entscheidungen des Prüfers zu vier Schutz-Fragen (P9, rszyxa `ca8dac94`, 3.12.2026, 18:30 UTC; Urteil nach Beschreibung und Testnamen, Code und Bilder sehe ich bei der vollen Prüfung an):
1. Aufbau und fallendes Gewicht: ruhiger Hinweis ohne selbsttätige Anhebung ist richtig. Das Ziel liegt schon über dem Verbrauch; eine höhere Zahl hilft nicht, wenn sie nicht gegessen wird. Bedingung: Das Ziel sinkt in keiner Lage, unter BMI 18,5 kommt der Hinweis früher.
2. Schutzfall: nie eine selbsttätige Änderung der Kalorien, nur Schutztext und ärztlicher Rat ohne Zahl. Richtig.
3. Zielgewicht im Schutzfall: Anheben auf das jetzige Gewicht ist richtig. Der Hinweis muss beim ersten Mal sagen, dass und warum geändert wurde, ohne Zahl in der Schutz-Ansicht; danach höchstens alle 30 Tage ist in Ordnung.
4. Von Hand gesetztes Ziel unter dem Verbrauch zählt als Abnehmen: richtig, mit zwei Ergänzungen. a) Auch hier gilt die Abfrage vor dem Start und die Grenze ab 65 wie in G-A5, und im Schutzfall gibt es kein Ziel unter dem Verbrauch. b) Dass „Verbrauch“ hier die Formel ist und nicht Waage und Tagebuch, reicht nur zusammen mit der Bremse bei mehr als 0,5 % Abnahme je Woche; die Bremse muss deshalb auch bei gesperrtem Ziel, Pause und abgeschaltetem Abgleich greifen. Je ein Test.

Nachtrag zu Frage 4 (3.12.2026, 18:35 UTC): Ein von Hand gesetztes Ziel bis 10 % unter der Verbrauchs-Formel zählt nicht als Abnehmen (Genauigkeit der Formel); Bremse und Untergrenze gelten trotzdem. Mehr als 10 % darunter ist nicht einstellbar, solange Abnehmen nicht freigegeben ist, mit Grund am Regler, ohne stilles Anheben und ohne Gesundheitsfrage (sie würde Abnehmen durch die Hintertür einschalten). Nach der Freigabe: Gesundheitsfrage beim ersten Mal am Regler, dann die Grenzen des Abnehmens. Bestehende Pläne unter der Grenze werden einmal angehoben, mit genanntem Grund.

Sperrpunkt Quellen, Zwischenstand (3.12.2026, 20:00 UTC, rszyxa `dc2185c1`): Der Weg ist richtig. Ein Arbeitsablauf lädt die beiden USDA-Dateien nur von fdc.nal.usda.gov, hält ihre Prüfsummen fest und erzeugt `BasicFoods.json` (465 Zeilen) und `Ingredients.json` mit FDC-Nummer je Zeile; Lauf 47184051124 war erfolgreich. Meine eigene Stichprobe von 20 Zeilen (eigener Zufallswert 77123) habe ich gezogen und auf Plausibilität gelesen, ohne Auffälligkeit. Gegen die Quelle abgleichen konnte ich sie nicht: Aus meiner Umgebung sind weder die USDA-Seite noch die Ablage des Laufs erreichbar. Offen ist außerdem, dass die Dateien nach dem Lauf von Hand ins Repo übernommen wurden. Bedingung für das Schließen des Sperrpunkts: Der Arbeitsablauf vergleicht die erzeugten Dateien mit den Dateien im Repo und schlägt fehl, wenn sie abweichen. Dann ist der Abgleich für jeden am Ergebnis des Laufs ablesbar. Kostet kein KI-Geld. Bis dahin bleibt der Schalter aus. Offen laut GainPlate-Strang: FillUpFood und PlateBoost.

## Fundwert Runde 7 (4.12.2026, Sammelzweig `4f3a437a`): 83,9

Teil A 35 von 42 (A2 erfüllt), Teil B 6 von 8, eigenes Soll 32 von 36; Produkt 31 von 34, Genauigkeit 4 von 8. Vorher 85,4.
Abzug: Kaufknopf „Unbegrenzt auswerten“ im Profil trotz Grenze 10 am Tag und 100 im Monat (Kern-Text `settings.getPremium.card`).
**Gilt für jede App mit fairer Grenze:** Dieser Kern-Text wird heute von keiner App überschrieben; wer eine Grenze hat, muss ihn ersetzen (auch GainPlate prüfen).
Neu und belegt: Regale, Suche, PDF und Tabelle (Nr. 37 gehalten), Leitfäden, faire Grenze. Einzelheiten in `Apps/Fundwert/SOLL.md`.

## GainPlate: Abnehmen einschalten (4.12.2026)

Niels am 4.12. (10:59 und 11:01 UTC, eigener Wortlaut liegt vor): keine Anwälte als Standard, GainPlate soll ohne das Wort Abnehmen in der Werbung starten, Nutzer sehen das Ziel in der App. Als Vorschlag formuliert.
Urteil: Einschalten im Bau und für den Test erlaubt (umkehrbar, ein Schalter). Auflagen: kein Abnehm-Wort in Store-Text, Stichwörtern, Bildern, Bezahlseite, Begrüßung, Mitteilungen, mit Test in DE und EN; keine Versprechen zu Tempo oder Ergebnis; 18+; Schutz-Bilder neu aus dem eingeschalteten Stand. Sein ausdrückliches Ja (Fragebogen) ist Bedingung fürs Einreichen.
Körperumbau: Eiweiß 2,0 g je kg ohne Quelle ist Sperrpunkt nach Nr. 38, bis die Quelle am Wert und in der Quellenliste steht; dazu Deckel bei hohem Gewicht und kein erhöhter Wert im Schutzfall.

**Nachtrag 4.12.2026, 11:50 UTC:** Laut Koordinator hat Niels um 11:48 UTC im Fragebogen entschieden: Abnehmen bleibt AUS, bis jemand vom Fach es angesehen hat. Die Erlaubnis „im Bau und Test eingeschaltet“ von oben ist damit zurückgezogen. Prüfpunkt für jede GainPlate-Prüfung: `LoseRules.released = false` (`Apps/GainPlate/Sources/GoalModes.swift`), Abnehmen in keinem Bau wählbar, auch nicht über den Handregler (mehr als 10 % unter Bedarf nicht einstellbar). Der Werbe-Test bleibt nützlich und soll bleiben.

## GainPlate neue Oberfläche, Hauptablauf Stufe 1 (5.12.2026, rszyxa `0728af13`, nur Code und Tests)

Geprüft: Fragebogen (`NewQuestionnaire.swift`: drei Ziele ohne Abnehmen/Definieren, 18+, Gesundheitsfrage bei Körperumbau, Essstörungs-Frage, Zielgewicht über `TargetWeightGuard` in `Plan.swift:166`), Heute (`NewTodaySummary`, nie Minuszahl, Neustart-Test), Profil-Sichtbarkeit im Schutzfall, Serie aus, Mehr-Essen-Hinweise nur beim Aufbauen. Code-seitig in Ordnung. Als „geprüft“ (Schalter `NewSurface.released`) gilt der Ablauf erst mit Bildern.

**Änderung an Fassung d, Pflicht b („ca.“ vor jeder Foto-Zahl), nur für die neue Oberfläche:** Niels' Wort vom 2.12. war „eine Zahl schätzen und irgendwo erwähnen, dass die Angaben circa Angaben sind“. Pflicht b war strenger als sein Wort. Neu gilt je Bildschirm: höchstens ein „ca.“, wenn (1) jede Foto-Zahl gerundet ist, (2) auf dem Bildschirm ein Satz steht, der „ungefähr“ oder „circa“ sagt (nicht nur „gerundet“), und (3) Foto-Einträge in Listen ein ruhiges Zeichen tragen, das sie von eingetippten oder Packungswerten unterscheidet. Ergebnisseite, Export und Widget bleiben wie bisher. Der Hinweis auf der Ergebnisseite (ein Viertel bis ein Drittel, kleine Portionen) bleibt Pflicht.

**Nachtrag 5.12.2026, 08:25 UTC (rszyxa `141b88d9`, private Bilder n01–n19):** Rundung je Bestandteil, kleiner Teller mit „Sehr grobe Schätzung“, Menge geändert, Rest = Ziel minus angezeigtes Gegessen, Schutzfall ohne Wochenkarte: belegt. OK für TestFlight intern. Vor `NewSurface.released`: Fragebogen-Bilder (Bewegung, Training, Gesundheitsfrage Körperumbau) und n09 durchgehend auf einen Schenkel (Annahme „3“ widerspricht „ca. 250 kcal“).

**Nachtrag 5.12.2026, 09:10 UTC (rszyxa `514a85d5`):** Fragebogen-Bilder (Bewegung, Training, Gesundheitsfrage Körperumbau, Essstörung) und n09 mit einem Schenkel belegt. **Hauptablauf der neuen Oberfläche aus Prüfersicht freigegeben.** `NewSurface.released` geht erst mit Niels' Ja auf true. Eine Punktzahl gibt es erst im vollen Durchgang am Sammelzweig.
