# Auftrag Zweitbewerter (Unter-Agent ohne Vorwissen) – Heimtunnel

Für einen Unter-Agenten, der unsere Wahl NICHT kennt. Ihm nur diesen Text und die Bilder geben (nicht bewertung.md, nicht vpn-entwuerfe.json):
`docs/qualitaet/gegenlesen/eingabe/design-vpn/vpn-1.jpg … vpn-7.jpg, vpn-stile.jpg, vpn-grau-1.jpg, vpn-grau-2.jpg` (Read-Werkzeug zeigt Bilder an).
Ergebnis nach `Apps/Heimtunnel/entwuerfe/bewertung-zweiter.md`; danach Mittelwerte in `quellen/bewertung_daten.py` (Feld `zweit`) eintragen und
`python3 quellen/bauen.py` neu laufen lassen. Zuordnung der Buchstaben A–E zu unseren Variantennummern steht in `quellen/blind.json`.

---
Du bewertest Bildschirm-Entwürfe einer iPhone-App, ohne Vorwissen. App „Heimtunnel“: VPN zur eigenen FRITZ!Box / zum eigenen Router (kein Server-Abo,
kein Konto, Einmalkauf 9,99 €). Hauptaufgabe: im fremden WLAN mit einem Tipp nach Hause tunneln; Auto-Schutz; WLAN-Prüfung in Worten; Tagebuch nur auf dem Gerät.
Marktführer der Branche ist eine große Abo-VPN-App (Zustand oben, runder Knopf „Schnell verbinden“, Länder-Blatt).

Tafeln vpn-1 … vpn-7: je Bildschirm 5 Varianten A–E (Start, WLAN-Prüfung, Meine Zuhause, Einrichten, Tagebuch, Profil, Bezahlseite).
Eine Variante je Tafel zeichnet den Marktführer nach – erkenne sie; sie darf nie Platz 1 werden.
1. Jede Variante 1–5 Punkte: A Hauptaufgabe schnell (25 %), B lesbar im Einsatz (20 %), C ehrlich (15 %), D vertrauter Ablauf (10 %),
   E eigenständig/kein KI-Standard-Look (20 %), F baubar, 8 Sprachen, große Schrift (10 %); gewichtete Summe; Tabelle je Tafel.
2. Dein Platz 1 je Bildschirm + 2 Verbesserungen.
3. vpn-stile (Stil 1–5): je „wirkt wie KI-Standard (vibe-coded)“ oder „wie von einer Design-Agentur“, Rangfolge.
4. vpn-grau-1/-2: Hält ein normaler Nutzer „rechts“ für dieselbe App, eine Kopie oder eine klar andere App?
5. Einwände hoch/mittel/niedrig. Deutsch, knapp.
