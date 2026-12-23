# Schaltpult (Zapuno) – Ergebnis 6
- Zweig `claude/fernbedienung-leitbild`, Programmstand **a564af131**. Kern (`Packages/`) nicht geändert.
- **Bau und Tests:** CI-Lauf 51346359229 grün, 123 Tests, 0 Fehler. Prüfstand c1c8d1891 auf `claude/pruef-schaltpult6`, unterscheidet sich nur in `scripts/aktive_apps.txt`. Zwei Anläufe bekamen keinen Mac und wurden neu angestellt; keine Korrekturrunde am Quelltext.
- **Fotos:** voller Satz, 112 Bilder, vom selben Prüfstand, alle angesehen, auf dem App-Zweig unter `docs/screenshots/Schaltpult-*.jpg` (danach nur Bilder geändert, kein Quelltext). Läufe 51346737629 (Teil 2; bekam für Teil 1 keinen Mac und gilt darum als abgebrochen) und 51353868625 (Teil 1, grün im 5. Anlauf). 55 Bilder sind neu oder anders, die übrigen kamen unverändert heraus.
- **Zwei Mängel auf den Fotos, nicht behoben** (hätten einen weiteren Mac-Lauf gebraucht): 44 und 85 schneiden eine Textzeile direkt über dem Knopf an, ohne Trennlinie. Der Text rollt und ist lesbar. Behebung klein: dieselbe Linie wie auf 56, in `CheckView.swift` und `SearchView.swift`.

T = Test, F = Foto, Q = nur am Quelltext. Pfade unter `Apps/Schaltpult/Sources/`.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 LG, Rest M1 | umgesetzt | Vor `turnOff`, beim Öffnen, nach der Rückkehr, nach dem Satz und alle 10 s, solange er aus ist, fragt Zapuno `getPowerState`. „Active Standby“, „Suspend“, „Power Off“ und der Weg dorthin: nichts senden, Pult grau, Satz. T `testKeinZweitesAusInBereitschaft`, `testOhneAuskunftWirdGesendet`, `testZustandsWoerter` (nachgebauter LG) | echter LG. Beim Koppeln wird zusätzlich das Recht `READ_POWER_STATE` erbeten; schon gekoppelte LG geben die Auskunft evtl. erst nach neuem Koppeln, bis dahin wird gesendet wie bisher |
| P1 Philips | umgesetzt | fragt `/powerstate`; keine Auskunft = senden wie bisher. T `testPhilipsZustand` | Antwortformat aus Erfahrung mit der Schnittstelle, keine amtliche Quelle gefunden; am Gerät prüfen |
| P2 3 Sekunden ab dem Senden | umgesetzt | T `testLangsameLeitungSendetNurEinmal` (4 s Bremse, Druck bei 0 und 3,5 s: einmal). Gesperrter Druck: leichtes Tastgefühl und „Ein / Aus“ im Fernseher | – |
| P3 Treffer schließt das Foto | umgesetzt | `AppNav.drop`; T `testTrefferSchliesstDasFotoNicht` | der Test prüft den Seitenstapel, nicht die Kamera selbst |
| P4 Roku, Rest N2 | umgesetzt | 401/403 schon bei der Auskunft = abgelehnt. Bei Roku und Philips heißt es „Zugriff erlaubt“ erst nach einer angenommenen Taste, vorher „Noch nicht geprüft“ mit Knopf „„Start“ testen“; nach einer Ablehnung derselbe Knopf und die Einstell-Schritte. T `testRokuErstNachEinerTaste`, `testRokuVerweigertSchonDieAuskunft`; F 44, 44a | echter Roku |
| P5 verworfenes „Aus“ | umgesetzt | T `testVerworfenesAusSperrtNicht` | – |
| P6 Doppeltipp | umgesetzt | T `testDoppeltipp` | – |
| P7 Ziffern 320×568 | umgesetzt | Block 182 pt, Feld 44 pt; `MasseTests` misst jetzt das Feld; F 82a | – |
| P8 Weitersuchen | umgesetzt | T `testWeitersuchenIstZuSehen`; F 27a | – |
| P9 `STORE.md` | umgesetzt | „Ton-Säule“ in 8 Sprachen und in der Bilderliste | – |
| D1 stumm | umgesetzt | Zeichen bleibt im Fernseher, letzte Zahl durchgestrichen, „Ton einschalten“ zweizeilig. Nur bei Meldung des Fernsehers. T `testStummNurWennGemeldet`; F 21, 21a, 74, 90a | Samsung, Google TV und Roku zeigen nur kurz „Stumm“. Wird mit der Original-Fernbedienung laut gestellt, merkt Zapuno es erst bei der nächsten Ton-Taste oder Rückkehr |
| D2 dunkel | umgesetzt | Randlose matte Flächen, Werte unten. T `KontrastTests` (hell und dunkel mindestens 4,5:1); F 90–93b | – |
| D3 Bild geht aus | umgesetzt | Bild, Linie, Punkt, „Aus“; rückwärts, wenn er wieder an ist. Nur nach angenommenem „Aus“, nie bei fehlender Verbindung. Reines Bild, die nächste Taste bricht es ab. „Bewegung reduzieren“: 0,2 s Überblenden. F 22a–22f | Bewegung selbst nicht gesehen. Bei Samsung, Sony, Roku und Google TV läuft es nicht: Zapuno weiß dort nicht, ob das Bild an- oder ausgeht |
| D4 Komma | umgesetzt | F 28, 28a | Der Satz erscheint nur, wo die Region ein Komma verwendet |
| D5 große Schrift | umgesetzt | F 56 („Adresse eingeben“ ganz, Linie über dem Knopf), 61; Wort-Test in 8 Sprachen strenger (10 pt Luft) | Bei 320 pt haben die Farbtasten 6 statt 10 pt Luft. In 56 liegt jetzt die dritte Zeile unter der Linie, sie rollt |
| D6 Apps beim Daumen | umgesetzt | F 03, 95; ab neun Apps rollt die Liste von oben | – |
| Datenschutz- und Hilfeseite | angelegt, nicht veröffentlicht | Fehlten im Repo. Neu: `docs/schaltpult/privacy.html`, `docs/schaltpult/support.html`, gegen den Code geprüft | Name, Anschrift, E-Mail sind Platzhalter (Inhaber) |

