import SwiftUI
import UIKit
import PhotoCore

/// Kopf eines Briefs: der Satz mit der Frist, gelb markiert, und ein Strich, der ihn zum großen Datum führt.
struct LetterHero: View {
    @Environment(\.colorScheme) private var colorScheme
    @ScaledMetric(relativeTo: .largeTitle) private var dateSize: CGFloat = 40
    /// Breite des iPhones; vor der ersten Messung die des Entwurfs.
    @State private var width: CGFloat = 393

    let cutout: LetterCutout
    /// „Bis 24. Dezember“, geschätzt kurz: „Bis 24. Dez.“
    let dateText: String
    let isEstimated: Bool
    /// Auf kleinen iPhones begrenzt, damit Frist, Handlung und Knopf ohne Rollen zu sehen sind.
    var maxPhotoHeight: CGFloat = .infinity
    let onOpenPages: () -> Void

    private var size: CGFloat { min(dateSize, 44) }
    private var photo: CGRect { Self.photoFrame(width: width, ratio: cutout.ratio, isCard: isCard, maxHeight: maxPhotoHeight) }

    /// Rechts endet der Ausschnitt am Seitenrand, damit Beträge nicht darüber hinausstehen. Links gleicht der Vorsprung den
    /// weißen Papierrand aus: Die Briefzeilen beginnen dort, wo auch der übrige Text beginnt.
    static func photoFrame(width: CGFloat, ratio: CGFloat, isCard: Bool, maxHeight: CGFloat = .infinity) -> CGRect {
        let left: CGFloat = isCard ? Post.margin : 13
        let full: CGFloat = max(width - left - Post.margin, 1)
        // Zu hoch: Der Ausschnitt wird als Ganzes kleiner, es wird nichts vom Satz abgeschnitten.
        let wide: CGFloat = ratio > 0 ? min(full, maxHeight / ratio) : full
        return CGRect(x: left, y: 0, width: wide, height: wide * ratio)
    }

    /// So hoch darf das Foto sein, damit darunter Datum, Handlung, Stand und Knopf Platz haben (zusammen rund 350 Punkt).
    /// `page` ist die Höhe der Seite, `bar` die der Kopfzeile. Vor der ersten Messung gilt keine Grenze.
    static func photoLimit(page: CGFloat, bar: CGFloat) -> CGFloat {
        guard page > 0, bar > 0 else { return .infinity }
        let room: CGFloat = page - bar - 14
        return max(room - 350, 130)
    }

    /// Wo der Marker zu sehen ist: links nur auf dem Papier, damit er nicht über dessen runde Ecken ragt. Rechts läuft er aus dem
    /// Brief hinaus und darunter bis an den Rand des iPhones. Ohne Rahmen (`corner` 0) überall.
    static func markerArea(photo: CGRect, corner: CGFloat) -> Path {
        let far: CGFloat = 2000
        guard corner > 0 else { return Path(CGRect(x: -far, y: -far, width: far * 2, height: far * 2)) }
        var path = Path(roundedRect: photo, cornerRadius: corner)
        path.addRect(CGRect(x: photo.midX, y: -far, width: far, height: far + photo.maxY))
        path.addRect(CGRect(x: -far, y: photo.maxY, width: far * 2, height: far))
        return path
    }

    private var bandHeight: CGFloat { size * 1.7 }
    private var dateY: CGFloat { photo.maxY + 36 + bandHeight / 2 }
    private var isCard: Bool { colorScheme == .dark || !cutout.isEven }

    private func box(_ line: CGRect) -> CGRect {
        CGRect(x: photo.minX + line.minX * photo.width, y: line.minY * photo.height, width: line.width * photo.width, height: line.height * photo.height)
    }

    private func thickness(_ line: CGRect) -> CGFloat { min(max(box(line).height * 1.3, 10), 26) }

    private var turn: MarkerPath.Turn? {
        guard let last = cutout.lines.last else { return nil }
        let line = box(last)
        let thin = thickness(last)
        let radius: CGFloat = (dateY + bandHeight / 2 - line.midY + thin / 2) / 2
        let turnX: CGFloat = min(max(width * 0.795, line.maxX), width - radius - 14)
        return MarkerPath.Turn(startX: line.minX - 3, y1: line.midY, turnX: turnX, y2: dateY, endX: -Post.margin, width1: thin, width2: bandHeight)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            drawing
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Text(dateText)
                    .font(.post(fixed: size))
                    .kerning(-0.4)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                if isEstimated { EstimatedWord() }
            }
            .foregroundStyle(Palette.markerInk)
            .frame(width: max(width - Post.margin - 48, 1), height: bandHeight, alignment: .leading)
            .offset(x: Post.margin, y: dateY - bandHeight / 2)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            Button(action: onOpenPages) {
                Color.clear.contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .frame(width: photo.width, height: photo.height)
            .offset(x: photo.minX)
            .accessibilityLabel(T("hero.photo.marked"))
            .accessibilityHint(T("hero.photo.hint"))
            .accessibilitySortPriority(-1)
        }
        .frame(maxWidth: .infinity, minHeight: dateY + bandHeight / 2, maxHeight: dateY + bandHeight / 2, alignment: .topLeading)
        .background {
            GeometryReader { proxy in
                Color.clear
                    .onAppear { width = proxy.size.width }
                    .onChange(of: proxy.size.width) { _, new in width = new }
            }
        }
    }

    /// Papier, darüber Gelb, darüber die Schrift des Fotos: So liegt der Marker unter den Buchstaben, hell wie dunkel.
    private var drawing: some View {
        let corner: CGFloat = isCard ? 16 : 0
        return ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: corner)
                .fill(isCard ? Color.white : Palette.surface)
                .frame(width: photo.width, height: photo.height)
                .offset(x: photo.minX)
            ZStack(alignment: .topLeading) {
                ForEach(Array(cutout.lines.enumerated()), id: \.offset) { index, line in
                    let area = box(line)
                    MarkerPath.line(from: area.minX - 3, to: area.maxX + 4, midY: area.midY, width: thickness(line), seed: CGFloat(index + 3))
                        .fill(Palette.marker)
                }
                if let turn { MarkerTurn(turn: turn, isAnimated: !ScreenshotSupport.isShot) }
            }
            .mask { Self.markerArea(photo: photo, corner: corner) }
            Image(uiImage: cutout.image)
                .resizable()
                .frame(width: photo.width, height: photo.height)
                .clipShape(RoundedRectangle(cornerRadius: corner))
                .blendMode(.multiply)
                .offset(x: photo.minX)
            if isCard, colorScheme == .light {
                RoundedRectangle(cornerRadius: corner)
                    .strokeBorder(Palette.line, lineWidth: 1)
                    .frame(width: photo.width, height: photo.height)
                    .offset(x: photo.minX)
            }
        }
        .compositingGroup()
        .accessibilityHidden(true)
    }
}
