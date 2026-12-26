#!/usr/bin/env python3
"""Macht aus den Bildschirmfotos eines Macs den Ordner, der hochgeladen werden darf.

Das Repo ist öffentlich, also auch jeder Download eines Laufs. Fotos mit „-privat-“ im Namen verlassen den Mac
darum nur verschlüsselt (Verfahren und Leser-Schlüssel wie qa/privat, siehe qa_geheim.py).

Aufruf: fotos_verschluesseln.py <Fotos> <Ausgabe> <App> <Teil> <Leser-Schlüssel>
Ergebnis in <Ausgabe>: offene Fotos und Listen unverändert, private als <App>-privat-<Teil>-<n>.enc (je ein eigenes tar.gz).
<Ausgabe> entsteht erst ganz am Ende. Bei jedem Fehler gibt es sie nicht: dann wird nichts hochgeladen.
"""
import io
import shutil
import sys
import tarfile
from pathlib import Path

import qa_geheim

# GitHub nimmt keine Datei über 100 MB an; Fotos lassen sich kaum weiter verkleinern.
HOECHSTENS = 75_000_000
GRENZE_ENC = 95_000_000


def gruppen(dateien, grenze=HOECHSTENS):
    """Teilt die Dateien der Reihe nach in Gruppen zu höchstens `grenze` Bytes (eine größere Datei steht allein)."""
    gruppe, summe = [], 0
    for datei in dateien:
        groesse = datei.stat().st_size
        if gruppe and summe + groesse > grenze:
            yield gruppe
            gruppe, summe = [], 0
        gruppe.append(datei)
        summe += groesse
    if gruppe:
        yield gruppe


def ist_privat(datei):
    return "-privat-" in datei.name


def verschluesseln(quelle, ziel, app, teil, schluessel):
    quelle, ziel = Path(quelle), Path(ziel)
    if ziel.exists():
        raise SystemExit(f"{ziel} gibt es schon")
    dateien = sorted(d for d in quelle.iterdir() if d.is_file()) if quelle.is_dir() else []
    entwurf = ziel.with_name(ziel.name + "-entwurf")
    entwurf.mkdir()
    for nummer, gruppe in enumerate(gruppen([d for d in dateien if ist_privat(d)]), 1):
        puffer = io.BytesIO()
        with tarfile.open(fileobj=puffer, mode="w:gz") as tar:
            for datei in gruppe:
                tar.add(datei, arcname=datei.name)
        geheim = qa_geheim.encrypt(Path(schluessel).read_text(), puffer.getvalue())
        if len(geheim) > GRENZE_ENC:
            raise SystemExit(f"Teil {nummer} ist zu groß: {len(geheim)} Bytes")
        aus = entwurf / f"{app}-privat-{teil}-{nummer}.enc"
        aus.write_bytes(geheim)
        print(f"{aus.name}: {len(gruppe)} Fotos, {len(geheim)} Bytes")
    for datei in dateien:
        if not ist_privat(datei):
            shutil.copy2(datei, entwurf / datei.name)
    pruefen(entwurf)
    entwurf.rename(ziel)


def pruefen(ordner):
    """Letzte Sperre: Was „-privat-“ heißt, muss verschlüsselt sein."""
    for datei in Path(ordner).rglob("*"):
        if not datei.is_file() or not ist_privat(datei):
            continue
        with datei.open("rb") as f:
            if datei.suffix != ".enc" or f.read(4) != qa_geheim.MAGIC:
                raise SystemExit(f"Unverschlüsselt: {datei.name}")


if __name__ == "__main__":
    if len(sys.argv) != 6:
        sys.exit(__doc__)
    verschluesseln(*sys.argv[1:])
