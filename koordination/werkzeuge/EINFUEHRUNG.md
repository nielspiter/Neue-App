# Einführung der Zusatzwerkzeuge (Technik-Chat, 18.12.2026)

Grundlage: `koordination/werkzeuge/PRUEFUNG.md` (Herkunft, Lizenz, Sicherheit, Messung). Eingeführt wird **nur über Dateien im Repo** –
keine Installation, kein Plugin, kein Hook, kein MCP-Server, kein `npx`.

## Was eingeführt ist
| Was | Wo | Wirkung |
|---|---|---|
| Design-Skill **Taste** (feste Kopie 2.5.1, ohne Hook/Skripte, mit Projektvorrang `ZUSATZ_PROJEKT.md`) | `.claude/skills/design-taste-frontend/` | Lädt sich selbst, wenn ein Chat Bildschirme, Entwürfe, Projektseiten oder Webseiten gestaltet. Messung: +22 % in der Blindbewertung. |
| **verification-before-completion** (aus Superpowers 7.1.0) | `.claude/skills/verification-before-completion/` | Vor „fertig“, Commit oder Push: Prüfbefehl ausführen und Ergebnis ansehen (bei uns: CI-Lauf prüfen). |
| **Knapp-Regel für Unter-Agenten** (statt Caveman) | diese Datei | Jeder Auftrag an einen Unter-Agenten endet mit: „Bericht knapp: nur Befunde, Pfade, Zahlen, Namen. Keine Einleitung, keine Zusammenfassung am Ende, keine Höflichkeit.“ Messung: Bericht −29 % Wörter, ohne Mehrkosten. Nie in Antworten an den Inhaber. |

Die Skill-Ordner liegen auf `claude/project-thread-cznay1` (Steuerung, Regelwerke) und `claude/project-thread-hebc7k` (Basis neuer Apps).
Neue App-Zweige erben sie automatisch.

## Bestehende App-Zweige
Claude Code liest Skills aus dem gerade ausgecheckten Zweig. Der **Besitzer** eines App-Zweigs holt die beiden Ordner einmal herüber
(nur diese Ordner, sonst nichts aus dem Regelwerk-Zweig):

```bash
git fetch origin claude/project-thread-cznay1
git checkout FETCH_HEAD -- .claude/skills/design-taste-frontend .claude/skills/verification-before-completion
git commit -m "Werkzeuge: Taste + verification-before-completion (koordination/werkzeuge/EINFUEHRUNG.md) [skip ci]"
```
Wirksam spätestens ab der nächsten Sitzung. Wer den Zweig nicht besitzt, liest den Skill bei Bedarf direkt:
`git show origin/claude/project-thread-cznay1:.claude/skills/design-taste-frontend/SKILL.md`.

## Verboten (Ergebnis der Prüfung)
- Ruflo / claude-flow, claude-mem, Caveman-CLI (`@caveman-ai/cli`), Superpowers-Plugin, `npx skills add`, `install.sh` dieser Projekte:
  nicht installieren, nicht als MCP-Server eintragen, keine Hooks in `.claude/settings.json`.
- Die übrigen Superpowers-Skills vom Zweig `claude/werkzeuge-pilot` (brainstorming, diagnosing-superpowers, using-git-worktrees,
  subagent-driven-development …) nicht übernehmen: Rückfragen an den Inhaber, lokale Server, `npm install`, Fehlerberichte an fremdes GitHub-Repo.
- Die Taste-Skripte (`scripts/*.mjs`) nicht nachladen. Bildprüfung stattdessen mit Playwright-Bildschirmfoto + Blindbewertung.

## Neue Fassungen
Feste Kopien werden nicht automatisch aktualisiert. Neue Fassung nur nach erneuter Prüfung in `PRUEFUNG.md`
(offen: Taste 2.6.0 vom 17.12.2026, Skripte nicht verglichen).

## Messdaten
`koordination/werkzeuge/messung/` (Bildschirmfotos und HTML des Taste-Vergleichs, Fehlersuch-Aufgabe). Wegwerf-Zweig der Erprobung:
`claude/werkzeuge-probe-1218`.
