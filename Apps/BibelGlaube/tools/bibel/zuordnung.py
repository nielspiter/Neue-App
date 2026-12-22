#!/usr/bin/env python3
"""Ordnet die gedruckten Verse jeder Ausgabe der gemeinsamen Zählung zu (englische Zählung, 31.102 Verse).

Die Reihenfolge der Verse ist in allen Ausgaben gleich, nur die Grenzen zwischen ihnen liegen an wenigen Stellen anders. Deshalb
genügt es, genau diese Stellen zu nennen; alles andere ergibt sich durch Abzählen. Geht das Abzählen nicht auf, bricht der Lauf ab.
"""
import re

# Ein gedruckter Vers umfasst mehrere der gemeinsamen Zählung: teilen vor diesen Worten; alle Teile behalten die gedruckte Nummer.
TEILEN = {
    "luther1912": {("ISA", 64, 1): ["wie ein heißes Wasser"], ("ACT", 19, 40): ["Und da er solches gesagt"],
                   ("2CO", 13, 12): ["Es grüßen euch"]},
    "segond1910": {("PSA", 13, 6): ["Je chante à l`Éternel"]},
    "rv1909": {("1CH", 1, 30): ["Jetur, Naphis"], ("1CH", 21, 15): [], ("2CH", 33, 10): ["por lo cual Jehová trajo"],
               ("2CO", 13, 12): ["Todos los santos"]},
    "riveduta1927": {("JOB", 2, 7): ["e Giobbe prese un coccio"]},
    "statenvertaling": {("PSA", 13, 6): ["ik zal den HEERE zingen"], ("2CO", 13, 12): ["U groeten al"]},
    "gdanska1881": {("2KI", 2, 13): ["A tak wziąwszy płaszcz"], ("PSA", 13, 6): ["będę śpiewał Panu"], ("PSA", 16, 2): ["Rzecz, duszo moja"],
                    ("PSA", 66, 2): ["Śpiewajcież psalmy"], ("JER", 29, 30): ["Poślij do wszystkich"], ("ACT", 19, 40): ["A to powiedziawszy"],
                    ("2CO", 11, 32): ["alem oknem"], ("2CO", 13, 11): ["Pozdrówcie jedni"], ("GAL", 1, 23): ["I chwalili Boga"]},
}

# Die Quelldatei erlaubt je Kapitel höchstens so viele Verse wie die englische Zählung und hängt überzählige gedruckte Verse ohne
# Nummer an den letzten an. Sie werden hier wieder getrennt und fortlaufend weitergezählt. Dieselbe Eigenheit belegt die
# niederländische Datei: Dort stehen die fehlenden Nummern im Text („[ (Job 39:31) …“).
WEITERZAEHLEN = {
    "rv1909": {("NUM", 13, 33): ["También vimos allí gigantes"], ("NUM", 30, 16): ["Estas son las ordenanzas"],
               ("JDG", 14, 20): ["Y la mujer de Samsón"], ("1SA", 24, 22): ["Entonces David juró"], ("1KI", 22, 53): ["Porque sirvió á Baal"],
               ("1CH", 21, 30): ["Mas David no pudo ir"],
               ("JOB", 39, 30): ["Ella habita", "Desde allí acecha", "Sus pollos", "A más de eso", "¿Es sabiduría", "Y respondió Job",
                                 "He aquí que yo soy vil", "Una vez hablé"],
               ("HOS", 12, 14): ["Enojado ha Ephraim"], ("JON", 2, 10): ["Y mandó Jehová al pez"]},
    "arc1911": {("1KI", 22, 53): ["E serviu a Baal"]},
}

# Umgekehrt: Vers der gemeinsamen Zählung, der aus mehreren gedruckten Versen (oder Teilen davon) besteht, mit deren Anzahl.
ZUSAMMEN = {
    "luther1912": {("1SA", 20, 42): 2, ("1KI", 22, 43): 2, ("2KI", 15, 38): 2, ("3JN", 1, 14): 2, ("REV", 12, 17): 2},
    "segond1910": {("1SA", 20, 42): 2, ("1KI", 22, 43): 2, ("MRK", 9, 50): 2, ("MRK", 10, 52): 2, ("3JN", 1, 14): 2},
    "rv1909": {("JDG", 14, 18): 2, ("1KI", 22, 43): 2, ("1CH", 1, 32): 2, ("1CH", 21, 15): 2},
    "riveduta1927": {("JOB", 2, 9): 2},
    "arc1911": {("1KI", 22, 43): 2, ("3JN", 1, 14): 2, ("REV", 12, 17): 2},
    "statenvertaling": {("1SA", 20, 42): 2, ("1KI", 22, 43): 2, ("NEH", 7, 73): 2, ("JHN", 1, 38): 2, ("ROM", 7, 25): 2,
                        ("3JN", 1, 14): 2, ("REV", 12, 17): 2},
    "gdanska1881": {("LEV", 16, 34): 2, ("LEV", 24, 23): 2, ("1SA", 20, 42): 2, ("1KI", 22, 43): 2, ("2KI", 2, 14): 2, ("ECC", 8, 1): 2,
                    ("3JN", 1, 14): 2, ("REV", 12, 17): 2},
}

# Diese Verse lässt die Berean Standard Bible selbst weg (jüngere Handschriften).
FEHLT = {"bsb": {("MAT", 17, 21), ("MAT", 18, 11), ("MAT", 23, 14), ("MRK", 7, 16), ("MRK", 9, 44), ("MRK", 9, 46), ("MRK", 11, 26),
                 ("MRK", 15, 28), ("LUK", 17, 36), ("LUK", 23, 17), ("JHN", 5, 4), ("ACT", 8, 37), ("ACT", 15, 34), ("ACT", 24, 7),
                 ("ACT", 28, 29), ("ROM", 16, 24)}}


