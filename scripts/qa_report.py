#!/usr/bin/env python3
"""Fasst die Ergebnisse der Qualitätsprüfung zusammen.

Eingabe: Ordner mit je einem Unterordner pro App (befunde.jsonl, *.png, status).
Ausgabe: docs/qualitaet/<App>.md, docs/qualitaet/README.md, verkleinerte Fotos in docs/qualitaet/<App>/,
         issue-<App>.md (Text für die Aufgabe je App) und eine Übersicht für die Lauf-Zusammenfassung.
Aufruf: qa_report.py <eingabe> <repo-wurzel> <ausgabe-für-aufgaben>
"""
import json
import sys
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path

ORDER = {"hoch": 0, "mittel": 1, "niedrig": 2}


def load(app_dir: Path):
    items, seen = [], set()
    f = app_dir / "befunde.jsonl"
    if f.exists():
        for line in f.read_text(encoding="utf-8", errors="replace").splitlines():
            line = line.strip()
            if not line:
                continue
            try:
                item = json.loads(line)
            except json.JSONDecodeError:
                continue
            key = (item.get("kind"), item.get("detail"))
            if key in seen:
                continue
            seen.add(key)
            items.append(item)
    items.sort(key=lambda i: (ORDER.get(i.get("severity"), 3), i.get("kind", ""), i.get("test", "")))
    return items


def shrink(src: Path, dst: Path):
    try:
        from PIL import Image
    except ImportError:
        return False
    try:
        with Image.open(src) as im:
            im = im.convert("RGB")
            im.thumbnail((500, 1100))
            im.save(dst, "JPEG", quality=60)
        return True
    except Exception:
        return False


def main():
    src, repo, issues = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
    out = repo / "docs" / "qualitaet"
    out.mkdir(parents=True, exist_ok=True)
    issues.mkdir(parents=True, exist_ok=True)
    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    overview = []
    for app_dir in sorted(p for p in src.iterdir() if p.is_dir()):
        app = app_dir.name
        items = load(app_dir)
        status = (app_dir / "status").read_text().strip() if (app_dir / "status").exists() else "?"
        counts = Counter(i.get("severity", "?") for i in items)
        kinds = Counter(i.get("kind", "?") for i in items)
        crashed = kinds.get("absturz", 0) > 0
        shots_dir = out / app
        shots_dir.mkdir(exist_ok=True)
        for old in shots_dir.glob("*.jpg"):
            old.unlink()
        pngs = sorted(app_dir.glob("*.png")) or sorted((app_dir / "attachments").glob("*.png"))
        shots = []
        for png in pngs[:60]:
            dst = shots_dir / (png.stem + ".jpg")
            if shrink(png, dst):
                shots.append(dst.name)

        lines = [f"# Qualitätsprüfung {app}", "", f"Stand: {now}. Automatischer Rundgang im Simulator.", ""]
        lines.append(f"- Abstürze: {kinds.get('absturz', 0)}")
        lines.append(f"- Befunde: {len(items)} (hoch {counts.get('hoch', 0)}, mittel {counts.get('mittel', 0)}, niedrig {counts.get('niedrig', 0)})")
        lines.append(f"- Testlauf beendet mit Status {status} (0 = ohne Absturz)")
        lines.append(f"- Bildschirmfotos: {len(shots)} (Ordner [{app}/]({app}/))")
        lines.append("")
        by_kind = defaultdict(list)
        for i in items:
            by_kind[i.get("kind", "?")].append(i)
        for kind, group in by_kind.items():
            lines.append(f"## {kind.capitalize()} ({len(group)})")
            lines.append("")
            for i in group[:60]:
                where = f" — {i['screen']}" if i.get("screen") else ""
                lines.append(f"- [{i.get('severity', '?')}] {i.get('detail', '')} ({i.get('test', '')}{where})")
            if len(group) > 60:
                lines.append(f"- … und {len(group) - 60} weitere")
            lines.append("")
        # Messwerte für docs/qualitaet/<App>/kennzahlen.md (zusammengeführt von scripts/qa_kennzahlen.py)
        measured = {}
        kz = app_dir / "kennzahlen.jsonl"
        if kz.exists():
            for line in kz.read_text().splitlines():
                try:
                    item = json.loads(line)
                    measured.setdefault(item["name"], item["value"])
                except (json.JSONDecodeError, KeyError):
                    pass
        size = app_dir / "appsize_kb"
        details = [i.get("detail", "") for i in items]
        rundgang = {
            "stand": now, "absturze": kinds.get("absturz", 0), "befunde_hoch": counts.get("hoch", 0),
            "befunde_mittel": counts.get("mittel", 0),
            "kontrast_verstoesse": sum(1 for d in details if d.startswith("Kontrast") and "nearly" not in d),
            "abgeschnitten_grosse_schrift": sum(1 for i in items if i.get("test") == "grosse-schrift"
                                               and ("abgeschnitten" in i.get("detail", "") or "großer Schrift" in i.get("detail", ""))),
            "ohne_beschriftung": sum(1 for d in details if d.startswith("Beschriftung fehlt")),
            "app_groesse_mb": round(int(size.read_text().strip()) / 1024, 1) if size.exists() and size.read_text().strip().isdigit() else None,
            **measured,
        }
        (shots_dir / "rundgang.json").write_text(json.dumps(rundgang, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        report = "\n".join(lines)
        (out / f"{app}.md").write_text(report, encoding="utf-8")
        (issues / f"{app}.md").write_text(
            report + "\n\n_Automatisch erstellt vom Workflow „Qualitätsprüfung“. Wird bei jedem Lauf aktualisiert "
            "und schließt sich, wenn keine Befunde der Stufe „hoch“ mehr da sind._\n", encoding="utf-8")
        (issues / f"{app}.high").write_text(str(counts.get("hoch", 0)))
        overview.append((app, kinds.get("absturz", 0), counts.get("hoch", 0), counts.get("mittel", 0), len(shots), crashed))

    table = ["| App | Abstürze | hoch | mittel | Fotos |", "| --- | --- | --- | --- | --- |"]
    for app, crashes, high, mid, shots, _ in overview:
        table.append(f"| [{app}]({app}.md) | {crashes} | {high} | {mid} | {shots} |")
    readme = "\n".join([
        "# Qualitätsprüfung: Übersicht des letzten Laufs", "",
        f"Stand: {now}. Erstellt von `.github/workflows/qualitaet.yml` (Rundgang-Roboter, Barrierefreiheit, "
        "Texte, Bezahlseite). Die Fotos werden zusätzlich gegen `qa/CHECKLISTE.md` durchgesehen.", "",
        *table, ""])
    (out / "README.md").write_text(readme, encoding="utf-8")
    (issues / "SUMMARY.md").write_text(readme, encoding="utf-8")


if __name__ == "__main__":
    main()
