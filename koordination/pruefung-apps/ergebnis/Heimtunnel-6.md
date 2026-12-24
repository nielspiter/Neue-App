# Heimtunnel (Homevia) – Ergebnis Runde 6
- Zweig `claude/vpn-leitbild`, App-Stand `7625751a3` (Fotosatz danach: `0476e52f1`), Kern unverändert
- Bau und Tests des letzten Stands: Lauf 51592960676 grün, 138 Tests, 0 Fehler (Prüfstand `ee71e0db6`, macos-26-intel)
- Davor grün: 51545905574 (`8d7ef9283`, Prüfstand `707382f23`) und 51568804199 (`5e406ff94`, Prüfstand `ff367c430`), je 138 Tests, 0 Fehler
- Fotos: volle Serie 51546160988 (70 Bilder, alle angesehen, Mängel behoben), volle Serie 51568948398 (70 Bilder, alle angesehen, ein Rest auf k10f behoben), danach die Bilder 10* neu: 51593137049 (Prüfstand `ee71e0db6`, angesehen). Vollständiger Satz mit 70 Bildern liegt unter `docs/screenshots`, die 13 alten sind entfernt
- STORE.md geprüft: Einmalkauf, es wird kein Gratis-Test versprochen, keine Änderung nötig

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| H1 Abgerissener Tunnel | umgesetzt | `Logik/HandschlagWaechter.swift` (`sollAufgeben`), `Logik/Versuchspause.swift`, `Tunnel/PacketTunnelProvider.swift`; 7 Tests in `Tests/Runde6Tests.swift` | Am Gerät mit echtem Router ungeprüft, Grenzen unten |
| H2 IKEv2 merkt totes Zuhause spät | umgesetzt | `deadPeerDetectionRate = .high`. Apple-Doku gelesen: high = jede Minute, danach 5 Versuche im Abstand von 1 s; Vorgabe medium = 10 Minuten. Test `testIKEv2FragtJedeMinuteNach` | Dauer am Gerät nicht gemessen |
| H3 „Geschützt“ nur mit Beleg | umgesetzt | `WireGuardKonfig.vollerTunnel`, `StartAnsicht.istBelegt`; sonst „Tunnel steht“; Tagebuch sagt „Heute im Tunnel“. Test `testGeschuetztNurMitBeleg` | Bei IKEv2/IPSec weiß die App nicht, was der Server anbietet; dort steht „geschützt“ nur mit Notbremse |
| H4 Hotel mit Anmeldeseite | umgesetzt | „Zuerst anmelden“ statt Router-Frage, Netz wird nach dem Fehlversuch neu gemessen; Bild 1h | Echtes Hotel-WLAN ungeprüft |
| H5 Adresse im Systemprotokoll | umgesetzt | Meldungen der Erweiterung `privacy: .private` | – |
| H6 Ungenannte Reste | umgesetzt | „Tagebuch leeren“ löscht alle Merkzettel, was bleibt steht in der Rückfrage und im Profil. Test über alle Schlüssel: `testTagebuchLeerenLoeschtAlleMerkzettel` | – |
| D1 „Bin ich gerade geschützt?“ | umgesetzt | `Logik/Schutzlage.swift`, Tabelle mit 25 Fällen als Test (`testTabelle`), Zeile bei Störung nie leer; Bilder 1d, 1f, 1g, 1h, 8d | – |
| D2 Tunnel bleibt stehen und schließt sich | umgesetzt | Fester Textplatz; Test `testRoehreLiegtInJedemZustandGleich` misst die Lage | Die Bewegung selbst habe ich nicht gesehen |
| D3 Kaufseite klein | umgesetzt | Unter 700 pt kompakt; k7, k11c | – |
| D4 Einrichten, letzter Schritt | umgesetzt | Name vorausgefüllt mit Kreuz, Textzeile statt nachgebautem Dialog; 4e, k4e | – |
| D5 Tagebuch | umgesetzt | Rot steht als „ohne Tunnel“ neben dem Datum, ein Zeitformat; 5, 8c, 10d | Abweichung: Dauer ohne Tunnel statt „1 Abbruch“, weil der Strich eine Dauer zeigt |
| D6 Kleines iPhone | umgesetzt | Namen brechen nur am Leerzeichen, „Ändern ›“ unter dem Haus; k3, k11, k1d | – |

**So gilt H1 jetzt:** 60 s abgerissen bei vorhandenem Netz, dann beendet die Erweiterung den Tunnel und das Internet ist frei. Ohne Netz und nach Schlaf zählt die Minute neu. Mit Auto-Schutz versucht iOS es sofort wieder; die Erweiterung lehnt in der Pause ab. Die Pausen wachsen je Netz: 0, 15, 30, 60, 120, höchstens 300 s.

**Grenzen**
- Den Neustart durch iOS kann die Erweiterung nicht abstellen, nur ablehnen. Ein Versuch dauert bis 15 s, im Dauerzustand rund 5 % der Zeit. Ob der Verkehr in diesen Sekunden stockt, ist am Gerät ungeprüft.
- Wer in der Pause über den Schalter in den iOS-Einstellungen startet, kann bis zu 5 Minuten abgelehnt werden. In der App getippt geht es sofort.
- Mit Notbremse bleibt das Internet mit Absicht angehalten; die App sagt das.
- Bei IKEv2/IPSec steuert iOS Abriss und Neustart selbst.
- Alte Tagebucheinträge behalten ihren Inhalt.

**Geänderter Test:** `testRoehreMachtPlatzAufDemKleinenIPhone` verlangte je nach Zustand verschiedene Größen. Das widerspricht der Entscheidung zu D2; er verlangt jetzt je Gerät und Schrift eine Größe in allen Zuständen. Keiner gelöscht.

**Nicht geprüft:** echtes iPhone, Router, Hotel-WLAN; VoiceOver und „Bewegung reduzieren“ nur im Quelltext; fr, es, it, pt, nl nicht im Bild; Übersetzungen nicht von Muttersprachlern gelesen.
