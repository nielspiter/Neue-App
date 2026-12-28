# Calendula – warum die App so aussieht und was es sonst noch gab

Stand 19.12.2026 (Prüfung Zugang 2 übernommen, Teil B Ende) · App-Ordner `Apps/Zyklus` · nach dem Entscheidungsweg (Zweig `claude/project-thread-cznay1`, Datei
`koordination/ENTSCHEIDUNGSWEG.md`, Punkte 8–11). Alle Entscheidungen hier hat Claude als Empfehlung getroffen. Niels kann jede davon
anders wählen; dann wird umgebaut. Das Protokoll mit Datum steht in `koordination/entscheidungen/zyklus.md` (gleicher Zweig).

So ist jeder Abschnitt aufgebaut: **Bild der gewählten Fassung · Wozu der Bildschirm da ist · Warum so (mit Beleg) · Annahmen ·
Alternativen (mit Bild und „wann besser“) · Vorbereitet (was sich schnell umstellen lässt).**
Steht bei etwas „Annahme“, gibt es dafür keinen Beleg. Dann ist es eine begründete Vermutung.

Abkürzungen der Belege:
- **Leitbild**: `LEITBILD.md`. Flo ist der Marktführer, die Videos sind im Nachtrag ausgewertet.
- **Recherche**: `recherche/FUNKTIONEN.md`, `recherche/BEWERTUNGEN.md` und `recherche/QUELLEN.md`.
- **Bewertung**: `entwuerfe/bewertung.md` mit zwei Bewertern. **Abstimmung**: `entwuerfe/abstimmung.md` mit Claude und Astra.
- **Blindtest 15.12.**: `entwuerfe/app-fotos/blindtest.md`. **Blindtest 17.12.**: `entwuerfe/app-fotos-v4/blindtest.md`.
  Bei beiden prüfte ein Prüfer ohne Vorwissen.
- **Messlatte**: `docs/MESSLATTE.md` auf cznay1. **Design-Standard**: `koordination/DESIGN_STANDARD.md` auf cznay1.

Wichtiger Hinweis vorab: Der Design-Standard verlangt beim Blindtest das Urteil „ja / menschlich / nein“. Der letzte Blindtest vom 17.12.
ergab „teilweise / eher KI-Standard / nein“. Die gewählte Fassung (Fotos v5) enthält die Korrekturen daraus, ist aber **noch nicht erneut
blind geprüft**. Die Prüfung nach Abschnitt 4 des Standards ist damit **noch nicht bestanden**.

---

## Teil A – die ganze App

### A1 Name: „Calendula“
- **Gewählt:** Calendula. Das ist die Ringelblume. Ihr Name kommt vom lateinischen *calendae*, dem ersten Tag des Monats, und davon
  stammt auch das Wort „Kalender“. Tag 1 ist bei der App der Tag, an dem die Periode beginnt.
- **Warum:**
  - Der Inhaber will einen Namen für alle Länder (SOLL Nr. 15). Der Arbeitsname „Zyklusbuch“ war nur deutsch und fiel deshalb weg.
  - Der Name ist in allen 8 Sprachen bekannt und wird gleich gesprochen (`marke/NAMEN.md`).
  - Die Websuche fand keine App und keine Marke in Klasse 9 mit diesem Namen. Gefunden wurde nur Kosmetik in Klasse 3.
  - Astra hat blind über 6 Namen abgestimmt: **Calendula 20 Punkte**, Kaleno 19, Ritmera 18. Claude hatte Calendula ebenfalls auf
    Platz 1. Daraus wurde die Einigung (`entwuerfe/abstimmung.md`, Abschnitt Name).
- **Annahme:** Name und Marke sind frei. Das ist **nicht rechtlich geprüft**. Die Datenbanken EUIPO, TMview und DPMA ließen sich aus der
  Arbeitsumgebung nicht abfragen (`marke/NAMEN.md`). Die Domain calendula.com ist belegt.
- **Alternativen:**
  - **Kaleno** (Vorschlag von Astra, 19 Punkte): kurz und klingt nach Kalender. Wann besser: wenn Calendula als Marke nicht frei ist.
  - **Prevista** („das Erwartete“): sagt den Nutzen am direktesten. Wann besser: wenn die Vorausschau im Vordergrund stehen soll.
    Dagegen spricht der Anklang an „Prävention“ (Verhütung) und eine Sanitär-Marke von Viega.
  - Ritmera, Ciclara und Orbinota stehen ebenfalls in `marke/NAMEN.md` und `entwuerfe/abstimmung.md`.
- **Vorbereitet:** Der Anzeigename ist eine einzige Zeile in `Sources/Recipe.swift` (`displayName`). In den Texten aller 8 Sprachen kommt
  der Name vor, also müsste man dort suchen und ersetzen. Ordner und Bundle-ID (`com.nielspiter.zyklus`) bleiben in jedem Fall gleich.

### A2 Logo / App-Symbol: das Zykluslineal
![App-Symbol](marke/calendula-icon.png)

- **Geändert 25.12.:** Weiße Blüte (12 Blätter) auf Koralle, dieselbe Form wie in der App. Das vorige Symbol liegt zum
  Zurücktauschen in `docs/altes-symbol/`. Der folgende Text beschreibt frühere Fassungen.

- **Geändert 19.12. (Blindtest v10):** Das Symbol ist jetzt die Ringelblume (14 ovale Blätter in Orange um eine
  tiefbraune Mitte). Begründung unten im Abschnitt „Korrekturen nach Blindtest v10“. Der folgende Text beschreibt die
  frühere Wahl.

- **Gewählt:** Eine weiße Fläche mit einer hellgrauen Leiste. Die Periode ist als Korallenfeld am Anfang gezeichnet, „heute“ als dunkler
  Strich. Das Bild ist dasselbe wie `Resources/…/AppIcon.appiconset/icon.png` und wird von `icon_motif.py` erzeugt.
- **Warum:**
  - Astra hat in der v3-Abstimmung das Zykluslineal als stärkstes eigenes Markenzeichen genannt (`entwuerfe/abstimmung.md`, Runde v3-1).
  - Das Symbol passt zum Design-Standard: hell, flach, eine Akzentfarbe, kein Stempel.
  - Es ist klar anders als Flo (Blüte/Welle), Clue (Kreise) und Natural Cycles (Thermometer) (`marke/LOGO.md`).
- **Annahme:** Das Symbol ist auf dem Home-Bildschirm gut erkennbar. Es gibt keine Graustufen-Probe und keinen Test auf einem echten Gerät.
- **Schwäche (ehrlich):** Auf der Startseite steht inzwischen ein Bogen statt des Lineals (siehe B2). Laut Blindtest 15.12. kommt die
  Blume aus dem Namen nirgends im Symbol vor.
- **Alternativen:**

  | Bild | Variante | Wann besser |
  |---|---|---|
  | ![Logo 3](marke/logo-3.png) | Ringelblume aus 28 Tagesstrichen | Wenn man den Namen „Calendula“ sofort als Blume sehen soll. Das Bild muss dafür in hellen Farben neu gezeichnet werden, denn es entstand im alten, inzwischen verbotenen Stil. |
  | ![Logo 1](marke/logo-1.png) | Tagesstempel „1“ (erster Tag) | Erzählt die Namensgeschichte am klarsten. Stempel sind laut Design-Standard aber verboten, daher nur nach einer Neuzeichnung ohne Stempeloptik. |
  | ![Logo 2](marke/logo-2.png) | Linealband in alten Farben | Ist die Vorstufe des heutigen Symbols. Nur sinnvoll, wenn der Name „Prevista“ gewählt würde. |
- **Vorbereitet:**
  - Die drei Entwürfe liegen als SVG und PNG in `marke/`, jeweils hell, dunkel und in 60 px.
  - Ein neues Symbol braucht einen Lauf von `scripts/make_icon.py` mit einem neuen Motiv. Ein Motiv für die Blume gibt es noch nicht,
    das ist nur ein Entwurf.

### A3 Grundstil und Farbe
![Heute hell](entwuerfe/app-fotos-v5/Zyklus-3-heute.jpg) ![Heute dunkel](entwuerfe/app-fotos-v5/Zyklus-9-heute-dunkel.jpg)

- **Geändert 19.12. (Blindtest v12):** Orange gelblicher (Fläche #E27900, App-Knöpfe #F39320 mit dunkler Schrift,
  Kern-Akzent #B35C00). Begründung unten im Abschnitt „Korrekturen nach Blindtest v12“.
- **Geändert 18.12. (Blindtest v9):** Koralle ist durch Ringelblumen-Orange #E8731C ersetzt (eine Markenfarbe für Handlungen
  und Periode). Begründung und Kontraste unten im Abschnitt „Korrekturen nach Blindtest v9“. Der folgende Text beschreibt
  die frühere Wahl.
