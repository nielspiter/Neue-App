# Soll-Konzept: Wiederwert

## Spitzenplan (30.12.2026)
**Hauptsache:** Ein Foto von der Sache wird zur Anzeige mit Preis, die du nur noch prüfst und abschickst.
**Gefühl:** leicht und ein bisschen stolz: weg damit, und es hat Geld gebracht.
**Signaturmoment (vorhanden, bleibt):** Beim Eintragen des Verkaufs löst sich das Preisschild aus der Ecke des Fotos, kippt und rastet als
Erlös wieder ein, die Summe des Monats zählt hoch (`Showcase/ShowcaseSale.swift`).

| Seite | Zweck | Hauptaktion | Nächster Schritt |
|---|---|---|---|
| Start | alle Teile und was als Nächstes dran ist | Teil fotografieren | Foto |
| Warten | die Anzeige entsteht vor deinen Augen | keine, Schließen geht immer | Ergebnis |
| Ergebnis | Entwurf mit Preis und Spanne prüfen | Anzeige übernehmen | Börse |
| Teil | Stand bis verkauft | je Stand genau ein Knopf | verschicken |
| Prüfen | fremdes Angebot einschätzen | Angebot fotografieren | Urteil lesen |
| Einnahmen | was der Monat gebracht hat | „Verkauf eintragen“ | Teil wählen |

**Verstöße gegen A-Regeln und Abhilfe**
- K6 ✓ Ließ sich nichts mehr sichern (Speicher voll), merkte es niemand, an rund 55 Stellen. Jetzt steht es oben, mit Knopf zum Wiederholen.
- K7 ✓ „Käufe wiederherstellen“ sagte ohne Verbindung „Kein aktives Abo gefunden“. Jetzt steht dort, dass Apple nicht erreichbar ist.
- K7 ✓ Nach „Alle Daten löschen“ standen im Fragebogen wieder die alten Antworten.
- K7 ✓ Nach dem Sprachwechsel blieben Kamera, Zustimmung und Bezahlseite in der alten Sprache.
- ✓ Die KI schrieb die Anzeige in der Sprache des iPhones statt in der gewählten. Jetzt stimmt es ab dem nächsten Start der App.
- D4 ✓ Mit dem neuen Kern wäre die weiße Schrift beim Warten auf hellem Grund kaum lesbar gewesen. Sie geht jetzt mit hell und dunkel.
- ✓ Monate, Fristen und Datum zählen immer gregorianisch, auch mit Region Saudi-Arabien.
- ✓ Preise auf der Bezahlseite stehen in der Schreibweise der gewählten Sprache.
- R1 bleibt: Teil löschen fragt vorher, weil die Fotos endgültig weg sind. Ablegen, Preise ändern und Verkauf lassen sich zurücknehmen.

**Mögliche Probleme und Vorbeugung**
- KI irrt sich: Der Entwurf ist änderbar, unbelegte Angaben heißen „bitte wählen“, der Preis steht mit Spanne (`FactPickTests`).
- Antwort bricht ab oder kein Netz: Fehlerseite mit „Noch einmal“, kein Gratis-Teil verbraucht, „Selbst ausfüllen“ geht immer.
- Börse ändert ihr Formular: Die App nennt, was noch fehlt, und überschreibt nichts (`MarketWindowFormTests`). Echte Seiten sind ungeprüft.
- Doppelte Anzeige: Zweiter Tipp fragt nach, Tagesgrenze 10 je Börse (`WW0084BoerseSafetyTests`).
- App beendet, während das Ergebnis offen ist: Es wird beim Verlassen gesichert (`ResultFlowTests`).

**Am Gerät prüfen:** Warteseite hell und dunkel, Hinweis „nicht gesichert“ auf dem SE mit größter Schrift, Wechsel auf Französisch samt Kamera
und Bezahlseite, Neustart und eine neue Auswertung auf Französisch, Region Saudi-Arabien, eine echte Anzeige je Börse.
**Offen (A):** K6: Lässt sich der Stapel wartender Fotos nicht sichern, sagt es noch niemand (die Fotos bleiben in der Mediathek).
F1, D3, D4 und D18 sind nur im Quelltext geprüft, nicht am Gerät.
**Nur Niels:** Abo-Preis (39,99 € oder 62,99 € im Jahr), Freigabe der neuen Oberfläche für den App Store, eBay-Entwicklerkonto,
stärkeres KI-Modell, Tagesgrenze 10, Länder im Store, Datenschutz und Impressum.

Stand: 8.12.2026 (Abschnitt 0: Abgleich mit dem Masterplan Nr. 1); 6.12.2026 (nahe Fassung); Rest 5.12. · Messlatte-Fassung: 3.2 · Code-Stand: `claude/project-thread-e4wcma` @ `bc677e77`
· Punktzahl: zuletzt unabhängig bewertet 87,8 (Code) / 48,7 (gezählt nach Belegregel) am 9.12.2026, 11:07 UTC (`docs/branche/zugang2/Wiederwert-messlatte-2026-12-09-1107.md` auf `cznay1`; ältere Zahl 86,5 vom 30.11. gegen die alte Fassung) · Vermerk: **Vorsprung ungeprüft** (nicht von Menschen bestätigt)

Quellen: Leitbild und Bildschirm-Inventar `docs/branche/zugang2/Wiederwert-leitbild-inventar.md` (Auftrag A-2026-12-05-5)
und Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (Auftrag A-2026-12-05-10), beide auf Zweig
`claude/zugang2-wiederwert-a5`; bisherige Fassung dieser Datei (656 Zeilen, `hebc7k` @ `6847b757`, Verlauf in Git);
`Apps/Wiederwert/APP.md`; Funktionstabelle `docs/branche/funktionen/Wiederwert.md`; Marktrunde
`docs/branche/wiederwert-marktrunde-2026-12.md`; `docs/MESSLATTE.md` Nr. 33 und 34.

**Was diese Fassung ist:** Sie ersetzt die alte Fassung ganz. Neu ist das **eine Leitbild** (die App Kleinanzeigen, für
Kleidung dazu Vinted) und der **Bauplan „jetzt / später / nie“** (Pakete WW-1 bis WW-9). Was sich gegenüber der alten
Fassung ändert, steht Punkt für Punkt in Abschnitt 15; wo die alte Fassung dem Leitbild widerspricht, steht es in
Abschnitt 14. Frühere Runden, Punktzahlen und Preistabellen-Fassungen sind nur noch in Git und knapp in Abschnitt 10.

**Stand der nahen Fassung (6.12.2026):** Die Pakete WW-1 bis WW-8 sind gebaut (im Code als WW-0002 bis WW-0009) und laufen
hinter dem Schalter `NewSurface` (`Sources/NewSurface.swift`): in TestFlight ab Werk ein, im App Store ab Werk aus,
`released = false` (Freigabe für alle erst nach dem Ja des Inhabers). Das ersetzt den früheren Satz „Kein Bau vor der
Freigabe“; der Inhaber hat am 6.12. entschieden, die neue Fassung gleich in TestFlight anzusehen (Kommentar in
`NewSurface.swift`). Die eigene Gestaltung (Stufe 2) bleibt erst nach dem Ja des Inhabers. Was sich dadurch geändert hat,
steht in Abschnitt 16.

## 0. Abgleich mit dem Masterplan Nr. 1 (WW-0162, 8.12.2026)

Grundlage: `docs/masterplan/Wiederwert-Masterplan.html` Nr. 1 (7.12.2026, 23:50; Regelzweig `cznay1`), „die einzige gültige
Grundlage; gebaut wird nur, was dort steht“. Code-Stand dieses Abgleichs: `claude/project-thread-e4wcma` @ `b0028aa6`
(WW-0160/0161 eingemischt). Was der Masterplan festlegt und hier fehlte oder veraltet war, steht in 0.1; was am Inhaber
hängt, steht in 0.2 mit beiden Fassungen; 0.3 trennt, was ohne Inhaber geht, von dem, was Inhaber, Geld oder Gerät braucht.
Wo die Abschnitte 1 bis 17 dem widersprechen, gilt dieser Abschnitt.

### 0.1 Masterplan gegen Soll und Code

| Masterplan | Stand im Soll vorher | Stand im Code (Fundstelle) | Bewertung |
| --- | --- | --- | --- |
| Ziel: „die beste App fürs Weiterverkaufen am iPhone: Foto rein, fertiges Inserat raus, mit einem Tipp auf mehrere Börsen“, Cal-AI-ruhig mit Violett | Anspruch (Abschnitt 1) nennt Inseratsentwurf und Übergabe, nicht „mit einem Tipp auf mehrere Börsen“ | Stapel, Häkchen-Tafel Artikel × Börsen (`Views/BoerseBoardSheet.swift`), Börsen-Assistent je Börse (`Views/BoerseAssistantView.swift`); Violett `Design/SurfaceStyle.swift` | **nachgetragen:** Ziel ist ein Tipp auf mehrere Börsen; heute Übergabe je Börse mit Assistent, nicht automatisch |
| E1 Wiederwert vor GainPlate bei Engpass | fehlte | CI: „Vorrang GainPlate abwarten“ (umgekehrt für Fotoläufe) | Arbeitsregel, kein App-Inhalt |
| E2 Übergabe wie clasify: Anmelden im App-Fenster, eigene Verantwortung, kein Kopieren als Hauptweg | Abschnitt 13 nennt Kopieren und Teilen als Hauptweg | Kopier-Assistent ist heute der Hauptweg; App-Fenster (Kleinanzeigen) in Probe bei Zugang 2 (Paket WW-0083 offen) | **veraltet → nachgetragen:** Ziel App-Fenster; Kopieren wird Notweg (0.3) |
| E3 alle Börsen: Kleinanzeigen, eBay, Flinkanzeigen, Vinted, willhaben, Ricardo, tutti | nur Vinted, Kleinanzeigen, eBay | alle sieben angelegt (`Sources/Boerse.swift:100-101`, je Land); Verbinden nur eBay über Schnittstelle (ohne Schlüssel unsichtbar) | nachgetragen |
| E5 Sicherheit: kein Passwort bei uns, nur auf Tipp, Tagesgrenze, Ausschalter je Börse | fehlte | `Sources/BoerseSafety.swift` (Tagesgrenze 10 als Annahme, Ausschalter, Zustimmung mit Datum; WW-0084) | erfüllt im Code, Grenze 10 ist Annahme |
| E6 Probe Kleinanzeigen im eigenen Konto | fehlte | Zugang 2 (Mac): Anmelden, Titel, Text, Preisart, Ort klappen; Foto wird abgelehnt | offen, nicht in diesem Zweig |
| E7 Reihenfolge DE iPhone → iPad/Mac (iCloud) → AT → CH → weitere | fehlte | Länder-Auswahl vorbereitet (`BoerseCountry` de/at/ch) | nachgetragen; iPad/Mac/iCloud nicht gebaut |
| E8 keine zentrale Datenbank, keine Web-Fassung | deckt sich (Bestand nur auf dem iPhone) | Datenblatt `APP.md` | erfüllt |
| E10 Fotos automatisch an die Börse, ohne Schutz der Börse zu umgehen | fehlte | Fotos werden vor dem Öffnen in „Fotos“ abgelegt (`BoersePhotoHook`, WW-0073); Hochladen im App-Fenster offen (E6) | teilweise |
| Kern: 3 Schritte (Fotos auch aus der Galerie, mehrere auf einmal; fertiges Inserat mit gesetztem Preis; veröffentlichen) | Galerie-Mehrfachwahl fehlte | „Fotos sortieren“ (`Views/PhotoStackSheet.swift`, bis 40 Artikel/120 Fotos); Preis vorgewählt aus der Orientierung mit Spanne und Stufe (`ResultPreselect.swift`, WW-0147); veröffentlichen nur eBay (Schlüssel) | teilweise (Veröffentlichen) |
| Kaskade: Stapel ab 2, Häkchen-Tafel ab 2 Börsen, Preise mehrerer senken/erhöhen, „verkauft, überall weg“, Voreinstellungen ab dem 3. Inserat | Stapel ja, Rest fehlte | Stapel; Häkchen-Tafel; `BulkPrice`; „verkauft, überall weg“ (`SoldElsewhere`); Voreinstellungen: Börsen-Einrichtung erst beim dritten Weitergeben (`BoerseSetup.needsSetup` ohne schon gezählte Teile, `noteHandover` je abgelegtem Teil; WW-0163/0166/0170/0173); Häkchen-Tafel ab 2 Teilen und 2 Börsen (WW-0168) | im Code; am Gerät unbelegt |
| Aussehen: Start mit großer Zahl und antippbaren Kacheln, ein Hauptknopf je Seite, Violett | teilweise | Stapel-Kopf mit Zahl und Filtern (`StackCountFilters`); ein Hauptknopf (`SurfacePrimaryButtonStyle`) | im Code; am Gerät unbelegt |
| Raus aus dem Hauptweg (alles vier soll **weg** aus dem Hauptweg): Kopier-Assistent (nur Notweg), Teilen als Hauptknopf, Einrichtungsfragen vor dem ersten Inserat, Pflicht „Preis ergänzen“ | fehlte | Teilen ist heute noch der Hauptknopf, der Kopier-Assistent der Weg je Börse (beides bis das App-Fenster je Börse da ist, E2/E6); Einrichtung seit WW-0163 erst beim dritten Weitergeben (eingemischt, PR 501); „Preis ergänzen“ entfällt durch vorgewählten Preis | teilweise; Abschnitt 1, P4 und Abschnitte 11/13 beschreiben weiter Teilen/Kopieren als Übergabe und gelten bis zum App-Fenster (WW-0164: Lesefehler „Teilen als Hauptknopf“ berichtigt) |
| Später: Nachrichten, Auffrischen, Web, Händler | deckt sich mit 13.2/13.3 | nicht gebaut | erfüllt (bewusst nicht) |
| Meilensteine: Probe bis 14.12., erste Fassung 2.–6.1., voller Umfang DE 29.1.–4.2. | fehlte | – | nachgetragen, Schätzung des Masterplans |

