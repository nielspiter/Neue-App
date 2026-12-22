# Nachprüfung Lichtprobe (Gradino) · Zweig claude/fotobearbeitung-leitbild

## Lauf 1 · 22.12.2026 · Code 39e97ae7a · CI 50979594191 grün (35 Tests) · Fotos 50983776463
Nachprüfer: frischer Unter-Agent, hat nicht gebaut, kannte weder alte Noten noch Ziel. Die Noten sind nicht ganz blind (Aufgabenliste vor den Bildern geöffnet).
**Ergebnis: nicht bestanden → Lauf 2.**

| Note | vorher | Lauf 1 |
|---|---|---|
| leicht/modern | 7 | 8,5 |
| menschlich statt KI | 7 | 8 |
| eigenständig | 8 | 8,5 |
| Klarheit | 8 | 7,5 |
| Handwerk | 6 | 7,5 |

Verfahrensfehler von mir: Ich habe `aufgaben.md` vor den Bildern geöffnet. Die Noten standen vor dem Quelltext fest, waren aber nicht blind gegenüber den Gestaltungsaufgaben.
**Urteil: nicht freigeben.** Die alten Fehler P1–P8 sind weitgehend behoben. Die Hell/Dunkel-Regel schlägt aber bei guten Fotos ständig falsch an, und „Alles richten“ und die Serie verschlechtern diese Fotos dann.

### 1. Noten
- leicht/modern **8,5**: Weißer Grund, wenige Linien, ein Hauptknopf (2-start-leer, 5-ergebnis).
- menschlich **8**: Kein Karten-Stapel. 1-fragebogen mit Häkchenliste und kleinem Symbol wirkt aber nach Vorlage.
- eigenständig **8,5**: Das Foto in fünf Lichtstufen (2, 4) hat keine andere App in `vergleich/`.
- Klarheit **7,5**: In 3-befund ist „0“ gewählt, obwohl darüber das dunkle Original steht; „0“ bedeutet hier „unser Vorschlag“.
- Handwerk **7,5**: 9-bezahlseite schneidet „Für immer“ an und lässt unten viel tot; 7b ist halb leer; in 8-profil sitzt der Titel anders als auf den übrigen Seiten.

