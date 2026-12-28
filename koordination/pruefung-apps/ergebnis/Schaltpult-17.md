# Schaltpult (Zapuno) – Ergebnis 17
- Zweig `claude/fernbedienung-leitbild`, Stand der App **5a82654d4**, dazu die Fotos in **87fbb7f9f** (Vorgänger 9ec2935df). Kern und Proxy nicht geändert.
- **Runde 3 ist grün:** Lauf 52169844491, 237 Tests, 0 Fehler, 1 übersprungen.
- **Voller Fotosatz:** Lauf 52177141553, 224 von 224 Fotos, alle aus demselben Stand. Alle angesehen, siehe unten.
- Die Runden 1 und 2 waren rot mit je einem anderen Test: 52159835765 (Stand 25f694bf9) `testSamsungSchweigtErstNurLangsam`, 52165327803 (Stand 811916604) `testZeigtGemeldeteSender`.
- Intel-Mac. Kern-Tests liefen nicht mit.

T = Test (in Runde 3 grün), F = Foto aus dem neuen Satz.

| Punkt | Stand | Beleg |
|---|---|---|
| **A1** „Passt nicht“ ohne Beleg | umgesetzt | Nur noch mit Modell vom Schild oder aus dem Menü und ohne Widerspruch zwischen System und Steuerung. Sonst „Noch nicht sicher“ mit Suche nach der gelesenen Marke, auch bei `netcast`, `fire_tv`, `none` (`searchBrand`). T `testUrteilNurWennGelesen` |
| **A2** falscher Name nach Lieblingssender, OK, Pause | umgesetzt | Andere Tasten bleiben als offener Druck in der Regel; nur ein anderer Fernseher setzt ganz zurück. T `testLangsamerFernseherHinktNieEinenSenderNach`, jetzt auch mit Lieblingssender, OK und Pause |
| **A3** Samsung vor 2016 | umgesetzt | „Noch nicht sicher“ mit Suche nach Samsung; ohne Baujahr weiter „Passt“. T `testUrteilNurWennGelesen` |
| Datei-Zeitstempel | umgesetzt | `PrivacyInfo.xcprivacy` mit C617.1, in `STORE.md` festgehalten. T `testDatenblattNenntDateiZeitstempel` |
| Foto „Noch nicht sicher“ bei gelesener Marke | umgesetzt | F 30u: „Noch nicht sicher“, Panasonic TX-55JXW834, Suche als Hauptknopf |
| Urteil auf kleinem iPhone mit größter Schrift halb verdeckt (30s, 30t) | umgesetzt | Das Foto steht dort jetzt unter der Antwort. F 30s und 30t: Das Urteil ist ganz zu lesen. In 30t beginnt das Baujahr erst unter dem Rand, dafür muss man wischen |
| Fotolauf bleibt hängen | umgesetzt, Neustart nicht am Mac erprobt | Jeder Aufruf an den Simulator hat eine Frist (60 s). Danach startet er neu und nimmt das Foto noch einmal auf; hängt er zweimal, fehlt das Foto und das Protokoll sagt es. Hier mit einem nachgebauten Hänger geprüft; im neuen Lauf hing der Simulator nicht, der Neustart war also nicht nötig |

## Die zwei roten Tests
- **Samsung:** Der Test nutzte eine echte Leitung zu einem nachgebauten Fernseher. Der zweite Aufbau meldete „nicht erreichbar“ statt „neu koppeln“, vermutlich weil der Mac länger als die erlaubten 2,5 s stockte. Der Test hat jetzt eine nachgebaute Leitung ohne Netz; die Erwartung ist unverändert. Dafür nimmt `SamsungClient` die Leitung wie `LGClient` von außen an; in der App ist es dieselbe wie bisher.
- **Senderwechsel:** Der nachgebaute Fernseher gab eine feste Liste von Antworten aus. War beim zweiten Druck noch eine Nachfrage vom ersten unterwegs, verschob sich die Liste um eine, und der Test wartete vergeblich. Das ist am Quelltext hergeleitet, nicht nachgestellt. Der Fernseher im Test nennt jetzt immer den Sender, der läuft; dieselbe Schwäche in `testSchnellesZappen` ist mit behoben. Erwartungen unverändert.

## Tests gegen einen stockenden Mac (5a82654d4)
Nur Testdateien. Was die App tun soll, prüfen die Tests unverändert. An drei Stellen ist die Prüfung bei der Zeit weiter gefasst, bitte beim Nachprüfen ansehen:
  - `testNichtsGefundenErstNachEinerWeile` misst nur noch, dass die Suche nicht zu früh aufgibt. Wann sie spätestens aufgibt, begrenzt nur noch die allgemeine Wartefrist des Tests.
  - „Sender vor“ darf beim Vergleich schon wieder verschwunden sein (nach 2,8 s gewollt), dafür muss das zuletzt Angesagte stimmen.
  - Zwei Fristen der App sind in Tests länger gestellt: die 0,3 s Bedenkzeit auf 60 s (die echte prüft weiter `testTasteWartetNichtAufDenNamen`) und das späte Nachsehen in `testSchnellesZappenMerktKeinenZwischensender` von 1,5 auf 3 s.