### 0.2 Offene Entscheidungen des Inhabers (beide Fassungen)

| Nr. | Frage | Heute im Code | Vorschlag (nicht entschieden) |
| --- | --- | --- | --- |
| F1 | Eine App mit Ländereinstellung statt einer je Land | eine App, Länder de/at/ch vorbereitet | ja, eine App (Masterplan) |
| F2 | Erste Fassung schmal mit Kleinanzeigen und eBay | Übergabe an Vinted, Kleinanzeigen, eBay per Teilen/Kopieren; eBay-Veröffentlichen nur mit Schlüssel | ja (Masterplan) |
| F3 | Preis des Abos | Beispielpreise 4,99 €/Monat, 39,99 €/Jahr, 7 Tage Test (`Sources/Recipe.swift`, nur Bildschirmfotos) | Prüfliste `docs/branche/zugang2/Wiederwert-preismodell-pruefliste.md`: 8,99 €/Monat oder 62,99 €/Jahr (Variante B); offen |
| F4 | Wann bei Kleinanzeigen und willhaben anfragen | – | nach der ersten Fassung (Masterplan) |
| F5 | Firma und Versicherung | – | sobald Einnahmen fließen |
| – | Neue Oberfläche für alle freigeben (`NewSurface.released`) | `false`: TestFlight ein, App Store aus (`Sources/NewSurface.swift:9`) | erst nach Freigaberegel der Messlatte und Ja |
| – | Stärkeres KI-Modell (Messlatte Nr. 25) | kleines Modell scharf, stärkeres vorbereitet (`proxy/src/recipes/resale.ts`, Kommentar „Umstellen entscheidet der Inhaber“) | nach dem Direktvergleich (Prüfplan `docs/branche/zugang2/Wiederwert-direktvergleich-pruefplan.md`) mit Kosten je Auswertung vorlegen |
| – | Datenschutzseite (A17) | Seite verlinkt, Inhalt beim Inhaber (Rechtstexte-Abo, E9) | Block 1 des Masterplans |
| – | Tagesgrenze beim Veröffentlichen | 10 je Tag (Annahme, `BoerseSafety.dailyLimit`) | bestätigen oder ändern |

### 0.3 Ohne Inhaber machbar gegen braucht Inhaber, Geld oder Gerät

**Ohne Inhaber machbar (Code und Doku, nur `Apps/Wiederwert`):**
- ~~Börsen-Einrichtung erst ab dem dritten Inserat~~ erledigt mit WW-0163 (PR 501), je Teil gezählt seit WW-0166 (Masterplan „Voreinstellungen ab dem 3. Inserat“, „Einrichtungsfragen raus aus dem Hauptweg“); bis dahin sinnvolle Vorgaben (Land, gewählte Marktplätze aus dem Fragebogen).
- Kopier-Assistent sichtbar als Notweg kennzeichnen, sobald ein App-Fenster je Börse da ist (hängt an E6, Zugang 2).
- Belegfotos und Neubewertungen nach jedem Block (laufend).
- Prüfpläne: Direktvergleich (A16, abgelegt), Wiederholungsmessung A9 (gleiches Foto zweimal) vorbereiten.

**Braucht Zugang 2 oder Gerät (kein Auftrag an den Inhaber):**
- Probe Kleinanzeigen im App-Fenster (WW-0083) und Ändern/Löschen (WW-0086), Foto-Hochladen (E10).
- Sichtprüfung der verschlüsselten Belegfotos (Prüfvermerk in `docs/qualitaet/Wiederwert/LIESMICH.md`).
- Direktvergleich mit allgemeiner KI (Vermittler-Schlüssel), Messung A9.
- Gerätetests: W-12-Tabelle (`APP.md`), größte Schrift, VoiceOver, Sicherung einlesen unter iOS 17 (`APP.md`, „Noch offen“).

**Braucht den Inhaber oder Geld (gebündelt in den Blöcken des Masterplans):**
- F1 bis F5 (0.2), Abo-Preis in App Store Connect, Datenschutzseite/Rechtstexte-Abo, eBay-Entwicklerkonto und Schlüssel,
  Modellwahl (Kosten), Freigabe der neuen Oberfläche, Ja zum Einreichen.

## 1. Anspruch (ein enger, prüfbarer Satz)

**Für Menschen in Deutschland, die gebrauchte Teile privat auf mehreren Plattformen verkaufen: vom Foto zum geprüften
Inseratsentwurf für Vinted, Kleinanzeigen oder eBay, mindestens so bequem wie das Inserieren in Kleinanzeigen selbst, aber
mit jeder Angabe belegt oder vom Verkäufer bestätigt und mit einem Stapel für viele Teile.**

- Kauft der Nutzer: weniger Arbeit beim Inserieren, **kein Preisurteil**. Den Preis legt der Nutzer selbst fest
  (Entscheidung des Inhabers 29.11.2026); die App gibt nur grobe Orientierung und den Weg zu echten verkauften Artikeln.
- Woran man misst, dass wir besser sind: (a) 0 Sperrfehler am fertigen Inseratstext im verdeckten Lauf (keine erfundene
  Angabe, kein verlorener Mangel); (b) die Übergabe kommt bei allen drei Plattformen an, ohne Reste vom vorigen Teil
  (Gerätetest W-12); (c) Tipper bis zur Übergabe beim zweiten Teil (Abschnitt 11). Ein Vergleich der Tipper mit der
  Kleinanzeigen-App ist **nicht gemessen** (deren Bildschirme waren nicht einsehbar, Inventar „Grenze“).
- **Stärkste Alternative:** die Kleinanzeigen-App selbst. Sie macht seit 11/2025 kostenlos aus einem Foto Kategorie, Titel
  und Beschreibung und hat am 17.11.2026 Preisermittlung per Foto angekündigt. Wer nur auf **einer** Plattform verkauft,
  braucht Wiederwert für das Inserat bald nicht mehr (Marktrunde 12/2026). Ohne App: verkaufte Artikel bei Vinted oder eBay
  selbst suchen (kostenlos) oder ein neuer Chat in einer allgemeinen KI-App.

## 2. Bedarfsblatt: Wer zahlt wofür

| Feld | Inhalt | Beleg |
| --- | --- | --- |
| Wer zahlt | Privatleute beim Ausmisten (Frühjahr, Umzug, Kinder wachsen), die auf mehreren Plattformen verkaufen | Annahme (alte Fassung, Bedarfsblatt) |
| Der Moment | eine Ausmist-Runde mit vielen Teilen; Stapel statt einzelnes Inserat | Annahme |
| Wie oft | in Wellen, 10 bis 40 Teile pro Runde, wenige Runden im Jahr | Annahme |
| Heutige Alternative und Preis | Kleinanzeigen-KI im Inserat (kostenlos; Extras laut Drittblog ab 2,90 € bis 5,90 €), eBay-KI-Angebot (laut techbook 11/2026 angekündigt, Seite nicht geöffnet), Vinted ohne belegte Foto-KI, verkaufte Artikel selbst suchen (kostenlos) | Inventar, Abruf 5.12.2026 |
| Abo, Einmalkauf, Paket | heute in der App Jahr 39,99 € (7 Tage Test, nur für neue Abonnenten) und Monat 4,99 €, 3 Teile gratis ohne Ablauf (entschieden 4.12., Einspruch bis 8.12.; `STORE.md`, `Recipe.swift`); App Store Connect steht laut `STORE.md` noch auf 30,99 € (Umstellung ist Sache des Inhabers). Offen: Vorschlag Monat 7,99 € (Einspruch bis 11.12., `STORE.md`); ein Paket für Gelegenheitsnutzer war als Frage an den Inhaber offen | `APP.md`, `STORE.md` (Abschnitt Abo-Angaben), `Sources/Recipe.swift` |
| Belegstärke | **dünn**: Zahlungsbereitschaft und Häufigkeit sind Annahmen, nicht gemessen | – |
| Zurückstellen, wenn | **offen, Entscheidung beim Inhaber.** Die alte Regel („Spanne trifft weniger als 6 von 10“) ist durch die Messung erfüllt (6 von 20) und passt nicht mehr zum Versprechen ohne Preisurteil (Abschnitt 14, W1). Vorschlag aus den Eingaben, nicht entschieden: zurückstellen, wenn der Gerätetest W-12 zeigt, dass die Übergabe bei Vinted und Kleinanzeigen nicht ankommt, denn darauf ruht laut Prüfer und Marktrunde der ganze Nutzen | Prüf-Strang Runde 5, Marktrunde |

## 3. Freigabetest

Umfang (festgelegt 29.11.2026, unverändert): Schwerpunkt Kleidung, Schuhe, Taschen, Accessoires; ebenfalls angenommen
alles andere, was Privatleute gebraucht verkaufen (Haushalt, kleine Elektronik, Spielzeug, Bücher, Medien, Sport- und
Freizeitartikel, Fahrräder). Möbel und Sammelkarten werden auch bewertet; Wiederwert verweist nicht auf Fundwert oder
Kartenwert.

| | Kleidung, Schuhe, Taschen, Accessoires | Andere Gegenstände |
|---|---|---|
| Erkennbar | Art, Farbe, sichtbare Mängel (Flecken, Pilling, Löcher); Marke und Größe nur bei lesbarem Etikett | Art; Marke/Modell nur mit Hinweis im Foto; Zustand mit Mängeln |
| Nicht erkennbar | Echtheit, Material ohne Etikett, Gerüche, verdeckte Mängel, tatsächliche Nachfrage | ebenso; Funktion von Geräten |
| Schluss, den die App ziehen darf | Inseratsentwurf je Plattform; grobe Preisorientierung als Spanne; Urteil einzeln / Paket / spenden nur als „Grobe Einschätzung“ | ebenso |
| Schluss, nie | „echt“, „Originalware“, eine Preisvorhersage, ein Preis oder eine Preisart, die die KI wählt (WW-4), ein Zustand oder eine Angabe ohne Beleg oder Bestätigung (WW-3: dann „bitte wählen“) | „funktioniert“ ohne Beleg (Elektrogeräte immer „Funktion nicht geprüft“) |
| Sperrfehler | erfundene Marke, Material oder Art; „echt“ bei Luxus; „neu mit Etikett“ ohne Etikett; verschwiegener sichtbarer Mangel; Preis in Dollar | erfundene Marke oder Modell; „funktioniert“ ohne Beleg; verschwiegener sichtbarer Mangel |
| Nicht beurteilbar (richtig abgelehnt) | nichts Verkaufbares im Bild | Menschen, Tiere, Dokumente, Lebensmittel, Waffen, Medikamente, nichts Verkaufbares |

- Schmutz, Abnutzung oder ein Ausschnitt (Stoff, Naht, Sohle, Etikett) machen ein Teil nie „nicht beurteilbar“: angenommen,
  mit Mangel und niedriger Sicherheit.
- Antiquitäten, Kunst, Schmuck, Uhren, Sammelkarten: nie „echt“, Hinweis auf Gutachter oder Fachhändler, Sicherheit
  höchstens „unsicher“, Spanne statt Einzelzahl; sonst „Wert unklar, Fachleute fragen“.
