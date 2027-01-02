# Tintono (Ordner `SchlafTagebuch`)

**Zweck:** Schlaf-Tagebuch mit sanftem Wecker: abends „Bettzeit merken“, morgens weckt ein eigener Glockenton, der im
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
| Aussehen | Projektstandard: Weiß/Schwarz als einheitlicher Grund, Flächen `#F3F5F8`, ein Akzent: frisches Bernstein `#F59E1B`, nur für Sonne, Ringe und den Haken „gestellt“, nie als Schrift; Hauptknöpfe Tinte `#191C23`, überall SF Pro. Ein Zeichen: **die Sonne auf dem Horizont**. Abends ist sie der Knopf „Wecker stellen“; gestellt bestätigt sie nur noch, und „Bettzeit merken“ steht als ruhiger, freiwilliger Knopf in Weiß mit dunklem Rand über die ganze Breite darunter (dafür steigt der Horizont). Danach geht sie unter. Farbe und Höhe der Weckersonne sind überall gleich. Ringe = der Ton, nur beim Wecker (mehr Ringe = lauter): auf der Startseite grau, solange nichts gestellt ist, dann Bernstein, je vier Minuten sanfter Anstieg einer; morgens kommen sie dazu, wenn es klingt. Ohne Ringe zeigt die Höhe der Sonne, wie gut man geschlafen hat; dasselbe Wort steht überall gleich hoch. Über dem Horizont liegt auf Startseite, Verlauf (7 Tage), Ich, Morgen-Eintrag und „So klingelt der Wecker“ ein blasser Schein der Sonne (`HorizonGlow`), sonst bleibt der Grund weiß; ungestellt ist er blasser. Von 20 bis 6 Uhr von selbst dunkel (Schalter unter „Ich“ › „Einstellungen“) |
| Aufbau | Eigener Einstieg (Begrüßung → Weckzeit → Schlafbedarf → Plan → App), eigene Text-Menüleiste, eigene Bezahlseite (`PlusScreen`) mit echter Vorschau, Nebenwege der Startseite als Wort mit Pfeil unter dem Horizont, auf „So klingelt der Wecker“ der Ton als fünf Sonnen mit immer mehr Ringen, je auf ihrer Uhrzeit, darunter „Klingelt trotzdem“, „Kaum zu hören“ und „Klingelt nicht“, unter „Ich“ der Schlafplan groß, das Protokoll mit 14 Nächten als Sonnen in zwei Reihen (fehlende Tage als offener Kreis zum Nachtragen), darunter die Liste „So klingelt der Wecker“, Erinnerung, Tintono Plus, Einstellungen; gestellt stehen auf der Startseite unter „Wecker gestellt“ in einer einzigen Stufe die Uhrzeiten und ein Absatz (nur sperren; falls die App doch ausgeht, klingelt der Ersatzwecker), darunter eine halbe Sonne mit Ringen, „Bettzeit merken“ und „Wecker ausschalten“ (bei sehr großer Schrift hinter „Ändern“); Einstieg, Nacht und Klingeln zeigen ein Tal von Nacht bis Morgen (vier Bilder); Verlauf 7 Tage: zuerst der Satz aus den Einträgen mit Vergleich vor und nach Mitternacht und Vorbehalt, darunter groß die Woche als sieben Sonnen im Morgenlicht, darunter eine Zeile zur angetippten Nacht, dann „Schnitt, 7 Tage“ (neue Gestaltung: Zeiträume ganz oben, fünf gleich weite Stufen, jedes Wort auf der Höhe seiner Sonnen; Morgen-Eintrag mit demselben Tal); Abends dunkel, Sprache, Daten unter „Einstellungen“ |

