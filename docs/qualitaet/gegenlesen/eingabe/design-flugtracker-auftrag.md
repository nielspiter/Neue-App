# Flug-Tracker „Startbahn“: eigene Entwürfe von Astra und Bewertung (SOLL.md Nachträge 17:45 und 18:35)

Beigelegt: Soll der App (`design-flugtracker-soll.md`), je Bildschirm die Nachzeichnung des Marktführers Flighty (`marktfuehrer-1..6.jpg`,
wird nie gebaut) und Claudes Platz-1-Entwurf im Grundstil „Bordkarte“ (`claude-1..6.jpg`).
Bildschirme: 1 Start „Ihre Flüge“ · 2 Flug hinzufügen (≤ 3 Tipps) · 3 Flug-Detail (geplant/erwartet, Gate, Sitz, Zubringer-Flugzeug) ·
4 Fluggastrechte EU 261 (Betrag, Gründe, Frist, Schreiben) · 5 Logbuch (Flüge, km, Stunden, Liste, Export) · 6 Bezahlseite (Gratis/Plus, Jahr 19,99 €, Monat 2,99 €).
Menüleiste: Flüge · Suche · Rechte · Logbuch · Ich.

## Teil 1: deine eigenen Entwürfe (unabhängig)
- Ein eigener Grundstil (Name, Inspiration, Begründung, CSS-Variablen --bg --fg --mute --ac --ac2 --card --line --radius --font --font-head --onac --lw,
  nur Google Fonts). Nicht nachahmen: Marineblau auf Altweiß mit Signalrot (Bordkarte), Bernstein auf Schwarz, Orange auf Hellgrau, Magenta-Kartengrün, Mint auf Nachtblau.
- Je Bildschirm 1–6 genau 2 Varianten als statisches HTML (ein `<div>` 390×844 px, Stile inline oder `<style>` im div, nur CSS-Variablen, keine Bilder,
  kein Skript, inline-SVG). Je Variante ein Codeblock, davor `### Bildschirm <n> Variante <X|Y>: <Name>` und ein Satz Unterschied zu Flighty.
- Regeln: in ≥ 4 von 6 sichtbaren und ≥ 3 von 6 Aufbau-Punkten anders als Flighty; kein KI-Look (keine weichen Schattenkarten, 2×2-Kacheln,
  Symbol im Farbkreis, Begrüßung, Fortschrittsring, Verläufe/Glas, Emoji, zentrierte Leerzustände); echte Beispieldaten (OS 111 VIE–FRA, LH 400 FRA–JFK).

## Teil 2: Bewertung aller Entwürfe (Claude und deine gleichberechtigt)
Je Bildschirm: Punkte A Eigenständigkeit 25, B Klarheit 20, C Bedienbarkeit 15, D Thema 10, E Abstand zu Flighty 20, F Umsetzbarkeit SwiftUI 10;
„KI-Standard oder Agentur?“; dein Platz 1 (Claude oder X/Y) mit einem Satz und je eine Verbesserung. Tabelle am Ende.
