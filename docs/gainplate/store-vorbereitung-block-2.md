# GainPlate: Store-Vorbereitung Block 2 (ENTWURF, nicht veröffentlicht)

**Stand:** 8.12.2026, Zugang 1 (Dauerlauf GainPlate, Paket GP-0260), Code `claude/project-thread-rszyxa` `92444a54`
(= Sammelzweig `hebc7k` nach PR 517/518 plus Doku).
**Status:** Entwurf. Nichts davon ist in App Store Connect eingetragen oder eingereicht. Entscheidungen von Niels stehen
im Fragebogen (`docs/masterplan/fragebogen/`, Zweig cznay1), nicht hier. Keine Texte, Bilder oder Formulierungen von Cal AI.

Diese Seite fasst drei Teile zusammen und verweist auf die ausführlichen Entwürfe:

1. Store-Texte DE + EN mit Zeichengrenzen → ausführlich in `Apps/GainPlate/docs/store-texte-masterplan-1.md` (GP-0252).
2. **Datenschutz-Angaben für Apple („App-Datenschutz“ in App Store Connect)**: hier neu, aus dem Code belegt.
3. Bildschirmfoto-Liste für den Store → ausführlich in `Apps/GainPlate/docs/store-bilder-plan.md` (GP-0254).

---

## 1. Store-Texte (Kurzfassung)

Grenzen von App Store Connect: Name 30, Untertitel 30, Werbetext 170, Beschreibung 4000, Stichwörter 100 Zeichen.
Gezählt mit Python `len` (Unicode-Zeichen); Stichwörter zusätzlich in Bytes.

| Feld | Deutsch | Englisch |
| --- | --- | --- |
| Name | `{APPNAME}` (Namenswahl offen, höchstens 30) | `{APPNAME}` |
| Untertitel | „Kalorienzähler mit Foto-KI“ (26/30) | „Calorie counter with photo AI“ (29/30) |
| Werbetext | 166/170 | 146/170 |
| Beschreibung | 3845/4000 wie geschrieben; ungünstigster Fall 3913 | 3568/4000; ungünstigster Fall 3638 |
| Stichwörter | siehe Quelldatei | „calories,protein,macros,nutrition,gain weight,muscle,maintain weight,food diary,barcode,tracker“ (95/100, 95 Bytes) |

Platzhalter vor dem Einfügen: `{APPNAME}`, `{TESTTAGE}` (E5), `{PREIS_MONAT}`/`{PREIS_JAHR}` (F9), `{ZIEL_F10}` (leer
lassen, F10), `{CA_HINWEIS}` (F4), `{KI_DIENST}` (Block 2, KI-Modell). Wortlaut, Zählung und Belegtabelle: Quelldatei.

**Seit GP-0252 geändert (8.12.):** GP-0258 blendet bei den Bedienungshilfen-Schriftgrößen die Reihe unter dem Auslöser
aus. Der Satz „diese Wege stehen auch direkt unter dem Auslöser“ stimmt bei normaler Schrift weiter. Bei größter Schrift
stehen sie im Plus-Blatt. Vorschlag: Satz so lassen, weil er für die übliche Schrift gilt und das Store-Bild 2 bei
normaler Schrift entsteht.

## 2. Datenschutz-Angaben für Apple (Entwurf aus dem Code)

### 2.1 Grundlage

- Quelle der Fakten: Datenblatt in `Apps/GainPlate/APP.md` („Datenblatt: was das iPhone verlässt“, zuletzt Zeile für Zeile
  geprüft in GP-0250 am 8.12.2026), Vermittler `proxy/src/index.ts` und `proxy/src/recipes/gainplate.ts`, öffentliche
  Datenschutzseite `docs/gainplate/privacy.html`.
- Apples Begriff „erfasst“ (collected): Daten verlassen das Gerät **und** sind für uns oder Partner länger verfügbar, als
  die Anfrage in Echtzeit braucht. Was nur auf dem iPhone bleibt (Tagebuch, Gewicht, Health, Körperwerte, Fotos im
  Fortschritt, Uhr), wird nicht angegeben.
- **Offene Rechtsfrage (Fragebogen F16, Durchlauf 2):** Ob ein Foto, das unser Vermittler nicht speichert, das der
  KI-Dienst aber nach seinen Vertragsbedingungen kurz vorhalten kann, als „erfasst“ gilt. Der Entwurf unten geht den
  vorsichtigen Weg (Empfehlung zu F16: „alles nennen, vor dem Einreichen rechtlich prüfen lassen“).

### 2.2 Vorschlag je Datenart