### 2. Gestaltungsaufgaben
1. **3-befund:** Mitte statt „0“ mit „Vorschlag“ beschriften (13 pt, #006F91). Abnahme: Kein „0“ unter einem Bild, das heller ist als das große Foto.
2. **3-befund:** Die gestrichelte Linie liegt in Bildmitte quer über der Person, der echte Horizont etwa 100 pt höher. Linie auf den Horizont legen oder nur 60 pt kurz am Rand zeigen. Abnahme: Linie schneidet die Person nicht.
3. **9-bezahlseite:** Die drei Verweise in eine Zeile (12 pt), Untertitel auf einen Satz kürzen. Abnahme: Alle drei Tarife ohne Scrollen ganz sichtbar.
4. **6-serie:** „12 Fotos · 5 gerichtet · 3 ansehen“ lässt 4 Fotos offen. „4 waren gut“ ergänzen. Abnahme: Zahlen ergeben 12.
5. **7b-archiv-offen:** Untere Hälfte leer, „Teilen“ und „Löschen“ fehlen. Foto mittig, darunter zwei Textknöpfe. Abnahme: Keine leere Hälfte.
6. **8-profil:** Titel auf dieselbe Höhe und denselben 18-pt-Rand wie „Serien“ und „Gradino“. Abnahme: Bilder deckungsgleich.

### 3. Aufgaben
Lauf 50979594191: 35 Tests, 0 Fehler; 31 davon einzeln in tests.txt belegt.
| ID | Urteil | Beleg |
|---|---|---|
| P1 | bestanden | `testHorizontWirdGerade` misst unabhängig von Vision nach, `testWaermerMachtWaermer`; Bild 5 waagrecht. Wärme ist zu schwach, siehe Fehler 5 |
| P2 | Abnahme bestanden, Wirkung durchgefallen | `testZuDunkel…/ZuHellIstNachDemRichtenWeg` nur mit grauen Flächen, siehe Fehler 1 |
| P3 | bestanden | CI-Log: 29 Fotos, 0 Fehlalarme, 0 übersehen. Geeicht und geprüft an denselben Fotos; Verwackeln ohne CI-Test (laut Kommentar in Schaerfe.swift 48 von 58) |
| P4 | bestanden | `testSerieLaesstFarbeOhneSchalter`, Schalter in Bild 15 aus |
| P5 | halb | Entscheidungslogik getestet. Großansicht ohne Bild, Sichern in Fotos nur am Gerät prüfbar |
| P6 | halb | Datum, Ort, P3, Größe, HEIC getestet. Platz neben dem Original nur am Gerät prüfbar; HDR fehlt, siehe Fehler 3 |
| P7 | bestanden, Rest am Gerät | `testLadefehler…`, Bild 13 (künstlich ausgelöst). Flugmodus mit iCloud-Foto offen |
| P8 | halb | App sagt „Wirkt kühl/warm“, `testBlauerHimmel…` grün. Store-Text sagt weiter „Farbstich (zu blau, zu warm)“, Hilfeseite „Farbstich“ |
| D1 | bestanden | Bild 3 |
| D2 | bestanden | Bilder 2 und 4 |
| D3 | bestanden | Bild 2 |
| D4 | bestanden | Bild 6 |
| D5 | bestanden | Bild 5 |

### 4. Fehler, schwerster zuerst
1. **Hell/Dunkel ist ein Fehlalarm-Generator** (Befund.swift:44–60). Jedes Foto wird auf mittleres Grau gezogen. Ich habe die Formel mit den 29 Testfotos des Projekts nachgerechnet: **15 „zu hell“, 2 „zu dunkel“**. Ein weißes Schulheft (demo-rechnen) wird um 2 Stufen dunkler, also grau; Haferbrei auf Weiß ebenso. Der dunkle Barsch wird um 3 Stufen heller. Es gibt keine Obergrenze und keinen Schutz für Lichter. Meine Rechnung sagt für Bild 6 genau „5 gerichtet, 3 ansehen“ voraus; Käfer und Uhr, dort unverändert geladen, werden dabei abgedunkelt. In der Serie geschieht das ohne Blick darauf. *Abnahme:* Test mit den 29 Originalen: höchstens 3 Hell/Dunkel-Befunde, weißes Blatt und Nachtbild ohne Befund, Korrektur begrenzt.
2. **Falscher Horizont bei 5 von 29 Fotos** (CI-Log): Tofu-Pfanne −4,4°, Teller −3,1°, Vase 1,0°, Haare −1,1°, Heft 1,8° (beim Heft strittig). „Alles richten“ kippt und beschneidet sie. Der Test erlaubt 6 Fehlalarme (WirkungTests.swift, `testKaumFalscherHorizont…`), rund 20 %. Mit Fehler 1 zusammen sind **20 von 29** Fotos betroffen. *Abnahme:* Grenze höchstens 1; ab etwa 3° in der Serie „ansehen“ (heute erst über 6°).
3. **HDR und Live-Foto gehen still verloren** (Werkstatt.swift:164, 250). Die Kopie hat 8 Bit und keine HDR-Zusatzdaten, gesichert wird nur ein Standbild. Weder App noch Hilfe noch Store sagen es; versprochen wird „volle Auflösung“. *Abnahme:* HDR erhalten oder vor dem ersten Sichern ein klarer Satz; Hilfe ergänzt.
4. **Teilen gibt den Aufnahmeort mit** (LichtView.swift `richten()`, Werkstatt.swift:195 ff.). Die geteilte Datei enthält GPS, ohne Hinweis oder Wahl; die Datenschutzseite schweigt dazu. Außerdem legt jedes Richten eine Datei in voller Größe im Zwischenspeicher ab, die die App nie löscht, auch nicht bei „Archiv löschen“. *Abnahme:* Geteilte Datei ohne GPS oder mit Schalter; Zwischendateien nach Teilen und Löschen weg.
5. **Wärme und Gesicht sind deutlich zu schwach** (Befund.swift:82, 102, 219, 241). Überschlag: 20 % Blaustich ergibt 600 K, das ändert Blau/Rot nur um etwa 6 %; danach wieder „Wirkt kühl“. Gesicht 3 Stufen im Schatten wird höchstens 1,5 Stufen heller. Der Wärme-Test verlangt nur 0,02. *Abnahme:* Nach dem Richten kein gleicher Befund mehr, für 1,2 / 0,8 und Gesicht 3 Stufen.
6. **„Licht, Farbe, Horizont und Schärfe sind unauffällig“ stimmt oft nicht** (`befund.keiner.text`). Der Satz erscheint auch, wenn nichts messbar war oder das Foto über 12° schief ist. *Abnahme:* „Horizont nicht erkannt“ bzw. neutraler Satz.
7. **Sprachwechsel: Bezahlseite bleibt in der alten Sprache** bis zum Neustart (Recipe.swift `static let paywall`, Kern-Texte), ohne Hinweis. Offenes Foto und Serie dürften beim Wechsel verloren gehen (`.id(language)`). *Abnahme:* Bild der Bezahlseite direkt nach Wechsel auf Französisch oder Hinweis „App neu öffnen“.
8. **Falsches Versprechen im Fragebogen:** „Damit die Beispiele passen“. Die Antwort wird nirgends benutzt (LichtprobeApp.swift `onAnswers: { _ in }`). *Abnahme:* Frage streichen oder nutzen.
9. **Bezahlseiten-Bild irreführend:** „Für immer“ 19,99 € ist billiger als das Jahr mit 24,99 €. Der Wert steht fest im Kern (PaywallView `samples`), der Store-Entwurf nennt 49,99 €. *Abnahme:* Beispielpreis aus der App. Den echten Preis entscheidet der Inhaber.
10. **Kleineres:** Hilfe und Store zitieren „lieber anderes Foto nehmen“, die App sagt „nicht zu retten“. „Gerade gerichtet“ erscheint auch, wenn der Nutzer weiter schief dreht (Werkstatt.swift:84).

**Geprüft und in Ordnung:** Eigenes Profil ohne KI-Block; „keine Fotos hochgeladen“ passt zum Code. „Archiv löschen“ fragt nach. Ohne Antwort von Apple keine erfundenen Preise und gesperrter Kaufknopf. Keine nicht öffentlichen iOS-Felder gefunden. Texte in allen 8 Sprachen vollständig.
**Braucht Inhaber:** Name, Anschrift und E-Mail auf Datenschutz- und Hilfeseite sind noch Platzhalter.

### 5. Nicht prüfbar
- Swift lief hier nicht. Fehler 1 und 5 sind in Python bzw. von Hand nachgerechnet, nicht in der App gemessen.
- Vorgegeben statt gemessen: Horizont 2,5° in 3, 5, 7, 10, 11; Schieflagen und Unschärfe der Serie in 6 und 12; Archiv-Einträge in 7 und 7b.
- Ohne Bild: „Zu hell“, Gesicht, Farbe und Unschärfe im Einzelfoto, Großansicht der Serie, „Nichts zu richten“, Profil ab „Hilfe“, Löschfrage, Bezahlseite ohne Apple-Antwort.
- Nur am Gerät: Fotos-Erlaubnis ablehnen, echtes HDR/Live/RAW, 50 Fotos mit 48 Megapixeln (Speicher), Kauf.
