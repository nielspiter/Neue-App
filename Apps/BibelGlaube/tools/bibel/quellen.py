#!/usr/bin/env python3
"""Liest die acht Quelldateien und zerlegt sie in gedruckte Verse, ohne ein Wort zu ändern.

Ergebnis je Ausgabe: Buch -> Liste von Einheiten [Kapitel, Vers, Text] in der Reihenfolge der Quelle. Kapitel und Vers sind die
Nummern der Ausgabe: entweder die Nummer in der Datei oder, wo die Datei selbst eine zweite Nummer in den Text schreibt
(„(7:26)“ im Französischen, „13.1“ im Polnischen, „[ (Psalms 3:9) … ]“ im Niederländischen), diese gedruckte Nummer.
"""
import hashlib, json, os, re, sys, xml.etree.ElementTree as ET

BUECHER = ("GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST JOB PSA PRO ECC SNG ISA JER LAM EZK DAN HOS JOL AMO "
           "OBA JON MIC NAM HAB ZEP HAG ZEC MAL MAT MRK LUK JHN ACT ROM 1CO 2CO GAL EPH PHP COL 1TH 2TH 1TI 2TI TIT PHM HEB JAS "
           "1PE 2PE 1JN 2JN 3JN JUD REV").split()
OSIS = ("Gen Exod Lev Num Deut Josh Judg Ruth 1Sam 2Sam 1Kgs 2Kgs 1Chr 2Chr Ezra Neh Esth Job Ps Prov Eccl Song Isa Jer Lam Ezek Dan "
        "Hos Joel Amos Obad Jonah Mic Nah Hab Zeph Hag Zech Mal Matt Mark Luke John Acts Rom 1Cor 2Cor Gal Eph Phil Col 1Thess 2Thess "
        "1Tim 2Tim Titus Phlm Heb Jas 1Pet 2Pet 1John 2John 3John Jude Rev").split()
CES = {"1JO": "1JN", "2JO": "2JN", "3JO": "3JN", "EZE": "EZK", "JAM": "JAS", "JOE": "JOL", "JOH": "JHN", "MAR": "MRK", "NAH": "NAM",
       "PHI": "PHP", "SON": "SNG"}
OPEN = "https://raw.githubusercontent.com/seven1m/open-bibles/master/"
SCROLL = "https://raw.githubusercontent.com/scrollmapper/bible_databases/master/formats/json/"

# Datei je Ausgabe, Bezugsstelle und Prüfsumme. Stimmt die Prüfsumme nicht, bricht alles ab.
QUELLEN = {
    "luther1912": ("deu-luther1912.osis.xml", OPEN, "5df33f4bf3e086b6490b467cf8ddbf4cf95126b2826efaddf17b223ddd07f92b"),
    "bsb": ("eng-bsb.usfx.xml", OPEN, "7bf75004ecbc8901f179bd36078cf48fa4eb34cb2894791342ac840bcbf586fb"),
    "segond1910": ("French.xml", "https://raw.githubusercontent.com/christos-c/bible-corpus/master/bibles/",
                   "6910aa9541efcf27b5a1b34fd5d6ce5dc58037ed766351f2b069ed8141f72d77"),
    "rv1909": ("spa-rv1909.usfx.xml", OPEN, "b59592def67de45f223da447ea376627e586c6568531171019084117df503151"),
    "riveduta1927": ("ita-riveduta.osis.xml", OPEN, "bdf01bc8e3d7b6a14b4f013e070a2b42e3689ba1febf1bce236290965e08472e"),
    "arc1911": ("por-arc1911.usfx.xml", OPEN, "5b0aa2ed605a467e24c09855d46652478f537d31cbcf3fbae0db29c7f91af02e"),
    "statenvertaling": ("dut-statenvertaling.zefania.xml", OPEN, "d2d2359a88179e308103b9cfca8b9cce101fcc321747700baa494672a562e752"),
    "gdanska1881": ("pol-gdanska.osis.xml", OPEN, "d1d44b3c1dec732897c7043865530958f60f04f471e147bbe0525981c301b9ae"),
}
# Zweite Bezugsstelle: nur für Haggai in der Statenvertaling (dort steht in der ersten Datei 38-mal Zefanja 2,15)
# und die gemeinsame Verszählung (King James: 66 Bücher, 31.102 Verse, nur die Nummern, kein Text).
ZUSATZ = {
    "DutSVV.json": (SCROLL, "3e26f268bfceb22ac99863f369351fc6c9c5fec3132a5d456fc005f705e73f4f"),
    "KJV.json": (SCROLL, "f0b09dc49dfb97bb84f03aae1fbf026485048c3cab31a7a41017e2d86ac1d11c"),
}


