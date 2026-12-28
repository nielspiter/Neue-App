# Funktionsumbau: Stand je App (zuerst lesen, wenn es um F1–F4 geht)
Erzeugt mit `werkzeuge/funktion/stand.py`, nicht von Hand ändern. Kriterien: `FUNKTION_MESSWERTE.md`. Entscheidungen des Inhabers: `FUNKTION_ENTSCHEIDUNGEN.md`.
Umgebaut: 46 · davon unabhängig geprüft und bestanden: 37 · davon Mac-Test grün auf dem letzten Stand: 14.
Zweig je App: `claude/funktion-<app klein>`. Er enthält den Stand des App-Zweigs plus die Funktionspunkte und ist **noch nicht** in die App-Zweige übernommen.

## So geht es weiter (jeder Zugang)
1. Rot oder „älterer Stand“: letzten Stand auf dem Mac testen (`werkzeuge/funktion/mac-tests.sh`), Fehler beheben, `mac.json` ergänzen.
2. „nicht bestanden“: Mangel ist laut Spalte „Offen“ meist schon behoben; nur diese Korrektur noch einmal unabhängig prüfen (`2_NACHPRUEFEN.md`), Bericht ergänzen.
3. Geprüft und grün: Zweig in den App-Zweig der App übernehmen (ABLAUF.md, Zeile der App), dabei gemeinsam testen.
4. Danach die Aufgaben ohne Umbau (Spalte „Offen“) und die eigenen Vorteile aus `design-elemente/VORTEILE.md` nach `1_BAUEN.md`.
5. Vor TestFlight, nicht vorher: Kennungen und App-Gruppen der neuen Erweiterungen bei Apple, Eintrag in `scripts/asc_faehigkeiten.json`; neue Bildschirmfotos.

