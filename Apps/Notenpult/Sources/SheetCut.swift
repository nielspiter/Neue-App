import Foundation

/// Wo auf einem Foto das Notenblatt liegt, wenn sich seine Zeilen nicht sicher lesen lassen: wie schief es liegt und welcher Ausschnitt
/// übrig bleibt, wenn der Tisch wegfällt. Gemessen wird am Druck, nicht an der Papierkante: Alles, was wie Druck aussieht, bleibt im
/// Ausschnitt. So kann eine falsch erkannte Kante nie Noten abschneiden. Ohne Ansicht, damit es prüfbar ist.
struct SheetCut: Equatable {
    /// Anstieg der Notenlinien auf dem Foto; positiv = nach rechts fallend.
    let slope: Double
    /// Ausschnitt im gerade gedrehten Bild, in Punkten des Rasters; der Ursprung ist die Bildmitte.
    let frame: CGRect
    /// Größe des Rasters.
    let map: CGSize

    var angle: Double { atan(slope) }

    /// `nil` = nicht sicher: Dann bleibt das ganze Foto stehen, wie es ist.
    init?(_ map: GrayMap) {
        let print = PrintMap(map)
        guard let slope = print.slope(), let box = print.box(slope) else { return nil }
        let size = CGSize(width: map.width, height: map.height)
        // Etwas Luft um den Druck; liegt das Blatt am Bildrand, weniger. Der Ausschnitt reicht nie über das Foto hinaus.
        for share in [0.03, 0.02, 0.01, 0.004] {
            let air = CGFloat(share) * size.width
            let cut = SheetCut(slope: slope, frame: box.insetBy(dx: -air, dy: -air), map: size)
            if cut.isInside {
                self = cut
                return
            }
        }
        return nil
    }

    init(slope: Double, frame: CGRect, map: CGSize) {
        self.slope = slope
        self.frame = frame
        self.map = map
    }

    /// Punkt des Fotos (Raster, Ursprung oben links) im geraden Bild.
    func straight(_ p: CGPoint) -> CGPoint {
        let x = Double(p.x - map.width / 2), y = Double(p.y - map.height / 2), c = cos(angle), s = sin(angle)
        return CGPoint(x: x * c + y * s, y: y * c - x * s)
    }

    private func photo(_ p: CGPoint) -> CGPoint {
        let x = Double(p.x), y = Double(p.y), c = cos(angle), s = sin(angle)
        return CGPoint(x: x * c - y * s + Double(map.width) / 2, y: x * s + y * c + Double(map.height) / 2)
    }

    private var isInside: Bool {
        [CGPoint(x: frame.minX, y: frame.minY), CGPoint(x: frame.maxX, y: frame.minY), CGPoint(x: frame.minX, y: frame.maxY), CGPoint(x: frame.maxX, y: frame.maxY)]
            .map(photo).allSatisfy { $0.x >= 0 && $0.x <= map.width && $0.y >= 0 && $0.y <= map.height }
    }

    /// Obere Kante eines Abschnitts (Anteil der Fotohöhe) als Anteil des Ausschnitts. Auf dem schiefen Foto liegt sie dort, wo die erste
    /// Notenzeile am höchsten ist: links, wenn die Linien nach rechts fallen, sonst rechts.
    func start(_ top: Double) -> Double {
        let y = top * Double(map.height) - Double(map.height) / 2, c = cos(angle), s = sin(angle)
        let edge = Double(slope > 0 ? frame.minX : frame.maxX)
        let x: Double = (edge - y * s) / c
        let v: Double = y * c - x * s
        return min(1, max(0, (v - Double(frame.minY)) / Double(max(frame.height, 1))))
    }
}
