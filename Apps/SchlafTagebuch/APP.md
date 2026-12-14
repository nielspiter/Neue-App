# Nachtbuch (Ordner `SchlafTagebuch`)

**Zweck:** Schlaf-Tagebuch mit sanftem Wecker: abends „Gute Nacht“, morgens weckt ein eigener Glockenton, der im
gewählten Fenster langsam lauter wird; danach in wenigen Sekunden eintragen, wie man geschlafen hat. Verlauf und ein
Schlafprotokoll als PDF für den Arzttermin.

**Zielgruppe:** Erwachsene, die regelmäßiger schlafen, sanfter aufwachen oder für den Arzt ein Schlaftagebuch führen wollen.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/SchlafTagebuch` / „Nachtbuch“ (Arbeitsname, Marke noch nicht geprüft) |
| Bundle-ID | `com.nielspiter.nachtbuch` |
| Proxy-ID | keine KI, kein Proxy-Rezept (`appID` `sleep` nur intern) |
| Abos | `nachtbuch.premium.yearly` (Vorschlag 35,99 €, 7 Tage gratis), `nachtbuch.premium.monthly` (8,99 €); **kein Wochenabo**. Preis-Regel: bis 10 % unter Sleep Cycle (39,99 €/Jahr, Monat vermutlich 9,99 €; am iPhone prüfen) |
| Gratis | Wecker, Tagebuch, Morgen-Eintrag, Verlauf der letzten 7 Tage |
| Plus | Verlauf 30 Tage, Abend-Notizen im Vergleich, Schlafprotokoll als PDF |
| Leitbild | Sleep Cycle (`LEITBILD.md`), Menü Nacht · Tagebuch · [Gute Nacht] · Verlauf · Ich |
| Aussehen | Entwurf Platz 1 (`entwuerfe/README.md`): Creme `#FBF3E8`, Terrakotta `#C4552B`, Salbei `#4F7F68`, Nachtkarte `#3A2630`, Serifen-Überschriften |
| Aufbau (Vorschlag, VARIANTEN.md trägt Zugang 1 ein) | Menü dock · Fortschritt segments · Antworten tiles · Titel mittig · Fragen → Plan → App · Bezahlseite calm · Analyse rings (ungenutzt) · Rahmen none (ungenutzt) · Fahrplan stepper · Karten outlined · Knöpfe rounded, solid · Hintergrund grouped · Schrift default, heavy (mind. 8 von 15 anders als jede vergebene Zeile) |

## Eigener Nutzen (Apple 4.3)
- Sanfter Wecker ohne Messung: Ton beginnt im Fenster (10/20/30 Min) leise und wird bis zur Weckzeit voll laut; Schlummern;
  Sicherung über Mitteilungen mit Ton zur Weckzeit, falls die App geschlossen wurde.
- Abend-Notizen (Kaffee, Alkohol, Sport, Stress, spät gegessen, Bildschirm) und Morgen-Eintrag wie im Papier-Schlaftagebuch.
- Vergleich „Nächte mit Kaffee: Gefühl 2,9 statt 3,8“ mit dem Satz „Zusammenhang, keine Ursache“.
- Schlafprotokoll der letzten 14 Nächte als PDF zum Teilen (Arzttermin).

## Besonderheiten und Restrisiko
- Kein Medizinprodukt: misst nichts, keine Schlafphasen, kein Wert, keine Diagnose. Hinweis „bei anhaltenden Schlafproblemen
  ärztlich abklären“ im Profil und im PDF. Restrisiko ohne Prüfung: gering; Aussagen über Gesundheit werden nicht gemacht.
- Keine Meditation, keine Geräusche oder Geschichten (keine Inhalte).
- Daten nur auf dem iPhone (SwiftData). Keine Übertragung, kein Konto. Hintergrund-Audio nur während der Nacht (stiller Ton),
  damit der Wecker sanft starten kann; Apple prüft diesen Grund, er steht im Bewertungshinweis (noch zu schreiben).

## Datenblatt
Nichts verlässt das iPhone. Mitteilungen werden nur lokal geplant. Das PDF verlässt das iPhone nur, wenn der Nutzer es teilt.

## Wünsche an den Kern
- `CoreRoot`/Bezahlseite sind auf Foto-Analysen ausgelegt (`freeScans`); für Apps ohne Foto wäre ein Schalter „ohne Analyse“ sauberer.
- Sicherungs-Wecker über AlarmKit (iOS 26) als gemeinsamer Baustein.

## Offene Punkte
- Name im App Store und Marke prüfen (Inhaber).
- Bewertungshinweis für Apple (Hintergrund-Audio), Bildschirmfotos prüfen.