- **Gewählt:** „Calendula hell“ nach dem Design-Standard.
  - Grund kühles Hellgrau #F6F7F9, weiße Karten, Systemschrift SF Pro, große Zahlen leicht und gerundet, ein schwarzer Hauptknopf.
  - **Koralle #F2655A** ist die einzige Akzentfarbe. Sie färbt nur Flächen und Markierungen (Periode, Bogen, Schalter). Text in Koralle
    ist dunkler (#B8392F), damit er gut lesbar bleibt.
  - **Himmelblau** #3B8FE8 steht für die fruchtbaren Tage (geschätzt). **Geändert 18.12.:** vorher Türkis; Türkis nutzt Flo für dieselbe Bedeutung (Liste „nie ähnlich“), darum eigene Farbe. Bilder unten zeigen teils noch Türkis.
  - **Ringelblumen-Orange #F5A524** taucht nur klein auf: beim Eisprung-Punkt und beim Symbol für Stimmung.
  - Der Dunkelmodus wird mit gebaut.
- **Warum:**
  - Der Inhaber will ein Design, das „leicht, wie Cal AI, nicht wie KI“ wirkt. Papier-, Stempel- und Creme-Stile sind verboten
    (Design-Standard Abschnitte 1–3).
  - Koralle ist im Stilregister für diese App reserviert.
  - Türkis bekamen die fruchtbaren Tage, weil der Blindtest 15.12. bemängelte, dass sie im Kalender kaum von der Periode zu unterscheiden
    waren („eigene Farbe, z. B. Grün/Türkis“).
  - Das Orange stammt aus dem Blindtest 17.12. („Leitfarbe aus der Ringelblume“). Es ist nur klein eingesetzt, weil der Standard eine
    einzige Akzentfarbe je App vorsieht.
- **Annahmen und Spannungen (ehrlich):**
  - Laut Leitbild, Liste „nie ähnlich“, nutzt Flo Türkis für fruchtbare Tage (deshalb seit 18.12. Himmelblau). Das war ein Risiko für
    die Abgrenzung. Wir halten es für vertretbar, weil Form, Grundfarbe und Aufbau klar anders sind (Blindtest 17.12.: „Flo: nein“).
    Das ist eine **Annahme**.
  - Der Blindtest 17.12. wollte Orange als Hauptfarbe. Das widerspricht der Koralle-Reservierung, deshalb ist Orange nur zweite Farbe.
  - In `APP.md` steht noch die alte Farbzeile („Leinen, Pflaume …“). Sie ist veraltet. Es gilt `Sources/Recipe.swift`.
- **Alternativen:**

  | Bild | Variante | Wann besser |
  |---|---|---|
  | ![v3 Heute a](entwuerfe/v3/bilder/Heute-a.jpg) | v3 „nur Koralle“, ohne Türkis und Orange, mit Lineal statt Bogen | Wenn der Abstand zu Flos Türkis wichtiger ist als die schnelle Unterscheidung „fruchtbar und Periode“. |
  | ![Gesamtbild A1](entwuerfe/bilder/Gesamtbild-A1.jpg) | Leinen, Pflaume, Granat, Salbei (erster Platz 1, 14.12.) | Wärmer. Leinen ist als Grund aber laut Design-Standard verboten, daher nur als Farbidee. |
  | ![Stil Taschenkalender](entwuerfe/v2/bilder/stil-1-Heute.jpg) | Taschenkalender (v2, Papier, Stempelrot) | Beide Bewerter und Astra (Runde 1) setzten ihn auf Rang 1. Ist seit dem Design-Standard 14.12. 23:25 verboten und nur noch zum Vergleich da. |
- **Vorbereitet:**
  - Alle Farben stehen an einer Stelle: `Palette` in `Sources/Recipe.swift`, je mit Wert für hell und dunkel. Alle Schriftgrößen stehen in
    `Typo` in derselben Datei. Ein Farbwechsel heißt also Werte ändern, nicht Bildschirme umbauen.
  - Eine fertige zweite Palette als Schalter gibt es **nicht**.

### A4 Menüleiste
- **Geändert 19.12. (Blindtest v10):** jetzt `classic` ohne Mittelknopf; Eintragen über einen Knopf auf Heute und im
  Kalender. Begründung unten im Abschnitt „Korrekturen nach Blindtest v10“.
- **Geändert 18.12. (Blindtest v9):** jetzt `quiet` (ruhige Leiste, Eintragen als flache Taste in der Mitte). Begründung
  unten im Abschnitt „Korrekturen nach Blindtest v9“. Der folgende Text beschreibt die frühere Wahl.
- **Gewählt:** Eine schwebende Pille mit Heute · Kalender · Verlauf · Ich und rechts daneben ein runder schwarzer „+“-Knopf zum Eintragen.
  Im Kern heißt diese Form `LayoutVariants.shell = .floating`.
- **Warum:**
  - Sie war Platz 1 der Entwürfe (Leiste-A2, `entwuerfe/README.md`).
  - Der Knopf liegt in Daumenhöhe.
  - Die Menüpunkte entsprechen dem Leitbild ohne Gemeinschaft und Partner, weil die Daten auf dem iPhone bleiben.
- **Risiko:** Laut Blindtest 17.12. haben Leichtraum und Haarbild dieselbe Bauform („verrät die gemeinsame Herkunft“). Nach Messlatte A20
  (Apple 4.3) ist das zu beobachten.
- **Alternativen:**
  - ![Leiste A1](entwuerfe/bilder/Leiste-A1.jpg) Plus in der Mitte, wie beim Marktführer. Wann besser: wenn der Abstand zu den
    Schwester-Apps wichtiger ist als der Abstand zu Flo.
  - ![Leiste B1](entwuerfe/bilder/Leiste-B1.jpg) Beschrifteter Eintragen-Knopf in der Mitte. Wann besser: für Nutzerinnen, die ein „+“
    nicht sofort verstehen.
- **Vorbereitet:** Im Kern sind vier Bauformen fertig: `.floating`, `.dock`, `.classic` und `.quiet`. Ein Wechsel ist eine Zeile in
  `Sources/Recipe.swift` (`shell:`). Vorher muss der Abstand zu `docs/VARIANTEN.md` neu geprüft werden.

### A5 Bezahlmodell
- **Gewählt:**
  - **35,99 € im Jahr** mit **7 Tagen gratis testen**, oder **6,99 € im Monat**. Kein Wochenabo.
  - **Gratis bleibt:** eintragen ohne Grenze, Kalender, Vorausschau, Erinnerungen, Bericht der letzten 3 Zyklen und CSV-Export.
  - **Premium enthält:** Muster rund um die Periode (wie oft eine Beschwerde auftritt) und einen Bericht über alle Zyklen.
  - Ein Kaufhinweis kommt erst, wenn man selbst auf Premium tippt. Nach dem Fragebogen geht es direkt zur App, ohne Bezahlseite
    (`entry: .planThenMain`).
- **Warum:**
  - Flo verlangt in den USA 59,99 $ im Jahr und 14,99 $ im Monat. Die DE-Preisliste im Store reicht bis 39,99 €. Clue nimmt etwa
    40 € im Jahr bzw. 39,99 $ (`recherche/FUNKTIONEN.md` Abschnitt 5). Wir liegen darunter. Das ist die Preis-Annahme vom
    14.12. 17:45 in `koordination/entscheidungen/zyklus.md`.
  - Die häufigste Klage über Flo betrifft Abo und Abbuchung, gefolgt von „alles hinter der Bezahlschranke“ (43 niedrige Bewertungen
    ausgewertet, `recherche/BEWERTUNGEN.md`). Deshalb bleibt viel gratis, und der Tag der Abbuchung ist sichtbar.
  - Messlatte A3/A4 verlangt Preis, Testzeit, Abbuchungstag und Schließen-Knopf sichtbar und verbietet ein vorgewähltes Wochenabo.
    Apple-Regel 3.1.2 gilt ebenso.
- **Annahmen:**
  - Der Preis ist eine **Annahme**. Den echten deutschen Flo-Preis konnten wir nicht abrufen, weil der Store gesperrt war.
  - Es gibt keinen Preistest mit Nutzerinnen.
  - Dass Nutzerinnen für „Muster + Bericht über alle Zyklen“ zahlen, ist eine **Annahme**.
- **Alternativen:**
  - **39,99 €/Jahr** (gleich mit Flo DE und Clue). Wann besser: wenn die Messlatten-Prüfung zeigt, dass der Preisvorteil keine
    Rolle spielt.
  - **Einmalkauf** (Premium für immer). Wann besser: für ein reines Tagebuch ohne laufende Kosten (kein Server). Die Messlatte nennt
    Einmalkauf als Option bei seltener Nutzung.
  - **Nur Jahresabo**, ohne Monatsabo. Wann besser: wenn die Seite noch einfacher werden soll.
- **Vorbereitet:**
  - Beträge und Testtage stehen in `Sources/Recipe.swift` (`subscriptions`).
  - Die echten Preise legt App Store Connect fest. Das muss Niels tun.
  - Einen Einmalkauf gibt es im Kern **nicht**.

### A6 Datenweg: nichts verlässt das iPhone
- **Gewählt:**
  - Alle Einträge liegen nur auf dem iPhone, in der App-Datenbank SwiftData.
  - Es gibt keinen Server, keine KI, kein Konto, keine Cloud-Synchronisierung und keine Werbung.
  - Die Daten sind nur in der eigenen Geräte-Sicherung (iCloud-Backup oder Computer) enthalten.
  - Der Bericht (PDF/CSV) verlässt das Gerät nur, wenn die Nutzerin ihn selbst teilt.
  - `PrivacyInfo.xcprivacy`: keine erhobenen Daten. App Store: „Daten werden nicht erfasst“.
- **Warum:**
  - Startauftrag des Inhabers: „alle Gesundheitsdaten nur auf dem iPhone“ (Entscheidung 14.12.).
  - Das größte Misstrauen gegen Flo: Daten gingen 2019 an Facebook, dazu der Vergleich mit der US-Handelsaufsicht FTC
    (Leitbild, `recherche/BEWERTUNGEN.md` „Was nervt“ Nr. 3).
  - Wir können dazu ehrlich sagen: Es gibt nichts, was weitergegeben werden könnte.
- **Annahme:** Die Folge davon nehmen wir in Kauf. Wer ein neues iPhone ohne Geräte-Sicherung einrichtet, verliert die Daten.
  Datenverlust ist zugleich Klage Nr. 4 über Flo.
- **Alternativen:**
  - **iCloud-Sync** (private Apple-Cloud der Nutzerin). Wann besser: wenn Gerätewechsel und iPad wichtiger sind als „nur auf diesem
    iPhone“. Dann ändern sich Datenblatt und Texte in 8 Sprachen.
  - **Apple Health (Zyklusprotokoll) lesen und schreiben**, nur auf dem Gerät. Wann besser: für Nutzerinnen, die schon dort eintragen.
    Ist als „später“ geplant (Leitbild F14).
  - **„Sicherung als Datei“**, die die Nutzerin selbst speichert. Wann besser: gegen Datenverlust ohne Cloud. Ist als später geplant
    (`recherche/FUNKTIONEN.md` Chance 5).
- **Vorbereitet:**
  - Unter Ich gibt es bereits „Sichern und übertragen“ (Hinweis zur Geräte-Sicherung) und „Alle Daten löschen“.
  - iCloud ist **nicht** gebaut. Apple Health: seit 28.12.2026 nur lesen (Periodentage), auf Tipp.

---

## Teil B – je Bildschirm

### B1 Begrüßung (erster Bildschirm des Fragebogens)
![Begrüßung](entwuerfe/app-fotos-v5/Zyklus-1-begruessung-bild.jpg)

- **Nutzerziel:** In 5 Sekunden verstehen, was die App tut, dass die Daten privat bleiben und dass sie nicht zur Verhütung taugt.
  Dann „Weiter“.
- **Warum so:**
  - Name groß oben, darunter der Zyklus-Bogen als Bild und drei kurze Versprechen.
  - „Nicht zur Verhütung geeignet, keine Diagnose“ steht klein über dem Knopf.
  - Blindtest 15.12.: Der Name fehlte, und „nicht zur Verhütung“ stand als „Vorteil“ mit Haken in der Liste. Beides ist behoben.
  - Blindtest 17.12.: Die untere Hälfte war leer, und es fehlte ein Bild. Deshalb steht dort jetzt der Bogen von der Startseite.
  - Messlatte A20 verlangt, dass der eigene Nutzen (privat, Bericht) schon vor der Bezahlseite sichtbar ist.
  - Stiftung Warentest 10/2023 urteilte, Zyklus-Apps seien zur Verhütung „nur selten verlässlich“ (Leitbild).
- **Annahmen:**
  - Drei Versprechen reichen. Ein Test mit Nutzerinnen fehlt.
  - Die Begrüßung ist eine Vorlage aus dem Kern (`.showcase`), deshalb ist der Aufbau nur begrenzt frei. Das Bild ist eigens gezeichnet
    (`bild/begruessung.py`).
- **Alternativen:**

  | Bild | Variante | Wann besser |
  |---|---|---|
  | ![ohne Bild](entwuerfe/app-fotos-v5/Zyklus-1-begruessung.jpg) | Gleich, aber ohne Bogen | Bei kleinen iPhones oder großer Schrift, wenn der Platz knapp wird. |
  | ![erste Fassung](entwuerfe/app-fotos/Zyklus-1-begruessung.jpg) | Erste gebaute Fassung (15.12.) | Ist schlechter, nur zum Vergleich da (Mängel siehe Blindtest 15.12.). |
  | ![Gesamtbild A1](entwuerfe/bilder/Gesamtbild-A1.jpg) | Entwurf mit drei Versprechen auf warmem Grund | Wenn wärmer gewünscht wird. Der Grund müsste dafür hell werden (Design-Standard). |
- **Vorbereitet:** Das Bild ist ein Asset (`Begruessung`, hell und dunkel). Ohne Bild heißt: `imageName` in `Sources/Recipe.swift`
  leeren, eine Zeile. Die Fortschrittsanzeige („1 von 5“) ist im Kern umschaltbar (`onboardingProgress`: `.counter`, `.bar`,
  `.segments`).

### B2 Heute (Startseite)
![Heute](entwuerfe/app-fotos-v5/Zyklus-3-heute.jpg)

- **Nutzerziel:** Mit einem Blick sehen, welcher Zyklustag ist, wann die nächste Periode ungefähr kommt und wann die fruchtbaren Tage
  (geschätzt) sind. Dann eintragen.
- **Warum so:**
  - Der **Zyklus-Bogen** ist das Bild auf dieser Seite. Er zeigt Periode, fruchtbar und Eisprung direkt beschriftet, „24 von ca. 29“
    in der Mitte, darunter „Beginn voraussichtlich 22.–24. Dez.“. Der Blindtest 15.12. nannte eine eigene Grafik, die man in einer Sekunde
    versteht, als wichtigste Maßnahme. Der Blindtest 17.12. sagte: „Die Halbkreis-Anzeige … eigenständig und auf einen Blick lesbar“.
  - **Zeitraum statt eines Tages.** Bei Flo bemängeln Nutzerinnen ungenaue Vorhersagen bei unregelmäßigen Zyklen
    (`recherche/BEWERTUNGEN.md`, Was nervt Nr. 5). Astra verlangte „Zeitraum zuerst“ (Abstimmung v3.1).
  - **„Wie berechnet?“** ist zum Aufklappen statt Erklärsätze (Blindtest 15.12., Punkt 3 „Text radikal kürzen“).
  - **Ein Eintragen-Knopf** („+“ in der Leiste) statt zweien (Blindtest 15.12. und 17.12.).
  - Flo hat einen gefüllten rosa Kreis, wir haben einen offenen Bogen ohne Rosa (Leitbild, Liste „nie ähnlich“). Blindtest 17.12.:
    „Flo: nein“.
- **Annahmen:**
  - Die Vorausschau ist eine reine Kalender-Rechnung: das Mittel der letzten bis zu 6 Zyklen, Eisprung etwa 14 Tage vor der Periode
    (SOLL Nr. 6). Sie ist überall als Schätzung gekennzeichnet.
  - Die fruchtbaren Tage sind sichtbar, weil die Empfehlung „ja“ lautet. Siehe Teil C.
- **Offen im Foto (ehrlich):** Die Zeile „Mi. 16. Dez.“ läuft unten weich unter die Leiste. Das ist gewollt, auf dem Standbild sieht es
  aber abgeschnitten aus (Blindtest 17.12.).
- **Alternativen:**

  | Bild | Variante | Wann besser |
  |---|---|---|
  | ![Lineal](entwuerfe/v3/bilder/Heute-a.jpg) | **Zykluslineal** statt Bogen (Platz 1 bei Astra, v3) | Wenn Symbol und Startseite dasselbe Zeichen tragen sollen. Das Lineal ist laut Astra das stärkste eigene Element, nach dem Blindtest 15.12. aber schwerer lesbar. |
  | ![Lineal gebaut](entwuerfe/app-fotos/Zyklus-3-heute.jpg) | Lineal gebaut, mit Legende (Fassung 15.12.) | Wenn genaue Daten wichtiger sind als ein schnelles Bild. |
  | ![Starttage](entwuerfe/v3/bilder/Heute-b.jpg) | Wochenstreifen und „so oft begann die Periode an diesem Tag“ (v3 b) | Bei unregelmäßigen Zyklen, weil es die Unsicherheit ehrlich zeigt. Laut Blindtest v3 war das auch „eigenständig und sofort verständlich“. |
  | ![Punktring](entwuerfe/bilder/Start-A1.jpg) | Punktring mit Kacheln (erster Platz 1, alter Stil) | Wenn Kacheln wie „Phase heute“ gewünscht sind. Ring und Kacheln sind näher an Flo. |
- **Vorbereitet:**
  - Das Lineal ist als fertiger Baustein im Code (`CycleRibbon` in `Sources/Views/Leicht.swift`) und wird schon im Kalender und im
    Verlauf benutzt. Zurück zum Lineal auf Heute heißt: eine Stelle in `Sources/Views/TodayView.swift` tauschen. Es gibt **keinen Schalter**.
  - Die Variante mit Starttagen (v3 b) gibt es **nur als Entwurf**.
  - Der Dunkelmodus ist fertig (Bild in A3).

### B3 Eintragen (Kernablauf)
![Eintragen](entwuerfe/app-fotos-v5/Zyklus-4-eintragen.jpg)

- **Nutzerziel:** Blutung, Stimmung und Beschwerden eines Tages in wenigen Tipps festhalten.
- **Warum so:**
  - Alle Gruppen stehen als Antippfelder untereinander auf einem Blatt, die Blutung zuerst. Für 3 Symptome braucht man **5 Tipps**,
    bei Flo 5–6 (`recherche/FUNKTIONEN.md` Bedienwege). Der Freigabetest in SOLL Nr. 4 verlangt höchstens 5.
  - **Jede Gruppe hat ein eigenes Symbol und einen eigenen Farbton.** Der Blindtest 15.12. hatte eine „Wand aus grauen Text-Chips“
    bemängelt.
  - **„Nichts gewählt“ heißt nicht erfasst, „keine Blutung“ heißt nein.** So hatte es Astra verlangt (Abstimmung, Einbau Nr. 2).
  - **Kinderwunsch-Felder** (LH-Test, Temperatur) erscheinen nur beim Ziel „Kinderwunsch“.
  - **„Abbrechen“** ist sichtbar (Abstimmung v3.1).
  - Ein Entwurf bleibt beim Wegwischen erhalten.
  - Die Periode selbst startet man noch schneller, mit **1 Tipp** auf „Periode hat heute begonnen“. Flo braucht dafür 3–8 Tipps
    (Video-Auswertung, Leitbild-Nachtrag).
- **Annahme:** Etwa 40 Merkmale in Gruppen reichen. Flo hat über 70.
- **Offen im Foto (ehrlich):** Die beiden Wörter „keine Blutung“ und „nichts davon“ passen nicht zusammen. „Stimmungsschwankungen“ ist
  sehr breit. Der Speichern-Knopf ist grau, solange nichts gewählt ist (Blindtest 17.12.).
- **Alternativen:**

  | Bild | Variante | Wann besser |
  |---|---|---|
  | ![Tropfen + Kacheln](entwuerfe/v3/bilder/Eintragen-b.jpg) | Blutung als Tropfen-Stufen, übrige Angaben als Kacheln (v3 b) | Wenn meist nur die Blutung eingetragen wird. Das Blatt ist kürzer, aber jede Kachel öffnet eine Unterseite, also mehr Tipps. |
  | ![Schritt für Schritt](entwuerfe/bilder/Eintragen-A2.jpg) | Eine Gruppe nach der anderen | Für Einsteigerinnen oder große Schrift. Sehr klar, braucht aber mehr Tipps (Platz 4, `entwuerfe/README.md`). |
  | ![alles auf einer Seite](entwuerfe/bilder/Eintragen-B2.jpg) | Alles dicht auf einem Bildschirm, Chips seitlich wischen | Für geübte Nutzerinnen, die täglich viel eintragen. |
- **Vorbereitet:** Gebaut ist nur die gewählte Fassung. Die Alternativen gibt es **nur als Entwurf**. Gruppen und Merkmale stehen gesammelt
  in `Sources/Models.swift`, also lassen sich Reihenfolge und Auswahl leicht ändern.

### B4 Kalender
![Kalender](entwuerfe/app-fotos-v5/Zyklus-5-kalender.jpg)

- **Nutzerziel:** Den Monat sehen: wann Periode war, wann sie erwartet wird und wann die fruchtbaren Tage sind. Vergangene Perioden
  nachtragen.
- **Warum so:**
  - Ein Monatsraster wie bei Flo (Hilfe-Seite „Checking your cycle predictions“, Leitbild), aber mit eigenen Zeichen:
    - Periode gefüllt,
    - Vorausschau schraffiert,
    - fruchtbar als türkise Fläche,
    - Eisprung als orange Raute,
    - Einträge als Punkt.
  - Gemessene und geschätzte Tage sind **auch ohne Farbe** an der Form unterscheidbar (Astra, Einbau Nr. 1).
  - **Mit Legende.** Flo hat keine (Video-Auswertung). Für Einsteigerinnen ist das ein Vorteil (`recherche/FUNKTIONEN.md` Chance 10).
  - **Monatswechsel mit Pfeilen und Wischen.** Astra lehnte senkrechte Reiter ab.
  - **„Periodentage bearbeiten“** steht als Knopf oben. Der Blindtest 15.12. kritisierte, dass er vorher wie ein roter Fehlerhinweis aussah.
  - Unten zeigt eine Tageskarte das Zykluslineal des gewählten Tages.
  - Astra gab Kalender a 80 Punkte, damit Platz 1 (Abstimmung v3-1).
- **Annahme:** Die Legende mit 5 Einträgen ist nötig. Der Blindtest 17.12. hielt sie für zu lang.
- **Offen im Foto (ehrlich):**
  - Die schraffierte Vorausschau reicht vom 22. bis 27. Dez. Heute sagt aber „Beginn 22.–24.“ und „Dauer Ø 5 Tage“. Gemeint ist
    Unsicherheit plus Dauer, es wirkt aber wie ein Widerspruch (Blindtest 17.12.).
  - Das Datum in der Tageskarte bricht in zwei Zeilen um.
- **Alternativen:**

  | Bild | Variante | Wann besser |
  |---|---|---|
  | ![Zyklen untereinander](entwuerfe/v3/bilder/Kalender-b.jpg) | Umschalter „Monat / Zyklen“, jeder Zyklus eine Zeile ab Tag 1 (v3 b) | Wenn man Zyklen miteinander vergleichen will. Muster springen sofort ins Auge. |
  | ![dunkel mit Tagesliste](entwuerfe/bilder/Kalender-A2.jpg) | Monat/Jahr-Umschalter mit den Einträgen des Tages darunter | Wenn man viel nachliest statt nur zu planen. |
  | ![Bänder](entwuerfe/bilder/Kalender-B2.jpg) | Durchgehende Bänder statt einzelner Tage | Zeiträume sind sofort lesbar. An Zeilenwechseln wird es aber knapp. |
- **Vorbereitet:** Die Zeile mit dem Lineal je Zyklus (`CycleRibbon`) gibt es im Code schon. Eine Ansicht „Zyklen untereinander“ wäre
  ein neuer Reiter darauf. Das ist **nicht gebaut, nur Entwurf**.

### B5 Verlauf
![Verlauf](entwuerfe/app-fotos-v5/Zyklus-6-verlauf.jpg)

- **Nutzerziel:** Sehen, wie regelmäßig der Zyklus ist, und der Frauenärztin einen Bericht mitgeben.
- **Warum so:**
  - Oben steht **„Ø 29 Tage · Spanne 28–30 · 5 abgeschlossene Zyklen“**. Der laufende Zyklus zählt nicht in den Schnitt
    (Astra, Einbau Nr. 4).
  - Darunter ist **jeder Zyklus ein Balken**. Die Länge zeigt die Zykluslänge, der dunkle Teil die Periode (Blindtest 15.12.).
  - Astra hat Verlauf b mit **82 Punkten** auf Platz 1 gesetzt. Der Blindtest v3 sagte „b besser – liest sich auf einen Blick“
    (`entwuerfe/v3/blindtest.md`).
  - **Bericht für die Frauenärztin:** Flo bietet ihn nur mit Premium an, nur bis 6 Zyklen und nur unter iOS (`recherche/FUNKTIONEN.md`
    Chance 4). Bei uns ist der Bericht der letzten 3 Zyklen gratis.
  - Die Häufigkeit von Beschwerden um die Periode ist Premium, angezeigt als „in x von 6 Zyklen“ (Astra: „fehlend ≠ nein“).
- **Annahme:** Die Aussage „Regelmäßig“ fehlt mit Absicht. Bei wenigen Daten wäre sie eine Schlussfolgerung, die wir nicht belegen
  können (Abstimmung Runde 2).
- **Alternativen:**

  | Bild | Variante | Wann besser |
  |---|---|---|
  | ![Tabelle](entwuerfe/v3/bilder/Verlauf-a.jpg) | Tabelle: Beginn, Länge, Periode, Notiz (v3 a, früher Astras Platz 1 als „Kontobuch“) | Wenn genaue Zahlen für die Ärztin wichtiger sind als das Bild. |
  | ![Kurve](entwuerfe/bilder/Verlauf-A2.jpg) | Kurve der Zykluslänge über 12 Monate | Bei vielen Zyklen und für Trends. Die einzelnen Zyklen fehlen dort. |
  | ![Balken v3 b](entwuerfe/v3/bilder/Verlauf-b.jpg) | Entwurf v3 b als Vorlage der gebauten Fassung | Nur zum Vergleich mit dem Bau. |
- **Vorbereitet:** Die **Tabelle ist schon eingebaut**. Ein Tipp auf „Als Tabelle anzeigen“ klappt sie auf (`HistoryLedger` in
  `Sources/Views/HistoryView.swift`). Sie zur Hauptansicht zu machen, ist eine kleine Änderung. Die Kurve gibt es **nur als Entwurf**.

### B6 Ich (Einstellungen)
![Ich](entwuerfe/app-fotos-v5/Zyklus-7-ich.jpg)

- **Nutzerziel:** Das Ziel wechseln (Zyklus oder Kinderwunsch), die üblichen Längen prüfen, Erinnerungen und fruchtbare Tage ein- und
  ausschalten, Sprache, Daten sichern oder löschen, Abo verwalten.
- **Warum so:**
  - Oben steht das Ziel als große Karte. Der Blindtest 15.12. wollte einen „Kopf“ für die reine Liste.
  - Darunter folgen Gruppen wie in den iOS-Einstellungen. Astra hielt „Einstellungen dürfen vertraut sein“ und gab Ich a **83 Punkte**
    (Abstimmung v3-1).
  - **„Berechnet aus 5 Zyklen“ und die eigene Angabe** sind getrennt erkennbar (Astra, Einbau Nr. 5).
  - **„Alle Daten löschen“** steht getrennt und mit Rückfrage abgesichert.
  - Ein ehrlicher Satz zum Datenschutz.
  - Ziel wechseln: bei Flo 3 Tipps und Fragen, bei uns 3 Tipps. Kündigen: bei Flo 5 und mehr Tipps, teils über die Website, bei uns
    3 Tipps über das Apple-Blatt (`recherche/FUNKTIONEN.md` Bedienwege).
- **Offen (ehrlich):** Die Zeile „Periode in 2 Tagen“ mit Schalter liest sich wie eine Meldung statt wie eine Einstellung. Besser wäre
  „2 Tage vor der Periode erinnern“ (Blindtest 17.12.).
- **Alternativen:**

  | Bild | Variante | Wann besser |
  |---|---|---|
  | ![Datenschutz oben](entwuerfe/v3/bilder/Ich-b.jpg) | „Nur auf diesem iPhone“ mit Kennzahlen als Kopf (v3 b) | Wenn Vertrauen das Hauptargument sein soll. |
  | ![Plus/Minus](entwuerfe/bilder/Profil-B1.jpg) | Längen direkt mit Plus/Minus, ohne Unterseiten (erster Platz 1) | Wenn die Längen oft angepasst werden. Sonst wird die Seite unnötig lang. |
  | ![Karteikarte](entwuerfe/v2/bilder/Ich-3.jpg) | Karteikarte ohne Symbole (v2) | Früher Einigung mit Astra. Der Stil ist inzwischen verboten, nur die Ordnung ist übertragbar. |
- **Vorbereitet:** Nur die gewählte Fassung ist gebaut. Die Datenschutz-Karte (v3 b) gibt es **nur als Entwurf**. Ihr Inhalt steht aber
  schon als Satz unten auf der Seite.

### B7 Bezahlseite
![Bezahlseite](entwuerfe/app-fotos-v5/Zyklus-8-bezahlseite.jpg)

- **Nutzerziel:** Klar sehen, was Premium bringt, was es kostet, wann zum ersten Mal abgebucht wird und was gratis bleibt. Dann ohne
  Druck entscheiden.
- **Warum so:**
  - Die ruhige Variante (`paywall: .calm`) hat keinen Farbverlauf.
  - Oben steht „Eintragen, Kalender und Vorausschau bleiben gratis“, dazu der Abbuchungstag (24. Dezember 2026) und Kündigen
    jederzeit.
  - Das Jahresabo ist vorgewählt, es gibt kein Wochenabo.
  - Das entspricht Messlatte A3/A4 und Apple 3.1.2. Es ist zugleich die Antwort auf Klage Nr. 1 und Nr. 2 über Flo
    (Abo-Ärger und Bezahlschranke, `recherche/BEWERTUNGEN.md`).
  - Flo zeigt Sterne, durchgestrichene Preise und ein Familien-Abo als Preisanker (`recherche/FUNKTIONEN.md` Abschnitt 3). Wir machen
    das bewusst nicht.
- **Annahme:** Die Bezahlseite erscheint nur, wenn die Nutzerin selbst etwas mit Premium antippt, also nie beim Öffnen.
- **Offen (ehrlich):**
  - Im Fußtext steht „Beispielpreise, nur für Bildschirmfotos.“ Das kommt aus dem Kern und erscheint nur in der Testfassung für
    Bildschirmfotos, nie in der App aus dem App Store. Für Store-Fotos muss der Satz trotzdem weg (Teil C).
  - Das Kopfsymbol (SF Symbol `camera.macro`) zeigt eine **Tulpe**, keine Ringelblume (Blindtest 17.12.).
  - „Günstiger pro Monat“ nennt keine Zahl.
  - Der Probezeit-Hinweis steht zweimal.
- **Alternativen** (Kern-Varianten, Beispielbilder aus Schwester-Apps):

  | Bild | Variante | Wann besser |
  |---|---|---|
  | ![Zeitleiste](../../docs/screenshots/Bauchgefuehl-8-bezahlseite.jpg) | `.timeline`: Vorteile als Liste und Zeitleiste der Testwoche | Wenn die Angst vor einer vergessenen Abbuchung im Vordergrund steht. |
  | ![Vergleich](../../docs/screenshots/Fangbuch-8-bezahlseite.jpg) | `.comparison`: Tabelle Gratis gegen Premium | Wenn „was bleibt gratis“ noch deutlicher werden soll. Passt zu unserem Versprechen. |
  | ![Spotlight](../../docs/screenshots/Farbsaison-7-bezahlseite.jpg) | `.spotlight`: farbiger Kopf und Kacheln | Wenn mehr Verkaufswirkung gewünscht ist. Wirkt lauter und weniger zu „ruhig, ehrlich“. |
- **Vorbereitet:**
  - Alle vier Varianten sind im Kern fertig. Ein Wechsel ist eine Zeile in `Sources/Recipe.swift` (`paywall:`).
  - Vorher den Abstand in `docs/VARIANTEN.md` prüfen: `.calm` nutzen auch GainPlate und Wiederwert.
  - Vorteile und Symbol stehen in `AppRecipe.paywall`, dieselbe Datei.

### Korrekturen nach Blindtest v6 (18.12.)

Quelle: `entwuerfe/app-fotos-v6/blindtest.md`. Noch nicht neu fotografiert.

- **Eine Vorhersage für alle Bildschirme.** Vorher stand auf Heute „23.–25. Dez.“ und „in 6 Tagen“ (= 24.), im Kalender „ca. 24. Dez.“. Außerdem war die Periode im Kalender 6 Tage lang, obwohl die Dauer im Schnitt 5 Tage ist. Jetzt rechnen Heute, Bogen, Kalender, Zeitleiste und „Was kommt“ alle mit `NextPeriod` (`Sources/Ruler.swift`). Der Beginn ist der erwartete Tag, die Periode dauert so viele Tage wie im Schnitt (24.–28. Dez. = 5 Tage), und „in X Tagen“ zählt bis zu genau diesem Tag. Die Spanne 23.–25. Dez. erscheint nur noch als Text („Spanne …“) und wird nicht mehr gezeichnet. Ein Test dazu: `testNextPeriodIsOneSourceForAllScreens`.
- **Heute mit weniger Text.** Im Bogen stehen nur noch die Zahl und „von ca. 29“. Darunter folgen eine Hauptzeile („Periode in 6 Tagen · ca. 24. Dez.“) und eine kleine Zeile („Spanne 23.–25. Dez. · Dauer Ø 5 Tage“). Vorher waren es 7 Zeilen. Keine Angabe ist weggefallen, auch „Wie berechnet?“ ist noch da.
- **Koralle ist die einzige Handlungsfarbe.** Weiter, „+“, der gewählte Reiter, die Hauptknöpfe und die gewählten Felder (auch „Mein Ziel“) sind jetzt Koralle statt Schwarz. Diese Knopf-Koralle `Palette.action` ist hell #C9463C, damit weiße Schrift 4,8:1 Kontrast erreicht. Dunkel ist sie #F2655A. Orange ist ganz gestrichen. Der Eisprung ist jetzt ein dunkelblauer Punkt bzw. eine dunkelblaue Raute im Ton der fruchtbaren Tage (`Palette.ovulation`), auch im Begrüßungsbild. Es bleiben drei Farben: Koralle, Blau und Neutral.
- **Dunkelmodus.** Das Abzeichen „Zyklustag“ ist jetzt hell und dunkel gleich blass getönt. Die nächste Periode auf dem Bogen ist ein hohles Stück mit Korallen-Rand wie das umrandete Band im Kalender. Vorher war sie eine halbdurchsichtige Koralle und wirkte im Dunkeln schlammbraun.
- **Eintragen.** Die Leiste ist jetzt wie üblich aufgebaut: „Abbrechen“ links, „Speichern (n)“ rechts in Koralle. Ohne Angaben ist „Speichern“ im üblichen Grau ausgegraut und bleibt lesbar. Der graue Knopf unten ist entfallen. Die Symbole der Gruppen stehen ohne getönten Kreis in der Farbe der Gruppe. „Körper & Schmerzen“ hat jetzt ein Linien-Symbol wie die anderen Gruppen.
- **Ich.** „Mein Ziel“ zeigt das Symbol ohne Kreis und darunter zwei gleich breite Felder nebeneinander.
- **Abstand unten.** Am Ende von Heute, Kalender, Verlauf und Ich bleiben jetzt einheitlich 48 pt frei (`Leicht.pageBottom`), zusätzlich zum Platz für die Menüleiste. So endet die letzte Karte über der Leiste.
- **Offen** (Maßnahmen 2 und 3, Rest): Der Bogen sitzt noch nicht ohne Karte auf dem Grund. Verlauf und Ich haben noch Karten. Die Menüleiste unterscheidet sich noch nicht von Leichtraum. Außerdem offen: die Beschriftung im Begrüßungsbild und die Bezahlseite (Beispielpreis-Zeile kommt aus dem Kern).

### Korrekturen nach Blindtest v7 (18.12.)

Quelle: `entwuerfe/app-fotos-v7/blindtest.md`. Noch nicht neu fotografiert.

- **Nichts scheint mehr unter der Menüleiste durch.** Der Kern hält unter jeder Seite Platz für die schwebende Leiste frei
  (`safeAreaInset` in `TabShell`: Höhe der Leiste plus 20 pt Ausblendung). Der Inhalt lief aber dahinter weiter und schimmerte
  durch die halb durchsichtige Ausblendung (Heute: grauer Text; Kalender: halbe Tageskarte; Verlauf: „Beschwerden rund um die
  Periode“; Ich: „Pille täglich“). Jetzt endet der scrollende Inhalt auf Heute, Kalender, Verlauf und Ich weich am Rand dieses
  freien Platzes (`fadesAboveTabBar()` in `Leicht.swift`, 28 pt Ausblendung). Was weiter unten steht, erscheint erst beim
  Scrollen. Ob die Leiste jetzt sauber über leerem Grund steht, zeigt erst der nächste Fotolauf. Der Kalender ist außerdem
  kompakter (Zeile 58 statt 64 pt).
- **Verlauf: ein Maßstab für alle Balken.** „läuft · 24“ stand in der Zahlenspalte und war breiter als „29“. Dadurch war der
  Balken des laufenden Zyklus kürzer. Jetzt haben alle Zeilen dieselbe Spaltenbreite. „läuft“ steht klein unter dem Datum,
  rechts nur „24“. Die Achse beginnt bei 20 Tagen statt bei 0, unter den Balken steht „ab 20“ und das Achsenende. So sind 28,
  29 und 30 Tage sichtbar verschieden: je Tag 7,7 % der Breite, vorher etwa 2,9 %. Der Punkt am Balkenende bedeutet: Hier
  begann die nächste Periode. Die Periodenlänge steht in der Tabelle, nicht mehr im Balken. Sie läge auf der verkürzten
  Achse links außerhalb. Tests: `testCycleBarAxisSeparatesSimilarLengths`, `testCycleBarsScaleAndGap`.
- **Heute: der Zyklustag steht nur einmal.** Das Abzeichen „Zyklustag 24“ oben ist entfallen. Im Bogen steht jetzt
  „Zyklustag / 24 / von ca. 29“. Damit ist auch der knappe Kontrast des Abzeichens im Dunkelmodus weg.
- **Heute-Punkt genau bei 24/29.** Der Bogen ist jetzt genau ein Zyklus (Tag 1 bis Ø-Länge, bei Verspätung bis heute). Der
  Punkt steht bei Tag ÷ Länge, also 83 % statt 69 %. Vorher reichte der Bogen bis zum Ende der nächsten Periode
  (34 Tage). Die nächste Periode ist jetzt das runde, hohle Ende rechts mit Korallen-Rand und der Beschriftung „nächste
  Periode“ (`ArcDays` in `Sources/Ruler.swift`, Tests `testArcPlacesTodayAtDayOverCycleLength`, `testArcGrowsWhenLate`).
- **„wie Eiweiß“ mit Etikett.** Überall außerhalb des Eintragen-Blatts steht „Ausfluss: wie Eiweiß“ (auch „klebrig“,
  „cremig“, „wässrig“): auf Heute, im Kalender, im Verlauf, im Bericht und in der Tabelle (`Symptom.standaloneTitle`). Im
  Eintragen-Blatt steht die Überschrift „Ausfluss“ ohnehin darüber.
- **Begrüßungsbild.** Alle Bogenstücke haben runde Enden. Das rechte Ende ist kein eckiges leeres Rechteck mehr, sondern
  rund und hohl wie in der App. Der Bogen zeigt wie auf Heute genau einen Zyklus (`bild/begruessung.py`, beide Bilder neu
  erzeugt).
- **Kalender.**
  - Die Legende zeigt nur, was im gezeigten Monat vorkommt (`CalendarLegend`, Test
    `testCalendarLegendOnlyListsKindsInMonth`).
  - Alle Zeiträume sind jetzt Bänder unter der Ziffer: gefüllt = Periode, gestreift = erwartet, schmal himmelblau = fruchtbar,
    Raute = Eisprung. Die blaue Fläche hinter den Ziffern ist entfallen.
  - **Der 3. Januar war kein Rechenfehler.** Dort beginnt das nächste fruchtbare Fenster: 24. Dez. + 15 Tage = Eisprung
    8. Jan., Fenster 3.–9. Jan. Weil der Kalender am Monatsende nur diesen einen Tag des Fensters zeigte, wirkte es wie ein
    Zufallsfeld. Tage des Nachbarmonats zeigen jetzt nur die Ziffer und keine Markierung. Die Bänder enden am Monatsrand.
- **Ich.** Die Ziel-Felder heißen kurz „Zyklus“ und „Kinderwunsch“. Sie haben je eine Zeile, keinen Haken, sind gleich hoch
  und verkleinern zu lange Wörter leicht. „2 Tage vor der Periode erinnern“ heißt jetzt „2 Tage vor der Periode“, die
  Überschrift sagt schon „Erinnerungen“. Damit bricht der Text nicht mehr um und der Schalter steht mittig.
- **Eintragen.** „Speichern (n)“ ist ein gefüllter Korallen-Knopf, sobald etwas gewählt ist. Ohne Angaben steht „Speichern“
  in Nebentext-Grau (4,5:1) statt im blassen System-Grau und tut nichts. „Körper & Schmerzen“ hat jetzt einen Körperumriss
  (`figure.stand`) statt des Herzens mit Blitz.
- **Bezahlseite (nur was die App steuern kann).** Der Knopf heißt jetzt „7 Tage gratis testen“ wie die Tarif-Karte, vorher
  „kostenlos“. In allen App-Texten steht nur „gratis“. Die Zeile über dem Knopf nennt den Abbuchungstag nicht mehr („Die
  ersten 7 Tage kosten nichts.“). Er steht nur noch einmal, im Kleingedruckten unter dem Knopf (eigene Texte für
  `paywall.cta.trial` und `paywall.calm.charge` in `Recipe.swift`).
- **Eigene Schrift für Titel und große Zahlen: Serife (New York, `design: .serif`).** Das gilt für die Seitentitel, die
  Kartentitel, die Zahl im Bogen, „Ø 29“ und die Temperatur (`Typo` in `Recipe.swift`). Gewählt wurde Serife, nicht
  Rounded:
  - Rounded liegt nah an Flo und an Leichtraum, das dieselbe Menüleiste hat und Rounded nutzt.
  - Die Serife wirkt wie ein gedrucktes Tagebuch und passt zum Pflanzennamen.
  - Sie kostet nichts und wächst mit der Schriftgröße.
  Koralle bleibt die einzige Handlungsfarbe.
- **Menüleiste: nicht gewechselt.** Im Kern gibt es vier Ausführungen: `dock`, `floating`, `classic` und `quiet`. In der
  gültigen `docs/VARIANTEN.md` (Stand `cznay1`) hat Calendula keine Zeile, also auch keine zugeteilte Menüleiste. `floating`
  nutzen dort mehrere Apps, darunter Leichtraum, `quiet` nutzen GainPlate und Mitklage. Ein Wechsel ist ohne Zuteilung nicht
  erlaubt. Calendula braucht zuerst eine eigene Zeile in `VARIANTEN.md` (Strang „Apps zum Branchenführer optimieren“).
- **Offen, nur im Kern lösbar:**
  - Monatspreis und Ersparnis beim Jahresabo (35,99 € ÷ 12 = 3,00 €, 57 % unter 6,99 €). Der Kern zeigt nur „Günstiger pro
    Monat“ bzw. einen Wochenpreis und hat keinen Platzhalter für den Monatspreis.
  - Ein eigenes Bild statt des Symbols oben auf der Bezahlseite. `PaywallContent` nimmt nur ein SF-Symbol.
  - Leerraum unten auf der Bezahlseite.
  - Leerfeld zwischen Karte und Hinweis auf der Begrüßung.
  - Beschriftung des Begrüßungsbilds. Text im Bild wäre nicht übersetzbar; dafür bräuchte die Begrüßung im Kern
    Beschriftungen neben dem Bild.
  - Serife auch für die Titel der Kern-Seiten (Begrüßung, Bezahlseite). `Theme.fontDesign` gilt im Kern für allen Text,
    nicht nur für Titel.
  - Die Zeile „Beispielpreise, nur für Bildschirmfotos.“.

### Korrekturen nach Blindtest v9 (18.12.)

Quelle: `entwuerfe/app-fotos-v9/blindtest.md`. Noch nicht neu fotografiert.

- **Eigene Farbe aus dem Namen: Ringelblumen-Orange statt Koralle.**
  - **Gewählt:** Ein warmes Orange für Handlungen **und** Periode, kein zweites Rot mehr. Fläche (Periode, Bogen,
    Kalender-Streifen, Legende, Schalter, Punkte im Verlauf) #E8731C, dunkel #F07F2A. Knöpfe hell #B4520E mit weißer Schrift
    (5,1 : 1), dunkel #F28A2E mit dunkler Schrift (7,9 : 1). Text in Orange hell #A34A0B (auf Weiß 5,9 : 1, auf Grund 5,5 : 1,
    auf Tönung 5,3 : 1), dunkel #F59A4A (auf Karte 8,2 : 1). Die Fläche erreicht auf Weiß 3,0 : 1 und ist deshalb nie Schrift.
    Alle Werte und Kontraste stehen in `Palette` (`Sources/Recipe.swift`), im Code heißt die Farbe jetzt `marigold`
    (vorher `coral`). Begrüßungsbild (`bild/begruessung.py`, beide Bilder neu erzeugt) und `AccentColor` ziehen mit.
    Himmelblau für die fruchtbaren Tage bleibt.
  - **Warum:** Laut Blindtest war das Ziegelrot der Knöpfe praktisch das Rot von Rotstift (zusammen mit der Serife wirkten
    beide Apps wie eine Familie). Außerdem liefen Ziegelrot (Knöpfe) und Korallrot (Schalter, Bogen) nebeneinander. Der Name
    Calendula (Ringelblume, orange-gelb) fand sich nirgends wieder.
  - **Alternative: Koralle beibehalten.** Wann besser: wenn die bisherigen Bilder und der Koralle-Eintrag im Stilregister
    wichtiger sind als der Abstand zu Rotstift. Dann müssten aber mindestens die zwei Rottöne zu einem werden.
  - **Risiko (ehrlich):** Orange liegt näher an der Farbe für Warnungen. Die Periode ist trotzdem gut von Blau (fruchtbar)
    zu unterscheiden (Kontrast Orange zu Blau 1,1 : 1, aber andere Form: gefüllt gegen schmales Band). Ob Orange bei der
    Zielgruppe als „Periode“ gelesen wird, ist eine **Annahme**; der nächste Blindtest soll das prüfen.
