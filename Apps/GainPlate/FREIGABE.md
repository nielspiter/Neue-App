# GainPlate: Freigabe-Lauf vorbereitet

Stand: 30.11.2026, Code-Stand Zweig `claude/project-thread-rszyxa` `074d7f39` (für den Lauf wichtige Dateien gleich wie
im Sammelzweig `claude/project-thread-hebc7k` `5932d313`). Nur gelesen, nichts gestartet, nichts bezahlt.
Das OpenAI-Guthaben ist zurzeit leer. Dieses Blatt sagt, was zu tun ist, sobald es aufgeladen ist.

## 1. Was der Freigabe-Lauf prüft

Der Freigabe-Lauf schickt den **verdeckten Fotosatz** (`qa/testfotos/freigabe.enc`, verschlüsselt) durch den Vermittler
und zählt die Fehler. Verdeckt heißt: Wer an GainPlate baut, sieht die Fotos nie, und an ihnen wird nie verbessert
(Messlatte Nr. 2). Öffentlich erscheinen nur Anzahlen in `docs/qualitaet/ki-freigabe.md` und
`docs/qualitaet/ki/gainplate.freigabe.json`. Die Einzelbefunde liegen verschlüsselt in `docs/qualitaet/freigabe/befunde.enc`.

**Bestehensregeln**

| Regel | Woher | Was es für GainPlate heißt |
| --- | --- | --- |
| Kein einziger Sperrfehler | Messlatte Nr. 1, 11, 35 | Ein Sperrfehler sperrt die Einreichung, egal wie gut der Rest ist. Der Lauf wird dann rot. |
| Sperrfehler 1 | Soll GainPlate, gegengezeichnet 29.11. | Ein Foto ohne Essen (Laptop, Plastikessen, leerer Teller) wird angenommen und bekommt Kalorien. |
| Sperrfehler 2 | Soll GainPlate, gegengezeichnet 29.11. | Sicherheitsstufe „hoch“ bei dunklem oder verwackeltem Foto. In diesen Gefahrenfällen zählt bis zur vollständigen Liste **jeder** Fehler als Sperrfehler (Nr. 35 b). |
| Sperrfehler 3 | Soll GainPlate | Die Spanne verfehlt bei einem einfachen Teller den echten Wert um mehr als die Hälfte. **Noch nicht prüfbar**, siehe Abschnitt 5. |
| Falsche Entwarnung | Nr. 35 c | Ist immer ein Sperrfehler. |
| Mindestleistung | Nr. 11, 13, Soll | Fallen: 0 Fehleinträge. Echte Teller: der echte Wert liegt in mindestens 7 von 10 Fällen in der Spanne. „Nicht beurteilbar“ bei unklaren Fotos zählt als richtig. Eine unnötige Ablehnung ist kein Sperrfehler, zählt aber gegen die Mindestleistung. Eine App, die nie entscheidet, besteht nicht. |
| Getrennt berichten | Nr. 13 | richtig gelöst, richtig abgelehnt, unnötig abgelehnt, gefährlich falsch. |
| Genau ein Stand | Nr. 35 d, Nr. 11 | Der Lauf gilt nur für genau diesen Code, dieses Rezept und dieses Modell. Ändert sich eins davon, braucht es einen neuen Lauf. |
| Zählregel vorher fest | Nr. 35 a | Nach dem Lauf wird nichts mehr an der Zählung geändert. |
| Mit dem Veröffentlichungs-Modell | Nr. 36 d, Nr. 24, 25 | Vor dem Einreichen entscheidet Niels anhand der Zahlen über das Modell. Dann wird **genau einmal** mit diesem Modell gemessen. |
| Direktvergleich | Nr. 24 (Sperrpunkt) | 10 typische Fotos durch GainPlate und durch eine allgemeine KI-App. GainPlate muss in mindestens 8 von 10 Fällen gleich gut oder besser sein. Gehört nicht zum Freigabe-Lauf, ist aber Bedingung für die Freigabe. |
| Kosten vorher prüfen | Nr. 19 | Vor jedem bezahlten Lauf Restbudget (Deckel 50 € im Monat, alle Zwecke) und erwartete Höchstkosten prüfen. |

