import SwiftUI
import UIKit

/// Auswertung (Platz 1, Entwurf 2-4): die vorgeschlagenen Abschnitte als Rahmen direkt auf dem eigenen Notenfoto.
/// Durchgehender Rahmen = normaler Abschnitt, gestrichelt = schwere Stelle (dort startet die Tempo-Leiter langsamer).
struct SheetMarks: View {
    let image: UIImage
    let pageIndex: Int
    let sections: [PieceSection]
    var selected: UUID? = nil
    var onSelect: ((PieceSection) -> Void)? = nil

    var body: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .accessibilityHidden(true)
            .overlay(alignment: .topLeading) {
                GeometryReader { geo in
                    ForEach(sections) { section in
                        if let area = section.area, area.pageIndex == pageIndex {
                            mark(section, area, geo.size)
                        }
                    }
                }
            }
            .overlay(Rectangle().stroke(Stil.hairline, lineWidth: 1))
    }

    private func mark(_ section: PieceSection, _ area: PhotoArea, _ size: CGSize) -> some View {
        let hard = section.difficulty >= SheetMarks.hardLevel
        let isSelected = section.id == selected
        let top = area.top * size.height
        let height = max(12, (area.bottom - area.top) * size.height)
        return ZStack(alignment: .topLeading) {
            Rectangle()
                .strokeBorder(Stil.accent, style: StrokeStyle(lineWidth: isSelected ? 3 : 2, dash: hard ? [7, 4] : []))
            Text(SheetMarks.tag(section))
                .font(Stil.text(.caption, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(Stil.onAccent)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(hard ? Stil.ink : Stil.accentFill)
                .offset(x: 10, y: -10)
        }
        .frame(width: size.width - 8, height: height)
        .offset(x: 4, y: top)
        .contentShape(Rectangle())
        .onTapGesture { onSelect?(section) }
        .accessibilityElement()
        .accessibilityLabel(section.title)
        .accessibilityValue(hard ? T("marks.hard") : "")
        .accessibilityAddTraits(onSelect == nil ? [] : .isButton)
    }

    /// Ab dieser Schwierigkeit gilt ein Abschnitt als schwere Stelle (gestrichelt).
    static let hardLevel = 4

    /// Kurzer Reiter: „1–8“ oder „9–16 · Lauf“.
    static func tag(_ section: PieceSection) -> String {
        let bars = section.fromBar == section.toBar ? "\(section.fromBar)" : "\(section.fromBar)–\(section.toBar)"
        let name = section.label.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty || name == section.barsText ? bars : "\(bars) · \(name)"
    }

    /// Mindestens ein Abschnitt ist auf einem Foto verortet.
    static func canMark(_ sections: [PieceSection]) -> Bool { sections.contains { $0.area != nil } }
}

/// Üben (Platz 1, Entwurf 3-5): Ausschnitt des eigenen Fotos mit genau den Takten, die gerade dran sind.
struct SectionCrop: View {
    let image: UIImage
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(caption)
                .font(Stil.text(.footnote))
                .foregroundStyle(Stil.muted)
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: 180)
                .accessibilityLabel(caption)
        }
        .padding(10)
        .background(Stil.paperShade)
        .overlay(Rectangle().stroke(Stil.hairline, lineWidth: 1))
    }

    /// Schneidet den Abschnitt aus dem (aufrecht gespeicherten) Foto, mit etwas Rand oben und unten.
    static func crop(_ image: UIImage, _ area: PhotoArea) -> UIImage? {
        guard let cg = image.cgImage else { return nil }
        let height = CGFloat(cg.height)
        let top = max(0, area.top - 0.015) * height
        let bottom = min(1, area.bottom + 0.015) * height
        guard bottom - top > 8 else { return nil }
        let rect = CGRect(x: 0, y: top, width: CGFloat(cg.width), height: bottom - top).integral
        return cg.cropping(to: rect).map { UIImage(cgImage: $0) }
    }
}
