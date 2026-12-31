import CoreGraphics

/// Neue Gestaltung (`LookVariant.bold`): alle Farben als waagerechte Stofflagen übereinander. Reine Rechnung ohne Oberfläche, getestet.
struct StapelLayout: Equatable {
    /// So tief liegen die Zacken einer Lage auf der nächsten.
    static let overlap: CGFloat = 5
    static let smallest: CGFloat = 21
    static let largest: CGFloat = 40
    /// Höhe einer Lage mit Teil: im Entwurf 99 Punkte.
    static let openTarget: CGFloat = 100
    static let openSmallest: CGFloat = 68

    /// Sichtbare Höhe jeder Lage, von oben nach unten.
    let heights: [CGFloat]

    /// `open`: Lagen, an denen ein Teil liegt. Sie sind höher; was übrig bleibt, teilen sich die anderen.
    init(count: Int, open: Set<Int>, available: CGFloat) {
        let opened: Int = open.filter { (0..<count).contains($0) }.count
        let closed: Int = count - opened
        guard count > 0 else {
            heights = []
            return
        }
        let room: CGFloat = max(0, available - Self.overlap)
        var plain: CGFloat = 0
        if closed > 0 {
            let share: CGFloat = (room - CGFloat(opened) * Self.openTarget) / CGFloat(closed)
            plain = min(max(share, Self.smallest), Self.largest)
        }
        var tall: CGFloat = Self.openTarget
        if opened > 0 {
            let left: CGFloat = (room - CGFloat(closed) * plain) / CGFloat(opened)
            tall = min(max(left, Self.openSmallest), Self.openTarget + 24)
        }
        heights = (0..<count).map { open.contains($0) ? tall : plain }
    }

    var total: CGFloat { heights.isEmpty ? 0 : heights.reduce(0, +) + Self.overlap }

    /// Die Lage unter dem Finger. Knapp daneben zählt die nächstliegende, denn eine Lage ist schmaler als eine Fingerkuppe.
    func index(at y: CGFloat) -> Int? {
        guard !heights.isEmpty else { return nil }
        var edge: CGFloat = 0
        for (index, height) in heights.enumerated() {
            edge += height
            if y < edge { return index }
        }
        return heights.count - 1
    }

    /// Breite des Fotos: Es ist ganz zu sehen, solange es höchstens gut die Hälfte der Zeile braucht.
    static func photoWidth(row: CGFloat, height: CGFloat, image: CGSize) -> CGFloat {
        guard image.width > 0, image.height > 0 else { return min(height, row * 0.56) }
        return min(height * image.width / image.height, row * 0.56)
    }
}
