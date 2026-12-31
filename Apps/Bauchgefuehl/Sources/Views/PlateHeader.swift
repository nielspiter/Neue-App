import SwiftUI
import PhotoCore

// Neue Gestaltung des Foto-Ergebnisses (`LookVariant.bold`): Das Bild steht oben, der Text darunter hat die ganze Breite.

/// Bauch und Teller als Kopf der Seite. Was passt, liegt im Bauch, alles andere daneben, wie auf „Essen“.
struct PlateHeader: View {
    let photo: UIImage?
    let isInside: Bool
    /// Platz für Uhr und Tasten darüber.
    let topInset: CGFloat
    let isSmall: Bool

    /// Sichtbare Höhe ohne Uhr und Home-Balken; nur das iPhone SE liegt darunter.
    static func isSmall(_ height: CGFloat) -> Bool { height > 0 && height < 660 }
    static func plate(isSmall: Bool) -> CGFloat { isSmall ? 112 : 154 }
    static func row(isSmall: Bool) -> CGFloat { plate(isSmall: isSmall) + 18 }

    var body: some View {
        let row: CGFloat = Self.row(isSmall: isSmall)
        VStack(spacing: 0) {
            Color.clear.frame(height: topInset)
            PlatePhoto(image: photo, size: Self.plate(isSmall: isSmall), ring: 4)
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity, alignment: isInside ? .leading : .trailing)
                .frame(height: row)
        }
        .background { belly(row: row).accessibilityHidden(true) }
    }

    private func belly(row: CGFloat) -> some View {
        let apex: CGFloat = topInset + row / 2
        let unit: CGFloat = row / 2 * 0.025
        // Höhe der Stelle 0 der Figur; die weiteste Stelle liegt bei 62 + 3 × 0,53.
        let base: CGFloat = apex - 63.6 * unit
        let throat: CGFloat? = BellyLine.throat(base: base, unit: unit, clock: topInset - 52)
        return BellyLine(girth: 0.53, apexY: apex, unit: unit, unitX: 4.12, throat: throat)
            .fill(Pass.belly)
            .clipped()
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
    let isSmall: Bool

    static let steps = ["scan.tip.1", "scan.tip.2", "scan.tip.3"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if typeSize.isAccessibilitySize {
                Color.clear.frame(height: topInset + 8)
            } else {
                PlateHeader(photo: photo, isInside: false, topInset: topInset, isSmall: isSmall)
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
            .padding(.top, isSmall ? 8 : 18)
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