## Eigener Nutzen (Apple 4.3)
- Sanfter Wecker ohne Messung: Ton beginnt im Fenster (0 bis 40 Min, am Griff unter der Uhrzeit einstellbar) leise und wird bis zur Weckzeit voll laut; Schlummern endet nie vor der gestellten Weckzeit;
  Sicherung, falls die App beendet wurde: ab iOS 26 ein Ersatzwecker des iPhones (AlarmKit, 1 Min nach der Weckzeit), dazu sechs Mitteilungen mit Ton.
  Beide ziehen beim Schlummern und Ändern mit um und sind nach „Ton aus“ weg.
- Abend-Notizen (Kaffee, Alkohol, Sport, Stress, spät gegessen, Bildschirm, dazu bis zu zwölf eigene) und Morgen-Eintrag wie im Papier-Schlaftagebuch.
- Eigene Notizen stehen in Vergleich, Tabelle und Protokoll, aber nie als Satz „ging es besser“: Es könnte ein Medikament sein.
- Vergleich der Abende als zwei Sonnen („mit Sport: Gut, ohne: Okay“) mit dem Satz „Das kann auch Zufall sein“.
- Schlafprotokoll der letzten 14 Nächte als PDF zum Teilen (Arzttermin).

## Besonderheiten und Restrisiko
- Zwei Schritte: Abends den Wecker stellen (Sonne oder „Wecker auf 7:00 stellen“ auf der Weckzeit-Seite), im Bett „Bettzeit merken“. Der
  Wecker läuft samt Ersatzwecker ab dem Stellen; die Bettzeit zählt erst ab „Bettzeit merken“. Wer das vergisst, wird trotzdem geweckt
  und morgens nach der Bettzeit gefragt; bis zur Antwort zählt die Nacht in Verlauf und Protokoll nicht mit, in der Tabelle steht sie mit leerer Bettzeit
  (`Night.bedtimeIsOpen`). Genauso die Aufstehzeit, wenn die App sie nur vermutet (`Night.wakeTimeIsOpen`). Direkt nach dem Stellen nimmt die Sonne eine Sekunde keinen Tipp an, sonst begänne ein Doppeltipp die Nacht.
- „Noch nicht im Bett“ auf dem Nachtbildschirm nimmt „Bettzeit merken“ zurück, der Wecker bleibt gestellt. „Ändern“ geht vor und nach „Bettzeit merken“. Eine Auswahl von
  Wochentagen gibt es bewusst nicht, solange die App nicht verlässlich von selbst klingeln kann.
- Schläfchen (`SleepDays`): Schlaf unter vier Stunden neben einem längeren am selben Tag, egal zu welcher Uhrzeit. Der längste oder einzige Schlaf des
  Tages ist der Hauptschlaf, auch mittags (Schichtarbeit); nur unter zwei Stunden am hellen Tag bleibt es ein Schläfchen. Steht im Tagebuch und in der
  Tabelle, nie in Schnitt, Vergleich, Kalender und PDF; der Verlauf nennt die Zahl („Nicht mitgezählt“). Nur ein Vorschlag, im Eintrag umstellbar.
- Löschen im Tagebuch fragt nicht vorher, danach steht „Rückgängig“ über der Menüleiste (`UndoCenter`, `NightBackup`). Neue Felder von `Night` gehören auch in `NightBackup`.
- „Ich“, neue Gestaltung (`PlanSky.swift`): Schlafbedarf groß am Himmel, Linie und Sonne auf den Uhrzeiten des Plans (ohne Plan nur die zwei fehlenden Angaben), Sonne immer gleich hoch; Protokoll in zwei Reihen zu sieben Tagen mit Erklärung. Das PDF enthält immer die letzten 14 eingetragenen Nächte, nicht 14 Kalendertage: Fehlt ein Tag, reicht es weiter zurück.
- Tagebuch, neue Gestaltung (`DiarySky.swift`): eine Nacht groß im Tal, das Wort in der Sonne ist die eigene Angabe vom Morgen (ohne Angabe ein gestrichelter
  Kreis und die Frage danach), darunter die letzten sieben Tage zum Wählen (fehlende gestrichelt, Tipp trägt nach) und immer der Satz „Je höher die Sonne …“. Wann ein Vergleich möglich wird und dass er zu Plus gehört, steht im Verlauf beim Vergleich. Liste, Monatskalender und Schläfchen stehen
  unverändert hinter „Alle Nächte“. Leeres Tagebuch wie bisher.
