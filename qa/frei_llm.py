#!/usr/bin/env python3
"""Freie KI-Modelle (Gratis-Kontingente) über einen Zugang – nur für INTERNE Arbeit.

Inhaber 14.12.2026: „Free LLM API“ als Zusatzhilfe für alles, was mit Claude Code gemacht wird.
Erlaubt: Mitlesen, Gegenlesen von Texten/Übersetzungen, Ideen (Namen), Zusammenfassen öffentlicher Recherche.
VERBOTEN: Daten oder Fotos echter Nutzer, Geheimnisse, Einsatz in Apps/Produkten für Kunden (AGB der Gratis-Kontingente).
Entscheidungen bei Design/Abstimmung bleiben bei Claude + Astra.

Schlüssel: liegen als Netzwerk-Secret der Umgebung beim jeweiligen Anbieter-Host; der Proxy setzt sie ein
(hier steht nur der Platzhalter). Reihenfolge und automatischer Wechsel bei Grenze (429) oder Fehler.

Aufruf:  python3 frei_llm.py "Frage …"            (Text auch über stdin)
         FREI_ANBIETER=groq,mistral python3 frei_llm.py …   (Auswahl/Reihenfolge)
         python3 frei_llm.py --test                  (prüft jeden Anbieter kurz)
"""
import json, os, sys, urllib.request, urllib.error

ANBIETER = {
    # name: (Basis-URL, bevorzugte Modelle – das erste vorhandene wird genommen)
    "groq":     ("https://api.groq.com/openai/v1", ["llama-4-maverick", "llama-3.3-70b-versatile", "qwen", "llama"]),
    "cerebras": ("https://api.cerebras.ai/v1", ["qwen-3", "llama-4", "llama3.3-70b", "llama"]),
    "mistral":  ("https://api.mistral.ai/v1", ["mistral-medium-latest", "mistral-small-latest", "open-mistral-nemo"]),
    "nvidia":   ("https://integrate.api.nvidia.com/v1", ["meta/llama-4", "nvidia/llama-3.3-nemotron", "meta/llama-3.3-70b-instruct"]),
}
PLATZHALTER = "proxy-injected"


def _req(url, daten=None, zeit=60):
    r = urllib.request.Request(url, data=json.dumps(daten).encode() if daten else None,
                               headers={"Authorization": f"Bearer {PLATZHALTER}", "Content-Type": "application/json"})
    with urllib.request.urlopen(r, timeout=zeit) as a:
        return json.loads(a.read())


def modell(name):
    basis, wunsch = ANBIETER[name]
    try:
        ids = [m["id"] for m in _req(basis + "/models", zeit=20).get("data", [])]
    except Exception:
        return wunsch[0]
    for w in wunsch:
        for i in ids:
            if i.startswith(w) or w in i:
                return i
    return ids[0] if ids else wunsch[0]


def frage(text, system="Antworte auf Deutsch, knapp und genau.", max_tokens=2000):
    reihe = [a.strip() for a in os.environ.get("FREI_ANBIETER", ",".join(ANBIETER)).split(",") if a.strip() in ANBIETER]
    fehler = []
    for name in reihe:
        basis, _ = ANBIETER[name]
        try:
            m = modell(name)
            d = _req(basis + "/chat/completions", {"model": m, "max_tokens": max_tokens,
                     "messages": [{"role": "system", "content": system}, {"role": "user", "content": text}]}, zeit=120)
            return name, m, d["choices"][0]["message"]["content"]
        except urllib.error.HTTPError as e:
            fehler.append(f"{name}: HTTP {e.code}")
        except Exception as e:
            fehler.append(f"{name}: {type(e).__name__}")
    raise RuntimeError("kein freier Anbieter erreichbar: " + "; ".join(fehler))


if __name__ == "__main__":
    if "--test" in sys.argv:
        for n in ANBIETER:
            try:
                a, m, t = frage("Sag nur: OK", max_tokens=5) if False else (None, None, None)
                os.environ["FREI_ANBIETER"] = n
                a, m, t = frage("Sag nur: OK", max_tokens=10)
                print(f"{n}: OK ({m})")
            except Exception as e:
                print(f"{n}: nicht verfügbar ({e})")
        sys.exit(0)
    text = " ".join(a for a in sys.argv[1:]) or sys.stdin.read()
    a, m, t = frage(text)
    print(f"[{a} · {m}]\n{t}")
