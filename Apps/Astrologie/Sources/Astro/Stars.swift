import Foundation

/// Die hellsten Fixsterne für das Himmelsbild (Helligkeit bis 3,9). Orte für das Jahr 2000: Bis 2050 wandern sie um höchstens 0,7°,
/// im Bild rund drei Punkte. Mit der Deutung haben sie nichts zu tun.
enum BrightStars {
    struct Star: Equatable, Sendable {
        /// Rektaszension und Deklination in Grad.
        let ra: Double, dec: Double
        /// Scheinbare Helligkeit: je kleiner, desto heller (Sirius −1,44).
        let magnitude: Double
    }

    static let all: [Star] = table.map { Star(ra: $0.0, dec: $0.1, magnitude: $0.2) }

    /// Höhe und Himmelsrichtung über einem Ort.
    static func horizontal(_ star: Star, jdUT: Double, latitude: Double, longitude: Double) -> Horizontal {
        let rad = Double.pi / 180
        let turn = (Ephemeris.apparentSiderealTime(jdUT) + longitude - star.ra) * rad
        let dec = star.dec * rad, phi = latitude * rad
        let up = sin(phi) * sin(dec) + cos(phi) * cos(dec) * cos(turn)
        let east = -cos(dec) * sin(turn)
        let north = sin(dec) * cos(phi) - cos(dec) * sin(phi) * cos(turn)
        return Horizontal(altitude: asin(max(-1, min(1, up))) / rad, azimuth: Ephemeris.norm(atan2(east, north) / rad))
    }

    /// Schwächste Helligkeit, die bei diesem Sonnenstand zu sehen ist; am Tag kein Stern.
    static func faintest(sunAltitude: Double) -> Double {
        guard sunAltitude < -5 else { return -9 }
        return min(3.9, (-sunAltitude - 5) / 9 * 3.9)
    }

    /// Alle Sterne, die am Ort gerade über dem Horizont und hell genug sind.
    static func visible(at date: Date, latitude: Double, longitude: Double, sunAltitude: Double) -> [(pos: Horizontal, magnitude: Double)] {
        let limit = faintest(sunAltitude: sunAltitude), jd = Ephemeris.julianDay(date)
        var out: [(pos: Horizontal, magnitude: Double)] = []
        for star in all where star.magnitude <= limit {
            let pos = horizontal(star, jdUT: jd, latitude: latitude, longitude: longitude)
            if pos.altitude > 1 { out.append((pos: pos, magnitude: star.magnitude)) }
        }
        return out
    }

    /// Rektaszension, Deklination, Helligkeit (Hipparcos-Katalog).
    private static let table: [(Double, Double, Double)] = [
        (101.29, -16.72, -1.44), (95.99, -52.70, -0.62), (213.92, 19.18, -0.05), (219.90, -60.83, -0.01), (279.23, 38.78, 0.03),
        (79.17, 46.00, 0.08), (78.63, -8.20, 0.18), (114.83, 5.22, 0.40), (24.43, -57.24, 0.45), (88.79, 7.41, 0.45),
        (210.96, -60.37, 0.61), (297.70, 8.87, 0.76), (186.65, -63.10, 0.77), (68.98, 16.51, 0.87), (201.30, -11.16, 0.98),
        (247.35, -26.43, 1.06), (116.33, 28.03, 1.16), (344.41, -29.62, 1.17), (310.36, 45.28, 1.25), (191.93, -59.69, 1.25),
        (152.09, 11.97, 1.36), (104.66, -28.97, 1.50), (113.65, 31.89, 1.58), (187.79, -57.11, 1.59), (263.40, -37.10, 1.62),
        (81.28, 6.35, 1.64), (81.57, 28.61, 1.65), (138.30, -69.72, 1.67), (84.05, -1.20, 1.69), (332.06, -46.96, 1.73),
        (85.19, -1.94, 1.74), (193.51, 55.96, 1.76), (276.04, -34.38, 1.79), (51.08, 49.86, 1.79), (165.93, 61.75, 1.81),
        (107.10, -26.39, 1.83), (206.89, 49.31, 1.85), (125.63, -59.51, 1.86), (89.88, 44.95, 1.90), (252.17, -69.03, 1.91),
        (99.43, 16.40, 1.93), (306.41, -56.74, 1.94), (37.95, 89.26, 1.97), (95.67, -17.96, 1.98), (141.90, -8.66, 1.99),
        (154.99, 19.84, 2.01), (31.79, 23.46, 2.01), (10.90, -17.99, 2.04), (283.82, -26.30, 2.05), (211.67, -36.37, 2.06),
        (2.10, 29.09, 2.07), (222.68, 74.16, 2.07), (17.43, 35.62, 2.07), (86.94, -9.67, 2.07), (263.73, 12.56, 2.08),
        (47.04, 40.96, 2.09), (30.97, 42.33, 2.10), (177.26, 14.57, 2.14), (120.90, -40.00, 2.21), (233.67, 26.71, 2.22),
        (200.98, 54.93, 2.23), (305.56, 40.26, 2.23), (137.00, -43.43, 2.23), (269.15, 51.49, 2.24), (10.13, 56.54, 2.24),
        (83.00, -0.30, 2.25), (2.29, 59.15, 2.28), (165.46, 56.38, 2.34), (221.25, 27.07, 2.35), (326.05, 9.88, 2.38),
        (6.57, -42.31, 2.40), (178.46, 53.69, 2.41), (257.59, -15.72, 2.43), (345.94, 28.08, 2.44), (319.64, 62.59, 2.45),
        (14.18, 60.72, 2.47), (346.19, 15.21, 2.49), (45.57, 4.09, 2.54), (83.18, -17.82, 2.58), (183.95, -17.54, 2.58),
        (236.07, 6.43, 2.63), (21.45, 60.24, 2.68), (296.56, 10.61, 2.72), (222.72, -16.04, 2.75), (265.87, 4.57, 2.76),
        (258.66, 14.39, 2.78), (82.06, -20.76, 2.81), (3.31, 15.18, 2.83), (56.87, 24.11, 2.85), (195.54, 10.96, 2.85),
        (44.57, -40.30, 2.88), (331.45, -0.32, 2.95), (59.51, -13.51, 2.97), (182.53, -22.62, 3.02), (292.68, 27.96, 3.05),
        (322.16, 70.56, 3.23), (284.74, 32.69, 3.25), (183.86, 57.03, 3.32), (28.60, 63.67, 3.37), (282.52, 33.36, 3.52),
        (57.29, 24.05, 3.62), (211.10, 64.38, 3.67), (298.83, 6.41, 3.71), (56.22, 24.11, 3.72), (56.46, 24.37, 3.87)
    ]
}
