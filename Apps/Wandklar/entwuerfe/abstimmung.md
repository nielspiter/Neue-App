# Wandklar – Design-Abstimmung (SOLL.md Nachträge 17:45 und 18:15)

## Runde 0: App-Chat (Claude, Konto 2), 14.12.2026 ca. 19:30 Wien
Platz 1 je Bildschirm nach Bewertung A–F (bewertung.md): überall Variante 2 (Start „Wandliste mit Kreidekreis“, Prüfen „Prüfprotokoll“,
Menüleiste „Wörter mit Markier-Block“, Verlauf „Wachstumsmaß je Stelle“, Befund „Protokollblatt“, Profil „Wohnungs-Steckbrief“,
Lüften „Lüft-Band des Tages“); Grundstil „Kreidekreis“.

## Prüfer 2: Claude-Unter-Agent, blind (nur Bilder, keine Dateien), 14.12.2026
- Platz 1 je Bildschirm: **auf allen 7 Bildschirmen Variante 2** – gleiche Wahl wie der App-Chat. Summen (von 100): Start 82, Prüfen 87,
  Menüleiste 81, Verlauf 86, Befund 92, Profil 85, Lüften 89. Knapp: Prüfen V5 „Fragen beim Warten“ 86.
- Grundstil: **Kreidekreis** am passendsten; Taupunkt wirkt am generischsten; Feuchtemesser (Grüngrau erinnert an Schimmel) und Fliesenfuge (Rot nah am Alarm) ungünstig.
- Graustufen-Gegenprobe Marktführer ↔ Platz 1: 6 × „klar andere App“; Menüleiste „dieselbe App“, weil das Testbild oben denselben Platzhalter
  zeigte (Prüfbild-Fehler, die Leiste selbst unterscheidet sich). Wird in Runde 2 mit echtem Inhalt neu geprüft.
- KI-Look: **„eher Agentur“**, Rest-Muster: Großbuchstaben-Kleinüberschrift überall, große Zahl als Aufmacher zweimal, Kreidekreis immer gleich (Deko),
  schräge Stempel bei „Fachleute nötig“ verspielt, erhöhte Mitteltaste.
- Verbesserungen (übernommen für Runde 2, alle):
  1. Kleinüberschriften ≥ 12 pt, normale Schreibweise, dunkleres Grau; Stempel bei großer Schrift/langen Sprachen gerade und umbrechend.
  2. Menüleiste mit Symbol + Wort; „Markieren“ → „Neue Stelle“ (Kamera klar).
  3. Stufe nicht nur über Farbe: „Stufe 2 von 3“ mit kleiner Dreier-Treppe in Befund und Liste; bei „Fachleute nötig“ Fachbetrieb + PDF sofort sichtbar; „Sicherheit: mittel“ in einem Satz erklärt.
  4. Start: Knopf „Kontrollfoto Bad jetzt“ im Aufmacher; erster Start mit Raumwahl (aus V4) statt leerer Liste; Kreidekreis nur an der echten Fundstelle.
  5. Prüfprotokoll-Haken nur an echte Zwischenstände koppeln; Maßbalken im Verlauf beschriften.

## Runde 1: Astra (gpt-6.3-astra), blind
Lauf über Konzept-Gegenlesen gestartet 14.12.2026 (anfrage.txt Lauf 39, `frage-design-wandklar-1`, 12 Bilder). Ergebnis: `docs/qualitaet/gegenlesen/frage-design-wandklar-1.md` auf cznay1.

## Runde 2: Entwurf überarbeitet (App-Chat), 14.12.2026
Alle fünf Verbesserungen des blinden Prüfers eingebaut (gen_stile.py, Bilder neu): Kleinüberschriften 12,5 pt in normaler Schreibweise,
Stempel gerade; Leiste mit Symbol + Wort, Mitte „Neue Stelle“; Stufen-Treppe „Stufe n/3“ neben jedem Stempel (lesbar ohne Farbe);
Sicherheit mit Begründungssatz; Start mit Knopf „Kontrollfoto Bad jetzt“; Kreidekreis nur um die Fundstelle; Maßbalken beschriftet
(„Balken = Größe der Stelle, voll = 50 cm“), Datum unter der Größe; Menüleiste-Gegenprobe mit echtem Start-Inhalt.
Offen für den Bau: erster Start mit Raumwahl (V4) statt leerer Liste; Protokoll-Haken nur an echte Zwischenstände (Kern-Ablauf, Kern-Aufgabe).
Astra Runde 1 bewertet noch die Fassung aus Runde 0; Runde 2 an Astra mit den neuen Bildern und den Graustufen-Paaren.

