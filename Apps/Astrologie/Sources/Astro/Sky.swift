import Foundation

/// Himmel per Kamera: Höhe/Azimut der Körper und Abbildung auf den Kamerabildschirm.
/// Geprüft gegen Swiss Ephemeris (tools/pruefung/).
public struct Horizontal: Equatable, Sendable {
    public var altitude: Double  // Grad über dem Horizont
    public var azimuth: Double   // Grad ab Nord über Ost
}

public enum Sky {
    static let rad = Double.pi / 180

    public static func horizontal(_ p: EclipticPosition, jdUT: Double, latitude: Double, longitude: Double, isMoon: Bool = false) -> Horizontal {
        let T = (jdUT - 2451545.0) / 36525.0
        let e = Ephemeris.obliquity(T) * rad, l = p.longitude * rad, b = p.latitude * rad
        let ra = atan2(sin(l) * cos(e) - tan(b) * sin(e), cos(l))
        let dec = asin(sin(b) * cos(e) + cos(b) * sin(e) * sin(l))
        let H = (Ephemeris.apparentSiderealTime(jdUT) + longitude) * rad - ra, phi = latitude * rad
        var alt = asin(sin(phi) * sin(dec) + cos(phi) * cos(dec) * cos(H)) / rad
        let az = atan2(-cos(dec) * sin(H), sin(dec) * cos(phi) - cos(dec) * sin(phi) * cos(H)) / rad
        if isMoon {
            // Parallaxe: Der Mond ist nah, von der Erdoberfläche steht er bis zu 1° tiefer als vom Erdmittelpunkt.
            let sinP = p.distance > 0 ? 4.263521e-5 / p.distance : 0.016593
            alt = atan2(sin(alt * rad) - sinP, cos(alt * rad)) / rad
        }
        return Horizontal(altitude: alt, azimuth: Ephemeris.norm(az))
    }

    /// Alle Körper (ohne Mondknoten) am Himmel des Nutzers.
    public static func now(_ date: Date, latitude: Double, longitude: Double) -> [Body: Horizontal] {
        let jd = Ephemeris.julianDay(date)
        var out: [Body: Horizontal] = [:]
        for (b, p) in Ephemeris.positions(at: date) where b != .node {
            out[b] = horizontal(p, jdUT: jd, latitude: latitude, longitude: longitude, isMoon: b == .moon)
        }
        return out
    }

    /// Bildschirmpunkt (0…1, 0…1; Mitte 0,5/0,5) eines Himmelspunkts für eine Kamera mit Blickrichtung
    /// (Azimut, Höhe), Drehung um die Blickachse (roll) und horizontalem Bildwinkel. nil = hinter der Kamera.
    public static func project(_ target: Horizontal, cameraAzimuth: Double, cameraAltitude: Double, roll: Double = 0,
                               horizontalFOV: Double = 60, aspect: Double = 844.0 / 390.0) -> (x: Double, y: Double)? {
        func vec(_ az: Double, _ alt: Double) -> (Double, Double, Double) {   // Ost, Nord, Oben
            (cos(alt * rad) * sin(az * rad), cos(alt * rad) * cos(az * rad), sin(alt * rad))
        }
        let t = vec(target.azimuth, target.altitude)
        let f = vec(cameraAzimuth, cameraAltitude)
        // rechts = Blick × Oben (waagrecht), hoch = rechts × Blick
        var r = (f.1 * 1 - f.2 * 0, f.2 * 0 - f.0 * 1, 0.0)
        let rn = (r.0 * r.0 + r.1 * r.1).squareRoot()
        if rn < 1e-9 { r = (cos(cameraAzimuth * rad), -sin(cameraAzimuth * rad), 0) } else { r = (r.0 / rn, r.1 / rn, 0) }
        let u = (r.1 * f.2 - r.2 * f.1, r.2 * f.0 - r.0 * f.2, r.0 * f.1 - r.1 * f.0)
        let z = t.0 * f.0 + t.1 * f.1 + t.2 * f.2
        guard z > 0.05 else { return nil }
        var x = (t.0 * r.0 + t.1 * r.1 + t.2 * r.2) / z
        var y = (t.0 * u.0 + t.1 * u.1 + t.2 * u.2) / z
        let c = cos(roll * rad), s = sin(roll * rad)
        (x, y) = (x * c + y * s, -x * s + y * c)
        let half = tan(horizontalFOV / 2 * rad)
        return (0.5 + x / (2 * half), 0.5 - y / (2 * half * aspect))
    }
}
