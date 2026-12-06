# Probe-Übergabe 2: Nachprüfung

Stand: 4.12.2026, etwa 13:45 UTC. Gelesen habe ich nur das Repo, Zweig `claude/project-thread-cznay1`, Commit `8f2d2656`.
Für Code-Fragen habe ich außerdem den Sammelzweig `claude/project-thread-hebc7k` gelesen, wie `docs/UEBERGABE.md`
Abschnitt 0 es vorgibt. Gedächtnis und Projekt-Ablage habe ich nicht gelesen. Im Repo habe ich nichts geändert.
Geprüft wurden nur die 5 Fragen, die in Probe 1 teilweise beantwortet waren, und die Lücken L1 bis L11. Was als
bekannt offen gemeldet war, habe ich nicht neu bewertet: Hauptzweig, App-Liste mit Status, alte Namen in VARIANTEN,
Modellwahl nach dem 12.12.

## Ergebnis in einer Zeile

**Fragen: 3 von 5 sind jetzt geschlossen (11, 12, 15 im geprüften Umfang), 2 sind noch teilweise beantwortet (4, 6).
Zusammen mit Probe 1 sind 13 von 15 Fragen voll beantwortbar.** Lücken: 6 geschlossen, 4 teilweise, 1 offen (nur
bekannt offene Teile). Durch die Ergänzungen sind 5 neue Widersprüche entstanden, der wichtigste betrifft das
KI-Modell (siehe W1).

## Fragen

| Nr. | Stand | Fundstelle | Was noch fehlt |
|---|---|---|---|
| 4 KI-Kosten, Neutest | **teilweise** | Handbuch Teil E „Vorrang bei Widersprüchen“, Zeile KI-Kosten (Ziel 5 %, bis 7 % geduldet, darüber neu testen oder begrenzen); Teil E „Schluss mit Modellvergleichen“ | Die Kosten sind jetzt eindeutig. Nicht eindeutig ist, welches Modell läuft: siehe W1 |
| 6 Selbst entscheiden | **teilweise (klein)** | Teil E Autonomie-Regel; UEBERGABE Abschnitt „Eigene Entscheidungen, zweites Modell, Rezepte, Warten“ (als Art „Entscheidung mit Frist“ in `an-ersten-zugang.md`, 7 Tage Einspruch) | Die Autonomie-Regel verlangt, dass Astra eine zweite Meinung abgibt. Der zweite Zugang darf Astra aber nicht selbst fragen. Unklar ist, ob er ohne Astra entscheidet oder auf die gebündelte Anfrage wartet. Siehe W2 |
| 11 Bildschirmaufnahmen | **geschlossen** für den zweiten Zugang | UEBERGABE „Bildschirmaufnahmen und Konkurrenz-Erfassung“ (er zerlegt keine Videos, er bekommt die Auswertung unter `docs/branche/`); Teil E „Befunde und Regeln vom 4.12.“ (Original, Drive, iMovie verboten) | Kleinigkeit: Kontrollfrage 11 verweist noch auf „Teil D“, die Regel steht jetzt in Teil E. Der Name des Drive-Ordners fehlt weiter; für den ersten Zugang ist das egal |
| 12 Anleitungen | **geschlossen** | Teil E „Befunde und Regeln vom 4.12.“, Punkt „Anleitungen für den Inhaber, vollständige Form“; UEBERGABE: der zweite Zugang liefert nur einen Entwurf als Datei | – |
| 15 Apps, zurückgestellt | **geschlossen**, soweit hier geprüft | Teil E Vorrang, Zeile „Aktive Apps“ (der jüngste Abschnitt im Portfolio gilt, `aktive_apps.txt` steuert nur die CI) | Die App-Liste mit Status ist bekannt offen |

## Lücken L1 bis L11

