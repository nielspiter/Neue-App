"""App-Symbol-Motiv für TensiNote: zwei Messpunkte (morgens gefüllt, abends offen) auf einer feinen Linie.
Name und Symbol: Abstimmung Claude + Astra, 23.12.2026 (docs/qualitaet/gegenlesen/frage-name-pulsbuch-2.md)."""


def draw(d, S, W):
    ink = (31, 41, 55, 255)          # Dunkelgrau #1F2937
    bg = (238, 240, 243, 255)
    # feine Zeitlinie durch die Mitte
    d.rounded_rectangle((200, 500, 824, 524), radius=12, fill=ink)
    # morgens: gefüllter Punkt auf der Linie
    d.ellipse((290, 422, 470, 602), fill=ink)
    # abends: offener Ring auf der Linie (Inneres freigestellt, damit die Linie dort unterbrochen ist)
    d.ellipse((554, 422, 734, 602), fill=ink)
    d.ellipse((592, 460, 696, 564), fill=bg)