- **Menüleiste: gewechselt auf `quiet`.**
  - **Gewählt:** Ruhige Leiste über die ganze Breite, zwei Reiter links, zwei rechts, in der Mitte eine flache orange
    Taste „+“ zum Eintragen. Kein getrennter runder Extraknopf mehr. Eintragen bleibt auf jedem Reiter mit einem Tipp
    erreichbar, auf Heute zusätzlich über die Zeile „Heute“ in „Letzte Einträge“.
  - **Prüfung:** Im Kern gibt es `dock` (12 Zeilen in `docs/VARIANTEN.md`, 11 Apps im Code), `classic` (11 bzw. 9),
    `floating` (8 bzw. 7, darunter Leichtraum und Haarbild) und `quiet` (2: GainPlate und Mitklage; im Code nur GainPlate).
    Abstand zu GainPlate und zu Mitklage je 7 von 15 Einstellungen, also genau die Mindestzahl.
  - **Alternativen:** `floating` behalten (wie bisher, gleich wie Leichtraum, Blindtest-Befund bleibt). `dock` hat einen
    großen runden Mittelknopf, also wieder einen runden Extraknopf, und ist die häufigste Leiste. `classic` setzt einen
    beschrifteten Knopf über die Leiste und ist die Leiste von Rotstift, von dem wir uns gerade absetzen.
  - **Offen:** Calendula hat weiter keine eigene Zeile in `docs/VARIANTEN.md`. Der Wechsel ist an den Strang „Apps zum
    Branchenführer optimieren“ zu melden, der die Zeile einträgt.
