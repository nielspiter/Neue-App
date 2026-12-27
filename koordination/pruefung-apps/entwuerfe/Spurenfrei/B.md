# Entwurf B „Beleg“ – Prüfbericht als Kassenbon (mutig)
Idee: Jede Prüfung druckt einen Bon aus einem Schlitz. Die gelesene Liste steht in Monoschrift, Treffer mit rotem Textmarker.
Farben: Grund kühlgrau #EBEFF3, Papier #FFFFFF, Text #15191E / #59626D / #8E97A2, Punktlinie #C3CAD2, Druckschlitz #1D242C,
Akzent Petrol #0C5872 (Hauptknopf, Links, Menüleiste), Treffer #CC1F2F + Marker rgba(214,31,47,.30), Kein Treffer #586A7E.
Schrift: SF Pro (Urteil 34/38 Heavy −0,8; Satz Start 27/32 Bold; Produkt 15), SF Mono (Liste 14,5/26; Kopf/Leisten 12–13; Fuß 11,5/17).
Im Bild Inter/JetBrains Mono als Ersatz.
Abstände: Papier 18 vom Rand, innen 22/20, Zackenkante 7 hoch, 12 Schritt; Punktlinie 1,5 dotted, 14 Abstand; Knopf 56, Radius 14, Rand 16.
Markenzeichen: Treffer = Marker-Fläche rgba(214,31,47,.30) + 3-pt-Unterstrich #CC1F2F (Ecken 2/5/3/6, wie Textmarker), Wort Bold.
Spur bei schwerer Allergie: keine Fläche, 1,6 pt gestrichelter roter Rahmen. Darunter Bon-Zeilen „Grund ····· enthalten/Spur · schwer“ in Rot.
Kein Treffer: gleiche Bonform, Urteil #586A7E, Zeilen „Gelesen ··· 8 Zutaten“, „Erdnüsse, Nüsse, Sesam, Kiwi ··· 0“,
Hinweis als Stempel: 2 pt gestrichelt #586A7E, Radius 10, −1,5° gedreht, „Kein Versprechen – im Zweifel nachfragen“.
Start: weiße Karte mit Sucher (208 hoch) + einziger Hauptknopf „Zutatenliste prüfen“ darin, darunter „Guthaben: 3 Prüfungen gratis“ (Mono);
drei Felder Speisekarte / Gericht erfragen / Notfall-Karte; „Letzter Beleg“ als Bon-Abriss mit Marker.
Allergie-Karte: weiße Karte, Nummern 01–04 in Mono, Allergene 36/40 Heavy, Punktlinien; Sprachen als Kapseln.
Fällt weg: Violett, rote Füllkästen, Sternchen-Punkte, Wiederholung (Urteil steht 1×, Treffer 1× im Text + 1× Bon-Zeile mit Grund), weißer Vollflächen-Grund.
Kern PhotoCore: Theme.accent Petrol, Theme.backdrop kühlgrau. Monoschrift nur in App-Ansichten (Theme.fontDesign bleibt .default,
weil der Kern nur eine Schriftart kennt). Menüleiste/Bezahlseite auf grauem Grund prüfen; falls TabShell weiß erzwingt: Kern-Wunsch melden.
Zackenkante als eigene Shape in der App (kein Kern). Teilen-Knopf exportiert den Bon als Bild: App-Funktion.
