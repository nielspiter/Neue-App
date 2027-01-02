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
    let pillarWidth: CGFloat
    let pillarTop: CGFloat
    let pillarHeight: CGFloat
    let ringMid: CGPoint
    let ring: CGFloat
    let ok: CGFloat
    /// Abstand der Pfeile von der Mitte.
    let reach: CGFloat
    /// Mitten von Quelle, Ziffern, Zurück, Start: vier Tasten mit eigener Fläche rund um den Ring.
    let corners: [CGPoint]
    let cornerSize: CGSize
    let rowY: CGFloat
    /// Zeichen und bis zu zwei Zeilen Wort; auf 320 × 568 etwas niedriger.
    let rowHeight: CGFloat
    /// Oberkante der Leiste hinter der unteren Reihe: Fläche und Linie trennen „Apps“, „Große Tasten“ und „Tastatur“ von den Tasten.
    let barTop: CGFloat
    let digits: CGRect
    let colorsY: CGFloat
    let colorFace: CGFloat

    init(size: CGSize, safeTop: CGFloat, large: Bool) {
        // iPad und sehr breite Fenster: 393 breit, mittig.
        let width: CGFloat = size.width > 500 ? 393 : size.width
        let small = size.height < 750
        // 320 pt: iPhone SE und mini mit größerer Anzeige. Schmalere Säulen, kleinerer Ring, sonst dieselbe Aufteilung.
        let narrow = width < 360
        self.width = width
        height = size.height
        self.large = large
        self.small = small
        pillarWidth = narrow ? 0.27 * width : 108
        headY = safeTop + 22

        // Luft zwischen den Ecktasten und der unteren Reihe; die Leiste beginnt in ihrer Mitte.
        var rowAir: CGFloat = 8
        // Zwischen „Ein / Aus“ und den Säulen, zwischen Säulen und Ziffern und unter den Ziffern liegen überall mindestens 8 pt.
        if small && size.height - safeTop < 600 {
            // 320 × 568: Alles rückt zusammen, die Säulen nehmen auf, was übrig ist.
            let more = size.height - 568
            pillarTop = safeTop + 52
            pillarHeight = 185 + more
            ring = large ? 88 : 94
            ok = 44
            cornerSize = large ? CGSize(width: 78, height: 54) : CGSize(width: 74, height: 52)
            // Zwei Zeilen Wort enden 12 pt über dem Rand, und über der Reihe bleibt Luft bis zu „Zurück“ und „Start“.
            rowY = 526 + more
            digits = CGRect(x: 16, y: 265 + more, width: width - 32, height: 182)
            // Sichtbar sind die Farbtasten 36 pt hoch, antippen lassen sich 44.
            colorFace = 36
            colorsY = 451 + more
        } else {
            // Alles hängt am unteren Rand. Was auf großen iPhones unter der Kopfzeile übrig wäre, teilen sich Säulen, Ring und Ecktasten:
            // Ein leerer Streifen dort sah aus, als fehle etwas.
            let drop = size.height - (small ? 667 : 852)
            let top: CGFloat = (small ? (large ? 64 : 68) : 112) + drop
            let full: CGFloat = small ? (large ? 196 : 214) : 300
            // Zu wenig Höhe: erst die Luft über der unteren Reihe nehmen, dann die Säulen kürzen.
            let missing = max(0, safeTop + (small ? 52 : 53) - top)
            let lift = min(small ? 4 : 10, missing)
            let down = drop + lift
            let spare: CGFloat = small ? 0 : min(max(0, top - safeTop - 61), 110), up = 0.45 * spare
            rowAir += min(8, 0.2 * spare)
            pillarTop = top + missing - spare
            pillarHeight = full - (missing - lift) + spare - up
            colorFace = Self.colorHeight
            if small {
                ring = large ? (narrow ? 92 : 100) : (narrow ? 104 : 116)
                ok = large ? 44 : (narrow ? 46 : 48)
                cornerSize = large ? CGSize(width: 92, height: 66) : CGSize(width: 84, height: 60)
                rowY = (large ? 620 : 625) + drop
                digits = CGRect(x: 16, y: 298 + down, width: width - 32, height: 216)
                colorsY = 522 + down
            } else {
                ring = (large ? 112 : 132) + 0.15 * spare
                ok = (large ? 50 : 54) + 0.06 * spare
                cornerSize = large ? CGSize(width: 92, height: 68) : CGSize(width: 84, height: 64)
                rowY = (large ? 780 : 796) + drop
                digits = CGRect(x: 16, y: 432 + down - up, width: width - 32, height: 234 + up)
                colorsY = 678 + down
            }
        }
        // Der Ring steht mitten zwischen Säulen und unterer Reihe, die vier Tasten füllen die Ecken dieses Felds.
        let row: CGFloat = large && rowY + 44 <= size.height ? 76 : 60
        rowHeight = row
        let top: CGFloat = pillarTop + pillarHeight + 8, bottom: CGFloat = rowY - row / 2 - rowAir
        // 320 × 568: Die Farbtasten reichen fast bis an die Reihe.
        barTop = rowY - row / 2 - (colorFace < Self.colorHeight ? 2 : rowAir / 2)
        ringMid = CGPoint(x: width / 2, y: (top + bottom) / 2)
        // Außen bündig mit den Säulen; auf 320 pt rücken sie 4 pt weiter nach außen, damit die Wörter passen.
        let x: CGFloat = (narrow ? 12 : 16) + cornerSize.width / 2
        let ys: [CGFloat] = [top + cornerSize.height / 2, bottom - cornerSize.height / 2]
        corners = ys.flatMap { [CGPoint(x: x, y: $0), CGPoint(x: width - x, y: $0)] }
        reach = large ? (ring + ok) / 2 : ring * 0.706
    }

    var pillarSize: CGSize { CGSize(width: pillarWidth, height: pillarHeight) }
    var channel: CGRect { CGRect(origin: CGPoint(x: 16, y: pillarTop), size: pillarSize) }
    var volume: CGRect { CGRect(origin: CGPoint(x: width - 16 - pillarWidth, y: pillarTop), size: pillarSize) }
    /// Platz zwischen den Säulen.
    var gap: CGFloat { width - 32 - 2 * pillarWidth }

    /// Stumm: eine große Taste, Unterkante bündig mit den Säulen.
    var mute: CGRect {
        let h: CGFloat = small ? (pillarHeight < 200 ? 80 : 92) : 128 + 0.3 * max(0, pillarHeight - 300), w = min(108, gap - 16)
        return CGRect(x: (width - w) / 2, y: pillarTop + pillarHeight - h, width: w, height: h)
    }
    /// Der gezeichnete Fernseher: eine kleine Anzeige über „Stumm“, zusammen mit seiner Zeile mitten im Platz darüber.
    var tv: CGRect {
        let w: CGFloat = small ? 88 : min(gap - 20, 120), h: CGFloat = small ? 56 : w * 0.65
        let free: CGFloat = pillarHeight - mute.height - 1.1 * h - Self.stateGap - stateHeight
        return CGRect(x: (width - w) / 2, y: pillarTop + free / 2, width: w, height: h)
    }
    /// Unter seinen Füßchen: „Verbunden“ oder ein kurzer Fehler.
    var state: CGRect { CGRect(x: (width - gap) / 2 + 5, y: tv.minY + 1.1 * tv.height + Self.stateGap, width: gap - 10, height: stateHeight) }
    private var stateHeight: CGFloat { small ? 36 : 40 }
    private static let stateGap: CGFloat = 4
    /// Ausgeschaltet, statt „Stumm“: der Satz, was hilft, unter den Füßchen bis zur Unterkante der Säulen.
    var say: CGRect {
        let top = tv.maxY + 0.1 * tv.height + (small ? 12 : 20)
        return CGRect(x: (width - gap + 14) / 2, y: top, width: gap - 14, height: pillarTop + pillarHeight - top)
    }
    /// Ohne Verbindung: die Meldung an der Stelle von Ring und Ecktasten, so groß wie Ziffern und Farbtasten zusammen.
    var notice: CGRect { CGRect(x: digits.minX, y: digits.minY, width: digits.width, height: colorsY + Self.colorHeight - digits.minY) }
    static let colorHeight: CGFloat = 44
}

