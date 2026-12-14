// Die 5 Grundstile von Hausrunde. Reihenfolge = Platz in der Auswahl.
const gf = (q) => `https://fonts.googleapis.com/css2?${q}&display=swap`;
module.exports = [
  {
    name: 'Startnummer',
    marke: 'empfehlung',
    inspiration: 'Startnummer (Wettkampf-Lätzchen) aus Tyvek: riesige schmale Ziffern, farbiger Kopfstreifen, vier Sicherheitsnadel-Löcher, schwarze Kanten.',
    text: 'Grafisch-flach und hart: kühles Asphaltgrau, weiße Startnummer-Flächen mit 3-px-Tuschekante und Nadellöchern, Startblock-Blau nur für Kopfstreifen und Start, Reflexgelb nur für die Zielfahne. Riesige Oswald-Ziffern sind in Sonne und im Laufen lesbar. Übernommen vom Wettkampf: Nummer groß, Name klein; bewusst eigen: kein Orange, keine runden Karten, kein Feed.',
    vars: { '--bg': '#E6E8EB', '--card': '#FFFFFF', '--ink': '#0B0C0F', '--sub': '#4A505A', '--line': '#0B0C0F', '--hair': '#C3C8CF', '--ac': '#2433E8', '--onac': '#FFFFFF', '--ac2': '#E4FF2E', '--warn': '#D3202F', '--ok': '#0B8A4A', '--tint': '#D5DAE6', '--radius': '2px', '--rule': '3px', '--font': "'Jost', sans-serif", '--font-head': "'Oswald', sans-serif", '--font-num': "'Oswald', sans-serif" },
    fonts: gf('family=Oswald:wght@500;700&family=Jost:wght@400;500;600;700'),
  },
  {
    name: 'Blaue Bahn',
    marke: '',
    inspiration: 'Blaue Tartanbahn eines Leichtathletik-Stadions: weiße Bahnlinien, Bahnnummern am Start, gelbe Startmarken.',
    text: 'Kräftig-bunt und laut: der ganze Bildschirm ist Bahnblau, Weiß für Schrift und Bahnlinien, Gelb nur für Startmarken und den Startknopf. 0-px-Ecken, Abschnitte durch weiße 2-px-Bahnlinien statt Karten, Bahnnummern als Gliederung. Kanit kursiv-fett wie Stadionbeschriftung.',
    vars: { '--bg': '#1B3DB4', '--card': '#2247C6', '--ink': '#FFFFFF', '--sub': '#C3CEFF', '--line': '#FFFFFF', '--hair': '#5672D8', '--ac': '#FFE500', '--onac': '#0D1440', '--ac2': '#FF7EA6', '--warn': '#FF8C8C', '--ok': '#7CF2B0', '--tint': '#2A4FCF', '--radius': '0px', '--rule': '2px', '--font': "'Mukta', sans-serif", '--font-head': "'Kanit', sans-serif", '--font-num': "'Kanit', sans-serif" },
    fonts: gf('family=Kanit:ital,wght@0,600;0,700;1,700&family=Mukta:wght@400;600;700'),
  },
  {
    name: 'Zielfoto',
    marke: '',
    inspiration: 'Zielfoto-Kamera und Zeitmessung: schwarzer Streifen, haarfeine Zeitskala, Zielband-Rot, Zeitstempel in Festbreite.',
    text: 'Dunkel-edel für Abend und Winter: Tiefschwarz, gebrochenes Weiß, ein Zielband-Rot für Start und Rückstand, Eisblau für Vorsprung. Haarlinien und Zeitskalen statt Flächen, 4-px-Ecken, Tektur für Titel, Reddit Mono für alle Zeiten.',
    vars: { '--bg': '#0B0B0D', '--card': '#151519', '--ink': '#F2F1EC', '--sub': '#9C9CA6', '--line': '#F2F1EC', '--hair': '#2C2C33', '--ac': '#FF2E55', '--onac': '#FFFFFF', '--ac2': '#57D8FF', '--warn': '#FF2E55', '--ok': '#57D8FF', '--tint': '#18181D', '--radius': '4px', '--rule': '1px', '--font': "'Reddit Sans', sans-serif", '--font-head': "'Tektur', sans-serif", '--font-num': "'Reddit Mono', monospace" },
    fonts: gf('family=Tektur:wght@500;700&family=Reddit+Sans:wght@400;600;700&family=Reddit+Mono:wght@500;700'),
  },
  {
    name: 'Höhenlinie',
    marke: '',
    inspiration: 'Wanderkarte im Schwarzwald-Maßstab 1:25 000: braune Höhenlinien, blaue Gewässer, Kartenrand mit Gitterziffern.',
    text: 'Kühl-technisch und hell: kühles Kartenweiß, Tintenblau-Schwarz, Kartenblau als Akzent, Höhenlinien-Braun nur in Diagrammen. 6-px-Ecken, 1-px-Linien, Gitterziffern am Rand. Mohave schmal wie Kartenbeschriftung, Radio Canada für Fließtext.',
    vars: { '--bg': '#F3F6F7', '--card': '#FFFFFF', '--ink': '#13212C', '--sub': '#5A6A76', '--line': '#13212C', '--hair': '#CFD9DF', '--ac': '#1462D6', '--onac': '#FFFFFF', '--ac2': '#A06A35', '--warn': '#C43B2E', '--ok': '#17805A', '--tint': '#E3ECF0', '--radius': '6px', '--rule': '1px', '--font': "'Radio Canada', sans-serif", '--font-head': "'Mohave', sans-serif", '--font-num': "'Mohave', sans-serif" },
    fonts: gf('family=Mohave:wght@500;700&family=Radio+Canada:wght@400;600;700'),
  },
  {
    name: 'Bergtrikot',
    marke: '',
    inspiration: 'Wertungstrikots der Radrundfahrten: Bergtrikot (weiß mit roten Punkten) und Gelbes Trikot.',
    text: 'Verspielt und rund: Weiß mit Bergtrikot-Rot, Trikot-Gelb als Zweitfarbe, Punktmuster nur als Kante. 14-px-Ecken, 2-px-Konturen, keine Schatten. Tilt Warp rund und kräftig für Titel und Zahlen, Urbanist für Text.',
    vars: { '--bg': '#FFFFFF', '--card': '#FFF5F6', '--ink': '#1A1416', '--sub': '#6E6064', '--line': '#1A1416', '--hair': '#EFD6DA', '--ac': '#E0061F', '--onac': '#FFFFFF', '--ac2': '#FFD000', '--warn': '#E0061F', '--ok': '#14934A', '--tint': '#FCE6E9', '--radius': '14px', '--rule': '2px', '--font': "'Urbanist', sans-serif", '--font-head': "'Tilt Warp', sans-serif", '--font-num': "'Tilt Warp', sans-serif" },
    fonts: gf('family=Tilt+Warp&family=Urbanist:wght@400;600;700;800'),
  },
];
