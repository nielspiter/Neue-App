#!/usr/bin/env python3
"""Erzeugt Resources/Bibel/*.txt neu aus den acht Quelldateien.

    python3 -I tools/bibel/erzeugen.py <Ordner mit den Quelldateien> [<Zielordner>]

Es gibt je Ausgabe genau eine Textquelle; nichts wird aus früheren Fassungen übernommen, nichts verglichen und „verbessert“.
Verändert werden nur die in `marken()` genannten Zeichen; `pruefen.py` rechnet das unabhängig nach.
"""
import collections, os, pathlib, re, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import quellen, zuordnung

# Einzelne Zeichenfehler der Quelldateien, jeder mit Stelle (gemeinsame Zählung).
ZEICHENFEHLER = {
    "luther1912": {("PSA", 119, 105): ("meine Fußes", "meines Fußes")},
    "arc1911": {("NUM", 5, 3): ("o[o?] homem", "o homem")},
    "gdanska1881": {("1CH", 6, 9): ("spłodzi×", "spłodził"), ("1CH", 12, 37): ("orężemwojennym", "orężem wojennym"),
                    ("ISA", 7, 15): ("dobre. -", "dobre."),
                    ("NUM", 13, 23): ("Gałą˙", "gałąź"), ("JDG", 9, 48): ("Gałą˙", "gałąź"), ("JDG", 9, 49): ("Gałą˙", "gałąź"),
                    ("JOB", 18, 16): ("Gałą˙", "gałąź"), ("ISA", 9, 14): ("Gałą˙", "gałąź"), ("ISA", 19, 15): ("Gałą˙", "gałąź"),
                    ("DAN", 4, 21): ("Gałą˙", "gałąź"), ("MAT", 24, 32): ("Gałą˙", "gałąź"), ("MRK", 13, 28): ("Gałą˙", "gałąź"),
                    ("LEV", 25, 5): ("będziesz_żął", "będziesz żął"), ("DEU", 24, 19): ("Gdybyś_żął", "Gdybyś żął"),
                    ("ECC", 11, 4): ("będzie_żął", "będzie żął"), ("MIC", 6, 15): ("będziesz_żął", "będziesz żął"),
                    ("REV", 14, 15): ("abyś_żął", "abyś żął"), ("1CH", 15, 28): ("PaOskiego", "Pańskiego"), ("HAG", 1, 8): ("mówiPan", "mówi Pan"), ("1CH", 25, 23): ("Szesnasty naChananijasza", "Szesnasty na Chananijasza"),
                    ("2KI", 23, 19): ("byÜi", "byli"), ("1CH", 8, 13): ("narodíw", "narodów"), ("1CH", 29, 7): ("talentíw", "talentów"),
                    ("PSA", 18, 34): ("Çwiczy", "Ćwiczy"), ("JER", 6, 8): ("Çwicz", "Ćwicz"), ("PRO", 1, 15): ("mójâ", "mój"),
                    ("PRO", 4, 12): ("sií", "się"), ("PRO", 4, 19): ("sií", "się")},
}

# Die französische Datei ist eine Abschrift mit Tippfehlern („aua“, „ouvent“, fehlende Bindestriche, falsche Endungen). Jede Verbesserung steht
# einzeln in dieser Liste, belegt durch eine zweite Abschrift derselben Ausgabe (eBible fraLSG): Buch, Kapitel, Vers, Quelle, verbessert, Art.
def korrekturen():
    liste = {}
    for z in (pathlib.Path(__file__).resolve().parent / "segond_korrekturen.tsv").read_text(encoding="utf-8").splitlines()[1:]:
        b, c, v, alt, neu, _ = z.split("\t")
        liste.setdefault((b, int(c), int(v)), []).append((alt, neu))
    return liste


KORREKTUREN = korrekturen()


def _paare(t, auf, zu):
    """Gerade Anführungszeichen in die der Sprache: nach Leerzeichen oder Klammer öffnend, sonst schließend."""
    r = ""
    for i, ch in enumerate(t):
        r += (auf if i == 0 or t[i - 1] in " (" + auf else zu) if ch == '"' else ch
    return r