def zerteilt(ausgabe, einheiten):
    """Einheiten nach TEILEN und WEITERZAEHLEN: [(Buch, Kapitel, Vers, Text)]."""
    aus = []
    for b, c, v, t in einheiten:
        weiter = WEITERZAEHLEN.get(ausgabe, {}).get((b, c, v))
        worte = weiter or TEILEN.get(ausgabe, {}).get((b, c, v)) or []
        nummer = v
        for w in worte:
            if t.count(w) != 1:
                raise SystemExit(f"{ausgabe} {b} {c},{v}: „{w}“ steht {t.count(w)}-mal im Vers")
            i = t.index(w)
            aus.append((b, c, nummer, t[:i].strip()))
            t = t[i:].strip()
            nummer += 1 if weiter else 0
        aus.append((b, c, nummer, t))
    return aus


def zuordnen(ausgabe, einheiten, gemeinsam):
    """{Schlüssel: [(Kapitel, Vers, Text), …]} und {Psalm: [(Vers, Text), …]} für Überschriften, die die Ausgabe als eigene Verse führt."""
    einheiten = zerteilt(ausgabe, einheiten)
    ergebnis, titel = {}, {}
    gruppe = lambda b, c: (b, c) if b == "PSA" else (b, 0)
    quelle, ziel = {}, {}
    for b, c, v, t in einheiten:
        if v == 0:
            titel.setdefault(c, []).append((0, t))
        else:
            quelle.setdefault(gruppe(b, c), []).append((c, v, t))
    for b, c, v in gemeinsam:
        if (b, c, v) not in FEHLT.get(ausgabe, ()):
            ziel.setdefault(gruppe(b, c), []).append((b, c, v))
    for g, schluessel in ziel.items():
        liste = quelle[g]
        braucht = sum(ZUSAMMEN.get(ausgabe, {}).get(k, 1) for k in schluessel)
        ueber = len(liste) - braucht
        if ueber and not (g[0] == "PSA" and ueber in (1, 2)):
            raise SystemExit(f"{ausgabe} {g}: {len(liste)} gedruckte Verse, gebraucht {braucht}")
        if ueber:
            titel[g[1]] = [(v, t) for _, v, t in liste[:ueber]]
        i = ueber
        for k in schluessel:
            n = ZUSAMMEN.get(ausgabe, {}).get(k, 1)
            ergebnis[k] = liste[i:i + n]
            i += n
    return ergebnis, titel


# ---- Psalm-Überschriften, die in der Quelle ohne eigene Nummer am Anfang des ersten Verses stehen
KENNWORT = {
    "luther1912": r"psalm|unterweisung|\blied\b|loblied|gebet davids|gebet mose|gebet des|kleinod|von den söhnen|^ein lob|^des salomo\.|^davids\.$",
    "segond1910": r"psaume|chef des chantres|^cantique|hymne de david|^de david|^de salomon|prière de|^louange\.|^des fils de",
    "gdanska1881": r"psalm|śpiewakowi|pieśń|modlitwa|^salomonowi\.",
    "statenvertaling": r"psalm|opperzangmeester|\blied\b|gebed van|onderwijzing|gouden kleinood|^voor salomo\.|^een lofzang",
    "riveduta1927": r"^salmo|capo de[i’\x92] ?musici|^canto|^canzone|^preghiera|^cantico|^di davide|^di salomone|^inno di|^de[i’\x92]\.? ?figliuoli"
                    r"|^shiggaion|^[“\"]|^inno nuziale|^su:? [“\"]|^su sheminith|^sopra|^sulla? |^per strumenti|^per jeduthun|^secondo jeduthun"
                    r"|^per far ricordare|^per voci|^mestamente|^da cantarsi",
}
ANFANG = {  # der erste Satz des Psalms sieht selbst wie eine Überschrift aus oder ist nicht durch Punkt getrennt
    ("luther1912", 7): "Auf dich, HERR", ("luther1912", 18): "Herzlich lieb", ("luther1912", 22): "Mein Gott, mein Gott",
    ("luther1912", 87): "Sie ist fest", ("luther1912", 98): "Singet", ("segond1910", 98): "Chantez", ("segond1910", 123): "Je lève mes yeux",
    ("gdanska1881", 98): "Śpiewajcie", ("statenvertaling", 98): "Zingt", ("riveduta1927", 98): "Cantate", ("riveduta1927", 143): "O Eterno",
    ("riveduta1927", 56): "Abbi", ("riveduta1927", 70): "Affrettati", ("rv1909", 54): "OH Dios",
}


def ueberschrift(ausgabe, psalm, t):
    """(Überschrift, Rest) – gekürzt wird nichts, nur getrennt."""
    if (ausgabe, psalm) in ANFANG:
        i = t.index(ANFANG[ausgabe, psalm])
        return t[:i].strip(), t[i:]
    if ausgabe == "rv1909":  # der Psalm selbst beginnt mit einem groß gedruckten Wort
        m = [x for x in re.finditer(r"[¡¿(]*\b(?:A )?[A-ZÁÉÍÓÚÑ]{2,}\b", t) if x.start() > 0]
        return (t[:m[0].start()].strip(), t[m[0].start():].strip()) if m else ("", t)
    if "}" in t:
        i = t.index("}") + 1
        return t[:i].strip(), t[i:].strip()
    saetze, i = re.split(r"(?<=[.!?])\s+", t), 0
    while i < len(saetze) - 1 and re.search(KENNWORT[ausgabe], saetze[i].lower()):
        i += 1
    return " ".join(saetze[:i]), " ".join(saetze[i:])
