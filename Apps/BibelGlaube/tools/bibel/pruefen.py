#!/usr/bin/env python3
"""Beweist, dass die ausgelieferten Bibeltexte den Quelldateien gleichen – Zeichen für Zeichen.

    python3 -I tools/bibel/pruefen.py <Ordner mit den Quelldateien> [<Ordner mit den App-Dateien>]

Eigene Leseroutinen (reine Textmuster, kein gemeinsamer Code mit `erzeugen.py`). Für jedes Buch laufen zwei Zeichenströme nebeneinander:
die Quelldatei in ihrer Reihenfolge und die App-Datei in ihrer Reihenfolge. Jede Abweichung muss auf der Liste stehen (`ZEICHEN`,
`WOERTER`, segond_korrekturen.tsv) und wird gezählt; eine nicht gelistete beendet die Prüfung mit einem Fehler. Zugleich wird für
jeden Vers geprüft, dass seine gedruckte Nummer (stellen.txt) die ist, unter der die Quelle diese Worte führt.
"""
import collections, hashlib, html, json, pathlib, re, sys

HIER = pathlib.Path(__file__).resolve().parent
B = ("GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST JOB PSA PRO ECC SNG ISA JER LAM EZK DAN HOS JOL AMO OBA JON MIC NAM "
     "HAB ZEP HAG ZEC MAL MAT MRK LUK JHN ACT ROM 1CO 2CO GAL EPH PHP COL 1TH 2TH 1TI 2TI TIT PHM HEB JAS 1PE 2PE 1JN 2JN 3JN JUD REV").split()
O = ("Gen Exod Lev Num Deut Josh Judg Ruth 1Sam 2Sam 1Kgs 2Kgs 1Chr 2Chr Ezra Neh Esth Job Ps Prov Eccl Song Isa Jer Lam Ezek Dan Hos Joel "
     "Amos Obad Jonah Mic Nah Hab Zeph Hag Zech Mal Matt Mark Luke John Acts Rom 1Cor 2Cor Gal Eph Phil Col 1Thess 2Thess 1Tim 2Tim Titus "
     "Phlm Heb Jas 1Pet 2Pet 1John 2John 3John Jude Rev").split()
DATEI = {"luther1912": "deu-luther1912.osis.xml", "bsb": "eng-bsb.usfx.xml", "segond1910": "French.xml", "rv1909": "spa-rv1909.usfx.xml",
         "riveduta1927": "ita-riveduta.osis.xml", "arc1911": "por-arc1911.usfx.xml", "statenvertaling": "dut-statenvertaling.zefania.xml",
         "gdanska1881": "pol-gdanska.osis.xml"}

