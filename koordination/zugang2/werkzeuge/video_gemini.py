#!/usr/bin/env python3
"""Video-Auswertung mit Gemini (OpenAI-kompatibler Endpunkt, Schlüssel setzt der Proxy ein).
Aufruf: video_gemini.py <frage-datei> <url1> [url2 ...]  -> Antwort auf stdout
Nur öffentliche YouTube-Videos; keine Personen-/Nutzerdaten senden."""
import json, sys, urllib.request, time
frage = open(sys.argv[1]).read()
urls = sys.argv[2:]
content = [{"type": "text", "text": frage}] + [{"type": "image_url", "image_url": {"url": u}} for u in urls]
body = {"model": "gemini-3.5-flash", "messages": [{"role": "user", "content": content}]}
for versuch in range(4):
    req = urllib.request.Request("https://generativelanguage.googleapis.com/v1beta/openai/chat/completions",
        data=json.dumps(body).encode(), headers={"Content-Type": "application/json", "Authorization": "Bearer proxy-injected"})
    try:
        with urllib.request.urlopen(req, timeout=600) as r:
            d = json.load(r)
        print(d["choices"][0]["message"]["content"]); u = d.get("usage", {})
        print(f"\n[tokens: {u.get('prompt_tokens')} ein, {u.get('completion_tokens')} aus]", file=sys.stderr); break
    except urllib.error.HTTPError as e:
        msg = e.read().decode()[:400]; print(f"HTTP {e.code}: {msg}", file=sys.stderr)
        if e.code in (429, 500, 503): time.sleep(20 * (versuch + 1)); continue
        sys.exit(1)