def pruefe_dateien(ordner):
    for name, _, summe in list(QUELLEN.values()) + [(n, o, s) for n, (o, s) in ZUSATZ.items()]:
        ist = hashlib.sha256(open(os.path.join(ordner, name), "rb").read()).hexdigest()
        if ist != summe:
            sys.exit(f"{name}: Prüfsumme stimmt nicht ({ist})")


def glatt(s):
    return re.sub(r"\s+", " ", s).strip()


def _ohne(e, weg):
    s = e.text or ""
    for x in e:
        if x.tag.split("}")[-1] not in weg:
            s += _ohne(x, weg)
        s += x.tail or ""
    return s


def _osis(pfad, titel_in_note=False):
    for v in ET.parse(pfad).iter():
        if v.tag.split("}")[-1] == "verse" and v.get("osisID"):
            b, c, n = v.get("osisID").split(".")
            if b in OSIS:
                note = v.find("{*}note")
                if titel_in_note and b == "Ps" and n == "1" and note is not None:
                    # Die italienische Datei legt 64 Psalm-Überschriften (oder ihr Ende) in eine <note>.
                    yield "PSA", int(c), 0, glatt((v.text or "") + (note.text or ""))
                    yield "PSA", int(c), 1, glatt(note.tail or "")
                    continue
                yield BUECHER[OSIS.index(b)], int(c), int(n), glatt(_ohne(v, {"note"}))


def _usfx(pfad, titel_marke):
    """Verse und Psalm-Überschriften (Vers 0). Fußnoten und Zwischenüberschriften der Herausgeber bleiben weg."""
    weg = {"f", "x", "fe", "h", "toc", "id", "ide", "rem", "r", "s", "languageCode"}
    lage = {"b": None, "c": 0, "v": None}
    text, folge = {}, []

    def dazu(t, schluessel=None):
        k = schluessel or (lage["b"], lage["c"], lage["v"])
        if t and k[0] in BUECHER and k[2] is not None:
            if k not in text:
                text[k] = ""
                folge.append(k)
            text[k] += t

    def gehe(e):
        t = e.tag
        if t == "book":
            lage.update(b=e.get("id"), c=0, v=None)
        elif t == "c":
            lage.update(c=int(e.get("id")), v=None)
        elif t == "v":
            lage["v"] = int(re.match(r"\d+", e.get("id")).group())
        elif t == "ve":
            lage["v"] = None
        titel = t == titel_marke or e.get("style") == titel_marke
        if titel_marke == "s2":  # Psalm 119: „Aleph.“ ist ein Buchstabe, keine Überschrift; Psalm 120: Überschrift mit anderer Marke
            titel = titel and lage["c"] != 119 or lage["c"] == 120 and t == "s" and "dos degraus" in "".join(e.itertext())
        if lage["b"] == "PSA" and titel:
            dazu(" " + _ohne(e, weg - {"s"}), ("PSA", lage["c"], 0))
            return
        if t in weg:
            return
        if t in ("p", "q", "b"):
            dazu(" ")
        dazu(e.text)
        for x in e:
            gehe(x)
            dazu(x.tail)

    gehe(ET.parse(pfad).getroot())
    for k in folge:
        if glatt(text[k]):
            yield (*k, glatt(text[k]))


