# Wegbuch (Projekt „fahrtenbuch“)

**Zweck:** Fahrtenbuch auf dem iPhone. Jede Fahrt landet im Eingang und ist mit einem Wisch eingeordnet, bevor die 7-Tage-Frist
abläuft; Änderungen bleiben sichtbar (Prüfsummen-Kette), Monatsbericht als PDF. Leitbild: Driversnote (nur Ablauf, eigenes Aussehen).

| Feld | Wert |
| --- | --- |
| Zielgruppe | Selbständige mit Firmenwagen, Angestellte mit Dienstwagen, Kilometer-Abrechner (DE zuerst) |
| Bundle-ID | `com.nielspiter.wegbuch` |
| Proxy-ID | keine (ohne KI; das Tacho-Foto liest das iPhone selbst) |
| Abos | `wegbuch.premium.yearly` 44,99 € · `wegbuch.premium.monthly` 5,99 € · 7 Tage gratis · kein Wochenabo (Vorschlag, Geld entscheidet der Inhaber) |
| Gratis | 15 neue Fahrten im Monat; Lesen und Export gespeicherter Fahrten immer |
| Aufbau | eigene Seiten: Begrüßung und Bezahlseite (`StartView`, `PlusPage`), eigene Leiste (`WegDock`); Profil aus dem Kern |
| Aussehen | „Die Strecke“: Alle Kilometer sind ein durchgehendes Band, jede Fahrt ein gleich breites Stück, dessen Höhe die Kilometer zeigt. Gelb mit Fragezeichen = Angabe fehlt, Kobalt/Hellblau/Grau = im Buch, leer mit Rand = Kilometer fehlen; Sofia Sans (`Views/WegStyle.swift`, `Views/Strecke.swift`, Regeln in `Road.swift`) |
| Bedienung im Band | Eingang: eine Fahrt groß im Band (Angaben mit Herkunft des Vorschlags, ein Knopf mit der vorgeschlagenen Fahrtart, darunter die beiden anderen); Antippen einer Fahrtart färbt das Stück sofort, beim Eintragen rückt es ins Band. Nachbarstücke tragen ihre Kilometer und öffnen ihre Fahrt. Unterwegs: ein großes Stück mit Startort, „Fahrt beenden“ fest über der Leiste. Die weiteren offenen sind eine Zeile („2 weitere, 37 km“), aufgeklappt einzeln mit „Alle … eintragen“. „Neu“ und erste Fahrt: die freie Straße ist die Startfläche (`RoadStart`). Fahrten: nach Tagen mit Summe (`Rules.dayHeads`), alle gleich breit, höchstens 96 hoch |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL (`werkzeuge/texte.py`), Sprachauswahl unter Mehr |
| Alter / Hinweise | kein Mindestalter; Hinweis „Finanzamt entscheidet“ in Bericht und Hilfe; nie „anerkannt“ |

## Neue Gestaltung zum Testen
Offene Fahrt als Frage (`Sources/Views/Eingangsfrage.swift`, 2.1.2027): klein „Fahrt 1 von 3, heute 08:31 bis 08:50“, groß „13 km Arbeitsweg?“, die Straße, Strecke mit Ständen, „Ja, Arbeitsweg“,
darunter die beiden anderen Fahrtarten, dann die Frist (Warnfarbe und Zeichen ab dem Vortag). Arbeitsweg und Privat tragen eine vollständige Fahrt mit einem Tipp ein (mit „Rückgängig“); geschäftlich
zeigt immer zuerst Anlass und Partner über dem Knopf. Passt keine Regel, heißt es „Wofür war die Fahrt?“ mit drei gleichen Knöpfen. Das Fahrzeug steht oben nur bei mehreren Fahrzeugen oder ohne Stand.
Antippen von „13 km fehlen ›“ erklärt die Lücke und führt zum Nachtragen. Halb abgeschnittene Zeilen rücken unter den ersten Blick (`FrageMass`).

