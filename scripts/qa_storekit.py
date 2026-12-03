#!/usr/bin/env python3
"""Erzeugt eine StoreKit-Testdatei (.storekit) für eine App, damit die Bezahlseite im Simulator
echte Preise, Zeiträume und Testphase zeigt. Nur für Tests; die echten Preise stehen in App Store Connect.
Produkt-IDs und Testtage aus Sources/Recipe.swift, Preise aus APP.md (sonst 29,99 / 6,99 / 2,99 €).
Die Gratis-Tage gelten nur für das Jahresabo. Haben alle Abos den Test (wie in App Store Connect eingestellt),
in APP.md die Zeile „Gratis-Test: alle Abos“ ergänzen oder `--trial-all` anhängen.
Aufruf: qa_storekit.py <AppOrdner> <ausgabe.storekit> [--trial-all]
"""
import json
import re
import sys
from pathlib import Path

app_dir, target = Path(sys.argv[1]), Path(sys.argv[2])
recipe = "\n".join(p.read_text(encoding="utf-8") for p in (app_dir / "Sources").rglob("*.swift"))
ids = {k: (re.search(rf'{k}ID:\s*"([^"]+)"', recipe) or [None, None])[1] for k in ("yearly", "monthly", "weekly")}
trial = int((re.search(r"trialDays:\s*(\d+)", recipe) or [None, "0"])[1])
notes = (app_dir / "APP.md").read_text(encoding="utf-8") if (app_dir / "APP.md").exists() else ""
fallback = {"yearly": "29.99", "monthly": "6.99", "weekly": "2.99"}
period = {"yearly": "P1Y", "monthly": "P1M", "weekly": "P1W"}
names = {"yearly": ("Jahresabo", "Yearly"), "monthly": ("Monatsabo", "Monthly"), "weekly": ("Wochenabo", "Weekly")}
trial_period = {3: "P3D", 7: "P1W", 14: "P2W", 30: "P1M"}.get(trial)

trial_all = "--trial-all" in sys.argv[3:] or re.search(r"Gratis-Test:\s*alle Abos", notes) is not None
subs = []
for n, (kind, pid) in enumerate((k, v) for k, v in ids.items() if v):
    m = re.search(re.escape(pid) + r"`?\s*\([^)\d]*(\d+,\d{2})\s*€", notes)
    price = m.group(1).replace(",", ".") if m else fallback[kind]
    sub = {
        "adHocOffers": [], "codeOffers": [], "displayPrice": price, "familyShareable": False,
        "groupNumber": n + 1, "internalID": f"64000000{n + 1:02d}",
        "introductoryOffer": None,
        "localizations": [{"description": f"Premium ({names[kind][0]})", "displayName": names[kind][0], "locale": "de"},
                          {"description": f"Premium ({names[kind][1]})", "displayName": names[kind][1], "locale": "en_US"}],
        "productID": pid, "recurringSubscriptionPeriod": period[kind], "referenceName": names[kind][1],
        "subscriptionGroupID": "21000001", "type": "RecurringSubscription", "winbackOffers": [],
    }
    if (kind == "yearly" or trial_all) and trial_period:
        sub["introductoryOffer"] = {"internalID": f"65000000{n + 1:02d}", "paymentMode": "free", "subscriptionPeriod": trial_period}
    subs.append(sub)

config = {
    "identifier": "5A1B2C3D-0000-4000-8000-000000000001",
    "nonRenewingSubscriptions": [], "products": [],
    "settings": {"_applicationInternalID": "6400000000", "_developerTeamID": "", "_failTransactionsEnabled": False,
                 "_locale": "de_DE", "_storefront": "DEU", "_storeKitErrors": []},
    "subscriptionGroups": [{"id": "21000001", "localizations": [], "name": "Premium", "subscriptions": subs}],
    "version": {"major": 4, "minor": 0},
}
target.write_text(json.dumps(config, indent=2, ensure_ascii=False), encoding="utf-8")
print(f"StoreKit-Testdatei: {len(subs)} Abos, Test {trial_period or 'keiner'}: " + ", ".join(f"{s['productID']}={s['displayPrice']}" for s in subs))
