#!/usr/bin/env python3
"""Trägt Berechtigungen (Health, App-Gruppe, VPN, Wetter) ins unsignierte Archiv ein, sonst fehlen sie in der Testversion.
Aufruf im Ordner der App: archiv_berechtigungen.py <App> <Archiv> <Team>. Quelle: Config/archiv_berechtigungen.txt, sonst das Projekt."""
import json, os, plistlib, subprocess, sys

app, archiv, team = sys.argv[1:4]
basis = os.path.join(archiv, "Products/Applications")
paare = {}
if os.path.exists("Config/archiv_berechtigungen.txt"):
    for zeile in open("Config/archiv_berechtigungen.txt", encoding="utf-8"):
        teile = zeile.split()
        if len(teile) == 2 and not zeile.startswith("#"):
            paare[os.path.join(basis, teile[0])] = teile[1]
else:
    roh = subprocess.run(["xcodebuild", "-project", f"{app}.xcodeproj", "-alltargets", "-configuration", "Release",
                          "-showBuildSettings", "-json"], capture_output=True, text=True)
    hell = roh.stdout[roh.stdout.find("["):] if "[" in roh.stdout else "[]"
    namen = {}
    for ziel in json.loads(hell):
        werte = ziel["buildSettings"]
        if werte.get("CODE_SIGN_ENTITLEMENTS") and werte.get("WRAPPER_NAME"):
            namen[werte["WRAPPER_NAME"]] = werte["CODE_SIGN_ENTITLEMENTS"]
    for ordner, unter, _ in os.walk(basis):
        for name in unter:
            if name in namen:
                paare[os.path.join(ordner, name)] = namen[name]
if not paare:
    print("Keine Berechtigungen nötig.")
    sys.exit(0)

hauptapp = os.path.join(basis, f"{app}.app")
huellen = {hauptapp}
for ordner, unter, dateien in os.walk(hauptapp):
    huellen |= {os.path.join(ordner, n) for n in unter if n.endswith((".framework", ".appex", ".app"))}
    huellen |= {os.path.join(ordner, n) for n in dateien if n.endswith(".dylib")}
# Von innen nach außen, sonst ist die äußere Hülle ungültig.
for huelle in sorted(huellen, key=lambda p: (-p.count("/"), p)):
    befehl = ["codesign", "--force", "--sign", "-"]
    datei = paare.get(huelle)
    if datei:
        text = open(datei, encoding="utf-8").read()
        text = text.replace("$(AppIdentifierPrefix)", team + ".").replace("$(TeamIdentifierPrefix)", team + ".")
        werte = plistlib.loads(text.encode())
        if os.environ.get("OHNE_GRUPPE"):
            # Die App-Gruppe muss einmal von Hand im Entwicklerkonto stehen; der Schlüssel darf sie nicht anlegen.
            werte.pop("com.apple.security.application-groups", None)
        ziel = os.path.join(os.environ.get("RUNNER_TEMP", "/tmp"), "ber.plist")
        plistlib.dump(werte, open(ziel, "wb"))
        befehl += ["--entitlements", ziel, "--generate-entitlement-der"]
        print(os.path.relpath(huelle, basis), sorted(werte))
    subprocess.run(befehl + [huelle], check=True)
fehlt = [p for p in paare if p not in huellen]
if fehlt:
    sys.exit(f"::error::Nicht im Archiv gefunden: {fehlt}")