- **Bogen-Zeichen einheitlich.** Der Eisprung ist überall eine Raute: auf dem Heute-Bogen, im Begrüßungsbild, im Kalender
  und in der Zeitleiste. Heute ist auf dem Bogen ein Strich quer über den Bogen mit dem Wort „heute“ daneben, wie der
  Heute-Strich im Kalender. Im Dunkelmodus ist die Raute klar hellblau (#8CC4FA statt fast Weiß #CFE6FD), der Strich weiß:
  andere Form und andere Farbe. Das Wort steht in eigenem Text `arc.today` (vorher „Heute“ klein geschrieben, auf
  Französisch wäre das „accueil“ gewesen).
- **Verlauf: Punkte genau auf dem Wert.** Der Punkt am Balkenende endete am Wert, seine Mitte lag also 5 pt (≈ 0,3 Tage)
  zu weit links. Jetzt sitzt die Punkt-Mitte genau auf dem Wert, die Achse reicht von 5 pt bis Breite − 5 pt, damit der
  Punkt am Achsenende ganz sichtbar bleibt (`CycleBar.position`). Die Ø-Linie steht beim genauen Durchschnitt 28,8 statt
  beim gerundeten 29. Damit liegt 29 rechts der Linie, 28 links. Test `testCycleBarDotSitsOnValueRightOfAverage`
  (Abstand 29 zu 28,8 = 0,2 × 190 ÷ 13 ≈ 2,9 pt bei 200 pt Breite). Achse jetzt „20“ … „33 Tage“ statt „ab 20“ … „33“.
  „Ø 29 Tage“: Ø, Zahl und „Tage“ in derselben Serife.
- **Kalender: möglicher Beginn.** Die Tage der Spanne vor dem erwarteten Tag (der 23. bei „Spanne 23.–25.“, erwartet
  24.) sind blass gestreift ohne Rand und heißen in der Legende „möglicher Beginn“ (`NextPeriod.possibleEarly`). Vergangene
  Tage fallen weg. Die Legende nennt „Periode (eingetragen)“ jetzt auch, wenn nur die Zeitleiste des gewählten Tages eine
  eingetragene Periode zeigt. Test `testPossibleEarlyStartMarksWindowBeforeExpectedDay`.
- **Eine Schrift-Linie (App-Code).** Kalender-Ziffern jetzt in der Serife, „Ø“ und „Tage“ neben der großen Zahl ebenfalls.
  Die Titel der Blätter „Bericht“ und „Erste Periode nachtragen“ stehen in der Serife statt in der System-Sans
  (`SheetTitle`). Nicht mehr benutzte Schriftstufen (`display`, `rangeDisplay`, `BigNumberText`) sind entfernt.
  Fließtext, Knöpfe und Beschriftungen bleiben bewusst in SF Pro.
- **Eintragen: Symbole in einem Stil.** Alle Gruppen-Symbole sind Umriss-Symbole in gleicher Strichstärke (19 pt, leicht),
  gleicher Größe (26 × 26 pt) und alle in Tinte. Farbe tragen nur die gewählten Felder. „Körper & Schmerzen“ hat jetzt
  ein Pflaster (`bandage`) statt des gefüllten Männchens (`figure.stand`).
- **Heute, „Letzte Einträge“.** Jede Zeile ist jetzt zweizeilig: Datum oben, Stichworte darunter, ohne Zeilengrenze. Lange
  Zeilen brechen um, auch bei großer Schrift. Vorher standen die Stichworte rechtsbündig in maximal zwei Zeilen.
- **Bezahlseite (nur was die App steuern kann).** „7 Tage gratis“ steht nur noch zweimal (Tarif-Karte und
  Kleingedrucktes). Der Knopf heißt „Gratis testen“, die Zeile darüber „Bis zur ersten Abbuchung zahlst du nichts.“.
  Das Abzeichen am Jahresabo heißt „Über 50 % günstiger“ statt „Günstiger pro Monat“. Rechnung: 35,99 € ÷ 12 = 3,00 €
  statt 6,99 €, also 57 %. Abgerundet auf volle 10 %, weil die echten Preise je Land leicht anders gestuft sein können.
  Der Kern zeigt das Abzeichen nur, wenn das Jahr ÷ 12 wirklich unter dem Monatspreis liegt (`yearlySavingFloor`).
- **Offen, nur im Kern lösbar:**
  - Der Satz „Wenn du Mitteilungen erlaubst, erinnern wir dich …“ wird von der festen Fußfläche der Bezahlseite hart
    abgeschnitten (keine weiche Kante).
  - Die drei Links unter dem Knopf stehen untereinander statt in einer Zeile.
  - Ein Abzeichen mit genauer Zahl aus den echten Preisen. Dafür bräuchte `plan.cheaperPerMonth` im Kern einen Platzhalter.
  - Serife für die Titel der Kern-Seiten (Begrüßung „Calendula“, Bezahlseite „Calendula Premium“). `Theme.fontDesign`
    gilt im Kern für allen Text.
  - Ein eigenes Bild statt des Listen-Symbols oben auf der Bezahlseite.
  - Beschriftung des Begrüßungsbilds („Periode“, „fruchtbar“, „heute“).
- **App-Symbol:** `icon_motif.py` zeigt die Periode jetzt in Ringelblumen-Orange #E8731C (neu erzeugt).
- **Offen in der App:** Die Blutungsstärke als Tropfen 1–3 im Eintragen-Blatt
  ist noch nicht umgesetzt. (Erledigt 19.12., siehe v10.)

### Korrekturen nach Blindtest v10 (18./19.12.)

Quelle: `entwuerfe/app-fotos-v10/blindtest.md`. Noch nicht neu fotografiert, Swift nur in der CI übersetzt.

- **Eigenes Markenzeichen: die Ringelblume.**
  - **Gewählt:** Eine flache Blüte aus 14 ovalen Blättern (von 24 % bis 100 % des Radius, 27 % breit) in Ringelblumen-Orange
    #E8731C um eine tiefbraune Mitte (#7A3608, dunkel #8E4410, neue Farbe `Palette.bloomCore`), ohne Verlauf. Dieselben
    Maße an drei Stellen: `CalendulaPetals`/`CalendulaMark` (Leicht.swift), `icon_motif.py` (App-Symbol), `bild/begruessung.py`.
    Eingesetzt: App-Symbol (neu erzeugt, auch `marke/calendula-icon*.png`), Begrüßungsbild (Blüte in der Mitte des Bogens,
    hell und dunkel neu erzeugt), Heute (30 pt rechts neben dem Titel, sonst nirgends, damit es ruhig bleibt).
    Das App-Symbol bleibt bei 60 px als Blüte erkennbar (geprüft am verkleinerten PNG).
  - **Warum:** Laut Blindtest kam der Name nirgends im Bild vor; außer Orange gab es kein Wiedererkennungszeichen, und
    Orange nutzen schon GainPlate und Ketoblick. Das alte Symbol (Zykluslineal) hatte keinen Bezug zum Namen.
  - **Alternativen:** Blütenblätter als Zyklus-Phasen (je Phase eine Farbe): schöner gedacht, aber bei 60 px unlesbar und
    wieder nah an Clue (farbiger Ring). Blüte in der Mitte des Heute-Bogens statt der Zahl: die Zahl „24“ ist die wichtigste
    Angabe, daher nur im Begrüßungsbild (dort gibt es keine Zahl). Schmale Kapsel-Blätter (erster Versuch) wirkten wie
    eine Sonne bzw. ein Zahnrad, deshalb oval.
  - **Bezahlseite:** `PaywallContent.symbol` nimmt im Kern nur ein SF-Symbol, kein Bild. Jetzt `camera.macro` (die Blüte
    der SF Symbols) statt des Dokument-Symbols. **Offen (Kern):** eigenes Bild (Asset) auf der Bezahlseite, dann die
    Ringelblume.
- **Menüleiste: `classic` ohne Mittelknopf statt `quiet`.**
  - **Prüfung im Kern (nur gelesen, `TabShell.swift`):** `quiet` zeigt die Mitteltaste immer; Form (Rechteck mit festem
    Radius), Größe (56 × 48 pt) und Farbe (Akzent) sind fest, wählbar ist nur das Zeichen (`scanSymbol`). `hidesScanButtonOn`
    wirkt nur bei `floating` und `classic`. Ein `quiet` ohne Mittelknopf geht also nur mit Kern-Änderung.
  - **Gewählt:** `classic` mit `hidesScanButtonOn` = alle vier Reiter: eine ruhige Leiste über die ganze Breite mit vier
    beschrifteten Reitern, Strich über dem aktiven Reiter, kein Knopf darüber. Eintragen geht über genau einen Weg je Seite:
    der orange Knopf „Eintragen“ unter dem Bogen auf Heute und unter dem Raster im Kalender (für den gewählten Tag,
    „Eintragen · 17. Dez.“ bzw. „Bearbeiten · 17. Dez.“; bei einem Tag in der Zukunft für heute). Beides ein Tipp. Die
    bisherigen Wege (Zeile „Heute“ in „Letzte Einträge“, Textzeile unten in der Tageskarte) sind weg.
  - **Abstand:** classic · counter · tiles · mittig · planThenMain · calm · calm · none · cards · filled · capsule, solid ·
    grouped · default, semibold hat zu jeder Zeile in `docs/VARIANTEN.md` (cznay1) mindestens 7 von 15 Unterschiede
    (knappste: Menüwahl, Rasenrat, Hausakte je 7; per Skript geprüft). SOLL.md Nr. 11 und APP.md nachgeführt.
  - **Alternativen:** `quiet` mit anderem Zeichen (z. B. Tropfen): Form, Farbe und Platz blieben gleich wie bei GainPlate,
    der Blindtest-Befund bliebe. `dock`: runder großer Mittelknopf, häufigste Leiste (11 Apps). `floating`: glich Leichtraum.
    `classic` mit sichtbarem Knopf: beschrifteter Knopf über der Leiste wie bei Rotstift.
  - **Risiko:** Auf Verlauf und Ich gibt es keinen Eintragen-Knopf mehr (dort trägt man selten ein). Wenn der nächste
    Test zeigt, dass das fehlt: `hidesScanButtonOn` auf Heute und Kalender beschränken, dann erscheint dort der Knopf.
  - **Offen:** Zeile in `docs/VARIANTEN.md` eintragen bzw. ändern (an den Strang „Apps zum Branchenführer optimieren“ melden).
- **Eintragen gestaltet statt aufgelistet.**
  - Blutungsstärke als Stufen in einer Reihe: Schmierblutung 1 Tropfen, leicht 2, mittel 3, stark 4 (`Flow.level`),
    das Wort darunter. „keine Blutung“ steht getrennt darunter. Passt die Reihe nicht (lange Wörter in anderen Sprachen,
    große Schrift), stehen die Stufen als Felder mit Tropfen nebeneinander und brechen um (`ViewThatFits`, ohne
    Verkleinern der Schrift).
  - Gewählte Felder überall getönt statt voll gefüllt: helle Orange-Tönung, oranger Rand 1,5 pt, Schrift dunkles Orange
    (5,3 : 1); Ausfluss und Kinderwunsch in Himmelblau-Tönung (5,5 : 1). Unterscheidet Auswahl von Aktionsknöpfen.
  - Eigene Kopfleiste statt der System-Leiste: „Abbrechen“ links und „Speichern“ rechts als gleich hohe Pillen, beide
    20 pt vom Rand wie der Inhalt. „Speichern“ ohne Angaben: Nebentext-Grau auf Weiß 4,8 : 1 (dunkel 6,2 : 1), mit Angaben
    orange gefüllt mit Zahl (5,1 : 1).
  - **Alternative:** Symbole je Merkmal (Blitz, Mond …): mehr Arbeit, Gefahr von Emoji-Look; erst nach dem nächsten Test.
- **Heute.**
  - Eisprung-Raute an derselben Stelle wie im Begrüßungsbild: Das Bild rechnet jetzt mit denselben Anteilen wie `CycleArc`
    und denselben Tagen wie das Beispiel (29 Tage, Periode 1–5, fruchtbar 11–17, Eisprung Tag 16 = Mitte bei 15,5/29,
    heute 24/29). Vorher lag die Raute im Bild am rechten Ende eines kürzeren Blaus (Tag 11–16).
  - „heute“ steht 6 pt hinter dem Strichende statt 3 pt.
  - „Letzte Einträge“ zeigt offen nur Blutung, Stimmung und Körper & Schmerzen; Ausfluss, Sex & Lust, Kinderwunsch-Tests,
    Pille, Schlaf, Verdauung, Temperatur, Notiz und „nein“-Angaben nur als Anzahl („+2 weitere“, nur Verborgenes: „3
    Angaben“). Einzelheiten im Kalender. `EntrySummary`, Test `testEntrySummaryHidesIntimateDetails`.
  - **Alternative:** Nur „3 Einträge“ ohne jedes Stichwort: noch diskreter, aber dann sagt die Karte nichts mehr.
- **Kalender.**
  - Legende: „Periode (eingetragen)“ nur, wenn im sichtbaren Monat im Raster eine eingetragene Periode liegt. Die
    Zeitleiste der Tageskarte zählt nicht mehr mit (sie ist mit Datum am Anfang und „ca. 24. Dez.“ ohne Legende lesbar).
  - Möglicher Beginn als Punktlinie statt blasser Streifen (zwei Streifen-Arten waren auf dem Handy kaum zu trennen), im
    Raster und jetzt auch in der Zeitleiste der Tageskarte (`RulerModel.possible`, dieselben Tage wie
    `NextPeriod.possibleEarly`: die Tage der Spanne vor dem erwarteten Tag, ab heute).
  - Zeitleiste: „ca. 24. Dez.“ steht am Anfang des gestreiften Balkens statt rechtsbündig unter dessen Ende.
  - **Alternative zur Spanne:** Den 25. (nach dem erwarteten Tag) zusätzlich als „möglicher Beginn“ markieren. Nicht
    gewählt: Der 25. liegt schon in der erwarteten Periode (gestreift); zwei Zeichen auf einem Tag wären unruhig.
- **Ich.** „Mein Ziel“ wie ein Segment: gewählt getönt mit orangem Rand und oranger Schrift, nicht voll gefüllt. Schalter
  im Handlungs-Orange `Palette.action` wie die Knöpfe (vorher hellere Fläche `marigold`).
- **Dunkelmodus.** Handlungs-Orange dunkel #DE6E2C statt #F28A2E: gleicher Farbton wie hell (22° statt 28°), weniger grell,
  dunkle Schrift 6,0 : 1. Noch tiefer geht nicht: Der Kern hellt Akzente unter Leuchtdichte 0,26 im Dunkeln auf (#DE6E2C
  liegt bei 0,27), und weiße Schrift bräuchte unter 0,18. Bogen-Spur dunkel #3A3C45 statt #2C2D34 (1,6 : 1 zur Karte statt
  1,3 : 1), Kartenrand #2A2B33 statt #1F2026.
- **Offen, nur im Kern lösbar:** eigenes Bild auf der Bezahlseite; `quiet` ohne Mittelknopf oder mit anderer Form;
  Beschriftung des Begrüßungsbilds und Titel-Serife auf Kern-Seiten (wie v9); Bezahlseite: Erinnerungs-Satz abgeschnitten,
  Links untereinander (wie v9).
- **Nicht geändert (aus dem Blindtest, nicht beauftragt):** Kalenderkopf (Jahr grau, Knopf in zweiter Zeile), Verlauf
  (Achse ab 20, „Sept.“), „Pille täglich“ ohne Untertitel, „Stimmungsschwankungen“ → „schwankend“.

### Korrekturen nach Blindtest v11 (19.12.)

Quelle: `entwuerfe/app-fotos-v11/blindtest.md`. Noch nicht neu fotografiert, Swift nur in der CI übersetzt.

- **Heute-Bogen fertig gezeichnet.**
  - **Heute = Punkt mit Ring** in Tinte auf einem Hof in Kartenfarbe (Hof 24 pt, Ring 17 pt, Punkt 8 pt), genau bei
    Tag ÷ Länge (24/29, Entscheidung v7 bleibt). Dunkel: fast weißer Ring und Punkt auf fast schwarzem Hof. Drei Zeichen,
    drei Formen: Punkt mit Ring = heute, Raute = Eisprung (blau), hohler oranger Ring ohne Punkt = nächste Periode.
    „heute“ steht 8 pt hinter dem Hof (vorher klebte es am Strich). Vorher: schwarzer Strich quer über den Bogen, wirkte
    wie ein Fremdstrich.
  - **Spanne 23.–25. gepunktet am Bogenende**, als eigene Punkt-Spur außen neben dem Bogen (4-pt-Punkte alle 7 pt,
    6 pt neben dem Bogen) vom Anfang des 23. bis zum Anfang des 25. Der erwartete Tag (24.) liegt genau am runden Ende,
    der 25. ein kurzes Stück dahinter unter der Waagrechten (`ArcDays.window`, `tailDays`, höchstens 3 Tage:
    `maxTailDays`). Gleiche Form wie die Punktlinie „möglicher Beginn“ im Kalender.
  - **Alternativen:** (a) Punkte auf dem Bogen statt daneben: das runde Ende (18 pt) verdeckt den einen Tag vor dem
    erwarteten Tag (≈ 15 pt) zur Hälfte, im Bild blieb ein einzelner Punkt. (b) Bogen bis zum Ende der Spanne
    verlängern: dann stünde heute bei 24/31 = 77 % statt 24/29 = 83 % – genau der Bruch, den v7 behoben hat. (c) Nur die
    Tage vor dem erwarteten Tag zeigen: dann fehlte der 25. wie bisher im Kalender.
  - **Kontrast der kleinen Bogen-Beschriftungen** (nachgerechnet, WCAG): „Periode“ `marigoldText` #A34A0B auf Weiß
    5,9 : 1, dunkel #F59A4A auf Karte #16171C 8,2 : 1; „fruchtbar“ `fertileText` #1D5FAF 6,4 : 1, dunkel #8CC4FA 9,7 : 1;
    „nächste Periode“ und „Eisprung“ `mute` #6B7280 4,8 : 1, dunkel #9298A3 6,2 : 1; „heute“ Tinte 18,9 : 1 bzw.
    16,3 : 1. Das stand schon so im Code; der Blindtest hat am verkleinerten Foto (414 px breit) die Flächenfarbe
    geschätzt. Nicht geändert, nur im Code belegt.
- **Kalender: möglicher Beginn über die ganze Spanne.** Die Punktlinie läuft jetzt unter 23., 24. und 25. (alle Tage der
  Spanne ab heute, `NextPeriod.possibleStart`, vorher `possibleEarly` nur der 23.) und hat eine eigene Zeile unter den
  Bändern, so dass sie unter den ersten gestreiften Tagen durchläuft, ohne die Streifen zu verdecken. Zeilenhöhe 60 statt
  58 pt. Zeitleiste der Tageskarte ebenso (Punktlinie direkt unter dem Balken). Damit nennen Text („Spanne
  23.–25. Dez.“), Bogen, Raster und Zeitleiste dieselben Tage. Test `testPossibleStartMarksWholeWindowFromToday`,
  `testArcWindowTailIsCapped`.
  - **Bewusst gedreht gegenüber v10:** Dort war „den 25. zusätzlich markieren“ abgelehnt (zwei Zeichen auf einem Tag).
    Mit der eigenen Zeile liegen die Zeichen nicht mehr übereinander; der Blindtest v11 hat den fehlenden 25. als
    Widerspruch Nr. 1 gezählt.
- **Begrüßungsbild** (`bild/begruessung.py`, hell und dunkel neu erzeugt): Heute als Punkt mit Ring, Spanne als
  Punkt-Spur am Bogenende, gleiche Maße wie in der App.