| Lücke | Stand | Fundstelle | Rest |
|---|---|---|---|
| L1 Einstieg unsichtbar | **teilweise** | UEBERGABE Abschnitt 0 | Die Tabelle stimmt, liegt aber selbst nur auf `cznay1`. Ein frischer Zugang auf dem Standard-Zweig findet sie nicht. Der Hauptzweig ist bekannt offen. Bis dahin muss der Zweig `cznay1` in den Projekt-Anweisungen des zweiten Kontos stehen. Das fehlt in UEBERGABE Abschnitt 6 |
| L2 Basis-Zweig | **teilweise** | UEBERGABE Abschnitt 0 (neue App vom Sammelzweig, „t4magn überholt“) | `CLAUDE.md` Z. 21 und `docs/NEUE_APP_HINZUFUEGEN.md` Z. 10–11 nennen weiter `t4magn`. `CLAUDE.md` wird als Erstes gelesen und widerspricht damit Abschnitt 0. Dieser Fall fehlt in der Vorrang-Tabelle. Siehe W3 |
| L3 keine App zugeteilt | offen (bekannt) | UEBERGABE Abschnitt 8 | – |
| L4 Verweise auf die Projekt-Ablage | **teilweise** | UEBERGABE, Begriffe (`/mnt/project-files` nicht lesbar), Abschnitt 8 (Übertragung nach `docs/branche/`) | Handbuch Schritt 2 nennt als Ergebnis-Ort weiter `/mnt/project-files/konkurrenz-erfassen/…` (Z. ~103). Siehe W4 |
| L5 Begriffe | **geschlossen** | UEBERGABE Abschnitt „Begriffe“ | Terra siehe W1 |
| L6 Rechner und Kosten teilen | **geschlossen** | UEBERGABE: höchstens 2 Bau-Läufe gleichzeitig je Zugang, Vorrang für die App, die näher an der Freigabe ist; Astra nur über den ersten Zugang | Gemessen ist noch nichts (Abschnitt 8) |
| L7 Warten auf den Inhaber | **geschlossen** | UEBERGABE „Fragen an den Inhaber“: ein bis drei Tage, bis dahin mit der eigenen umkehrbaren Empfehlung weiter; bei Geld, Recht und Einreichen wartet nur dieser eine Schritt | – |
| L8 Proxy-Rezepte | **geschlossen** | UEBERGABE „KI-Rezepte“ | Kleiner Widerspruch zur Tabelle in Abschnitt 2 („`proxy/`: ändert nichts“), siehe W5 |
| L9 alte, unmarkierte Stände | **teilweise** | Teil E Vorrang (7 Fälle) | Bekannt offen: Markierung in SCHLEIFE und PORTFOLIO. Nicht in der Tabelle: Basis-Zweig (W3), Schritt 3 „offen, Durchlauf 6“, Schritt 10 „Filmwoche“ |
| L10 Lesereihenfolge doppelt | **geschlossen** | Handbuch A3, erster Satz | – |
| L11 Regeln hinter „Stand“ | **geschlossen** | Teil E „Befunde und Regeln vom 4.12.“ | – |

## Neue oder verbliebene Widersprüche

**W1 Terra gegen den tatsächlichen Stand des Vermittlers (wichtig).** Laut UEBERGABE „Begriffe“ ist Terra
„das Modell für die Fotoauswertung im Kalorienzähler (`gpt-6.1-terra`)“, und Handbuch Teil D sagt: „Terra bleibt“.
Im Repo nutzt der Vermittler aber auf beiden Zweigen `OPENAI_MODEL = "gpt-5.4-mini"`, `MODELS = ""` und
`OPENAI_MODEL_STRONG = ""` (`proxy/wrangler.toml` Z. 10–15 auf `hebc7k`). Auch `proxy.yml` überschreibt das nicht. Terra kommt nur in
`modellvergleich.yml`, `scripts/qa_modellvergleich.py` und in Kommentaren von `proxy/src/recipes/gainplate.ts` vor.
`docs/NEUE_APP_HINZUFUEGEN.md` Z. 238 ff. (29.11.) sagt außerdem: „`MODELS` bleibt leer, kein Umschalten“. Ein neuer
Zugang kann daraus nicht ablesen, welches Modell wirklich läuft. Das wäre nur dann kein Widerspruch, wenn das Modell
außerhalb des Repos eingestellt wird, etwa in der Cloudflare-Oberfläche. Dann muss das im Repo stehen.

