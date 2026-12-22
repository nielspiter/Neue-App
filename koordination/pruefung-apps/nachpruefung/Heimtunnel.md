# Heimtunnel (Homevia) – Nachprüfung
Lauf 1, 22.12.

**Stand:** `claude/vpn-leitbild` f244577aa. Mac-Lauf 50956022027 grün (73 Tests, 0 Fehler), Prüf-Commit 9c874b1d8; Quelltext danach **nicht** geändert. Seit dem Umbau kein TestFlight-Bau dieses Zweigs unter den letzten 12 Läufen.
Pfade ab `Apps/Heimtunnel/`. Kein Router, kein Gerät.

| ID | Ergebnis | Beleg |
|---|---|---|
| P1 echter Router | offen (Inhaber) | – |
| P2 Tagebuch-Zeiten | **durchgefallen** | 18-Uhr-Fall gelöst (Logik/VerbindungsUhr.swift, Tests/PruefungDezemberTests.swift:10). Neu falsch: Zwei Verbindungen mit weniger als 60 s zwischen den Beginnen werden zu einer, es bleibt die **kürzere** Dauer (Logik/Tagebuch.swift `eintragenOderErgaenzen`). Nachgerechnet: 20 s + 1 Std. ergibt „20 s“. Der Test :62 deckt nur echte Doppelmeldungen ab |
| P3 falsches WLAN | **durchgefallen** | Dienste/NetzWaechter.swift und RootView.swift:106-119 prüfen neu, aber `wlanPruefen` verwirft jeden Wechsel während einer laufenden Prüfung (Modell/AppDaten.swift:143; Prüfung dauert bis ca. 8 s). Ein WLAN-Wechsel meldet sich meist doppelt (weg, dann neu): Das neue Netz geht verloren. Kein Test |
| P4 nur Heimnetz | **durchgefallen** | Einfacher Fall stimmt (HomeTunnel.swift:67, StartAnsicht.swift:135). Der Satz richtet sich aber nach dem **gewählten**, nicht nach dem verbundenen Zuhause (StartAnsicht.swift:105-109, :135; Bedienung.swift `unterzeileVerbunden`) – siehe N1 |
| P5 Auto-Schutz-Ziel | bestanden | Ansichten/Bedienung.swift:33-44, Hinweis StartAnsicht.swift:283-287; Test prüft nur die Ja/Nein-Regel. Löschen ist nicht abgedeckt: N2 |
| P6 nach anderer VPN-App | offen (Gerät) | Code schlüssig: TunnelController.swift:207-211, Neuladen in RootView.swift:97 |
| P7 Zuhause bearbeiten | bestanden | EinrichtenAnsicht.swift:482-522, AppDaten.swift:94-117; Test nur für `geaendert`, Schlüsselbund und iOS-Übergabe gelesen |

**Zählung:** bestanden 2 · durchgefallen 3 · offen 2. Die 459 Texte sind in allen 8 Sprachen da.

## Neue Aufgaben
**Heimtunnel-N1 Start nennt das falsche Zuhause als Ziel des Verkehrs** · Problem: Verbunden mit A, dann B gewählt (Umschalten ist absichtlich gesperrt, Bedienung.swift:36) → „Dein Verkehr geht gerade durch den Tunnel zu B“, Knopf „Tunnel zu B seit …“. Ist A „nur Heimnetz“ und B nicht, behauptet die App vollen Schutz, obwohl das Internet direkt läuft. · Änderung: bei `.verbunden/.verbindet` Name und `nurHeimnetz` vom Zuhause mit `tunnel.eingerichteteID` nehmen (Titel, Röhre, Wippe). · Abnahme: Test: eingerichtet A (nur Heimnetz), aktiv B → Satz „nur Heimnetz … A“.

