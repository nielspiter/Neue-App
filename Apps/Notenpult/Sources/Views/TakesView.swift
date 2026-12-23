import SwiftUI
import PhotoCore

/// Aufnahmen eines Abschnitts: die neueste gratis, mit Plus alle und früher gegen heute.
struct TakesBlock: View {
    @Environment(PieceStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(TakeRecorder.self) private var recorder
    @Environment(Metronome.self) private var metronome
    let piece: Piece
    let section: PieceSection
    @State private var showPaywall = false

    var body: some View {
        let takes = store.takeList(pieceID: piece.id, sectionID: section.id)
        let plus = core.purchases.hasAccess
        VStack(alignment: .leading, spacing: 0) {
            if takes.isEmpty {
                Text(T("takes.empty")).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if plus, let pair = TakePair(takes) {
                Button {
                    metronome.stop()
                    if recorder.playingID == nil { recorder.play([pair.earlier, pair.latest], in: store.takesFolder) } else { recorder.stopPlayback() }
                } label: {
                    Label(recorder.playingID == nil ? T("takes.compare", pair.earlier.bpm, pair.latest.bpm) : T("metronome.stop"),
                          systemImage: recorder.playingID == nil ? "play.fill" : "stop.fill")
                }
                .buttonStyle(.pultSecondary)
                .padding(.bottom, 10)
            }
            ForEach(plus ? takes : Array(takes.prefix(1))) { take in
                TakeRow(take: take, url: store.takesFolder.appendingPathComponent(take.fileName), isPlaying: recorder.playingID == take.id) {
                    metronome.stop()
                    recorder.play(take, in: store.takesFolder)
                } onDelete: {
                    if recorder.playingID == take.id { recorder.stopPlayback() }
                    store.deleteTake(take.id)
                }
            }
            if !plus && takes.count > 1 {
                Button(T("takes.compare.locked", takes.count - 1)) { showPaywall = true }.buttonStyle(.pultLink)
            }
            Text(T("takes.private")).font(Stil.text(.footnote)).foregroundStyle(Stil.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
        // Eigene Bezahlseite, weil dieser Block in einem Vollbild liegt.
        .fullScreenCover(isPresented: $showPaywall) { Bezahlseite { showPaywall = false } }
    }
}

/// Früher gegen heute: die älteste und die neueste Aufnahme.
struct TakePair: Equatable {
    let earlier: Take
    let latest: Take

    init?(_ takes: [Take]) {
        let sorted = takes.sorted { $0.date < $1.date }
        guard sorted.count > 1, let first = sorted.first, let last = sorted.last else { return nil }
        earlier = first
        latest = last
    }
}

private struct TakeRow: View {
    let take: Take
    let url: URL
    let isPlaying: Bool
    let onPlay: () -> Void
    let onDelete: () -> Void
    @State private var wave: [Float] = []

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onPlay) {
                HStack(spacing: 14) {
                    Image(systemName: isPlaying ? "stop.fill" : "play.fill").font(.system(size: 17)).foregroundStyle(Stil.accent).frame(width: 26)
                    VStack(alignment: .leading, spacing: 5) {
                        Text(T("takes.meta", take.bpm, Self.clock(take.seconds), take.date.local(.dateTime.day().month(.abbreviated))))
                            .font(Stil.text(.subheadline)).monospacedDigit().foregroundStyle(Stil.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        WaveBars(levels: wave, color: isPlaying ? Stil.accent : Stil.ink).frame(height: 22)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button(action: onDelete) {
                Image(systemName: "trash").font(.system(size: 16)).foregroundStyle(Stil.muted).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("takes.delete"))
        }
        .task(id: url) {
            let file = url
            wave = await Task.detached(priority: .utility) { TakeWave.bars(file) }.value
        }
    }

    static func clock(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

/// Lautstärke-Verlauf als feine Striche.
struct WaveBars: View {
    let levels: [Float]
    let color: Color

    var body: some View {
        Canvas { context, size in
            guard !levels.isEmpty else { return }
            let step = size.width / CGFloat(levels.count)
            for (index, level) in levels.enumerated() {
                let height = max(2, size.height * CGFloat(level))
                let bar = CGRect(x: CGFloat(index) * step, y: (size.height - height) / 2, width: max(1.5, step - 2), height: height)
                context.fill(Path(roundedRect: bar, cornerRadius: 1), with: .color(color))
            }
        }
        .accessibilityHidden(true)
    }
}
