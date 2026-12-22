// Automatisch erzeugt von tools/pruefung/referenz.py mit Swiss Ephemeris – nicht von Hand ändern.

struct ReferenzHoroskop {
    let name: String, ortszeit: String, zone: String
    let breite: Double, laenge: Double, utc: Double
    /// Sonne, Mond, Merkur, Venus, Mars, Jupiter, Saturn, Uranus, Neptun, Pluto, Mondknoten
    let koerper: [Double]
    let aszendent: Double, mc: Double
    let haeuser: [Double]
}

struct ReferenzTag {
    let name: String, zone: String
    let breite: Double, laenge: Double, beginn: Double, ende: Double
    let sonneAuf: [Double], sonneUnter: [Double], mondAuf: [Double], mondUnter: [Double]
    let phase: Double, beleuchtet: Double
}

enum Referenz {
    static let horoskope: [ReferenzHoroskop] = [
        ReferenzHoroskop(name: "Wien, Sommerzeit", ortszeit: "1992-09-20 16:40", zone: "Europe/Vienna", breite: 48.2082, laenge: 16.3738, utc: 717000000,
                         koerper: [177.8782, 97.8299, 182.4468, 204.4489, 94.6569, 175.7190, 312.3518, 284.0465, 286.1949, 230.8849, 265.8475],
                         aszendent: 299.5879, mc: 238.3570, haeuser: [299.5879, 353.7447, 33.1415, 58.3570, 77.7833, 96.3555, 119.5879, 173.7447, 213.1415, 238.3570, 257.7833, 276.3555]),
        ReferenzHoroskop(name: "Wien, Winterzeit", ortszeit: "1995-01-15 03:20", zone: "Europe/Vienna", breite: 48.2082, laenge: 16.3738, utc: 790136400,
                         koerper: [294.4577, 94.5557, 312.3607, 247.6044, 151.6861, 247.4468, 339.2761, 296.2973, 293.1000, 239.9403, 221.0216],
                         aszendent: 235.0882, mc: 164.2018, haeuser: [235.0882, 266.4698, 305.5876, 344.2018, 14.4593, 37.0921, 55.0882, 86.4698, 125.5876, 164.2018, 194.4593, 217.0921]),
        ReferenzHoroskop(name: "Berlin 1945, Doppelsommerzeit", ortszeit: "1945-06-10 08:00", zone: "Europe/Berlin", breite: 52.52, laenge: 13.405, utc: -775076400,
                         koerper: [78.9430, 79.2642, 71.8570, 34.1494, 29.0464, 168.5539, 100.9688, 73.5819, 183.6577, 128.4559, 100.3184],
                         aszendent: 107.4719, mc: 345.4359, haeuser: [107.4719, 122.7118, 140.8008, 165.4359, 202.0442, 249.3002, 287.4719, 302.7118, 320.8008, 345.4359, 22.0442, 69.3002]),
        ReferenzHoroskop(name: "New York", ortszeit: "1988-07-04 21:15", zone: "America/New_York", breite: 40.7128, laenge: -74.006, utc: 584068500,
                         koerper: [103.2404, 354.4595, 82.2283, 73.9298, 355.7176, 56.8633, 268.1913, 268.4577, 278.6878, 219.8230, 347.3164],
                         aszendent: 296.9015, mc: 230.4428, haeuser: [296.9015, 342.7378, 22.1784, 50.4428, 72.5718, 93.1410, 116.9015, 162.7378, 202.1784, 230.4428, 252.5718, 273.1410]),
        ReferenzHoroskop(name: "Neu-Delhi, halbe Stunde", ortszeit: "2001-11-30 05:45", zone: "Asia/Kolkata", breite: 28.6139, laenge: 77.209, utc: 1007079300,
                         koerper: [247.8498, 57.3618, 245.1189, 236.9132, 323.5380, 104.4639, 71.7735, 321.2920, 306.5024, 254.8277, 88.0506],
                         aszendent: 231.9507, mc: 147.7146, haeuser: [231.9507, 261.6365, 293.9203, 327.7146, 359.8988, 27.9328, 51.9507, 81.6365, 113.9203, 147.7146, 179.8988, 207.9328]),
        ReferenzHoroskop(name: "Kathmandu, Viertelstunde", ortszeit: "1990-03-08 23:10", zone: "Asia/Kathmandu", breite: 27.7172, laenge: 85.324, utc: 636917100,
                         koerper: [347.8804, 135.8504, 338.7014, 303.6229, 297.8299, 91.0435, 292.7954, 279.0331, 284.1642, 227.6979, 314.9284],
                         aszendent: 234.6975, mc: 150.6694, haeuser: [234.6975, 264.4908, 296.8547, 330.6694, 2.7642, 30.6802, 54.6975, 84.4908, 116.8547, 150.6694, 182.7642, 210.6802]),
        ReferenzHoroskop(name: "Sydney, Sommerzeit im Januar", ortszeit: "1999-01-20 12:00", zone: "Australia/Sydney", breite: -33.8688, laenge: 151.2093, utc: 916794000,
                         koerper: [299.5069, 328.5076, 289.7608, 319.2207, 207.2777, 355.1163, 27.1889, 312.0051, 301.7678, 249.7177, 143.3883],
                         aszendent: 12.8027, mc: 283.9805, haeuser: [12.8027, 40.6819, 71.4367, 103.9805, 136.4049, 166.4968, 192.8027, 220.6819, 251.4367, 283.9805, 316.4049, 346.4968]),
        ReferenzHoroskop(name: "Buenos Aires", ortszeit: "1975-05-01 00:30", zone: "America/Argentina/Buenos_Aires", breite: -34.6037, laenge: -58.3816, utc: 168147000,
                         koerper: [40.1533, 286.6027, 53.7725, 80.0822, 344.7223, 10.2941, 103.9582, 210.0249, 251.2214, 187.0428, 242.2338],
                         aszendent: 312.3533, mc: 214.8427, haeuser: [312.3533, 335.2081, 2.5423, 34.8427, 69.5959, 102.7214, 132.3533, 155.2081, 182.5423, 214.8427, 249.5959, 282.7214]),
        ReferenzHoroskop(name: "Reykjavík", ortszeit: "1983-12-24 18:00", zone: "Atlantic/Reykjavik", breite: 64.1466, laenge: -21.9426, utc: 441136800,
                         koerper: [272.3553, 155.4198, 285.9536, 231.2178, 200.7305, 264.2752, 223.2998, 250.7244, 269.0737, 211.6278, 74.9123],
                         aszendent: 118.7768, mc: 339.1637, haeuser: [118.7768, 127.3340, 139.5000, 159.1637, 196.6104, 263.0377, 298.7768, 307.3340, 319.5000, 339.1637, 16.6104, 83.0377]),
        ReferenzHoroskop(name: "Tromsø, Polarkreis", ortszeit: "2004-06-21 02:00", zone: "Europe/Oslo", breite: 69.6492, laenge: 18.9553, utc: 1087776000,
                         koerper: [89.9623, 124.4727, 92.5672, 71.2071, 118.1929, 162.0132, 104.5500, 336.7533, 315.0875, 260.6549, 38.5946],
                         aszendent: 302.5449, mc: 287.0494, haeuser: [300.0000, 330.0000, 0.0000, 30.0000, 60.0000, 90.0000, 120.0000, 150.0000, 180.0000, 210.0000, 240.0000, 270.0000]),
        ReferenzHoroskop(name: "Lissabon 1920", ortszeit: "1920-10-05 14:00", zone: "Europe/Lisbon", breite: 38.7223, laenge: -9.1393, utc: -1553857200,
                         koerper: [191.9768, 108.6413, 210.2174, 217.0412, 260.6771, 158.2825, 168.4107, 332.2883, 133.2775, 98.9148, 217.6344],
                         aszendent: 269.4588, mc: 201.3829, haeuser: [269.4588, 306.9627, 347.4156, 21.3829, 47.4790, 68.9913, 89.4588, 126.9627, 167.4156, 201.3829, 227.4790, 248.9913]),
        ReferenzHoroskop(name: "Quito, Äquator", ortszeit: "2010-02-14 09:09", zone: "America/Guayaquil", breite: -0.1807, laenge: -78.4678, utc: 1266156540,
                         koerper: [325.7736, 330.8745, 306.0811, 333.8617, 124.0237, 336.3950, 183.7663, 354.8733, 326.1450, 274.7372, 289.2746],
                         aszendent: 8.9941, mc: 277.5995, haeuser: [8.9941, 40.6618, 69.8951, 97.5995, 125.9211, 156.5446, 188.9941, 220.6618, 249.8951, 277.5995, 305.9211, 336.5446]),
    ]