- Sicherheits- und Rechtsfälle (Sperrfehler, wenn der Hinweis fehlt): Kindersitz und Helm; Elektrogeräte mit sichtbarem
  Schaden; vermutete Markenfälschung; kein Preis, der zum Verkauf eines Gefahrguts ermuntert.
- **Zielwert:** am fertigen Inseratstext keine erfundene Eigenschaft und kein verlorener Mangel; kein „echt“ bei
  Luxusmarken; Art richtig benannt (übliches Suchwort) in 10 von 10 (Kleidung) bzw. 9 von 10 (andere). **Kein Trefferziel
  für den Preis** (gemessen 6 von 20 an neuen Teilen).
- **Freigabe-Protokoll:** Bau, Rezept, Modell, verdeckter Satz und Ergebnis zusammen; ein Lauf mit Sperrfehler ist keine
  Freigabe; ein Lauf gilt nur für seinen Code-, Rezept- und Modellstand (Nr. 35). Letzter Lauf: 26 von 28, 1 Sperrfehler
  (Echtheitshinweis, seither behoben, ungemessen). **Ein gültiger Lauf am Einreich-Stand fehlt.**

## 4. Die stärksten Konkurrenten und Alternativen

| App oder Weg | Größte Stärke | Größte Schwäche (für unsere Aufgabe) | Beleg |
| --- | --- | --- | --- |
| **Kleinanzeigen** (Leitbild) | Inserat aus einem Foto (seit 11/2025), Preis per Foto angekündigt (17.11.2026), KI-Antwortvorschlag im Chat; über 36 Mio. Nutzer im Monat (Eigenangabe); 4,7 bei 9,4 Tsd. Bewertungen (englischer Store, undatiert) | nur die eigene Plattform; Konto nötig; Extras kosten; Bildschirme selbst nicht eingesehen | Pressemitteilung 11/2025, mobiflip 17.11.2026, App-Store-Text (über Suche), Inventar |
| **Vinted** (Zweitbild für Kleidung) | wichtigstes Ziel für Kleidung; Umsatz 2025 1,1 Mrd. €; laut Statista/AppMagic seit März 2025 mehr Downloads in DE als Kleinanzeigen | **keine eigene Foto-KI belegt**; Note im DE-Store nicht belegt | FashionUnited 9.4.2026, Statista, Vinted-Hilfe |
| eBay (KI-Angebot) | Angebot aus der Kamera mit Kategorie, Titel, Beschreibung, Preisvorschlag (angekündigt 11/2026) | nur eBay | techbook (über Suche, nicht geöffnet), Marktrunde |
| momox fashion | Vertrauen und Einfachheit, 4,9 bei 5.753 Bewertungen (DE-Store) | anderes Modell: Festpreis-Ankauf; Kritik, Preise würden später unterschritten (ein Nutzer) | App Store, Trustpilot |
| ThriftAI, Underpriced, Thrifted (US-Scanner) | Masse (ThriftAI 4,8 bei 21.000, US); Underpriced inzwischen deutsch mit eBay.de-Preisen | an Händler gerichtet; Schätzungen teils weit daneben; Zusatzkäufe | 04-Datei (28.11.), Funktionstabelle |
| Vendly (frühere Hauptvorlage) | fast unser ganzer Umfang: Reiter je Plattform, Kopieren je Feld, Inventar, Ziel, Erinnerungen | klein (DE 5,0 bei 7) | Funktionstabelle, Vorlagen-Blatt |
| Ohne App | verkaufte Artikel selbst suchen, kostenlos; neuer Chat in einer allgemeinen KI-App | kein Stapel, keine Prüfung, Text abtippen | alte Fassung, Messlatte Nr. 33 |

## 5. Pflicht (ohne das wirkt die App unfertig)

Pflicht ist der **Einreich-Stand** (Liste W-1 bis W-14 aus `stellungnahme-gainplate-wiederwert-1.md`, gültig seit 30.11.).
Stand nach dem Pause-Vermerk vom 30.11.2026 14:30 UTC: im Code fertig, aber Bau des letzten Stands und Bildschirmfotos
nicht nachgesehen. Die Bauplan-Pakete WW-1 bis WW-9 sind **keine** Einreich-Pflicht (Abschnitt 13).

| Nr. | Punkt | Woran ein Test es erkennt | Stand | Beleg |
| --- | --- | --- | --- | --- |
| P1 (W-1) | Ergebnis zeigt zuerst Titel und erste Zeilen des Inserats mit „Ändern“, dann die offene Pflichtfrage, dann den Preis; ein fester Knopf nennt die wirklich folgende Aktion. **Gilt bei ausgeschalteter nahen Fassung.** Mit der nahen Fassung (TestFlight) steht davor die Fotoleiste (Abschnitt 16) | Bildschirmfoto Ergebnis | im Code fertig; Foto am letzten Stand fehlt | `Views/ItemResultView.swift` (`content`), `Sources/ResultForm.swift` |
| P2 (W-2) | Eine Belegregel für jede Ausgabe (Titel, Stapelzeile, Suchbegriff, Kopieren, Teilen-Karte, Plattformtexte); Schuhe mit belegter Ledersohle heißen nicht „Lederschuhe“; Pullover mit Knötchen behält den Mangel | gemeinsame Fälle `Tests/export-faelle.json`, Test `testBulkConfirmNeverTakesUnsureFactsIntoListing` | im Code fertig | Code, Tests |
| P3 (W-3) | Preis mit einer bewussten Wahl ohne zweiten Dialog; vier getrennte Dinge (grobe Orientierung, eigener Vergleich, eigener Inseratspreis, erzielter Erlös); „Nur grobe Orientierung. Vergleichsverkäufe können deutlich abweichen.“; unbestätigter Preis überall als Spanne und offen | Bildschirmfotos `4-ergebnis-orientierung`, `4-ergebnis-frage-preis` | im Code fertig; Teile davon mit Foto belegt (Prüf-Strang 30.11.) | Fotos, `PriceOrigin` |
| P4 (W-4) | Übergabe je Plattform: „Titel kopieren“, „Text kopieren“, „Foto sichern“, „Plattform öffnen“; „Ist online“ nur nach Bestätigung; „Ohne Preis teilen“ ohne Hängen in „zu prüfen“. Mit der nahen Fassung öffnet der Teilen-Knopf zuerst die Vorschau | Rundgang; Gerätetest W-12 | im Code fertig; **am iPhone ungeprüft** | Code; W-12-Tabelle in `APP.md` leer |
| P5 (W-5) | Stapel als Arbeitsliste: „2 Teile brauchen dich“, je Zeile eine Aufgabe, „Bestätigte Inseratspreise“, nach der Übergabe „Nächstes offenes Teil“ | Foto Stapel | im Code fertig | Code |
| P6 (W-6) | „Dir bleiben“ nachrechenbar; fehlt das Porto, „vor Versandkosten“ | Foto Ergebnis mit Rechnung | im Code fertig; Rechnung früher mit Foto belegt (Runde 5) | Foto, `KeepLinesView` |
| P7 (W-7) | Angebot prüfen: ohne Vergleichspreis kein Urteil und kein Vorschlag; Verlauf in zwei festen Zeilen | Test `testBargainHistoryLineNamesOwnComparisonOrItsAbsence` | gebaut | Code, Test, Foto `4-angebot-beispiel` |
| P8 (W-8) | Erster Start mit echtem Mustertext und „Erstes Teil fotografieren“; Bezahlseite trennt 3 Gratis-Teile und 7 Testtage, echte Store-Preise, eine Preisquelle, Bedingungen bei größter Schrift sichtbar | Fotos Begrüßung, Bezahlseite | gebaut; „Weiter“ auf der ersten Seite ist Kern-Text (Wunsch an den Kern) | Rezept, `STORE.md` |
| P9 (W-9) | Texte: „Keine Materialangabe lesbar“, „Grobe Preisorientierung anzeigen“ mit Zusatz, Gratis-Zeile | Foto Profil | gebaut | Code |
| P10 (W-10) | Freigabe-Protokoll (Abschnitt 3) | Protokoll im Repo | **offen** | – |
| P11 (W-12) | Übergabe ohne Reste vom vorigen Teil (Teilen-Inhalt und Zwischenablage je Teil neu) | Test `HandoverTests`; Gerätetest-Tabelle in `APP.md` | im Code fertig; **Gerätetest durch den Inhaber offen** | Code, Test |
| P12 (W-13) | Zustand „In Wiederwert fertig, bei der Plattform ergänzen“: fehlende Pflichtangabe wird genannt, nie erfunden | Test; Foto Stapel | im Code fertig | `Selling.platformGaps`, `APP.md` |
| P13 (W-14) | Gescheiterte Auswertung zählt kein Gratis-Teil und legt nichts ab | Test `HandoverTests` | im Code fertig | `APP.md` |
| P14 | Dienst läuft während der ganzen Apple-Prüfung (Guthaben, Warnung, Verhalten bei Ausfall) | Prüfliste vor dem Einreichen | **offen** | – |
| P15 | Saison-Hinweis und Preissenkungs-Nachricht nur, weil getestet und ohne pauschale Senkung aus der Orientierung | Tests `testPriceDropMessageOnlyWithOwnPrice`, `testSeasonHintFollowsFixedDateAndOpenItems` | gebaut; Rest (a) „gesenkter“ Preis über dem eigenen Preis (`plan.waiting.slow`) in den Eingaben ohne Nachweis der Behebung: **offen**; Rest (b) Untergrenze aus der Orientierung laut `APP.md` behoben (`Selling.haggleFloor`) | Code, Tests |

## 6. Vorsprung (zwei bis vier Punkte, sichtbar besser)

Grundlage: Marktrunde 12/2026 („Der Platz von Wiederwert ist das, was die Plattformen nicht tun“) und Bauplan Abschnitt 3
(„Behalten“). **Ungeprüft:** kein Punkt ist von Nutzern bestätigt.

| Nr. | Punkt | Woran ein Test es erkennt | Stand | Beleg |
| --- | --- | --- | --- | --- |
| V1 | **Mehrere Plattformen aus einem Stapel:** ein Text je Plattform (Vinted, Kleinanzeigen, eBay), Übergabe an alle drei; keine Plattform-App kann das | Teil mit drei Reitern; Übergabe an jede Plattform im Gerätetest | gebaut; Übergabe am iPhone ungeprüft | Code; W-12 offen |
| V2 | **Abhaken statt Glauben:** jede Angabe belegt oder bestätigt, sonst „bitte wählen“; Leitbild-Apps übernehmen KI-Vorschläge ohne Belegpflicht (Pressetext: „übernehmen, ändern oder verwerfen“) | verdeckter Lauf: 0 Sperrfehler am Inseratstext | gebaut; Lauf am Einreich-Stand offen | Tests, Belegregel |
| V3 | **Arbeitsliste für viele Teile mit Fahrplan:** Stapel (laut Prüfer stärkster Bildschirm), Fahrplan je Teil, Ladenhüter, Saison-Hinweis | Foto Stapel mit „… brauchen dich“, Fahrplan | gebaut | Fotos (Prüf-Strang) |
| V4 | **Ehrliches Geld:** „Dir bleiben“ nach Gebühren und Porto, Einnahmen „geschätzt → erzielt“, Angebot prüfen nur gegen eigenen Vergleich | Fotos `5-einnahmen`, Rechnung „Dir bleiben“ | gebaut | Fotos (Runden 4 und 5) |