## Runde 1: Astra (gpt-6.3-astra), blind, Ergebnis 14.12.2026 15:19 UTC (0,61 $), Fassung Runde 0
Datei: `docs/qualitaet/gegenlesen/frage-design-wandklar-1.md` (cznay1).
| Bildschirm | Claude (App-Chat + Unter-Agent) | Astra | einig? |
|---|---|---|---|
| Start | V2 Wandliste | V4 Erst der Raum (4,10; V2 2,95) | nein |
| Prüfen | V2 Prüfprotokoll | V5 Fragen beim Warten (3,75; V2 3,60) | nein |
| Menüleiste | V2 Wörter + Block | V4 Reiter oben (3,60; V2 3,40) | nein |
| Verlauf | V2 Wachstumsmaß | V4 Früher und heute (3,60; V2 3,20) | nein |
| Befund | V2 Protokollblatt | V2 (3,75) | **ja** |
| Profil | V2 Steckbrief | V4 Zwei Reiter (3,80; V2 3,50) | nein |
| Lüften | V2 Lüft-Band | V2 (4,00) | **ja** |
| Grundstil | Kreidekreis | Fliesenfuge (Kreidekreis 2.; Farbwelt „zu nah am Marktführer“) | nein |
KI-Look: Astra „Agentur“ (mit Vorbehalt „inszenierte technische Autorität“). Sperrregeln 1–3 bestanden.

### Stellungnahme Claude zu Runde 1 (Grundlage für Runde 2)
Übernommen (Einwände stimmen):
1. Ehrlichkeit Prüfen: Protokoll-Haken waren Schau, „12 × 8 cm“ als gesichert ist falsch → Prüfen wird **V5 + Foto**: „Foto wird ausgewertet“ gut lesbar,
   eine freiwillige Frage mit „Überspringen“, keine vorausgewählte Antwort; Antworten nur, wenn sie wirklich in die Auswertung gehen (Ursachen-Check gibt es schon).
2. Zentimeter ohne Maßstab = Scheingenauigkeit → überall „wirkt größer / gleich / kleiner“ statt cm, cm nur mit Vergleichsgegenstand.
3. Start: „1 Stelle wächst“ widersprach den Daten (Bad und Keller wachsen) → Datenfehler korrigieren; **erster Start = V4 Raumwahl** mit „Ohne Raum fotografieren“ und
   „Foto auswählen“; wiederkehrend = Wandliste mit Knopf „Kontrollfoto Bad jetzt“. Zusammengeführte Variante V6.
4. Verlauf: **Zusammenführen** V4 groß Früher/heute oben mit Stellen-Auswahl „Bad · Fensterlaibung ▾“, darunter kurze Stellenliste (aus V2) ohne cm.
5. Profil: **V4 Zwei Reiter**, einspaltig (2×2-Steckbrief ähnelt Kachelmuster) – übernommen.
6. Befund: Hauptsatz „Die dunklen Flecken könnten Schimmel sein. Am Foto allein lässt sich das nicht sicher feststellen.“ ganz oben, Stempel ungedreht und schwächer,
   zweite Erklärung ohne falsches Ausschlusskriterium („Fehlender Geruch schließt Schimmel nicht aus“), Grenzen in normaler Schrift, Fachbetrieb-Knopf.
7. Grundstil: Blau wie beim Marktführer verschenkt Abstand → Kreidekreis mit **Kreide-Violett #5B3CC4** statt Blau (Gelb bleibt für Markierungen).
Abgelehnt mit Begründung:
- Menüleiste oben (V4): weniger vertraut und einhändig schlechter (Astra sagt das selbst), Kriterium D/F; Hauptaktion „Foto prüfen“ wird stattdessen
  in der unteren Leiste mit Symbol + Wort klar benannt. Die Leiste kommt aus dem gemeinsamen Kern (`shell: .dock`).
- Fliesenfuge: Rot-Magenta als Hauptfarbe liegt nah am Alarm-Rot der Stufe „Fachleute nötig“ (blinder Claude-Prüfer ebenso); Violett löst den Farbabstand ohne diesen Nachteil.

