import SwiftUI
import UIKit
import PhotoCore

/// Papierkante mit Lochung, wie an einem Abreiß-Abschnitt.
struct TornPaper: Shape {
    var top = false
    var bottom = false
    private let radius: CGFloat = 3
    private let pitch: CGFloat = 11

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let count = max(Int(rect.width / pitch), 1)
        let start = rect.minX + (rect.width - CGFloat(count - 1) * pitch) / 2
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        if top {
            for index in 0..<count {
                let x = start + CGFloat(index) * pitch
                path.addLine(to: CGPoint(x: x - radius, y: rect.minY))
                path.addArc(center: CGPoint(x: x, y: rect.minY), radius: radius, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true)
            }
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        if bottom {
            for index in (0..<count).reversed() {
                let x = start + CGFloat(index) * pitch
                path.addLine(to: CGPoint(x: x + radius, y: rect.maxY))
                path.addArc(center: CGPoint(x: x, y: rect.maxY), radius: radius, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: true)
            }
        }
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Ausschnitt des Briefs: So groß, dass der Fristsatz gut lesbar in der unteren Hälfte steht.
enum LetterCrop {
    static func frame(image: CGSize, view: CGSize, spot: QuoteSpot?) -> CGRect {
        guard image.width > 0, image.height > 0, view.width > 0 else { return CGRect(origin: .zero, size: view) }
        let quads = spot?.quads ?? []
        let left = quads.map(\.minX).min() ?? 0, right = quads.map(\.maxX).max() ?? 1
        let zoom = quads.isEmpty ? 1 : min(max(0.88 / max(right - left, 0.1), 1), 1.8)
        var width = view.width * zoom
        var height = width * image.height / image.width
        if height < view.height {
            width *= view.height / height
            height = view.height
        }
        let centerX = quads.isEmpty ? 0.5 : (left + right) / 2
        let x = min(max(view.width / 2 - centerX * width, view.width - width), 0)
        let y = quads.isEmpty ? 0 : min(max(view.height * 0.62 - (spot?.bottom ?? 0) * height, view.height - height), 0)
        return CGRect(x: x, y: y, width: width, height: height)
    }

    static func point(_ point: CGPoint, in frame: CGRect) -> CGPoint {
        CGPoint(x: frame.minX + point.x * frame.width, y: frame.minY + point.y * frame.height)
    }
}

/// Markenzeichen von Briefklar: oben der Brief mit der markierten Stelle, darunter der Abriss mit dem Datum.
/// Eine Linie führt vom Satz zum Datum. Ist der Brief erledigt, löst sich der Abriss und fällt.
struct LetterHero: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var dateSize: CGFloat = 40
    @ScaledMetric(relativeTo: .title2) private var actionSize: CGFloat = 22

    let image: UIImage?
    let spot: QuoteSpot?
    /// „Bis 28. Dezember“
    let dateText: String
    /// „412 € zahlen“
    let action: String
    /// „Noch 28 Tage, geschätzt“
    let detail: String
    let isUrgent: Bool
    let isTorn: Bool
    let onOpenPages: () -> Void

    private let letterHeight: CGFloat = 280
    private let inset: CGFloat = 20
    private let dateTop: CGFloat = 26

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let image { letter(image) }
            tearOff
                .offset(y: isTorn && !reduceMotion ? 520 : 0)
                .rotationEffect(.degrees(isTorn && !reduceMotion ? 9 : 0), anchor: .topLeading)
                .opacity(isTorn ? 0 : 1)
                .frame(maxHeight: isTorn ? 0 : nil, alignment: .top)
                .accessibilityHidden(isTorn)
        }
        .overlay {
            if let image, let spot, !isTorn { connector(image.size, spot) }
        }
        .animation(.easeInOut(duration: 0.45), value: spot)
    }

    private func letter(_ image: UIImage) -> some View {
        Button(action: onOpenPages) {
            GeometryReader { proxy in
                let frame = LetterCrop.frame(image: image.size, view: proxy.size, spot: spot)
                ZStack(alignment: .topLeading) {
                    Image(uiImage: image)
                        .resizable()
                        .frame(width: frame.width, height: frame.height)
                        .offset(x: frame.minX, y: frame.minY)
                    if let spot {
                        marks(spot, frame)
                            .fill(Color(uiColor: Palette.markPhoto))
                            .blendMode(.multiply)
                    }
                }
                .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
                .clipped()
            }
            .frame(height: letterHeight)
            .background(Color.white)
            .compositingGroup()
            .clipShape(TornPaper(bottom: true))
            .overlay(TornPaper(bottom: true).stroke(Palette.line, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(spot == nil ? T("hero.photo") : T("hero.photo.marked"))
        .accessibilityHint(T("hero.photo.hint"))
    }

    private var tearOff: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(dateText)
                .font(.system(size: min(dateSize, 60), weight: .bold))
                .foregroundStyle(isUrgent ? Palette.urgent : Palette.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
            if !action.isEmpty {
                Text(action)
                    .font(.system(size: min(actionSize, 40), weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !detail.isEmpty {
                Text(detail)
                    .font(.body)
                    .foregroundStyle(isUrgent ? Palette.urgent : Palette.soft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, inset)
        .padding(.top, dateTop)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.surface, in: TornPaper(top: image != nil))
        .overlay(TornPaper(top: image != nil).stroke(Palette.line, lineWidth: 1))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// Umrisse der Zeilen, ein wenig größer als die Schrift, wie mit dem Textmarker.
    private func marks(_ spot: QuoteSpot, _ frame: CGRect) -> Path {
        var path = Path()
        for quad in spot.quads {
            let topLeft = LetterCrop.point(quad.topLeft, in: frame), topRight = LetterCrop.point(quad.topRight, in: frame)
            let bottomRight = LetterCrop.point(quad.bottomRight, in: frame), bottomLeft = LetterCrop.point(quad.bottomLeft, in: frame)
            path.move(to: CGPoint(x: topLeft.x - 3, y: topLeft.y - 2))
            path.addLine(to: CGPoint(x: topRight.x + 3, y: topRight.y - 2))
            path.addLine(to: CGPoint(x: bottomRight.x + 3, y: bottomRight.y + 2))
            path.addLine(to: CGPoint(x: bottomLeft.x - 3, y: bottomLeft.y + 2))
            path.closeSubpath()
        }
        return path
    }

    /// Linie vom Ende des markierten Satzes nach unten zum Datum.
    private func connector(_ size: CGSize, _ spot: QuoteSpot) -> some View {
        GeometryReader { proxy in
            let frame = LetterCrop.frame(image: size, view: CGSize(width: proxy.size.width, height: letterHeight), spot: spot)
            let last = spot.quads.max { $0.maxY < $1.maxY }
            let from = LetterCrop.point(last?.bottomLeft ?? .zero, in: frame)
            // An der linken Kante der Markierung entlang, nicht durch den Text darunter.
            let startX = min(max(from.x - 3, 6), proxy.size.width - inset)
            let endX = min(startX, proxy.size.width * 0.35)
            let startY = LetterCrop.point(spot.quads.first?.topLeft ?? .zero, in: frame).y
            let endY = letterHeight + dateTop - 6
            let bendY = (startY + letterHeight) / 2
            Path { path in
                path.move(to: CGPoint(x: startX, y: startY))
                if startX != endX {
                    path.addLine(to: CGPoint(x: startX, y: bendY))
                    path.addLine(to: CGPoint(x: endX, y: bendY))
                }
                path.addLine(to: CGPoint(x: endX, y: endY))
            }
            .stroke(Palette.photoInk, style: StrokeStyle(lineWidth: 1.5, lineJoin: .round))
            .mask {
                // Auf dem Foto dunkel, auf dem Abriss in der Farbe der Schrift.
                VStack(spacing: 0) {
                    Color.black.frame(height: letterHeight)
                    Color.clear
                }
            }
            Path { path in
                path.move(to: CGPoint(x: endX, y: letterHeight))
                path.addLine(to: CGPoint(x: endX, y: endY))
            }
            .stroke(Palette.ink, lineWidth: 1.5)
            Circle().fill(Palette.ink).frame(width: 6, height: 6).position(x: endX, y: endY)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