**Heimtunnel-N2 „Auto-Schutz an“, obwohl iOS keinen hat (schwerster Befund, bezahlte Funktion)** · Problem: `autoKurz` (StartAnsicht.swift:273-278) schaut nur auf den Schalter. Wird das eingerichtete Zuhause gelöscht (Bedienung.swift:22-30) und ein anderes bleibt, wird die iOS-Einstellung entfernt und `eingerichteteID` = nil; der Hinweis entfällt dann ebenfalls (:42). Der Kopf zeigt weiter „Auto-Schutz an“, in fremden WLANs startet aber nichts. Gleiches, wenn der Nutzer „VPN hinzufügen“ ablehnt oder das Profil in iOS löscht. · Änderung: nach dem Löschen das neue Ziel mit `uebernehmen()` einrichten; „an“ nur zeigen, wenn iOS-Regeln wirklich eingeschaltet sind, sonst „nicht eingerichtet – tippen“. · Abnahme: Test der Anzeige-Regel (Schalter an, eingerichtet nil → nicht „an“); Gerät: eingerichtetes Zuhause löschen → iOS zeigt das andere mit Regeln.

**Heimtunnel-N3 Zwei kurze Verbindungen werden falsch zusammengelegt** · Änderung: nur zusammenlegen, wenn die Beginne höchstens 5 s auseinander liegen **oder** eine Meldung „Dauer unbekannt“ trägt und sich die Zeiträume überschneiden; nie zwei bekannte, nacheinander liegende. · Abnahme: Test: 0–20 s und 40–3640 s → zwei Einträge, Summe 3620 s.

**Heimtunnel-N4 WLAN-Wechsel während der Prüfung** · Änderung: in `wlanPruefen` „noch einmal“ merken und nach der laufenden Prüfung wiederholen; altes Ergebnis nicht anzeigen, wenn sich das Netz geändert hat. · Abnahme: Test mit austauschbarer Messung: Wechsel nach 1 s → am Ende steht das zweite Netz.

**Heimtunnel-N5 Notbremse bei „nur Heimnetz“** · Problem: `includeAllNetworks` wird unabhängig vom Zuhause gesetzt (WireGuardVerwaltung.swift `einrichten`, AutoSchutzRegeln.swift:71-74). iOS schickt dann alles in den Tunnel, der nur das Heimnetz annimmt: sehr wahrscheinlich kein Internet, während die App sagt „Das Internet läuft direkt“. Am Gerät bestätigen. · Änderung: Notbremse bei `nurHeimnetz` nicht setzen und das im Profil sagen. · Abnahme: Test: nurHeimnetz + Notbremse → `allesDurchTunnel` false.


---
# Design neu benotet (blind), Lauf 1

# Heimtunnel (Homevia) – Design-Blindprüfung
Nicht vorhanden: „verbindet gerade“, Verbindung gescheitert, Dateneingabe (Schritte 2–4), Start ohne eingerichtetes Zuhause, Verbunden dunkel. Diese Zustände sind nicht bewertet.

| Punkt | Note | Bilddetail |
|---|---|---|
| Leicht/modern | 8 | 1-start: weiß, dünne Überschrift, Linien statt Karten. 2-wlan-pruefung und 7-bezahlseite sind dicht mit 13-pt-Text |
| Menschlich statt KI | 8 | Keine Kartenstapel, keine Schild-Symbole; der Satz „Im nächsten Café geht es von selbst“ klingt nach Mensch |
| Eigenständig | 8 | Röhre vom iPhone zum Haus, rot gestrichelt oder grün gefüllt, ist nur hier zu sehen; mit 26 pt Höhe aber zu schüchtern |
| Klarheit | 8 | Ein schwarzer Knopf „Nach Hause tunneln“; „Offenes WLAN“ allein sagt nicht, ob das gefährlich ist |
| Handwerk | 7 | 1-start: rund 240 pt leer; 1b: „41 Min.“ oben, „42 Min.“ unten, Statuspunkt sitzt unter der Titelmitte; 7-bezahlseite: Kleingedrucktes vom Knopf abgeschnitten |

## Aufgaben nach Wirkung
**Heimtunnel-D1 · Markenzeichen „Der Tunnel“ (1-start, 1b-verbunden, 8-start-dunkel)**
Stört: Das beste Element ist ein schmaler Balken, darunter gähnt Leere. Lösung: Röhre auf volle Breite × 200 pt in die freie Mitte. Links iPhone, rechts Haus (je 40 pt), Röhre 72 pt hoch. Offen: zwei gestrichelte Wände #D9302C, 2,5 pt, am Café gerissen, Punkte entweichen nach außen. Verbunden: Wände schließen sich in 0,6 s, Füllung #5AA50F, ein weißer Punkt wandert ruhig zum Haus. Bei reduzierter Bewegung Standbild. Namen 15 pt darunter.
Abnahme: Röhre ist das größte Element, leere Fläche über dem Knopf höchstens 60 pt, Unterschied offen/zu ohne Text erkennbar.

