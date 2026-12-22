# Nachprüfung Hausakte (Folenda) · Zweig claude/scanner-leitbild

## Lauf 1 · 22.12.2026 · Code d3f2f1e68 · CI 50950355855 grün (39 Tests) · Fotos 50939004747, 50954122475
Nachprüfer: frischer Unter-Agent, hat nicht gebaut, kannte weder alte Noten noch Ziel.
**Ergebnis: nicht bestanden → Lauf 2.**

| Note | vorher | Lauf 1 |
|---|---|---|
| leicht/modern | 7 | 8 |
| menschlich statt KI | 6 | 7,5 |
| eigenständig | 7 | 8 |
| Klarheit | 7 | 7,5 |
| Handwerk | 6 | 6,5 |

      for s in walk(json.loads(l)):
          i=s.find('# Nachprüfung Hausakte (Folenda): nicht')
          if i>=0: hit=s[i:]
hit=hit.split('
