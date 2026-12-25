"""Liest bilder.json, erzeugt fehlende Bilder nach erzeugt/<name>.png und schreibt Verbrauch nach erzeugt/verbrauch.json."""
import base64, json, os, urllib.error, urllib.request
from concurrent.futures import ThreadPoolExecutor

KEY = os.environ["OPENAI_API_KEY"]
JOBS = json.load(open("bilder.json"))
LIMIT = 110  # Kostenbremse je Lauf
os.makedirs("erzeugt", exist_ok=True)


def call(path, body):
    req = urllib.request.Request("https://api.openai.com/v1/images/" + path, json.dumps(body).encode(),
                                 {"Authorization": "Bearer " + KEY, "Content-Type": "application/json"})
    return json.load(urllib.request.urlopen(req, timeout=600))


def run(job):
    body = {"model": job.get("model", "gpt-image-2.6-sunburst"), "prompt": job["prompt"],
            "size": job.get("size", "1024x1536"), "quality": job.get("quality", "high")}
    if job.get("transparent"):
        body["background"] = "transparent"
    path = "generations"
    import time
    for f in job.get("images", []):  # Folgebilder warten auf ihr Ausgangsbild aus demselben Lauf
        for _ in range(200):
            if os.path.exists(f):
                break
            time.sleep(4)
        else:
            return job["name"], {"ok": False, "fehler": "Ausgangsbild fehlt: " + f}
    if job.get("images"):
        path = "edits"
        body["images"] = [{"image_url": "data:image/png;base64," + base64.b64encode(open(f, "rb").read()).decode()}
                          for f in job["images"]]
    for _ in range(4):
        try:
            answer = call(path, body)
            open(f"erzeugt/{job['name']}.teil", "wb").write(base64.b64decode(answer["data"][0]["b64_json"]))
            os.replace(f"erzeugt/{job['name']}.teil", f"erzeugt/{job['name']}.png")
            return job["name"], {"ok": True, "usage": answer.get("usage"), "felder": sorted(body)}
        except urllib.error.HTTPError as error:
            text = error.read().decode()[:600]
            param = (json.loads(text).get("error") or {}).get("param") if text.endswith("}") else None
            print(job["name"], error.code, text)
            if error.code == 400 and param in ("background", "quality", "size") and param in body:
                body.pop(param)
                continue
            if error.code in (429, 500, 502, 503):
                import time
                time.sleep(20)
                continue
            return job["name"], {"ok": False, "fehler": text}
    return job["name"], {"ok": False, "fehler": "Versuche verbraucht"}


todo = [j for j in JOBS if not os.path.exists(f"erzeugt/{j['name']}.png")][:LIMIT]
with ThreadPoolExecutor(12) as pool:
    result = dict(pool.map(run, todo))
log = "erzeugt/verbrauch.json"
old = json.load(open(log)) if os.path.exists(log) else {}
json.dump({**old, **result}, open(log, "w"), indent=1, ensure_ascii=False)
print(json.dumps(result, indent=1, ensure_ascii=False))
