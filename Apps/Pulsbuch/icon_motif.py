"""App-Symbol-Motiv für TensiNote: der Strich der App. Dunkel = morgens, blaugrau = abends, beide zwischen den zwei gepunkteten Ziel-Linien.
Ersetzt seit 25.12.2026 „zwei Messpunkte“: Symbol und App zeigen jetzt dasselbe Zeichen."""


def draw(d, S, W):
    morning = (55, 65, 81, 255)      # Praxis.data #374151
    evening = (116, 137, 168, 255)   # Praxis.dusk #7489A8
    goal = (126, 136, 152, 255)      # Praxis.goal #7E8898
    for y in (262, 762):
        for x in range(152, 873, 60):
            d.ellipse((x - 13, y - 13, x + 13, y + 13), fill=goal)
    d.rounded_rectangle((322, 306, 474, 806), radius=76, fill=morning)
    d.rounded_rectangle((550, 338, 702, 838), radius=76, fill=evening)
