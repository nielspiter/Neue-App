import SwiftUI
import PhotoCore

/// Aufnahmen eines Abschnitts oder des ganzen Stücks: die neueste gratis, mit Plus alle und früher gegen heute.
struct TakesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(PieceStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(TakeRecorder.self) private var recorder
    @Environment(Metronome.self) private var metronome
    let name: String
    let takes: [Take]
    @State private var showPaywall = false

    var body: some View {
        let plus = core.purchases.hasAccess
        PultSheet(onClose: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                TitleBlock(title: T("takes.title"), sub: name).padding(.bottom, 12)
                if takes.isEmpty { Text(T("takes.empty")).stil(.body, .regular, Stil.muted).padding(.bottom, 4) }
                ForEach(plus ? takes : Array(takes.prefix(1))) { take in
                    row(take)
                    Hairline()
                }
                if plus, let pair = TakePair(takes) { compare(pair).padding(.top, 20).padding(.bottom, 4) }
                if !plus, takes.count > 1 {
                    Button(T("takes.compare.locked", takes.count - 1)) { showPaywall = true }.buttonStyle(.pultLink).padding(.top, 4)
                }
                Text(T("takes.private")).stil(.subheadline, .regular, Stil.muted).padding(.top, plus || takes.count < 2 ? 12 : 4)
            }
        }
        // Eigene Bezahlseite, weil dieses Blatt in einem Vollbild liegt.
        .fullScreenCover(isPresented: $showPaywall) { Bezahlseite { showPaywall = false } }
        .onDisappear { recorder.stopPlayback() }
    }

    private func row(_ take: Take) -> some View {
        TakeRow(take: take, url: store.takesFolder.appendingPathComponent(take.fileName), isPlaying: recorder.playingID == take.id) {
            metronome.stop()
            recorder.play(take, in: store.takesFolder)
        } onDelete: {
            if recorder.playingID == take.id { recorder.stopPlayback() }
            store.deleteTake(take.id)
        }
    }

    private func compare(_ pair: TakePair) -> some View {
        let plays = recorder.playingID != nil
        return Button {
            metronome.stop()
            if plays { recorder.stopPlayback() } else { recorder.play([pair.earlier, pair.latest], in: store.takesFolder) }
        } label: {
            IconText(title: plays ? T("metronome.stop") : T("takes.compare", pair.earlier.bpm, pair.latest.bpm), symbol: plays ? "stop.fill" : "play.fill")
        }
        .buttonStyle(.pult)
        .pultLargeLabel()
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

struct TakeRow: View {
    let take: Take
    let url: URL
    let isPlaying: Bool
    let onPlay: () -> Void
    let onDelete: () -> Void
    @State private var wave: [Float] = []

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onPlay) {
                HStack(spacing: 14) {
                    Image(systemName: isPlaying ? "stop.fill" : "play.fill").font(.system(size: 18)).foregroundStyle(Stil.accent).frame(width: 24)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("takes.meta", take.bpm, Self.clock(take.seconds), take.date.local(.dateTime.day().month(.abbreviated)))).stil()
                        WaveBars(levels: wave, color: isPlaying ? Stil.accent : Stil.ink).frame(maxWidth: 220).frame(height: 22)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .multilineTextAlignment(.leading)
            Button(action: onDelete) {
                Image(systemName: "trash").font(.system(size: 17)).foregroundStyle(Stil.muted).frame(width: 44, height: 44, alignment: .trailing).contentShape(Rectangle())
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
                let bar = CGRect(x: CGFloat(index) * step, y: (size.height - height) / 2, width: 2, height: height)
                context.fill(Path(roundedRect: bar, cornerRadius: 1), with: .color(color))
            }
        }
        .accessibilityHidden(true)
    }
}