Den Eingang gibt es zusätzlich als Straße mit Auto (`Sources/Views/StrassenBild.swift`, Anordnung und Regeln `Sources/Strasse.swift`): offene Fahrten, Lücke und fertiger Monat,
höchstens sieben Abschnitte, Straße und Auto liegen ganz im Bild (angeschnitten verlor im Blindvergleich). Jeder Abschnitt trägt seine Kilometer: offen gelb mit „?“, eingetragen mit „✓“, sobald beides vorkommt; auch im Dunkeln leuchtend, nie braun. Nur der gewählte ist groß und nennt Start und Ziel; die Stände stehen in der Zeile unter der Strecke. „13 km fehlen“ ist leise: blasse Fläche, dünner Rand. Antippen wählt eine offene Fahrt, eingetragene und Lücken öffnen sich. Die Schilder mit dem Ort
(offene Fahrt, Lücke, fehlende Angabe, unterwegs) hängen mit kurzem Strich am Straßenrand und verdecken weder Rand noch Zahlen. Im fertigen Monat steht am Bild, wie viele letzte Fahrten es zeigt, und unter der Summe stehen die Kilometer je Fahrtart; die Monatswand bleibt unter den Knöpfen.
Kein Strich läuft durch ein fremdes Schild. Unterwegs steht das Auto auf dem laufenden Stück, darunter groß die Zeit. „24 km im Buch“ mit „Rückgängig“ liegt kurz unten über der Frist (steht oben ein Fahrzeug, darüber), damit Frage und Fahrtarten frei bleiben.
Vor der ersten Fahrt ist das große Auto am Anfang der leeren Straße das führende Bild, darunter groß der erste Stand und der Knopf; keine Farblegende, keine Schritte (Frist und Ankommen stehen dort, wo sie gelten: Eingang und „Unterwegs“). Fehlen Angaben, liegt die Fahrt gelb auf der Straße;
fehlt genau eine, steht sie in der Überschrift, darunter zuerst, was fehlt, dann, was schon im Buch steht. Bedienungshilfen-Schriftgrößen: bisheriger Aufbau. Umschalten: Mehr, letzte Zeile unter „Buch“, nur in Testversionen (`LookVariant.swift`,
voreingestellt „Bisher“, `-lookVariant bold`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
Das Auto (`Strassenauto`) ist selbst modelliert und gerechnet, ohne Marke.

## Datenblatt (was das iPhone verlässt)
| Daten | Verlässt das iPhone? |
| --- | --- |
| Fahrten, Kilometerstände, Fahrzeuge, Orte, Arbeitszeiten | nein |
| PDF/CSV | nur, wenn der Nutzer selbst teilt |
| Standort, Bewegung (nur mit Schalter „Fahrten automatisch erkennen“, Abo, Standard aus) | Standortpunkte bleiben auf dem iPhone und werden nach der Fahrt gelöscht; gespeichert werden Start, Ziel, Zeiten, Zeitzone, km und Vermerke (Kilometer ohne Empfang, möglicherweise fehlende Strecke). Für die Adresse gehen Start- und Zielpunkt an Apples Kartendienst (CLGeocoder) |
| Tacho-Foto (Kamera) | nein: Texterkennung auf dem iPhone, das Foto wird nicht gespeichert |
| „Kilometer aus Route“ (nur auf Knopfdruck) | Start- und Zieladresse gehen an Apples Kartendienst |
| Sicherungsdatei | nur, wenn der Nutzer sie selbst teilt (ohne Passwort, enthält alle Fahrten) |
| KI | nicht genutzt |

## Offen
- 1-%-Vergleich: bewusst nicht gebaut (27.12.2026), auch nicht beworben.
- Österreich, Schweiz: keine geprüfte Liste der Pflichtangaben. Die App sagt das unter Mehr → „Pflichtangaben“ und im Bericht.
- Name und Anschrift im Bericht: Entscheidung des Inhabers offen.
- Zeile in `docs/VARIANTEN.md` durch die Steuerung. In `scripts/aktive_apps.txt` seit 24.12.2026 eingetragen.
- Steuerberater-Prüfung der Annahmen (`ANNAHMEN.md`) vor der Veröffentlichung.

## Wünsche an den Kern
- W5: Zahl am Reiter (`TabShell`), heute behelfsweise „Eingang 3“ im Titel.
- `SealedBook.current` entschlüsselt mit Standard-Datumsformat, `encode` nutzt Millisekunden: Apps müssen Zeiten als Zahl speichern (so gelöst).
- Sprachauswahl auch für Kern-Texte (Auftrag 04:40 an den Kern).
