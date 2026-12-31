import SwiftUI
import PhotoCore

/// Foto ohne auswertbare Kleidung (neue Gestaltung): was los ist, dass es nicht zählt, das eigene Foto neben einem, das klappt,
/// und drei kurze Punkte für das nächste.
struct RetakeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage
    let title: String
    /// Satz der Auswertung zu diesem Foto; leer = es gibt keinen.
    let note: String
    let isPiece: Bool
    let several: Bool
    let onClose: () -> Void
    let onRetake: () -> Void

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head
                    Text(T("result.none.free")).font(Face.body).foregroundStyle(Tone.muted).padding(.top, 6)
                    if !note.isEmpty { Text(note).font(Face.body).foregroundStyle(Tone.ink).padding(.top, 10) }
                    pictures(height: geo.size.height > 620 ? 320 : 210).padding(.top, 20)
                    tips.padding(.top, 14)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24).padding(.top, 6).padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .underClock()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(T("result.retake"), action: onRetake).buttonStyle(.ink)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .padding(.horizontal, 24).padding(.vertical, 10).background(Tone.page).softEdge()
        }
    }

    private var head: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(title).font(Face.title).tracking(-0.5).foregroundStyle(Tone.ink)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            Button(action: onClose) { RoundSymbol(systemImage: "xmark") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
        }
    }

    private func pictures(height: CGFloat) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Color.clear.frame(height: height)
                    .overlay { Image(uiImage: image).resizable().scaledToFill() }
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .accessibilityHidden(true)
                Text(T("retake.yours")).font(.subheadline).foregroundStyle(Tone.muted)
            }
            VStack(alignment: .leading, spacing: 8) {
                example(height: height)
                    .frame(maxWidth: .infinity).frame(height: height)
                    .overlay { FrameCorners().stroke(Tone.ink, style: StrokeStyle(lineWidth: 2.5, lineCap: .round)) }
                    .accessibilityHidden(true)
                Text(T("retake.good")).font(.subheadline.weight(.semibold)).foregroundStyle(Tone.ink)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Ganz im Sucher: ein Outfit bis zu den Schuhen oder ein einzelnes Teil.
    @ViewBuilder
    private func example(height: CGFloat) -> some View {
        if isPiece {
            PieceImage(image: UIImage(named: "teil-hemd"), cut: .shirt, hex: nil).rimmedInDark().padding(22)
        } else {
            OutfitFigure(pieces: [FigurePiece(sample: "teil-hemd", category: .top), FigurePiece(sample: "teil-jeans", category: .bottom),
                                  FigurePiece(.shoes, .sneaker, "#F4F2EE")], height: height * 0.88)
                .rimmedInDark()
        }
    }

    private var tips: some View {
        let keys: [String] = RetakeTips.keys(isPiece: isPiece, several: several)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(keys.enumerated()), id: \.element) { index, key in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(verbatim: "\(index + 1)").font(Face.strong).monospacedDigit()
                    Text(T(key)).font(Face.body)
                }
                .foregroundStyle(Tone.ink)
                .padding(.vertical, 8)
                .accessibilityElement(children: .combine)
            }
        }
    }
}

/// Die vier Ecken eines Suchers.
struct FrameCorners: Shape {
    var arm: CGFloat = 26
    var corner: CGFloat = 14

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for right in [false, true] {
            for low in [false, true] {
                let x: CGFloat = right ? rect.maxX : rect.minX
                let y: CGFloat = low ? rect.maxY : rect.minY
                let dx: CGFloat = right ? -1 : 1
                let dy: CGFloat = low ? -1 : 1
                path.move(to: CGPoint(x: x, y: y + dy * arm))
                path.addLine(to: CGPoint(x: x, y: y + dy * corner))
                path.addQuadCurve(to: CGPoint(x: x + dx * corner, y: y), control: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x + dx * arm, y: y))
            }
        }
        return path
    }
}
