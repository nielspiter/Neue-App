# Funktionsumbau: Stand je App (zuerst lesen, wenn es um F1–F4 geht)
Erzeugt mit `werkzeuge/funktion/stand.py`, nicht von Hand ändern. Kriterien: `FUNKTION_MESSWERTE.md`. Entscheidungen des Inhabers: `FUNKTION_ENTSCHEIDUNGEN.md`.
Umgebaut: 47 · davon unabhängig geprüft und bestanden: 42 · davon Mac-Test grün auf dem letzten Stand: 45.
Zweig je App: `claude/funktion-<app klein>`. Er enthält den Stand des App-Zweigs plus die Funktionspunkte und ist **noch nicht** in die App-Zweige übernommen.

## So geht es weiter (jeder Zugang)
1. Rot oder „älterer Stand“: letzten Stand auf dem Mac testen (`werkzeuge/funktion/mac-tests.sh`), Fehler beheben, `mac.json` ergänzen.
2. „nicht bestanden“: Mangel ist laut Spalte „Offen“ meist schon behoben; nur diese Korrektur noch einmal unabhängig prüfen (`2_NACHPRUEFEN.md`), Bericht ergänzen.
3. Geprüft und grün: Zweig in den App-Zweig der App übernehmen (ABLAUF.md, Zeile der App), dabei gemeinsam testen.
4. Danach die Aufgaben ohne Umbau (Spalte „Offen“) und die eigenen Vorteile aus `design-elemente/VORTEILE.md` nach `1_BAUEN.md`.
5. Vor TestFlight, nicht vorher: Kennungen und App-Gruppen der neuen Erweiterungen bei Apple, Eintrag in `scripts/asc_faehigkeiten.json`; neue Bildschirmfotos.

„Mac-Test“ umfasst auch Läufe auf den Macs von GitHub (seit 28.12. abends, Zweige `claude/pruef-<app>-end`).

