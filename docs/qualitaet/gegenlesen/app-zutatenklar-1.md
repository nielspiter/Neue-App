# Urteil Zutatenklar, Runde 1 (Claude statt Astra)

Stand 29.11.2026, 21:50 UTC. Geurteilt hat Claude Fable 5.2 nach dem Muster A bis G aus `qa/gegenlesen.py`. Anlass: Entscheidung des
Inhabers vom 29.11. 17:49 UTC, „Mach weiter ohne Astra“. Kosten: keine. Zutatenklar ist der Champion der Familie 5 (Verträglichkeit prüfen).

**Vorbehalt (vom Prüfer-Strang):** Ein Urteil desselben Modells ist kein zweites unabhängiges Paar Augen. Vor einer Freigabe braucht die App
ein Urteil eines anderen Modells. Das kostet Geld und ist Sache des Inhabers.

Grundlage: Sammelzweig `6bd2b84d`, `Apps/Zutatenklar/SOLL.md` (Gegenprüfung 76,8), Vorlagen-Blatt, sieben der vierzehn Bildschirmfotos.

## A. Urteil in drei Sätzen

Das Konzept ist gegen TagHalal und Halal Check klar und eigenständig (echte Zutatenliste statt Strichcode, Grund je Zutat, fertige Frage an
den Hersteller), und Regal, Lexikon und Profil sind ordentlich gebaut. Aber das Ergebnis, also der Bildschirm, für den die App da ist, ist
auf keinem Foto zu sehen: `Zutatenklar-4-ergebnis.jpg` und `Zutatenklar-9-ergebnis-dunkel.jpg` zeigen beide nur den Warte-Bildschirm.
Funktionen: fast (laut Soll). Bedienung und Aussehen: am wichtigsten Bildschirm nicht beurteilbar, sonst fast.

## B. Noten je Vorgabe

1. Ergebnis nicht schlechter als ein KI-Chat: **nicht beurteilbar.** Kein Ergebnis-Foto, Sperrfehler laut Prüfer nie gemessen.
2. Schneller und einfacher, Drumherum: **2–3.** Profil einmal einstellen, dann Foto und Antwort; Regal mit Suche, offene Herstellerfragen
   mit Erinnerung, Lexikon ohne Netz. Das ist mehr als die Vorlagen bieten.
3. Beste Vorlage: **2.** Fast alle Zeilen des Vorlagen-Blatts gebaut. Der Strichcode fehlt bewusst; das ist vertretbar, kostet aber im Laden
   Tempo (siehe E 4).
4. Schmal, aber Spitzenklasse: **3.** Erst mit belegtem Ergebnis zu sagen.
5. Aussehen: **3.** Ruhig, eigener Verlauf Dunkelblau zu Gold. Schwach: Die Begrüßung ist eine Textliste mit Zeichen statt eines echten
   Beispiels, das Regal zeigt graue Platzhalter statt Produktfotos, der schwebende Knopf verdeckt Listenzeilen.
6. Hauptvorteil führt vom ersten Bildschirm: **2.** „Was steht wirklich drin?“ mit einem Knopf ist klar.

## C. Bildschirm für Bildschirm

- `Zutatenklar-1-begruessung.jpg`: drei Aufzählungspunkte und ein Zeichen. Die drei ersten Apps zeigen hier ein echtes Beispiel. Vorschlag:
  Kern-Baustein `.showcase` mit einer echten Zutatenliste, in der zwei Zutaten markiert sind („Gelatine: Herkunft unklar“, „E471: fraglich“).
- `Zutatenklar-2-pruefprofil.jpg`: viel Text vor dem ersten Nutzen (Profil, Schritt 2 von 4, Daten, Kosten untereinander). Vorschlag: Profil
  und ein Knopf „Erste Zutatenliste fotografieren“; Daten und Kosten in je eine Zeile mit „Genauer“.
- `Zutatenklar-3-pruefen.jpg`: gut. „Noch 10 Prüfungen gratis“ ist ehrlich. Die Karte „1 offene Frage an einen Hersteller“ ist ein echter
  Grund wiederzukommen.
- `Zutatenklar-4-ergebnis.jpg`, `Zutatenklar-9-ergebnis-dunkel.jpg`: zeigen den Warte-Bildschirm, nicht das Ergebnis. Der Aufnahme-Lauf macht
  das Foto zu früh oder die Beispiel-Auswertung lädt im Simulator nicht. Das muss zuerst behoben werden.
