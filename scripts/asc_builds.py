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


if __name__ == "__main__":
    main()
