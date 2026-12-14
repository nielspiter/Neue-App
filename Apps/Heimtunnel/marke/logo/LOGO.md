# App-Symbol-Entwürfe Claude (14.12.2026)

Erzeugt mit `node Apps/Heimtunnel/marke/logo/render.js [Ordner für Astra-Bogen]` (Playwright/Chromium). Je Entwurf: `<name>-<n>.svg` (hell) und
`<name>-<n>-dunkel.svg`, PNG in `bilder/` (1024 und 60 px), Startbildschirm-Probe `bilder/startbildschirm-<name>-<n>[-dunkel].png` zwischen erfundenen,
neutralen Symbolen, Übersicht `bilder/vergleich-claude-symbole.png` (180 / 60 / 29 px). Flach, keine Verläufe, kein Glanz, kein Schild, nur Stil-Farben.

| Entwurf | Idee | 60 px | Urteil Claude |
|---|---|---|---|
| homevia-1 | Leitung: offene Station (iPhone) → Ecke → gefüllte Station (Zuhause) mit grüner Leuchte | klar, aber luftig; grauer Grund verschwimmt auf hellem Hintergrund | gut |
| **homevia-2** | Router-Gehäuse mit Dach: zwei Leuchten aus, eine grün an | sehr klar, hell und dunkel; eigenes Bild (kein Apple-Home-Haus, weil Gerät + Leuchtenreihe) | **Platz 1** |
| homevia-3 | H-Monogramm: Querstrich = Leitung mit Leuchte | klar, aber wirkt wie Schraubzwinge/Bauteil | mittel |
| lumidom-1 | Hausumriss als Fassung, große grüne Leuchte | sehr klar; nah am üblichen „Haus-Symbol“ | gut |
| lumidom-2 | Kontrollleuchte von vorn, Linse in Hausform | sehr klar, stärkster Fernwert; grüne Fläche groß (Leuchte nicht mehr nur Punkt) | gut |
| lumidom-3 | Statuszeilen: rot aus / grün an | auf 29 px zu fein | schwach |
| domovia-1 | Strecke rot gestrichelt → schwarz → Haus mit Leuchte | klar, rote Striche bei 29 px nur noch Punkte | gut |
| domovia-2 | D als Tunnelmund mit Leuchte | klar, aber Buchstaben-Logo ohne Eigenidee | mittel |
| domovia-3 | Dach + Leitung von unten, Leuchte unter dem Dach | klar, sehr ruhig; ähnelt Wegweiser | mittel |

**Vorläufige Wahl: Homevia mit homevia-2** (bis zur Astra-Abstimmung).

## Zuordnung des anonymen Bogens für Astra (nicht weitergeben)
`logo-vpn-entwuerfe.png` und `logo-vpn-start-A…I.png` auf cznay1 unter `docs/qualitaet/gegenlesen/eingabe/logo-vpn/`:
A = lumidom-2 · B = homevia-3 · C = domovia-1 · D = homevia-1 · E = lumidom-1 · F = domovia-3 · G = homevia-2 · H = domovia-2 · I = lumidom-3

## Ergebnis Abstimmung Runde 1 mit Astra (14.12.2026, docs/qualitaet/gegenlesen/frage-logo-vpn-1.md, 0,26 $)
Astra-Rangliste A–L: **1 G „Router unter Dach“ (= homevia-2) 23/25**, 2 J „Hausleitung“ (Astra) 23, 3 L „Rückweg“ (Astra) 22. Empfehlung Astra: Homevia + G.
Claude Platz 1: homevia-2 → **Einigung in Runde 1, übernommen.** Verbesserungen von Astra (einbauen): mehr Luft zwischen Dach und Gerät (Gehäuse ca. 3 % tiefer),
gleiche sichtbare Abstände der drei Leuchten. Achtung SOLL 22:55/23:00 (leicht und modern): Symbol beim Neuentwurf des Grundstils auf Leichtigkeit prüfen (heller Grund, feinere Formen), Idee bleibt.
Astras SVGs J/K/L stehen in der Gegenlesen-Datei.