def _ces(pfad):
    for e in ET.parse(pfad).iter("seg"):
        _, b, c, v = e.get("id").split(".")
        yield CES.get(b, b), int(c), int(v), glatt(e.text or "")


def _zefania(pfad):
    for b in ET.parse(pfad).iter("BIBLEBOOK"):
        i = int(b.get("bnumber")) - 1
        if i < 66:
            for c in b.iter("CHAPTER"):
                for v in c.iter("VERS"):
                    yield BUECHER[i], int(c.get("cnumber")), int(v.get("vnumber")), glatt("".join(v.itertext()))


def json_bibel(pfad, buch=None):
    for i, b in enumerate(json.load(open(pfad, encoding="utf-8"))["books"][:66]):
        if buch in (None, BUECHER[i]):
            for c in b["chapters"]:
                for v in c["verses"]:
                    yield BUECHER[i], int(c["chapter"]), int(v["verse"]), glatt(v["text"])


def gemeinsame_zaehlung(ordner):
    return [k[:3] for k in json_bibel(os.path.join(ordner, "KJV.json"))]


def rohverse(ausgabe, ordner):
    pfad = os.path.join(ordner, QUELLEN[ausgabe][0])
    if ausgabe in ("luther1912", "riveduta1927", "gdanska1881"):
        return list(_osis(pfad, ausgabe == "riveduta1927"))
    if ausgabe == "segond1910":
        return list(_ces(pfad))
    if ausgabe == "statenvertaling":
        haggai = list(json_bibel(os.path.join(ordner, "DutSVV.json"), "HAG"))
        roh = [r for r in _zefania(pfad) if r[0] != "HAG"]
        i = next(n for n, r in enumerate(roh) if r[0] == "ZEC")
        return roh[:i] + haggai + roh[i:]
    return list(_usfx(pfad, {"bsb": "d", "arc1911": "s2"}.get(ausgabe, "-")))


# Zweite Nummern im Text der Quelle (= gedruckte Nummer der Ausgabe). Gruppe 1 Kapitel, Gruppe 2 Vers.
NUMMERN = {
    "segond1910": r"\((\d+):(\d+)[ab]?\)?\s?",
    "gdanska1881": r'(?:">)?(?<![\d.])(\d+)\.(\d+)[a-c]?\s',
    "statenvertaling": r"\[\s*\([IV]*\s?[A-Z][A-Za-z ]*(\d+):(\d+)\)\s*",
}
# Verweise der Riveduta auf die Zählung des hebräischen (H) oder griechischen (G) Textes: keine Nummern der Ausgabe, kein Bibeltext.
VERWEISE_IT = r"\s?\(\s*[HG]\d+[-:]\d+[a-c]?\s*\)\s?|\s?Matteo Capitolo \d+"


def einheiten(ausgabe, ordner):
    """[(Buch, Kapitel, Vers, Text)] mit gedruckten Nummern; Vers 0 = eigene Überschrift der Quelle."""
    aus = []
    for b, c, v, t in rohverse(ausgabe, ordner):
        if ausgabe == "riveduta1927":
            t = glatt(re.sub(VERWEISE_IT, " ", t))
        rx = NUMMERN.get(ausgabe)
        if not rx or not re.search(rx, t):
            aus.append((b, c, v, t))
            continue
        teile = re.split(rx, t)
        if teile[0].strip():
            aus.append((b, c, v, teile[0].strip()))
        for i in range(1, len(teile), 3):
            s = teile[i + 2].strip()
            if ausgabe == "statenvertaling":
                s = s.rstrip(" ]")
            if s:
                aus.append((b, int(teile[i]), int(teile[i + 1]), s))
    return aus