**W2 Autonomie verlangt Astra, der zweite Zugang darf Astra nicht fragen.** Teil E: „mit der eigenen Empfehlung
und Astra als Gegenstimme … Wählen sie verschieden, gilt die günstigere“. UEBERGABE: „Zweites Modell: ruft es
nicht selbst auf“. Für eigene, leicht umkehrbare Entscheidungen fehlt die Regel, ob ohne Astra entschieden wird.
Vorschlag: Der zweite Zugang entscheidet allein, und der erste Zugang holt Astras Meinung im gebündelten Aufruf nach,
solange die Einspruchsfrist läuft.

**W3 Basis-Zweig.** `CLAUDE.md` Z. 21 sagt: „Basis-Zweig für neue Apps: `t4magn`“. UEBERGABE Abschnitt 0 sagt:
„überholt, vom Sammelzweig“. `CLAUDE.md` ist die erste Datei der Lesereihenfolge und widerspricht damit der zweiten.
Diesen Fall nennt die Vorrang-Tabelle in Teil E nicht.

**W4 Konkurrenz-Erfassung.** Handbuch Schritt 2 nennt als Ergebnis
`/mnt/project-files/konkurrenz-erfassen/apps/<nr>-<app>.md`. UEBERGABE sagt dagegen: „was er braucht, muss ins
Repo“, und die Auswertung liegt unter `docs/branche/`.

**W5 `proxy/` in der Arbeitsteilung.** In der Tabelle in UEBERGABE Abschnitt 2 heißt es: „Kern …, `proxy/`, CI:
ändert nichts“. Der neue Absatz erlaubt `proxy/src/recipes/<id>.ts`. Die Ausnahme sollte in der Tabelle stehen.

**W6 Regeln holen (Ablauf unklar).** UEBERGABE Abschnitt 0: „vor jeder Runde `docs/` von `cznay1` einmischen“. Mit
git lässt sich nur ein ganzer Zweig einmischen, nicht ein Ordner. Ein Einmischen von `cznay1` bringt auch dessen
veraltete Code-Stände mit. Beispiel: Auf `cznay1` steht in `Apps/GainPlate/Sources/Recipe.swift` `trialDays: 7`, auf
`hebc7k` steht `trialDays: 14`, wie es die Vorrang-Tabelle verlangt. Einen Ordner von einem anderen Zweig zu
übernehmen (`checkout -- docs`) widerspricht der Regel „nie zurücksetzen“ in `docs/SAMMELZWEIG_NEU.md`. Diese gilt
dort zwar für den Kern, man kann sie aber leicht auch hierauf beziehen. Gebraucht wird ein genauer Befehl,
zum Beispiel: „Regeln nur lesen mit `git show origin/claude/project-thread-cznay1:docs/<Datei>`, nicht einmischen“.

**W7 Kosten-Deckel.** In der Vorrang-Tabelle steht: „50 € nur für das Gegenlesen (OpenAI-Konto)“. Die Mess-Läufe mit
Terra laufen aber über dasselbe OpenAI-Konto (Secret `OPENAI_API_KEY`). Es bleibt offen, ob Mess-Läufe auf den
Deckel angerechnet werden. Klein, aber wichtig für die Aufteilung zwischen zwei Zugängen.

**W8 Design-Zeile in sich unklar.** Die Vorrang-Tabelle sagt: „Systemschrift als Regel“ und zugleich, VARIANTEN „geht
bei … Schrift vor“, wo `serif` und `rounded` zugeteilt sind. Vermutlich sind damit Varianten der Systemschrift
gemeint (New York, SF Rounded). Das sollte ausdrücklich dastehen.

## Was jetzt gut ist

Die Vorrang-Tabelle löst sieben Widersprüche aus Probe 1 an einer Stelle auf. Abschnitt 0 und die Begriffe nehmen
dem neuen Zugang das Raten ab. Wie der zweite Zugang in der Praxis arbeitet (Entscheidungen, Rezepte, Warten,
Rechner), ist jetzt in einem Absatz geregelt.