    static let tage: [ReferenzTag] = [
        ReferenzTag(name: "Wien 18.12.2026", zone: "Europe/Vienna", breite: 48.2082, laenge: 16.3738, beginn: 1797548400, ende: 1797634800,
                    sonneAuf: [1797576027], sonneUnter: [1797606097], mondAuf: [1797591946], mondUnter: [1797550982], phase: 98.5132, beleuchtet: 0.5752),
        ReferenzTag(name: "Wien, Beginn der Sommerzeit", zone: "Europe/Vienna", breite: 48.2082, laenge: 16.3738, beginn: 1806188400, ende: 1806271200,
                    sonneAuf: [1806208902], sonneUnter: [1806254310], mondAuf: [1806191095], mondUnter: [1806218244], phase: 247.0584, beleuchtet: 0.6954),
        ReferenzTag(name: "Wien, Ende der Sommerzeit", zone: "Europe/Vienna", breite: 48.2082, laenge: 16.3738, beginn: 1792879200, ende: 1792969200,
                    sonneAuf: [1792906130], sonneUnter: [1792943258], mondAuf: [1792940550], mondUnter: [1792902752], phase: 163.4205, beleuchtet: 0.9783),
        ReferenzTag(name: "New York", zone: "America/New_York", breite: 40.7128, laenge: -74.006, beginn: 1783137600, ende: 1783224000,
                    sonneAuf: [1783157413], sonneUnter: [1783211433], mondAuf: [1783221295], mondUnter: [1783173198], phase: 226.4843, beleuchtet: 0.8450),
        ReferenzTag(name: "Sydney", zone: "Australia/Sydney", breite: -33.8688, laenge: 151.2093, beginn: 1798030800, ende: 1798117200,
                    sonneAuf: [1798051325], sonneUnter: [1798103213], mondAuf: [1798105015], mondUnter: [1798049528], phase: 172.5744, beleuchtet: 0.9944),
        ReferenzTag(name: "Tromsø, Polarnacht", zone: "Europe/Oslo", breite: 69.6492, laenge: 18.9553, beginn: 1797807600, ende: 1797894000,
                    sonneAuf: [], sonneUnter: [], mondAuf: [], mondUnter: [], phase: 136.5896, beleuchtet: 0.8624),
        ReferenzTag(name: "Tromsø, Mitternachtssonne", zone: "Europe/Oslo", breite: 69.6492, laenge: 18.9553, beginn: 1781992800, ende: 1782079200,
                    sonneAuf: [], sonneUnter: [], mondAuf: [1782037062], mondUnter: [1781995038], phase: 78.0146, beleuchtet: 0.3974),
        ReferenzTag(name: "Reykjavík", zone: "Atlantic/Reykjavik", breite: 64.1466, laenge: -21.9426, beginn: 1782000000, ende: 1782086400,
                    sonneAuf: [1782010506], sonneUnter: [1782000235], mondAuf: [1782047611], mondUnter: [1782004283], phase: 79.0315, beleuchtet: 0.4061),
    ]
}