### Nächster Schritt
Entwürfe nach der Stellungnahme überarbeiten (gen_stile.py: V6 je strittigem Bildschirm), Bilder neu, Runde 2 an Astra
(Zeile `design-wandklar-2: docs/qualitaet/gegenlesen/frage-design-wandklar-1.md <stellungnahme.md> <bilder>` → Erwiderungs-Vorlage).
Parallel (Nachtrag 18:35): Astra-eigene Entwürfe `frage-design-wandklar-entwurf-1` (≥ 2 HTML-Varianten je Bildschirm + 1 Grundstil, ohne unsere Entwürfe).

## Runde 2 vorbereitet (App-Chat), 14.12.2026 ca. 17:30 UTC
Nach der Stellungnahme neu: V6 je Start („Wandliste ehrlich + Raumwahl beim ersten Start“), Prüfen („Foto + freiwillige Frage“), Verlauf
(„Früher und heute + Stellenwahl“), Befund („Protokollblatt mit Hauptsatz“); Profil-Empfehlung jetzt V4 Zwei Reiter; Akzent Kreide-Violett #5B3CC4.
Astra-eigene Entwürfe (`frage-design-wandklar-entwurf-1`) und Name (`frage-name-wandklar-1`) eingereiht. Runde 2 der Abstimmung folgt, sobald Astras
Entwürfe da sind: dann alle Entwürfe (unsere V2–V6 + Astras) gemeinsam blind bewerten (Nachtrag 18:35).

## Blindtest nach Design-Standard Nr. 4 (17.12.2026, Claude-Unter-Agent, echte Bildschirmfotos der Testversion 3)

Grundlage: `docs/screenshots/Wandklar-{2-befund,3-start,3-zustimmung,4-stellen,6-lueften,7-profil}.jpg` (Lauf screenshots.yml 17.12. 07:23 UTC).
- (a) leicht, modern, hochwertig wie Cal AI: **ja**
- (b) menschlich oder KI-Standard: **KI-Standard** → nicht bestanden. Begründung: Zustimmungsseite nach Schema (Kachel, drei Karten, zwei Knöpfe),
  Menüleiste mit rundem „+“, gestapelte graue Beschriftungen im Profil; keine eigene Handschrift (Illustration, eigene Formen).
- (c) austauschbar: **nein** (Vorher/jetzt, 14-Tage-Leiste, Lüften-Tag, PDF für Vermieter sind eigen).

Sofort umgesetzt (Commit dieser Runde): Stufen-Schild bricht nicht mehr um („Bal d…“), Entwicklung/Datum/„Foto fällig“ als eine Zeile unter dem Titel
statt enger rechter Spalte, Befund-Beschreibung und Merkmal in den Block „Was ich sehe“ (Heute tun rückt nach oben).
Abgelehnt: „falscher App-Name Murento“ (Murento ist der neue Name). Offen, nur im Kern lösbar: Zustimmungsseite, blauer Kern-Knopf vs. schwarze
App-Knöpfe, „+“-Mittelknopf und seine Beschriftung (Kern-Wunsch). Offen in der App: eigene Handschrift (Kreidekreis-Illustrationen statt
Symbol-Kacheln), Kontrast hellgrauer Texte, Silbentrennung „Außen-wandecke“. Astra-Blindtest steht aus.

Astra-Blindtest 17.12.: eingereiht (`frage-design-murento-blind-1` in anfrage.txt auf cznay1), Lauf 50039268917 ohne Ergebnis – OpenAI-Guthaben leer (bekannte Frage astra-guthaben-1512). Zeile bleibt offen und läuft, sobald wieder Guthaben da ist.

23.12.: Astra-Guthaben wieder da (Antwort des Inhabers zu astra-guthaben-1512, Lauf 51359326811 erfolgreich, aber andere Zeilen zuerst). `frage-design-murento-blind-1` bleibt in der Warteschlange; Ergebnis kommt nach docs/qualitaet/gegenlesen/frage-design-murento-blind-1.md (cznay1). Hinweis: Die Bilder zeigen den Stand vom 17.12.; seit 22.12. gibt es eine neue ruhige Gestaltung (Commit 966fe1b0) – bei Bedarf neue Bildschirmfotos und neue Zeile.