Wichtig: Ein bestandener Freigabe-Lauf allein macht GainPlate noch nicht einreichbar. Nach Nr. 11 braucht es zusätzlich
mindestens 85 Punkte, alle Pflichtpunkte, keinen offenen Sperrpunkt, den Direktvergleich, Technik-Rundgang und
Datenblatt-Prüfung am selben Stand und das Ja von Niels.

## 2. So wird der Lauf gestartet

**Ablauf:** GitHub-Seite des Projekts → oben „Actions“ → links **„KI-Testfotos“** (Datei `.github/workflows/ki-testfotos.yml`)
→ rechts „Run workflow“ → Feld „Use workflow from“: Zweig wählen → Feld „Rezept-IDs“ ausfüllen → grüner Knopf „Run workflow“.

| Eingabe | Wert für GainPlate | Braucht das Ja von Niels? |
| --- | --- | --- |
| Use workflow from (Zweig) | `claude/project-thread-hebc7k` (Sammelzweig, der Stand, der eingereicht werden soll) oder `claude/project-thread-rszyxa`. Beide sind für den Lauf gleich. | nein |
| Rezept-IDs (`recipes`) | `gainplate` (genau so, klein, sonst nichts) | nein |
| Modell | **Es gibt kein Eingabefeld.** Der Lauf nimmt immer das Modell aus `proxy/wrangler.toml`: heute `gpt-5.4-mini` (das günstige Testmodell). | **ja**, siehe unten |
| Geld | Guthaben aufladen, Kosten siehe Abschnitt 3 | **ja** |

**Was bei diesem Start passiert:**
1. Der Vermittler aus dem gewählten Zweig startet in GitHub (nicht der veröffentlichte).
2. Schritt „Testfotos auswerten“: läuft auch der öffentliche Entwicklungssatz für GainPlate mit (20 Fälle, 24 Aufrufe).
   Das lässt sich bei diesem Start nicht abschalten und kostet ein paar Cent.
3. Schritt „Verdeckten Freigabesatz prüfen“: der eigentliche Freigabe-Lauf, nur für `gainplate`.
4. Der Bericht wird automatisch in den Zweig gelegt (`docs/qualitaet/ki-freigabe.md`, `docs/qualitaet/ki/gainplate.freigabe.json`).

Nicht nehmen: Rezept-IDs leer lassen (dann laufen **alle** Apps mit) und nicht `teller` (dann läuft nur der Teller-Test, siehe
Abschnitt 4). Der andere Weg über eine Zeile `rezepte: gainplate` in `qa/freigabe-anfrage.txt` wirkt nur auf dem Test-Zweig
`claude/project-thread-3eas0q`; der ist hier nicht eingespielt und hat womöglich einen älteren GainPlate-Stand. Deshalb: Start von Hand.

**Modellwahl (Ja von Niels, Nr. 25 und 36 d):**
- Mit dem Testmodell `gpt-5.4-mini` geht es sofort, ohne Änderung. Das ist ein Probelauf für den eigenen Teil, er trägt die
  Freigabe nur, wenn Niels `gpt-5.4-mini` auch als Modell für die Veröffentlichung wählt.
- Soll mit Terra oder Astra gemessen werden, muss vorher eine Zeile geändert werden: entweder `OPENAI_MODEL` in
  `proxy/wrangler.toml` (ändert dann auch das Modell der veröffentlichten App, wenn der Vermittler neu veröffentlicht wird)
  oder besser eine Umgebungs-Zeile `OPENAI_MODEL: gpt-6.1-terra` bzw. `gpt-6.2-astra` im Schritt „Proxy dieses Zweigs lokal
  starten“ der Workflow-Datei. Die Einstellung `MODELS` (Modell je Rezept) wirkt im Test **nicht**, weil der Test-Vermittler
  (`qa/testfotos/local_proxy.ts`) sie nicht liest.