- **Dunkelmodus „Eintragen“: nicht geändert, schon dunkle Schrift.** Im Foto v11 gemessen: Fläche #DE6E2C, Schrift
  ≈ #230000 (fast schwarz), gezeichnet mit `Palette.onAction` dunkel #0B0B0F: 6,0 : 1. Weiß auf #DE6E2C wären 3,3 : 1 –
  das hat der Blindtest am kleinen Bild vermutet. Der Kern hellt Akzente unter Leuchtdichte 0,26 auf; #DE6E2C liegt bei
  0,27, bleibt also unverändert.
- **Eintragen-Blatt.**
  - Gewählte Felder deutlich: Fläche #FADCC2 (dunkel #4F2E12) statt der blassen #FDF0E4 (1,1 : 1 zu Weiß), Rand 2 pt
    statt 1,5 pt, Schrift halbfett #8A3D07 (5,9 : 1; dunkel #F59A4A 5,5 : 1). Himmelblau #D6E7FB mit #1D5FAF (5,0 : 1),
    dunkel #1A3A5C mit #8CC4FA (6,3 : 1). Gilt auch für die Blutungsstufen und „Mein Ziel“ (Blindtest: angleichen).
    Neue Farben `marigoldSelect`, `marigoldSelectText`, `fertileSelect`.
  - Stimmungen mit kleinem Umriss-Symbol als Stimmungswetter: ruhig `cloud.sun`, fröhlich `sun.min`, gereizt
    `cloud.bolt`, traurig `cloud.rain`, ängstlich `wind`, Stimmungsschwankungen `cloud.sun.rain`, voller Energie `bolt`.
    Ungewählt grau, gewählt im Ton der Gruppe. Keine Gesichter (Emoji-Nähe, Flo/Clue).
  - **Beschwerden ohne Symbol** (bewusst): Für Krämpfe, Blähbauch, Brust empfindlich, Pickel gibt es keine eindeutigen,
    ruhigen SF-Symbole; ein gleicher Farbtupfer an jeder Kapsel trüge keine Bedeutung.
  - „keine Blutung“, „nichts davon“ und „kein Ausfluss“ als schlichter Textknopf am Ende der Gruppe (Kreis bzw. Haken,
    Nebentext-Grau, gewählt im Ton der Gruppe), nicht mehr als Kapsel zwischen den Merkmalen (`NoneTextButton`).
  - „Speichern“ ohne Auswahl: unter dem Knopf steht „Erst etwas auswählen.“ (vorhandener Text `entry.save.empty`, bisher
    nur für VoiceOver). Die Zeile verschwindet, sobald etwas gewählt ist.
- **Menüleiste.** Heute-Symbol `sun.max` statt `circle.dotted` (las sich wie ein Lade-Kreisel). Nicht die Ringelblume:
  Die steht schon auf Heute. Strich über dem aktiven Reiter: sitzt im Kern (`TabShell.classicBar`) an der Oberkante der
  Leiste und ist von der App aus nicht verschiebbar. App-seitig endet der ausgeblendete Inhalt jetzt 10 pt über der
  Leiste (`Leicht.barGap`), damit „Mi. 9. Dez.“ bzw. die Kalender-Karte nicht mehr an den Strich stoßen. **Offen (Kern):**
  Abstand zwischen Strich und Leistenkante.
- **Blüte auf Heute: reines Markenzeichen, kleiner und an anderer Stelle.** 16 pt vor dem Datum statt 30 pt oben rechts.
  Oben rechts ist auf dem iPhone der Platz für Knöpfe, deshalb las sich die Blüte als Knopf ohne Funktion.
  **Alternative:** Tippen → „Über Calendula“. Nicht gewählt: „Über“ steht schon unter „Ich“, ein zweiter Weg brächte
  nichts Neues und einen Knopf mehr auf der ruhigsten Seite.
- **Bezahlseite [B].** Symbol `leaf` statt `camera.macro` (Tulpe). Geprüft: Eine Ringelblume oder Korbblüte gibt es in
  den SF Symbols nicht; `sun.max` ist jetzt das Reiter-Symbol von Heute, `rays` sieht aus wie ein Lade-Kreisel,
  `sparkles` steht für KI. `leaf` gehört zur Pflanze und behauptet keine falsche Blume. Risiko: `leaf` ist auch das
  Symbol für Kinderwunsch (Fragebogen, Eintragen) – andere Seite, anderer Zusammenhang.
- **Offen, nur im Kern lösbar (wie v9/v10):** eigene Ringelblume auf der Bezahlseite (nur SF-Symbol möglich); Serifen-Titel
  „Calendula“/„Calendula Premium“; Karten-Texte der Begrüßung fett und Leerraum darüber; Beschriftung des
  Begrüßungsbilds; Bezahlseite: Satz an der grauen/weißen Kante, drei Links untereinander, „Monatlich“ ohne Rahmen;
  Strich-Abstand der Menüleiste.
- **Bewusst nicht geändert:** Verlauf-Achse ab 20 (v7: 28/29/30 sonst ununterscheidbar; die Achse ist beschriftet);
  Menüleiste `classic` ohne Mittelknopf (v10); Farben Ringelblumen-Orange/Himmelblau (v9); heute bei Tag ÷ Länge auf dem
  Bogen (v7, siehe Alternative b oben); Kalender-Heute-Kreis in Tinte (eigene Form, die Akzentfarbe ist Handlungen
  vorbehalten); Kalenderkopf und Verlauf-Farben (nicht beauftragt).

### Korrekturen nach Blindtest v12 (19.12.)

Quelle: `entwuerfe/app-fotos-v12/blindtest.md`. Noch nicht neu fotografiert, Swift nur in der CI übersetzt.

- **Orange: Ringelblume statt Rost.**
  - **Gewählt:** Knopf-Fläche der App (`Palette.action`) hell und dunkel #F39320 (Farbton 33° statt 22–26°) mit dunkler
    Schrift `onAction` (hell #111114 8,1 : 1, dunkel #0B0B0F 8,4 : 1). Fläche `marigold` (Periode, Bogen, Streifen,
    Punkte, Ränder, Blüte) hell #E27900 statt #E8731C (32° statt 26°, auf Weiß weiter 3,0 : 1), dunkel #F39320
    (auf Karte 7,7 : 1). Text-Orange `marigoldText` hell #9D4F00 (Weiß 5,9 : 1, Grund 5,5 : 1, Tönung #FEF1E0 5,3 : 1),
    dunkel #F7A94A (Karte 9,1 : 1, Grund 10,0 : 1, Tönung #3B2912 7,1 : 1). Gewählte Felder #FCE1BE mit #874400
    (5,8 : 1), dunkel #50340F mit #F7A94A (5,8 : 1). Alle Werte in `Palette` (`Sources/Recipe.swift`), Test
    `testMarigoldContrastsAfterBlindtestV12`. App-Symbol (`icon_motif.py`, auch `marke/calendula-icon*.png`),
    Begrüßungsbild (`bild/begruessung.py`, hell und dunkel) und `AccentColor` neu erzeugt bzw. angepasst.
  - **Kern geprüft (nur gelesen):** Der Kern erzwingt kein Weiß, er nimmt überall `theme.onAccent` (Weiter auf der
    Begrüßung, Gratis testen, Tarifwahl). Er schreibt aber mit `theme.accent` auch **Text auf Weiß** („7 Tage gratis“
    in der Tarif-Zeile der Bezahlseite (`PlanRow`), Haken und Symbole; dazu „Fertig“/Links über `tint`). Ein helles Orange hätte dort nur 2,3 : 1. Deshalb bekommt der Kern einen eigenen Akzent `coreAccent`: hell
    tiefes Amber #B35C00 (31°, weiße Knopfschrift 4,7 : 1, als Text auf Weiß 4,7 : 1), dunkel #F39320 mit dunkler Schrift
    (8,4 : 1; Leuchtdichte 0,40, der Kern hellt erst unter 0,26 auf). Heller werden nur die App-eigenen Flächen.
  - **Alternativen:** (a) Ein Orange für alles, hell mit dunkler Schrift: Kern-Texte in Akzentfarbe fielen auf 2,3 : 1 –
    nicht zulässig. (b) Ein Mittelton, der mit Weiß und mit Schwarz je 4,5 : 1 hat (Leuchtdichte 0,175–0,183): geht
    rechnerisch knapp, ist aber wieder ein dunkles Braunorange, also genau der Befund. (c) `marigold` hell auch #F39320:
    noch gelber, aber Periode und Bogen hätten auf Weiß nur 2,3 : 1 statt 3,0 : 1 (Grafik-Mindestwert).
  - **Risiko (ehrlich):** Hell gibt es zwei Knopf-Töne: Kern-Knöpfe (Begrüßung, Fragebogen, Bezahlseite) Amber mit
    weißer Schrift, App-Knöpfe (Speichern, Periode eintragen) helles Orange mit dunkler Schrift. Beide liegen im selben
    Farbton (31° bzw. 33°); der nächste Blindtest soll prüfen, ob das als eine Marke gelesen wird. Ganz lösbar nur im
    Kern (getrennte Farbe für Akzent-Text und Akzent-Fläche).
- **„+ Eintragen“ leichter** (`PillButtonStyle(kind: .tinted)`): helle Orange-Tönung #FEF1E0 (dunkel #3B2912), Rand
  `marigold` 1,5 pt, Schrift `marigoldText` halbfett (5,3 : 1 bzw. 7,1 : 1), 50 statt 56 pt hoch (≥ 44 pt). Auf Heute
  und im Kalender. Bogen bzw. Raster bleiben das Schwerste; die Hauptaktion ist am Plus, an Rand und Farbe erkennbar.
  **Alternative:** schmaler Knopf (nur so breit wie der Text): wirkt wie eine Nebenaktion und ist auf großer Schrift
  schwerer zu treffen; nicht gewählt.
- **Kalender:** Legende direkt unter dem Raster (12 pt Abstand), danach der Knopf, dann die Tageskarte.
- **Eintragen:** „keine Blutung“, „nichts davon“, „kein Ausfluss“ als echte Kapsel in gleicher Form und Höhe wie die
  Felder (`NoneChip`), am Ende der Reihe bzw. Gruppe; zurückhaltend durch gestrichelten Rand und Nebentext-Grau (4,8 : 1,
  dunkel 6,2 : 1). Gewählt wie jedes Feld (getönt, Rand 2 pt, Haken). Der Kreis-Textknopf aus v11 ist weg.
  **Bewusst gegenüber v11:** Dort wurde die Kapsel zwischen den Merkmalen abgelöst, weil sie wie ein Merkmal aussah.
  Jetzt steht sie immer zuletzt und ist durch den gestrichelten Rand als „nein“ unterscheidbar.
- **Ich:** Abschnitt „Längen“ statt „Zyklus“ (der Umschalter „Zyklus“ darüber bleibt; „Zyklus verfolgen“ bricht in
  den zwei gleich breiten Feldern um, v7). Geprüft: Die Zeilen „Zyklus: 29 Tage“ / „Periode: 5 Tage“ sind nur bedienbar,
  wenn der Wert selbst gesetzt ist – dann stehen [−][+] daneben. Berechnete Zeilen sind Anzeige, deshalb kein Pfeil.
  Stattdessen sagt der Fußtext, wenn beide berechnet sind, nur noch „Aus deinen Einträgen berechnet, mit jedem Zyklus
  genauer.“ (neu `me.calc.note.all`); „sonst gilt deine Angabe“ steht nur noch, wenn eine Zeile [−][+] hat.
- **Verlauf:** Über der ersten Zeile steht klein „Ø 29“ genau über der Ø-Linie (gerundet aus 28,8), mit kurzem Strich
  zur Linie; am Rand nach innen geschoben (`CycleAverageRow`, `CycleBar.labelCenter`, Test
  `testCycleAverageLabelStaysOverLineAndInside`). Im Canvas gezeichnet, ohne Messen über Präferenzen.
- **Heute-Bogen:** Alle Beschriftungen in `Typo.note`, gleiches Gewicht; „heute“ nicht mehr halbfett. Farbe nur als
  Bedeutung: Tinte = heute, Orange = Periode, Blau = fruchtbar, Grau = nächste Periode und Eisprung.
- **Bewusst nicht geändert:** Himmelblau für fruchtbare Tage (Blindtest v12 Maßnahme 1 schlug einen eigenen Ton vor;
  das Blau kam am 18.12. statt Türkis, um Flo auszuweichen – ein erneuter Wechsel wäre Hin und Her ohne neuen Befund
  außer der Clue-Nähe, und Form und Bogen unterscheiden sich von Clue). Verlauf-Achse ab 20 (v7). Menüleiste `classic`
  ohne Mittelknopf (v10). Blüten-Mitte `bloomCore` (Tiefbraun ist die echte Farbe der Blütenmitte, 3,0 : 1 zu den
  Blättern).
- **Offen, nur im Kern lösbar (wie v9–v11):** Serifen-Titel auf Begrüßung und Bezahlseite, Ringelblume statt `leaf` auf
  der Bezahlseite, Leerraum auf der Begrüßung, weiche Kante über der Fußfläche der Bezahlseite; neu: getrennte Kern-Farbe
  für Akzent-Text und Akzent-Fläche (dann auch die Kern-Knöpfe hell mit dunkler Schrift).

### Korrekturen nach Blindtest v13 (19.12.)

Quelle: `entwuerfe/app-fotos-v13/blindtest.md`. Noch nicht neu fotografiert, Swift nur in der CI übersetzt.

- **Kalender: möglicher Beginn nur vor dem Balken.**
  - **Gewählt:** Die Punktlinie steht nur noch an den Tagen der Spanne **vor** dem erwarteten Tag (bei „Spanne 23.–25.“,
    erwartet 24.: nur der 23.), auf der Höhe der Bänder, und läuft bis an den Zellrand; der gestreifte Balken beginnt 4 pt
    dahinter. Sie mündet also in die Periode, statt darunter weiterzulaufen. Die eigene Zeile unter den Bändern ist weg.
    Zeitleiste der Tageskarte ebenso (Punkte auf der Höhe des Balkens vor den Streifen). Neu `NextPeriod.possibleEarly`,
    `RulerModel.possible` endet vor dem erwarteten Tag. Tests `testPossibleEarlyStopsBeforeExpectedDay`,
    `testRulerPossibleEmptyOnExpectedDay` (ersetzt `testArcWindowTailIsCapped`).
  - **Warum:** Im Foto lagen unter 24./25. Streifen und Punktlinie übereinander (zwei Zeichen auf denselben Tagen). Der 25.
    liegt ohnehin im gestreiften Balken; die ganze Spanne nennt der Text auf Heute.
  - **Bewusst gedreht gegenüber v11** (dort Punktlinie über die ganze Spanne, weil der 25. „fehlte“): Die eigene Zeile hat
    die Überlagerung nicht gelöst, nur verschoben. Das ist die Fassung von v10 plus sauberer Anschluss an den Balken.
- **Kalender: Eintrags-Punkt frei.** Punkt 6 pt mit 5 pt Luft zur Bänder-Zeile (bis zur blauen Linie 7,5 pt statt 3,5 pt);
  Zeilenhöhe bleibt 60 pt (der frei gewordene Platz der Punktlinien-Zeile).
- **Kalender: Bänder über den Wochenumbruch.** Läuft ein Band (fruchtbar, Periode, erwartet) von Sonntag in den Montag
  weiter, reicht es jetzt bis an den Rand und blendet auf den letzten bzw. ersten 35 % der Zelle weich auf 15 % aus bzw.
  ein (`DayCell.wrapsBefore/After`, Maske). Vorher endete es mit runder Kappe 4 pt vor dem Rand und wirkte unter 5./6.
  wie ein abgeschnittenes Einzelstück. Echte Enden bleiben rund.
- **Heute-Bogen und Begrüßungsbild: „nächste Periode“ nur noch hohles rundes Ende.**
  - **Gewählt:** keine Punkt-Spur mehr neben dem Bogenende, kein Stück unter der Waagrechten. Die Spanne steht nur als Text
    („Spanne 23.–25. Dez. · Dauer Ø 5 Tage“). `ArcDays.window`, `tailDays`, `maxTailDays` entfernt; `bild/begruessung.py`
    hell und dunkel neu erzeugt.
  - **Alternativen:** (a) kurzer Strichel-Abschnitt auf dem Bogenende für den 23.: Ein Tag sind bei 29 Tagen ≈ 14 pt, das
    runde Ende (18 pt) verdeckt davon die Hälfte – übrig bliebe ein Strich von ≈ 5 pt, wieder ein rätselhaftes Zeichen.
    (b) Spanne als Text am Bogenende: doppelt zum Text darunter, und neben „nächste Periode“ zu eng.
  - Zusätzlich (Befund Nr. 5): Bogen seitlich 33 statt 16 pt Rand, damit „heute“ nicht mehr am Kartenrand klebt (Halbmesser
    ≈ 127 statt 137 pt auf 320 pt Kartenbreite).
- **Abstand zu Ketoblick (Befund c).** Geprüft in `Apps/Ketoblick/Sources/Recipe.swift` und `Views/RootView.swift`:
  - **Menüleiste:** Ketoblick hat `sun.max` · `chart.bar` · `flag.checkered` · `person.crop.circle`; Calendula hatte drei
    davon gleich. Jetzt Heute `smallcircle.filled.circle` (Punkt mit Ring = dasselbe Zeichen wie „heute“ auf dem Bogen),
    Kalender `calendar` (bei Ketoblick nicht vorhanden), Verlauf `clock.arrow.circlepath` (Uhr mit Pfeil statt Balken),
    Ich `person` (ohne Kreis). Kein Zeichen mehr gleich.
  - **Bezahlseite [B]:** `rosette` statt `leaf` (Ketoblick: `leaf.circle.fill`). Rund mit gewelltem Rand wie eine Blüte von
    vorn und zugleich „Auszeichnung/Premium“. **Offen (Kern):** die eigene Ringelblume als Bild.
  - **Akzentfarbe: nicht geändert, nachgerechnet.** Ketoblick #8A4B2A (Kakao-Braun, CIELAB L 39, Buntheit 39).
    Abstand ΔE76 zu Calendulas Kern-Akzent #B35C00: 29; zu `marigold` #E27900: 45; zu `action` #F39320: 49 (≥ 10 gilt als
    deutlich verschieden). Gelber im Rahmen der Kontraste (weiße Knopfschrift und Akzent-Text auf Weiß je ≥ 4,5 : 1, also
    Leuchtdichte ≤ 0,18): #A86200 (35°) hat 4,8 : 1, aber ΔE 27 zu Ketoblick – näher statt ferner, weil ein dunkles Gelb
    zum Braun kippt. Ketoblicks Zweitfarbe #E0A33A liegt zu #F39320 bei ΔE 18; #F5A000 (gelber) läge bei 19 – kein Gewinn.
    Deshalb trennen Zeichen und Dunkelmodus-Knopf, nicht die Farbe. Test `testMarigoldContrastsAfterBlindtestV12` gilt
    weiter (keine Wertänderung außer der dunklen Tönung, siehe unten).
- **Dunkelmodus „Eintragen“:** Tönung dunkel #1E1F25 (neutral, eine Stufe über der Karte #16171C) statt Braun #3B2912;
  oranger Rand #F39320 7,1 : 1 zur Fläche, Schrift #F7A94A 8,4 : 1. Gilt auch für den gewählten Kalendertag dunkel
  (`Palette.marigoldTint`).
