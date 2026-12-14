// Fünf Grundstile für Wortlaut (v3). Alle Handy-Bildschirme lesen nur diese Variablen.
module.exports = [
  {
    id: "hell", name: "Hellzeile", marke: "empfehlung",
    inspiration: "Projektstandard Design 14.12. (Cal AI / GainPlate) + Name Fonotinta („Ton wird Tinte“): fast weiß, Haarlinien statt Schatten, eine Tinten-Akzentfarbe",
    text: "Fassung v9 (15.12.): fast weißer Grund #FAFAFB, weiße Flächen mit 1-px-Haarlinie statt Schatten, eigene Schrift Gantari (Titel halbfett, große Zahlen leicht). Akzent Kopiertinte #8C1C9A – die Farbe der Kopiertinte, passend zu Fonotinta; Orange ist im Stilregister schon an Estimaro vergeben. Markenzeichen 1: die feine lila Zeitspalte mit Uhrzeiten auf jedem Bildschirm. Markenzeichen 2: das Zeilen-Zeichen (senkrechter Strich + Punkt) im Aufnahmeknopf, in der Menüleiste und im Logo. Löschen rot, nie lila. Kein Blau wie Otter, keine Serifen, keine Erdtöne.",
    hauptfarbe_hex: "#8C1C9A", hintergrund_hex: "#FAFAFB", schriften: "Gantari (App: als TTF eingebunden, OFL)",
    formensprache: "Flächen weiß mit 1-px-Haarlinie #E6E7EB, Radius 18, Pillen-Knöpfe schwarz, Aufnahmeknopf Radius 14 mit Zeilen-Zeichen, feine lila Zeitspalte",
    hauptelement_start: "Aufnahmefläche mit Zeilen-Zeichen, darunter die letzten Gespräche an der Zeitspalte",
    diagrammart: "Zeitspalte mit Uhrzeiten, feine Pegellinie",
    fonts: "Gantari:wght@300;400;500;600;700",
    vars: {
      "--bg": "#FAFAFB", "--fg": "#111827", "--mute": "#5B6270", "--ac": "#111827", "--ac-ink": "#FFFFFF", "--ac2": "#8C1C9A",
      "--card": "#FFFFFF", "--card2": "#F1F2F4", "--line": "#E6E7EB", "--rule": "#8C1C9A", "--rw": "1.5px",
      "--rec": "#8C1C9A", "--rec-ink": "#FFFFFF", "--hl": "#F6E3F8", "--sp1": "#8C1C9A", "--sp2": "#111827", "--sp3": "#9CA3AF",
      "--radius": "18px", "--radius-s": "10px", "--btn-r": "999px", "--rec-r": "14px", "--dot-r": "50%", "--bw": "1px",
      "--font": "Gantari,-apple-system,sans-serif", "--font-head": "Gantari,-apple-system,sans-serif", "--font-lab": "Gantari,-apple-system,sans-serif", "--font-mono": "Gantari,-apple-system,sans-serif",
      "--hw": "600", "--hs": "100%", "--hls": "-.02em", "--lw": "600", "--lls": "0", "--q": "normal",
      "--sw": "1.6", "--cap": "round", "--join": "round", "--shadow": "none", "--tab-bg": "#FFFFFF", "--tab-fg": "#5B6270", "--tab-on": "#111827", "--rot": "0deg",
      "--ruled": "none", "--sb": "#111827"
    }
  },
  {
    id: "spur", name: "Sprecherspur", marke: "",
    inspiration: "Mehrspur-Schnittplatz beim Radio: jede Stimme hat ihre eigene farbige Spur; dazu Abhör-Kopfhörer und Schnittmarken",
    text: "Wortlaut trennt Stimmen – also ist die Sprecherfarbe das Markenzeichen: Ein farbiges Band (Rot, Grün, Gelb je Sprecher) läuft durch Start, Aufnahme, Abschrift und Suche. Eine einzige kräftige Grotesk mit eigenem Charakter (Familjen Grotesk), Zahlen in der Systemschrift. Gefüllte Flächen statt Rahmenkästen, keine Großbuchstaben-Überzeilen, keine Stempel, Grundschrift 17 pt. Kein Blau, keine runden Karten, kein schwebender Knopf – klar anders als Otter; keine Zeitungs-Serif, kein Creme – kein KI-Standard.",
    hauptfarbe_hex: "#E5432D", hintergrund_hex: "#F3F3EF", schriften: "Familjen Grotesk (+ Systemschrift für Zahlen)",
    formensprache: "gefüllte Flächen mit 10-px-Ecken, keine Rahmen, Sprecherband (4 px) links an jedem Absatz, Schnittmarken auf der Zeitleiste",
    hauptelement_start: "Gesprächsliste: jedes Gespräch als Spurstreifen mit Sprecheranteilen",
    diagrammart: "Sprecherspuren (Mehrspur-Balken)",
    fonts: "Familjen+Grotesk:wght@400;500;600;700",
    vars: {
      "--bg": "#F3F3EF", "--fg": "#121212", "--mute": "#55554F", "--ac": "#121212", "--ac-ink": "#FFFFFF", "--ac2": "#E5432D",
      "--card": "#FFFFFF", "--card2": "#E6E6E0", "--line": "#E0E0DA", "--rule": "#E5432D", "--rw": "4px",
      "--rec": "#E5432D", "--rec-ink": "#FFFFFF", "--hl": "#FFE07A", "--sp1": "#E5432D", "--sp2": "#1F7A5C", "--sp3": "#E0A800",
      "--radius": "10px", "--radius-s": "6px", "--btn-r": "10px", "--rec-r": "10px", "--dot-r": "3px", "--bw": "0px",
      "--font": "\"Familjen Grotesk\",sans-serif", "--font-head": "\"Familjen Grotesk\",sans-serif", "--font-lab": "\"Familjen Grotesk\",sans-serif", "--font-mono": "system-ui,-apple-system,sans-serif",
      "--hw": "700", "--hs": "100%", "--hls": "-.02em", "--lw": "600", "--lls": "0", "--q": "normal",
      "--sw": "2", "--cap": "round", "--join": "round", "--shadow": "none", "--tab-bg": "#121212", "--tab-fg": "#9A9A92", "--tab-on": "#FFFFFF", "--rot": "0deg",
      "--ruled": "none", "--sb": "#121212"
    }
  },
  {
    id: "steno", name: "Stenoblock", marke: "",
    inspiration: "Stenoblock der Gerichts- und Parlamentsstenografen: grünliches Augenschonpapier, blaue Linien, rote Randlinie, Zeitmarken am Rand",
    text: "Wortlaut tut, was früher Stenografen taten: mitschreiben, Wort für Wort. Übernommen vom Stenoblock: das grünstichige, blendarme Papier, die feinen blauen Zeilen und die rote Randlinie, links davon stehen Uhrzeit und Sprecher wie die Randnotizen der Stenografin. Eigen: kräftige Grotesk-Titel statt Schreibschrift, eckige Formen (2 px), ein eckiger roter Aufnahme-Knopf und ein Stempel „Nur auf diesem iPhone“. Kein Weiß, kein Blau als Knopffarbe, keine runden Karten – klar anders als Otter. Gut lesbar im Hörsaal, im Sprechzimmer und am Schreibtisch.",
    hauptfarbe_hex: "#C8322B", hintergrund_hex: "#EAF0E8", schriften: "Commissioner / Gantari",
    formensprache: "eckig (2 px), rote Randlinie mit Zeitspalte links, blaue Zeilenlinien, Stempel-Etiketten, keine Schatten",
    hauptelement_start: "Gesprächsliste als Stenoblock: Randspalte mit Uhrzeit und Dauer, rote Randlinie, Textanfang als Zitat",
    diagrammart: "Sprecher-Streifen (Sprechanteil als gestückelter Strich) und Zeiger-Pegel wie ein Aussteuerungsmesser",
    fonts: "Commissioner:wght@500;700;800|Gantari:wght@400;500;600;700",
    vars: {
      "--bg": "#EAF0E8", "--fg": "#16223A", "--mute": "#556072", "--ac": "#16223A", "--ac-ink": "#FFFFFF", "--ac2": "#2D4E86",
      "--card": "#F4F8F2", "--card2": "#DCE6DA", "--line": "#B9CAD9", "--rule": "#D0352E", "--rw": "2px",
      "--rec": "#C8322B", "--rec-ink": "#FFFFFF", "--hl": "#FFE58A", "--sp1": "#C8322B", "--sp2": "#2D4E86", "--sp3": "#8A6A12",
      "--radius": "2px", "--radius-s": "2px", "--btn-r": "3px", "--rec-r": "3px", "--dot-r": "1px", "--bw": "1.5px",
      "--font": "\"Gantari\",sans-serif", "--font-head": "\"Commissioner\",sans-serif", "--font-lab": "\"Commissioner\",sans-serif", "--font-mono": "\"Gantari\",sans-serif",
      "--hw": "800", "--hs": "100%", "--hls": "-.025em", "--lw": "700", "--lls": ".09em", "--q": "normal",
      "--sw": "1.8", "--cap": "square", "--join": "miter", "--shadow": "none", "--tab-bg": "#E1E9DF", "--tab-fg": "#556072", "--tab-on": "#16223A", "--rot": "-2deg",
      "--ruled": "repeating-linear-gradient(to bottom,transparent 0 25px,#C7D5E3 25px 26px)", "--sb": "#16223A"
    }
  },
  {
    id: "band", name: "Tonband", marke: "",
    inspiration: "Spulen-Tonbandmaschine im Rundfunk: gebürstetes Aluminium, schwarze Bedienfelder, gravierte Breitschrift, bernsteinfarbener Aussteuerungsmesser",
    text: "Für alle, die Wortlaut als Arbeitsgerät sehen (Presse, Interviews, Archiv). Übernommen: Alu-Grau, schwarze Tastenfelder mit gravierter, breiter Beschriftung, der Bernstein-Zeiger des Pegelmessers und der Bandzähler mit festen Ziffern. Eigen: keine Holz- oder Retro-Kulisse, sondern flache Flächen mit 6-px-Ecken und Tasten wie an einem Gerät. Weit weg von Otters weißem, rundem Blau.",
    hauptfarbe_hex: "#E8A200", hintergrund_hex: "#E1E1DB", schriften: "Michroma / Red Hat Text (+ Red Hat Mono für Zahlen)",
    formensprache: "6-px-Ecken, schwarze Tastenfelder, gravierte Breitschrift-Etiketten, Bandzähler-Ziffern, Linien statt Schatten",
    hauptelement_start: "Bandzähler-Kopf mit Taste „Aufnahme“, darunter Liste wie ein Bandarchiv",
    diagrammart: "Zeiger-Pegelmesser und Bandlängen-Balken",
    fonts: "Michroma|Red+Hat+Text:wght@400;500;700|Red+Hat+Mono:wght@500;600",
    vars: {
      "--bg": "#E1E1DB", "--fg": "#141414", "--mute": "#585852", "--ac": "#141414", "--ac-ink": "#F2F2EC", "--ac2": "#E8A200",
      "--card": "#EEEEE9", "--card2": "#CDCDC6", "--line": "#AFAFA8", "--rule": "#141414", "--rw": "1px",
      "--rec": "#D3261E", "--rec-ink": "#FFFFFF", "--hl": "#F7D36B", "--sp1": "#D3261E", "--sp2": "#141414", "--sp3": "#B07800",
      "--radius": "6px", "--radius-s": "4px", "--btn-r": "6px", "--rec-r": "6px", "--dot-r": "50%", "--bw": "1px",
      "--font": "\"Red Hat Text\",sans-serif", "--font-head": "Michroma,sans-serif", "--font-lab": "Michroma,sans-serif", "--font-mono": "\"Red Hat Mono\",monospace",
      "--hw": "400", "--hs": "100%", "--hls": "-.01em", "--lw": "400", "--lls": ".06em", "--q": "normal",
      "--sw": "1.6", "--cap": "butt", "--join": "miter", "--shadow": "inset 0 1px 0 #FAFAF6", "--tab-bg": "#141414", "--tab-fg": "#A8A8A0", "--tab-on": "#F2F2EC", "--rot": "0deg",
      "--ruled": "none", "--sb": "#141414"
    }
  },
  {
    id: "film", name: "Untertitel", marke: "",
    inspiration: "Filmuntertitel und Videotext: Schwarzbild, gelbe und weiße Untertitelzeilen, Zeitcode am Bildrand, Sprecherfarben Gelb/Weiß/Cyan wie im Videotext",
    text: "Die Live-Abschrift erscheint wie Untertitel: groß, kontrastreich, im dunklen Hörsaal und abends angenehm. Übernommen: Schwarz, Untertitel-Gelb, der Zeitcode und die Videotext-Regel „jede Person ihre Farbe“ (Gelb, Weiß, Cyan). Eigen: schmale, kräftige Titel, null Rundungen, Zeilen statt Karten. Otter ist hell, blau und rund – dies ist das Gegenteil.",
    hauptfarbe_hex: "#FFD60A", hintergrund_hex: "#0B0B0B", schriften: "Anybody (schmal) / Albert Sans",
    formensprache: "0 px Ecken, Zeilen statt Karten, Zeitcode-Ziffern, gelbe Unterstreichung, Sprecherfarben Gelb/Weiß/Cyan",
    hauptelement_start: "Letzter Satz als Untertitelzeile über der Liste, Liste mit Zeitcode",
    diagrammart: "Zeitcode-Leiste mit Marken",
    fonts: "Anybody:wdth,wght@50..150,400..900|Albert+Sans:wght@400;500;600;700",
    vars: {
      "--bg": "#0B0B0B", "--fg": "#F4F4EF", "--mute": "#A3A39C", "--ac": "#FFD60A", "--ac-ink": "#0B0B0B", "--ac2": "#6FD3F2",
      "--card": "#171717", "--card2": "#262626", "--line": "#3A3A3A", "--rule": "#FFD60A", "--rw": "2px",
      "--rec": "#FF453A", "--rec-ink": "#0B0B0B", "--hl": "#5A4B00", "--sp1": "#FFD60A", "--sp2": "#F4F4EF", "--sp3": "#6FD3F2",
      "--radius": "0px", "--radius-s": "0px", "--btn-r": "0px", "--rec-r": "0px", "--dot-r": "0px", "--bw": "1.5px",
      "--font": "\"Albert Sans\",sans-serif", "--font-head": "Anybody,sans-serif", "--font-lab": "Anybody,sans-serif", "--font-mono": "\"Albert Sans\",sans-serif",
      "--hw": "800", "--hs": "68%", "--hls": "0em", "--lw": "700", "--lls": ".1em", "--q": "normal",
      "--sw": "2", "--cap": "square", "--join": "miter", "--shadow": "none", "--tab-bg": "#0B0B0B", "--tab-fg": "#A3A39C", "--tab-on": "#FFD60A", "--rot": "0deg",
      "--ruled": "none", "--sb": "#F4F4EF"
    }
  },
  {
    id: "plenar", name: "Plenarprotokoll", marke: "",
    inspiration: "Gedrucktes Plenarprotokoll und Zeitungssatz: schwarze Haarlinien, Spaltensatz, Sprechername vor dem Absatz, Zwischenrufe kursiv in Klammern, Korrekturzeichen am Rand",
    text: "Wortlaut liefert ein Wortprotokoll – also sieht es aus wie eins. Übernommen: reines Weiß, Schwarz, Haarlinien, Antiqua-Schrift, „Name: Text“ und (Pause) kursiv. Eigen: Korrektur-Orange des Setzers nur für Aufnahme und Markierung, große Display-Titel, null Rundungen. Kein Creme, kein Grün/Rost; Otters runde blaue Welt ist weit weg. Fassung v4 (Annahme Platz 1, 14.12.): Fließtext 16 pt, Etiketten als Kapitälchen statt Großbuchstaben, Belegzeilen statt Stempel, helle Trennlinien, EIN Markenzeichen: die Zeitspalte mit orangefarbener Randlinie, feste Umbruch- und Kürzungsregeln.",
    hauptfarbe_hex: "#D2481A", hintergrund_hex: "#FFFFFF", schriften: "Libre Caslon Display / Libre Caslon Text",
    formensprache: "0 px Ecken, Zeitspalte mit orangefarbener Randlinie als einziges Markenzeichen, helle Trennlinien, Kapitälchen-Etiketten, Belegzeilen statt Stempel",
    hauptelement_start: "Inhaltsverzeichnis der Gespräche wie eine Protokoll-Titelseite",
    diagrammart: "Sprechanteil als Zeilenlänge (Satzspiegel)",
    fonts: "Libre+Caslon+Display|Libre+Caslon+Text:ital,wght@0,400;0,700;1,400",
    vars: {
      "--bg": "#FFFFFF", "--fg": "#111111", "--mute": "#5C5C5C", "--ac": "#D2481A", "--ac-ink": "#FFFFFF", "--ac2": "#111111",
      "--card": "#FFFFFF", "--card2": "#F0F0EE", "--line": "#111111", "--rule": "#111111", "--rw": "1px",
      "--rec": "#D2481A", "--rec-ink": "#FFFFFF", "--hl": "#FFDCCB", "--sp1": "#D2481A", "--sp2": "#111111", "--sp3": "#8A8A8A",
      "--radius": "0px", "--radius-s": "0px", "--btn-r": "0px", "--rec-r": "0px", "--dot-r": "0px", "--bw": "1px",
      "--font": "\"Libre Caslon Text\",serif", "--font-head": "\"Libre Caslon Display\",serif", "--font-lab": "\"Libre Caslon Text\",serif", "--font-mono": "\"Libre Caslon Text\",serif",
      "--hw": "400", "--hs": "100%", "--hls": "-.01em", "--lw": "700", "--lls": ".12em", "--q": "italic",
      "--sw": "1.4", "--cap": "butt", "--join": "miter", "--shadow": "none", "--tab-bg": "#FFFFFF", "--tab-fg": "#5C5C5C", "--tab-on": "#111111", "--rot": "0deg",
      "--ruled": "none", "--sb": "#111111"
    }
  },
  {
    id: "kass", name: "Kassette", marke: "",
    inspiration: "Selbst beschriftete Musikkassette: Etikett mit Filzstift, kräftige Hüllenfarben, schwarze Kanten, zwei Spulen",
    text: "Für Schule, Studium und Familie: fröhlich, aber nicht kindlich. Übernommen: Filzstift-Titel wie auf dem Kassetten-Etikett, Pink/Gelb/Grün der Hüllen, harte schwarze Kanten mit versetztem Schlagschatten. Eigen: ruhige graue Fläche, Text in sachlicher Grotesk, Farbe nur für Etiketten und Aufnahme. Keine Pastell-Verläufe, kein Lila; klar anders als Otter.",
    hauptfarbe_hex: "#FF4F87", hintergrund_hex: "#E9E9E6", schriften: "Permanent Marker / Work Sans",
    formensprache: "12-px-Ecken, 2-px-Schwarzkanten mit hartem Versatz-Schatten, Filzstift-Etiketten, Farbstreifen",
    hauptelement_start: "Gespräche als Kassetten-Etiketten mit Filzstift-Titel",
    diagrammart: "Spulen-Anzeige (wie viel Band schon gelaufen ist)",
    fonts: "Permanent+Marker|Work+Sans:wght@400;500;600;700",
    vars: {
      "--bg": "#E9E9E6", "--fg": "#151515", "--mute": "#5A5A58", "--ac": "#FF4F87", "--ac-ink": "#151515", "--ac2": "#FFC21A",
      "--card": "#FFFFFF", "--card2": "#D6D6D2", "--line": "#151515", "--rule": "#FF4F87", "--rw": "3px",
      "--rec": "#FF4F87", "--rec-ink": "#151515", "--hl": "#FFE27A", "--sp1": "#FF4F87", "--sp2": "#1F9E62", "--sp3": "#E0A400",
      "--radius": "12px", "--radius-s": "8px", "--btn-r": "12px", "--rec-r": "12px", "--dot-r": "50%", "--bw": "2px",
      "--font": "\"Work Sans\",sans-serif", "--font-head": "\"Permanent Marker\",cursive", "--font-lab": "\"Work Sans\",sans-serif", "--font-mono": "\"Work Sans\",sans-serif",
      "--hw": "400", "--hs": "100%", "--hls": "0em", "--lw": "700", "--lls": ".06em", "--q": "normal",
      "--sw": "2", "--cap": "round", "--join": "round", "--shadow": "3px 3px 0 #151515", "--tab-bg": "#FFFFFF", "--tab-fg": "#5A5A58", "--tab-on": "#151515", "--rot": "-1.5deg",
      "--ruled": "none", "--sb": "#151515"
    }
  }
];