| App | Letzter Commit | Nachprüfung | Mac-Test | Offen |
|---|---|---|---|---|
| Astrologie (Aspekta) | `8815e380c` | bestanden | rot (älterer Stand f70729c3c) | Mac rot nur wegen fehlender Hilfeseiten im Testaufbau, wiederholen |
| Autolupe (Rondaro) | kein Umbau | – | – |  |
| Bauchgefuehl (Trinota) | kein Umbau | – | – | FM1 offen, im nächsten Bau |
| BibelGlaube (Lucevia) | `4eaef655f` | bestanden | rot (älterer Stand 711640e51) | Apple: Widget und App-Gruppe · Ja des Inhabers: FM4 |
| Blattkunde (Sepalio) | `a71eb6fc6` | bestanden | grün (letzter Stand) |  · Ja des Inhabers: FM3 |
| Boerse (Belego) | `c8e4979c0` | bestanden | grün (älterer Stand e93b478cf) |  · Ja des Inhabers: FM2 |
| Briefklar | kein Umbau | – | – | FM2–FM4 offen, im nächsten Bau · Ja des Inhabers: FM1 |
| Entdeckerfuchs | kein Umbau | – | – | FM1–FM2 offen, im nächsten Bau |
| Fangbuch (Finmetra) | `06594b106` | bestanden | rot (älterer Stand 0af95df05) |  |
| Farbsaison | `0dc8df6b5` | bestanden | grün (letzter Stand) |  |
| Formwerk | `f9c0b0159` | bestanden | grün (älterer Stand 1cda4342e) | FM1 liegt auf claude/funktion-formwerk-spaeter-auswerten (Fotos würden gesendet) |
| Fundwert (Estimaro) | `74a4b52d1` | bestanden | grün (letzter Stand) |  |
| GainPlate (Kalorama) | kein Umbau | – | – | FM1 offen, im nächsten Bau |
| Gruenteller (Grünteller) | `a9fd73ced` | bestanden | grün (älterer Stand 7b174f2d1) |  |
| Haarbild | `208ff42ee` | bestanden | grün (älterer Stand 7c954e5f8) | FM1 Selbstauslöser braucht Änderung in Packages/PhotoCore |
| Habgut | `df20324a2` | bestanden | grün (letzter Stand) |  · Ja des Inhabers: FM3 |
| Haltungscheck (Setfolio) | kein Umbau | – | – |  |
| Handfest (Metriva) | `ac58b1d69` | bestanden | grün (älterer Stand 479672eb9) |  |
| Hausakte (Folenda) | `eaab3353c` | bestanden | grün (älterer Stand 7393c7a07) | nach dem grünen Lauf noch geändert |
| Hausrunde (Lapio) | `7cf5fae30` | bestanden | grün (älterer Stand 73cc3d7d1) |  |
| Heimtunnel (Homevia) | `67aa1eeaf` | – | – | FM1–FM3 gebaut; Nachprüfung und Mac-Test offen (Mac braucht Go) |
| JagdKarte (VentoMap) | `79b68eb9f` | bestanden | rot (älterer Stand 1f6734bd8) | drei rote Tests behoben, Mac-Test wiederholen · Ja des Inhabers: FM3 |
| Kartenwert (Valtago) | `ca383cbe3` | bestanden | grün (älterer Stand 2e6fa3c50) | FM1 braucht Änderung in Packages/PhotoCore CaptureView |
| Ketoblick | `fb9339ea4` | bestanden | grün (älterer Stand 8102bcd53) | Mängel behoben, Nachkontrolle bestanden; Gesundheitstexte fachlich gegenlesen |
| Laechelcheck (Lächelcheck) | `2b8776b26` | bestanden | grün (älterer Stand d52f1c23a) |  |
| Leichtraum | `5740b9c31` | bestanden | grün (letzter Stand) |  |
| Lichtprobe (Gradino) | `ebdb162b4` | bestanden | – | Mac-Test braucht zusätzlich qa/beispielfotos |
| Lichtung (FotoSaldo) | `7a9584f8b` | nicht bestanden | rot (älterer Stand 681d9da83) | Mängel vor dem Löschen des Originals behoben, Nachkontrolle nötig (streng); UI-Test EchteMediathek:165 rot, vermutlich älter (accessibilityHidden in RootView) |
| MedizinWissen (TintaTempo) | `caec8e4fe` | bestanden | grün (älterer Stand 991655999) |  |
| Menuewahl (Menüwahl) | `e4f5d3617` | bestanden | grün (älterer Stand aabfbdce1) |  |
| Monatsrest (Quedo) | `57a56aa9f` | nicht bestanden | rot (älterer Stand 6828c17ef) | Datenverlust-Mangel behoben, Nachkontrolle nötig; Apple: Widget und App-Gruppe |
| Nachgefragt (Klarilo) | kein Umbau | – | – |  · Ja des Inhabers: FM2 |
| Notenpult (NotaVolta) | kein Umbau | – | – |  |
| Paketlotse (Pakuno) | `0b0e5f0db` | bestanden | grün (letzter Stand) | Apple: Teilen-Erweiterung und App-Gruppe · Ja des Inhabers: FM1 |
| Pendelplan (Alternio) | `80262e2d1` | bestanden | grün (letzter Stand) |  · Ja des Inhabers: FM4 |
| Pfotencheck | `69234c27b` | bestanden | grün (letzter Stand) |  |
| Preiswacht (LimitBell) | `2e09536c0` | nicht bestanden | rot (älterer Stand 2afe68806) | Mangel behoben (alle geteilten Seiten der Suchstunde), Nachkontrolle nötig · Ja des Inhabers: FM1, FM2 |
| Pulsbuch (TensiNote) | `db521d1a3` | bestanden | grün (älterer Stand 915941260) |  |
| Rasenrat | `568957d7d` | bestanden | grün (letzter Stand) |  · Ja des Inhabers: FM3 |
| Restitu | `7e40d5f3d` | bestanden | grün (letzter Stand) | FM1 Abgleich mit amtlichem Register offen (Host war gesperrt) |
| Restlos | kein Umbau | – | – | FM1–FM3 offen, zuständig: Chat der App |
| Rezeptheft (CookTab) | `4d78de4e0` | nicht bestanden | rot (älterer Stand b0d6f8f2d) | Mangel behoben (unladbarer Link), Nachkontrolle nötig; Apple: Teilen-Erweiterung und App-Gruppe |
| Rotstift (Margino) | `1fea8d4da` | bestanden | grün (letzter Stand) |  |
| Schaltpult (Zapuno) | `5827d3270` | bestanden | rot (älterer Stand 7f1136967) | testAbrissNachDemSenden war rot (Zeitverhalten?), wiederholen |
| SchlafTagebuch (Tintono) | `06ae24124` | bestanden | grün (letzter Stand) |  |
| Spurenfrei | kein Umbau | – | – | FM1–FM2 offen, zuständig: Chat der App |
| Startbahn (Avinota) | `1ea950edf` | nicht bestanden | grün (älterer Stand 003a9f9e4) | Zähler auf dem Sperrbildschirm geändert, Nachkontrolle nötig; FM2 Kalender nicht gebaut (Zusage der Datenschutzseite); Apple: Widget · Ja des Inhabers: FM1 |
| Stilfaden | `67fa4d4ea` | bestanden | grün (letzter Stand) |  |
| Verabredet (PlanDuo) | `9d59d7082` | – | – | FM2 gebaut; Nachprüfung und Mac-Test offen; Server ist Entscheidung · Ja des Inhabers: FM1 |
| Vorfahrt (Etavo) | `3c9480fd6` | – | – | FM3 gebaut, FM2 begonnen (266 Fragen, 66 fehlen bis 40 je Thema); **Rechtstexte und Paragrafen gegen den amtlichen Text lesen** (StVG-Änderung 2026), Seite war gesperrt; Nachprüfung und Mac-Test offen · Ja des Inhabers: FM1 |
| Wandklar (Murento) | `bb1a38331` | bestanden | rot (älterer Stand d3d93edfb) |  |
| Wegbuch (Kilovia) | kein Umbau | – | – | FM2 offen · Ja des Inhabers: FM1 |
| Wiederwert (Etikami) | `6fd52bf91` | bestanden | rot (älterer Stand d9deae01f) |  · Ja des Inhabers: FM4 |
| Wohnidee (Etapio) | kein Umbau | – | – |  · Ja des Inhabers: FM1 |
| Wortfang (Pictolex) | `376a37d53` | – | – | Etappe 1 gebaut (20 Szenen, 160 Wörter); Nachprüfung und Mac-Test offen; 20 Szenen fehlen bis zum Ziel, Anleitung in Apps/Wortfang/UEBERGABE.md; Wörter muttersprachlich gegenlesen |
| Wortlaut (Fonotinta) | `98cab536f` | bestanden | – | Mac-Test braucht qa/StoreTests (im Skript enthalten); Apple: Widget-Kennung |
| Zeilenweise (ManuLinea) | `fe45ef3dd` | bestanden | rot (älterer Stand 864281cc0) | Baufehler im Suchtest behoben, Mac-Test wiederholen |
| Zutatenklar (Listinta) | kein Umbau | – | – | FM1 und weitere offen, im nächsten Bau |
| Zyklus (Calendula) | `4ef18978e` | bestanden | grün (letzter Stand) | Apple: HealthKit an der App-Kennung |