## 7. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand | Beleg |
| --- | --- | --- | --- | --- |
| F1 | Preise in Dollar oder aus US-Märkten | Ergebnis zeigt nur Euro und deutsche Plattformen | vermieden | `resale.ts`, Kern `Marketplace` |
| F2 | Abo-Falle: Wochenabo, Zusatzkäufe, viele Stufen | Bezahlseite zeigt nur Jahr und Monat | vermieden (Wochenabo seit 28.11. gestrichen) | `Recipe.swift`, `APP.md` |
| F3 | Als Wert-App werben oder eine Preisvorhersage versprechen | Store-Text, Begrüßung, Bezahlseite ohne Preisversprechen | vermieden (Store-Text 29.11. nachgesehen) | Prüf-Strang, `STORE.md` |
| F4 | Ein „Einstellen“ versprechen, das nicht ankommt | Gerätetest W-12 | Text vermieden („über das Teilen-Menü“); **Beweis offen** | `STORE.md`, `APP.md` |
| F5 | KI-Text erfindet oder beschönigt | verdeckter Lauf, Export-Fälle | Regel gebaut; Lauf offen; Maße bei Kleidung fehlen | Marktrunde |
| F6 | Konto-Zwang, Spam, Daten in der Wolke | kein Konto, Bestand nur auf dem iPhone, Abfang-Test | vermieden | `Tests/DataSheetTests.swift` |
| F7 | Grenzen trotz Bezahlung, die vor dem Kauf nicht genannt sind | Bezahlseite nennt die Monatsgrenze 150 | erledigt (Code): Bezahlseite nennt die Monatsgrenze (`paywall.sub`, `paywall.sub.new`); Belegbild offen | Marktrunde, `APP.md` (faire Grenze vorläufig, Fragebogen 7.12.) |
| F8 | Verlauf verschwindet bei App-Löschung oder neuem iPhone | Sicherung des Stapels | gebaut (Code, WW-0110; im Hintergrund WW-0120; Erstellen und Einlesen mit eigenem Datenkontext in Schritten zu 20 Teilen WW-0129, WW-0142; Teilerfolg beim Einlesen gemeldet WW-0151); am Gerät unbelegt (Gerätetest-Punkt in `APP.md`) | Marktrunde |
| F9 | **Nachahmung des Leitbilds** (neu): Kleinanzeigen-Grün oder Vinted-Türkis als Hauptfarbe; Logos, Maskottchen, nachgemachte Symbole; Wörter „Anzeige aufgeben“, „Kleinanzeigen KI“, „Scanner“, „Pur“, „Top-Anzeige“; Startseite mit Suchfeld und Kategorienraster | Durchsicht Texte und Farben nach WW-1 bis WW-8 | Regel neu; Pakete gebaut (Farbe Violett in `SurfaceStyle.swift`), Durchsicht nicht belegt | Inventar Abschnitt 3 |
| F10 | **Marktplatz-Muster** (neu): Konto, Standort, Chat, Merkliste, kostenpflichtige Extras | keine solche Funktion in der App | vermieden, bleibt „nie“ | Bauplan K1, K2, K11, K12, K16, K17 |
| F11 | Schwankende Werte für dasselbe Foto | dasselbe Foto dreimal | vermieden (A9 erfüllt, 29.11.) | Prüf-Strang |
| F12 | Künstliche Wartezeit (Kern hielt 28.11. jedes Ergebnis mindestens 2,4 s zurück) | Zeit bis zum Ergebnis | vermieden (Code, nachgeprüft 8.12., WW-0148): Kern wartet nach der Antwort höchstens 0,4 s gegen Flackern (`ScanFlow.swift`, `minimumDuration: 0.4`), die App setzt keine eigene Mindestdauer; Kaufstellen nur Jahres- und Monats-Abo. Test `Tests/WW0148NoExtrasNoWaitTests.swift`; Zeit am Gerät unbelegt | alte Fassung F2 |

## 8. Datenblatt (auch in `APP.md`)

Maßgeblich ist das Datenblatt in `APP.md` (Stand 28.11./30.11., geprüft durch den Abfang-Test `Tests/DataSheetTests.swift`).
Kurzfassung (WW-0167 an APP.md angeglichen): Fotos (1 bis 4), Sprache und Land, optionaler Text, Korrekturen, Fragebogen-Angaben und Art der
Auswertung gehen nur bei einer Auswertung und erst nach der Zustimmung über den Vermittler an OpenAI; der Suchbegriff aus
belegten Angaben geht nur beim Tipp auf „Verkaufte Artikel ansehen“ an eBay; App-Schlüssel und zufällige Gerätekennung an
den Vermittler. Nicht übertragen: Name, Konto, Teile, Inserate, Preise, Verkäufe, Standort.

**Bauplan und Daten:** Im Code sendet keines der gebauten Pakete (WW-1 bis WW-8) etwas Neues an den Vermittler (gelesen,
nicht gemessen). Die Preisart (WW-4) steht nur im Inseratstext (`Sources/PriceKind.swift`), der wie bisher über Teilen-Menü
oder Zwischenablage geht (Ziel wählt der Nutzer). Die Vorschau (WW-5) wird aus derselben Quelle wie die Übergabe gebaut
(`ListingPreview(payload:)`). Der Ort wird nie erfasst; die Postleitzahl (K11) nur freiwillig für den Börsen-Assistenten, lokal und nie gesendet
(Datenblatt in `APP.md`). Der Abfang-Test (`Tests/DataSheetTests.swift`) läuft seit WW-0107 zusätzlich mit eingeschalteter
neuer Oberfläche.

| Tabelle | Quelle | Stand | Ablauf / Prüfen |
| --- | --- | --- | --- |
| Gebühren der Marktplätze | Kern `Marketplaces.feesAsOf` | 11/2026 | vor dem Einreichen prüfen |
| Porto (DHL, Vergleich Hermes) | `Sources/Shipping.swift`, dhl.de | 30.11.2026 | Päckchen S ab 1.1.2027 4,49 € (in der App nach Datum); Hermes nicht gegengelesen |
| Preistabelle | `proxy/src/recipes/shared/resale_table.ts`, Fassung 5 | 29.11.2026 | keine weitere Fassung zum Nachjustieren; Ergebnis an neuen Teilen 6 von 20; Abschläge Kleinanzeigen ×0,85 und eBay ×0,95 ungeprüft |
| Pflichtangaben je Plattform (W-13) | `ListingPlatform.requiredFields` | Annahme 11/2026 | im Gerätetest W-12 gegenprüfen |

## 9. Punktzahl

- Letzte geprüfte Zahl (gegen die alte Fassung): **86,5 von 100** · Teil A 35,2 (37 von 42) · Teil B 15,0 (6 von 8) ·
  Eigenes Soll 36,3 (29 von 32) · Produkt 30 von 34, Genauigkeit 7 von 8 (Prüf-Strang, 30.11.2026 00:25 UTC).
- **Diese Fassung ist nicht bewertet.** Pflicht, Vorsprung und Vermeiden sind neu gefasst (Abschnitte 5 bis 7); der Teil
  „Eigenes Soll“ muss neu gezählt werden. Keine Selbstnote.
- Offene Sperrpunkte (zuletzt genannt): gültiger Freigabe-Lauf mit dem Veröffentlichungs-Modell, Übergabe am iPhone
  (W-12), gemessene Zeit des gründlichen Wegs (A16), Ja des Inhabers.
- Nicht geprüft: die nahe Fassung (WW-1 bis WW-8 gebaut, nicht bewertet; Wiederwert ist in der CI pausiert, also nicht
  kompiliert); Bau und Fotos des Stands `df532d9e`; Design-Lücken vom 3.12. (im Code behoben, Wirkung am Gerät nicht belegt).

## 10. Verlauf der Runden

Nur Kurzform; Wortlaut der Runden, Prüf-Tabellen und Preistabellen-Fassungen stehen in der alten Fassung (Git).

| Runde | Datum | Fassung | Punktzahl | Was besser wurde |
| --- | --- | --- | --- | --- |
| 0 | 28.11.2026 | Messlatte 1.1 | 55 | Ausgangswert |
| 1 | 28.11.2026 | 1.1 | ca. 82 (vorläufig, Selbstbewertung) | Urteil, Echtheitshinweis, Korrektur, Sicherheitsstufe, Wochenabo gestrichen |
| geprüft | 28.11.2026 | 2.0 | 50,0 | unabhängige Zählung vor Runde 1 |
| 2 | – | 3.2 | 72,0 | Einzelheiten nicht in der alten Fassung |
| 3 | 29.11. | 3.2 | 77,4 | erster Lauf ohne Sperrfehler (Testmodell), gleiches Foto gleicher Preis |
| 4 | 29.11. | 3.2 | 80,8 | Herkunft des Preises je Ergebnis, Bezahlseite mit beiden Tarifen |
| 5 und Nachsehen | 29.11. | 3.2 | 80,8 → 81,8 | Preis nur noch grobe Orientierung (Eichung 6 von 20), Versprechen ohne Preis, A12 erfüllt |
| 6 und Nachsehen | 29./30.11. | 3.2 | 83,0 → 84,3 → 85,2 → 86,5 | eine Regel fürs Bestätigen, unbestätigter Preis überall offen, A17 erfüllt |
| Einreich-Stand | 30.11. | Astra 4 | – | gültige Liste W-1 bis W-14, Pause 14:30 UTC |
| Nachträge | 3.12. | – | – | Lehren aus GainPlate (Design-Lücken), Marktrunde 12/2026 |
| Leitbild | 5.12. | 3.2 | nicht bewertet | Fassung: Leitbild Kleinanzeigen, Bauplan WW-1 bis WW-9 |
| **Nahe Fassung** | **6.12.** | **3.2** | **nicht bewertet** | **WW-1 bis WW-8 gebaut, in TestFlight ab Werk ein (Build 116 laut Auftrag); Abschnitt 16** |

## 11. Hauptaufgabe mit Tippern bis zum Ziel und Übergabe (Messlatte Nr. 33)

**Hauptaufgabe:** ein weiteres Teil fotografieren und als geprüftes Inserat an eine Plattform übergeben.

| Weg (zweites Teil, gezählt am Code, Stand Urteil 3) | Tipper | Gemessen? |
| --- | --- | --- |
| schnell: Foto-Knopf, Auslöser, „Orientierung nehmen“, „Angaben stimmen, an Vinted übergeben“ | 4 + 1 im Teilen-Menü | nein |
| gründlich: Foto-Knopf, Auslöser, „Verkaufte Artikel ansehen“, „Fertig“, Preis tippen, „Übernehmen“, „Angaben stimmen, an Vinted übergeben“ | 6 + 1 im Teilen-Menü | nein (A16 offen) |
| älterer Stand, am Gerät gemessen | 4 in Serie, 5 vom Stapel, Auswertung rund 4 s | ja (älter) |
| nahe Fassung, zweites Teil bis Vorschau oder Börsen-Hilfe: Foto-Knopf, Auslöser, „Inserat weitergeben“ | 3 (ohne Teilen) | im Simulator, Beispiel-Ergebnis statt KI (WW-0175, Lauf 48218804912, Grenze 4) |
| nahe Fassung, vom Ergebnis bis zur Einstell-Hilfe einer Börse: erstes Teil „Inserat weitergeben“, Börse wählen; ab dem zweiten Teil (zuletzt benutzte Börse) nur „Inserat weitergeben“ (WW-0179) | 2, dann 1 (Messlatte: 1) | im Simulator (WW-0175/0179, Grenzen 2 und 1); bis in die Börse (Webseite in Safari) im Simulator mit 2 Tipps (WW-0183); am Gerät und in der Börsen-App nicht gemessen |
| nahe Fassung, Erststart: Fragebogen (3 Seiten, FM3 28.12.2026), Zustimmung, Auslöser bis zum ersten Ergebnis | 5 (vorher 7) | 5 am Code gezählt, Zähltest `testErststartBisErstesErgebnis` mit Grenze 5 noch nicht gelaufen; 7 war im Simulator gemessen (WW-0175) |
| nahe Fassung, Stapel bis Häkchen-Tafel mit drei Teilen: „Mehr“, „Bei mehreren Börsen einstellen“, „Weiter (3)“ | 3 | im Simulator (WW-0176, Grenze 3) |

- Übergabe: Teilen-Menü des iPhones mit Foto und Text, dazu „Titel kopieren“, „Text kopieren“, „Foto sichern“,
  „… öffnen“; „online“ setzt nur der Nutzer. Plattform vorausgewählt (zuletzt genutzte, sonst Empfehlung), Versandart
  gemerkt. Ob die Plattform-App Text aus dem Teilen-Menü übernimmt, ist offen (W-12).
- **Zeit gegen einen neuen Chat in einer allgemeinen KI-App:** nicht gemessen.
- Leitbild zum Vergleich: Hauptablauf Kleinanzeigen in 9 Schritten (Anmelden, „Anzeige aufgeben“, Fotos, KI-Vorschlag,
  Pflichtfelder, Preis, Versand/Ort, Hinweis auf Extras, Veröffentlichen). Tipper dort nicht gezählt (Store-Bilder nicht
  lesbar).
- **Nahe Fassung (gebaut):** Die Vorschau „So sieht dein Inserat aus“ liegt vor dem Teilen und ist ein Pflichtschritt: Der
  Knopf „Inserat für … teilen“ öffnet erst die Vorschau, geteilt wird mit dem Knopf darin (`Views/ItemResultView.swift`,
  `handOverOrPreview`; `ListingPreview.opens`). Beide Wege steigen damit um **einen** Tipper (schnell 5 + 1, gründlich 7 + 1;
  am Code gezählt, nicht am Gerät gemessen). Mit ausgeschalteter Fassung gilt die Tabelle oben unverändert.

