# Übersetzungen geprüft – Rondaro (Autolupe)

Datum: 18.12.2026

## Was geprüft wurde

Alle 335 Texte in `Resources/<sprache>.lproj/Localizable.strings` für Englisch, Französisch, Spanisch, Italienisch,
Portugiesisch, Niederländisch und Polnisch, jeweils gegen Deutsch (Vorlage) und Englisch (zweite Vorlage). Geprüft wurde:

- Sinn: sagt der Text dasselbe wie der deutsche?
- Auto-Fachwörter: Fahrgestellnummer, Profiltiefe, Spaltmaß, Lack, Rost, Warnleuchten, Kilometerstand, Erstzulassung, Probefahrt, Kaufvertrag
- Anrede: in jeder Sprache durchgehend gleich (siehe unten)
- Platzhalter (`%ld`, `%@`, `%02ld`): gleiche Anzahl, gleiche Art, gleiche Reihenfolge wie im Deutschen
- deutsche oder englische Reste, die nicht übersetzt sind
- kurze Knöpfe und Reiter, die viel länger sind als im Deutschen und abgeschnitten werden könnten
- Schreibweise der Datei: jede Zeile `"schlüssel" = "text";`, keine fehlenden oder doppelten Schlüssel

Ergebnis der Prüfwerkzeuge danach: `scripts/check_strings.py` meldet „Übersetzungen OK“, alle Zeilen sind sauber,
alle Sprachen haben dieselben 335 Schlüssel, alle Platzhalter stimmen.

**Anrede:** Deutsch duzt die Nutzer. Fragen an den Verkäufer stehen bewusst in der Höflichkeitsform („Sie“).
Das ist in allen Sprachen so umgesetzt und durchgehend gleich: Französisch „vous“, Spanisch „tú“, Italienisch „tu“,
Niederländisch „je“, Polnisch „ty“, Portugiesisch (Portugal) die höfliche Form. Die Fragen an den Verkäufer stehen
überall in der Höflichkeitsform (usted, Lei, u, pan/pani, vous). Hier musste nichts geändert werden.

**Platzhalter:** keine Fehler gefunden.

## Anzahl der Korrekturen je Sprache

| Sprache | Korrekturen |
|---|---|
| Englisch | 3 |
| Französisch | 6 |
| Spanisch | 16 |
| Italienisch | 12 |
| Portugiesisch | 3 |
| Niederländisch | 8 |
| Polnisch | 2 |
| **Zusammen** | **50** |

Deutsch wurde nicht geändert.

## Wichtige Korrekturen

| Schlüssel | Sprache | Vorher → Nachher | Grund |
|---|---|---|---|
| cl.papers.1 | it | „il telaio corrisponde all'auto“ → „il numero di telaio corrisponde all'auto“ | „telaio“ allein heißt „Fahrgestell“, nicht „Fahrgestellnummer“ |
| cl.contract.1 | it | „Contratto scritto con telaio, km e prezzo“ → „… con numero di telaio, km e prezzo“ | wie oben: Vertrag „mit Fahrgestell“ ergibt keinen Sinn |
| vin.invalid | it | „nel telaio non ci sono I, O e Q“ → „nel numero di telaio non ci sono I, O e Q“ | wie oben |
| paywall.b.vin, paywall.free, profile.free.text, form.listing, a11y.vin, vin.label | it | „telaio“ → „numero di telaio“ | gleiches Fachwort überall |
| vin.compare.hint | it | „immatricolazione“ → „prima immatricolazione“ | gemeint ist die Erstzulassung |
| form.vin, garage.vin.type, vin.title, a11y.vin, q.welcome.b3, paywall.b.vin, vin.label | es | „VIN“ → „número de bastidor“ | übliches spanisches Wort; beim Scannen stand schon „número de bastidor“ |
| cl.drive, verdict.ok | es | „Prueba“ → „Prueba de conducción“ | „Prueba“ allein heißt nur „Test“, nicht „Probefahrt“ |
| tip.front.1 | es | „Paragolpes: arañazos, …?“ → „Paragolpes: ¿arañazos, …?“ | spanisches Fragezeichen am Anfang fehlte |
| tip.side.2 | es | „Taloneras“ → „Estribos“ | gleiches Wort für den Schweller wie im Beispiel-Befund (demo.8) |
| demo.4.t | es | „lateral trasero izquierdo“ → „aleta trasera izquierda“ | gleiches Wort wie die Station „Seitenteil hinten links“ |
| vin.compare.hint | es | „matriculación“ → „primera matriculación“ | gemeint ist die Erstzulassung |
| garage.lastWalk, garage.newWalk | es | „revisión“ → „vuelta“ | sonst heißt der Rundgang überall „vuelta“ |
| demo.3.r | fr, es, it, pt, nl | „étape / estación / stazione / estação / station 2“ → „poste / punto / punto / ponto / punt 2“ | Station heißt in der App sonst überall so |
| garage.vin.type, vin.title, a11y.vin, vin.label | fr | „le VIN“ → „le numéro VIN“ | gewünschtes Fachwort, passend zu „Scanner le numéro VIN“ |
| garage.newWalk | fr, it, pl | „Nouveau tour du véhicule“ usw. → „Démarrer un nouveau tour“, „Avvia un nuovo giro“, „Rozpocznij nowy obchód“ | Knopf soll wie im Deutschen „starten“ sagen und gleich klingen wie „Rundgang starten“ |
| form.vin | pt | „Número VIN“ → „Número do quadro (VIN)“ | portugiesisches Fachwort, passend zum Scannen („número do quadro“) |
| vin.compare.hint | pt | „matrícula“ → „data da primeira matrícula“ | gemeint ist die Erstzulassung |
| vin.title | nl | „Tik de chassisnummer in“ → „Tik het chassisnummer in“ | Grammatik: es heißt „het nummer“ |
| garage.lastWalk, garage.newWalk | nl | „ronde“ → „rondgang“ | sonst überall „rondgang“ |
| demo.1.t, demo.6.t, demo.4.t, demo.3.t | nl | „voorspatbord rechts“, „zijpaneel“, „Kier“ → „spatbord rechtsvoor“, „achterscherm“, „Naad“ | gleiche Wörter wie bei den Stationen und Tipps |
| cl.contract | pl | „Umowa kupna“ → „Umowa kupna-sprzedaży“ | das ist der übliche polnische Name des Kaufvertrags |
| garage.lastWalk, garage.newWalk | en | „walk-around“ → „walk-round“ | sonst überall „walk-round“ |
| reports.row.range | en | „Room to negotiate €“ → „Leeway €“ | Zeilenname in der Vergleichstabelle, war fast doppelt so lang wie „Spielraum €“ |

