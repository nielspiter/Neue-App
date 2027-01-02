import CoreGraphics

/// Neue Gestaltung (`LookVariant.bold`): alle Farben als waagerechte Stofflagen übereinander. Reine Rechnung ohne Oberfläche, getestet.
struct StapelLayout: Equatable {
    /// So tief liegen die Zacken einer Lage auf der nächsten.
    static let overlap: CGFloat = 5
    /// Mindestens so hoch: Unter den Zacken der Lage darüber bleibt um den Namen herum Luft. Passt das nicht, rollt die Seite.
    static let smallest: CGFloat = 29
    static let largest: CGFloat = 40
    /// Höhe einer Lage mit Teil.
    static let openTarget: CGFloat = 84
    static let openSmallest: CGFloat = 62

    /// Sichtbare Höhe jeder Lage, von oben nach unten.
    let heights: [CGFloat]
    private let open: Set<Int>

    private init(heights: [CGFloat], open: Set<Int>) {
        self.heights = heights
        self.open = open
    }

    /// Gleich hohe Lagen ohne Teile, für den Vergleich zweier Typen.
    static func even(count: Int, height: CGFloat) -> StapelLayout {
        StapelLayout(heights: Array(repeating: height, count: max(count, 0)), open: [])
    }

    /// `open`: Lagen, an denen ein Teil liegt. Sie sind höher; was übrig bleibt, teilen sich die anderen.
    init(count: Int, open: Set<Int>, available: CGFloat) {
        let valid: Set<Int> = open.filter { (0..<max(count, 0)).contains($0) }
        self.open = valid
        let opened: Int = valid.count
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
        heights = (0..<count).map { valid.contains($0) ? tall : plain }
    }

    var total: CGFloat { heights.isEmpty ? 0 : heights.reduce(0, +) + Self.overlap }

    /// Ragt der Stapel über `edge` hinaus, wachsen die schmalen Lagen davor ein wenig, bis genau dort eine Lage endet. So steht am Rand des
    /// ersten Blicks kein halber Name.
    func aligned(to edge: CGFloat) -> StapelLayout {
        guard total > edge + 0.5 else { return self }
        var sum: CGFloat = 0
        var whole = 0
        for height in heights {
            guard sum + height <= edge else { break }
            sum += height
            whole += 1
        }
        let plain: [Int] = (0..<whole).filter { !open.contains($0) }
        guard !plain.isEmpty else { return self }
        let extra: CGFloat = (edge - sum) / CGFloat(plain.count)
        var grown: [CGFloat] = heights
        for index in plain { grown[index] += extra }
        return StapelLayout(heights: grown, open: open)
    }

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
