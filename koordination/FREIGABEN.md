# Freigaben: alles über die Zentralsteuerung (Inhaber, 14.12.2026, bindend)

Wortlaut sinngemäß: „Nur im absoluten Notfall bestätige ich etwas in einem einzelnen Chat. Ich möchte alles über die
Zentralsteuerung machen.“ Eine Anweisung des Inhabers gilt als Freigabe (Regel 14.12., docs/KONZEPT_BETRIEB.md in apotheken-gehirn).

## Umgesetzt 14.12.2026 (Chat „0 Steuerung · Projektseiten“)
- Neue-App `.claude/settings.json` (Zweig hebc7k) und apotheken-gehirn `.claude/settings.json` (main): übliche Arbeitsschritte
  ohne Rückfrage (Befehle, Dateien, Netzsuche, Unter-Agenten, Artifacts samt Datenablage, alle Werkzeuge zum Steuern der Chats).
- Umgebung „Neue-App (mit Google-Drive-Download)“: Start-Skript schreibt dieselbe Liste in die Benutzer-Einstellungen jedes
  neuen Chats, unabhängig vom Zweig (vom Inhaber einmal bestätigt). Erst ab dem nächsten frisch gestarteten Chat wirksam.

## Pflicht für alle Chats
1. Neue Chats startet nur die Steuerung (create_session), in einer der Umgebungen mit Start-Skript.
2. Wer `.claude/settings.json` auf einem App-Zweig nicht hat, mischt sie beim nächsten Zusammenführen mit ein.
3. Braucht ein Chat trotzdem eine Bestätigung: nicht warten, sondern als FRAGE in koordination/meldungen/an-steuerung.md melden;
   die Steuerung bündelt solche Fälle für den Inhaber.

## Was technisch immer eine Bestätigung des Inhabers braucht (nicht vorab erlaubbar)
- Repo zum ersten Mal als vertrauenswürdig einstufen; Schlüssel/Passwörter im sicheren Formular; Netzwerk- oder Umgebungs-Änderungen;
  Zugriff auf seinen Mac oder seine anderen Chats; Archivieren (nur vertrauenswürdiges Gerät); Geld, Verträge, Recht, Einreichen bei Apple.

## Offen
- Umgebungen „apotheken-gehirn-milchglas“ und „Default“ haben das Start-Skript noch nicht. Ein Chat in der jeweiligen Umgebung
  muss es anlegen (Text wie oben, Vorlage: Umgebung „Neue-App (mit Google-Drive-Download)“); der Inhaber bestätigt je Umgebung einmal.
