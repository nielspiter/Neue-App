#!/usr/bin/env python3
"""Legt zusätzliche App-IDs an (z. B. für Widgets) und schaltet Fähigkeiten ein (HealthKit, App Groups, ...),
laut scripts/asc_faehigkeiten.json. Kann beliebig oft laufen. Die konkrete App-Gruppe (group.…) legt die
Cloud-Signierung beim Hochladen selbst an und ordnet sie zu (xcodebuild -allowProvisioningUpdates)."""
import json
import sys

from asc_abos import call, err, get_all


def main():
    cfg = json.load(open("scripts/asc_faehigkeiten.json"))
    ids, _ = get_all("/v1/bundleIds?limit=200&fields[bundleIds]=identifier,name")
    by_ident = {b["attributes"]["identifier"]: b["id"] for b in ids}
    bad = False
    for z in cfg.get("zusatz_ids", []):
        if z["identifier"] in by_ident:
            print(f"✓ App-ID {z['identifier']} gab es schon")
            continue
        s, d = call("POST", "/v1/bundleIds", {"data": {"type": "bundleIds", "attributes": {
            "identifier": z["identifier"], "name": z["name"], "platform": "IOS"}}})
        if s == 201:
            by_ident[z["identifier"]] = d["data"]["id"]
            print(f"✓ App-ID {z['identifier']} neu angelegt")
        else:
            bad = True
            print(f"::error::App-ID {z['identifier']}: HTTP {s} {err(d)}")
    for ident, caps in cfg.get("faehigkeiten", {}).items():
        bid = by_ident.get(ident)
        if not bid:
            bad = True
            print(f"::error::App-ID {ident} gibt es nicht")
            continue
        have, _ = get_all(f"/v1/bundleIds/{bid}/bundleIdCapabilities")
        have_types = {c["attributes"]["capabilityType"] for c in have}
        for cap in caps:
            if cap in have_types:
                print(f"✓ {ident}: {cap} war schon an")
                continue
            s, d = call("POST", "/v1/bundleIdCapabilities", {"data": {
                "type": "bundleIdCapabilities", "attributes": {"capabilityType": cap},
                "relationships": {"bundleId": {"data": {"type": "bundleIds", "id": bid}}}}})
            if s == 201:
                print(f"✓ {ident}: {cap} eingeschaltet")
            else:
                bad = True
                print(f"::error::{ident}: {cap} nicht eingeschaltet (HTTP {s}) {err(d)}")
        print(f"  {ident} hat jetzt: {sorted(have_types | set(caps))}")
    if not interne_testgruppen(cfg.get("interne_testgruppen", {})):
        bad = True
    return 1 if bad else 0


def interne_testgruppen(gruppen):
    """Optional: {"<bundle-id>": "<Gruppenname>"} – legt für die App eine interne TestFlight-Gruppe mit Zugang zu allen
    Builds an (falls es sie nicht gibt) und übernimmt die internen Tester einer gleichnamigen Gruppe einer anderen App.
    So erscheint jede neue Testversion ohne Handgriff in der TestFlight-App des Inhabers."""
    ok = True
    for bundle, name in gruppen.items():
        apps, _ = get_all(f"/v1/apps?filter[bundleId]={bundle}&fields[apps]=name,bundleId")
        if not apps:
            print(f"::warning::Testgruppe {name}: App {bundle} gibt es in App Store Connect noch nicht – übersprungen")
            continue
        aid = apps[0]["id"]
        eigene, _ = get_all(f"/v1/apps/{aid}/betaGroups?fields[betaGroups]=name,isInternalGroup")
        gruppe = next((g for g in eigene if g["attributes"].get("name") == name), None)
        if gruppe:
            print(f"✓ Testgruppe {name} für {bundle} gab es schon")
            gid = gruppe["id"]
        else:
            s, d = call("POST", "/v1/betaGroups", {"data": {"type": "betaGroups",
                "attributes": {"name": name, "isInternalGroup": True, "hasAccessToAllBuilds": True},
                "relationships": {"app": {"data": {"type": "apps", "id": aid}}}}})
            if s != 201:
                ok = False
                print(f"::error::Testgruppe {name} für {bundle}: HTTP {s} {err(d)}")
                continue
            gid = d["data"]["id"]
            print(f"✓ Testgruppe {name} für {bundle} angelegt (intern, alle Builds)")
        vorhanden, _ = get_all(f"/v1/betaGroups/{gid}/betaTesters?fields[betaTesters]=email")
        vorhanden_ids = {t["id"] for t in vorhanden}
        vorlagen, _ = get_all(f"/v1/betaGroups?filter[name]={name}&filter[isInternalGroup]=true&fields[betaGroups]=name&limit=200")
        tester = {}
        for v in vorlagen:
            if v["id"] == gid:
                continue
            ts, _ = get_all(f"/v1/betaGroups/{v['id']}/betaTesters?fields[betaTesters]=email")
            for t in ts:
                tester[t["id"]] = t
            if tester:
                break
        neu = [i for i in tester if i not in vorhanden_ids]
        if neu:
            s, d = call("POST", f"/v1/betaGroups/{gid}/relationships/betaTesters",
                        {"data": [{"type": "betaTesters", "id": i} for i in neu]})
            if s in (200, 201, 204):
                print(f"✓ Testgruppe {name}: {len(neu)} interne(r) Tester übernommen")
                continue
            print(f"  Testgruppe {name}: Zuordnung per Kennung abgelehnt (HTTP {s}), versuche per E-Mail")
            for i in neu:
                mail = tester[i]["attributes"].get("email")
                if not mail:
                    continue
                s, d = call("POST", "/v1/betaTesters", {"data": {"type": "betaTesters", "attributes": {"email": mail},
                            "relationships": {"betaGroups": {"data": [{"type": "betaGroups", "id": gid}]}}}})
                if s in (200, 201):
                    print(f"✓ Testgruppe {name}: Tester per E-Mail hinzugefügt")
                else:
                    ok = False
                    print(f"::error::Testgruppe {name}: Tester nicht hinzugefügt (HTTP {s}) {err(d)}")
        else:
            print(f"  Testgruppe {name}: {len(vorhanden_ids)} Tester, nichts zu tun")
    return ok


if __name__ == "__main__":
    sys.exit(main())
