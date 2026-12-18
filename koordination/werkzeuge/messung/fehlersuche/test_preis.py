from preis import spanne
def test_waehrung_gefiltert():
    a = [{"preis": 100}, {"preis": 120}, {"preis": 140}, {"preis": 900, "waehrung": "USD"}, {"preis": 0}]
    r = spanne(a, "neu")
    assert r["mitte"] == 120
    assert r["anzahl"] == 3, r   # Nutzer sieht "aus 3 Angeboten"
def test_zustand_unbekannt():
    r = spanne([{"preis": 100}], "Gut")
    assert r["mitte"] == 85, r
