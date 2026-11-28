"""Hilfen für den App-Store-Connect-Schlüssel (ohne Zusatzpakete)."""
import re


def clean_p8(raw):
    """Baut den Schlüssel sauber neu auf, auch wenn beim Einfügen Zeilenumbrüche,
    Leerzeichen oder typografische Zeichen verrutscht sind. Gibt nie den Inhalt aus."""
    raw = raw.replace("\\n", "\n").replace("\u2010", "-").replace("\u2013", "-").replace("\u2014", "-")
    m = re.search(r"-+\s*BEGIN[A-Z ]*PRIVATE KEY\s*-+(.*?)-+\s*END[A-Z ]*PRIVATE KEY\s*-+", raw, re.S)
    body = m.group(1) if m else raw
    body = re.sub(r"[^A-Za-z0-9+/=]", "", body)
    lines = [body[i:i + 64] for i in range(0, len(body), 64)]
    return "-----BEGIN PRIVATE KEY-----\n" + "\n".join(lines) + "\n-----END PRIVATE KEY-----\n"


def describe_p8(raw):
    return (f"Länge {len(raw)} Zeichen, {raw.count(chr(10)) + 1} Zeilen, "
            f"BEGIN-Zeile {'ja' if 'BEGIN' in raw else 'nein'}, END-Zeile {'ja' if 'END' in raw else 'nein'}")
