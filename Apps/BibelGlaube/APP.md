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
- Aufbau-Variante: eigene Menüleiste mit fünf Reitern ohne Kamera-Knopf (Leitbild-Menü); Einstieg `planThenMain`; Bezahlseite `calm`.
  Noch keine Zeile in `docs/VARIANTEN.md` (bitte beim Kern-Strang eintragen lassen).
- Daten: nur auf dem iPhone (SwiftData). Kein Teilen über iCloud (Inhaber 13.12.). Teilen eines Verses nur über das Teilen-Menü von iOS.
- Restrisiko ohne Prüfung: Keine Aussage „von einer Bibelgesellschaft geprüft“ oder „theologisch geprüft“; Druckfehler der
  gemeinfreien Vorlage bleiben möglich. Pläne und Einleitungen sind eigene, schlichte Texte ohne Lehraussagen.

## Wünsche an den Kern
- `TabShell` ohne Kamera-Knopf und mit fünf Reitern (die App nutzt bis dahin eine eigene Leiste `BibleTabBar`).
- `CoreSettingsView`: Zeilen zur KI-Zustimmung und zum KI-Dienst ausblendbar, wenn eine App keine KI nutzt. Bis dahin überschreibt die App die Texte
  (`AppRecipe.ownCoreKeys`) und trägt die eigene Datenschutzseite als „Dienst“ ein; sonst stünde dort „Ein Foto wird an OpenAI übertragen“.
- Sprache der Kern-Texte von der App setzbar. Der Kern folgt nur der iPhone-Sprache; die App liest deshalb die Textdatei des Kerns selbst
  und gibt sie als `AppConfig(texts:)` hinein (`AppRecipe.coreTexts`).
- Datum auf der Bezahlseite in der Sprache der App: Bei App Französisch und iPhone Deutsch steht dort „le 29. Dezember 2026“
  (Bild `sfr-8-bezahlseite-iphone-deutsch`); der Kern formatiert mit der iPhone-Sprache.
- Bezahlseite: „Käufe wiederherstellen · Nutzungsbedingungen · Datenschutz“ in eine Zeile (jetzt drei Zeilen untereinander); Dunkel-Grund
  #0B0B0F statt reinem Schwarz.
- Name des Abos („Lucevia Plus“ statt „Premium“) als Einstellung statt Ersetzung in den Texten.
- Eintrag in `scripts/aktive_apps.txt`, sobald die App in der CI gebaut werden soll (nur mit Ja der Steuerung).

## Offen
- Echte Reiternamen des Leitbilds am iPhone abgleichen; Wahl des Inhabers auf der Entwurfsseite.
