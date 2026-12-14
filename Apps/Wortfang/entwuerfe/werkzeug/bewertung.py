# Punkte Claude (App-Chat) je Variante: A B C D E F (1–5). Gewichte A25 B20 C15 D10 E20 F10; Summe = Σ Punkte×Gewicht / 5 (max. 100).
G = dict(A=25, B=20, C=15, D=10, E=20, F=10)
CLAUDE = {
 "heute":   [(4,4,2,5,1,4), (5,4,5,4,5,4), (5,4,4,3,4,4), (4,4,4,3,4,3), (4,4,4,3,4,4)],
 "runde":   [(4,4,2,5,1,4), (5,4,5,4,5,4), (4,4,4,5,3,4), (5,5,4,3,4,5), (4,4,4,4,4,4)],
 "fangen":  [(3,4,2,5,1,4), (5,4,5,4,5,4), (5,3,4,3,5,3), (4,4,5,3,4,4), (4,4,5,3,4,4)],
 "szenen":  [(3,4,3,5,1,4), (5,4,4,4,5,4), (4,4,4,3,4,3), (4,5,4,4,3,5), (4,4,4,3,4,4)],
 "woerter": [(4,4,3,5,1,4), (5,4,5,4,5,4), (4,4,4,3,4,4), (3,3,4,3,4,3), (4,4,3,3,4,3)],
 "ich":     [(3,4,3,5,1,4), (5,4,5,4,5,4), (4,5,4,5,2,5), (4,4,4,3,4,3), (4,4,4,4,4,4)],
 "bezahl":  [(4,4,2,5,1,4), (5,4,5,4,5,4), (4,4,5,4,3,4), (4,5,5,3,4,5), (4,4,4,3,4,4)],
}
def summe(p):
    return round(sum(x * w for x, w in zip(p, G.values())) / 5, 1)
# Abstand Platz 1 ↔ Marktführer (Aufbau a–f), Begründung je Punkt
AUFBAU = {
 "heute":   dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="anders"),
 "runde":   dict(a="anders", b="gleich", c="anders", d="gleich", e="anders", f="gleich"),
 "fangen":  dict(a="anders", b="anders", c="anders", d="gleich", e="anders", f="anders"),
 "szenen":  dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="anders"),
 "woerter": dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="gleich"),
 "ich":     dict(a="anders", b="anders", c="anders", d="gleich", e="anders", f="anders"),
 "bezahl":  dict(a="anders", b="anders", c="anders", d="gleich", e="anders", f="gleich"),
}
SICHTBAR = {
 "Farbwelt": "anders (Kühlgrau, Tinte, Prägeband-Blau und -Rot statt Weiß mit kräftigem Grün)",
 "Schrift": "anders (Bebas Neue als geprägte Schmalschrift + Host Grotesk statt runder fetter Grotesk)",
 "Formen": "anders (3-px-Ecken, 2-px-Tinte-Linien, Bandstreifen mit schrägem Anschnitt statt runder Knöpfe mit Unterkante)",
 "Symbole": "anders (eigene Strich-Symbole: Tageskarte, Bildrahmen, Sucher-Ecken, Wortkasten, Ausweis; kein Haus/Schild/Truhe)",
 "Startanordnung": "anders (Tagesrunde-Block + Merktreppe + Foto-Szenen + Reise-Streifen statt Lernpfad aus Stationen)",
 "Wortwahl": "anders (Tagesrunde, Fangen, Szenen, Stufe, fällig, Voll statt Lektion, XP, Liga, Edelsteine, Energie)",
}
MARKENZEICHEN = [
 "Merktreppe als Fortschrittsbild: fünf nach rechts ansteigende Stufen (1–3–7–14–30 Tage), auf jeder ein Prägeband mit der Wortzahl; oben angekommen sitzt das Wort – statt Pfad, Ring oder Balken",
 "Eigene Foto-Szenen auf dem Start („Meine Küche“, „Bar Centrale“) mit Wort-Etiketten an den Dingen, dazu der Reise-Streifen „Bologna · 12.04.2027 · noch 119 Tage“",
]