## Ein/Aus: die Tabelle
Ein Zustand je Fernseher in `TV/PowerSwitch.swift`. „An“ wird bei Umschaltern nie behauptet, darum steht dort immer „Ein / Aus“ (fr, es, it, pt im Kopf kurz „On / Off“, VoiceOver sagt es ganz). Die Regeln haben Tests in `EinAusTabelleTests`, `EinAusAblaufTests` oder `LGBereitschaftTests`.

**LG, Philips (können nur ausschalten)**

| Lage | gesendet | auf der Taste danach |
|---|---|---|
| an oder unbekannt, Druck | erst Frage „bist du an?“, dann Aus | Aus, nach Annahme Ein |
| dasselbe, aber er meldet „aus“ | nichts, Satz „Einschalten“ | Ein |
| Doppeldruck oder langsame Leitung (Aus noch unterwegs) | nichts Zweites | Aus, nach Annahme Ein |
| aus, von ihm selbst gemeldet, Druck | nichts, Satz | Ein |
| aus, nur Befehl angenommen, Druck | nichts, Satz | nach dem Satz Aus, außer er meldet „aus“ |
| Satz sichtbar | nichts (Blatt liegt darüber) | Ein, Pult grau |
| Taste davor scheitert, Aus verworfen | nichts | Aus, nächster Druck sendet |
| Aus scheitert | Fehlersatz | Aus, nächster Druck sendet |
| Abbruch durch Hintergrund | höchstens das eine | Aus; `probe` fragt nach, vor dem nächsten Aus wird wieder gefragt |
| Rückkehr aus dem Hintergrund | nur die Frage | meldet er „aus“: Ein; „an“ oder keine Auskunft: Aus |
| eingeschaltet mit der Original-Fernbedienung | alle 10 s die Frage | Aus |

**Samsung, Sony, Roku, Google TV (ein Befehl schaltet um)**