# Erlaubte Abweichungen einzelner Zeichen: (Quelle, App). Leerraum wird getrennt gezählt.
ZEICHEN = {
    "alle": {("`", "’"): "Apostroph", ("\x92", "’"): "Apostroph", ("'", "’"): "Apostroph", ("\x91", "‘"): "Apostroph",
             (",", ""): "doppeltes Satzzeichen", (".", ""): "doppeltes Satzzeichen"},
    "luther1912": {('"', "„"): "Anführungszeichen", ('"', "“"): "Anführungszeichen", ("'", "‚"): "Anführungszeichen", ("'", "‘"): "Anführungszeichen",
                   ("-", "–"): "Gedankenstrich", ("?", ""): "doppeltes Satzzeichen"},
    "riveduta1927": {('"', "“"): "Anführungszeichen", ('"', "”"): "Anführungszeichen", ("}", ""): "Trennzeichen nach Psalm-Überschrift"},
    "gdanska1881": {('"', "„"): "Anführungszeichen", ('"', "”"): "Anführungszeichen"},
    "segond1910": {('"', "“"): "Anführungszeichen", ('"', "”"): "Anführungszeichen", ("-", "–"): "Gedankenstrich", ("-", ""): "Absatzstrich",
                   ("oe", "œ"): "œ", ("Oe", "Œ"): "œ"},
}
# Zeichenfehler der Quelldateien: (Ausgabe, Buch, Kapitel, Vers der App) → (Quelle, App). Kein Eintrag bleibt ungenutzt.
WOERTER = {
    ("luther1912", "PSA", 119, 105): ("meine", "meines"), ("luther1912", "GEN", 25, 13): ("-Kedar", "Kedar"), ("arc1911", "NUM", 5, 3): ("o[o?]", "o"),
    ("gdanska1881", "1CH", 6, 9): ("spłodzi×", "spłodził"), ("gdanska1881", "1CH", 12, 37): ("orężemwojennym", "orężem wojennym"),
    ("gdanska1881", "ISA", 7, 15): ("-", ""), ("gdanska1881", "LEV", 25, 5): ("będziesz_żął", "będziesz żął"),
    ("gdanska1881", "DEU", 24, 19): ("Gdybyś_żął", "Gdybyś żął"), ("gdanska1881", "ECC", 11, 4): ("będzie_żął", "będzie żął"),
    ("gdanska1881", "MIC", 6, 15): ("będziesz_żął", "będziesz żął"), ("gdanska1881", "REV", 14, 15): ("abyś_żął", "abyś żął"),
    ("gdanska1881", "1CH", 15, 28): ("PaOskiego", "Pańskiego"), ("gdanska1881", "HAG", 1, 8): ("mówiPan", "mówi Pan"),
    ("gdanska1881", "2KI", 23, 19): ("byÜi", "byli"), ("gdanska1881", "1CH", 8, 13): ("narodíw", "narodów"),
    ("gdanska1881", "1CH", 29, 7): ("talentíw", "talentów"), ("gdanska1881", "PSA", 18, 34): ("Çwiczy", "Ćwiczy"),
    ("gdanska1881", "JER", 6, 8): ("Çwicz", "Ćwicz"), ("gdanska1881", "PRO", 1, 15): ("mójâ", "mój"),
    ("gdanska1881", "PRO", 4, 12): ("sií", "się"), ("gdanska1881", "PRO", 4, 19): ("sií", "się"),
    ("gdanska1881", "1CH", 25, 23): ("naChananijasza", "na Chananijasza"),
}
for _k in (("NUM", 13, 23), ("JDG", 9, 48), ("JDG", 9, 49), ("JOB", 18, 16), ("ISA", 9, 14), ("ISA", 19, 15), ("DAN", 4, 21), ("MAT", 24, 32), ("MRK", 13, 28)):
    WOERTER[("gdanska1881", *_k)] = ("Gałą˙", "gałąź")

# Verse, deren gedruckte Nummer die Quelldatei nicht nennt (an den vorigen angehängt) und die weitergezählt sind.
ERSCHLOSSEN = {("rv1909", b, c, v) for b, c, v in
               [("NUM", 13, 34), ("NUM", 30, 17), ("JDG", 14, 21), ("1SA", 24, 23), ("1KI", 22, 54), ("1CH", 21, 31), ("HOS", 12, 15), ("JON", 2, 11)]
               + [("JOB", 39, v) for v in range(31, 39)]} | {("arc1911", "1KI", 22, 54)}


def lies(p):
    return p.read_bytes().decode("utf-8")


def ohne_marken(t):
    return html.unescape(re.sub(r"<[^>]*>", "", t))