def marken(ausgabe, t):
    """Zeichen, die keine Wörter sind."""
    t = t.replace("\x92", "’").replace("\x91", "‘").replace("`", "’")
    if ausgabe == "luther1912":
        t = re.sub(r"(?<!\w)'([^']+)'(?!\w)", r"‚\1‘", t)
        t = _paare(t, "„", "“")
    if ausgabe == "riveduta1927":
        t = _paare(t.replace("}", ""), "“", "”")
    if ausgabe == "gdanska1881":
        t = _paare(t, "„", "”")
    if ausgabe == "segond1910":
        t = _paare(t, "“", "”")
        t = re.sub(r"oe(?=u|il)", "œ", re.sub(r"Oe(?=u|il)", "Œ", t))
    t = t.replace("'", "’")
    # doppelte oder widersprüchliche Satzzeichen: das stärkere bleibt
    t = re.sub(r",(?=[,;](?!\.))|(?<=[?!]),(?=$)|,(?=\.$)|(?<=[?!])\.(?=$)|\.(?=;)|(?<=;)\?$", "", t)
    # Striche: In der französischen Datei sind sie nach einem Satzende das Absatzzeichen des Drucks und entfallen, sonst Gedankenstriche.
    if ausgabe == "segond1910":
        t = re.sub(r"(?:^|(?<=[.!?:;,] ))-(?=[ A-ZÀ-Þ]|$)", "", t)
        t = re.sub(r"(?:^|(?<= ))-(?=\w)", "– ", t)
        t = re.sub(r"(?<=\w) ?-(?=[ ,;]|$)", " –", t)
    if ausgabe == "luther1912":
        t = t.replace("Nebajoth, -Kedar", "Nebajoth, Kedar").replace(",-der", ", – der")
        t = re.sub(r"(?<=\s)-(?=[\s,]|$)", "–", t)
    t = re.sub(r"(?<=[\w.])\((?=\w)", " (", re.sub(r"\)(?=\w)", ") ", t))
    t = re.sub(r"([,;:!?.])(?=[^\W\d_])", r"\1 ", t)
    t = re.sub(r"\s+([,;?)]|\.(?!\.))", r"\1", t)
    return quellen.glatt(t)


def spanische_anfaenge(texte):
    """Die Quelle druckt das erste Wort vieler Abschnitte als Zierde groß („EN el principio“). Eigennamen erkennt der Lauf daran, dass
    das Wort im übrigen Text großgeschrieben vorkommt und klein nicht."""
    gross_ = "A-ZÁÉÍÓÚÑÜ"
    klein, gross = collections.Counter(), collections.Counter()
    for t in texte.values():
        klein.update(re.findall(r"\b[a-záéíóúñü]{2,}\b", t))
        gross.update(re.findall(rf"\b[{gross_}][a-záéíóúñü]+\b", t))
    muster = re.compile(rf"^([¡¿(«]*)((?:[YOEAÁÉÓ]|Y [ÁA]) )?([{gross_}]{{2,}}(?: [{gross_}]{{2,}})*)(?![\w])")
    aus = {}
    for k, t in texte.items():
        m = muster.match(t)
        if m and m[3] != "JAH":
            worte = []
            for i, w in enumerate(m[3].split(" ")):
                name = gross[w.capitalize()] > 0 and klein[w.lower()] == 0 and w not in ("MOSTRÓME", "TORNÉME")
                worte.append(w.capitalize() if name or w in ("DIOS", "SEÑOR", "ACHAB") or (i == 0 and not m[2]) else w.lower())
            t = m[1] + (m[2] or "").replace(" Á", " á").replace(" A", " a") + " ".join(worte) + t[m.end():]
        aus[k] = t
    return aus