**Heimtunnel-D2 · 1-start, 9-en-start**
Stört: Überschrift nennt nur den Zustand; der Grund steckt hinter „1 von 3 Prüfungen auffällig“. Lösung: Titel 34 pt „Café Hawelka ist offen“, darunter 17 pt #4A525C „Kein WLAN-Kennwort. Nach Hause tunneln schützt die Strecke.“ Prüfungszeile wird „Prüfung ansehen“. „FRITZ!Box Wien“ nur noch in der Röhre und als Ziel, nicht zusätzlich im Knopf. Lange Zielnamen einzeilig kürzen.
Abnahme: Ort, Grund und Handlung in drei Zeilen; Zielname höchstens zweimal; im englischen Bild kein Umbruch bei „FRITZ!Box Vienna“.

**Heimtunnel-D3 · 7-bezahlseite, 9c-en-bezahlseite, bezahlseite-groesste-schrift**
Stört: Auto-Schutz, mehrere Zuhause und Tagebuch stehen doppelt (Liste und Tabelle); Zeile „Einmalkauf über Apple …“ ist halb verdeckt; im Bild „größte Schrift“ ist der Text nicht größer und die Grafik eine andere. Lösung: „Außerdem in Plus“ streichen, „Notbremse“ in die Tabelle. Preis direkt über den Knopf in die feste Fußzone, Kleingedrucktes vollständig darunter 13 pt. Schrift mit der Systemgröße wachsen lassen, Tabelle dann einspaltig; Bild neu aufnehmen.
Abnahme: keine Leistung doppelt, keine halbe Textzeile, Bild mit größter Schrift sichtbar größer und mit derselben Röhre.

**Heimtunnel-D4 · 2-wlan-pruefung**
Stört: vier Zeilen mit zwei Punktarten (Ergebnis links, Quelle rechts) und elf kleinen Textstücken; „nicht prüfbar“ fast unsichtbar. Lösung: Urteil 28 pt halbfett direkt unter den Ortsnamen: „Nur mit Tunnel“, ohne „Urteil:“. Zeilen 60 pt: links Zeichen 20 pt (Kreuz #D9302C, Haken #5AA50F, Strich #6B7480), Befund 17 pt; Quelle erst beim Aufklappen. „1× im Tagebuch“ entfällt.
Abnahme: rechts nur noch der Pfeil, Ergebnis auch ohne Farbe lesbar.

**Heimtunnel-D5 · 1b-verbunden**
Stört: Dauer doppelt und verschieden, Punkt vor „Verbunden“ hängt an der Grundlinie, „Tunnel trennen“ sieht mit grünem Punkt und „an“ wie eine Statuszeile aus. Lösung: Punkt streichen (Röhre zeigt es), Dauer einmal groß „41 Min.“ 56 pt dünn unter dem Titel. Knopf weiß, Rand 1,5 pt #15191D, 56 pt, nur „Trennen“ mittig.
Abnahme: eine Zeitangabe, Knopf klar als Knopf erkennbar.

**Heimtunnel-D6 · 5-tagebuch, 4-aufklaerung**
Stört: Tagebuch beginnt mit vier Zeilen Kleingedrucktem vor dem ersten Inhalt; 4-aufklaerung hat drei Zeilen und darunter 230 pt Leere. Lösung: Hinweis ans Ende der Liste. Je Verbindung eine kleine Röhre 6 pt hoch, Länge nach Dauer, grün geschlossen oder rot gestrichelt. In 4-aufklaerung die drei Aussagen in 24 pt mit 28 pt Abstand, je ein Erklärsatz 15 pt.
Abnahme: große Dauer direkt unter „Tagebuch“, Tage ohne Tunnel auf einen Blick erkennbar; Aufklärung füllt zwei Drittel der Höhe.
