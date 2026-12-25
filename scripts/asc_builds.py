#!/usr/bin/env python3
"""Zeigt je App den neuesten TestFlight-Build: Verarbeitung, interner Test-Status und Testgruppen.
Nur lesend, ändert nichts."""
import json
from asc_abos import get_all


def main():
    apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
    print(f"{'App':34} {'Build':>6} {'hochgeladen':17} {'Verarbeitung':12} {'Intern':26} Gruppen")
    for a in sorted(apps, key=lambda x: x["attributes"]["name"]):
        builds, inc = get_all(f"/v1/builds?filter[app]={a['id']}&sort=-uploadedDate&limit=1"
                              f"&include=buildBetaDetail,betaGroups")
        if not builds:
            print(f"{a['attributes']['name'][:34]:34} {'-':>6}  (noch kein Build)")
            continue
        b = builds[0]
        bd = next((i for i in inc if i["type"] == "buildBetaDetails"), {})
        groups = [i["attributes"].get("name") for i in inc if i["type"] == "betaGroups"]
        at = b["attributes"]
        print(f"{a['attributes']['name'][:34]:34} {at.get('version','?'):>6} {at.get('uploadedDate','')[:16]:17} "
              f"{at.get('processingState',''):12} {bd.get('attributes',{}).get('internalBuildState',''):26} "
              f"{','.join(g for g in groups if g)}")




def uploads(name_part):
    """Zeigt die letzten Uploads einer App samt Fehlern (auch abgelehnte, die nie als Build erscheinen)."""
    from asc_abos import call
    apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
    for a in apps:
        if name_part.lower() not in a["attributes"]["name"].lower():
            continue
        for path in (f"/v1/buildUploads?filter[app]={a['id']}&limit=5",
                     f"/v1/apps/{a['id']}/buildUploads?limit=5",
                     f"/v1/builds?filter[app]={a['id']}&filter[processingState]=PROCESSING,FAILED,INVALID&limit=5"):
            s, d = call("GET", path)
            print(f"\n--- {a['attributes']['name']} {path} → HTTP {s}")
            print(json.dumps(d.get("data", d.get("errors", d)), ensure_ascii=False, indent=1)[:4000])


if __name__ == "__main__":
    import os
    main()
    if os.environ.get("UPLOADS_VON"):
        uploads(os.environ["UPLOADS_VON"])
