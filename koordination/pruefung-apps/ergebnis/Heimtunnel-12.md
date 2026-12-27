# Homevia (Heimtunnel): Lauf 12, M1–M6 und Datenschutz-Dateien (27.12.2026)
**Stand:** `claude/vpn-leitbild` = `52a88f173` (Programm `8479d491b`: `1ad46753d` und eine Zeile unter „Zuhause“; danach nur Bilder), geprüft als `e30818263` auf `claude/pruef-heimtunnel13`. Ausgang `e68969061`. Kern, Proxy, Skripte unverändert. Pfade ab `Apps/Heimtunnel/`.

**Bau und Tests:** CI 52153086102 grün beim ersten Versuch, 239 Tests (vorher 225), 0 Fehler. **Fotos:** Lauf 52153325099 fertig, 223 Bilder (105 normal, 118 klein, davon 13 mit 320 Breite). Alle liegen auf dem App-Zweig, die 157 alten sind entfernt, keines ist gemischt. **Ein Bild zählt nicht:** `k10f`, siehe „Fotos“.

| Punkt | Stand | Beleg (`Tests/Runde13Tests.swift`) |
|---|---|---|
| M1 „Verbunden“ beim falschen Zuhause | umgesetzt, Verhalten von iOS am Gerät ungeprüft | siehe unten, 6 Tests |
| M2 Grund verschwiegen | umgesetzt | `ErsterVersuch.warum` in `Logik/HeimErinnerung.swift`: nennt den bekannten Grund, den WLAN-Satz nur bei „antwortet nicht“ im WLAN, und sagt dazu, wenn die Notbremse hält. „Unterwegs“ vergisst ein falsches Kennwort beim Netzwechsel nicht mehr. `testAbschlussSeiteNenntDenGrund` (Gründe × Netze × 8 Sprachen), `testFalschesKennwortBleibtNachDemNetzwechsel` |
| M3 Pause endet ungesagt | umgesetzt | Die Pause bleibt, Homevia verbindet dann nicht von selbst und sagt das auf der Abschluss-Seite. `testNeuesZuhauseBeendetDiePauseNicht` |
| M4 „Kam noch nicht zustande“, obwohl er stand | umgesetzt | „Die Verbindung hat geklappt. Der Tunnel ist jetzt wieder getrennt.“ `testWiederGetrenntIstNichtNieZustandeGekommen` |
| M5 Falscher Grund bei der Erinnerung | umgesetzt | „nicht erlaubt“ und „nicht angenommen“ getrennt. `testErinnerungNenntDenRichtigenGrund` mit Attrappe |
| M6 Erinnerung trotz Zuhause | umgesetzt | Knopf nur ohne Zuhause. `testErinnerungNurOhneZuhause` |
| Erste Verbindung | getestet | Der Ablauf liegt jetzt in `TunnelBedienung.neuesZuhause`. `testErsteVerbindungVonSelbst`: nicht erlaubt → kein Versuch; erlaubt → genau ein Versuch, „verbunden“ erst nach der Meldung von iOS |
| Weiteres Zuhause bei 320 Breite verdeckt (Foto `x3b` aus Lauf 11) | umgesetzt | `x3`, `x3b`: Name des weiteren Zuhauses ganz zu lesen, die Zeile mit der Verbindungsart darunter ist noch halb ausgeblendet und kommt beim Rollen. Vorher lag beides unter dem Knopf |

Fünf neue Sätze in 8 Sprachen, `check_strings.py` ohne Fehler.

## M1: Wohin führt der Tunnel?
**Ursache:** Die App hielt das bei iOS gespeicherte Zuhause für das Ziel des laufenden Tunnels. Sie merkt sich jetzt getrennt, wohin er führte, als er begann (`TunnelController.laufendeID`). Dieser Merker liegt in der Verbindungsuhr und übersteht einen Neustart. „Unterwegs“, „Zuhause“ und WLAN-Prüfung fragen nur noch danach. Weiß die App es nicht, nennt sie keinen Namen.

| Fall | Jetzt | Test |
|---|---|---|
| Neues Zuhause, Tunnel läuft | Nur gespeichert, iOS bekommt nichts, das alte bleibt gewählt. Der Satz „Gleich fragt das iPhone …“ entfällt | `testNeuesZuhauseLaesstDenLaufendenTunnelInRuhe` |
| Anderes Ziel, dann „Nach Hause tunneln“ | Der alte Tunnel endet, erst dann beginnt der neue. Vorher hätte der Start bei stehendem Tunnel nichts bewirkt | derselbe |
| iOS lehnt den Wechsel ab | Der alte Tunnel bleibt und wird genannt | `testAbgelehnterWechselBleibtBeimAlten` |
| Löschen des laufenden Zuhauses | Der Tunnel wird beendet | `testLoeschenDesLaufendenZuhausesBeendetDenTunnel` |
| Bearbeiten | Neuer Name: nichts passiert. Neuer Zugang: Der Tunnel beginnt neu, eine Pause bleibt | `testBearbeitenDesLaufendenZuhauses` |
| Neustart der App | Es zählt der Beginn des Tunnels, auch wenn bei iOS schon ein anderes Zuhause steht | `testNeustartKenntDasZielDesStehendenTunnels` |
| In den iOS-Einstellungen gewechselt | Die App nennt nach dem Öffnen das neue; Ausnahme N1 der Nachprüfung | `testWechselInDenEinstellungenVonIOS` |

