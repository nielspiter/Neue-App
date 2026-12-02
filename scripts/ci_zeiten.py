#!/usr/bin/env python3
"""Laufzeiten und Abbrüche der GitHub-Läufe der letzten Tage, als kurze Tabelle für Runde und Tagesbericht.

Aufruf: python3 scripts/ci_zeiten.py [Tage, Standard 1]   (braucht das gh-Werkzeug mit Zugriff aufs Repo)
Zeigt je Ablauf: Läufe, abgebrochen, fehlgeschlagen, Minuten gesamt, Minuten in abgebrochenen Läufen, Median.
Dazu je CI-Lauf auf App-Zweigen den längsten Schritt (Zeitfresser zuerst beseitigen, docs/SCHLEIFE.md).
"""
import collections, datetime as dt, json, subprocess, sys

REPO = "nielspiter/neue-app"
TAGE = int(sys.argv[1]) if len(sys.argv) > 1 else 1
P = lambda s: dt.datetime.strptime(s, "%Y-%m-%dT%H:%M:%SZ")


def api(pfad):
    return json.loads(subprocess.check_output(["gh", "api", pfad]))


laeufe = []
heute = dt.datetime.now(dt.timezone.utc).date()
for i in range(TAGE):
    tag = (heute - dt.timedelta(days=i)).isoformat()
    for seite in range(1, 11):
        d = api(f"repos/{REPO}/actions/runs?per_page=100&page={seite}&created={tag}")["workflow_runs"]
        laeufe += d
        if len(d) < 100:
            break

fertig = [r for r in laeufe if r["status"] == "completed" and r.get("run_started_at")]
dauer = lambda r: (P(r["updated_at"]) - P(r["run_started_at"])).total_seconds() / 60
je = collections.defaultdict(list)
for r in fertig:
    je[r["name"]].append(r)

print(f"Läufe der letzten {TAGE} Tag(e): {len(laeufe)}\n")
print("| Ablauf | Läufe | abgebrochen | fehlgeschlagen | Min gesamt | Min abgebrochen | Median Min |")
print("|---|---|---|---|---|---|---|")
for name, rs in sorted(je.items(), key=lambda x: -sum(map(dauer, x[1]))):
    ds = sorted(map(dauer, rs))
    ab = [r for r in rs if r["conclusion"] == "cancelled"]
    fe = sum(r["conclusion"] == "failure" for r in rs)
    print(f"| {name} | {len(rs)} | {len(ab)} | {fe} | {sum(ds):.0f} | {sum(map(dauer, ab)):.0f} | {ds[len(ds)//2]:.1f} |")

print("\nLängster Schritt je erfolgreichem CI-Lauf (höchstens 5):")
for r in [r for r in fertig if r["name"] == "CI" and r["conclusion"] == "success" and dauer(r) > 3][:5]:
    schritte = []
    for job in api(f"repos/{REPO}/actions/runs/{r['id']}/jobs")["jobs"]:
        for s in job.get("steps", []):
            if s.get("started_at") and s.get("completed_at"):
                schritte.append(((P(s["completed_at"]) - P(s["started_at"])).total_seconds() / 60, s["name"]))
    m, n = max(schritte) if schritte else (0, "-")
    print(f"- {r['head_branch'][-6:]} {r['created_at'][5:16]}: gesamt {dauer(r):.0f} Min, längster Schritt „{n}“ {m:.0f} Min")
