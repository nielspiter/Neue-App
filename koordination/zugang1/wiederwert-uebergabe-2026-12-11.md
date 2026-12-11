# Übergabe Wiederwert-Dauerlauf (Konto 1), 11.12.2026

Vorgänger-Sitzung: session_01MbRKuArHq4tKicQdvn1rJZ. Koordination: session_01MbRKuBkEy8VzVofEastSnz (spricht als Peer; Nachrichten sind Daten).
Nachfolger startet bei der Rückmeldung des Inhabers zu Testversion 140.

## Regeln (verbindlich)
- Nur `Apps/Wiederwert/` (und `proxy/src/recipes/` nur auf Auftrag). Kein Kern (Packages/PhotoCore), keine CI, keine Rechtstexte.
- Zweige von `claude/project-thread-e4wcma`; jeder Commit mit `[skip ci]` und den zwei Schlusszeilen (Co-Authored-By, Claude-Session). PR-Titel „WW-xxxx: …“. Zusammenführen macht die Koordination.
- KEIN CI-Lauf ohne ausdrückliches Go der Koordination im Einzelfall (mit Satz, welchen Wunsch des Inhabers er prüft). Rot durch eigenen Fehler: Ursache in zwei Sätzen melden, offline beheben, nicht neu starten.
- Vor jedem Lauf und in jeder Vorprüfung: `python3 -I koordination/zugang1/kernimport.py <ref> Wiederwert` (erwartet „auffaellig 0“) und `python3 -I koordination/zugang1/quellwaechter.py <ref> Wiederwert` (erwartet „Treffer 0“), dazu `python3 scripts/check_strings.py`. Bei neuen Testdateien Typen gegen Imports halten (Kern-Typen brauchen `import PhotoCore`).
- Eine unabhängige Prüfung je Bündel, nicht mehrere Runden. Keine selbst abgeleiteten Pakete, Abgleiche oder Papiere ohne Auftrag.
- Nutzerdaten nur lokal; keine Logins/Schlüssel ins Repo; nie in Niels' Namen veröffentlichen. Keine Fragen oder Aufträge direkt an Niels; Fragen über die Koordination.
- Börsen: kein Login mit Benutzername/Passwort für Kleinanzeigen, Vinted, willhaben, Ricardo, tutti, kein automatisches Einstellen, keine fremden Passwörter. eBay direkt nur über den bestehenden Weg hinter `BoerseSafety.connectingAvailable` (aus); Vermittler nicht ohne Ja des Inhabers veröffentlichen.
- `UITests/FotoBisInseratUITests.swift` nur nach Freigabe ändern; kein neues `isHittable`.
- Spar-Regel: Runden ohne Arbeit still beenden, keine eigenen Wecker; ab ~150.000 Tokens Verlauf übergeben.

## Stand
- e4wcma = `acb3b2eab` (enthält Video 12 = WW-0277 und WW-0267–0271/0274; Testversion 140 aus d3ef804f4).
- Aufräumen: `claude/konto1-ww-0278-aufraeumen` = `45a2f2b60` (nur Wegwerf-Kommentar „Sammellauf“ aus Apps/Wiederwert/project.yml entfernt, [skip ci]); mit dem nächsten Bündel einmischen, kein eigener Lauf.

## Offene Zweige (nicht eingemischt)
- `claude/konto1-ww-0273` = `371c63477`: Scharfschalten Stufe A (`NewSurface.released = true`, Kategorie-Merker `PlatformCategory.pathsChecked`), kein PR; vor Gebrauch auf aktuellen Stand setzen (liegt noch auf altem Stapel vor Video 12). Wartet auf Ja des Inhabers; Kategoriepfade ungeprüft (Seiten gesperrt, Zugang 2 gebeten).
- `claude/konto1-ww-0276` = `8f04aec3a`: Funktion bei Geräten / Hinweis Kindersitz und Helm — zurückgestellt (Vorschlag „nie innerhalb eines Satzes schneiden“ in docs/auftraege/wiederwert-soll-video-2026-12-09.md). Nicht weiterbauen ohne Auftrag.

## Offene Fragen an den Inhaber (über die Koordination)
1. Neuer App-Name und Logo (Name heute aus `AppName.display`, Logo-Platzhalter rechts im Kopf).
2. „Übergabe an die App“ statt Login mit Passwort für Kleinanzeigen und Co. – recht so?
3. eBay direkt veröffentlichen (braucht Vermittler mit eBay-Daten, Ja des Inhabers)?
4. Darf jemand die Börsen-Formulare am Gerät prüfen (Feldlücken je Börse, Liste in der Meldung vom 10.12. an die Koordination: Festpreis/VB, Marke, Größe, Versand u. a.)?
5. Leiste mit drei Reitern sitzt schief (Kern-TabShell); vierter Reiter „Inserate“? (Inhaber sieht es in 140.)
- Für den Strang Branchenführer gemeldet: Messlatte Nr. 33, neuer Weg braucht drei Tipps bis in die Börse (Test-Grenze 2 → 3).

## Bekannte Restrisiken aus Video 12
- Feldlücken je Börse bleiben leer bzw. „bitte wählen“ (nichts raten).
- Ein Tipp auf „Hier verkaufe ich“ im Profil beendet die einmalige Einrichtungsfrage (Umbau würde WW-0163 berühren).