**Scheitern die Tests ohne die Änderung?** Einen Lauf gegen den alten Code gibt es nicht: Die Tests nutzen neue Bausteine und ließen sich dort nicht bauen. Nach dem Quelltext scheiterten sie. Der Neustart-Test zeigt es direkt: Das bei iOS gespeicherte Zuhause ist dort „Eltern“, der Tunnel führt nach „Wien“. Die Attrappe behält einen stehenden Tunnel beim Überschreiben; ob iOS das auch tut, zeigt nur ein Gerät. Die App ist jetzt nicht mehr darauf angewiesen.

## Datenschutz-Dateien: anders als beauftragt
- **Die App braucht den Eintrag für Datei-Zeitstempel nicht.** `ResultCache.swift` liegt im Foto-Kern, und Homevia enthält ihn nicht (`project.yml`: „kein Paket“). Der eigene Code der App liest keine Zeitstempel. Ich habe dort nichts eingetragen, weil die Angabe falsch wäre. Soll sie trotzdem hinein, genügt ein Block in `Resources/PrivacyInfo.xcprivacy`, und der Test darunter ist anzupassen.
- **Die Tunnel-Erweiterung braucht eine eigene Datei und hatte keine.** Apple verlangt sie für jedes Bündel, dessen Programm solche Funktionen benutzt ([Apple, Describing use of required reason API](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api)). Die Go-Laufzeit in WireGuard benutzt `fstat` und die Zeit seit dem Start. Neu: `Tunnel/PrivacyInfo.xcprivacy` mit C617.1 und 35F9.1. Welche Gründe genau passen, ist meine Zuordnung nach dem Go-Quelltext; das fertige Programm habe ich nicht durchsucht.
- `testDatenschutzDateienLiegenBei` prüft, dass beide Dateien in der gebauten App liegen. Festgehalten in `STORE.md`.

## Fotos
Alle 223 in der Übersicht angesehen, groß nur `4d3`, `k4d3`, `x4d3`, `4a`, `x3b`, `4i3`, `4i4`, `4i5`, `k4i4`, `k4i5` und `k10f`.
- **L1 mit echter Tastatur:** Titel, alle Felder und „Weiter“ sind auf allen drei Breiten ganz zu sehen.
- **Abschluss-Seite:** `4i4` nennt Benutzername und Kennwort, `4i5` sagt, dass der bisherige Tunnel bleibt. Kein Bild gibt es für „Pausiert“, „wieder getrennt“ und Grund plus Notbremse (bis zu vier Sätze).
- **Design aus Lauf 11:** rote Tür, Tunnel unter „Zuhause“, „Licht an“, Erinnerungs-Knopf und Pause unter „Ich“ sehen hell, dunkel und klein aus wie gebaut.
- **`k10f` ist falsch:** Es soll „Zuhause antwortet nicht“ zeigen, zeigt aber den Startzustand und ist dieselbe Datei wie `k10`. Mit gleichen Angaben stimmte es in Lauf 11, und `10f` und `k1d` stimmen auch jetzt. Vermutung, nicht belegt: Der Simulator meldete während des Fotos einen Netzwechsel, und dann löscht die App diesen Fehler mit Absicht (`TunnelController.netzGewechselt`). Vorschlag für Lauf 13: im Beispielbetrieb den Netzwechsel übergehen.

## Entscheidungen
- **Neuer Zugang trennt kurz:** Wer Adresse oder Kennwort des laufenden Zuhauses ändert, bekommt gleich eine neue Verbindung. Sonst stünde „Verbunden“ bei einer Adresse, zu der der Tunnel nicht führt.
- **320 Breite:** Der Satz „Tippe auf ein Zuhause …“ entfällt dort, damit das weitere Zuhause selbst zu sehen ist.

## Offen
- N1–N5 aus der Nachprüfung sind nicht gebaut, sie kommen nach Vorgabe in Lauf 13. Der nächste Punkt ist N2.
- Wird ein Zuhause gelöscht, während der Auto-Schutz pausiert, übernimmt das nächste Zuhause mit Plus ohne Pause. Das war schon vorher so und stand nicht im Auftrag.
- Nur am Gerät prüfbar: was iOS beim Überschreiben, Wechseln und Löschen mit einem stehenden Tunnel macht; falsches Kennwort an echter FRITZ!Box; Notbremse beim ersten Versuch; Mitteilung um 19 Uhr; VoiceOver.
- Kein Test entfernt oder abgeschwächt, keine alte Erwartung geändert.
