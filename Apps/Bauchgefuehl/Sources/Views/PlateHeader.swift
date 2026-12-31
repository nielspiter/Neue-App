import SwiftUI
import PhotoCore

// Neue Gestaltung des Foto-Ergebnisses (`LookVariant.bold`): Das Bild steht oben, der Text darunter hat die ganze Breite.

/// Maße des Kopfes. Der Teller ist so groß, dass Frage, Antworten und der Satz, was zu tun ist, ohne Rollen darunter passen.
enum PlateSize {
    /// Sichtbare Höhe ohne Uhr und Home-Balken; darunter liegen iPhone SE und mini.
    static func isSmall(_ height: CGFloat) -> Bool { height > 0 && height < 740 }

    static func plate(_ height: CGFloat) -> CGFloat {
        guard height > 0 else { return 160 }
        if isSmall(height) { return height < 660 ? 116 : 140 }
        let grown: CGFloat = 240 + (height - 810) * 1.5
        return min(264, max(140, grown))
    }

    /// Im Bauch höchstens so groß, sonst reichte der Bauch um ihn herum bis unter die Uhr.
    static func inside(_ plate: CGFloat) -> CGFloat { min(plate, 176) }
}

/// Bauch und Teller als Kopf der Seite. Was passt, liegt im Bauch, alles andere wartet davor.
struct PlateHeader: View {
    let photo: UIImage?
    let isInside: Bool
    /// Platz für Uhr und Tasten darüber.
    let topInset: CGFloat
    let plate: CGFloat

    var body: some View {
        let size: CGFloat = isInside ? PlateSize.inside(plate) : plate
        let belly = ResultBelly(isInside: isInside, plate: size, topInset: topInset)
        VStack(spacing: 0) {
            Color.clear.frame(height: topInset + belly.room)
            PlatePhoto(image: photo, size: size, ring: 5)
                .padding(.horizontal, Pass.side)
                .frame(maxWidth: .infinity, alignment: isInside ? .leading : .trailing)
                .frame(height: size)
                // Hier endet auch der Bauch: Er läuft weich zum Rand aus und ragt nicht in den Text.
                .padding(.bottom, belly.room + 14)
        }
        .background { belly.fill(Pass.belly).accessibilityHidden(true) }
    }
}

/// Der Bauch neben dem Teller: dieselbe Kurve wie `BellyLine`, aber so gestreckt, dass die weiteste Stelle den Teller genau berührt
/// und die Linie unten am Seitenrand ausläuft.
struct ResultBelly: Shape {
    let isInside: Bool
    let plate: CGFloat
    let topInset: CGFloat

    private static let girth: Double = 0.53
    private static let apexQ: Double = 62 + 3 * girth
    /// Der Körper unter der Rundung; dort liegt die Linie schon außerhalb der Seite.
    private static let endQ: Double = 108
    private static let neck: CGFloat = 32
    private static let tail: CGFloat = -14

    /// Bei „Passt“ ist der Bauch größer als der Teller: So viel Platz bleibt über und unter ihm.
    var room: CGFloat { isInside ? plate * 0.15 : 0 }
    var apexY: CGFloat { topInset + room + plate / 2 }

    /// Weiteste Stelle: außen am Ring des Tellers, oder mit etwas Luft um ihn herum.
    func apexX(width: CGFloat) -> CGFloat {
        isInside ? Pass.side + plate + 30 : width - Pass.side - plate - 5
    }

    func x(atY y: CGFloat, width: CGFloat) -> CGFloat {
        let unit: CGFloat = plate * (isInside ? 0.0165 : 0.0118)
        let base: CGFloat = apexY - CGFloat(Self.apexQ) * unit
        var q: Double = Double((y - base) / unit)
        // Unter der Uhr bleibt die Linie am Hals.
        if q < BellyLine.chestQ, let throat = BellyLine.throat(base: base, unit: unit, clock: topInset - 52) {
            q = BellyLine.chestQ + (q - BellyLine.chestQ) * Double(unit / throat)
        }
        let widest: Double = Self.out(Self.apexQ)
        var share: Double = Self.out(q) / widest
        var from: CGFloat = Self.neck
        if q > Self.apexQ {
            let low: Double = Self.out(Self.endQ) / widest
            share = (share - low) / (1 - low)
            from = Self.tail
        }
        return from + (apexX(width: width) - from) * CGFloat(share)
    }

    private static func out(_ q: Double) -> Double { BellyLine.reach(q, girth: girth) - 13.3 }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX - 9, y: rect.minY))
        var y: CGFloat = 0
        while y < rect.height {
            path.addLine(to: CGPoint(x: rect.minX + x(atY: y, width: rect.width), y: rect.minY + y))
            y += 1.5
        }
        path.addLine(to: CGPoint(x: rect.minX + x(atY: rect.height, width: rect.width), y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX - 9, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Kein Urteil möglich: erst die sichere Antwort, dann drei Schritte zum besseren Foto.
struct UnreadableHelp: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let photo: UIImage?
    /// Was der Dienst zum Foto sagt; oft leer.
    let note: String
    let isFood: Bool
    let topInset: CGFloat
    let plate: CGFloat
    let isSmall: Bool

    static let steps = ["scan.tip.1", "scan.tip.2", "scan.tip.3"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if typeSize.isAccessibilitySize {
                Color.clear.frame(height: topInset + 8)
            } else {
                PlateHeader(photo: photo, isInside: false, topInset: topInset, plate: plate)
            }
            VStack(alignment: .leading, spacing: isSmall ? 10 : 14) {
                Text(T("result.unusable.title")).font(Pass.head(30, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                    .accessibilityAddTraits(.isHeader)
                if isFood { Text(T("todo.ask")).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink) }
                if !note.isEmpty { Text(note).font(Pass.body(16)).foregroundStyle(Pass.ink) }
                Text(T("result.unusable.steps")).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
                ForEach(Array(Self.steps.enumerated()), id: \.offset) { index, key in
                    step(index + 1, T(key))
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Pass.side)
            .padding(.top, isSmall ? 4 : 10)
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(verbatim: "\(number)")
                .font(Pass.capped(15, bold: true, upTo: .accessibilityMedium)).foregroundStyle(Pass.onButton)
                .padding(5)
                .frame(minWidth: 28, minHeight: 28)
                .background(Pass.button, in: Circle())
            Text(text).font(Pass.body(17)).foregroundStyle(Pass.ink)
        }
        .accessibilityElement(children: .combine)
    }
}
