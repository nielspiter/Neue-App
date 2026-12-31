# Listet Abstürze der App aus den Berichten des Simulators: Grund und oberste Zeilen des abgestürzten Fadens.
import sys, json, glob, os
app = sys.argv[1]; n = 0
for f in sorted(glob.glob(os.path.expanduser('~/Library/Logs/DiagnosticReports/**/*.ips'), recursive=True)):
    try:
        t = open(f, errors='replace').read(); kopf, rest = t.split('\n', 1)
        if json.loads(kopf).get('app_name') != app: continue
        d = json.loads(rest)
    except Exception: continue
    n += 1
    if n > 6: break
    print('ABSTURZ', os.path.basename(f), d.get('captureTime'), json.dumps(d.get('exception', {}))[:200], json.dumps(d.get('termination', {}))[:200], json.dumps(d.get('asi', {}))[:400])
    b = d.get('usedImages', []); i = d.get('faultingThread', 0)
    for r in d.get('threads', [])[i].get('frames', [])[:25]:
        print('ABSTURZ   ', b[r['imageIndex']].get('name') if r['imageIndex'] < len(b) else '?', r.get('symbol'), r.get('sourceFile', ''), r.get('sourceLine', ''))
print('ABSTURZ-ZAHL', n)