| App | Letzter Commit | Nachprüfung | Mac-Test | Offen |
|---|---|---|---|---|
| Astrologie (Aspekta) | `8815e380c` | bestanden | grün (letzter Stand) |  |
| Autolupe (Rondaro) | kein Umbau | – | – |  |
| Bauchgefuehl (Trinota) | kein Umbau | – | – | FM1 gebaut und geprüft, GitHub grün auf dem App-Zweig (f47f5d384) |
| BibelGlaube (Lucevia) | `4eaef655f` | bestanden | grün (letzter Stand) | Apple: Widget und App-Gruppe · Ja des Inhabers: FM4 |
| Blattkunde (Sepalio) | `a71eb6fc6` | bestanden | grün (letzter Stand) |  · Ja des Inhabers: FM3 |
| Boerse (Belego) | `c8e4979c0` | bestanden | grün (letzter Stand) |  · Ja des Inhabers: FM2 |
| Briefklar | kein Umbau | – | – | FM2–FM4 offen, im nächsten Bau · Ja des Inhabers: FM1 |
| Entdeckerfuchs | kein Umbau | – | – | FM1–FM2 offen, im nächsten Bau |
| Fangbuch (Finmetra) | `06594b106` | bestanden | grün (letzter Stand) |  |
| Farbsaison | `0dc8df6b5` | bestanden | grün (letzter Stand) |  |
| Formwerk | `f9c0b0159` | bestanden | grün (letzter Stand) | FM1 liegt auf claude/funktion-formwerk-spaeter-auswerten (Fotos würden gesendet) |
| Fundwert (Estimaro) | `74a4b52d1` | bestanden | grün (letzter Stand) |  |
| GainPlate (Kalorama) | `c6e8a97bc` | – | grün (letzter Stand) | FM1 gebaut; klare Zahl statt Spanne (c6e8a97bc) unabhängig nachprüfen |
| Gruenteller (Grünteller) | `a9fd73ced` | bestanden | grün (letzter Stand) |  |
| Haarbild | `208ff42ee` | bestanden | grün (letzter Stand) | FM1 Selbstauslöser braucht Änderung in Packages/PhotoCore |
| Habgut | `df20324a2` | bestanden | grün (letzter Stand) |  · Ja des Inhabers: FM3 |
| Haltungscheck (Setfolio) | kein Umbau | – | – |  |
| Handfest (Metriva) | `ac58b1d69` | bestanden | grün (letzter Stand) |  |
| Hausakte (Folenda) | `eaab3353c` | bestanden | grün (letzter Stand) | nach dem grünen Lauf noch geändert |
| Hausrunde (Lapio) | `7cf5fae30` | bestanden | grün (letzter Stand) |  |
| Heimtunnel (Homevia) | `67aa1eeaf` | – | grün (letzter Stand) | FM1–FM3 gebaut; Nachprüfung offen (Test nur auf GitHub, der Mac braucht Go) |
| JagdKarte (VentoMap) | `79b68eb9f` | bestanden | grün (letzter Stand) |  · Ja des Inhabers: FM3 |
| Kartenwert (Valtago) | `ca383cbe3` | bestanden | grün (letzter Stand) | FM1 braucht Änderung in Packages/PhotoCore CaptureView |
| Ketoblick | `fb9339ea4` | bestanden | grün (letzter Stand) | Mängel behoben, Nachkontrolle bestanden; Gesundheitstexte fachlich gegenlesen |
| Laechelcheck (Lächelcheck) | `2b8776b26` | bestanden | grün (letzter Stand) |  |
| Leichtraum | `5740b9c31` | bestanden | grün (letzter Stand) |  |
| Lichtprobe (Gradino) | `ebdb162b4` | bestanden | grün (letzter Stand) |  |
| Lichtung (FotoSaldo) | `76fd5b959` | bestanden | rot (älterer Stand 6b08f1545) | Nachkontrolle bestanden; Lauf 52403228986 auf Intel rot: iOS-Löschabfrage kam erst nach der Wartezeit des Tests, Wiederholung auf macos-26 läuft (Zweig claude/pruef-lichtung-end); am Gerät offen: lange, HDR- und Hochformat-Videos |
| MedizinWissen (TintaTempo) | `caec8e4fe` | bestanden | grün (letzter Stand) |  |
| Menuewahl (Menüwahl) | `e4f5d3617` | bestanden | grün (letzter Stand) |  |
| Monatsrest (Quedo) | `57a56aa9f` | bestanden | grün (letzter Stand) | Nachkontrolle bestanden; Apple: Widget und App-Gruppe |
| Nachgefragt (Klarilo) | kein Umbau | – | – |  · Ja des Inhabers: FM2 |
| Notenpult (NotaVolta) | kein Umbau | – | – |  |
| Paketlotse (Pakuno) | `0b0e5f0db` | bestanden | grün (letzter Stand) | Apple: Teilen-Erweiterung und App-Gruppe · Ja des Inhabers: FM1 |
| Pendelplan (Alternio) | `80262e2d1` | bestanden | grün (letzter Stand) |  · Ja des Inhabers: FM4 |
| Pfotencheck | `69234c27b` | bestanden | grün (letzter Stand) |  |
| Preiswacht (LimitBell) | `2e09536c0` | bestanden | grün (letzter Stand) |  · Ja des Inhabers: FM1, FM2 |
| Pulsbuch (TensiNote) | `db521d1a3` | bestanden | grün (letzter Stand) |  |
| Rasenrat | `568957d7d` | bestanden | grün (letzter Stand) |  · Ja des Inhabers: FM3 |
| Restitu | `7e40d5f3d` | bestanden | grün (letzter Stand) | FM1 Abgleich mit amtlichem Register offen (Host war gesperrt) |
| Restlos | kein Umbau | – | – | FM1–FM3 offen, zuständig: Chat der App |
| Rezeptheft (CookTab) | `4d78de4e0` | bestanden | grün (letzter Stand) | Nachkontrolle bestanden; Apple: Teilen-Erweiterung und App-Gruppe |
| Rotstift (Margino) | `1fea8d4da` | bestanden | grün (letzter Stand) |  |
| Schaltpult (Zapuno) | `5827d3270` | bestanden | grün (letzter Stand) |  |
| SchlafTagebuch (Tintono) | `06ae24124` | bestanden | grün (letzter Stand) |  |
| Spurenfrei | kein Umbau | – | – | FM1–FM2 offen, zuständig: Chat der App |
| Startbahn (Avinota) | `1ea950edf` | bestanden | grün (letzter Stand) | Nachkontrolle bestanden; klein: Boarding-Zähler bleibt bei 0:00 stehen; FM2 Kalender nicht gebaut (Zusage der Datenschutzseite) · Ja des Inhabers: FM1 |
| Stilfaden | `67fa4d4ea` | bestanden | grün (letzter Stand) |  |
| Verabredet (PlanDuo) | `9d59d7082` | – | grün (letzter Stand) | FM2 gebaut; Nachprüfung offen; Server ist Entscheidung · Ja des Inhabers: FM1 |
| Vorfahrt (Etavo) | `4ac4ac910` | – | grün (letzter Stand) | FM3 gebaut, FM2 begonnen (266 Fragen, 66 fehlen bis 40 je Thema); **Rechtstexte und Paragrafen gegen den amtlichen Text lesen** (StVG-Änderung 2026), Seite war gesperrt; Nachprüfung offen, Prüflauf 52403309690 läuft · Ja des Inhabers: FM1 |
| Wandklar (Murento) | `bb1a38331` | bestanden | grün (letzter Stand) |  |
| Wegbuch (Kilovia) | kein Umbau | – | – | FM2 offen · Ja des Inhabers: FM1 |
| Wiederwert (Etikami) | `6fd52bf91` | bestanden | grün (letzter Stand) |  · Ja des Inhabers: FM4 |
| Wohnidee (Etapio) | kein Umbau | – | – |  · Ja des Inhabers: FM1 |
| Wortfang (Pictolex) | `376a37d53` | – | grün (letzter Stand) | Etappe 1 gebaut (20 Szenen, 160 Wörter); Nachprüfung offen; 20 Szenen fehlen bis zum Ziel, Anleitung in Apps/Wortfang/UEBERGABE.md; Wörter muttersprachlich gegenlesen |
| Wortlaut (Fonotinta) | `98cab536f` | bestanden | – | Mac-Test braucht qa/StoreTests (im Skript enthalten); Apple: Widget-Kennung |
| Zeilenweise (ManuLinea) | `fe45ef3dd` | bestanden | grün (letzter Stand) |  |
| Zutatenklar (Listinta) | kein Umbau | – | – | FM1, FM2 gebaut und geprüft, GitHub grün auf dem App-Zweig (20a8d8a73) |
| Zyklus (Calendula) | `4ef18978e` | bestanden | grün (letzter Stand) | Apple: HealthKit an der App-Kennung |