def stuecke(ausgabe, ordner):
    """[(Buch, Kapitel, Vers, Text)] in der Reihenfolge der Datei; gedruckte Nummern im Text sind ausgewertet. Dazu Zähler der Marken."""
    roh, zahl = lies(ordner / DATEI[ausgabe]), collections.Counter()
    aus = []
    if "osis" in DATEI[ausgabe]:
        for b, c, v, t in re.findall(r"""<verse osisID=['"](\w+)\.(\d+)\.(\d+)['"][^>]*>(.*?)</verse>""", roh, re.S):
            if b in O:
                if ausgabe != "riveduta1927" or b != "Ps" or v != "1":
                    t, n = re.subn(r"<note.*?</note>", "", t, flags=re.S)
                    zahl["Fußnote des Bearbeiters"] += n
                aus.append((B[O.index(b)], int(c), int(v), ohne_marken(t)))
    elif ausgabe == "segond1910":
        kurz = {"1JO": "1JN", "2JO": "2JN", "3JO": "3JN", "EZE": "EZK", "JAM": "JAS", "JOE": "JOL", "JOH": "JHN", "MAR": "MRK", "NAH": "NAM", "PHI": "PHP", "SON": "SNG"}
        for b, c, v, t in re.findall(r"""<seg id=['"]b\.(\w+)\.(\d+)\.(\d+)['"][^>]*>(.*?)</seg>""", roh, re.S):
            aus.append((kurz.get(b, b), int(c), int(v), ohne_marken(t)))
    elif ausgabe == "statenvertaling":
        haggai = [("HAG", c["chapter"], v["verse"], v["text"]) for x in json.loads(lies(ordner / "DutSVV.json"))["books"] if x["name"] == "Haggai"
                  for c in x["chapters"] for v in c["verses"]]
        for m in re.finditer(r'<BIBLEBOOK[^>]*bnumber="(\d+)".*?</BIBLEBOOK>', roh, re.S):
            if int(m[1]) <= 66:
                if B[int(m[1]) - 1] == "HAG":
                    aus += haggai
                    continue
                for c in re.finditer(r'<CHAPTER[^>]*cnumber="(\d+)".*?</CHAPTER>', m[0], re.S):
                    aus += [(B[int(m[1]) - 1], int(c[1]), int(v), ohne_marken(t)) for v, t in re.findall(r'<VERS[^>]*vnumber="(\d+)"[^>]*>(.*?)</VERS>', c[0], re.S)]
    else:
        kopf = {"bsb": r"<d\b[^>]*>(.*?)</d>", "arc1911": r'<s style="s2">(.*?)</s>'}.get(ausgabe)
        for buch in re.finditer(r'<book id="(\w+)"[^>]*>(.*?)</book>', roh, re.S):
            if buch[1] not in B:
                continue
            t, n = re.subn(r"<(f|x)\b[^>]*>.*?</\1>", "", buch[2], flags=re.S)
            zahl["Fußnote des Bearbeiters"] += n
            for kap in re.split(r"(?=<c id=)", t)[1:]:
                c = int(re.match(r'<c id="(\d+)"', kap)[1])
                if buch[1] == "PSA" and kopf and not (ausgabe == "arc1911" and c == 119):
                    # Überschrift mit Marken, damit sie nicht als Zwischenüberschrift entfällt
                    kap = re.sub(kopf, r'<v id="0" />\1<ve />', kap, flags=re.S)
                    if ausgabe == "arc1911" and c == 120:
                        kap = re.sub(r'<s style="s1">( ?Cantico dos degraus\.)</s>', r'<v id="0" />\1<ve />', kap)
                kap, n = re.subn(r"<(s|r|h|toc)\b[^>]*>.*?</\1>", "", kap, flags=re.S)
                zahl["Zwischenüberschrift des Bearbeiters"] += n
                for v, t2 in re.findall(r'<v id="(\d+)[^"]*"[^>]*>(.*?)(?=<ve\b|<v id=|$)', kap, re.S):
                    t2 = re.sub(r"</?(p|q|b)\b[^>]*>", " ", t2)
                    if ohne_marken(t2).strip():
                        aus.append((buch[1], c, int(v), ohne_marken(t2)))
    # Nummern und Verweise, die die Datei mitten in den Text schreibt
    marke = {"segond1910": r"\((\d+):(\d+)[ab]?\)?", "gdanska1881": r'(?:">)?(?<![\d.])(\d+)\.(\d+)[a-c]?(?=\s)',
             "statenvertaling": r"\[\s*\((?:[\dIV]+ )?[^()\d]*(\d+):(\d+)\)"}.get(ausgabe)
    ergebnis = []
    for b, c, v, t in aus:
        if ausgabe == "riveduta1927":
            t, n = re.subn(r"\(\s*[HG]\d+[-:]\d+[a-c]?\s*\)", " ", t)
            zahl["Verweis auf hebräische/griechische Zählung"] += n
            t, n = re.subn(r"Matteo Capitolo \d+", " ", t)
            zahl["Kapitelüberschrift im Text"] += n
        teile = re.split(marke, t) if marke else [t]
        zahl["Versnummer im Text"] += (len(teile) - 1) // 3
        if teile[0].strip():
            ergebnis.append((b, c, v, teile[0]))
        for i in range(1, len(teile), 3):
            s = teile[i + 2]
            if ausgabe == "statenvertaling":
                s, n = re.subn(r"\]\s*$", "", s)
                zahl["Klammer um den Vers"] += n
            if s.strip():
                ergebnis.append((b, int(teile[i]), int(teile[i + 1]), s))
    return ergebnis, zahl


