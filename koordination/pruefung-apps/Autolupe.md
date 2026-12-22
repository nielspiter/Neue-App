# Autolupe (Produktname Rondaro): Funktionsprüfung

- App: `Apps/Autolupe` · Zweig: `claude/fahrzeugcheck-leitbild` · geprüfter Commit: `143c69967` · 22.12.2026
- Urteil: Die Rechenregeln sind solide, aber der Rundgang bricht beim Fortsetzen, und mehrere Aussagen zu Zustand, Preis und Papieren sind sicherer formuliert, als ein Foto es hergibt.
- Grundlage: Quelltext, 24 vorhandene Einheiten-Tests (letzter grüner CI-Lauf 50313920732, 18.12., älterer Stand), alte Bildschirmfotos. Kein Gerät, keine echte KI-Antwort (Guthaben leer). Pfade ohne Angabe: `Apps/Autolupe/`.

**Text „noch nicht möglich“:** Fehlalarm. Der Satz kommt in App, Web-Seiten und deutschen Kern-Texten nicht vor. Die Suche traf das Wort „demnächst“ in der Checklisten-Frage „Was wurde zuletzt repariert, was steht demnächst an?“ (`Resources/de.lproj/Localizable.strings:291`). Es wird nichts versprochen, und nichts fehlt.

| Funktion | Soll-Quelle | Stufe | Beleg |
| --- | --- | --- | --- |
| FIN entschlüsseln (Prüfziffer, Hersteller, Werk) | SOLL, STORE | geht (Rechenregel) | `Tests/AutolupeTests.swift`, `Sources/Model/Vin.swift` |
| FIN: Modelljahr und Abgleich mit Inserat | SOLL | halb: Stelle 10 gilt für jede Marke als Jahr | `Sources/Model/Vin.swift:104`, `:230` |
| FIN mit Kamera scannen | SOLL | halb: Knopf verschwindet ohne Kamera-Erlaubnis | `Sources/Views/VinView.swift:47` |
| Auto anlegen, ändern | SOLL | halb: verworfenes Auto nicht mehr erreichbar, Löschen fehlt | `Sources/Views/CarFormView.swift:116` |
| Rundgang mit 12 Stationen | SOLL | halb: Stationen nicht wählbar | `Sources/Views/GarageView.swift:105` |
| Rundgang fortsetzen | Hilfe-Seite, App-Text | Schein: legt nach „Zum Prüfbericht“ einen neuen an | `Sources/Model/Garage.swift:188`, `Sources/Views/WalkView.swift:185` |
| KI-Auswertung einer Station | SOLL | halb: Anweisung und Prüfung getestet, KI ungeprüft | `proxy/test/autolupe.test.ts` |
| „Ergänzen“ und neu auswerten | SOLL | halb: Angabe kommt im Vermittler an, KI ungeprüft | `proxy/src/index.ts:210` |
| Prüfbericht und Urteil | SOLL | halb: zu sichere Sätze, öffnet sich nicht von selbst | `Sources/Model/Inspection.swift:304`, `Sources/Views/RootView.swift:84` |
| Verhandlungsspanne | SOLL | geht (Rechenregel) | `Sources/Model/Inspection.swift:258`, Tests |
| Vergleich | SOLL | halb: kaum geprüftes Auto kann gewinnen | `Sources/Views/ReportsView.swift:94` |
| PDF teilen | SOLL | halb: ohne Begründung, Reifen, offene Stationen; Datei bleibt liegen | `Sources/Views/ReportView.swift:246` |
| Checklisten je Auto | SOLL | geht (Speicher-Test) | Tests, `Sources/Model/Checklists.swift` |
| Abo, Gratis-Besichtigung | SOLL | halb: Grenze getestet, Preise fest im Text | `de.lproj/Localizable.strings:302` |
| Sprache umstellen | SOLL | halb: Texte des Kerns folgen nicht | `Sources/L10n.swift` |
| Alle Daten löschen | App-Text | halb: Entwurf, PDF und Sicherungsdatei bleiben | `Sources/Model/Garage.swift:256`, `:331` |

**Herkunft der Aussagen:** Mängel, Schwere, Sicherheit und Abschlag je Befund kommen von der KI. Der Abschlag folgt laut Anweisung üblichen Werkstattpreisen in Deutschland (`proxy/src/recipes/autolupe.ts:84`); die App nennt diese Herkunft nicht. Summe, Obergrenze 35 % und Urteil rechnet die App nach festen Regeln. Laufleistung ist eine Faustregel und als solche genannt. Beispieldaten gibt es im Demo-Modus: überall derselbe Kotflügel-Befund (`Sources/Model/Analysis.swift:128`).