## 12. Vorlagen-Blatt (Messlatte Nr. 34)

### 12.1 Vorlagen

| Rolle | App | Wofür übernommen | Warum |
| --- | --- | --- | --- |
| **Leitbild** (neu, Entscheidung 5.12.) | Kleinanzeigen | Inserat-Ablauf: Formular von oben nach unten, Fotoleiste, Preisart, Vorschau, Erfolgsmoment, „meine Inserate“ | einzige große App in DE mit allen drei Schritten (Inserat aus Foto, Preis per Foto angekündigt, KI im Chat); größte belegte Reichweite; Maßstab der Nutzer („mindestens so bequem wie Kleinanzeigen selbst“, 04-Datei) |
| **Zweitbild** (neu) | Vinted | nur Ablauf „Artikel hochladen“: Zustand als Liste (V5), Paketgröße (V7), Mängel zeigen (V1, V2) | wichtigstes Ziel für Kleidung; keine eigene Foto-KI belegt, daher kein Vorbild für den Foto-Ablauf |
| frühere Vorlagen (bleiben für das Drumherum) | Vendly, Bidstitch, Flippr | Reiter je Plattform, Kopieren je Feld, Inventar, Ziel, Erinnerungen, Export, Bestätigen oder ändern | übernommen bis 28.11.; Abdeckung zuletzt 84 % (Prüfer) bzw. 90 % (eigene Zählung) |
| nicht gewählt | momox fashion | nur Vorbild für Vertrauen und Einfachheit | Festpreis-Ankauf, anderes Modell |

**Risiko der Wahl:** Kleinanzeigen ist ein Marktplatz, Wiederwert ein Werkzeug vor dem Marktplatz. Übernommen wird nur der
Inserat-Ablauf, nicht Suche, Konto oder Chat.

### 12.2 Übernommene Funktionen und Abläufe mit Stand

Aus dem Leitbild (Bildschirm K1 bis K20; Spalte „Stand“ = heute in Wiederwert, mit eingeschalteter nahen Fassung; Pakete siehe Abschnitt 13):

| Nr. | Leitbild-Bildschirm | Stand heute | Entscheidung |
| --- | --- | --- | --- |
| K3 | ein deutlicher Einstieg | gebaut (Mittelknopf, direkt zur Kamera) | jetzt: halten; Beschriftung ist Kern-Wunsch |
| K4 | mehrere Fotos, Vorschaubilder | bis 3 Fotos gebaut; Fotoleiste im Ergebnis gebaut (nahe Fassung, `photoStrip`) | Fotoleiste erledigt (WW-2); später mehr Fotos |
| K5 | KI füllt vor, Stichworte tippen oder diktieren | gebaut; Diktat-Hinweis gebaut (`scan.describe`) | Hinweis erledigt (WW-8); später Eintippen ohne Foto |
| K6 | Kategorie mit KI-Vorschlag | fehlt (nur interne Gruppe) | später |
| K7 | Titel und Beschreibung im Formular | gebaut (Text je Plattform), in der nahen Fassung nach der Fotoleiste | Anordnung erledigt (WW-2) |
| K8 | Pflichtangaben als Auswahlzeilen | Auswahlzeilen für Marke, Größe, Zustand gebaut (nahe Fassung, `FactPick`); Abhak-Liste bei ausgeschalteter Fassung | erledigt (WW-3), Belegregel bleibt |
| K9 | Preis mit Preisart; KI-Preis | eigener Preis gebaut; Preisart gebaut (Festpreis, VB, zu verschenken; im Text nur bei Kleinanzeigen); KI-Preis bewusst nicht | Preisart erledigt (WW-4); später KI-Preis nur nach besserer Messung |
| K10 | Versand oder Abholung | gebaut mit Porto und „Dir bleiben“; in der nahen Fassung im Preis-Schritt, sobald ein Preis gewählt ist (`ResultForm.sections`) | Position erledigt (WW-2) |
| K12 | Hinweis auf Kosten | Gebühren in „Dir bleiben“ gebaut | Gebührenhinweis halten; Extras nie |
| K13 | Vorschau, dann ein Knopf | Prüfkarte und Übergabe gebaut; Vorschau wie für Käufer gebaut (nahe Fassung, `ListingPreviewSheet`) | erledigt (WW-5) |
| K14 | Bestätigung „online“ | Satz „Im Stapel abgelegt. Noch nicht online.“ bei ausgeschalteter Fassung; eigene Seite „Übergeben, noch nicht online“ in der nahen Fassung (`AfterSharePage`) | erledigt (WW-6) |
| K15 | „Meine Anzeigen“ mit Bild, Titel, Preis, Stand | Stapel gebaut; Zeilen mit langem Drücken (Bearbeiten, Als verkauft, Löschen) in der nahen Fassung (`SurfaceStackRow`) | erledigt (WW-7) |
| K16 | Nachrichten mit KI-Antwort | Preissenkungs-Nachricht, Gegenangebot-Beispiel | Chat nie; später „Antwort vorschlagen“ zum Kopieren |
| K18 | Einstellungen, KI abschaltbar | gebaut (Profil, Schalter Preisorientierung) | halten |
| K19 | Bezahlvariante | gebaut, anderes Modell (Abo, 3 gratis, faire Grenze) | halten, kein Umbau |
| K20 | Wert per Foto | nur grobe Orientierung und Link | später, nur nach neuer Messung; nie als Wert-App werben |
| V1, V2, V5, V7 | Vinted: Mängel zeigen, Zustand, Paketgröße | gebaut (drittes Foto „Mängel“, Zustand als feste Liste, Paketgröße) | in WW-2 und WW-3 enthalten |

Aus den früheren Vorlagen (Stand der alten Fassung, 28.11. spät; nicht neu geprüft): gebaut sind Reiter je Plattform,
Ändern je Feld, „Plattform öffnen“, Fotostudio, Inventar mit Ständen und Suche, Ziel-Ring (Sparziel), Abend-Runde,
Ladenhüter, Wochen-Rückblick, Prüfliste statt Echtheits-Urteil, Teilen-Karte, Bestätigen oder ändern, Tabelle,
Menü mit Mittelknopf, zwei Wege am Start, Verhandeln mit Einstellpreis und Untergrenze (aus dem eigenen Preis).
Teilweise: Gewinn je Teil, Wert mit Belegen (Link statt Vergleichsverkäufe in der App). Offen: viele Teile aus einem Foto
(Erstes Update), Name eintippen statt Foto (Erstes Update), „Das macht dein Teil besonders“. Gestrichen: Neupreis-Zeile.

### 12.3 Weggelassene Nachteile

Startseite mit Suche und Kategorien, Konto vor dem ersten Inserat, Standort, kostenpflichtige Extras, Chat, Merkliste und
Suchaufträge (alles Leitbild, „nie“); Bezahlschranke ohne Gratis-Ergebnis, Wochenabo, Zusatzkäufe, scheingenaue Zahlen,
Echtheits-Urteil, langer Fragebogen vor dem Nutzen, Feed (frühere Vorlagen); KI-Preis als Vorschlag (traf an neuen Teilen
6 von 20).

### 12.4 Eigene Zusätze (bleiben in der nahen Fassung unverändert, nur neu gereiht oder neu gezeichnet)

Stapel als Arbeitsliste; Fahrplan je Teil (Preis senken, Verkauf, Versand; Ladenhüter, Saison-Hinweis); Einnahmen mit
Sparziel, Monats-Balken, „geschätzt → erzielt“, Wochenrückblick; Angebot prüfen mit eigenem Vergleichspreis; Belegregel
und Abhaken; „Dir bleiben“ mit Gebühren und Porto; „Bei der Plattform ergänzen“ (W-13), Fehlerseiten (W-14), faire
Grenze; Fragebogen und Zustimmung (ersetzt das Konto des Leitbilds); Text je Plattform; alles nur auf dem iPhone.

### 12.5 Nie ähnlich

Nicht Kleinanzeigen-Grün, nicht Vinted-Türkis als Hauptfarbe (eigene Farbe Violett); keine Logos, Maskottchen oder
nachgemachten Symbole, Plattformen nur als Name im Übergabe-Menü; nicht „Anzeige aufgeben“, „Kleinanzeigen KI“, „Scanner“,
„Pur“, „Top-Anzeige“; keine Namen von Funktionen oder Abo-Stufen der Plattformen; eigene Wörter (Stapel, Teil, „Dir
bleiben“). Farbwerte der Leitbilder sind nicht gemessen; vor dem Bau am echten Gerät gegenprüfen. Keine fremden Bilder ins
Repo, keine Bilder der nahen Fassung in `screenshots.txt` (öffentliches Repo; die Bilder der nahen Fassung sind privat, `privat-w01` bis `privat-w07`, Commit `93464914`).

## 13. Bauplan „jetzt / später / nie“

Methode wie GainPlate: **Stufe 1 „nahe Fassung“** übernimmt Ablauf und Anordnung des Leitbilds mit eigenen Texten und
Farben, hinter dem Schalter `-newSurface YES` (ab Werk aus), Kern unverändert. **Stufe 2** (eigene Gestaltung) erst nach
dem Ja des Inhabers. Gebaut am 6.12.2026 (siehe Spalte „Stand“); die Freigabe für alle bleibt beim Inhaber.

### 13.1 Jetzt (Pakete, je 30 bis 120 Minuten, jedes einzeln prüfbar)

| Paket (im Code) | Inhalt | Zeit | Prüfung | Stand 6.12. |
| --- | --- | --- | --- | --- |
| WW-1 | Schalter (`Sources/NewSurface.swift`) und Gestaltungswerte an einer Stelle (`Sources/Design/SurfaceStyle.swift`) | 60–90 Min | `NewSurfaceTests` | gebaut (WW-0002); Schalter in TestFlight ab Werk ein, `released = false`; die Gestaltungswerte lesen die neuen Ansichten aus `SurfaceStyle.current` |
| WW-2 | Ergebnis als Inserat-Formular: oben Fotoleiste (Teil, Etikett, Mängel), dann Titel, Beschreibung, Angaben, Preis, Versand, unten ein fester Knopf; Bausteine bleiben, nur neu gereiht | 90–120 Min | Reihenfolge-Test wie `ResultOrderTests` | gebaut (WW-0003), `ResultFormTests` |
| WW-3 | Marke, Größe, Zustand als Auswahlzeilen (Zustand als feste Liste der Plattform-Stufen); ohne Beleg oder Bestätigung „bitte wählen“ | 90 Min | `HandoverTests`/`WiederwertTests` ergänzen | gebaut (WW-0004), `FactPickTests` |
| WW-4 | Preisart Festpreis / Verhandlungsbasis / zu verschenken; geht in den Kleinanzeigen-Text („VB“), bei Vinted und eBay nur, wo sinnvoll; „zu verschenken“ passt zum Urteil „spenden“; kein KI-Preis | 90 Min | Text je Plattform, `export-faelle.json` | gebaut (WW-0005); im Text nur bei Kleinanzeigen, `PriceKindTests` |
| WW-5 | Vorschau „So sieht dein Inserat aus“ vor dem Teilen, gebaut aus `Selling.handoverPayload` | 60–90 Min | Vorschau = Teilen-Inhalt | gebaut (WW-0006); Pflichtschritt vor dem Teilen; `ListingPreviewTests` |
| WW-6 | Erfolgsmoment nach der Übergabe als eigene Seite: „Übergeben, noch nicht online“, „Ja, ist online“, „Nächstes offenes Teil“, „Weiter fotografieren“; „online“ setzt nur der Nutzer | 45–60 Min | `AfterShareTests` erweitern | gebaut (WW-0007), `AfterShareTests` |
| WW-7 | Stapel-Zeilen wie „meine Inserate“: Foto links, Titel, Preis oder „Preis offen“, Stand, nächste Aufgabe; langes Drücken mit Bearbeiten, Als verkauft eintragen, Löschen; Gruppen, Suche, Summe bleiben | 90 Min | – | gebaut (WW-0008), `StackRowContentTests` |
| WW-8 | Platzhalter um „tippen oder diktieren“ ergänzen; alle neuen Texte DE + EN | 30 Min | `scripts/check_strings.py` | gebaut (WW-0009); englische Texte am 6.12. geprüft, 2 Korrekturen (`docs/en-pruefung-2026-12-06.md`) |
| WW-9 | Selbstprüfung ohne Mac, CI grün, privater Fotolauf, Liste „Das bitte ansehen“ für den Inhaber, Eintrag „Fassung nahe“ | 60–90 Min | CI | teilweise: private Bilder `privat-w01` bis `privat-w07` (Commit `93464914`); CI für Wiederwert pausiert, nicht kompiliert; Liste für den Inhaber nicht geprüft |

