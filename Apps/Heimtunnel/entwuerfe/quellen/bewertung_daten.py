# Punkte je Variante (Bewerter 1 = App-Chat Claude, 14.12.2026). Bewerter 2 (Unter-Agent ohne Vorwissen) und Astra: ausstehend.
G = dict(A=.25, B=.20, C=.15, D=.10, E=.20, F=.10)
ROH = {
    "Start":      {1: "545214", 2: "554454", 3: "544344", 4: "444343", 5: "445353"},
    "WLAN":       {1: "342514", 2: "554454", 3: "444434", 4: "445343", 5: "445344"},
    "Zuhause":    {1: "443515", 2: "445454", 3: "544434", 4: "454444", 5: "333252"},
    "Einrichten": {1: "242414", 2: "545453", 3: "454435", 4: "544434", 5: "345334"},
    "Tagebuch":   {1: "343414", 2: "445454", 3: "444434", 4: "454334", 5: "444344"},
    "Profil":     {1: "442515", 2: "545454", 3: "333253", 4: "554344", 5: "445435"},
    "Bezahlen":   {1: "441514", 2: "545454", 3: "545434", 4: "445344", 5: "445444"},
}
WERTE = {}
for k, vs in ROH.items():
    WERTE[k] = {}
    for n, r in vs.items():
        d = dict(zip("ABCDEF", map(int, r)))
        s = round(sum(d[c] * G[c] for c in G), 2)
        WERTE[k][n] = dict(d, summe=s, claude=s, zweit=None, mittel=s)

# Bewerter 2 (Unter-Agent ohne Vorwissen, 14.12.2026), Summen je Variantennummer; Begründung: bewertung-zweiter.md
ZWEIT = {
    "Start":      {1: 2.60, 2: 4.30, 3: 4.05, 4: 3.65, 5: 3.75},
    "WLAN":       {1: 2.35, 2: 4.10, 3: 4.25, 4: 3.95, 5: 3.95},
    "Zuhause":    {1: 2.10, 2: 4.05, 3: 3.45, 4: 4.00, 5: 3.40},
    "Einrichten": {1: 1.80, 2: 3.85, 3: 3.95, 4: 4.15, 5: 3.25},
    "Tagebuch":   {1: 2.20, 2: 3.95, 3: 3.25, 4: 3.60, 5: 4.15},
    "Profil":     {1: 2.35, 2: 4.30, 3: 2.80, 4: 4.20, 5: 3.95},
    "Bezahlen":   {1: 2.35, 2: 4.30, 3: 3.80, 4: 4.10, 5: 4.00},
}
for k, vs in ZWEIT.items():
    for n, z in vs.items():
        WERTE[k][n]["zweit"] = z
        WERTE[k][n]["mittel"] = round((WERTE[k][n]["claude"] + z) / 2, 2)

AB = {"Start": "aaaaaa", "WLAN": "aaaaag", "Zuhause": "aaaaaa", "Einrichten": "aaaaag",
      "Tagebuch": "aaaaaa", "Profil": "aagaaa", "Bezahlen": "aaagag"}
ABSTAND = {}
for k, s in AB.items():
    ABSTAND[k] = {1: {c: "gleich" for c in "abcdef"},
                  2: {c: ("anders" if x == "a" else "gleich") for c, x in zip("abcdef", s)}}

STIL_GEGENPROBE = {
    "Liniennetz": "Selbstprüfung: wirkt gestaltet (Agentur), keiner App im Register ähnlich; Zweitprüfer und Astra ausstehend.",
    "Statuslampen": "Selbstprüfung: eigenständig, aber ruhig-grau, Gefahr „Technik-Standard“; Zweitprüfer ausstehend.",
    "Zimmerkarte": "Selbstprüfung: eigenständig; Dunkel + Koralle nahe an „App-Standard dunkel“, Zweitprüfer ausstehend.",
    "Abfahrtstafel": "Selbstprüfung: sehr eigen, Punktmatrix-Titel bei großer Schrift/8 Sprachen schwerer lesbar; Zweitprüfer ausstehend.",
    "Patchfeld": "Selbstprüfung: eigenständig, Pink nahe an Kartenwert/Fundwert-Pink (andere Schrift, erlaubt); Zweitprüfer ausstehend.",
}
FRAGE_BEWERTUNG = {"quelle": "Apps/Heimtunnel/entwuerfe/bewertung.md",
                   "bewerter": "Claude (App-Chat); Zweitprüfer ohne Vorwissen und Astra ausstehend",
                   "platz1": {k: WERTE[k][2]["mittel"] for k in WERTE}}
FRAGE_ABSTAND = {"sichtbar": "6/6 anders (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl)",
                 "aufbau": "Start 6/6, WLAN 5/6, Zuhause 6/6, Einrichten 5/6, Tagebuch 6/6, Profil 5/6, Bezahlen 4/6 anders",
                 "graustufen": "klar andere App (Selbstprüfung; Zweitprüfer/Astra ausstehend)",
                 "markenzeichen": ["Strecke iPhone · WLAN · Zuhause als Linie mit Halten (gestrichelt = ungeschützt)",
                                   "WLAN-Zeugnis in drei Sätzen über dem Hauptknopf",
                                   "Menüleiste als Linie mit vier Haltestellen"]}
EINIGUNG = "ausstehend (Astra Runde 1: eigene Entwürfe + blinde Bewertung)"
STATUS = "erledigt"