## Aufgaben (nach Wirkung)

**Autolupe-P1 Rundgang fortsetzen und Stationen wählen** · Problem: Fortsetzen legt einen neuen, leeren Rundgang an; der Bericht verschwindet aus der Garage, und der neue Rundgang verlangt ein Abo. Übersprungene Stationen sind nicht erreichbar.
- Änderung: `Garage.swift` (fortsetzen statt neu, eigener Weg „Neuer Rundgang“), `WalkView.swift`, `GarageView.swift` (Station antippen), `RootView.swift` (Bericht öffnet sich).
- Abnahme: Test: nach Abschluss mit 5 von 12 führt Fortsetzen dieselbe Besichtigung weiter. Antippen einer Station öffnet diese. Inhaber: nein.

**Autolupe-P2 Ehrliche Urteile** · Problem: „Kaufbar – aber nur mit Abschlag“, „Unauffällig“ trotz fehlender Reifen, Innenraum oder Motor; ernster, unsicherer Verdacht gilt als kaufbar; Warnleuchten, Profil unter 1,6 mm und Tacho-Abweichung fehlen im Urteil.
- Änderung: `Inspection.swift` (Regeln), Texte in 8 Sprachen, Herkunft der Beträge im Bericht nennen.
- Abnahme: Test je Fall; kein Satz sagt „kaufbar“. Inhaber: nein.

**Autolupe-P3 Beispiel ist nie ein echter Befund** · Problem: Beispiel-Ergebnis an jeder Station gleich, geht in Spanne, Vergleich und PDF ein und verbraucht die Gratis-Besichtigung.
- Änderung: `Analysis.swift`, `StationResultView.swift`, `Garage.swift`, `ReportView.swift`.
- Abnahme: Test: Beispiel zählt nicht als Auswertung, ist in Ergebnis, Bericht und PDF beschriftet und gewinnt keinen Vergleich. Inhaber: nein.

**Autolupe-P4 Schlechtes Foto ist kein gutes Ergebnis** · Problem: Meldet die KI „zu dunkel“, zeigt die App „nichts Auffälliges“ und hakt die Station ab.
- Änderung: `StationResultView.swift`, `Garage.swift`. Abnahme: Test: Station bleibt offen, der Foto-Tipp ist sichtbar. Inhaber: nein.

**Autolupe-P5 FIN ohne falschen Verdacht** · Problem: Bei vielen EU-Marken ist Stelle 10 kein Jahr, daraus wird „passt nicht“; „T“ ist 1996 oder 2026; „sind Schilder oder Papiere nicht original“ ist eine Unterstellung; Scan-Knopf verschwindet.
- Änderung: `Vin.swift`, `VinView.swift`, `VinScannerView.swift`, Texte. Abnahme: Tests mit Mercedes, Renault, 1996/2026; Kamera-Hinweis mit Weg in die Einstellungen. Inhaber: nein.

**Autolupe-P6 Preise nur von Apple** · Problem: 6,99 €, 24,99 € und „3 Tage gratis“ stehen fest im Profil. Unbelegt ist auch „3 bis 6 Autos“ auf der Bezahlseite.
- Änderung: `ProfileView.swift`, Texte. Abnahme: ohne Apple-Antwort kein Betrag und kein „gratis testen“. Inhaber: nein.

**Autolupe-P7 Löschen, Teilen, Datenschutz** · Problem: Reste nach „Alles löschen“; einzelnes Auto nicht löschbar; PDF unvollständig und bleibt liegen; Texte sagen, der KI-Dienst speichere nichts, der Kern sagt „kurz vorhalten“.
- Änderung: `Garage.swift`, `CarFormView.swift`, `ReportView.swift`, Texte, `docs/autolupe/*.html`. Abnahme: Test: Ordner nach dem Löschen leer; Rückfrage nennt genau, was gelöscht wird. Inhaber: nur Name und Anschrift des Verantwortlichen.

**Autolupe-P8 Name und Sprache aus einem Guss** · Problem: Zustimmung und Profil sagen „Autolupe“; Kern-Texte bleiben bei anderer App-Sprache in der iPhone-Sprache; „1 Befunde“; Vergleich krönt kaum geprüfte Autos.
- Änderung: `Recipe.swift`, `L10n.swift`, `AutolupeApp.swift`, `ReportsView.swift`, Texte. Abnahme: Test: Kern-Texte in allen 8 Sprachen; Vergleichssieger erst ab 9 Stationen. Inhaber: nein.