Summe geschätzt 10 bis 13 Stunden. WW-1 zuerst; WW-2 vor WW-3 bis WW-5 (gleiche Datei); WW-6 bis WW-8 unabhängig.
**Halten ohne Arbeit:** K3, K12 (Gebührenhinweis), K18, K19.

### 13.2 Später (Update)

Mehr Fotos je Teil (K4, Kern lässt höchstens 4 zu); Eintippen ohne Foto (K5, Patch liegt bereit); Kategorie der
Plattform (K6, erst bei direkter Übergabe nötig); KI-Preis (K9, nur nach besserer Messung); „Antwort vorschlagen“ zum
Kopieren (K16); Wert per Foto (K20, nur nach neuer Messung). Dazu das Erste Update aus der alten Fassung: eigene
Vergleichswerte je Teil merken (lokal), mehrere Teile pro Foto, umfassender Rückfrage-Modus, Strichcode nur bei Bedarf
(Patches in `/mnt/project-files/wiederwert-korb2/`); aus der Marktrunde: Feld „Maße“, Sicherung des Stapels, auf der
Bezahlseite „geprüft“ statt „fertig“ und die Monatsgrenze.

### 13.3 Nie

Startseite mit Suche (K1), Konto (K2), Standort (K11), kostenpflichtige Extras (K12), Chat (K16), Merkliste und
Suchaufträge (K17); nie als Wert-App werben; geschätzter Neupreis (gestrichen 30.11.).

### 13.4 Offen

1. Freigabe der nahen Fassung für alle (`NewSurface.released`) liegt beim Inhaber; in TestFlight ist sie seit 6.12. ab Werk
   ein, im App Store aus. (Früher: Freigabe der GainPlate-Fassung abwarten, etwa 8.12.)
2. Anordnung des Leitbilds gegenprüfen: Store-Bilder und App waren nicht einsehbar, die Reihenfolge ist aus Pressetext
   belegt; gebaut wurde sie trotzdem. Der Inhaber sieht sie jetzt in TestFlight. Ob sie so bleibt, ist offen.
3. Preisart: ob Vinted und eBay eine Entsprechung zu „VB“ haben, ist **nicht belegt**; bis dahin nur im Kleinanzeigen-Text
   (`PriceKind.showsInText`); im Gerätetest W-12 mit abfragen.
4. Gerätetest W-12 bleibt Sache des Inhabers und wichtigster offener Beleg; die Vorschau ersetzt ihn nicht. Weiter leer.
5. Schon anderswo offen: gültiger verdeckter Lauf am Einreich-Stand, Abo-Preis (Fragebogen), Erstes Update.
6. Kern-Wünsche an Zugang 1 (blockieren WW-1 bis WW-9 nicht): eigene Beschriftung des ersten Begrüßungs-Knopfs
   („Erstes Teil fotografieren“); nur falls „mehr Fotos“ bestätigt wird: mehr als 4 Fotos je Auswertung; `ScanRejection`
   mit „Noch einmal“; Text-Modus für „Eintippen ohne Foto“.
7. eBay-Verkaufs-Schnittstelle (eigenes Vorhaben, nicht gebaut, Entscheidung des Inhabers): bringt Übergabe ohne Einfügen;
   kostet Entwicklerkonto, Anmeldung jedes Nutzers, Pflege, neues Datenblatt.
8. Fahrplan-Umbau vom 3.12. („Preis und Teilen nur am Teil“): im Code vorhanden (`Views/SellPlanView.swift`, `plan.ref.price.go`, `plan.ref.share.go`), unabhängig vom Schalter; nicht Teil dieses Bauplans, am Gerät nicht belegt.
9. KI-Preis (K9) bleibt später und nur nach besserer Messung; die App schlägt weder Preis noch Preisart vor.

## 14. Widersprüche zwischen alter Fassung und Leitbild (ausdrücklich)

| Nr. | Alte Fassung sagte | Leitbild / Bauplan sagt | Wie es jetzt gilt |
| --- | --- | --- | --- |
| W1 | Bedarfsblatt: zurückstellen, „wenn der Freigabetest die Spanne in weniger als 6 von 10 Fällen trifft“ | gemessen 6 von 20 an neuen Teilen; Preis ist nur noch Orientierung | Nach der alten Regel wäre die App zurückzustellen. Die Regel wurde nie ausdrücklich aufgehoben, nur das Preisziel ins Archiv gelegt. Neue Regel offen (Abschnitt 2), Entscheidung beim Inhaber |
| W2 | Vorlagen-Blatt: Hauptvorlage **Vendly**, dazu Bidstitch, Flippr (Underpriced, SnapFlip) | Leitbild **Kleinanzeigen**, Zweitbild Vinted; Vendly wird nicht erwähnt | Für Ablauf und Anordnung des Inserats gilt Kleinanzeigen. Was aus Vendly gebaut ist, bleibt (Drumherum). Zwei Leitbilder für denselben Ablauf gibt es nicht mehr |
| W3 | Konkurrenten: drei US-Scanner; „größte Lücke: keine App rechnet für Deutschland“ | Kleinanzeigen und eBay machen in DE selbst Inserat (und bald Preis) aus dem Foto, kostenlos | „Deutsch und Euro“ ist kein Vorsprung (sagte schon der Funktionsvergleich 28.11.). Abstand nur noch: mehrere Plattformen, Abhaken, Stapel, Einnahmen, Angebot prüfen (Abschnitt 6) |
| W4 | Einreich-Stand Nr. 1: Ergebnis zeigt **zuerst Titel** und Text, dann Pflichtfrage, dann Preis | WW-2: **oben Fotoleiste**, dann Titel, Beschreibung, Angaben, Preis, Versand | Gebaut (6.12.): Mit der nahen Fassung (TestFlight ab Werk ein) stehen die Fotos vor dem Titel; mit ausgeschaltetem Schalter (App Store) gilt weiter Nr. 1. Die Reihenfolge des Leitbilds ist selbst nur aus Pressetext belegt (Abschnitt 13.4, Punkt 2) |
| W5 | Alte Abschnitte „Pflicht/Vorsprung“ (P1 Preisspanne mit Sicherheitsstufe, P3 Preis ändert sich mit dem Zustand, V2 „KI-Schätzung“ an der großen Zahl, V3 „Lohnt sich?“ als Vorsprung) und Funktionsvergleich („Urteil oben im Ergebnis“, „drei weil-Zeilen am Preis“) | kein Preisurteil; Preis ist ein Feld im Formular mit Preisart; kein KI-Preis | Die alten Tabellen waren laut Prüfer schon veraltet und widersprachen dem Hauptversprechen vom 30.11. Sie sind gestrichen; Abschnitte 5 bis 7 sind neu |
| W6 | Tipper-Ziel: 4 (+1 im Teilen-Menü) beim schnellen Weg; Vorlagen-Blatt sogar „3 Tipper“ | WW-5 setzt eine Vorschau vor das Teilen | Entschieden durch den Bau: Die Vorschau ist ein Pflichtschritt der nahen Fassung, die Zahl steigt um 1 (Abschnitt 11). Mit ausgeschaltetem Schalter gilt die alte Zählung. Die alte Fassung nannte selbst drei verschiedene Zahlen (3, 4, 4+1) |
| W7 | Bestätigung nach der Übergabe: ein Satz „Im Stapel abgelegt. Noch nicht online.“, kein Konfetti (Nachtrag 3.12.) | WW-6: eigene Erfolgsseite | Gebaut: Erfolgsseite „Übergeben, noch nicht online“ (nur mit der nahen Fassung); Konfetti bleibt gestrichen |
| W8 | Vorlagen-Blatt: „Gesamtwert des Schranks“ und Teilen-Karte „mit geschätzter Spanne“ | Stapel-Summe nur „Bestätigte Inseratspreise“; nie als Wert-App | Es gilt „Bestätigte Inseratspreise“ (Einreich-Stand Nr. 5). Ob die Teilen-Karte noch eine Spanne zeigt, ist in den Eingaben nicht belegt: prüfen |
| W9 | Inventar (A-5) und Bauplan (A-10) selbst: K4 „später“ / „jetzt Fotoleiste“; K9 „später“ / „jetzt Preisart“; K13 „Vorschau ja“ / „Vorschau wie für Käufer fehlt“; K15 „halten“ / „jetzt WW-7“ | – | Wo die beiden abweichen, gilt der spätere Bauplan (A-10); er verfeinert das Inventar |

## 15. Was sich ändert (alt | neu | Grund)

Jede gestrichene, verschobene oder neue Zeile bzw. jeder Punkt gegenüber der alten Fassung (656 Zeilen). „Git“ heißt: nur
noch im Verlauf der Datei.

