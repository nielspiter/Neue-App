# Bewertung Runde v2 (leicht und modern, SOLL 22:55/23:00) – 14.12.2026 ~23:40

Alte Runde (5 Stile, „Prüfbericht“ Platz 1) liegt in `alt/`. Neu: 3 Claude-Grundstile Signal (Rot), Glasklar (Violett), Frischluft (Mint),
Aufbau der Bildschirme aus Runde 1 übernommen und erleichtert (feine Linien, Zeichnungen grau, Ecken 16–20 px, keine Versalien, Bänder hell).

## Blinde Prüfung (Claude-Unter-Agent, ohne Vorwissen)
| Stil | leicht & modern | KI-/Claude-Standard | Beige/Papier |
|---|---|---|---|
| 1 Signal | nein (Rot = Marke und Warnung zugleich, wirkt wie Alarm) | nein | nein |
| 2 Glasklar | nein | **ja** (Violett + Inter = KI-Standard) → gesperrt | nein |
| 3 Frischluft | nein, aber ruhigste Fassung | nein | nein |

Beste Nr.: **3 Frischluft** → vorläufiger Platz 1 (in der App eingestellt). Bildschirme: nur Profil „leicht & modern: ja“.

## Pflicht-Verbesserungen für Runde v2.2 (vom Prüfer, alle übernehmen)
1. Fortschritts-/Segmentbalken als feine 2-px-Linien oder Punkte.
2. FIN ohne vollfarbige Kästchen; Hervorhebung nur über Schriftfarbe/feine Unterstreichung, kein Kastengitter.
3. Keine Schreibmaschinenschrift für Preise/Zahlen: Grotesk mit gleich breiten Ziffern, groß und leicht (App: erledigt; Entwürfe: offen).
4. Akzent ≠ Warnfarbe: Mint für Marke/Knöpfe, Rot (Korall) nur für echte Mängel; keine dicken roten Streifen, Spannen-Balken fein, keine Schraffur.
5. Schwebenden Startknopf aus der Menüleiste nehmen, Leiste flach, kein Farbstrich über dem Reiter.
6. Weniger Inhalt je Bildschirm: Garage = Auto + eine große Zahl + eine Hauptaktion; Rest ausklappbar; Berichte-Vergleich auf 3 Kennzahlen; Rundgang hell mit kurzem Hinweis.

Danach: Astra ≥ 3 eigene Grundstile (Auftrag frage-design-autolupe-v2-1), gemeinsame Abstimmung bis 3 Runden, Frage `koordination/projektseite/fragen/fahrzeugcheck-entwuerfe-v2.json`.

## Runde v2.2 / v2.3 (15.12.2026 ~00:30)
Alle 6 Pflicht-Verbesserungen umgesetzt (Entwürfe gen.py + App): feine 3-px-Linien, FIN ohne Kästen, Ziffern in Grotesk mit gleich breiten Ziffern,
eigene Warnfarbe Korall (`--warn`, App `Lupe.warn`), flache Leiste ohne schwebenden Knopf, Garage = Auto + große Zahl + eine Aktion (Rest unter „Einzelheiten“),
Rundgang hell, Vergleich mit 3 Kennzahlen.
Blinde Prüfung v2.2 (neuer Unter-Agent): 6 von 7 Bildschirmen „leicht & modern: ja“ (Bericht „eher nein“, Berichte „nein“), keiner KI-Standard, Gesamtnote **7/10**.
Pflicht-Punkte daraus (v2.3, umgesetzt): Markenfarbe nie für schlechte Werte/Löschen; Bericht entzerrt (Reifen/Kilometer aufklappbar); Vergleich luftiger,
Beschriftung 13 pt, realistischer Preis leicht und groß; erledigte Checklisten-Punkte grau statt durchgestrichen; Schablone im Rundgang kräftiger; Warnpunkte
in der Garage kleiner. Offen: „Alles löschen“ liegt im gemeinsamen Kern (CoreSettingsView) – nicht änderbar für neue Apps, als Hinweis an die Steuerung.
Nächster Schritt: Astra-Grundstile (Auftrag frage-design-autolupe-v2-1) und gemeinsame Abstimmung.