- `Zutatenklar-6-regal.jpg`: Aufbau gut (Warten auf Antwort, Keine fragliche Zutat). Die Zeilen zeigen ein graues Zeichen statt des
  Packungsfotos, Titel brechen ab („Waldbeer-Fruchtgu…“). Der schwebende Knopf „Zutaten prüfen“ liegt über der Liste, obwohl „Prüfen“ schon
  der erste Reiter ist. Vorschlag: Packungsfoto als Vorschaubild (liegt nur auf dem iPhone), Titel zweizeilig, schwebenden Knopf entfernen
  oder als Mittelknopf in die Leiste.
- `Zutatenklar-5-lexikon.jpg`: brauchbar. „H“ mit Haken ist nicht selbsterklärend. Vorschlag: ausgeschrieben „passt (Halal)“ / „fraglich“ in
  Farbe, wie im Regal.

## D. Vergleich mit den Vorlage-Apps

Fehlt oder schwächer: Tempo im Laden (die Vorlagen scannen den Strichcode in einer Sekunde), zertifizierte Produkte, Gemeinschaft (TagHalal).
Unnötig übernommen: nichts. Besser: kein Urteil „halal/haram“, sondern „passt zu deinem Profil“, Grund und Quelle je Zutat, Herstellerfrage
mit Erinnerung, Profil-Änderung gleicht alles neu ab, auch für andere Ernährungsweisen nutzbar.

## E. Die zehn wichtigsten Änderungen

1. **Ergebnis-Fotos richtig aufnehmen** (hell, dunkel, große Schrift), dazu je ein Foto für „passt nicht“, „fraglich mit Herstellerfrage“ und
   „Liste unvollständig gelesen“.
2. **Unvollständig gelesene Liste bleibt offen** (Messlatte Nr. 37): Wenn ein Teil der Zutatenliste nicht lesbar war, darf das Produkt in
   Ergebnis, Regal, Teilen und Kennzahlen nie „passt“ heißen, sondern „nicht vollständig gelesen“. Mit Test. Das ist der Sperrfehler dieser
   App: ein übersehenes Schweine-Erzeugnis bei „passt“.
3. **Begrüßung mit echtem Beispiel** (`.showcase`).
4. **Tempo im Laden**: nach dem Ergebnis sofort „Nächstes Produkt“, Kamera bleibt offen; ein schon geprüftes Produkt wird am Namen im Regal
   wiedererkannt und mit Datum angeboten („Am 24. Nov. geprüft: passt. Neu prüfen?“).
5. **Regal mit Packungsfoto**, Titel zweizeilig, kein schwebender Knopf.
6. **Prüfprofil-Seite kürzen**: ein Knopf, Daten und Kosten einzeilig.
7. **Lexikon**: Einstufung ausgeschrieben und farbig, Filter „Für mich“ als Vorauswahl.
8. **Zweites Foto anbieten**, wenn die Liste abgeschnitten ist („Der Rest der Liste fehlt. Noch ein Foto?“), statt still weniger zu prüfen.
9. **Teilen**: Ergebnis als Karte mit Stand und Datum der Prüfung („Rezepturen ändern sich“).
10. **Einkaufsliste** aus gemerkten Produkten zum Abhaken (einfaches Eigenes obendrauf, nur auf dem iPhone).

## F. Nur am echten Gerät oder mit KI-Lauf zu beurteilen

Lesen kleiner, gewölbter, glänzender Zutatenlisten im Ladenlicht und in fremden Sprachen. Ob kritische Zutaten nie übersehen werden (kleiner
Satz echter Fotos, sobald Guthaben da ist). Antworten auf „Nachfragen“. Zeit je Produkt im Laden.

## G. Wo ich dem Prüfer widerspreche

Kein Widerspruch. 76,8 Punkte sind für den belegten Stand angemessen; ohne Ergebnis-Foto wäre ich bei der Bedienung strenger.

Für den Inhaber bleibt: religiöse und gesundheitliche Aussagen (Halal, Allergien) sind rechtlich heikel; die App vermeidet das Urteil
„halal“, das sollte vor dem Einreichen einmal fachkundig gegengelesen werden.