## Fassung leicht (14.12., Regel 22:55)
Neue Regel: leicht und modern (hell, feine bis mittlere Linien, wenige Akzente, kein Beige). homevia-2 war zu schwer (grauer Grund, schwarzes Gehäuse,
76-px-Dach). Drei leichte Fassungen, Idee „Router unter Dach“ unverändert, Astras Hinweise eingebaut (mehr Luft zwischen Dach und Gerät, gleiche
Kanten-Abstände der drei Leuchten, 48 px). Bildzeichen um 12 % größer als zuvor, damit es bei kleinen Größen trägt. Grün #0E9F6E ist der einzige Akzent
(hell und dunkel). Vergleich: `bilder/homevia-2-leicht-vergleich.png` (alt + a/b/c, 180 / 60 / 29 px, auf Weiß und Schwarz; erzeugt mit Playwright).

| Fassung | Aufbau | 29 px | Urteil |
|---|---|---|---|
| **a · Linie** (`homevia-2-leicht-a[-dunkel].svg`) | Weiß, Dach und Gehäuse als 44-px-Kontur in Tinte #0E1A17 (runde Enden), zwei Leuchten als feine graue Ringe, die dritte grün gefüllt und größer | Dach, Gerät und grüner Punkt klar; die grauen Ringe verschwinden fast – gewollt, die Botschaft ist „eine Leuchte an“ | **Empfehlung** |
| b · helle Fläche (`-b`) | Weiß, Dach als 48-px-Linie, Gehäuse als sehr helle kühle Fläche #E9EFEC ohne Rand | Dach und Grün gut, das Gehäuse löst sich auf Weiß fast auf – wirkt wie Dach über einem schwebenden Punkt | gut, aber schwächste Form bei 29 px |
| c · kühler Grund (`-c`) | kühles Hellgrau #F3F6F8, Schiefer-Linie 52 px, drei gleich große Leuchten | sehr gut lesbar, aber der grüne Punkt ist gleich groß wie die grauen und geht unter; mehr „Bauteil“ als „Zuhause“ | gut |

**Empfehlung: a.** Leichtester Eindruck (reines Weiß, eine Tinte, ein Grün), passt zum Grundstil „Klarlicht“ (Weiß, Tinte #0E1A17, Grün #0E9F6E), und bleibt bei
29 px eindeutig: Dach + Gerät als Umriss + grüner Punkt. Die Konturstärke (44 px auf 1024) ist die feinste, die bei 29 px noch durchgehend sichtbar bleibt
(≈ 1,2 px); feiner würde das Dach auf 1x-Bildschirmen zerfallen. Im Dunkelmodus wird die Tinte hell (#E8EDEB) auf #0F1614, das Grün bleibt.
Hinweis: Ein weißes Symbol hat auf weißem Hintergrund (Einstellungen, App Store hell) keine sichtbare Kante – das gilt für alle weißen App-Symbole
und ist üblich; wer eine Kante will, nimmt c (kühler Grund) mit der größeren grünen Leuchte aus a. Noch offen: Abstimmung mit Astra und Ja des Inhabers.

## Fassung Stillgrau = App-Symbol (15.12. ca. 00:40 Wien)
Projektstandard Design (koordination/DESIGN_STANDARD.md, 14.12. 23:25): Grün nicht mehr als Markenfarbe. Fassung leicht a übernommen, Farben auf Grundstil
**Stillgrau**: Weiß #FFFFFF, Dach und Gerät Grafit #17181B (44-px-Kontur), zwei Leuchten als graue Ringe #C9CCD1, eine Leuchte Limette #A6D93A.
Dateien: `homevia-2-stillgrau[-dunkel].svg`, Bilder `bilder/homevia-2-stillgrau[-dunkel].png`. Eingebaut als `Resources/Assets.xcassets/AppIcon.appiconset/icon.png`.