- `testSamsungSchweigtErstNurLangsam` war schon seit Runde 2 ohne Netz und Uhr; daran war nichts mehr zu tun.
- **`ErlaubnisTests`:** Statt fester 0,6 bis 0,7 s warten vier Tests, bis der Fernseher so oft gefragt wurde, wie die App es tut.
- **`FormUndFarbeTests`:** Sechs Tests öffnen eine Sperre selbst oder rechnen ab dem echten Ereignis, statt auf eine geschätzte Zeit zu hoffen.
- `LoeschenTests` und `WirkungTests`: nichts zu ändern.
- **Bewusst belassen, kann bei sehr langem Stocken noch rot werden:** Tests mit echter Leitung zum nachgebauten Fernseher (2,5-s-Frist der App) und solche, deren Zeitgrenze die Erwartung ist (`testOhneHandschlag`, `testFuenfTasten`, `testAbbrechen`, `testTasteWartet`, `testHinweisFuehrtInDieEinstellungen`).

## Fotos
- **Ort:** Commit `87fbb7f9f0482492434dc89ac673ac2f303d221d` auf dem App-Zweig, 224 Dateien `docs/screenshots/Schaltpult-<Nummer>-<Motiv>.jpg`. Es fehlt keines aus `Apps/Schaltpult/screenshots.txt`, unbrauchbar ist keines.
- **Fotografierter Stand:** 5a82654d4. Seitdem hat sich an der App nichts geändert, kein Bild ist überholt.
- **30s, 30t, 30u, 84c, 92e:** wie gewollt. 84c: Der Hinweis „Ändern“ steht anstelle des Knopfes „Prüfen“, nichts wird verdeckt. 92e: „Pause“ steht im dunklen Pult lesbar an ihrem Platz. 87, 87a: Preis und Kaufknopf sichtbar.
- **Unruhige Bilder:** Das Protokoll warnt bei 85 von 224 Fotos, die Ansicht sei nach 15 s noch nicht ruhig gewesen. Auf keinem davon ist eine ungewollte Bewegung zu sehen. Einige zeigen ein Ladezeichen, das sich drehen soll (25a, 27a, 30h, 30l, 30m), aber auch reglose Ansichten sind darunter (etwa 82f, 83). Vermutlich war der Mac zu langsam für zwei gleiche Bilder (im Mittel 33 s je Foto); belegt ist das nicht. So hilft die Warnung beim Aussortieren nicht.
- **Aufgefallen, nicht geändert (Vorschlag für Lauf 18):**
  - 84b: Auf dem kleinsten iPhone mit größter Schrift ragt „Abspielen“ über die rechte Kante der Tasten hinaus, bis etwa 4 Punkte vor den Bildschirmrand. Lesbar, aber eng.
  - 82e: Auf dem kleinsten iPhone liegt der Preis-Hinweis unter der Markenliste erst unter dem Rand; man muss wischen.

## A2 in Zahlen
Eigener Nachbau in Python, je 20.000 Zufallsfolgen mit 8 Schritten, Verzögerung 0,1 bis 5,9 s: richtige und falsche Paare zusammen / Folgen mit einem falschen Namen.

| Ablauf | Lauf 16 | Lauf 17 |
|---|---|---|
| nur „Sender vor“ | 15.298 / 0 | 15.298 / 0 |
| mit Lieblingssendern | 19.555 / 5.491 | 7.757 / **0** |
| mit OK | 14.736 / 1.823 | 8.398 / **0** |
| mit Pause | 14.731 / 11.103 | 13.147 / **0** |

**Preis:** Kurz nach einem Lieblingssender oder OK steht öfter nur „Sender vor“. Nicht enthalten sind Fernseher mit schwankender Verzögerung und Umschalten mit der alten Fernbedienung.

## Geänderte Testerwartungen
- `LoeschenTests`: `webos` mit „unlikely“ ist jetzt `.unsure` statt `.no`. Das System steuert Zapuno, die Auskunft widerspricht sich also. Ebenso `none` mit „likely“.
- Dort verlangte der Test auch, dass bei unsicherem `netcast`, `fire_tv`, `none` keine Marke gesucht wird. Jetzt wird nach der gelesenen Marke gesucht, sonst fehlte der nächste Schritt.

## Offen
- Für Lauf 18 vorgemerkt: B1 bis B4 aus der Nachprüfung (nicht gebaut) und ein Test, der das Schweigen von Samsung wieder über eine echte Leitung prüft.
- Auf dem kleinen iPhone fehlt bei leerer Tafel weiter der Satz „Kreis antippen und Sender eintragen“, weil der Platz fehlt. Die Kreise sagen selbst „Sender wählen“.

## Nicht geprüft
Echte Fernseher, echte KI-Auswertung, VoiceOver, Wischgesten, echter Kauf.