/// Maße der Tafel, nach denselben Regeln. Nichts rollt, auch nicht auf dem kleinsten iPhone mit größter Schrift.
struct TafelLayout: Equatable {
    let width: CGFloat
    let height: CGFloat
    let large: Bool
    let small: Bool
    let headY: CGFloat
    /// Fernseher oben links (kleines iPhone: zwischen Titel und Schloss).
    let tv: CGRect
    /// „Stumm“ und an derselben Stelle „Ton einschalten“, „Prüfen“ oder „Koppeln“: neben dem Fernseher, auf dem kleinen iPhone als Band
    /// darunter.
    let mute: CGRect
    /// Über „Stumm“ steht klein, welcher Fernseher es ist. Auf dem kleinen iPhone ist dafür kein Platz.
    let caption: CGRect?
    let volume: CGRect
    let channel: CGRect
    /// Lieblingssender; leer, wenn die Marke keine Sendernummern annimmt.
    let circles: [CGRect]
    let power: CGRect
    let backY: CGFloat
    let backHeight: CGFloat

    init(size: CGSize, safeTop: CGFloat, large: Bool, favourites: Bool = true) {
        let width: CGFloat = size.width > 500 ? 393 : size.width, w = width - 32
        self.width = width
        height = size.height
        self.large = large
        small = size.height < 750
        // Ein/Aus rückt an die Stelle der Lieblingssender, wenn es keine gibt: kein Loch.
        let side: CGFloat, rowY: CGFloat, powerGap: CGFloat, powerHeight: CGFloat
        if size.height < 750 {
            let tiny = size.height - safeTop < 600
            let h: CGFloat = tiny ? 97 : (large ? 118 : 100)
            headY = safeTop + 30
            tv = CGRect(x: width / 2 - 44, y: safeTop + 2, width: 88, height: 56)
            mute = CGRect(x: 16, y: safeTop + 74, width: w, height: 44)
            caption = nil
            volume = CGRect(x: 16, y: safeTop + 128, width: w, height: h)
            channel = CGRect(x: 16, y: safeTop + 128 + h + 8, width: w, height: h)
            side = tiny ? 88 : min(96, (w - 16) / 3)
            rowY = channel.maxY + (tiny ? 8 : 10)
            powerGap = tiny ? 12 : 16
            powerHeight = tiny ? 52 : (large ? 64 : 68)
            backHeight = tiny ? 44 : 48
            backY = size.height - (tiny ? 28 : 35)
        } else {
            let drop = size.height - 852
            let first: CGFloat = (large ? 210 : 214) + drop
            // Der Fernseher (72 pt und seine Füßchen) steht mitten zwischen Titel und erster Taste, mit mindestens 16 pt Luft auf jeder Seite.
            let title = safeTop + 24 + (large ? 20 : 18), high: CGFloat = 72 * 1.1
            let down = drop + min(max(0, title + high + 32 - first), large ? 26 : 36)
            let h: CGFloat = large ? 148 : 132
            headY = safeTop + 24
            tv = CGRect(x: 24, y: title + (first - drop + down - title - high) / 2, width: 112, height: 72)
            let x = tv.maxX + 20
            // Unterkante auf der Höhe der Füßchen.
            mute = CGRect(x: x, y: tv.maxY + 7 - 56, width: width - 24 - x, height: 56)
            caption = CGRect(x: x, y: mute.minY - 40, width: mute.width, height: 36)
            volume = CGRect(x: 16, y: (large ? 210 : 214) + down, width: w, height: h)
            channel = CGRect(x: 16, y: (large ? 366 : 356) + down, width: w, height: h)
            side = min(large ? 112 : 115, (w - 16) / 3)
            rowY = (large ? 526 : 504) + down
            powerGap = 28
            powerHeight = large ? 78 : 92
            backHeight = 56
            backY = (large ? 798 : 796) + drop
        }
        circles = favourites ? (0..<3).map { CGRect(x: 16 + (w - side) / 2 * CGFloat($0), y: rowY, width: side, height: side) } : []
        power = CGRect(x: 16, y: (favourites ? rowY + side : channel.maxY) + powerGap, width: w, height: powerHeight)
    }
}
