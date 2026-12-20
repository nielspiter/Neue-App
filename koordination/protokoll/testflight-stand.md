- 2026-12-20 · hausaufgaben (Margino): Upload alter Stand 50629194011 ok; neue Fassung mit Tipp-Stufe 50630678306 ok (Zweig claude/hausaufgaben-leitbild). Für echte Tipps muss der Proxy (correction.ts, Feld hint_child) veröffentlicht werden.

## 2026-12-20 23:59 Wien · Befund Steuerung (Konto 1)
- 43 Apps: neuester Build VALID, gültig bis 20.03.2027, interne Gruppe „Niels“ (Tester n.clasen@web.de, Stand INSTALLED). Server-seitig installierbar.
- Alle älteren Builds aller Apps sind am 19.12.2026 13:16 UTC gleichzeitig abgelaufen (eine Sammel-Aktion; kein Skript im Repo tut das) – Ursache offen.
- „Die angeforderte App ist nicht verfügbar“ entsteht beim Öffnen der **öffentlichen** TestFlight-Links: die externe Gruppe „Öffentlicher Test“ hat keinen freigegebenen Build (extern READY_FOR_BETA_SUBMISSION). Für Niels gilt: in der TestFlight-App selbst installieren (interne Gruppe), nicht über öffentliche Links. Externe Freigabe (Beta-Prüfung bei Apple) = Test durch Fremde → nur mit Niels' Ja.
- App-Store-Connect-API: „The resource 'apps' does not allow 'CREATE'“ – neue App-Einträge gehen nur über die Webseite. App-IDs für alle 14 offenen Apps wurden per API angelegt (Lauf asc-apps-anlegen.yml). Für die Einträge selbst: Niels' Mac per Remote Control (Ordner „Bauplatz“ muss freigegeben sein; derzeit nur „Claude Xcode“ freigegeben, das ist nicht nutzbar).
