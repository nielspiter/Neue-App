# Tintono (Ordner `SchlafTagebuch`)

**Zweck:** Schlaf-Tagebuch mit sanftem Wecker: abends „Gute Nacht“, morgens weckt ein eigener Glockenton, der im
gewählten Fenster langsam lauter wird; danach in wenigen Sekunden eintragen, wie man geschlafen hat. Verlauf und ein
Schlafprotokoll als PDF für den Arzttermin.

**Zielgruppe:** Erwachsene, die regelmäßiger schlafen, sanfter aufwachen oder für den Arzt ein Schlaftagebuch führen wollen.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/SchlafTagebuch` / „Tintono“ (Marke noch nicht geprüft) |
| Bundle-ID | `com.nielspiter.nachtbuch` |
| Proxy-ID | keine KI, kein Proxy-Rezept (`appID` `sleep` nur intern) |
| Abos | `nachtbuch.premium.yearly` (Vorschlag 35,99 €, 7 Tage gratis), `nachtbuch.premium.monthly` (8,99 €); **kein Wochenabo**. Preis-Regel: bis 10 % unter Sleep Cycle (39,99 €/Jahr, Monat vermutlich 9,99 €; am iPhone prüfen) |
| Gratis | Wecker, Tagebuch, Morgen-Eintrag, Verlauf der letzten 7 Tage, alle Nächte als Tabelle (CSV) |
| Plus | Verlauf 30 Tage und alle Monate, Abend-Notizen im Vergleich, Schlafprotokoll als PDF |
| Leitbild | Sleep Cycle (`LEITBILD.md`), Menü Nacht · Tagebuch · Verlauf · Ich |
| Aussehen | Projektstandard: Weiß/Schwarz als einheitlicher Grund, Flächen `#F5F6F8`, ein Akzent: frisches Bernstein `#F59E1B`, nur als Fläche und Strich, nie als Schrift; Text neutral `#191C23`, überall SF Pro. Zwei Zeichen mit je einer Bedeutung: **Striche** = nur der Weckton (Umriss = geplant, gefüllt = gestellt), **Nachtlinie mit Sonne** = nur Nächte (Punkt = ins Bett, Sonne = Gefühl am Morgen, je höher, desto besser) |
| Aufbau | Eigener Einstieg (Begrüßung → Weckzeit → Schlafbedarf → Plan → App), eigene Text-Menüleiste, eigene Bezahlseite (`PlusScreen`) mit echter Vorschau, Pillenknöpfe |

## Eigener Nutzen (Apple 4.3)
- Sanfter Wecker ohne Messung: Ton beginnt im Fenster (0 bis 40 Min, am Griff der Weckrampe einstellbar) leise und wird bis zur Weckzeit voll laut; Schlummern;
  Sicherung, falls die App beendet wurde: ab iOS 26 System-Wecker (AlarmKit, 1 Min nach der Weckzeit), dazu sechs Mitteilungen mit Ton.
- Abend-Notizen (Kaffee, Alkohol, Sport, Stress, spät gegessen, Bildschirm) und Morgen-Eintrag wie im Papier-Schlaftagebuch.
- Vergleich „Nächte mit Kaffee: Gefühl 2,9 statt 3,8“ mit dem Satz „Zusammenhang, keine Ursache“.
- Schlafprotokoll der letzten 14 Nächte als PDF zum Teilen (Arzttermin).

## Besonderheiten und Restrisiko
- Der Wecker wird jeden Abend mit „Gute Nacht“ gestellt; Startseite, Plan und Weckerblatt sagen das. Eine Auswahl von
  Wochentagen gibt es bewusst nicht, solange die App nicht verlässlich von selbst klingeln kann.
- „Heute ohne Wecker“ gilt nur für die eine Nacht. Im Morgen-Eintrag ist nichts vorausgewählt.
- Kein Medizinprodukt: misst nichts, keine Schlafphasen, kein Wert, keine Diagnose. Hinweis „bei anhaltenden Schlafproblemen
  ärztlich abklären“ im Profil und im PDF. Restrisiko ohne Prüfung: gering; Aussagen über Gesundheit werden nicht gemacht.
- Keine Meditation, keine Geräusche oder Geschichten (keine Inhalte).
- Daten nur auf dem iPhone (SwiftData). Keine Übertragung, kein Konto. Hintergrund-Audio nur während der Nacht (stiller Ton),
  damit der Wecker sanft starten kann; Apple prüft diesen Grund, er steht in `APPREVIEW.md`.

## Datenblatt
Nichts verlässt das iPhone. Mitteilungen und System-Wecker werden nur lokal geplant. PDF und Tabelle verlassen das iPhone nur, wenn der Nutzer sie teilt.

## Wünsche an den Kern
- `CoreRoot`/Bezahlseite sind auf Foto-Analysen ausgelegt (`freeScans`); für Apps ohne Foto wäre ein Schalter „ohne Analyse“ sauberer.
- Bezahlseite: „7 Tage gratis testen“ steht in der Akzentfarbe als Schrift auf Weiß (Bernstein, Kontrast zu gering); gewünscht
  wäre eine eigene Theme-Farbe `accentText`.
- Bezahlseite: Datum und Preis folgen der Sprache des iPhones, nicht der Sprachwahl in der App; gewünscht `AppConfig.locale`.
- `CoreText` wählt die Sprache nur nach dem iPhone. Umweg der App: `KernTexte` liest die Kern-Tabelle der gewählten Sprache.

## Offene Punkte
- Name im App Store und Marke prüfen (Inhaber).
- Wecker am echten iPhone prüfen: über Nacht gesperrt, beendet, stumm, Anruf in der Nacht, System-Wecker mit Schlummern.