- **Verlauf:** Datumsspalte (Balken und Tabelle) mit einheitlicher Monatskürzung ohne Punkt: „4. Jul“, „30. Aug“,
  „29. Sep“, „27. Okt“, „25. Nov“ (`Date.dayMonthColumn`, Vorlage „dMMM“ der Sprache mit der Einzelform `LLL`). Vorher
  „4. Juli“ neben „29. Sept.“. Sätze an anderer Stelle („ca. 24. Dez.“, „Spanne 23.–25. Dez.“) behalten die übliche
  Schreibweise der Sprache. Laufende Zeile: Datum in Tinte wie die anderen (vorher Grau), „läuft“ in Nebentext-Grau
  (4,8 : 1), die Zahl 24 in Text-Orange `marigoldText` (5,9 : 1, dunkel 9,1 : 1) statt Grau.
- **Eintragen: einheitlich ohne Symbole in den Kapseln.** Die Wetter-Bildchen der Stimmungen sind weg (ChoiceChip ohne
  `symbol`), gewählt zeigt jede Kapsel wieder den Haken. Für Krämpfe, Brust empfindlich, Pickel, Blähbauch, Übelkeit gibt
  es keine eindeutigen SF-Symbole; Symbole nur bei einem Teil wäre wieder uneinheitlich. Bildzeichen trägt nur die
  Blutungsstärke (Tropfen = Stufe, eine Mengenangabe, kein Schmuck). **Bewusst gedreht gegenüber v11.**
- **Ich:** Überschrift „Wofür nutzt du Calendula?“ (vorher „Mein Ziel“) mit der Ringelblume davor (vorher Kalender-Symbol);
  Felder „Zyklus verfolgen“ / „Kinderwunsch“ wie im Fragebogen (`q.goal.track`/`q.goal.conceive`; `me.goal.track`,
  `me.goal.conceive` entfernt). Eine Zeile je Feld, ohne Verkleinern; passen beide nicht nebeneinander (lange Sprachen,
  große Schrift), stehen sie untereinander (`ViewThatFits`). Erinnerung „Beginn der fruchtbaren Tage“ mit dem Zeichen der
  App (himmelblaues Band mit Raute, `FertileMark`) statt Blatt.
- **Bewusst beibehalten (Hin-und-her-Punkte, kein neuer Befund):**
  - „Eintragen“ getönt statt volle Fläche: v12 hat die volle Fläche als zu schwer bewertet, v13 die Tönung als blass. Getönt
    bleibt, weil Bogen und Raster das Wichtigste der Seite sind und der Knopf an Plus, Rand und Farbe erkennbar ist; nur der
    braune Dunkelton war ein echter Fehler (oben behoben).
  - „Erst etwas auswählen.“ unter „Speichern“ (v11 eingeführt, v13 „zu klein“): bleibt in `Typo.note`, Nebentext-Grau
    4,8 : 1 – reicht für einen Hinweis, der beim ersten Tipp verschwindet.
  - Ringelblume als Zeichen (v13: „liest sich wie Sonnenblume“): Maße seit v10 an drei Stellen gleich (App-Symbol, Bild,
    `CalendulaMark`); ein weiterer Umbau ohne Vergleichstest wäre Hin und Her.
  - Himmelblau, Orange-Töne, Verlauf-Achse ab 20, Menüleiste `classic` ohne Mittelknopf (wie v12).
- **Offen, nur im Kern lösbar (wie v9–v12):** Serifen-Titel und Leerraum auf der Begrüßung, Beschriftung des
  Begrüßungsbilds, Ringelblume als Bild auf der Bezahlseite, drei Rechtslinks in einer Zeile.

### Korrekturen nach Blindtest v14 (19.12.)

Quelle: `entwuerfe/app-fotos-v14/blindtest.md`. Noch nicht neu fotografiert, Swift nur in der CI übersetzt.

- **Bericht: Begrüßung und Bezahlseite sagen dasselbe.** Geprüft im Code: Der Bericht (`ReportSheet` in
  `Sources/Views/HistoryView.swift`) teilt gratis die letzten 3 Zyklen als PDF (`limit: 3`); „Alle“ öffnet ohne Abo die
  Bezahlseite (`core.purchases.hasAccess`). Der CSV-Export aller Einträge unter Ich → Daten ist ohne Abo. Die Begrüßung
  versprach „Bericht … als PDF, wann du willst“ ohne Einschränkung, die Bezahlseite nannte „Bericht über alle Zyklen“ als
  Premium. Jetzt Begrüßung (`q.welcome.b3`, 8 Sprachen): „Bericht für deine Frauenärztin als PDF: letzte 3 Zyklen gratis,
  alle Zyklen mit Premium.“ Bezahlseite (Vorteile „Bericht der letzten 3 Zyklen“ gratis, „Bericht über alle Zyklen“
  Premium) und Store-Texte (`appstore/*.md`: „Immer gratis: … Bericht der letzten drei Zyklen“, „Mit Premium: … Bericht
  über alle Zyklen“) stimmten schon und bleiben. `APP.md` („Bericht gratis“) präzisiert.
- **Ich: ein Symbolstil.** „Beginn der fruchtbaren Tage“ hat jetzt eine graue Umriss-Raute (`diamond`, `LineIcon` wie
  alle Zeilen, 26 pt) statt des blauen gefüllten Zeichens; die Raute ist zugleich das Eisprung-Zeichen. `FertileMark`
  entfernt, `MeToggle.systemImage` ist jetzt Pflicht.
- **Ein Zeichen für heute: gefüllter Kreis in Tinte.** Gewählt, weil der Kalender den Tag als Ziffer im gefüllten Kreis
  zeigt und die Ziffer keinen Ring mit Punkt zulässt. Bogen: Kreis 16 pt auf Hof 24 pt (vorher Ring 17 pt mit Punkt
  8 pt). Zeitleiste der Tageskarte: Kreis 12 pt auf Hof 18 pt auf dem Band (vorher senkrechter Strich); ist dort ein
  anderer Tag gewählt, sieht die Marke aus wie der gewählte Tag im Raster (getönt, oranger Rand, `markerIsToday`).
  Reiter „Heute“: `circle.fill` statt `smallcircle.filled.circle`. Begrüßungsbild hell und dunkel neu erzeugt.
  - **Alternative:** Ring mit Punkt überall, im Kalender als Ring um die Ziffer. Nicht gewählt: Ein dünner Ring um die
    Ziffer gleicht dem Rand des gewählten Tags (oranger Ring) und ist auf dem Handy schwächer als der volle Kreis.
  - **Risiko:** Ein gefüllter Kreis als Reitersymbol kann an einen Aufnahme-Knopf erinnern; im Leistenkontext mit
    Beschriftung „Heute“ als Annahme vertretbar, der nächste Blindtest soll es prüfen.
- **Spanne eindeutig, ohne neues Zeichen.** Heute: „Beginn 23.–25. Dez. · Dauer Ø 5 Tage“ statt „Spanne …“ – sagt, dass
  die Periode irgendwann zwischen 23. und 25. beginnt. Kalender-Legende: Punktlinie „früher möglich“ statt „möglicher
  Beginn“ (der 23. vor dem gestreiften Balken). Damit liest sich der Kalender nicht mehr so, als sei nur der 23. ein
  möglicher Beginn. Gleiche Tage, gleiche Zeichen, nur Text (`today.window`, `legend.possible`, 8 Sprachen).
- **Texte.** „+1 weitere“ → eigener Text für die Einzahl: „+1 weitere Angabe“ / „+2 weitere Angaben“ (passend zu
  „1 Angabe“ / „3 Angaben“; `today.entries.more.one`, in allen Sprachen, z. B. it „+1 altra“, fr „+1 autre“).
  Ich: „Längen“ → „Deine Werte“ (nicht „Zyklus“, das doppelte das Feld „Zyklus verfolgen“ darüber, v12).
- **„heute“ auf Heute seltener.** „Heute · noch nichts eingetragen“ → „Noch nichts eingetragen“ (erste Zeile unter
  „Letzte Einträge“, die Seite heißt Heute und nennt das Datum). Bleiben: Titel, Reiter und das Wort am Bogen.
  **Bewusst behalten:** „heute“ am Bogen. Alle Zeichen am Bogen sind beschriftet (Periode, fruchtbar, Eisprung, nächste
  Periode); der Kreis ist neu und wird nur dort erklärt – Begrüßungsbild und Kalender haben keine Beschriftung.
- **Eintragen leicht gewichtet, ohne neue Symbole.** Hinter jeder Gruppen-Überschrift steht klein die Zahl der gewählten
  Angaben in der Tönung der gewählten Felder (verschwindet bei 0, für VoiceOver verborgen, die Gruppe nennt ihre
  Antwort schon). Körper & Schmerzen mit den häufigsten Beschwerden zuerst: Krämpfe, Blähbauch, Brust empfindlich,
  Kopfschmerzen, Rückenschmerzen, Heißhunger, Pickel, Übelkeit (`SymptomGroup.bodyCommonFirst`; fest, weil eine
  Häufigkeitslogik aus den eigenen Einträgen fehlt und wandernde Felder Fehltipps erzeugen). Test
  `testBodySymptomsCommonFirstAndComplete`. Reihenfolge in CSV, Bericht und „Letzte Einträge“ unverändert.
- **Bewusst beibehalten: Verlauf-Achse ab 20** (Blindtest v14 Fehler 2). Bei 28, 29 und 30 Tagen trennt eine Achse ab 0
  die Punkte um je ≈ 2,9 % der Breite, ab 20 um ≈ 7,7 % (v7). Die Achse ist mit „20“ und „33 Tage“ beschriftet, die
  Ø-Linie zeigt den Bezug; gelesen werden soll der Abstand zum Schnitt, nicht die Länge des Balkens.
- **Offen, nur im Kern lösbar (wie v9–v13):** Serifen-Titel auf Begrüßung und Bezahlseite, Leerraum auf der Begrüßung,
  Ringelblume statt `rosette` auf der Bezahlseite, Rechtslinks in einer Zeile, weiche Kante über der Fußfläche.

### Korrekturen nach Blindtest v15 (19.12.)

Quelle: `entwuerfe/app-fotos-v15/blindtest.md`, nur die fünf objektiven Fehler. Noch nicht neu fotografiert, Swift nur in
der CI übersetzt.

- **Heute, „Letzte Einträge“ (Fehler 1).** Die erste Zeile ist jetzt wie jede andere aufgebaut: Tag oben („Heute“,
  `tab.today`), darunter grau „Noch nichts für heute eingetragen“ (`today.entries.none`, 8 Sprachen, z. B. nl „Vandaag
  nog niets ingevuld“). Vorher stand „Noch nichts eingetragen“ allein über den Einträgen vom 18. und 10. Dez. und las sich
  wie ein leerer Zustand der ganzen Liste. **Gedreht gegenüber v14** („heute“ seltener): Dort fehlte dafür der Tagesbezug.
- **Kalender: Bänder gehören zur eigenen Zeile (Fehler 2).**
  - Bänder stehen 2 pt unter dem Ziffernkreis (38 pt), darunter 12 pt Luft plus 4 pt Zeilenabstand. Vom Band zur eigenen
    Ziffer ≈ 14 pt, zur Ziffer der nächsten Woche ≈ 28 pt (vorher ≈ 20 zu ≈ 12 – die Linie lag näher an der falschen Zeile).
    Zeilenhöhe 62 statt 60 pt (6 Wochen: +12 pt).
  - Der Eintrags-Punkt (5 pt) sitzt im Ziffernkreis unter der Ziffer wie im Kalender des iPhones (am heutigen Tag hell
    auf Tinte), nicht mehr zwischen Ziffer und Band – nur so passt das Band direkt unter die Ziffer.
  - **Kein Band mehr über den Wochenumbruch.** Ursache des Randstücks: `joinsBefore` war am Montag wahr, sobald der Sonntag
    davor markiert war (fruchtbar 6.–12. Dez.: 6. = Sonntag), und die weiche Ausblendung von v13 ließ die Linie am linken
    Rand vor der 7 beginnen. Jetzt `CalendarBands.joinsBefore/After`: nie in Spalte 0 bzw. 6, jede Woche beginnt und endet
    rund unter ihren eigenen Ziffern; Maske und `DayCell.wrapsBefore/After` entfernt. **Gedreht gegenüber v13** (dort
    wirkte das runde Stück unter der 6 abgeschnitten): Zwei kurze runde Stücke sind eindeutig, eine Linie ab dem Rand nicht.
    So machen es auch die Monatsansichten von Apple Kalender und Google Kalender bei mehrtägigen Terminen.
  - **Legende kürzer:** höchstens vier Einträge. „früher möglich“ und die Vorausberechnung sind ein Eintrag (Zeichen Punkte
    vor Streifen, „Periode (vorausberechnet · früher möglich)“, `legend.forecastEarly`), fruchtbare Tage und Eisprung
    ebenso (Band mit Raute, „Fruchtbare Tage · Eisprung“, `legend.fertileOvulation`). Steht nur eins von beiden im Monat,
    bleibt der einfache Eintrag. Im Dezember-Bild: Periode, Vorausberechnung, Fruchtbar · Eisprung, Eintrag (vorher 5).
    „Eintrag“ bleibt (Blindtest v15 hat ihn selbst unter den drei nötigen genannt).
- **Kalender: Nachbarmonat (Fehler 3). Regel:** Eingetragenes (Periode, Eintrags-Punkt) steht auch an Tagen des
  Nachbarmonats, gedimmt wie die Ziffer (40 %); Vorausberechnetes (Periode, früher möglich, fruchtbar, Eisprung) nur im
  gezeigten Monat (`CalendarBands.visible`). Begründung: Eine eingetragene Periode ist geschehen; ohne den 30. Nov. fehlte
  ein Teil der Periode, die die Tageskarte mit „26. Nov.“ nennt. Ein vorausberechnetes Stück im Nachbarmonat wäre ohne
  seine übrigen Tage unverständlich (v7: einzelnes Blau am 3. Jan.). Legende zählt Eingetragenes an allen sichtbaren Tagen
  (`CalendarLegend.kinds(…, inGrid:)`), VoiceOver nennt am 30. Nov. „Periode (eingetragen)“. Die Bänder laufen über den
  Monatsrand in derselben Woche weiter, wenn beide Tage eingetragen sind. Beispieldaten: Periode 26.–30. Nov.
  (`DemoData`, unverändert).
- **Menüleiste: Heute im Umriss-Stil (Fehler 4).** `smallcircle.filled.circle` (Ring mit Punkt, gewählt gefüllt) statt
  `circle.fill`. Der Punkt ist der Heute-Kreis aus Kalender, Bogen und Zeitleiste, der Ring macht daraus ein Umriss-Zeichen
  wie Kalender, Uhr und Person. Nicht `sun.max` (Ketoblick). **Gedreht gegenüber v14** (dort `circle.fill`, Risiko
  „Platzhalter/Aufnahmeknopf“ war genannt und hat sich bestätigt).
- **Bezahlseite: Erinnerungssatz (Fehler 5).** Der Satz ist ein Kern-Text, aber überschreibbar (`AppConfig.texts`,
  `CoreText.overrides`). Jetzt eigene Wortlaute mit gleichem Platzhalter: „Mit Mitteilungen erinnern wir dich an Testtag
  %d.“ (49 Zeichen mit Zahl statt 87) bzw. „Wir erinnern dich an Testtag %d per Mitteilung.“ (`paywall.trialNote.ask`,
  `paywall.trialNote`, 8 Sprachen). Er passt in eine Zeile, die im Foto noch über der Fußfläche lag. **Offen (Kern):** Die
  Lage der festen Fußfläche selbst; bei großer Schrift oder kleinerem iPhone kann die Zeile wieder darunter rutschen.
- **Tests:** `testBandsNeverJoinAcrossWeekRows` (6./7. Dez. ohne Anschluss, 7.→8. mit), `testNeighbourMonthShowsLoggedButNoEstimates`,
  `testCalendarLegendCountsLoggedPeriodOnVisibleNeighbourDays`; `testPossibleEarlyStopsBeforeExpectedDay` und
  `testCalendarLegendOnlyListsKindsInMonth` auf die zusammengelegten Legenden-Einträge angepasst.
- **Bewusst beibehalten:** „Eintragen“ getönt (v12/v13), Verlauf-Achse ab 20 (v14). Geschmacksthemen aus v15 (Fettsatz und
  Serife auf Begrüßung/Bezahlseite, Rechtslinks in einer Zeile) liegen weiter im Kern.

### Abschluss nach Blindtest v16 (19.12.)

Quelle: `entwuerfe/app-fotos-v16/blindtest.md`. **Gestaltungsziel erreicht:** leicht, modern, hochwertig: ja (knapp);
menschlich oder KI-Standard: überwiegend menschlich; zu ähnlich: nein. Danach nur noch zwei objektive Fehler und ein Text:

- **Menüleiste: Inhalt endet sichtbar vor der Leiste.** Die bisherige Ausblendung (`fadesAboveTabBar()` als Maske) wirkte
  nicht: Der scrollende Bereich reicht bis unter die Leiste, die Ausblendung lag dort verdeckt, und angeschnittener Text
  stand direkt unter dem Strich des aktiven Reiters (Heute: „Do. 17. Dez.“). Jetzt sitzt über dem Platz, den der Kern für
  die Leiste freihält, eine zweite Einlage der App (`safeAreaInset`): 28 pt Verlauf zum Grund, darunter 12 pt voller Grund
  (`Leicht.fadeHeight`, `Leicht.barGap`). Gilt für Heute, Kalender, Verlauf und Ich, hell und dunkel. Weil die Einlage den
  Platz am Listenende schon mitbringt, ist `Leicht.pageBottom` von 48 auf 16 pt gesenkt. **Offen (Kern):** Strich und
  Trennlinie selbst (`TabShell.classicBar`).
- **Spanne: Heute und Kalender nennen denselben Tag.** „Beginn 24.–26. Dez.“ passte nicht zum Kalender, der nur den 24. als
  „früher möglich“ zeigt (der 26. liegt im gestreiften Balken). Jetzt: „Frühestens 24. Dez. · Dauer Ø 5 Tage“
  (`today.earliest`, 8 Sprachen), berechnet aus derselben Quelle wie der Kalender (`NextPeriod.possibleEarly`). Gibt es
  keinen früheren Tag, entfällt der Zusatz. Kein „±“: neues Zeichen, und die Spanne ist nicht immer symmetrisch.
  Test: `testNextPeriodIsOneSourceForAllScreens` erweitert.
- **Bezahlseite: „am 6. Testtag“.** „Wir erinnern dich am %d. Testtag per Mitteilung.“ bzw. „Mit Mitteilungen erinnern wir
  am %d. Testtag.“ (46 Zeichen mit Zahl, vorher 49); EN „on day %d of your trial“, NL „op dag %d van je proefperiode“;
  FR, ES, IT, PT („le jour 6 de l’essai“ usw.) und PL („w 6. dniu próby“) waren schon natürlich.
- **Bewusst beibehalten:** Verlauf-Achse ab 20 (v14), „Eintragen“ getönt (v12/v13), Kern-Seiten (Begrüßung, Bezahlseite)
  ohne Serife **[Kern]**.

### Prüfung Zugang 2 übernommen (19.12.)

Grundlage: `koordination/pruefung-z2/zyklus.md` (Stand e6922215d, Zweig cznay1), geprüft gegen `koordination/DESIGN_STANDARD.md` und
`koordination/STILREGISTER.md`. Regel: Die Regeln gehen vor Wünschen aus Blindtests.

