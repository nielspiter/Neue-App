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
        have, _ = get_all(f"/v1/bundleIds/{bid}/bundleIdCapabilities?limit=200")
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
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