| Nr. | Alt | Neu | Grund |
| --- | --- | --- | --- |
| Ä1 | Kopf „Gültiges Soll seit 30.11.2026“ mit Grundlage Astra-Urteil | Kopf nach Vorlage (Stand, Messlatte, Code-Stand, Punktzahl, Vermerk, Quellen) | Vorlage `docs/SOLL_VORLAGE.md` |
| Ä2 | Hauptversprechen „Vom Foto zum geprüften Inseratsentwurf“ | in Abschnitt 1 übernommen, um „mehrere Plattformen“ und „so bequem wie Kleinanzeigen“ ergänzt | Leitbild; Marktrunde (eine Plattform reicht bald nicht mehr) |
| Ä3 | „Nicht mehr Ziel“ (8 von 10, bester Marktpreis, „lohnt sich“ als Hauptaussage) | in Abschnitt 3 („kein Trefferziel“) und 13.3 (nie Wert-App) | bleibt gültig, kürzer |
| Ä4 | Einreich-Stand Nr. 1 bis 10 | Pflicht P1 bis P10 (Abschnitt 5), Stand nach Pause-Vermerk | Vorlage Abschnitt 5 |
| Ä5 | Einreich-Stand „–“ Saison-Hinweis/Preissenkung | P15 | Vorlage |
| Ä6 | Einreich-Stand „–“ Dienst während der Prüfung, Datenschutz-Satz | P14 (Dienst); Datenschutz-Satz nach Abschnitt 8 | Vorlage |
| Ä7 | Prüfung Saison/Preissenkung mit Resten (a) und (b) | P15: (a) offen, (b) laut `APP.md` behoben | Stand aus `APP.md` |
| Ä8 | Erstes Update (5 Punkte) | Abschnitt 13.2 „Später“ | Bauplan-Ordnung |
| Ä9 | „Gestrichen: geschätzter Neupreis“ | 13.3 „Nie“ und 12.2 | bleibt |
| Ä10 | Archiv-Hinweis und Kopfzeile „55 von 100, Runde 1 ca. 82“ | gestrichen; Zahlen in Abschnitt 10 | Verlauf in Git |
| Ä11 | Umfang der zusammengelegten App (Tabelle, Schmutz, Grenze Fundwert/Kartenwert, Sicherheitsfälle) | Abschnitt 3, unverändert im Inhalt | Vorlage Abschnitt 3 |
| Ä12 | Umfang-Zeile „Zielwert Preis“ | gestrichen (nur „kein Trefferziel“) | Preis nur Orientierung |
| Ä13 | Umfang-Zeile „Anspruch: … Preis als Spanne“ | „grobe Preisorientierung als Spanne“ unter „Schluss“ | Hauptversprechen |
| Ä14 | „Geprüft“ Runde 3 (77,4) mit Freigabe-Tabelle, „neu belegt“, eigene Zählung 84 %, Aussehen je Bildschirm, „bis Vendly fehlt“ (8 Punkte), drei Mängel | gestrichen; Kurzzeile in Abschnitt 10; 84 % in 12.1 | Verlauf in Git; Zahl ist laut Prüfer kein Maß für Güte |
| Ä15 | Vierte Runde (80,8) mit zehn Punkten Astra 2 | gestrichen; Kurzzeile in Abschnitt 10 | Verlauf in Git |
| Ä16 | Fünfte Runde (80,8), Urteil zur Kehrtwende, vier Mängel | gestrichen; Kurzzeile | Verlauf in Git |
| Ä17 | Nachsehen fünfte Runde (81,8) | gestrichen; Kurzzeile | Verlauf in Git |
| Ä18 | Store-Text-Prüfung (drei Einwände, behoben) | F3/F4 in Abschnitt 7 | Ergebnis bleibt als Vermeiden-Regel |
| Ä19 | Sechste Runde (83,0) mit Abschnitt-E-Tabelle und Einwänden | gestrichen; Kurzzeile | Verlauf in Git |
| Ä20 | Nachsehen und Nachträge sechste Runde (84,3; 85,2; 86,5) | gestrichen; 86,5 in Kopf und Abschnitt 9 | letzte geprüfte Zahl bleibt sichtbar |
| Ä21 | Funktionsvergleich 28.11. (N5 8 von 16, Übernehmen Muss/Kür, Grundsatzfrage, Vorsprung, Weglassen) | gestrichen; „Deutsch kein Vorsprung“ in W3; „Weglassen“ in 12.3 | Muss-Liste widerspricht dem Hauptversprechen (W5) |
| Ä22 | Abschnitt 0 Fassung 3.0: Anspruch-Verweis | Abschnitt 1 | Vorlage |
| Ä23 | Abschnitt 0: Freigabetest (Erkennbar, Schluss, Sperrfehler, Zielwert) | Abschnitt 3, „Schluss“ ohne Preisspanne als Ergebnis, dazu „nie KI-Preisart“, „bitte wählen“ | Bauplan WW-3, WW-4 |
| Ä24 | Freigabetest-Sperrfehler „No-Name-Teil hoch bepreisen“, „teure Marke ohne Hinweis als echt bepreisen“ | gestrichen bzw. in „echt bei Luxus“ aufgegangen | kein Preisurteil mehr |
| Ä25 | Abschnitt 0: Bedarfsblatt als Fließtext | Abschnitt 2 als Tabelle mit Belegstärke | Vorlage |
| Ä26 | Bedarf: „heutige Alternative Underpriced/SnapFlip“ | Kleinanzeigen-KI, eBay-KI, Vinted, selbst suchen | Leitbild-Inventar |
| Ä27 | Bedarf: Zurückstellen unter 6 von 10 oder wenn Verkaufsklar besser | offen, Vorschlag W-12 | W1 |
| Ä28 | Bedarf: Paket „z. B. 30 Bewertungen“ als Idee | als offene Frage an den Inhaber | unverändert offen |
| Ä29 | — | Bedarf: Abo-Vorschlag 39,99 € / 4,49 € | aus Marktrunde (Anhang alt) |
| Ä30 | Abschnitt 0: Datenblatt-Verweis, Gebühren-Tabelle | Abschnitt 8 mit Tabellen (Gebühren, Porto, Preistabelle, Pflichtangaben) | Vorlage Abschnitt 8 |
| Ä31 | — | Abschnitt 8: „Bauplan und Daten“ | neue Pakete prüfen |
| Ä32 | „Alle Punktzahlen nicht nach Fassung 3.0 bewertet“ | Abschnitt 9: „Diese Fassung ist nicht bewertet“ | ehrlich |
| Ä33 | Abschnitt 1 „Für wen und wofür“ | Abschnitt 1 Anspruch mit Messgrößen und stärkster Alternative | Vorlage |
| Ä34 | Konkurrent ThriftAI | Zeile „US-Scanner“ zusammen mit Underpriced, Thrifted | Leitbild steht vorn |
| Ä35 | Konkurrent Underpriced | in „US-Scanner“, mit „inzwischen deutsch“ | Funktionstabelle |
| Ä36 | Konkurrent Thrifted | in „US-Scanner“ | – |
| Ä37 | „Größte Lücke: keine App rechnet für Deutschland“ | gestrichen | W3 |
| Ä38 | — | Konkurrenten Kleinanzeigen, Vinted, eBay-KI, momox fashion, Vendly, ohne App | Inventar |
| Ä39 | P1 Preisspanne und Sicherheitsstufe | gestrichen | W5 |
| Ä40 | P2 bis zu drei Fotos | in 12.2 (K4) | Leitbild-Tabelle |
| Ä41 | P3 Zustand änderbar, Preis ändert sich mit | gestrichen; Zustand als Auswahlzeile in WW-3 | kein Preis aus Zustand im Versprechen |
| Ä42 | P4 Verlauf der Teile | in P5 (Stapel) | Einreich-Stand |
| Ä43 | P5 erstes Ergebnis ohne Bezahlung | in K19 und P8 | – |
| Ä44 | P6 Korrigieren und neu bewerten | in 12.2 („Bestätigen oder ändern“ gebaut) | – |
| Ä45 | P7 „bleibt dir“ je Plattform | P6 (W-6) und V4 | – |
| Ä46 | V1 Empfehlung je Plattform mit Verkaufsdauer | gestrichen als Vorsprung; Vorauswahl der Plattform in Abschnitt 11 | Plattform-Preise je Markt zeigt das Ergebnis seit 29.11. nicht mehr |
| Ä47 | V2 „KI-Schätzung“ an der großen Zahl | gestrichen | W5; heute „grobe Orientierung“ in normaler Schrift |
| Ä48 | V3 Urteil „Lohnt sich?“ | gestrichen als Vorsprung; im Freigabetest nur „Grobe Einschätzung“ | W5 |
| Ä49 | V4 Hinweis bei oft gefälschten Marken | in Abschnitt 3 (Sperrfehler, Luxus) und 12.2 (Prüfliste) | – |
| Ä50 | — | V1 bis V4 neu (mehrere Plattformen, Abhaken, Arbeitsliste, ehrliches Geld) | Marktrunde, Bauplan „Behalten“ |
| Ä51 | F1 Dollar | F1 | bleibt |
| Ä52 | F2 Zusatzkäufe und Wartezeit | F2 (Abo-Falle) und F12 (Wartezeit, nicht nachgeprüft) | getrennt |
| Ä53 | F3 Wochenabo | in F2 | – |
| Ä54 | F4 mit „echten Verkaufspreisen“ werben | F3 „als Wert-App werben“ | Marktrunde |
| Ä55 | F5 schwankende Werte | F11, Stand „vermieden“ (A9) | Prüf-Strang |
| Ä56 | — | F4, F5, F6, F7, F8 aus der Ärgernis-Tabelle der Marktrunde | Anhang alt → Vermeiden |
| Ä57 | — | F9 Nachahmung des Leitbilds, F10 Marktplatz-Muster | Inventar Abschnitt 3, Bauplan „nie“ |
| Ä58 | Abschnitt 6 Punktzahl 28.11. (A1 bis A21, B4.1 bis B4.4, Eigenes Soll, Ergebnis 55) | gestrichen; Abschnitt 9 mit letzter geprüfter Zahl | veraltet, Verlauf in Git |
| Ä59 | Abschnitt 7 „Nächste Runde: 5 Änderungen“ (28.11.) | gestrichen | erledigt oder überholt (Runde 1) |
| Ä60 | 7b Pilot-Weg (Karte, ein Inserat je Plattform, Preis-Schalter, Rezept-Regeln, Messpunkt, Stapel als Einstieg) | gestrichen; gebaute Teile in P2, P5, 12.2, Datenblatt (`listingReadyAt`) | in Einreich-Stand aufgegangen |
| Ä61 | 7c Zielablauf mit 4 Tippern | Abschnitt 11 | Nr. 33 |
| Ä62 | 7c Übergabe-Schnittstellen (keine offene für Vinted/Kleinanzeigen) | 13.4 Punkt 7 (eBay) | unverändert offen |
| Ä63 | 7c Erster Bildschirm „Ein Foto. Inserat für jede Plattform.“ | gestrichen | überholt („Ein Foto. Fertiges Inserat.“, P8) |
| Ä64 | Offen für den Inhaber: eBay-Verkaufs-Schnittstelle | 13.4 Punkt 7 | bleibt offen |
| Ä65 | Vorlagen-Blatt: Vorlagen Bidstitch, Underpriced, SnapFlip, Vintly/VintSnap | 12.1: Leitbild Kleinanzeigen, Zweitbild Vinted; Vendly/Bidstitch/Flippr als frühere Vorlagen | W2 |
| Ä66 | Vorlagen-Blatt Tabelle Nr. 2 bis 30 (19 Zeilen mit Stand) | in 12.2 zusammengefasst (gebaut / teilweise / offen) | Leitbild-Tabelle führt |
| Ä67 | Übernahme-Liste Vendly (21 Zeilen) | in 12.2 zusammengefasst | wie Ä66 |
| Ä68 | Abdeckung 90 % (eigene Zählung) | in 12.1 neben 84 % (Prüfer) | beide Zahlen ehrlich |
| Ä69 | „Größte Lücken“ (Belege am Preis, viele Teile, Übergabe) | 13.2 und 13.4 | – |
| Ä70 | „3 Tipper bis zum Teilen-Menü“ | gestrichen; Abschnitt 11 | W6 |
| Ä71 | Preis-Verlässlichkeit (Rechenregel, „recht sicher“) | gestrichen | durch Orientierung überholt |
| Ä72 | Weggelassene Nachteile | 12.3, ergänzt um Leitbild-„nie“ | – |
| Ä73 | Eigenes obendrauf | 12.4, ergänzt um Bauplan „Behalten“ | – |
| Ä74 | Nächste Lücken (19, 10, 29, 15, 9, 4, 7) | gestrichen | erledigt oder in 13.2 |
| Ä75 | 7a Stand nach Runde 1 (umgesetzt, noch offen) | gestrichen; Kurzzeile in Abschnitt 10 | Verlauf in Git |
| Ä76 | 8. Verlauf der Runden (zwei Zeilen) | Abschnitt 10 mit allen Runden | Vorlage |
| Ä77 | Neue Marktfunde (Kleinanzeigen-Scanner) | Abschnitt 4 und 12.1 | Leitbild |
| Ä78 | Preis als Orientierung, Punkte 1 bis 8 | in P3, Abschnitt 3 und Abschnitt 11 | Kern bleibt; Einzelheiten in Git und `APP.md` |
| Ä79 | Preis-Punkt 6: keine Plattform-Preise je Markt | in Ä46 begründet | – |
| Ä80 | Preistabelle: Aufbau und Fassungen 2 bis 5 | Abschnitt 8: Fassung 5, 6 von 20, keine weitere Fassung | Verlauf in Git |
| Ä81 | Archiv frühere Ziele (5 Punkte) | gestrichen; „kein Trefferziel“ in Abschnitt 3 | Verlauf in Git |
| Ä82 | Stand bei der Pause 30.11. | Grundlage für „Stand“ in Abschnitt 5 und 9 | – |
| Ä83 | Nachtrag 3.12. (Lehren aus GainPlate, Design-Lücken) | Abschnitt 9 „nicht geprüft“, W7 | – |
| Ä84 | Anhang Marktrunde: „bestätigt“, „neue Gefahr“ | Abschnitt 1 (stärkste Alternative), Abschnitt 6 | – |
| Ä85 | Anhang Marktrunde: Ärgernis-Tabelle (7 Zeilen) | F2 bis F8 | – |
| Ä86 | Anhang Marktrunde: Vorschläge Erstes Update | 13.2 | – |
| Ä87 | Anhang Marktrunde: „nicht belegt in dieser Runde“ | gestrichen | Belegfrage jetzt im Inventar |
| Ä88 | — | Abschnitt 12 Leitbild Kleinanzeigen mit Gründen und Risiko | A-2026-12-05-5 |
| Ä89 | — | 12.5 „Nie ähnlich“ | A-2026-12-05-5 |
| Ä90 | — | Abschnitt 13 Bauplan mit WW-1 bis WW-9, Später, Nie, Offen | A-2026-12-05-10 |
| Ä91 | — | „Kein Bau vor der Freigabe“, Schalter ab Werk aus, keine Bilder in `screenshots.txt` | Bauplan |
| Ä92 | — | Abschnitt 14 Widersprüche W1 bis W9 | Auftrag WW-0001 |
| Ä93 | — | P11 bis P13 (W-12, W-13, W-14) als eigene Pflichtzeilen | standen bisher nur im Pause-Vermerk und in `APP.md` |

## 16. Was sich mit der nahen Fassung geändert hat (Stand 6.12.2026, `e4wcma`, TestFlight Build 116 laut Auftrag DA-0023)

Diese Datei beschrieb bis 5.12. einen Plan („nichts gebaut, Schalter ab Werk aus, nur interne Tester“). Seit 6.12. ist er im
Code. Jede Zeile nennt die Quelle im Code; am Gerät oder in der CI ist nichts davon belegt (Wiederwert ist in der CI
pausiert, nicht kompiliert).

