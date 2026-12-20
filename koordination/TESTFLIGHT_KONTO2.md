# TestFlight – Konto 2 (Auftrag Steuerung 20.12.)

Ziel: alle Apps mit App-Eintrag haben eine gültige Testversion in der internen Gruppe „Niels“.
Stand 20.12. 13:50 UTC: 37 Apps gültig (Lauf 50632114905). Unten die übrigen.

## Apps mit Eintrag, aber ohne Build

| App (Name im Store) | Ordner | Zweig | Bundle-ID | Lauf | Stand |
|---|---|---|---|---|---|
| Zapuno | Schaltpult | claude/fernbedienung-leitbild | com.nielspiter.schaltpult | 50633116889 | OK: Build 321 VALID, IN_BETA_TESTING, Gruppe Niels, Tester eingeladen |
| Gradino | Lichtprobe | claude/fotobearbeitung-leitbild | com.nielspiter.lichtprobe | 50633119316 → 50635297112 | 1. Upload von Apple abgelehnt (ITMS-90683, Kamera-Hinweistext fehlte) – Text in 8 Sprachen ergänzt, neuer Lauf |
| Rondaro | Autolupe | claude/fahrzeugcheck-leitbild | com.nielspiter.autolupe | 50633121557 | OK: Build 323 VALID, IN_BETA_TESTING, Gruppe Niels, Tester eingeladen |
| Leichtraum | Leichtraum | claude/project-thread-hebc7k | com.nielspiter.leichtraum | 50633874590 | OK: Build 324 VALID, IN_BETA_TESTING, Gruppe Niels, Tester eingeladen |
| Menüwahl | Menuewahl | claude/project-thread-hebc7k | com.nielspiter.menuewahl | 50633876544 | OK: Build 325 VALID, IN_BETA_TESTING, Gruppe Niels, Tester eingeladen |
| Verkaufsklar | Verkaufsklar | claude/project-thread-hebc7k | com.nielspiter.verkaufsklar | 50633878339 | OK: Build 326 VALID, IN_BETA_TESTING, Gruppe Niels, Tester eingeladen |

## Apps ohne App-Eintrag (Anlegen nur über Konto 1 am Mac)
Wortlaut/Fonotinta, BibelGlaube/Lucevia, Blattkunde/Sepalio, Zyklus/Calendula, Wohnidee/Etapio, Lichtung/FotoSaldo,
Zeilenweise/ManuLinea, Pulsbuch – werden hochgeladen, sobald der Eintrag da ist.

Diagnose (nur lesend): Zweig claude/z2-testflight-sechs, scripts/asc_ohne_build.py über Workflow „TestFlight-Stand anzeigen“.

Hinweis: abgelehnte Uploads zeigt `GET /v1/apps/{id}/buildUploads` mit Fehlertext (scripts/asc_ohne_build.py auf claude/z2-testflight-sechs).