def nummern(ausgabe, app):
    bereiche, weitere = {}, collections.defaultdict(list)
    for z in lies(app / "stellen.txt").splitlines():
        f = z.split("\t")
        if f[0] != ausgabe:
            continue
        b, c = f[1], int(f[2])
        if len(f) == 5:
            weitere[b, c, int(f[3])].append(tuple(map(int, f[4].split(":"))))
        else:
            for v in range(int(f[3]), int(f[4]) + 1):
                bereiche[b, c, v] = (int(f[5]), int(f[6]) + v - int(f[3]))
    return lambda k: [bereiche.get(k, k[1:])] + weitere[k]


def fehler(*x):
    raise SystemExit(" ".join(map(str, ("FEHLER:",) + x)))


def dicht(t, wo=None):
    """Zeichen ohne Leerraum und dazu, vor welchen Zeichen Leerraum stand."""
    z, luecke, offen = [], [], False
    for ch in t:
        if ch.isspace():
            offen = True
        else:
            z.append(ch)
            luecke.append(offen)
            offen = False
    return z, luecke


def pruefe(ausgabe, ordner, app):
    quelle, zahl = stuecke(ausgabe, ordner)
    nummer = nummern(ausgabe, app)
    erlaubt = {**ZEICHEN["alle"], **ZEICHEN.get(ausgabe, {})}
    korrektur = collections.defaultdict(list)
    if ausgabe == "segond1910":
        for z in lies(HIER / "segond_korrekturen.tsv").splitlines()[1:]:
            b, c, v, alt, neu, art = z.split("\t")
            korrektur[b, int(c), int(v)].append((alt, neu, art))
    for (a, *k), (alt, neu) in WOERTER.items():
        if a == ausgabe:
            korrektur[tuple(k)].append((alt, neu, "Zeichenfehler der Quelldatei"))
    zeilen = collections.defaultdict(list)
    for z in lies(app / f"{ausgabe}.txt").splitlines():
        b, c, v, t = z.split("\t")
        zeilen[b].append(((b, int(c), int(v)), t))
    verse = 0
    for b in B:
        S, SL, SN = [], [], []
        for q, c, v, t in quelle:
            if q == b:
                z, l = dicht(t)
                l[0] = True
                S += z
                SL += l
                SN += [(c, v)] * len(z)
        i = 0
        for k, t in zeilen[b]:
            A, AL = dicht(t)
            anfang, j, gefunden = i, 0, []
            offen = list(korrektur.get(k, ()))
            naechste = {}
            for n, (alt, neu, art) in enumerate(offen):
                stelle = t.find(neu)
                if neu and (t.count(neu) < 1):
                    fehler(ausgabe, k, "Korrektur fehlt:", neu)
                # Beginn der Korrektur im dichten Strom der App; mehrere gleiche Ausschnitte: der, an dem die Quelle abweicht
                naechste[n] = [len(dicht(t[:m.start()])[0]) for m in re.finditer(re.escape(neu), t)] if neu else None
            while j < len(A) or (i < len(S) and S[i] in ".,-}?" and SN[i] == SN[i - 1] and i > anfang and k[2] and j == len(A)):
                getan = False
                for n, (alt, neu, art) in enumerate(offen):
                    if alt is None:
                        continue
                    da, dn = dicht(alt.replace("œ", "oe").replace("Œ", "Oe"))[0], dicht(neu)[0]
                    if naechste[n] is not None and j not in naechste[n]:
                        continue
                    # die Quelle kann im Ausschnitt noch ` statt ’ tragen
                    qs = "".join(S[i:i + len(da)]).replace("`", "’").replace("'", "’").replace('"', "’") 
                    if qs == "".join(da).replace('"', "’") and "".join(A[j:j + len(dn)]) == "".join(dn):
                        zahl["Korrektur: " + art] += 1
                        i += len(da)
                        j += len(dn)
                        offen[n] = (None, None, None)
                        getan = True
                        break
                if getan:
                    continue
                if j < len(A) and i < len(S) and S[i] == A[j]:
                    if j and SL[i] != AL[j]:
                        paar = A[j - 1] + ("|" if AL[j] else "") + A[j]
                        if AL[j] and (A[j - 1] in ",;:!?.)“”’" or A[j] in "(–“" or A[j - 1] == "–"):
                            zahl["Leerzeichen an Satzzeichen ergänzt"] += 1
                        elif not AL[j] and A[j] in ",;.?)”“’":
                            zahl["Leerzeichen vor Satzzeichen entfernt"] += 1
                        elif not AL[j] and A[j - 1] in "(„“‘‚¿¡’":
                            zahl["Leerzeichen nach öffnendem Zeichen entfernt"] += 1
                        elif AL[j] and SN[i] != SN[i - 1]:
                            pass
                        else:
                            fehler(ausgabe, k, "Leerraum", repr(paar), "".join(S[i - 15:i + 15]))
                    i += 1
                    j += 1
                    continue
                qi, aj = S[i] if i < len(S) else "", A[j] if j < len(A) else ""
                if ausgabe == "rv1909" and qi and aj and qi.isupper() and aj == qi.lower() and j < 40:
                    zahl["Zierbuchstabe am Anfang klein gesetzt"] += 1
                    i += 1
                    j += 1
                    continue
                for (x, y), art in erlaubt.items():
                    if "".join(S[i:i + len(x)]) == x and (y == "" or "".join(A[j:j + len(y)]) == y) and (y or not aj or aj != qi):
                        zahl[art] += 1
                        i += len(x)
                        j += len(y)
                        break
                else:
                    if j >= len(A):
                        break
                    fehler(ausgabe, k, "Quelle …" + "".join(S[max(0, i - 20):i + 25]), "| App …" + "".join(A[max(0, j - 20):j + 25]))
            if any(x[0] is not None for x in offen):
                fehler(ausgabe, k, "Korrektur ohne Gegenstück in der Quelle:", offen)
            gedruckt = list(dict.fromkeys(SN[anfang:i]))
            if k[2]:
                verse += 1
                in_app = nummer(k)
                if any((ausgabe, b, *n) in ERSCHLOSSEN for n in in_app):
                    zahl["Versnummer erschlossen (in der Quelldatei an den vorigen Vers angehängt)"] += 1
                elif sorted(in_app) != sorted(gedruckt):
                    fehler(ausgabe, k, "gedruckt", gedruckt, "App zeigt", in_app)
        if i != len(S):
            fehler(ausgabe, b, "Quelle hat mehr Text:", "".join(S[i:i + 60]))
    summe = hashlib.sha256((app / f"{ausgabe}.txt").read_bytes()).hexdigest()
    print(f"{ausgabe}: {verse} Verse, {sum(len(v) for v in zeilen.values()) - verse} Überschriften, jedes Zeichen belegt. SHA-256 {summe}")
    for art, n in sorted(zahl.items(), key=lambda x: -x[1]):
        if n:
            print(f"    {n:6}  {art}")


if __name__ == "__main__":
    ordner = pathlib.Path(sys.argv[1])
    app = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else HIER.parents[1] / "Resources/Bibel"
    for a in DATEI:
        pruefe(a, ordner, app)
    print("stellen.txt SHA-256", hashlib.sha256((app / "stellen.txt").read_bytes()).hexdigest())
