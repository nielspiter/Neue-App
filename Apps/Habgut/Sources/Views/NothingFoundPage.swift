import SwiftUI
import PhotoCore

/// „Kein Hausrat zu erkennen“ in der neuen Gestaltung (`LookVariant.bold`): was mit dem Foto ist, ein Raum, der zeigt, von wo man am besten
/// fotografiert, drei kurze Schritte, zwei Wege weiter.
struct NothingFoundPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage?
    /// Hinweis der Auswertung zu genau diesem Foto, oft leer.
    let note: String
    let onRetake: () -> Void
    let onByHand: () -> Void
    let onClose: () -> Void

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top, spacing: 12) {
                        PageTitle(T("result.none.title"))
                        RoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
                            .accessibilityIdentifier("result.close")
                    }
                    if big { buttons.padding(.top, 20) }
                    ownPhoto.padding(.top, 12)
                    // In sehr großer Schrift sagen es die Schritte; das Bild nähme ihnen den Platz.
                    if !big { CornerPicture(isFlat: geo.size.height < 600).padding(.top, 16) }
                    VStack(alignment: .leading, spacing: 0) {
                        NumberedLine(number: 1, text: T("scan.tip.1"))
                        NumberedLine(number: 2, text: T("scan.tip.2"))
                        NumberedLine(number: 3, text: T("scan.tip.3"))
                    }
                    .padding(.top, big ? 16 : 8)
                }
                .padding(.horizontal, PageGrid.side)
                .padding(.top, PageGrid.top)
                .padding(.bottom, 24)
            }
        }
        .bottomAction(isShown: !big) { buttons }
        .planPage()
    }

    private var buttons: some View {
        VStack(spacing: 2) {
            Button(action: onRetake) { ActionLabel(text: T("result.none.retake"), symbol: "camera") }
                .buttonStyle(MainButton())
                .accessibilityIdentifier("result.retake")
            Button(action: onByHand) {
                Text(T("roomdetail.manual")).font(.body.weight(.semibold)).foregroundStyle(Tone.line)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressDim())
            .accessibilityIdentifier("result.manual")
        }
    }

    /// Das eigene Foto klein, daneben der Hinweis dazu.
    private var ownPhoto: some View {
        HStack(alignment: .center, spacing: 14) {
            if let image, !big {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 72, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityLabel(T("result.photo.a11y"))
            }
            VStack(alignment: .leading, spacing: 2) {
                if !note.isEmpty { Text(note).font(.subheadline).foregroundStyle(Tone.ink) }
                Text(T("result.none.free")).font(.subheadline).foregroundStyle(Tone.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}

/// Ein eingerichteter Raum, vorn in der Ecke die Kamera, davor hell, was sie von dort sieht.
private struct CornerPicture: View {
    /// Flacher auf dem kleinen iPhone.
    let isFlat: Bool
    private static let sketch = PlanRoom(kind: .living, pieces: [.sofa, .tv, .shelf, .shelf, .table, .lamp, .rug])

    var body: some View {
        RoomFrame(pieces: Self.sketch.pieces, metres: isFlat ? 7.4 : 6.4)
            .overlay {
                GeometryReader { geo in
                    view(geo.size).fill(Tone.line.opacity(0.14))
                }
            }
            .overlay(alignment: .bottomLeading) {
                Image(systemName: "camera.fill").font(.system(size: 16, weight: .medium)).foregroundStyle(Tone.onLine)
                    .frame(width: 40, height: 40)
                    .background(Tone.line, in: Circle())
                    .padding(10)
            }
            .clipped()
            .accessibilityHidden(true)
    }

    /// Blickfeld von der Ecke bis zur Rückwand.
    private func view(_ size: CGSize) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 30, y: size.height - 30))
        path.addLine(to: CGPoint(x: PlanLayout.wall, y: PlanLayout.wall))
        path.addLine(to: CGPoint(x: size.width - PlanLayout.wall, y: PlanLayout.wall))
        path.addLine(to: CGPoint(x: size.width - PlanLayout.wall, y: size.height * 0.8))
        path.closeSubpath()
        return path
    }
}