## Was gut war (keine Änderung nötig)

- Profiltiefe (profondeur des sculptures, profundidad del dibujo, battistrada, piso, profieldiepte, głębokość bieżnika), Warnleuchten
  (voyants, testigos, spie, luzes de aviso, waarschuwingslampjes, kontrolki), Kilometerstand, TÜV-Entsprechung
  (contrôle technique, ITV, revisione, inspeção, APK, badanie techniczne) stimmen.
- Keine deutschen oder englischen Reste in den Fremdsprachen.
- Die Reiter der Menüleiste sind in allen Sprachen kurz genug.

## Offene Zweifel

1. **Die Vorlagen-Datei ist veraltet.** Die Texte werden laut Kopfzeile von `werkzeuge/texte.py` erzeugt. Diese Datei
   kennt aber den neuen Namen „Rondaro“ noch nicht und es fehlen dort 32 Schlüssel (Scannen, Beispiel-Befunde, Garage).
   Wer `texte.py` jetzt laufen lässt, macht diese Texte und meine Korrekturen kaputt. Ich habe `texte.py` nicht geändert.
   Empfehlung: `texte.py` einmal an die heutigen `.strings` angleichen oder nicht mehr benutzen.
2. **Portugiesisch:** Die Texte sind in der Sprache von Portugal geschrieben (travões, câmara, „número do quadro“).
   Für Brasilien wären andere Wörter üblich (freios, câmera, „número do chassi“). Falls Brasilien wichtig ist, braucht es eine eigene Fassung.
3. **Spanisch „vuelta“ für den Rundgang:** verständlich, klingt aber etwas nach „Runde“. „recorrido“ wäre natürlicher.
   Nicht geändert, weil es an etwa 15 Stellen steht; besser einmal mit einem Muttersprachler entscheiden.
4. **„Test drive“ im Portugiesischen** ist in Portugal geläufig und blieb so. „Teste de condução“ wäre die rein portugiesische Form.
5. **Lange Wörter in Tabellen:** Italienisch „Stabilimento“ (Werk), Portugiesisch „Constatações“ (Befunde) und Niederländisch
   „Waarschuwingslampjes“ (Warnleuchten) sind deutlich länger als im Deutschen. Ob sie abgeschnitten werden, zeigt erst ein Bildschirmfoto.
6. Die Texte wurden von einer KI geprüft, nicht von Muttersprachlern. Vor dem Einreichen lohnt ein kurzer Blick eines Muttersprachlers
   auf Spanisch und Italienisch (dort gab es die meisten Korrekturen).
