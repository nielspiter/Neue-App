"""Preisspanne für einen Fund: Median der Vergleichsangebote, Spanne = 25.–75. Perzentil, Abzug für Zustand."""

ZUSTAND = {"neu": 1.0, "gut": 0.85, "gebraucht": 0.7, "defekt": 0.3}

def perzentil(werte, p):
    s = sorted(werte)
    k = (len(s) - 1) * p
    i = int(k)
    if i + 1 < len(s):
        return s[i] + (s[i + 1] - s[i]) * (k - i)
    return s[i]

def spanne(angebote, zustand="gut", waehrung="EUR"):
    preise = [a["preis"] for a in angebote if a.get("waehrung", waehrung) == waehrung and a["preis"] > 0]
    if not preise:
        return None
    f = ZUSTAND.get(zustand, 0.7)
    unten = round(perzentil(preise, 0.25) * f)
    mitte = round(perzentil(preise, 0.5) * f)
    oben = round(perzentil(preise, 0.75) * f)
    return {"unten": unten, "mitte": mitte, "oben": oben, "anzahl": len(angebote)}
