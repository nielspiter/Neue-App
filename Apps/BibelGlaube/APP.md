# Lucevia (früher Bibel & Glaube)

**Name:** Lucevia in allen Sprachen (Anzeigename, Bezahlseite „Lucevia Plus“, Store), Untertitel je Sprache und Logo in `marke/README.md`.
Ordner `Apps/BibelGlaube`, Bundle-ID, Abo-IDs und Web-Adressen behalten den alten Namen.
**App-Symbol:** stammt aus `marke/logo-gewaehlt-lucevia-hell.png` (Öllampe), nicht mehr aus `icon_motif.py`.

**Zweck:** Täglich in der Bibel lesen, Leseplänen folgen, Verse markieren, Notizen und Gebete festhalten. Still, privat, ohne Konto.

- Zielgruppe: Christen und Suchende im deutschsprachigen Raum (später Englisch mit der Berean Standard Bible).
- Bundle-ID: `com.nielspiter.bibelglaube` · Proxy-ID: keine (die App braucht keine KI und kein Netz).
- Abos: `bibelglaube.premium.yearly` 24,99 €/Jahr · `bibelglaube.premium.monthly` 3,99 €/Monat · 7 Tage Gratis-Test · kein Wochenabo.
  Preis nach der Preis-Regel (Leitbild gratis → bezahltes Umfeld Scroll The Bible / Bible Chat, `LEITBILD.md` Abschnitt 5);
  „Schon erledigt“, Einspruch möglich.
- Gratis für immer: ganze Bibel lesen, Vorlesen, Vergleichen, Suche, Tagesvers, ein Leseplan gleichzeitig, Markieren, Lesezeichen, bis zu 5 Notizen, ein Gebetsanliegen.
  Mit Abo: mehrere Lesepläne gleichzeitig, Notizen und Gebetsanliegen ohne Grenze, Notizen als Text teilen.
- Texte: acht vollständige, gemeinfreie Übersetzungen, je Sprache eine (`LIZENZ.md`).
- Markenzeichen: das aufgeschlagene Buch mit 66 Blättern, eines je Buch der Bibel (`OpenBook`, Rechnung `BookFan`). Links liegt, was vor der aufgeschlagenen Stelle steht, rechts diese und was danach kommt. Oben stehen die Kapitel des Tages (`BookLeaf`): Tipp darauf liest oder hakt ab, Tipp auf das Buch öffnet „Dein Buch“ (`BookSheet`, erklärt die Zeichen). Gold (Goldschnitt) heißt überall „gelesen“, das Lesebändchen „hier bist du“, farbige Reiter sind eigene Markierungen. Dieselbe Sprache im Kleinen: `LeafStrip` (Kapitel im Leser, Tage eines Plans), `LeafCell`, `LeafMark`.
- Voller Bestand (goldene Linien, bunte Reiter) nur auf „Ich“ und in „Dein Buch“, dazu das Beispiel der Begrüßung; sonst `showsStock: false`: allein die Blätter des Tages.
- Haarlinie an Kopf und Fuß nur, solange Inhalt darunter durchrollt (`scrollEdges`, `bottomAction`, `bottomBar`, `subPage`).
- Die Bezahlseite des Kerns ist nirgends erreichbar: Er öffnet sie nur aus Foto-Ablauf und Kern-Einstellungen, beides nutzt die App nicht; `-showPaywall` zeigt die eigene.
- Lesen: Versnummern in der Randspalte, große Kapitelzahl, Markierung nur hinter den Zeilen, nächster Schritt am Ende des Kapitels.
- Pläne: Offene Tage werden benannt („Tag 5 und 6 offen“) und unter „Alle Tage“ mit „offen“ markiert. Gratis-Grenzen (ein Plan, fünf Notizen, ein Gebet) stehen als „Plus“ da, bevor jemand tippt.
- Entdecken: Suche, Thema des Tages, alle Themen. Gebete liegen unter „Ich“.
- Unterseiten: eigener Kopf (`subPage`), Wischen vom Rand bleibt über `SwipeBack` erhalten, im Leser über eine eigene Geste.
- Vorlesen: Stimme des iPhones, ohne Internet; geht auf Pause, wenn die App in den Hintergrund geht (kein Hintergrund-Ton angemeldet).
- Lesetag und gelesenes Kapitel: letztes Kapitelende gesehen und mindestens 15 Sekunden geöffnet, ganz gehört, im Plan abgehakt oder Vers markiert.
- Aufbau-Variante: eigene Menüleiste mit fünf Reitern ohne Kamera-Knopf (Leitbild-Menü); Einstieg `planThenMain`; Bezahlseite, Einstellungen und Begrüßung als eigene Seiten (Gründe unten).
  Noch keine Zeile in `docs/VARIANTEN.md` (bitte beim Kern-Strang eintragen lassen).
