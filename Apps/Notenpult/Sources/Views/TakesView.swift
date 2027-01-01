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
    /// Die Takte, um die es hier geht; `nil` = ganzes Stück.
    var bars: [Int]? = nil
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
                if case .take? = store.removed { RemovedBar() }
                if plus, let pair = TakePair(takes) { compare(pair).padding(.top, 20).padding(.bottom, 4) }
                if !plus, takes.count > 1 {
                    Button(T("takes.compare.locked", takes.count - 1)) { showPaywall = true }.buttonStyle(.pultLink).padding(.top, 4)
                }
                Text(T("takes.private")).stil(.subheadline, .regular, Stil.muted).padding(.top, plus || takes.count < 2 ? 12 : 4)
            }
        }
        // Eigene Bezahlseite, weil dieses Blatt in einem Vollbild liegt.
        .fullScreenCover(isPresented: $showPaywall) { Bezahlseite { showPaywall = false } }
        .alert(T("takes.play.failed"), isPresented: Binding(get: { recorder.playFailed }, set: { recorder.playFailed = $0 })) {
            Button(T("common.done"), role: .cancel) {}
        }
        .onDisappear {
            recorder.playFailed = false
            recorder.stopPlayback()
            store.forgetRemoved()
        }
    }

    private func row(_ take: Take) -> some View {
        TakeRow(take: take, isOther: take.bars != nil && take.bars != bars, url: store.takesFolder.appendingPathComponent(take.fileName), isPlaying: recorder.playingID == take.id) {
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

/// Früher gegen heute: die neueste Aufnahme und die älteste derselben Takte. Gibt es zur neuesten keine, zählt die nächste.
struct TakePair: Equatable {
    let earlier: Take
    let latest: Take

    init?(_ takes: [Take]) {
        let sorted = takes.sorted { $0.date < $1.date }
        for last in sorted.reversed() {
            guard let first = sorted.first(where: { $0.bars == last.bars }), first.id != last.id else { continue }
            earlier = first
            latest = last
            return
        }
        return nil
    }
}

struct TakeRow: View {
    let take: Take
    /// Zu hören sind andere Takte, als der Abschnitt jetzt hat: Dann stehen sie dabei.
    var isOther = false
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
                        if isOther, let text = Self.barsText(take) { Text(text).stil(.subheadline, .regular, Stil.muted) }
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

    /// „Takte 9–16“.
    static func barsText(_ take: Take) -> String? {
        guard let bars = take.bars, bars.count == 2 else { return nil }
        return bars[0] == bars[1] ? T("section.bar", bars[0]) : T("section.bars", bars[0], bars[1])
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