Für alle Zeilen gilt: **Zweck nur „App-Funktionalität“**. **Nicht mit der Identität verknüpft** (kein Konto, kein Name,
keine E-Mail; die Geräte-Kennung ist zufällig). **Kein Tracking** (keine Werbung, keine Analyse-Werkzeuge, keine
Weitergabe an Datenhändler; `privacy.html` „Keine Werbung, kein Tracking“).

| Apple-Kategorie (Datentyp) | Was genau | Verlässt das Gerät (Beleg) | Länger verfügbar? | Vorschlag |
| --- | --- | --- | --- | --- |
| Nutzerinhalte › **Fotos oder Videos** | Essensfoto (1–4), neu gerechnet, höchstens 1280 bzw. 2048 Pixel, ohne Ort und Kameradaten | ja, bei jeder Auswertung an Vermittler → KI-Dienst (APP.md Datenblatt, Zeilen „Foto“ und `scan_kind`) | Vermittler: nein. KI-Dienst: laut seinem Vertrag ggf. kurz (im Repo nicht belegt) | **angeben** (vorsichtig, F16) |
| Nutzerinhalte › **Andere Nutzerinhalte** | Beschreibung statt Foto (≤ 200 Zeichen), Beschreibung zum Foto, Ergänzung „Stimmt was nicht?“, Rezepttext (≤ 600), Link zu einem Gericht (≤ 300) | ja, nur wenn der Nutzer etwas eingibt und auswertet (APP.md, fünf Zeilen) | wie oben | **angeben** (vorsichtig, F16) |
| Gesundheit und Fitness › **Fitness** (oder „Gesundheit“) | heute noch offene kcal und Eiweiß, gerundet, nur für den Tipp beim Teller-Foto | ja, bei jeder Teller-Auswertung (APP.md Zeile „Heute noch offene kcal und Eiweiß“) | wie oben | **angeben**, Kategorie rechtlich klären (F16). Alternative ohne Angabe: die zwei Werte nicht mehr senden, das wäre eine Produktentscheidung |
| Suchverlauf | Suchbegriff oder Strichcode-Nummer, Land als Filter | ja, direkt an Open Food Facts; ab 2 Zeichen nach 0,45 s Pause von selbst (APP.md, Zeile „Suchbegriff“; `NewSearchSheet.swift`) | bei Open Food Facts unbekannt (deren Server-Protokolle) | **angeben** (vorsichtig, F16) |
| Kennungen › **Geräte-ID** | zufällige Kennung `X-Device-Id` aus dem Schlüsselbund | ja, an den Vermittler, nur für das Limit von 30 Anfragen je Minute | nein: nicht gespeichert, nicht protokolliert; Cloudflare-Zähler etwa 1 Minute (APP.md) | **nicht angeben**: Zählung in Echtzeit. Hinweis: die Kennung bleibt im Schlüsselbund, auch nach Löschen der App (APP.md, 8.12.) |
| Standort › Ungefährer Standort | IP-Adresse sehen Vermittler und Open Food Facts technisch; Region `DE` nimmt nur der Vermittler an | technisch ja | Vermittler: nein; Open Food Facts: unbekannt | **nicht angeben**: keine Standortbestimmung durch die App. Rechtlich mitprüfen (F16) |
| Käufe › Kaufverlauf | Abos | nur über Apple, wir erhalten keine Zahlungsdaten (`privacy.html` „Käufe“) | – | **nicht angeben** (Apple verarbeitet) |
| Diagnose (Absturzdaten, Leistung) | – | GainPlate enthält keine Analyse- oder Absturz-Werkzeuge (`privacy.html`) | – | **nicht angeben**. Apples eigene Absturzberichte zählen nicht |
| Gesundheit (Apple Health), Körperwerte, Gewicht, Zyklus | Lesen/Schreiben in Health, SwiftData | nein, nur auf dem iPhone (APP.md „Bleibt auf dem Gerät“) | – | **nicht angeben** |
| Kontaktinfos, Finanzinfos, Kontakte, Browserverlauf, Sensible Infos | – | nein | – | **nicht angeben** |

Kurz: **„Erfasste Daten“ = Fotos oder Videos, Andere Nutzerinhalte, Fitness (oder Gesundheit), Suchverlauf.** Alle für
App-Funktionalität, nicht verknüpft, kein Tracking. Ob die vier „erfasst“ sind oder nach Apples Ausnahme für Daten in
Echtzeit entfallen, ist F16.

### 2.3 Vor dem Eintragen prüfen

1. **KI-Dienst für den Start** (`Apps/GainPlate/docs/ki-modell-block-2.md`): Wechselt der Dienst, ändert sich nur
   „An wen“, nicht die Kategorien. Seine Aufbewahrungsfrist gehört in die Rechtsprüfung.
