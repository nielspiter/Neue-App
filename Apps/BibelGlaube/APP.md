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
- Gratis für immer: ganze Bibel lesen, Suche, Tagesvers, ein Leseplan, Markieren, Lesezeichen, bis zu 5 Notizen.
  Mit Abo: alle Lesepläne, Notizen ohne Grenze, Gebetsliste, Notizen als Datei ausgeben.
- Texte: Lutherbibel 1912 und Berean Standard Bible, beide gemeinfrei (`LIZENZ.md`).
- Aufbau-Variante: eigene Menüleiste mit fünf Reitern ohne Kamera-Knopf (Leitbild-Menü); Einstieg `planThenMain`; Bezahlseite `calm`.
  Noch keine Zeile in `docs/VARIANTEN.md` (bitte beim Kern-Strang eintragen lassen).
- Daten: nur auf dem iPhone (SwiftData). Kein Teilen über iCloud (Inhaber 13.12.). Teilen eines Verses nur über das Teilen-Menü von iOS.
- Restrisiko ohne Prüfung: Keine Aussage „von einer Bibelgesellschaft geprüft“ oder „theologisch geprüft“; Druckfehler der
  gemeinfreien Vorlage bleiben möglich. Pläne und Einleitungen sind eigene, schlichte Texte ohne Lehraussagen.

## Wünsche an den Kern
- `TabShell` ohne Kamera-Knopf und mit fünf Reitern (die App nutzt bis dahin eine eigene Leiste `BibleTabBar`).
- Kern-Zustimmung zur KI-Auswertung im Profil ausblendbar, wenn eine App keine KI nutzt.
- Eintrag in `scripts/aktive_apps.txt`, sobald die App in der CI gebaut werden soll (nur mit Ja der Steuerung).

## Offen
- Echte Reiternamen des Leitbilds am iPhone abgleichen; Wahl des Inhabers auf der Entwurfsseite.
