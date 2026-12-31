import SwiftUI
import PhotoCore

// Neue Gestaltung des Foto-Ergebnisses (`LookVariant.bold`): Das Bild steht oben, der Text darunter hat die ganze Breite.

/// Maße des Kopfes: höchstens ein Drittel der Seite. Das Foto führt, der Bauch daneben bleibt klein.
enum PlateSize {
    /// Sichtbare Höhe ohne Uhr und Home-Balken; darunter liegen iPhone SE und mini.
    static func isSmall(_ height: CGFloat) -> Bool { height > 0 && height < 740 }

    static func plate(_ height: CGFloat) -> CGFloat {
        guard height > 0 else { return 160 }
        if isSmall(height) { return height < 660 ? 124 : 140 }
        let grown: CGFloat = 196 + (height - 810) * 0.6
        return min(200, max(164, grown))
    }

    /// Weißer Rand um das Foto.
    static let ring: CGFloat = 5
    /// So viel Bauch bleibt bei „Passt“ um den Teller.
    static let margin: CGFloat = 12
    /// Der Teller steht neben Teilen und Schließen statt darunter: So weit rückt er unter den Platz der Tasten hinauf.
    static let rise: CGFloat = 46
}

/// Teller und Bauch als Kopf der Seite. Was passt, liegt im Bauch, daneben steht das Urteil; alles andere wartet davor.
struct PlateHeader: View {
    let photo: UIImage?
    let isInside: Bool
    /// Oberkante des Bildes.
    let top: CGFloat
    let plate: CGFloat
    /// Urteil neben dem Teller; nur bei „Passt“, dort ist es kurz.
    var title: String?

    var body: some View {
        let belly = ResultBelly(isInside: isInside, plate: plate, top: top)
        VStack(spacing: 0) {
            Color.clear.frame(height: belly.plateTop)
            HStack(spacing: PlateSize.ring + PlateSize.margin + 14) {
                PlatePhoto(image: photo, size: plate, ring: PlateSize.ring)
                if let title {
                    BigVerdict(text: title, sizes: [44, 36, 30])
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.leading, isInside ? Pass.side + PlateSize.ring : 0)
            .padding(.trailing, isInside ? Pass.side : 0)
            .frame(maxWidth: .infinity, alignment: isInside ? .leading : .center)
            .frame(height: plate)
            .padding(.bottom, isInside ? PlateSize.margin + 8 : 14)
        }
        .background { belly.fill(Pass.belly).clipped().accessibilityHidden(true) }
    }
}

/// Der Bauch neben dem Teller: eine einzige ruhige Rundung vom Seitenrand, so hoch wie der Teller. Sie berührt ihn genau
/// oder trägt ihn („Passt“).
struct ResultBelly: Shape {
    let isInside: Bool
    let plate: CGFloat
    let top: CGFloat

    private var room: CGFloat { isInside ? PlateSize.margin : 0 }
    var plateTop: CGFloat { top + room }
    var apexY: CGFloat { plateTop + plate / 2 }
    var half: CGFloat { plate / 2 + room }

    func plateX(width: CGFloat) -> CGFloat { isInside ? Pass.side + PlateSize.ring : (width - plate) / 2 }

    /// Weiteste Stelle: außen am Ring des Tellers, oder mit etwas Luft um ihn herum.
    func apexX(width: CGFloat) -> CGFloat {
        let left: CGFloat = plateX(width: width)
        return isInside ? left + plate + PlateSize.ring + PlateSize.margin : left - PlateSize.ring
    }

    func path(in rect: CGRect) -> Path {
        let reach: CGFloat = apexX(width: rect.width)
        // Die linke Hälfte liegt außerhalb der Seite.
        return Path(ellipseIn: CGRect(x: rect.minX - reach, y: rect.minY + apexY - half, width: reach * 2, height: half * 2))
    }
}

/// Das Urteil so groß, wie es in eine Zeile passt; sonst in der kleinsten Größe über mehrere Zeilen.
struct BigVerdict: View {
    let text: String
    /// Von groß nach klein.
    let sizes: [CGFloat]

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(sizes, id: \.self) { size in
                Text(text).font(Pass.head(size, relativeTo: .largeTitle)).lineLimit(1)
            }
            Text(text).font(Pass.head(sizes.last ?? 36, relativeTo: .largeTitle)).fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Pass.ink)
        .accessibilityAddTraits(.isHeader)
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
                PlateHeader(photo: photo, isInside: false, top: topInset, plate: plate)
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