2. **`docs/gainplate/privacy.html` (Stand 6.12.)** gegen die Befunde aus GP-0250 abgleichen:
   - Die Geräte-Kennung bleibt im Schlüsselbund, auch wenn die App gelöscht wird. Die Seite sagt nur „nicht gespeichert“, gemeint ist beim Vermittler.
   - Die Suche fragt in der neuen Oberfläche schon beim Tippen.
   - Die IP-Adresse beim Vermittler wird bisher nur bei Open Food Facts genannt.
   - Die offenen kcal und das Eiweiß beim Teller-Foto werden mitgesendet.
   Textänderungen an der Datenschutzseite nur mit Ja von Niels (F16).
3. **Tiefensensor** (`scene_size`): ab Werk aus. Schaltet Niels ihn ab Werk an, fällt er unter „Andere Nutzerinhalte“
   bzw. „Fotos“ (nur Maß-Text, nie die Tiefenkarte). Die Einordnung ändert sich nicht.
4. **Testprotokoll Tiefe und „Rückmeldungen teilen“:** Beide bleiben auf dem iPhone, bis der Nutzer selbst teilt (Teilen-Blatt).
   Nicht angeben.

## 3. Bildschirmfotos für den Store (Kurzfassung)

Ausführlich mit Startargumenten, Bildtexten DE/EN und Belegen: `Apps/GainPlate/docs/store-bilder-plan.md`.
Vorschlag: 9 Bilder und ein dunkles zum Tauschen. Grundlage sind die Belegfotos aus dem verschlüsselten Satz
(`qa/privat/GainPlate-auswahl-1.enc`, Sichtprüfung bei Zugang 2). „im Satz“ heißt: im Protokoll von Lauf 48175146681 geprüft.
Vier Motive sind nur als Zeile in `screenshots.txt` da. Für sie bräuchte der Fotolauf eine erweiterte Auswahl (Koordinator).

| Nr. | Motiv | Nächstes Belegfoto | Stand |
| --- | --- | --- | --- |
| 1 | Foto-Ergebnis oben | `privat-s2-foto-ergebnis-s2-hell` | im Satz |
| 2 | Kamera aus der Mitte mit Reihe unter dem Auslöser (normale Schrift; bei größter Schrift seit GP-0258 ohne Reihe) | `privat-s2-beleg-2-kamera` | im Satz |
| 3 | Mahlzeit ergänzen (anpassen) | `privat-s2-beleg-4-korrigieren` | im Satz |
| 4 | Heute | `privat-gp0121-heute-neu-hell` | in `screenshots.txt`, **nicht in der heutigen Auswahl** (Lauf 48175146681) |
| 5 | Kalender auf Monat gezoomt | keins | **Startargument fehlt** (`-shotCalendarZoom`) |
| 6 | Fortschritt Soll/Ist | `privat-gp0121-fortschritt-neu-hell` | in `screenshots.txt`, **nicht in der heutigen Auswahl** (Lauf 48175146681); Beispieldaten prüfen |
| 7 | Körperwerte-Karte | keins | **Startargument fehlt** (`-scrollTo body`) |
| 8 | Suche ohne Foto | `privat-s2-suche-s2-hell` | im Satz |
| 9 | Plan nach dem Fragebogen | `privat-gp0152-plan-s2-hell` | in `screenshots.txt`, **nicht in der heutigen Auswahl** (Lauf 48175146681) |
| 10 | Heute dunkel (Tausch) | `privat-gp0121-heute-neu-dunkel` | in `screenshots.txt`, **nicht in der heutigen Auswahl** (Lauf 48175146681) |

Echte Store-Bilder entstehen erst nach dem Ja zu Stufe 2 und `NewSurface.released`, in den Größen von App Store Connect und
ohne „privat-“. Für Bild 5 und 7 fehlt ein Startargument, das wäre ein kleines App-Paket.

## 4. Was an Niels hängt (nur Verweise, keine neuen Fragen)

| Punkt | Wo |
| --- | --- |
| App-Name | Namenswahl (Masterplan) |
| Testzeit, Preise | E5, F9 |
| Abnehmen im Store | F10 (heute: nicht bewerben) |
| „ca.“ in den Zahlen | F4 |
| Datenschutz-Angaben, Rechtsprüfung | F16 (Durchlauf 2) |
| Kurzer Kamera-Satz bei größter Schrift | F17 (Durchlauf 2) |
| KI-Dienst für den Start | Block 2, `ki-modell-block-2.md` |
