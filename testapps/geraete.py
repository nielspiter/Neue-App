"""Registriert iPhones, die sich über die private Seite angemeldet haben, bei Apple. Gibt keine Gerätenummern aus."""
import json, os, urllib.parse, urllib.request
from asc_abos import call
BASE = f"https://api.cloudflare.com/client/v4/accounts/{os.environ['CLOUDFLARE_ACCOUNT_ID']}/storage/kv/namespaces/{os.environ['KV']}"

def cf(method, path):
    req = urllib.request.Request(BASE + path, method=method, headers={"Authorization": "Bearer " + os.environ["CLOUDFLARE_API_TOKEN"]})
    return json.loads(urllib.request.urlopen(req, timeout=30).read())

keys = [k["name"] for k in cf("GET", "/keys?prefix=geraet%3A")["result"]]
print("Angemeldete iPhones:", len(keys))
for n, key in enumerate(keys, 1):
    udid = key.split(":", 1)[1]
    s, d = call("POST", "/v1/devices", {"data": {"type": "devices", "attributes": {"name": f"Test-iPhone {n}", "platform": "IOS", "udid": udid}}})
    known = s == 409 and "already exists" in json.dumps(d)
    print(f"iPhone {n}: HTTP {s}", "registriert" if s == 201 else "schon registriert" if known else [e.get("code") for e in d.get("errors", [])])
    if s == 201 or known:
        cf("DELETE", "/values/" + urllib.parse.quote(key, safe=""))
        open("neu.txt", "w").write("ja")
