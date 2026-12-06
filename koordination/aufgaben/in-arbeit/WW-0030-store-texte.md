# WW-0030 Wiederwert: STORE.md an die neue Oberfläche anpassen

| Feld | Inhalt |
| --- | --- |
| Ziel | Beschreibung, Untertitel, Stichworte und Bildtexte in STORE.md (DE und EN) passen zur neuen Oberfläche. |
| Abnahmekriterien | Ehrlich nach Messlatte 37/38 und A17, nichts versprechen, was die App nicht tut; Apple-Zeichengrenzen eingehalten (Zählung im PR); Preise nicht ändern. Nur Doku, `[skip ci]`, Bauen entfällt. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface.isOn`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert.  |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 3405fb80; `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Sonnet-Helfer, Prüfung Opus); Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | PR 182 (ff5c4f0d), nach e4wcma, nicht gemergt. Nur Apps/Wiederwert/STORE.md ([skip ci], kein Bau nötig). Untertitel, Werbetext, Beschreibung, Stichworte DE+EN und 7 Bildtexte für die neue Oberfläche; gilt erst mit NewSurface.released = true (Tabelle „Nur mit neuer Oberfläche“). Jede Aussage gegen den Code geprüft; Datenschutz-Befunde aus WW-0028 eingebaut („Entwurf“, „in der App auf deinem iPhone“, Backup, Übertragung an OpenAI). Zeichengrenzen eingehalten (Zählung im PR; Beschreibung DE 3961/4000 – die alte lag mit 4125 darüber). Preise und Name unverändert. Rechtsfragen für Niels in STORE.md Punkt 13 und im PR. Offen: Prüfhinweise für Apple und Bezahlseite („fertigen Inserat“) nicht Teil des Pakets; Store-Bilder der neuen Oberfläche noch nicht aufgenommen. |

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab, kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.

Angelegt von Zugang 1 am 6.12.2026 13:22 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0030` von e4wcma 3405fb80, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.

**Nachtrag 6.12.2026 13:38 UTC (Zugang 2):** Niels hat die Rechtsfragen im Chat entschieden: a) Satz zu Training/Vorhalten und b) „von uns nichts gespeichert / keine Kopie“ im Store-Text ganz weglassen; c) Backup-Satz so lassen. Umgesetzt in PR 182 (Commit 41570227). Nicht Teil des Store-Texts und daher nicht geändert: Prüfhinweise für Apple („Vermittler, der nichts speichert“) und App-Texte mit Training/Vorhalten/„keine Kopie“ – Entscheidung beim Wiederwert-Strang, ob diese angeglichen werden.
