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
- Markenzeichen: Bücherregal mit den echten 66 Büchern, Breite nach Länge des Buchs (`BookShelf`, Rechnung `Shelf`).
- Vorlesen: Stimme des iPhones, ohne Internet; hört auf, wenn die App in den Hintergrund geht (kein Hintergrund-Ton angemeldet).
- Lesetag und gelesenes Kapitel: letztes Kapitelende gesehen und mindestens 15 Sekunden geöffnet, ganz gehört, im Plan abgehakt oder Vers markiert.
- Aufbau-Variante: eigene Menüleiste mit fünf Reitern ohne Kamera-Knopf (Leitbild-Menü); Einstieg `planThenMain`; Bezahlseite, Einstellungen und Begrüßung als eigene Seiten (Gründe unten).
  Noch keine Zeile in `docs/VARIANTEN.md` (bitte beim Kern-Strang eintragen lassen).
- Daten: nur auf dem iPhone (SwiftData). Kein Teilen über iCloud (Inhaber 13.12.). Teilen eines Verses nur über das Teilen-Menü von iOS.
- Restrisiko ohne Prüfung: Keine Aussage „von einer Bibelgesellschaft geprüft“ oder „theologisch geprüft“; Druckfehler der
  gemeinfreien Vorlage bleiben möglich. Pläne und Einleitungen sind eigene, schlichte Texte ohne Lehraussagen.

- Bibeltexte: `tools/bibel/erzeugen.py` schreibt sie aus den Quelldateien, `tools/bibel/pruefen.py` belegt jedes Zeichen (`LIZENZ.md`). Nie von Hand ändern.
- Markierungen aus der alten Zählung (FR, ES, NL, PL, je ein Vers DE und IT) rechnet `Upgrade` beim ersten Start einmal um (`umrechnung.txt`); fallen zwei auf
  einen Vers, werden Notizen aneinandergehängt. Vorsorge: Alle bisherigen Uploads zu TestFlight sind gescheitert, die alte Fassung lief auf keinem Gerät.
- Lesetage zählen als Kalendertag („2026-12-22“), nicht als Zeitpunkt: Reisen über Zeitzonen unterbrechen die Serie nicht.
- Texte: nur `werkzeuge/texte.py` und `werkzeuge/sprachen/*.json` ändern, dann `python3 werkzeuge/texte.py`. Französisch und Portugiesisch duzen.

## Eigene Seiten statt der des Kerns
- `WelcomeView` (Begrüßung): Das Regal füllt sich einmal; die Erklärseite des Kerns kann nur ein Symbol zeigen.
- `PlusView` (Bezahlseite): Datum und Anrede in der Sprache der App, Regal statt Funkelsymbol, alles bis zum Knopf auf einem Blick. Gekauft wird
  über `Purchases` des Kerns; dieselben Regeln (abgebuchter Betrag groß, Jahr vorausgewählt, Schließen immer möglich, kein zweites Angebot).
- `SettingsView`: Abo als letzte Gruppe mit drei gleichen Zeilen statt farbigem Band; alle Pflichtteile des Kerns sind enthalten.
- Folge: Ändert der Kern diese drei Seiten, muss diese App von Hand nachziehen.

## Startargumente nur für Bildschirmfotos (mit `-seedDemo YES`)
`-showPlus YES` (eigene Bezahlseite, Beispielpreise nur im Entwicklungsbau), `-shotScrollTo compare|subscription`, `-shotReminderBlocked YES`,
`-shotDeleted YES` (alles gelöscht); ohne Beispieldaten: `-shotQuestions YES` (Begrüßung überspringen).

## Wünsche an den Kern
- `TabShell` ohne Kamera-Knopf und mit fünf Reitern (die App nutzt bis dahin eine eigene Leiste `BibleTabBar`).
- `CoreSettingsView`: Zeilen zur KI-Zustimmung und zum KI-Dienst ausblendbar, wenn eine App keine KI nutzt. Bis dahin überschreibt die App die Texte
  (`AppRecipe.ownCoreKeys`) und trägt die eigene Datenschutzseite als „Dienst“ ein; sonst stünde dort „Ein Foto wird an OpenAI übertragen“.
- Sprache der Kern-Texte von der App setzbar. Der Kern folgt nur der iPhone-Sprache; die App liest deshalb die Textdatei des Kerns selbst
  und gibt sie als `AppConfig(texts:)` hinein (`AppRecipe.coreTexts`).
- Bezahlseite: Datum in der Sprache der App (bei App Französisch und iPhone Deutsch stand dort „le 29. Dezember 2026“), eigene Ansicht statt
  Kopfsymbol, „Käufe wiederherstellen · Nutzungsbedingungen · Datenschutz“ in einer Zeile, Dunkel-Grund #0B0B0F, Anzeige auch über einer Vollbildseite.
- Französische Texte siezen, Lucevia duzt: Anrede je App wählbar.
- Erklärseite im Fragebogen mit eigener Ansicht statt nur Symbol; Abo-Block der Einstellungen ohne farbiges Band und ohne festes Funkelsymbol.
  Gibt es das alles, kann Lucevia die drei eigenen Seiten wieder abgeben.
- Name des Abos („Lucevia Plus“ statt „Premium“) als Einstellung statt Ersetzung in den Texten.

## Offen
- Echte Reiternamen des Leitbilds am iPhone abgleichen; Wahl des Inhabers auf der Entwurfsseite.