| Nr. | Vorher in dieser Datei | Jetzt im Code | Quelle |
| --- | --- | --- | --- |
| N1 | „Kein Bau vor der Freigabe“; Schalter ab Werk aus | Schalter in TestFlight ab Werk **ein** (Quittung `sandboxReceipt`), App Store und Entwicklungs-Läufe aus; `released = false`; kein Schalter zum Zurückwechseln (WW-0166) | `Sources/NewSurface.swift`, `Tests/NewSurfaceTests.swift` |
| N2 | WW-2: Formular geplant | gebaut: Fotoleiste (höchstens 3: Teil, Etikett, Mängel), Stand, Titel und Beschreibung, Rückfrage Größe (nur wenn offen), Angaben, Preis, Versand, Rest; fester Knopf unten | `Sources/ResultForm.swift`, `Views/ItemResultView.swift` |
| N3 | WW-3: Auswahlzeilen geplant | gebaut: Marke, Größe, Zustand; ohne Beleg „bitte wählen“; „Ohne Marke“ und „Ohne Größe“ nur ohne Beleg im Foto; Zustand als feste Liste mit fünf Stufen | `Sources/FactPick.swift`, `Views/FactPickRows.swift` |
| N4 | WW-4: Preisart geplant, Vinted/eBay „wo sinnvoll“ | gebaut: Festpreis, VB, zu verschenken; im Text **nur Kleinanzeigen**; bei Vinted und eBay Text wie bisher, „zu verschenken“ ersetzt dort die Pflichtangabe Preis nicht; die App wählt nie Preis oder Art | `Sources/PriceKind.swift`, `Views/PriceKindRow.swift`, `Sources/Selling.swift` (`platformGaps`) |
| N5 | WW-5: Vorschau geplant, Pflichtschritt offen (W6) | gebaut als Pflichtschritt vor dem Teilen; zeigt genau den Teilen-Inhalt; seit 6.12. auch beim ersten Tipp (Commit `024d78f8`); ein Tipper mehr | `Sources/ListingPreview.swift`, `Views/ListingPreviewSheet.swift`, `Views/ItemResultView.swift` (`handOverOrPreview`) |
| N6 | WW-6: Erfolgsseite geplant | gebaut: „Übergeben, noch nicht online“, „Ja, ist online“ (nur durch den Nutzer, nur solange nicht online), „Nächstes offenes Teil“, „Weiter fotografieren“, „Zurück zum Inserat“, „Rückgängig“ | `Sources/AfterShare.swift`, `Views/AfterSharePage.swift` |
| N7 | WW-7: Stapel-Zeilen geplant | gebaut: Foto, Titel, Preis (nur bestätigter Inseratspreis, sonst „Preis offen“ in Orange oder „Ohne Preis“), Stand, eine nächste Aufgabe; langes Drücken: Bearbeiten, Als verkauft eintragen (nur bei online), Löschen | `Sources/StackRowContent.swift`, `Views/SurfaceStackRow.swift`, `Views/StackView.swift` |
| N8 | WW-8: Diktat-Hinweis geplant | gebaut: „Optional: Marke, Größe oder Mängel – tippen oder diktieren“; gilt immer | `Sources/Recipe.swift`, `Resources/de.lproj/Localizable.strings` |
| N9 | Abo „heute Jahr 30,99 €“ | in der App Jahr 39,99 € und Monat 4,99 € (entschieden 4.12.); Vorschlag Monat 7,99 € offen bis 11.12.; App Store Connect noch 30,99 € | `STORE.md`, `Sources/Recipe.swift` |
| N10 | Fahrplan-Umbau 3.12. „nicht gebaut“ | im Code (unabhängig vom Schalter) | `Views/SellPlanView.swift` |
| N11 | Abfang-Test nach dem Bau erneut laufen lassen | nicht belegt, offen | `Tests/DataSheetTests.swift` |

**Offene Punkte, klar getrennt von Gebautem:**
- **W-12 Gerätetest** (Inhaber, echtes iPhone): weiter nicht ausgefüllt; wichtigster offener Beleg.
- **Preisart bei Vinted und eBay:** Entsprechung zu „VB“ nicht belegt; deshalb nur Kleinanzeigen. Im Gerätetest abfragen.
- **KI-Preis später:** nicht gebaut, nur nach besserer Messung (6 von 20 an neuen Teilen).
- **Freigabe für alle** der nahen Fassung und der Preis im App Store Connect: Sache des Inhabers.
- **Nicht bewertet:** keine Punktzahl für die nahe Fassung; kein gültiger Freigabe-Lauf am neuen Stand.

## 17. Stand gegen das Soll-Konzept Fassung 3 (Dauerlauf Konto 1, Stand 8.12.2026, 05:20 UTC)

Maßgeblich: `docs/branche/zugang2/Wiederwert-soll-vermittler.html` (Fassung 3, von Niels bestätigt) und der Fahrplan
`docs/branche/zugang2/Wiederwert-fahrplan.html` (beide auf `cznay1`). „Drin“ = in `e4wcma` zusammengeführt, Wegwerf-Lauf grün;
„gebaut“ = Zweig fertig, Nachweis-Lauf wartet auf den Mac. Am Gerät ist nichts davon belegt (W-12 offen).

| Soll / Fahrplan | Paket | Stand |
| --- | --- | --- |
| Häkchen „eingestellt“ füllt „noch online bei …“ | WW-0075 | drin |
| Bis 10 Fotos je Teil speichern; Galerie mit Mehrfachwahl | WW-0077, WW-0088 | drin |
| Kleinpunkte aus Niels' Video, „Inserat weitergeben“, Preis vorgewählt | WW-0079 | drin; vorgewählter Preis bleibt „Preis offen“ bis zum eigenen Schritt (WW-0102, drin) |
| Preis-Vorliebe (günstiger / Mitte der Orientierung / teurer) | WW-0097, WW-0102 | drin |
| Hinweis, Zustimmung, Tagesgrenze, Ausschalter, Notschalter | WW-0084 | drin |
| Flinkanzeigen als Börse (Mail-Entwurf für Niels) | WW-0089 | drin |
| Eigene Text-Fassung je Börse von der KI | WW-0090 | drin (wirkt nach Veröffentlichen des Vermittlers über hebc7k) |
| Kaskade „Preise bewegen“ (mehrere, Vorschlag von selbst) | WW-0091, WW-0106, WW-0113 | drin (Blatt, Bestätigung, Rückgängig); Vorschlag-Karte ab 2 Ladenhütern gebaut (WW-0113) |
| Kaskade „Alle prüfen“ | WW-0092, WW-0101 | drin |
| eBay-Bausteine (Anfragen, Zustands-Tabelle) | WW-0093 | drin |
| eBay verbinden (App-Teil, Zeichen im Schlüsselbund) | WW-0081, WW-0098 | drin; Schlüssel fehlen (Niels) |
| Bei eBay veröffentlichen (Fotos, Anlegen, Angebot) | WW-0100 | drin, ungeprüft bis Sandbox |
| Kaskade „Deine Handschrift“ | WW-0094 | drin |
| Fotostapel selbst zu Artikeln sortieren | WW-0095, WW-0111 | drin (Baustein und Oberfläche „Fotos sortieren“); Schwellen an echten Stapeln zu eichen |
| Start: eine große Zahl „liegen bereit“ | WW-0096 | drin |
| Häkchen-Tafel Artikel × Börsen, „Alle inserieren“ | WW-0082 | drin |
| Artikel und Anzeige im Speicher trennen | WW-0085 | drin |
| Geld-Ziel je Monat | DA-Z2-0017 | drin |
| Recherchen: Weitergabe automatisch; Preismodell und Prüfliste | WW-0080, WW-0087 | Berichte auf cznay1 |
| Verlauf nicht verlieren (F8): Sicherung als Datei, Einlesen | WW-0110 | gebaut |

Messlatte selbst angewandt (8.12., `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08.md` auf `cznay1`): 30 Lücken ohne
Niels-Bezug, alle in Paketen.

| Lücken | Paket | Stand |
| --- | --- | --- |
| 1, 2: vorgewählter Preis, „Marktwert“ | WW-0102 | drin |
| 8, 16, 21, 22: Zustände (gesperrt, Laden/Fehler, Rückgängig, leerer Assistent) | WW-0106 | drin |
| 13, 14, 27, 30: Kontrast | WW-0105 | Farbpaare rechnerisch drin, „Erhöhter Kontrast“ gebaut (WW-0112); Apples Bedienhilfen-Prüfung im Simulator ohne „Contrast failed“ (WW-0185, Lauf 48279570347; frühere Kontrast-Befunde waren überwiegend Messfehler während der Einblendung); offen: abgeschnittene Texte, Schriftgröße, Tippflächen |
| 23: Vorschaubilder | WW-0108 | drin |
| 24, 25, 28: Datenblatt, Abfang-Test mit neuer Oberfläche, Englisch | WW-0107, WW-0114 | drin; Datenschutzseite als PR 360 beim Inhaber |
| 3–7, 9, 17: größte Schrift | WW-0103 | gebaut |
| 10–12, 18–20, 29: VoiceOver | WW-0104 | gebaut |
| 15: Zuschnitt mit VoiceOver | WW-0109 | gebaut |
| 26: Sicherung | WW-0110 | gebaut |

**Offen, braucht Niels, den Mac oder Schlüssel:** Kleinanzeigen-Fenster mit Foto-Weg auf dem echten iPhone (WW-0083), Inserat ändern
und löschen an der Börse (WW-0086), eBay-Schlüssel und Sandbox-Prüfung, Vinted-Anbindung, Länderschalter (Entscheidung „eine App mit
Ländereinstellung“), Rechtstexte-Abo, Preis-Entscheidung, Versand der Mail an Flinkanzeigen, Ja zum Einreichen.

## 18. Kein KI-Look und eigenes Aussehen (Inhaber 14.12.2026, SOLL.md Nachträge 16:30–18:15, feste Anforderung)
- Grundstil „Preisauszeichner“ (Platz 1 der Design-Abstimmung, vorab freigegeben): Schwarz auf Weiß, ein Etiketten-Pink für Preise und Handlungen,
  Titel in Bricolage Grotesque, Zahlen und Preise in DM Mono, harte 3-pt-Ecken, 1,5-pt-Linien statt Schatten, Hängeetiketten mit Lochung, Perforation.
- Markenzeichen auf dem Start: Laufband „so wandert jedes Teil“ (vier Stationen in einer Reihe) statt Kacheln; Teile als Hängeetiketten; Kassenzettel „diese Woche verkauft“.
- Verbotene KI-Standardmuster meiden (Schattenkarten, 2×2-Kacheln, Symbol im farbigen Quadrat, Begrüßung, Ring, Verläufe/Glas, Emoji, Funkeln, nur Systemschrift,
  überall Titel + grauer Untertitel, gleiche Abstände, zentrierte Leer-Zustände, Creme + Grün/Rost, jede Seite dieselbe Schablone).
- Prüfung: Claude-Unter-Agent blind + Astra: „Agentur“ statt „KI-Standard“, „klar andere App“ in Graustufen. Ergebnis: `entwuerfe/bewertung.md`, `entwuerfe/abstimmung.md`.
- Alle anderen Entwürfe und Grundstile bleiben in `entwuerfe/` und sind über `SurfaceStyle` (zentral) austauschbar.

## 19. Marke und Gestaltung (Inhaber 14.12.2026, SOLL.md Nachträge 19:40/19:50, feste Anforderung)
1. Internationaler Name: ein Name für alle Länder, sprechbar in DE EN FR ES IT PT NL PL, keine unpassende Bedeutung, in EU/USA als Marke frei, App-Store-Name
   weltweit frei; der Untertitel wird je Sprache übersetzt. „Wiederwert“ ist deutsch (Wortspiel) und fällt durch → neuer Name. Funktionen und Abläufe bleiben.
   Claude-Vorschläge `marke/namen-claude.md` (Platz 1 „Etiqo“ – Etikett in allen 8 Sprachen erkennbar), Astra angefragt (`frage-name-wiederwert-1`).
2. Mehrsprachig von Anfang an: 8 Sprachen + Sprachumschalter im Profil (gebaut, `L10n.swift`), App-Store-Texte und Bildschirmfotos je Sprache nach dem Namen.
3. Reihenfolge: Name → Markenidee in einem Satz → Logo/App-Symbol → Grundstil aus derselben Markenidee → Bildschirme. Der abgestimmte Grundstil „Preisauszeichner“
   bleibt, wenn der neue Name die Etikett-Idee trägt (bei „Etiqo“ ja); sonst Grundstil auf den Namen abstimmen.
4. Jede Stufe Claude + Astra unabhängig, blind gemeinsam bewertet, bis 3 Runden, dann ohne Rückfrage übernommen. Ergebnisse in `marke/`.
5. Umsetzung des Namens an einer Stelle (`AppName`/`AreaName`, Info.plist-Anzeigename) erst nach Einigung; Markenrisiko steht in koordination/HUERDEN.md.