| Lage | gesendet | auf der Taste |
|---|---|---|
| an, aus, unbekannt, Druck | Umschalten | Ein / Aus |
| Doppeldruck, langsame Leitung (noch unterwegs) | nichts Zweites, Antwort im Fernseher | Ein / Aus |
| bis 3 s nach dem Senden | nichts, Antwort im Fernseher | Ein / Aus |
| ab 3 s nach dem Senden | Umschalten | Ein / Aus |
| Taste davor scheitert oder Senden scheitert | nichts Weiteres | Ein / Aus, nächster Druck sendet sofort |
| Abbruch mitten im Senden | vielleicht angekommen, darum 3 s Pause | Ein / Aus |
| Rückkehr | nichts | Ein / Aus |

**Beispiel-Fernseher:** weiß es selbst; „Aus“ schaltet aus, „Ein“ schaltet ein.

Grenze: Dauert ein Umschalter länger als 3 s, bis er dunkel ist, kann ein bewusster weiterer Druck ihn wieder einschalten.

## Kontrast im Dunkeln (nachgerechnet)
Sender 7,2 · Ton 9,1 · Steuern 6,3 · OK 7,5 · Antwort Sender 8,3, Ton 9,1, Steuern 7,6 · Nebentext auf Sender 6,1, Ton 5,6, Steuern 6,2 · ohne Verbindung 7,2.
Hell geändert ist nur, was D1 verlangt (gelber Stumm-Zustand); alle übrigen hellen Farbwerte sind gleich.

## Einstell-Schritte: Quellen
Nur aus Suchergebnissen gelesen; die Seiten selbst waren von hier aus gesperrt. Nicht am Gerät bestätigt, darum vorsichtig formuliert („meist“, „je nach Baujahr“).
- Roku ab OS 14.1: „Control by mobile apps“ muss auf „Enabled“ stehen: https://developer.roku.com/dev/docs/external-control-api. „Limited“ lehnt Tasten ab (Nutzerberichte): https://community.roku.com/t5/Wi-Fi-connectivity/No-more-ECP-or-how-to-loses-customers-in-a-single-update/td-p/1033350. Text: „Aktiviert“, auf manchen Geräten „Standard“.
- Samsung, Geräteverbindungsmanager: https://eu.community.samsung.com/t5/tv/smart-device-trying-to-connect-everytime/td-p/1260107 (Nutzerforum). Der Weg wechselt je Baujahr.
- Sony, „IP control“ unter Netzwerk oder BRAVIA-Einstellungen: https://helpguide.sony.net/tv/ggar1/v1/en-142/07-02_17.html
- LG-Zustände und das Recht `READ_POWER_STATE` (gelesen): https://github.com/home-assistant-libs/aiowebostv

## Geänderte Tests
102 → 123, keiner gelöscht.
- Kapsel-Test: „On / Off“ statt „Apagar“ als Kurzwort, weil ein Umschalter mit „Aus“ nicht die ganze Wahrheit sagt; der Aufruf `narrow` entfällt.
- Wort-Test der Säulen: Luft 5 → 10 pt je Seite, dafür bei 17 pt bis 85 % verkleinert. „Ton einschalten“ wird jetzt als zwei Zeilen gemessen.

## Eigene Entscheidungen
- „Was Zapuno speichert“ nannte nur das Foto. Mitgeschickt werden auch Sprache, Region und eine zufällige Kennung gegen Missbrauch (`AnalysisClient.swift:134-138`): in 8 Sprachen ergänzt, steht auch auf der Datenschutzseite. Der kurze Satz an der Kamera („Nur dieses Foto wird übertragen“) ist unverändert und damit ungenau: bitte entscheiden, ob er auch ergänzt werden soll.
- Foto 44 zeigt jetzt eine echte Ablehnung statt eines gestellten Zustands.

## Nicht geprüft
- Kein echter Fernseher, kein echtes iPhone, kein VoiceOver, kein Tastgefühl, keine Bewegung, kein echter Kauf.
- Neue Übersetzungen nicht von Muttersprachlern gelesen. Die Menünamen der Fernseher in den anderen Sprachen sind nicht am Gerät belegt.
- Die beiden Netzseiten sind keine Rechtsberatung und vor dem Veröffentlichen vom Inhaber zu lesen.