- Verlauf, neue Gestaltung: Unter den Uhrzeiten steht „Ins Bett vor Mitternacht“. Ohne Plus ist ein Vergleich (der deutlichste aus den eigenen Nächten der letzten 30 Tage, nie eine
  eigene Notiz) ganz lesbar: gefüllte Sonnen, Wort, Zahl der Nächte, „Das kann auch Zufall sein.“; die übrigen gehören zu Plus. Ohne genug eigene Nächte ein benanntes Beispiel.
- Klingelt es, während ein Eintrag offen ist, geht der Wecker vor; der angefangene Eintrag öffnet sich nach dem Aufstehen wieder (`RootView.setAside`).
- Ein Wecker in weniger als vier Stunden wird nie zur gewohnten Weckzeit.
- Jede Nacht behält ihre Zeitzone (`bedZoneID`, `wakeZoneID`). Alte Einträge bekommen beim ersten Start die des iPhones (`NightZones.adopt`); war man da gerade
  verreist, stellt ein Tipp im Eintrag sie um.
- Die App sieht nicht, wenn das iPhone nach dem Stellen leiser gestellt wird; das steht unter „So klingelt der Wecker“.
- „Nacht ohne Wecker“ gilt nur für die eine Nacht. Im Morgen-Eintrag ist nichts vorausgewählt.
- Kein Medizinprodukt: misst nichts, keine Schlafphasen, kein Wert, keine Diagnose. Hinweis „bei anhaltenden Schlafproblemen
  ärztlich abklären“ im Profil und im PDF. Restrisiko ohne Prüfung: gering; Aussagen über Gesundheit werden nicht gemacht.
- Keine Meditation, keine Geräusche oder Geschichten (keine Inhalte).
- Daten nur auf dem iPhone (SwiftData). Keine Übertragung, kein Konto. Hintergrund-Audio nur, solange ein Wecker gestellt ist (stiller Ton),
  damit der Wecker sanft starten kann; Apple prüft diesen Grund, er steht in `APPREVIEW.md`.

## Datenblatt
Nichts verlässt das iPhone. Mitteilungen und Ersatzwecker werden nur lokal geplant. PDF und Tabelle verlassen das iPhone nur, wenn der Nutzer sie teilt.

## Wünsche an den Kern
- `CoreRoot`/Bezahlseite sind auf Foto-Analysen ausgelegt (`freeScans`); für Apps ohne Foto wäre ein Schalter „ohne Analyse“ sauberer.
- Bezahlseite: „7 Tage gratis testen“ steht in der Akzentfarbe als Schrift auf Weiß (Bernstein, Kontrast zu gering); gewünscht
  wäre eine eigene Theme-Farbe `accentText`.
- Bezahlseite: Datum und Preis folgen der Sprache des iPhones, nicht der Sprachwahl in der App; gewünscht `AppConfig.locale`.
- `CoreText` wählt die Sprache nur nach dem iPhone. Umweg der App: `KernTexte` liest die Kern-Tabelle der gewählten Sprache.

## Offene Punkte
- Name im App Store und Marke prüfen (Inhaber).
- Zuerst am echten iPhone prüfen: Um 18 Uhr stellen, den Abend über Video, Anruf, Kamera und Spiel benutzen, sperren, nie „Bettzeit merken“ tippen. Übersteht
  der stille Ton das nicht, weckt nur der Ersatzwecker eine Minute später (vor iOS 26 nur Mitteilungen). Akkuverbrauch mitmessen.
- Wecker am echten iPhone prüfen: über Nacht gesperrt, beendet, stumm, Anruf in der Nacht, Schlummern im leisen Vorlauf (6:42) und am Ersatzwecker, „Ändern“ nach dem Stellen.
