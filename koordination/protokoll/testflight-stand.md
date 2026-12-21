- 2026-12-20 · hausaufgaben (Margino): Upload alter Stand 50629194011 ok; neue Fassung mit Tipp-Stufe 50630678306 ok (Zweig claude/hausaufgaben-leitbild). Für echte Tipps muss der Proxy (correction.ts, Feld hint_child) veröffentlicht werden.

## 2026-12-20 23:59 Wien · Befund Steuerung (Konto 1)
- 43 Apps: neuester Build VALID, gültig bis 20.03.2027, interne Gruppe „Niels“ (Tester n.clasen@web.de, Stand INSTALLED). Server-seitig installierbar.
- Alle älteren Builds aller Apps sind am 19.12.2026 13:16 UTC gleichzeitig abgelaufen (eine Sammel-Aktion; kein Skript im Repo tut das) – Ursache offen.
- ~~BERICHTIGT 22.12.: Das Folgende war eine unbelegte Vermutung und ist falsch.~~ „Die angeforderte App ist nicht verfügbar“ entsteht beim Öffnen der **öffentlichen** TestFlight-Links: die externe Gruppe „Öffentlicher Test“ hat keinen freigegebenen Build (extern READY_FOR_BETA_SUBMISSION). Für Niels gilt: in der TestFlight-App selbst installieren (interne Gruppe), nicht über öffentliche Links. Externe Freigabe (Beta-Prüfung bei Apple) = Test durch Fremde → nur mit Niels' Ja.
- App-Store-Connect-API: „The resource 'apps' does not allow 'CREATE'“ – neue App-Einträge gehen nur über die Webseite. App-IDs für alle 14 offenen Apps wurden per API angelegt (Lauf asc-apps-anlegen.yml). Für die Einträge selbst: Niels' Mac per Remote Control (Ordner „Bauplatz“ muss freigegeben sein; derzeit nur „Claude Xcode“ freigegeben, das ist nicht nutzbar).

## 2026-12-22 00:20 Wien · URSACHE EINGEGRENZT (Steuerung)
- Messung Lauf 50920805199: **196 Fassungen aller Apps liefen am 19.12. zwischen 13:16:12 und 13:16:21 UTC ab**, auch eine vom Vortag. Seitdem 45 neue, bei Apple „gültig“, aber nicht installierbar.
- Genau dieses Muster (alle Apps eines Kontos in Sekunden abgelaufen, neue Fassungen gültig, gleiche Fehlermeldung) melden seit Ende Oktober 2026 viele Entwickler: developer.apple.com/forums/thread/857429, /813703, /826046. Dort wirkungslos: neue Fassungen, neue Einladungen, neue Gruppen, neue App-Einträge, anderes Gerät, TestFlight neu installieren.
- Dort bestätigt geholfen (2 Fälle): Supportfall bei Apple unter „Distribution › TestFlight“, Lösung nach 6 bzw. 13 Tagen auf Apples Seite. Kein Beweis, dass es bei uns dieselbe Ursache ist, aber alle Merkmale passen.
- Der Fall geht nur mit Anmeldung des Kontoinhabers. Text liegt in koordination/APPLE_SUPPORTFALL.md.
- Weg an TestFlight vorbei (direkte Installation) geht derzeit nicht: im Apple-Konto ist kein Gerät registriert.
- Regel: Kontrolle mit `asc-tf-diagnose.yml`. „VALID“ ist kein Beweis für „installierbar“; behoben ist es erst, wenn eine App auf dem iPhone installiert ist.