def baue(ausgabe, ordner, gemeinsam):
    """[(Schlüssel, Text, gedruckte Nummer, weitere gedruckte Nummern)] und {Psalm: Überschrift}."""
    verse, titel = zuordnung.zuordnen(ausgabe, quellen.einheiten(ausgabe, ordner), gemeinsam)
    koepfe = {p: " ".join(t for _, t in v) for p, v in titel.items()}
    texte, nummern = {}, {}
    koepfe = {p: marken(ausgabe, t) for p, t in koepfe.items()}
    for k, teile in verse.items():
        t = " ".join(x for _, _, x in teile)
        if k[0] == "PSA" and k[2] == 1 and k[1] not in koepfe and k[1] in MIT_KOPF:
            kopf, t = zuordnung.ueberschrift(ausgabe, k[1], t)
            if kopf:
                koepfe[k[1]] = marken(ausgabe, kopf)
        if k in ZEICHENFEHLER.get(ausgabe, {}):
            alt, neu = ZEICHENFEHLER[ausgabe][k]
            if t.count(alt) != 1:
                raise SystemExit(f"{ausgabe} {k}: Zeichenfehler „{alt}“ nicht gefunden")
            t = t.replace(alt, neu)
        texte[k] = marken(ausgabe, t)
        alle = [(c, v) for c, v, _ in teile]
        eigene = [n for n in alle if n == k[1:]] or [n for n in alle if n[0] == k[1]] or alle
        nummern[k] = (eigene[0], [n for n in dict.fromkeys(alle) if n != eigene[0]])
    if ausgabe == "segond1910":
        for k, liste in KORREKTUREN.items():
            ort, stelle = (koepfe, k[1]) if k[2] == 0 else (texte, k)
            for alt, neu in liste:
                if ort[stelle].count(alt) != 1:
                    raise SystemExit(f"segond1910 {k}: „{alt}“ steht {ort[stelle].count(alt)}-mal im Vers")
                ort[stelle] = ort[stelle].replace(alt, neu)
    if ausgabe == "rv1909":
        texte = spanische_anfaenge(texte)
    return [(k, texte[k], *nummern[k]) for k in gemeinsam if k in texte], koepfe


# 116 Psalmen haben eine Überschrift; so zählt auch die Berean Standard Bible sie einzeln aus.
OHNE_KOPF = {1, 2, 10, 33, 43, 71, 91, 93, 94, 95, 96, 97, 99, 104, 105, 106, 107, 111, 112, 113, 114, 115, 116, 117, 118, 119, 135, 136, 137,
             146, 147, 148, 149, 150}
MIT_KOPF = set(range(1, 151)) - OHNE_KOPF


def main():
    ordner = sys.argv[1]
    ziel = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else pathlib.Path(__file__).resolve().parents[2] / "Resources/Bibel"
    quellen.pruefe_dateien(ordner)
    gemeinsam = quellen.gemeinsame_zaehlung(ordner)
    bereiche = []
    for ausgabe in quellen.QUELLEN:
        verse, koepfe = baue(ausgabe, ordner, gemeinsam)
        zeilen, lauf = [], None
        for (b, c, v), t, (lc, lv), weitere in verse:
            assert t and "\t" not in t and "\n" not in t
            if b == "PSA" and v == 1 and c in koepfe:
                zeilen.append(f"{b}\t{c}\t0\t{koepfe[c]}")
            zeilen.append(f"{b}\t{c}\t{v}\t{t}")
            if (lc, lv) == (c, v):
                lauf = None
            elif lauf and lauf[1:3] == [b, c] and lauf[4] == v - 1 and lauf[5] == lc and lauf[6] + v - lauf[3] == lv:
                lauf[4] = v
            else:
                lauf = [ausgabe, b, c, v, v, lc, lv]
                bereiche.append(lauf)
            for n in weitere:
                bereiche.append([ausgabe, b, c, v, f"{n[0]}:{n[1]}"])
        (ziel / f"{ausgabe}.txt").write_text("\n".join(zeilen) + "\n", encoding="utf-8")
        print(ausgabe, len(verse), "Verse,", len(koepfe), "Überschriften")
    (ziel / "stellen.txt").write_text("\n".join("\t".join(map(str, z)) for z in bereiche) + "\n", encoding="utf-8")
    print(len(bereiche), "Zeilen in stellen.txt")


if __name__ == "__main__":
    main()
