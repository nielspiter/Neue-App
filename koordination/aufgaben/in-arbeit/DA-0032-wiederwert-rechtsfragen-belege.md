# DA-0032 Wiederwert: Belege für fünf Datenschutz-Fragen vor dem Einreichen (nur Doku)

| Feld | Inhalt |
| --- | --- |
| Ziel | Für jede der fünf offenen Fragen aus der Datenschutz-Endprüfung (PR 181) steht fest, was schon belegt ist und was Niels selbst tun oder entscheiden muss. Grundlage für eine Fragebogen-Karte „vor dem Einreichen von Wiederwert“. |
| Abnahmekriterien | Datei `docs/branche/zugang2/wiederwert-datenschutz-belege.md` (Doku-PR nach cznay1, nur diese Datei, `[skip ci]`). Je Frage: (a) heutiger Stand im Code/Proxy mit Datei und Zeile, (b) öffentliche Quelle mit Link und Abrufdatum (wörtliches Kurzzitat unter 15 Wörtern), (c) was Niels tun/entscheiden muss, in einfachen Worten, (d) Vorschlag für den Datenschutz-Satz DE+EN. Fragen: 1. Werden Fotos/Texte vom KI-Dienst zum Training genutzt? (Proxy `PROVIDER = "openai"`, Modell laut `proxy/wrangler.toml`; API-Bedingungen des Anbieters) 2. Wie lange hält der KI-Dienst Daten vor (bis 30 Tage)? Gibt es eine Null-Vorhaltung und was kostet/verlangt sie? 3. Cloudflare als Auftragsverarbeiter: welcher Standardvertrag (DPA), wo nimmt Niels ihn an, welche Klicks? 4. eBay im In-App-Safari: welche Daten (IP, Browserdaten) gehen an eBay, muss das in den Datenschutztext und in Apples Angaben? 5. Zwischenablage und iCloud-Fotos: was liest die App, was nicht (Code-Beleg), was gehört in den Text? Keine Rechtsberatung formulieren, nur Fakten und Quellen; nichts erfinden, Unklares als offen markieren. |
| Eingaben | PR 181 (Beschreibung, Folgevorschläge); e4wcma 6c4895c9; `proxy/` auf cznay1/hebc7k; `docs/MESSLATTE.md` A17. |
| Klasse und Modell | S (Sonnet) für Belege, Endprüfung Klasse X (Datenschutz) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), genommen 2026-12-06 15:30 UTC, Helfer läuft; X-Endprüfung folgt |
| Ergebnis |  |

Angelegt von Zugang 1 am 6.12.2026 13:55 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-da-0032`, PR nach `claude/project-thread-cznay1`.