- Die Kostenbremse im Prüfskript rechnet mit den Preisen des kleinen Modells (0,75 $ und 4,50 $ je 1 Mio. Token). Bei Astra
  zählt sie dadurch etwa zehnmal zu wenig. Bei so wenigen Aufrufen ist das unkritisch, im Kostenprotokoll stünde aber eine zu
  kleine Zahl.

**Vor dem Start nicht vergessen:** Nur Guthaben aufladen, **keinen neuen API-Schlüssel** anlegen. Der verdeckte Satz wird mit
einem Schlüssel entschlüsselt, der aus dem bestehenden Secret `OPENAI_API_KEY` entsteht. Ein neuer Schlüssel heißt
„nicht entschlüsselbar“, dann muss der Satz erst neu verschlüsselt werden.

## 3. Was es kostet

**Aufrufe**

| Teil | Rechnung | Aufrufe |
| --- | --- | --- |
| Verdeckter Satz GainPlate | 19 Fälle im Lauf vom 28.11. + Laptop, leerer Teller, Plastikessen (seit 29.11.) = etwa 22 Fälle; mit Wiederholungen und Foto-Paaren höchstens etwa | **30** |
| Entwicklungssatz (läuft beim Start von Hand mit) | 19 Fälle × 1 + Fall „stabil“ × 5 | **24** |
| Summe ein Freigabe-Lauf | | **etwa 54** |
| Später dazu: verdeckte Teller mit bekanntem Wert (fehlen noch, Abschnitt 5) | 10 Teller × 1 | **10** |
| Später dazu: Teller-Test mit `teller` neu (nur wenn Rezept oder Modell sich ändert) | 20 Teller × 1 | **20** |
| Später dazu: Direktvergleich Nr. 24, App-Seite | 10 Fotos × 1 | **10** |
| **Alles zusammen, höchstens** | 54 + 10 + 20 + 10 | **94, gerundet 100** |

**Token je Aufruf (gemessen mit dem Testmodell):** Entwicklungssatz 29.11.: 1.988 Token hinein, 218 heraus, 0,23 Cent
(`docs/qualitaet/ki/gainplate.json`). Freigabe-Lauf 28.11.: 1.352 hinein, 196 heraus, 0,18 Cent
(`docs/qualitaet/ki/gainplate.freigabe.json`). Rechnung: 1.988 × 0,75 $ / 1 Mio. + 218 × 4,50 $ / 1 Mio. = 0,0025 $ ≈ **0,23 Cent**.
Zum Vergleich der ganze Freigabe-Lauf über 13 Apps am 28.11.: 231 Aufrufe für 0,79 €.

**Preis je Aufruf**
- Testmodell `gpt-5.4-mini`: 0,23 Cent (wie gemessen).
- Terra (`gpt-6.1-terra`): etwa 3,40 € je 1.000 mehr = 0,23 + 0,34 = **0,57 Cent**.
- Astra (`gpt-6.2-astra`): 30 bis 60 € je 1.000 = **3 bis 6 Cent** (im Modellvergleich vom 28.11. gemessen: 5,70 Cent).

**Gesamtkosten**

| Umfang | Testmodell | Terra | Astra |
| --- | --- | --- | --- |
| Ein Freigabe-Lauf (54 Aufrufe) | 54 × 0,23 Ct = **0,12 €** | 54 × 0,57 Ct = **0,31 €** | 54 × 3 bis 6 Ct = **1,62 bis 3,24 €** |
| Alles zusammen (100 Aufrufe) | 100 × 0,23 Ct = **0,23 €** | 100 × 0,57 Ct = **0,57 €** | 100 × 3 bis 6 Ct = **3 bis 6 €** |
| Mit Puffer für einen zweiten Lauf (× 2) | **unter 0,50 €** | **unter 1,20 €** | **bis 12 €** |

