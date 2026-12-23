import CoreGraphics

/// Maße des Pults auf dem ganzen Bildschirm (Ursprung oben links, mit Statusleiste). Reine Rechnung, damit Tests jede Größe
/// prüfen: nichts überlappt, alles bleibt auf dem Schirm, jede Tippfläche hat mindestens 44 pt.
struct PultLayout: Equatable {
    let width: CGFloat
    let height: CGFloat
    /// Bedienungshilfen-Schrift.
    let large: Bool
    /// iPhone mit weniger als 750 pt Höhe.
    let small: Bool

    /// Mitte der Kopfzeile.
    let headY: CGFloat
    let pillarTop: CGFloat
    let pillarHeight: CGFloat
    let ringMid: CGPoint
    let ring: CGFloat
    let ok: CGFloat
    /// Abstand der Pfeile von der Mitte.
    let reach: CGFloat
    /// Quelle, Ziffern, Zurück, Start.
    let corners: [CGPoint]
    let rowY: CGFloat
    let digits: CGRect
    let colorsY: CGFloat

    static let pillarWidth: CGFloat = 108

    init(size: CGSize, safeTop: CGFloat, large: Bool) {
        // iPad und sehr breite Fenster: 393 breit, mittig.
        width = size.width > 500 ? 393 : size.width
        height = size.height
        self.large = large
        small = size.height < 750

        // Alles hängt am unteren Rand: Auf höheren Geräten wächst nur der Platz unter der Kopfzeile.
        let drop = size.height - (small ? 667 : 852)
        let top = (small ? (large ? 64 : 68) : 112) + drop
        let full: CGFloat = small ? (large ? 196 : 214) : 300
        // Zu wenig Höhe: erst die Luft über der unteren Reihe nehmen, dann die Säulen kürzen.
        let missing = max(0, safeTop + (small ? (large ? 44 : 48) : 53) - top)
        let lift = min(small ? 6 : 10, missing)
        let down = drop + lift
        headY = safeTop + 22
        pillarTop = top + missing
        pillarHeight = full - (missing - lift)

        let mid = width / 2
        if small {
            ring = large ? 100 : 118
            ok = large ? 44 : 48
            ringMid = CGPoint(x: mid, y: (large ? 440 : 421) + down)
            let x: CGFloat = large ? 56 : 44
            let ys: [CGFloat] = large ? [302, 538] : [326, 516]
            corners = ys.flatMap { [CGPoint(x: x, y: $0 + down), CGPoint(x: size.width > 500 ? 393 - x : size.width - x, y: $0 + down)] }
            rowY = (large ? 622 : 630) + drop
            digits = CGRect(x: 16, y: 298 + down, width: width - 32, height: 216)
            colorsY = 522 + down
        } else {
            ring = large ? 116 : 136
            ok = large ? 50 : 54
            ringMid = CGPoint(x: mid, y: (large ? 582 : 588) + down)
            let x: CGFloat = large ? 52 : 48
            let ys: [CGFloat] = large ? [456, 688] : [464, 712]
            corners = ys.flatMap { [CGPoint(x: x, y: $0 + down), CGPoint(x: size.width > 500 ? 393 - x : size.width - x, y: $0 + down)] }
            rowY = (large ? 780 : 796) + drop
            digits = CGRect(x: 16, y: 432 + down, width: width - 32, height: 234)
            colorsY = 678 + down
        }
        reach = large ? (ring + ok) / 2 : ring * 0.706
    }

    var pillarSize: CGSize { CGSize(width: Self.pillarWidth, height: pillarHeight) }
    var channel: CGRect { CGRect(origin: CGPoint(x: 16, y: pillarTop), size: pillarSize) }
    var volume: CGRect { CGRect(origin: CGPoint(x: width - 16 - Self.pillarWidth, y: pillarTop), size: pillarSize) }
    /// Platz zwischen den Säulen.
    var gap: CGFloat { width - 32 - 2 * Self.pillarWidth }

    /// Stumm: Unterkante bündig mit den Säulen.
    var mute: CGRect {
        let h: CGFloat = small ? 56 : 64
        return CGRect(x: width / 2 - 54, y: pillarTop + pillarHeight - h, width: 108, height: h)
    }
    var tv: CGRect {
        let w = min(gap - 20, 150), h = small ? w * 0.71 : w * 0.768
        return CGRect(x: (width - w) / 2, y: pillarTop + (pillarHeight - mute.height - h - 10) / 2, width: w, height: h)
    }
    var cornerSize: CGSize { CGSize(width: large ? 90 : 64, height: 64) }
    var rowHeight: CGFloat { large ? 64 : 56 }
    static let colorHeight: CGFloat = 44
}

/// Maße der Tafel, nach denselben Regeln.
struct TafelLayout: Equatable {
    let width: CGFloat
    let height: CGFloat
    let large: Bool
    let small: Bool
    let headY: CGFloat
    /// Fernseher oben links (kleines iPhone: zwischen Titel und Schloss).
    let tv: CGRect
    let volume: CGRect
    let channel: CGRect
    let circles: [CGRect]
    let power: CGRect
    let backY: CGFloat

    init(size: CGSize, safeTop: CGFloat, large: Bool) {
        width = size.width > 500 ? 393 : size.width
        height = size.height
        self.large = large
        // Mit größter Schrift gelten auch auf dem kleinen iPhone die großen Maße; dort rollt die Seite.
        small = size.height < 750 && !large
        let w = width - 32
        if small {
            let drop = size.height - 667 + max(0, safeTop - 20)
            headY = safeTop + 23
            tv = CGRect(x: width / 2 - 44, y: safeTop + 2, width: 84, height: 54)
            volume = CGRect(x: 16, y: 132 + drop, width: w, height: 100)
            channel = CGRect(x: 16, y: 240 + drop, width: w, height: 100)
            circles = Self.circles(96, y: 350 + drop, width: width)
            power = CGRect(x: 16, y: 460 + drop, width: w, height: 68)
            backY = min(632 + drop, size.height - 30)
        } else {
            let drop = size.height - 852
            headY = safeTop + 24
            tv = CGRect(x: 24, y: safeTop + 53, width: 112, height: 72)
            let first = (large ? 210 : 214) + drop
            let down = drop + min(max(0, tv.maxY + 18 - first), large ? 26 : 36)
            let h: CGFloat = large ? 148 : 132
            volume = CGRect(x: 16, y: (large ? 210 : 214) + down, width: w, height: h)
            channel = CGRect(x: 16, y: (large ? 366 : 356) + down, width: w, height: h)
            circles = Self.circles(min(large ? 112 : 115, (w - 16) / 3), y: (large ? 526 : 504) + down, width: width)
            power = CGRect(x: 16, y: (large ? 650 : 630) + down, width: w, height: large ? 84 : 92)
            backY = (large ? 798 : 796) + drop
        }
    }

    private static func circles(_ d: CGFloat, y: CGFloat, width: CGFloat) -> [CGRect] {
        (0..<3).map { CGRect(x: 16 + (width - 32 - d) / 2 * CGFloat($0), y: y, width: d, height: d) }
    }
}
