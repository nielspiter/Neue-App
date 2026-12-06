# Zweites Abo gegen Zusatznutzung, und GitHub Student statt Mac mini (4.12.2026)

## 1. Wie viel Arbeit bringen 200 € oder 100 €?

**Zusatznutzung** (Anthropic nennt sie „usage credits“):
- Abgerechnet wird zu normalen API-Preisen, ohne Rabatt.
- Man zahlt im Voraus und kann ein Monatslimit setzen.
- Sie gilt auch für Claude Code.
- Ab dem 7.12.2026 gekaufte Guthaben verfallen nach 12 Monaten und werden nicht erstattet.
- Quelle: https://support.claude.com/en/articles/12429409-extra-usage-for-paid-claude-plans

**Abo:** Bei voller Auslastung bekommt man für denselben Betrag erfahrungsgemäß ein Vielfaches an Arbeit im Vergleich zu API-Preisen. Das ist eine Schätzung und nicht von Anthropic beziffert. Es gibt ein Limit je 5 Stunden und eines je Woche, dazu ein eigenes Wochenlimit für Fable.
- Quelle: https://support.claude.com/en/articles/11049741-about-claude-s-max-plan-usage

**Was der Support am 2.12. gesagt hat:**
- Zwei Abos auf einem Konto gehen nicht.
- Ein zweites Konto mit eigener E-Mail ist erlaubt. Es ist aber komplett getrennt, und Projekte lassen sich nicht teilen.

| Weg | Arbeit je Euro (Schätzung) | Haken |
|---|---|---|
| 200 € zweites Abo, zweites Konto | am meisten, ein Vielfaches der Zusatznutzung | eigenes Konto, eigenes Projekt, Abstimmung über GitHub und Dateien |
| 200 € Zusatznutzung | grob ein Fünftel bis ein Zehntel davon | teuer bei Opus und Fable; besser mit Sonnet |
| 100 € Zusatznutzung als Test | wie oben, halbe Menge | gut, um Engpass-Tage zu überbrücken |

**Was fehlt:** Einen dokumentierten Wochenverbrauch je Modell haben wir bisher nicht. Die genaue Zahl steht nur in Niels' Konto unter Einstellungen → Nutzung. Um die Schätzung zu ersetzen, misst der 100-€-Test, wie viele Arbeitsstunden 100 € bringen.

**Empfehlung:**
- Die 100 € Zusatznutzung als Test sind ok. Dabei Monatslimit 100 € setzen und keine automatische Nachladung.
- Den Test nur an Tagen nutzen, an denen das Abo-Limit erreicht ist, und dort Sonnet statt Opus einsetzen.
- Reicht das regelmäßig nicht, ist ein zweites Abo ab Januar (wie im Plan) je Euro deutlich ergiebiger.

## 2. GitHub Student (Uni Bonn) statt Mac mini?

**Was Studenten bekommen:**
- Copilot und Codespaces kostenlos, Codespaces bis 180 Kernstunden im Monat.
- GitHub Pro über das Student Developer Pack.
- Neue Anmeldungen für Copilot Student sind laut GitHub-Blog vom 1.6.2026 pausiert.
- Quellen: https://docs.github.com/en/education/about-github-education/github-education-for-students/about-github-education-for-students und https://github.blog/changelog/2026-06-01-updates-to-github-copilot-billing-and-plans/

**Bau-Minuten:**
- GitHub Pro enthält für private Repos 3.000 Bau-Minuten im Monat.
- Mac-Minuten zählen zehnfach. Das ergibt etwa 300 echte Mac-Minuten im Monat (Stand nach meinem Wissen, nicht auf der Seite bestätigt).
- Ein voller Bau mit Tests dauert bei uns 40 bis 55 Minuten. Das reicht also nur für etwa 6 Bauläufe im Monat.
- Solange das Repo öffentlich ist, sind die Minuten ohnehin kostenlos.

**Urteil:**
- GitHub Student ersetzt den Mac mini nicht.
- Es lohnt sich trotzdem, weil es kostenlos ist. Copilot und Codespaces kommen dazu, und es gibt etwas Puffer für private Repos.
- Nach dem Wechsel auf ein privates Repo bauen der Mac mini oder Niels' MacBook (selbst gehosteter Bau) ohne Minutengrenze.
