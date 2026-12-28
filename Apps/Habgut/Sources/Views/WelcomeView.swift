import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

/// Erste Seite der App: ein Wohnzimmer, in dem der Fernseher fehlt, und die Frage, um die es geht. Liegt vor den Fragen des Kerns.
struct WelcomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.modelContext) private var context
    @Environment(ClaimBook.self) private var claim
    let onNext: () -> Void
    /// Sicherung vom alten iPhone eingelesen: Räume und Liste sind schon da, die Fragen entfallen.
    let onRestored: () -> Void
    @State private var importing = false
    @State private var message: String?

    nonisolated static let seenKey = "habgut.welcomeSeen"
    /// Nur vor der ersten Frage und nur, solange der Einstieg nicht gesehen wurde.
    nonisolated static func isDue(stage: Int, seen: Bool) -> Bool { stage == 0 && !seen }

    /// Fest aufgestellt wie im Entwurf; das Zimmer ist etwas enger als im Grundriss. Das Sofa lässt beide Regale frei.
    private static let pieces: [PlacedPiece] = [
        PlacedPiece(piece: RoomPiece(id: "tv", kind: .tv, isHit: true), x: 3.95, depth: 0),
        PlacedPiece(piece: RoomPiece(id: "rug", kind: .rug), x: 2.8, depth: 2.42),
        PlacedPiece(piece: RoomPiece(id: "shelf-1", kind: .shelf), x: 0.6, depth: 0.18),
        PlacedPiece(piece: RoomPiece(id: "shelf-2", kind: .shelf, copy: 1), x: 1.42, depth: 0.18),
        PlacedPiece(piece: RoomPiece(id: "sofa", kind: .sofa), x: 2.88, depth: 0.62),
        PlacedPiece(piece: RoomPiece(id: "lamp", kind: .lamp), x: 4.2, depth: 1),
        PlacedPiece(piece: RoomPiece(id: "table", kind: .table), x: 2.8, depth: 2.3)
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
        .fileImporter(isPresented: $importing, allowedContentTypes: [.data, .json]) { read($0) }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.ok"), role: .cancel) {}
        }
    }

    private func read(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }
        do {
            let file = try BackupFile.open(url)
            guard Self.restore(file, context: context, claim: claim) else {
                message = T("restore.unsaved")
                return
            }
            onRestored()
        } catch {
            message = BackupFile.message(for: error)
        }
    }

    /// Nur Neues: Liegt auf diesem iPhone schon etwas, wird es nicht überschrieben.
    static func restore(_ file: BackupFile, context: ModelContext, claim: ClaimBook, defaults: UserDefaults = .standard) -> Bool {
        guard file.restore(into: context, existing: RoomSetup.all(context), overwriting: false).saved else { return false }
        if claim.draft == nil, let saved = file.claim { claim.set(saved) }
        defaults.set(true, forKey: RoomSetup.createdKey)
        ChangeLog.note()
        return true
    }

    private var start: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("welcome.privacy")).font(.footnote).foregroundStyle(Tone.mute)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(T("welcome.start"), action: onNext).buttonStyle(MainButton())
                .accessibilityIdentifier("welcome.start")
            Button { importing = true } label: {
                Text(T("welcome.restore")).font(.body.weight(.semibold)).foregroundStyle(Tone.line)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressDim())
            .accessibilityIdentifier("welcome.restore")
        }
    }

    /// Die Wand reicht bis unter Uhr und Akku; auf kleinen iPhones wird unten etwas Boden abgeschnitten.
    private func picture(top: CGFloat, height: CGFloat) -> some View {
        VStack(spacing: 0) {
            Rectangle().fill(Tone.wall).frame(height: max(top, 20) + 8)
            RoomStage(pieces: Self.pieces, metres: 4.75, wallHeight: 2.4, depth: 4.1, missingWord: T("welcome.gone"))
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, maxHeight: height, alignment: .top)
        .clipped()
        .accessibilityHidden(true)
    }
}