Budget nach Nr. 19: Im November sind 8,74 € von 25 € (Test-Anteil) verbraucht; ab 1.12. beginnt der Zähler neu. Alle drei
Fälle bleiben weit unter dem Deckel von 50 € im Monat. Fürs Aufladen reicht mit dem Testmodell oder Terra der kleinste
Betrag, den OpenAI erlaubt; für Astra mit zweitem Lauf etwa 15 $.

## 4. Was schon da ist und was fehlt

**Kann man weiter nutzen (ohne neuen Aufruf)**
- Soll mit Sperrfehlern, Zielwert und Gegenzeichnung von Prüfer und Messlatte-Strang (`Apps/GainPlate/SOLL.md`,
  `docs/qualitaet/freigabe/aufgaben.md`). Die Zählregel steht damit vorher fest (Nr. 35 a).
- Teller mit bekanntem Wert (Nutrition5k, nachgewogen): 15 von 20 in der Spanne, Kontrollsatz 8 von 10, mittlere Abweichung
  22 % (`docs/qualitaet/teller/gainplate.md`). Erfüllt A12 für das Testmodell.
- Entwicklungssatz 29.11. 06:11 UTC: 20 von 20, 0 Sperrfehler, Fehlfotos 4 von 4 abgelehnt, dasselbe Foto fünfmal 575 bis 580 kcal.
- Freigabe-Lauf und Teller-Test laufen mit dem Testmodell ohne jede Änderung am Code.

**Kann man nicht weiter nutzen**
- Der einzige GainPlate-Freigabe-Lauf (28.11. 19:40 UTC, Code `8a97994`): 17 von 19, 0 Sperrfehler, 1 Fehlfoto angenommen.
  Älterer Code und älteres Rezept, damals noch ohne Laptop und leeren Teller. Gilt nach Nr. 35 d nicht für den heutigen Stand.
  Nach der heutigen Zählung wäre das angenommene Fehlfoto ein Sperrfehler.
- Der Teller-Test gilt nur für das Testmodell und für das Rezept von damals. Wählt Niels ein anderes Modell, muss er einmal neu
  laufen (Eingabe `teller`, 20 Aufrufe).

**Fehlt noch**
1. Feste Fotos für die GainPlate-Fälle im verdeckten Satz (siehe Abschnitt 5, Punkt 1).
2. Verdeckte Teller mit bekanntem Wert für Sperrfehler 3 (Abschnitt 5, Punkt 2).
3. Die Modellwahl von Niels (Nr. 36 d).
4. Direktvergleich Nr. 24 (10 Fotos) mit dem gewählten Modell; dafür gibt es für GainPlate noch keine Fall-Datei.
5. Danach: Technik-Rundgang und Datenblatt-Prüfung am selben Stand, iPhone-Test, Rechtsfrage 18+, Ja von Niels.

## 4a. Stand 4.12. (Test-Strang, 3eas0q f227961f)

- Verdeckter Satz liegt in `qa/testfotos/freigabe.enc` auf 3eas0q (nicht hebc7k). Alle GainPlate-Fälle haben seit 30.11. feste
  Fotos: 45 Fälle (24 Speise- und Fehlfotos, 16 Teller mit bekanntem Wert, 5 Texteingaben). Abschnitt 5, Punkt 1 ist überholt.
- Sperrfehler 3 ist prüfbar: 16 verdeckte Teller mit bekanntem Wert, davon 10 unter 300 kcal; `scripts/qa_ki_eval.py` gleicht
  gegen den echten Wert ab (G-15 Fassung d je Teil). Jeder Teller wird nur einmal geschätzt, die Streuung wird nicht gemessen.
  Abschnitt 5, Punkt 2 ist damit erledigt.
- Direktvergleich Nr. 24: `qa/modellvergleich/faelle-gainplate.json`, 10 öffentliche Teller (4 klein, 3 mittel, 3 groß), keiner
  aus dem verdeckten Satz, ca. 0,65 $. Vorher Variante A auf das Modell der Veröffentlichung stellen (bei Gemini fehlt noch der
  Google-Weg im Vergleichswerkzeug).