**Rückkehr zu den Regeln (keine neue Geschmacksentscheidung).** Zwei Blindtest-Wünsche hatten gegen die Regeln geführt:
- **Farbe Koralle statt Ringelblumen-Orange.** Blindtest v9 (18.12.) wünschte eine Farbe „aus dem Namen“; daraus wurde Orange
  (#E27900, Knöpfe #F39320, Kern #B35C00). Das STILREGISTER führt für Calendula aber „#F2655A Koralle (Tönung #FDEDEB) GEWÄHLT“, Orange
  ist an Setfolio (#BE450F) und Estimaro (#CC3F0B) vergeben, Bernstein an Tintono; DESIGN_STANDARD §2 verbietet Doppelungen. Jetzt:
  Fläche/Periode #F2655A, Knöpfe und Kern-Akzent #C24036 mit weißer Schrift (5,2:1; als Text auf Weiß 5,2:1, auf Grund 4,8:1), dunkel
  #F2655A mit dunkler Schrift (6,4:1), Text-Koralle #B8392F (5,7:1 auf Weiß, 5,1:1 auf Tönung; dunkel #FF8A80, 7,8:1), Tönung #FDEDEB,
  Auswahl #FBD9D5/#A8322A (5,1:1). Himmelblau für fruchtbare Tage bleibt. Namen im Code `marigold…` → `coral…`. Test
  `testCoralContrastsAfterReviewZ2` (ersetzt `testMarigoldContrastsAfterBlindtestV12`): alle Paare ≥ 4,5:1, hell und dunkel.
  Der Einwand „Knopf braun-ocker“ (Z2, Inhaber) entfällt damit ohne helles Orange mit dunkler Schrift.
- **Schrift SF Pro statt Serife.** Blindtest v7 (Maßnahme 1) und v9 wünschten eine eigene Bildsprache in Serife (New York).
  DESIGN_STANDARD §1 und §3: „Keine Serifen-Titel“. Jetzt alle Stufen in `Typo` SF Pro (`design: .default`): Titel halbfett, große
  Zahlen (Bogen, Ø) leicht, Text normal. Nicht Rounded (Nähe Leichtraum und Flo). Damit ist auch der Bruch zu Begrüßung und
  Bezahlseite (Kern, Sans) weg.

**Weiter übernommen:**
- **Ringelblume feiner und flacher** (Z2: „wie Sonnenblumen-Clipart“): außen 14 schmale Blätter in Koralle (16 % statt 27 % des
  Radius breit), dazwischen 14 kürzere in heller Koralle #FAB4AC, in der Mitte nur ein Punkt in dunkler Koralle #B8392F (15 % statt
  36 % des Durchmessers, keine braune Mitte). Gleich in App (`CalendulaMark`), App-Symbol (`icon_motif.py`, neu erzeugt, auch
  `marke/calendula-icon*.png`), Begrüßungsbild (`bild/begruessung.py`, neu erzeugt) und `AccentColor` (#C24036 / dunkel #F2655A).
  Bei 60 px geprüft: zweifarbige Blüte bleibt lesbar.
- **Kern-Texte in 8 Sprachen.** Der Kern hat nur de/en. Calendula setzt jetzt über `texts:` alle Kern-Schlüssel, die sie zeigen kann:
  6 bisherige plus 42 neue (`core.*` in `texte/de_en.py` und `texte/uebersetzt.json`): Fragebogen (Zurück, Fortschritt, „1 von 5“,
  Weiter, Überspringen, Geburtsjahr, Preis-Satz am Ende in App-Wortwahl „Eintragen bleibt immer gratis“ statt „Auswertungen gehören zu
  Premium“), Altersgrenze `age.blocked.*`, `disclaimer.medical`, Bezahlseite (Jährlich/Monatlich, „pro Jahr/Monat“, Probezeit-Zeile,
  „entspricht … pro Woche“, Knopf-Zeilen, Kleingedrucktes, Wiederherstellen, Nutzungsbedingungen, Datenschutz, Lade-Fehler,
  Kauf-Meldungen), Abzeichen-Banner, Mitteilung vor Testende. Platzhalter wie im Kern (auch %1$@ … %4$@), geprüft gegen die
  Kern-Dateien; `CoreText.template` formatiert mit `String(format:)`, Texte ohne Werte enthalten kein „%“. **Sprachwahl unter „Ich“:**
  Der Kern liest seine Wortlaute nur beim Anlegen von `CoreServices`; darum legt `ZyklusApp` die Dienste beim Umschalten neu an
  (`config` und `paywall` sind jetzt berechnet, `T()` liefert die App-Sprache). Test `testCoreTextsComeFromAppStrings`.
  Hinweis: `disclaimer.medical` zeigt nur `CoreSettingsView`, die Calendula nicht nutzt (Z2 nahm an, er sei sichtbar); gesetzt ist er
  trotzdem, falls der Kern ihn später woanders zeigt.
- **Datenschutz-Manifest:** `NSPrivacyAccessedAPICategoryFileTimestamp` mit Grund C617.1 (Kern `ResultCache`, Vorbild GainPlate).
- **Store-Texte (8 Sprachen) und VORSTELLUNG:** Beispiel jetzt wie die App („ca. 25. Dez.“ und „Frühestens 24. Dez.“, immer als
  Schätzung). Abgrenzung zu Apple Health im ersten Absatz („mehr als eine einfache Zyklus-Anzeige“: fast 40 Merkmale, Bericht für die
  Frauenärztin, Verlauf je Zyklus, Kinderwunsch-Modus) ohne fremden Produktnamen (Regel der Store-Texte); mit Namen in der neuen
  Prüfnotiz für Apple (`appstore/README.md`). FR (vorher 3997/4000) zuerst gekürzt. Neu gezählt: Beschreibung DE 3968, EN 3815,
  FR 3973, ES 3907, IT 3952, PT 3952, NL 3922, PL 3938 (alle ≤ 4000); Werbetexte ≤ 165 von 170.
- **Kalender:** „Geschätzt · nicht zur Verhütung“ direkt unter der Legende (`cal.legend.note`, 8 Sprachen).
- **Mehrzahl:** eigene Einzahl-Texte und Auswahl im Code für `me.calc.cycles`, `me.calc.periods`, `report.preview.more`,
  `report.preview.pdf` und `report.preview.csv` (je `.one`).
- **Wortlaute:** `today.end` DE „Periode beendet“, EN „Period ended“, FR „Règles terminées“, ES „Regla terminada“, IT „Mestruazioni
  finite“, PT „Menstruação terminou“, NL „Menstruatie voorbij“, PL „Okres zakończony“. PL „dla ginekolożki“ (Begrüßung, Plan,
  Verlauf) und „PDF dla lekarki“. IT Ziel „Voglio un figlio“ (16 statt 20 Zeichen; Store-Text IT angepasst).
- **„+ Eintragen“** auf Heute und im Kalender: schlanke, ganz gefüllte Pille in Koralle, mittig, 48 pt hoch (`PillButtonStyle.slim`),
  statt vollbreit getönt mit Rand (DESIGN_STANDARD §1: „ein klarer Hauptknopf … Pillenform“).

**Nicht übernommen (mit Grund):**
- **Verlauf-Achse ab 20:** bleibt (v7/v14: bei 28, 29 und 30 Tagen trennt eine Achse ab 0 die Balken nicht sichtbar; die Achse ist
  beschriftet).
- **Menüleiste `classic`:** bleibt (`quiet` glich GainPlate, die schwebende Pille Leichtraum). Angeschnittener Inhalt ist seit v16
  durch die eigene Einlage über der Leiste gelöst; Strich und Trennlinie der Leiste sind Kern.
- **„Erst etwas auswählen.“** bleibt: Blindtest v11 wollte eine Erklärung, warum „Speichern“ ohne Auswahl nichts tut; ein nur
  ausgegrauter Knopf wirkte dort kaputt. Der Satz steht klein in Nebentext-Grau, nicht als Fehlermeldung in Rot.
- **Heller Orange-Knopf mit dunkler Schrift** (Z2-Vorschlag): nicht, weil Orange nicht erlaubt ist; gelöst über Koralle (oben).
- **Kalender-Schraffur / Legende auf 2 Zeilen, Begrüßung (fette Absätze, Lücke), Rosette auf der Bezahlseite:** nicht in dieser Runde;
  Begrüßung und Bezahlseite zeichnet der Kern.
- **Datenschutzseite (Platzhalter), Ja zu fruchtbaren Tagen, Eintrag in VARIANTEN.md:** liegen bei Niels bzw. beim Handbuch-Strang
  (STILREGISTER-Zeile „Calendula … Koralle GEWÄHLT“ gibt es schon; die App folgt ihr jetzt).
- **Neue Fotos** (alle Bildschirme, ES/PL, Bezahlseite in PL/FR): stehen aus; `entwuerfe/app-fotos-v17/` zeigt noch Orange und Serife.

### Korrekturen nach Blindtest v19 (19.12.)

Grundlage: `entwuerfe/app-fotos-v19/blindtest.md` (Urteil „teilweise / eher menschlich / teilweise zu ähnlich / 3 Verstöße / mit
kleinen Korrekturen“), `koordination/DESIGN_STANDARD.md` und `koordination/STILREGISTER.md` (cznay1, Calendula = Koralle #F2655A GEWÄHLT).

- **Eine Markenfarbe, Knopf heller.** Knopf und Kern-Akzent hell #C24036 → **#D0473C** (`Palette.action` = `coreAccent`). Grund:
  #C24036 lag mit ΔE2000 4,7 fast auf Rotstift #C62E3A (anderes Projekt, nicht änderbar). Gerechnet (WCAG, relative Leuchtdichte):
  weiße Schrift braucht Leuchtdichte ≤ 0,183; #D0473C hat 0,182 → **4,52:1** mit Weiß, als Text auf Weiß ebenfalls 4,52:1. Farbton
  (Lab) 34° wie #F2655A (32°), Rotstift 27°. Abstand ΔE2000: zu Rotstift **6,7** (vorher 4,7), zu #F2655A **10,4** (vorher 14,1).
  Der vorgeschlagene Bereich #D2473C–#D64B40 ist zu hell (4,46–4,25:1 mit Weiß). Heller geht mit weißer Schrift nicht.
  App-Flächen (Periode, Bogen, Streifen, Punkte) bleiben #F2655A.
  - Akzent-Text auf dem Grund: #D0473C hätte auf #F6F7F9 nur 4,21:1. Darum schreibt die App System-Akzent-Text (Leisten-Knöpfe,
    Auswahlen) in Text-Koralle #B8392F: `.tint(Palette.coralText)` in `RootView` (5,35:1 auf dem Grund) und `AccentColor` #B8392F /
    dunkel #FF8A80 (vorher #C24036 / #F2655A). Der Kern schreibt Akzent-Text in Calendula nur auf weiße Karten (Tarif-Zeile „7 Tage
    gratis“, Abzeichen-Banner; geprüft in `PaywallView`, `OnboardingFlow`, `Gamification`); auf seinem Grund #F2F2F7 nur Zeichen
    (4,05:1, Grenze für Zeichen 3:1).
  - Grenzfall im Kern (nur lesen, nicht änderbar): Untertitel einer gewählten Fragebogen-Kachel ist Weiß mit 85 % Deckkraft auf dem
    Akzent: mit #C24036 4,1:1, mit #D0473C 3,7:1. War schon vorher unter 4,5:1; Lösung nur im Kern (volle Deckkraft).
  - **Dunkelmodus:** Der Blindtest las „Weiß auf #F1675A (3,1:1)“. Gemessen in `Zyklus-9-heute-dunkel.jpg`: Die Schrift im Knopf ist
    fast schwarz (Bildpunkte #010000–#0D0000). `PillButtonStyle` (.coral und .slim) nimmt `Palette.onAction` = dunkel #0B0B0F,
    der Kern `theme.onAccent` = `onCoreAccent` = dasselbe; `readableInDarkMode` hellt #F2655A nicht auf (Leuchtdichte 0,29 > 0,26).
    Kontrast **6,35:1**. Keine Änderung nötig.
  - Test `testCoralContrastsAfterReviewZ2` angepasst (alle Text-Paare hell und dunkel ≥ 4,5:1, dazu Tinte und Nebentext auf dem
    Grund; Akzent auf dem Grund und auf #F2F2F7 als Zeichen ≥ 3:1), neu `testButtonCoralIsLighterThanBefore` (Leuchtdichte 0,175 bis
    0,1834, Fläche `coral` = #F2655A).
- **Hintergrund.** DESIGN_STANDARD §1 wörtlich: „Hintergrund: Weiß #FFFFFF oder sehr helles kühles Grau (#F6F7F9 … #FAFAFB).“
  `Palette.bg` ist schon #F6F7F9 (der Blindtest maß #F4F8FB, JPEG ±3). Der Kern-Grund (Begrüßung, Bezahlseite) kommt aus
  `backdrop: .grouped` = System-Grau #F2F2F7 und lässt sich über Rezept/Theme nicht auf #F6F7F9 stellen: Die einzige andere Wahl ist
  `.plain` = Weiß, dann stünden die weißen Kern-Karten (Tarife, Kacheln) ohne Kante auf Weiß, und die Aufbau-Variante änderte sich.
  App-Grund bleibt #F6F7F9, der erlaubte Wert am nächsten am Kern-Grund. **Offen (Kern-Strang):** eigene Grundfarbe im `Theme`.
- **Kalender, Periode im Nachbarmonat.** Der 30. Nov. stand blassrosa, die Legende zeigt kräftiges Koralle. Jetzt ist das Band in
  voller Farbe und nur die Ziffer gedimmt (`DayCell`: Deckkraft 0,4 nur auf der Ziffer, nicht auf Bändern, Eintrags-Punkt und
  Auswahlkreis). Begründung: Die Ziffer sagt „anderer Monat“, das Band „Periode“ – eine Bedeutung je Zeichen, wie im iPhone-Kalender.
  Im Nachbarmonat stehen ohnehin nur eingetragene Bänder (Regel v15), keine Vorausberechnung, also nichts, was blass bleiben müsste.
- **Kalender-Legende auf 2 Zeilen.** Knappe Wörter neben den Zeichen: „Periode“, „erwartet“ (Punkte + Streifen), „fruchtbar ·
  Eisprung“, „Eintrag“ (nur mit Eintrag im Raster, wie bisher), dazu „Geschätzt · nicht zur Verhütung“ als letzter Eintrag im selben
  Fluss statt eigener Zeile. Deutsch: Zeile 1 die drei Zeichen, Zeile 2 Eintrag und Hinweis (vorher 4 Zeilen). Neue Schlüssel
  `cal.legend.period`, `cal.legend.forecast`, `cal.legend.fertile`, `cal.legend.fertileOvulation` (8 Sprachen). Bedienungshilfe
  (VoiceOver je Tag) behält die langen Wörter.
- **Geschützte Leerzeichen** (NL „ca. / 25 dec“, „5 / dagen“): `NoBreak` in `L10n.swift`, beim Zusammensetzen in allen Sprachen –
  „ca. 25. Dez.“ (`NextPeriod.dateText`, auch Zeitleiste im Kalender), „in 6 Tagen“, das Datum in „Frühestens …“, „Erwartet war …“,
  „Geschätztes fruchtbares Fenster: …“, „… ab Sa., 19. Dez.“, und Zahl + Einheit sowie „Ø 5“ in „Dauer Ø 5 Tage“. Die Übersetzungen selbst behalten normale
  Leerzeichen. Test in `testNextPeriodIsOneSourceForAllScreens`.
- **PT Kartentitel** („sábado, 19 de / dezembro“ neben „Dia do ciclo 24“): `dayHeader` in `CalendarView` – Datum und Zyklustag in
  einer Zeile, wenn beides ungekürzt passt (`ViewThatFits`, ohne `minimumScaleFactor`), sonst der Zyklustag unter dem vollen Datum.
  Kein gekürztes Datum: der Wochentag bleibt ausgeschrieben, wie in DE.
- **IT/PT Reiter** „Agenda“ → „Calendario“ / „Calendário“ (10 Zeichen wie FR „Calendrier“, das in der Leiste ohne Umbruch steht).
- **FR Bogen-Label** „aujourd’hui“ berührte den Heute-Punkt: Der Kartenrand schob das Wort zurück auf den Punkt. Jetzt prüft
  `CycleArc` eine Sperrfläche um den Punkt (Punkt + 2 pt); reicht das Wort hinein, steht es über dem Punkt, mindestens 6 pt über dem
  Hof und 4 pt über dem Bogen. Kein Kürzel („auj.“). DE „heute“ und EN „today“ bleiben außen daneben.
- **FR „Accueil“ in der Liste** (Fehler 3): seit `133bdd62a` eigener Schlüssel `today.title` („Aujourd’hui“) für Titel und
  Listenzeile; die FR-Fotos v19 stammen von davor. Der Reiter bleibt bewusst „Accueil“ (kurz, Leiste).

**Nicht in dieser Runde:** Reiter-Markierung auf der Kante (Fehler 8, Kern `TabShell`), Begrüßung fett/Rosette (Kern), Eintragen-Kopf
als Textknöpfe, „Als Tabelle anzeigen“ in Grau. Neue Fotos stehen aus.

### Korrekturen nach Blindtest v21 (19.12.)

Grundlage: `entwuerfe/app-fotos-v21/blindtest.md` (Urteil „teilweise / eher KI-Standard (knapp) / teilweise zu ähnlich /
4 Verstöße / mit kleinen Korrekturen“), Maßnahme 3 (Kleinfehler F1–F5) ganz, Maßnahme 2 zum ersten Teil.

- **F1 Kalender-Legende:** „Geschätzt · nicht zur Verhütung“ stand im selben Fluss direkt hinter „Eintrag“ (DE, PT: las sich
  wie „Eintrag geschätzt“), in IT in eigener Zeile. Jetzt in allen Sprachen immer eigene Zeile unter den Legenden-Einträgen
  (`CalendarView.legend`: VStack aus `FlowRows` mit den Zeichen und darunter der Hinweis, klein, Nebentext-Grau).
- **F2 Menüleiste:** Auf allen Heute-Fotos (hell und dunkel) lief Text bis an den roten Reiter-Strich („Do. 10. Dez.“ wirkte
  durchgestrichen) – die Einlage `fadesAboveTabBar()` aus v16 war auf den Fotos nicht zu sehen. Sie hing am `ScrollView`
  innerhalb des `NavigationStack`; vermutlich kam die Einlage des Kerns (Platz für die Leiste) dort nicht an, und der Streifen
  lag hinter der Leiste. Jetzt hängt sie außen am `NavigationStack` (Heute, Kalender, Verlauf, Ich), direkt in der Kette mit
  der Einlage des Kerns. Deckender Grund `Palette.bg` direkt über der Leiste von 12 auf **16 pt** (`Leicht.barGap`), darüber
  20 pt Verlauf (`Leicht.fadeHeight`, vorher 28). Strich und Trennlinie selbst bleiben Kern (`TabShell.classicBar`).
  Am nächsten Fotolauf prüfen.
- **F3 Trennpunkt nie am Zeilenende:** NL „Menstruatie over 6 dagen ·“ / „ca. 25 dec“. Jetzt steht vor jedem „·“ ein
  geschütztes Leerzeichen, danach ein normales (`NoBreak.dot` = „\u{00A0}· “): in allen Texten aus `T()` (`NoBreak.dots`,
  also auch übersetzte Vorlagen wie `today.next` „Menstruatie %1$@ · %2$@“, `cal.legend.note`, `note.estimate`) und beim
  Zusammensetzen (`ForecastText`, `EntrySummary`, Tageskarte im Kalender, Verlauf-Kopfzeile und Tabelle). Die Übersetzungen
  selbst behalten normale Leerzeichen. Test `testDotSeparatorNeverEndsALine` (8 Sprachen: nie „ ·“ mit normalem Leerzeichen).
- **F4 „heute“ am Bogen:** DE „heute“ stand rechts neben dem Punkt, NL „vandaag“ darüber (der Kartenrand schob es), FR
  „aujourd’hui“ fehlte auf dem v21-Foto ganz (außen kein Platz, innen sperrt der Mitteltext). Nachgerechnet (Karte 321 und
  358 pt breit, Tag 24 von 29): außen neben dem Punkt passen nur Wörter bis etwa 40–50 pt, innen nie (Mitteltext 160 pt
  breit). Einheitliche Regel für alle Sprachen: immer außen, die Lage auf dem Bogen auf 26 % bis 74 % begrenzt
  (`labelT = min(max(todayT, 0.26), 0.74)`). Auf den flachen Enden steht das Wort damit außen schräg über dem Punkt, in jeder
  Sprache an derselben Stelle; dort ist auch für „aujourd’hui“ Platz. Bei Tag 24/29 (83 %) steht „heute“ jetzt oben rechts
  über dem Punkt statt daneben. Eine Zeile, keine neue Rechnung; „innen“ bleibt nur als Notfall, falls außen etwas im Weg ist.
- **F5 Verlauf-Achse:** rechts stand „33 Tage“, die Zahl damit gut 45 pt vor dem Balkenende. Jetzt nur „33“, rechtsbündig am
  Ende der Balkenfläche (gleiche Spalten wie die Balken); die Einheit „Tage“ steht schon im Kopf der Karte. Die
  Bedienungshilfe sagt weiter „Achse von 20 bis 33 Tagen“.
- **Heute neu geordnet (Maßnahme 2, Teil 1):** „+ Eintragen“ ist die letzte Zeile der Bogen-Karte (unter „Wie berechnet?“),
  nicht mehr eine Pille zwischen zwei Karten. Ohne Vorausschau (Pause, noch keine Periode) bleibt der Knopf unter der
  ersten Karte. **Kalender:** Raster und Legende liegen nicht in einer Karte; der Knopf steht schon direkt unter der Legende
  und bleibt dort.

**Bewusst nicht geändert (Regeln/Register, oben begründet):**
- Knopf-Koralle **#D0473C** mit weißer Schrift (Blindtest: „#D1493B statt #F2655A“): heller geht mit weißer Schrift nicht
  (4,52:1, Grenze Leuchtdichte 0,183; Abschnitt „Korrekturen nach Blindtest v19“). Flächen bleiben #F2655A.
- **Himmelblau für fruchtbare Tage** (Maßnahme 1, Verstoß 2): Datenfarbe, Branchenkonvention, kein zweiter Akzent; Orange ist
  im STILREGISTER an andere Apps vergeben (Abschnitt „Prüfung Zugang 2 übernommen“).
- **Verlauf-Achse ab 20** (v7/v14): bei 28, 29 und 30 Tagen trennt eine Achse ab 0 die Balken nicht sichtbar.
- **Menüleiste `classic`** (Strich über dem Reiter): Kern; `quiet` glich GainPlate, die schwebende Pille Leichtraum.

**Nicht in dieser Runde:** 7-Tage-Streifen statt „Letzte Einträge“ und Bogen-Tagesstriche (Maßnahme 2, Teil 2), Punkt
„heute“ in Akzent (F6), Fußlinks der Bezahlseite (F7, Kern), Eintragen als Chip-Wand, Begrüßung (Kern). Neue Fotos stehen aus.

### Korrekturen nach Blindtest v22 (19.12.)

Grundlage: `entwuerfe/app-fotos-v22/blindtest.md` (Urteil „teilweise / menschlich (knapp) / nein / 4 leichte Verstöße /
mit kleinen Korrekturen“). Behoben: F1, F2, F3, F5, Maßnahme 2 (Auswahlfelder) und Maßnahme 3 (Nebentext, Bogen, Symbole).

- **F1 Ausblendung endete über der Leiste – Ursache im Kern gefunden.** `TabShell` hält unter jeder Seite `barHeight` frei
  (`safeAreaInset`). Der Wert kommt aus `BarHeightKey`: Startwert 72 pt, `reduce` nimmt das Maximum. Die Seiten im
  `TabView` setzen keinen Wert und bringen den Startwert 72 mit, die klassische Leiste ohne Knopf misst ca. 50 pt (Strich 3 +
  5 + Zeichen + 5 + Wort, `minHeight: 50`) – es bleibt bei **72 pt**. Die Einlage der App saß damit ca. 22 pt über der
  Leiste. Gemessen auf `Zyklus-3-heute.jpg` (900 px = 844 pt): deckender Grund bis ca. 740 pt, Leiste ab ca. 760 pt,
  dazwischen „Do. 10. Dez.“ scharf. Lösung (nur App, eine Zeile Layout): Der deckende Grund unter der Ausblendung steht
  nach unten **120 pt** über (`Leicht.underBar`, Hintergrund größer als die Ansicht, oben bündig) und reicht damit in
  jedem Fall bis unter die undurchsichtige Leiste (`systemBackground`), die ihn dort abdeckt. Keine Messung, keine
  Preference, keine GeometryReader. Folge: über der Leiste jetzt 20 pt Verlauf + 16 pt Grund + 22 pt Lücke = ca. 58 pt
  ruhiger Grund; misst der Kern einmal genau, schrumpft das von selbst auf 36 pt. **Für den Kern-Strang:** `BarHeightKey`
  sollte als Startwert 0 haben (oder `reduce` den Startwert nicht einrechnen); sonst ist der Platz bei jeder Leiste unter
  72 pt zu groß.
- **F2 NL „Menstruatie over 6 dagen ·“ / „ca. 25 dec“.** Geprüft: Der Satz kommt aus `today.next` („Menstruatie %1$@ ·
  %2$@“) über `T(key, args)` = `String(format: T(key))`, läuft also durch `NoBreak.dots`; der Punkt war richtig an „dagen“
  gebunden (geschütztes Leerzeichen davor). Genau das erzeugt bei zu langer Zeile den Punkt am Zeilenende – Schutz allein
  kann es nicht lösen. Jetzt: Passt die Hauptzeile in eine Zeile, steht sie mit „·“; sonst stehen die Teile untereinander
  **ohne** Punkt (`TodayView.mainLine`, `ViewThatFits` nur über die Breite, ohne `minimumScaleFactor`; Teile aus
  `NoBreak.parts`). VoiceOver liest den ganzen Satz.
  **Waise „5 dagen“:** Der Schutz griff – „5 dagen“ war gebunden und brach deshalb als Ganzes um. Ursache war die
  „·“-Kette „Vanaf 24 dec mogelijk · Duur gemiddeld 5 dagen“ in einer Zeile. Gelöst mit Maßnahme 3 (unten): beide Teile
  stehen als eigene Zeilen im Ausklapper.
- **F3 FR Reiter:** `tab.today` FR „Accueil“ → **„Aujourd’hui“** (gleich dem Seitentitel). Breite geschätzt (11 pt
  halbfett): „Aujourd’hui“ ca. 62 pt, „Calendrier“ ca. 54 pt, Reiter (390 − 16) ÷ 4 = 93 pt (iPhone SE 90 pt). Passt bei
  Standardschrift mit ca. 30 pt Luft. Grenzfall: größte normale Textgröße (xxxL, 17 pt) auf 375-pt-Geräten ca. 95 pt –
  dort kann der Reiter zweizeilig werden (Kern `TabTitle`, `lineLimit(2)`); ab Bedienungshilfe-Größen zeigt der Kern nur
  das Zeichen. Test `testTodayTabMatchesPageTitle` (DE, EN, FR, ES, IT, PT, NL; PL bleibt „Dziś“/„Dzisiaj“).
- **F5 Kalender-Legende:** fest **zwei Spalten** in allen Sprachen (`Grid`, Zeile für Zeile ausgerichtet; ein langes Wort
  bricht in seiner Spalte um). Vier Arten = 2 × 2, drei Arten = 2 + 1 links. Der Hinweis „Geschätzt · nicht zur
  Verhütung“ bleibt eigene Zeile darunter.
- **Maßnahme 3 – Nebentext:**
  - Heute: höchstens **eine** graue Zeile unter der Hauptzeile. „Frühestens 24. Dez.“ und „Dauer Ø 5 Tage“ stehen als
    zwei eigene Zeilen (ohne „·“) im Ausklapper „Wie berechnet?“ über der Begründung (`ForecastText.more`). Die graue Zeile
    bleibt nur, wo sie die Lage erklärt: während der Periode („Nächste Periode voraussichtlich ab …“), bei Verspätung
    („Erwartet war …“) oder im Kinderwunsch / fruchtbaren Fenster.
  - Bogen: **drei** statt vier Beschriftungen. Entschieden: „heute“ entfällt, „nächste Periode“ bleibt. Grund: Die Zahl in
    der Mitte sagt schon, wo heute ist (Blindtest: „doppelt“), und der schwarze Punkt ist überall der Heute-Kreis; den
    hohlen Ring erklärt nur „nächste Periode“, die Zeile darunter nennt das Datum, nicht die Stelle. Nebenbei entfällt die
    Platzsuche für „aujourd’hui“, die in v19–v21 dreimal Ärger machte.
  - Nicht geändert: „Deine Werte“ unter Ich (je Wert eine Quelle: „berechnet aus 5 Zyklen“ oder „selbst gesetzt“ – das
    ist je Zeile echte Information), Verlauf-Kopf (schon nur eine graue Zeile).
- **Maßnahme 3 – ein Symbolstil:** `LineIcon` (Umriss, `.light`, 19 pt, 26 × 26) jetzt überall in Nebentext-Grau, auch an
  den Überschriften beim Eintragen (vorher Tinte, Ich Grau – las sich als zwei Stile). Abzeichen `drop.fill` /
  `doc.text.fill` → `drop` / `doc.text`. Nicht von der App aus: gefüllte rote Symbole der Begrüßung und die Schleife der
  Bezahlseite zeichnet der Kern. Die Tropfen der Blutungs-Stufen bleiben gefüllt (Datenzeichen, Koralle).
- **Maßnahme 2 – Eintragen:** Auswahlfelder **ohne Rand**: ungewählt ruhige Fläche `Palette.chipFill` hell #F0F1F4 (zum
  weißen Blatt 1,13:1), dunkel #24252B (1,17:1); Tinte darauf 16,7:1 bzw. 13,9:1. Gewählt Koralle-Tönung `coralSelect`
  #FBD9D5 mit Schrift #A8322A (**5,07:1**), dunkel #4A2220 / #FF9A90 (6,67:1), weiter mit Haken und halbfett (Auswahl
  auch ohne Farbe erkennbar). Himmelblau-Gruppen ebenso ohne Rand. Blutung bleibt die Tropfen-Stufe (1–4 Tropfen),
  ebenfalls randlos. In der hellen Kinderwunsch-Karte (#F6F7F9) sind die Felder weiß. „keine Blutung“ / „nichts davon“
  bleiben die zurückhaltende Text-Kapsel mit gestricheltem Rand, jetzt ohne Fläche; gewählt getönt ohne Rand.
  Gilt auch für „Mein Ziel“ unter Ich (Blindtest: „nur Fläche oder nur Rand“) und die Auswahl im Bericht. Test
  `testBorderlessChipsKeepContrast`.
- **Tests:** `testNextPeriodIsOneSourceForAllScreens` angepasst (keine graue Zeile, zwei Zusatzzeilen ohne „·“, „5“ mit
  geschütztem Leerzeichen), neu `testMainLineSplitsAtDotInAllLanguages` (8 Sprachen: genau zwei Teile, zweiter Teil =
  Datum), `testTodayTabMatchesPageTitle`, `testBorderlessChipsKeepContrast`.

**Nicht in dieser Runde:** F4 Bezahlseite (Kern), Begrüßung fett/Symbole (Kern), Schalter-Farbe unter Ich, Ringelblume
statt Schleife (Kern). Neue Fotos stehen aus.

---

## Teil C – Sprachen und offene Hürden

### Sprachen (8)
- **Gebaut:** Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch (Portugal), Niederländisch und Polnisch. Die Sprache
  lässt sich unter Ich → Sprache sofort umstellen. Die Texte stehen in `texte/de_en.py` und `texte/uebersetzt.json`, daraus entstehen
  die Dateien in `Resources/*.lproj`.
- **Gegengelesen** am 17.12. (`texte/gegenlesen-2026-12-17.md`): 326 Texte, **63 Korrekturen**, darunter:
  - Französisch und Spanisch: „règle/regla“ (auch „Periode“) beim Lineal ersetzt.
  - Polnisch: „Szacunek“ (auch „Respekt“) für „geschätzt“ ersetzt.
  - Muttersprachler haben die Texte **nicht** gelesen. Das ist eine offene Prüfung, siehe `appstore/README.md` Punkt 5.
- **Sprachfotos** (Heute und Kalender) gibt es für Französisch, Italienisch, Portugiesisch und Niederländisch. Für Spanisch, Polnisch und
  Englisch gibt es keine eigenen Fotos in diesem Ordner.
  - In Französisch, Italienisch und Portugiesisch brachen die Menüpunkte früher (schwebende Leiste) um und waren gekürzt. Mit der klassischen Leiste stehen wieder die vollen Wörter: fr „Aujourd’hui“ (seit v22), it/pt „Calendario“/„Calendário“ (seit v19).
  - Ein neuer Fotolauf zeigt: Die Menüpunkte brechen nicht mehr um (`UEBERGABE.md`).

  ![fr Heute](entwuerfe/app-fotos-sprachen/Zyklus-L-fr-heute.jpg) ![it Kalender](entwuerfe/app-fotos-sprachen/Zyklus-L-it-kalender.jpg) ![nl Heute](entwuerfe/app-fotos-sprachen/Zyklus-L-nl-heute.jpg) ![pt Kalender](entwuerfe/app-fotos-sprachen/Zyklus-L-pt-kalender.jpg)
- **App-Store-Texte** gibt es in 8 Sprachen (`appstore/`). Alle bleiben innerhalb der Zeichengrenzen.

### Offene Hürden (bleiben bei Niels oder sind noch Annahme)

| Hürde | Stand | Was nötig ist |
|---|---|---|
| **App-Eintrag bei Apple** (App Store Connect: Calendula · com.nielspiter.zyklus · SKU zyklus · Deutsch) | Steht in `koordination/FUER_NIELS_AM_ENDE.md` (cznay1). Ohne den Eintrag scheitert das Hochladen zu TestFlight. | Niels legt den Eintrag an, danach wird das Hochladen wiederholt. |
| **Fruchtbare Tage anzeigen** | **Annahme „ja“.** Immer „geschätzt“ und „nicht zur Verhütung“. Die Anzeige ist an (`FertileWindow.enabled = true` in `Sources/Models.swift`), unter Ich zusätzlich abschaltbar. | Ja des Inhabers vor der Veröffentlichung (Frage `zyklus-fruchtbar`, `koordination/HUERDEN.md`). Ohne Ja: Schalter auf aus und die Zeilen in den Store-Texten streichen (`appstore/README.md` Punkt 1). |
| **Marke „Calendula“** (Klassen 9/44) | Nur Websuche, nicht rechtlich geprüft. In Klasse 3 gibt es Kosmetik-Marken, calendula.com ist belegt. | Recherche bei DPMA, EUIPO und USPTO vor der Veröffentlichung (`koordination/HUERDEN.md`). |
| **Kern-Zeile „Beispielpreise, nur für Bildschirmfotos.“** auf der Bezahlseite | Erscheint nur in der Testfassung für Fotos, ist aber auf den Fotos sichtbar (B7). Der Kern darf von dieser App aus nicht geändert werden. | Store-Fotos der Bezahlseite ohne diese Zeile machen (Kern-Strang) oder die Bezahlseite nicht als Store-Foto verwenden. |
| Datenschutzerklärung | Name, Anschrift und E-Mail fehlen in `docs/zyklus/privacy.html`. | Niels trägt die Angaben ein. |
| Design-Prüfung | Erledigt (19.12.): Blindtest v24 „ja / menschlich / nein“, App Store mit kleinen Korrekturen; Feinschliff danach umgesetzt. Offen nur im Kern [B]: Begrüßung fett, Grund #F2F2F7, Links der Bezahlseite untereinander. | – |
| Medizinprodukt-Abgrenzung | Einschätzung „kein Medizinprodukt“ ohne Fachprüfung (`APP.md`). | Bleibt Annahme. Rechtsfrage liegt beim Inhaber. |

## Abschluss nach Blindtest v24 (19.12.)

Blindtest: `entwuerfe/app-fotos-v24/blindtest.md` (unabhängig, nur Fotos).

**Ziel erreicht:**
- Leicht, modern, hochwertig: **ja** (auf dem Niveau von Clue und Cal AI).
- Menschlich: **menschlich**, mit Resten von Schablone (Ich-Liste, Chip-Raster).
- Zu ähnlich: **nein** (Halbbogen mit Raute unterscheidet sich von Flo, Clue und Apple Health).
- App Store (Gestaltung): mit kleinen Korrekturen, nichts blockiert.

**Letzte Korrekturen:**
- **Kalender, Legende (F1):** „früher möglich“ (Punktlinie) und „erwartet“ (Strichelung) stehen jetzt als zwei Einträge mit je
  eigenem Zeichen da. Jeder Eintrag erscheint nur, wenn sein Zeichen im Monat vorkommt (`CalendarLegend.kinds` in
  `Sources/Ruler.swift`, Test `ZyklusTests`). Die Texte gab es schon in 8 Sprachen (`legend.possible`, `cal.legend.forecast`).
- **Eintragen (F4):** „Erst etwas auswählen.“ hing rechts unter dem Speichern-Knopf. Jetzt steht der Satz in einer eigenen,
  zentrierten Zeile unter der Kopfzeile, innerhalb der 20 pt Rand. Das ist ruhiger, weil der Satz nicht an einem einzelnen Knopf hängt.
- **Ich, „Wofür nutzt du Calendula?“ (F5):** Die gewählte Option hat jetzt zusätzlich einen 1,5-pt-Rand in Koralle. Damit ist die
  Auswahl nicht nur an der Farbe erkennbar. Der Rand liegt innen und ändert die Breite nicht. Kontrast der Schrift #A8322A auf
  #FBD9D5: 5,1:1 (dunkel #FF9A90 auf #4A2220: 6,7:1).

**Bewusst nicht geändert:**
- **„heute“ am Bogen (F2):** Die Beschriftung bleibt weg. In v22 hat sie in Französisch Probleme gemacht (Platz und Überlappung mit
  den anderen Beschriftungen am Bogen). Die große Zahl in der Mitte („Tag 24“) erklärt den Punkt: Er steht an genau diesem Tag.

**Offen im Kern (nicht von dieser App aus änderbar, [B]):**
- Begrüßung: Nutzen-Texte fett. Gewünscht ist Fließtext regular, nur der Anfang fett.
- Begrüßung und Bezahlseite: Grund #F2F2F7 (iOS-Gruppengrau) statt App-Grau #F4F8FB.
- Bezahlseite: drei Links untereinander. Gewünscht ist eine Zeile „Wiederherstellen · Bedingungen · Datenschutz“.
