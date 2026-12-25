import SwiftUI
import PhotoCore

/// Erste Seite der App: ein Wohnzimmer, in dem der Fernseher fehlt, und die Frage, um die es geht. Liegt vor den Fragen des Kerns.
struct WelcomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onNext: () -> Void

    nonisolated static let seenKey = "habgut.welcomeSeen"
    /// Nur vor der ersten Frage und nur, solange der Einstieg nicht gesehen wurde.
    nonisolated static func isDue(stage: Int, seen: Bool) -> Bool { stage == 0 && !seen }

    /// Fest aufgestellt wie im Entwurf; das Zimmer ist etwas enger als im Grundriss. Das Sofa lässt beide Regale frei.
    private static let pieces: [PlacedPiece] = [
        PlacedPiece(piece: RoomPiece(id: "tv", kind: .tv, isHit: true), x: 3.72, depth: 0),
        PlacedPiece(piece: RoomPiece(id: "rug", kind: .rug), x: 2.58, depth: 2.42),
        PlacedPiece(piece: RoomPiece(id: "shelf-1", kind: .shelf), x: 0.42, depth: 0.18),
        PlacedPiece(piece: RoomPiece(id: "shelf-2", kind: .shelf, copy: 1), x: 1.24, depth: 0.18),
        PlacedPiece(piece: RoomPiece(id: "sofa", kind: .sofa), x: 2.64, depth: 0.62),
        PlacedPiece(piece: RoomPiece(id: "lamp", kind: .lamp), x: 4.0, depth: 1),
        PlacedPiece(piece: RoomPiece(id: "table", kind: .table), x: 2.58, depth: 2.3)
    ]

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            let screen = geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    picture(top: geo.safeAreaInsets.top, height: screen * (big ? 0.38 : 0.54))
                    VStack(alignment: .leading, spacing: 10) {
                        Text(T("q.welcome.title"))
                            .font(.largeTitle.weight(.semibold)).foregroundStyle(Tone.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(T("q.welcome.sub")).font(.body).foregroundStyle(Tone.mute)
                        if big { start.padding(.top, 14) }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20)
                    .padding(.top, 18)
                    .padding(.bottom, 24)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: .top)
        }
        .bottomAction(isShown: !big) { start }
        .background(Tone.page.ignoresSafeArea())
    }

    private var start: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("welcome.privacy")).font(.footnote).foregroundStyle(Tone.mute)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(T("welcome.start"), action: onNext).buttonStyle(MainButton())
                .accessibilityIdentifier("welcome.start")
        }
    }

    /// Die Wand reicht bis unter Uhr und Akku; auf kleinen iPhones wird unten etwas Boden abgeschnitten.
    private func picture(top: CGFloat, height: CGFloat) -> some View {
        VStack(spacing: 0) {
            Rectangle().fill(Tone.wall).frame(height: max(top, 20) + 8)
            RoomStage(pieces: Self.pieces, metres: 4.5, wallHeight: 2.4, depth: 3.85, missingWord: T("welcome.gone"))
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, maxHeight: height, alignment: .top)
        .clipped()
        .accessibilityHidden(true)
    }
}