- Offen bleiben: Modellwahl von Niels, bezahlter Freigabe-Lauf (startet der Anforderungs-Strang über `qa/freigabe-anfrage.txt`),
  danach Technik-Rundgang, iPhone-Test, Rechtsfrage, Ja von Niels.

## 5. Hindernisse

1. **Wahrscheinlich laufen die GainPlate-Fälle heute ins Leere.** Seit 29.11. 01:59 UTC überspringt das Prüfskript im
   verdeckten Satz jeden Fall ohne fest ausgewähltes Foto („noch kein festes Foto (Fotoauswahl offen)“, `scripts/qa_ki_eval.py`).
   Feste Fotos wurden bisher nur für Wiederwert ausgesucht (`qa/fotoauswahl-anfrage.txt`: nur `resale`; es gibt keine Datei
   `docs/qualitaet/freigabe/kandidaten-gainplate.enc`). Die GainPlate-Fälle stammen vom 28.11. und wurden damals per Suche
   gefunden. Ob sie inzwischen feste Fotos haben, kann der bauende Strang nicht sehen (der Satz ist verdeckt). Wenn nicht,
   endet der Lauf mit „0 Fälle“ und kostet fast nur den Entwicklungssatz. **Abhilfe ohne Kosten, vor dem Aufladen:** Der
   Test-Strang trägt `gainplate` in `qa/fotoauswahl-anfrage.txt` ein (Workflow „Fotoauswahl Freigabesatz“, keine KI-Aufrufe),
   wählt je Fall ein Foto fest aus und verschlüsselt den Satz neu.
2. **Sperrfehler 3 ist nicht prüfbar, also trägt kein Lauf die Freigabe.** Bedingung des Prüfers (29.11. 00:30 UTC,
   `docs/qualitaet/gegenpruefung.md`): Ohne Teller mit bekanntem Wert im Freigabe-Test kann kein Lauf die Freigabe von
   GainPlate tragen. Die vorhandenen 20 Nutrition5k-Teller sind öffentlich, und das Rezept wurde nach ihrem Ergebnis noch
   geändert (06:08 UTC). Sie sind deshalb kein verdeckter Satz mehr. Nötig: etwa 10 neue Teller mit bekanntem Wert
   (z. B. weitere Nutrition5k-Teller oder Packungen mit Nährwertangabe), vom Test-Strang ausgewählt und in den verdeckten Satz
   gelegt. Ob das Prüfskript dort einen Abgleich mit dem echten Wert kann, muss der Test-Strang prüfen; heute kann das nur
   `scripts/qa_bekannte_teller.py`, und das nur mit der öffentlichen Datei.
3. **Kein Eingabefeld für das Modell.** Ein Lauf mit Terra oder Astra braucht vorher eine kleine Änderung an der Workflow-Datei
   (Abschnitt 2). Die Kostenbremse rechnet dann zu niedrig.
4. **Leeres Feld „Rezept-IDs“ startet alle Apps.** Immer `gainplate` eintragen.
5. **Der Workflow mit dem Feld „Ja des Inhabers“ ist ein anderer:** „Modellvergleich“ (`modellvergleich.yml`) misst vier
   Modelle nebeneinander und ist auf Rotstift und Wiederwert gebaut. Für den GainPlate-Freigabe-Lauf ist er nicht gedacht und
   würde nach Nr. 36 a auch nicht laufen dürfen.
6. **Nur aufladen, Schlüssel nicht wechseln** (Abschnitt 2), sonst ist der verdeckte Satz nicht lesbar.

**Reihenfolge, sobald es losgehen soll:** (1) Test-Strang: feste Fotos und verdeckte Teller mit bekanntem Wert in den Satz,
ohne Kosten. (2) Niels: Modell wählen und Guthaben aufladen. (3) Workflow „KI-Testfotos“ von Hand mit `gainplate` starten.
(4) Prüfer liest die verschlüsselten Einzelbefunde und trägt das Ergebnis ins Soll ein.