- Daten: nur auf dem iPhone (SwiftData). Kein Teilen über iCloud (Inhaber 13.12.). Teilen eines Verses nur über das Teilen-Menü von iOS.
- Restrisiko ohne Prüfung: Keine Aussage „von einer Bibelgesellschaft geprüft“ oder „theologisch geprüft“; Druckfehler der
  gemeinfreien Vorlage bleiben möglich. Pläne und Einleitungen sind eigene, schlichte Texte ohne Lehraussagen.

- Bibeltexte: `tools/bibel/erzeugen.py` schreibt sie aus den Quelldateien, `tools/bibel/pruefen.py` belegt jedes Zeichen (`LIZENZ.md`). Nie von Hand ändern.
- Markierungen aus der alten Zählung (FR, ES, NL, PL, je ein Vers DE und IT) rechnet `Upgrade` beim ersten Start einmal um (`umrechnung.txt`); fallen zwei auf
  einen Vers, werden Notizen aneinandergehängt. Vorsorge: Alle bisherigen Uploads zu TestFlight sind gescheitert, die alte Fassung lief auf keinem Gerät.
- Der Start eines Leseplans zählt ebenso als Kalendertag (`PlanEnrollment.startKey`).
- Schriftgröße: Die App wächst bis „Bedienungshilfen 3“; darüber brächen lange Buchnamen mitten im Wort. Der Bibeltext wächst im Leser über „Aa“ weiter.
- Lesetage zählen als Kalendertag („2026-12-22“), nicht als Zeitpunkt: Reisen über Zeitzonen unterbrechen die Serie nicht.
- Texte: nur `werkzeuge/texte.py` und `werkzeuge/sprachen/*.json` ändern, dann `python3 werkzeuge/texte.py`. Französisch und Portugiesisch duzen.

## Eigene Seiten statt der des Kerns
- `WelcomeView` (Begrüßung): Das Buch wird einmal golden; die Erklärseite des Kerns kann nur ein Symbol zeigen.
- `PlusView` (Bezahlseite): Datum und Anrede in der Sprache der App, das Buch mit einem stehenden Blatt je Plan statt Funkelsymbol, alles bis zum Knopf auf einem Blick. Gekauft wird
  über `Purchases` des Kerns; dieselben Regeln (abgebuchter Betrag groß, Jahr vorausgewählt, Schließen immer möglich, kein zweites Angebot).
- `SettingsView`: Zeilen mit Haarlinien ohne Kästen, Abo nach „Lesen“ mit drei gleichen Zeilen statt farbigem Band, „Alle Daten löschen“ ganz unten; alle Pflichtteile des Kerns sind enthalten.
- Folge: Ändert der Kern diese drei Seiten, muss diese App von Hand nachziehen.

## Startargumente nur für Bildschirmfotos (mit `-seedDemo YES`)
`-showPlus YES` (eigene Bezahlseite, Beispielpreise nur im Entwicklungsbau), `-shotScrollTo subscription`, `-shotReminderBlocked YES`,
`-shotMorePlans YES` (zwei weitere laufende Pläne), `-showDayDone`, `-showBook`, `-showTools`, `-showCompare`, `-showEnd`, `-showPicker`, `-showPrayers`, `-showSettings` (je `YES`), `-showPlan <Kennung>`,
`-shotDeleted YES` (alles gelöscht); ohne Beispieldaten: `-shotQuestions YES` (Begrüßung überspringen).
Beispieldaten ersetzen vorhandene; die Uhr der App steht damit auf dem 27. Dezember 2026 (`DemoData.freezeClock`).

## Wünsche an den Kern
- `TabShell` ohne Kamera-Knopf und mit fünf Reitern (die App nutzt bis dahin eine eigene Leiste `BibleTabBar`).
- Erledigt im Kern und hier benutzt: `usesAI: false`, Sprache der Kern-Texte (`CoreText.apply`, Aufruf in `AppRecipe.makeCore`), Seitenfarbe
  (`theme.page`), Wiederherstellen mit eigenem Ausgang „App Store nicht erreichbar“, Erinnerung zwei Tage vor Ende des Gratis-Tests.
- Bezahlseite: eigene Ansicht statt
  Kopfsymbol, „Käufe wiederherstellen · Nutzungsbedingungen · Datenschutz“ in einer Zeile, Dunkel-Grund #0B0B0F, Anzeige auch über einer Vollbildseite.
- Französische Texte siezen, Lucevia duzt: Anrede je App wählbar.
- Erklärseite im Fragebogen mit eigener Ansicht statt nur Symbol; Abo-Block der Einstellungen ohne farbiges Band und ohne festes Funkelsymbol.
  Gibt es das alles, kann Lucevia die drei eigenen Seiten wieder abgeben.
- Name des Abos („Lucevia Plus“ statt „Premium“) als Einstellung statt Ersetzung in den Texten.

## Offen
- Echte Reiternamen des Leitbilds am iPhone abgleichen; Wahl des Inhabers auf der Entwurfsseite.
