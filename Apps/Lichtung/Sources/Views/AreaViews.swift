import SwiftUI
import PhotoCore

/// Große Videos als Posten: Länge, Qualität, Datum und ein Balken am gemeinsamen Maßstab. Nichts vorausgewählt: Videos wählt man selbst.
struct VideosView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var selected: Set<String> = []
    @State private var busy = false
    @State private var viewing: LibItem?

    private var videos: [LibItem] { store.report?.videos ?? [] }
    private var chosen: [LibItem] { videos.filter { selected.contains($0.id) } }
    private var maxBytes: Int64 { max(1, videos.first?.bytes ?? 1) }

    var body: some View {
        let videos = self.videos
        StatementPage(title: T("videos.title"), foot: videos.isEmpty ? nil : AnyView(foot)) {
            if videos.isEmpty {
                Text(T("videos.empty")).textRole(.body).foregroundStyle(LStyle.mute).padding(.vertical, 16)
            } else {
                Text(TCount("videos.count", videos.count) + " · " + Fmt.size(videos) + "\n" + T("gesture.hint")).textRole(.note).foregroundStyle(LStyle.mute)
                    .fixedSize(horizontal: false, vertical: true).padding(.bottom, 8)
                ForEach(videos) { video in row(video) }
                Text(T("videos.original")).textRole(.note).foregroundStyle(LStyle.mute).padding(.top, 14)
                if videos.contains(where: \.isEstimate) { Text(T("videos.icloud")).textRole(.note).foregroundStyle(LStyle.mute).padding(.top, 6) }
                AfterNote()
            }
        }
        .mediaViewer($viewing)
    }

    private var foot: some View {
        DeleteFoot(items: chosen, busy: busy) {
            busy = true
            Task {
                let ok = await deleteItems(chosen, area: .videos, store: store, core: core)
                if ok { selected = [] }
                busy = false
            }
        }
    }

    private func row(_ video: LibItem) -> some View {
        let on = selected.contains(video.id)
        return HStack(spacing: 12) {
            AssetThumb(item: video)
                .frame(width: 76, height: 57)
                .lEdge(radius: LStyle.thumbRadius)
                // Die Länge steht auf dem Bild, wie in der Fotos-App; ein Abspielzeichen verspräche, dass Antippen abspielt.
                .overlay(alignment: .bottomTrailing) {
                    Text(ByteFormat.duration(video.duration)).font(.custom(LType.strong, fixedSize: 11)).foregroundStyle(Color.white)
                        .padding(.horizontal, 5).padding(.vertical, 2)
                        .background(RoundedRectangle(cornerRadius: 4, style: .continuous).fill(Color.black.opacity(0.6)))
                        .padding(4)
                }
            VStack(alignment: .leading, spacing: 5) {
                LedgerRow(title: VideoText.title(video), value: Fmt.size(video), note: VideoText.detail(video), minHeight: 0)
                LengthBar(fraction: Double(video.bytes) / Double(maxBytes), color: on ? LStyle.ac : LStyle.past, height: 3)
            }
            CheckBox(on: on)
        }
        .padding(.vertical, 6)
        .pick(on: on, tap: { if on { selected.remove(video.id) } else { selected.insert(video.id) } }, hold: { viewing = video })
        .accessibilityIdentifier("video.play")
    }
}

enum VideoText {
    static func title(_ video: LibItem) -> String {
        if let label = video.demo?.label, !label.isEmpty { return label }
        if video.isScreenRecording { return T("videos.screenRecording") }
        if let d = video.date { return T("videos.from", Fmt.dayMonthShort(d)) }
        return T("videos.video")
    }

    static func detail(_ video: LibItem) -> String {
        var parts = [video.qualityLabel]
        if let d = video.date { parts.append(Fmt.dayMonth(d)) }
        return parts.joined(separator: " · ")
    }
}

/// Exakt gleiche Bilder: das älteste (oder der Favorit) bleibt, die Kopien sind vorgewählt. Antippen nimmt eine Kopie heraus.
struct DuplicatesView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var busy = false
    @State private var viewing: LibItem?
    /// Kopien, die doch bleiben sollen.
    @State private var spared: Set<String> = []

    private var groups: [DuplicateGroup] { store.report?.duplicates ?? [] }

    var body: some View {
        let groups = self.groups
        let away = groups.flatMap(\.extras).filter { !spared.contains($0.id) }
        StatementPage(title: AreaKind.duplicates.title, foot: groups.isEmpty ? nil : AnyView(foot(away))) {
            if groups.isEmpty {
                Text(T("dups.empty")).textRole(.body).foregroundStyle(LStyle.mute).padding(.vertical, 16)
            } else {
                Text(T("dups.top") + "\n" + T("gesture.hint")).textRole(.note).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
                LazyVStack(alignment: .leading, spacing: 14) {
                    ForEach(groups) { group($0) }
                }
                .padding(.top, 6)
                AfterNote()
            }
        }
        .mediaViewer($viewing)
    }

    private func group(_ g: DuplicateGroup) -> some View {
        let away = g.extras.filter { !spared.contains($0.id) }
        return VStack(alignment: .leading, spacing: 0) {
            LedgerRow(title: T("dups.same", g.items.count), value: away.isEmpty ? ByteFormat.zero() : Fmt.size(away), minHeight: 40)
            PhotoStrip(items: g.items, keep: 0, spared: spared, onPick: { item in
                guard g.extras.contains(where: { $0.id == item.id }) else { return }
                if spared.contains(item.id) { spared.remove(item.id) } else { spared.insert(item.id) }
            }, onOpen: { viewing = $0 })
        }
    }

    private func foot(_ away: [LibItem]) -> some View {
        DeleteFoot(items: away, title: T("total.away", away.count), busy: busy) {
            busy = true
            Task {
                _ = await deleteItems(away, area: .duplicates, store: store, core: core)
                busy = false
            }
        }
    }
}

/// Screenshots älter als ein Jahr, ohne erkanntes Datum. Nichts vorausgewählt (Lichtung-P4); noch nicht gelesene sind
/// gekennzeichnet und lassen sich in Schritten nachlesen.
struct OldScreenshotsView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var selected: Set<String> = []
    @State private var busy = false
    @State private var viewing: LibItem?

    private var shots: [LibItem] { store.report?.oldScreenshots ?? [] }
    private var unread: Set<String> { store.report?.unread ?? [] }
    private var chosen: [LibItem] { shots.filter { selected.contains($0.id) } }

    var body: some View {
        let unread = self.unread
        let read = shots.filter { !unread.contains($0.id) }.map(\.id)
        let allOn = !read.isEmpty && read.allSatisfy { selected.contains($0) }
        let toggleAll = Button(allOn ? T("expired.selectNone") : T("expired.selectAll")) {
            if allOn { selected.subtract(read) } else { selected.formUnion(read) }
        }
        .textRole(.bodyStrong).foregroundStyle(LStyle.link).buttonStyle(.plain).lineLimit(1).minimumScaleFactor(0.7)
        .frame(minHeight: 44)

        StatementPage(title: AreaKind.oldScreenshots.title,
                      foot: shots.isEmpty ? nil : AnyView(foot)) {
            Text(TCount("old.detail", shots.count)).textRole(.note).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
            if !unread.isEmpty { unreadNote(unread.count).padding(.top, 10) }
            // Unter dem Text statt neben dem Titel: So bleibt „Alte Screenshots“ einzeilig.
            if !read.isEmpty { toggleAll }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 74), spacing: 8)], spacing: 8) {
                ForEach(shots) { shot in cell(shot, isUnread: unread.contains(shot.id)) }
            }
            .padding(.top, read.isEmpty ? 12 : 2)
            if !shots.isEmpty { AfterNote() }
        }
        .mediaViewer($viewing)
    }

    private var foot: some View {
        DeleteFoot(items: chosen, busy: busy) {
            busy = true
            Task {
                let ok = await deleteItems(chosen, area: .oldScreenshots, store: store, core: core)
                if ok { selected = [] }
                busy = false
            }
        }
    }

    /// „230 noch nicht gelesen“ und der Knopf zum Nachlesen.
    private func unreadNote(_ count: Int) -> some View {
        let next = store.report?.nextUnread(limit: LibraryScanner.screenshotsPerRun).count ?? 0
        return VStack(alignment: .leading, spacing: 8) {
            Text(T(next > 0 ? "old.unread" : "old.unreadable", count)).textRole(.note).foregroundStyle(LStyle.sub)
            if store.isReading {
                LengthBar(fraction: store.progress, color: LStyle.ac, height: 4)
            } else if next > 0 {
                Button { Task { await store.readMoreScreenshots() } } label: {
                    Text(T("old.readMore", next)).textRole(.bodyStrong).foregroundStyle(LStyle.link).frame(minHeight: 32)
                }
                .buttonStyle(.plain)
                .disabled(store.isScanning)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: LStyle.smallRadius, style: .continuous).fill(LStyle.ac2))
    }

    private func cell(_ shot: LibItem, isUnread: Bool) -> some View {
        let on = selected.contains(shot.id)
        func toggle() { if on { selected.remove(shot.id) } else { selected.insert(shot.id) } }
        return AssetThumb(item: shot)
            .frame(height: 120)
            .lEdge(on ? LStyle.ac : LStyle.line, radius: LStyle.thumbRadius, width: on ? 2 : 1)
            .overlay(alignment: .topTrailing) { CheckBox(on: on).padding(5) }
            .overlay(alignment: .bottom) {
                if isUnread {
                    Text(T("old.badge")).lFont(.mono(11, .semibold)).lineLimit(1).minimumScaleFactor(0.6)
                        .foregroundStyle(LStyle.fg).padding(.horizontal, 6).padding(.vertical, 3)
                        .background(Capsule().fill(LStyle.card.opacity(0.92))).padding(5)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: toggle)
            .onLongPressGesture(minimumDuration: 0.35) { viewing = shot }
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
            .accessibilityLabel([shot.date.map(Fmt.dayMonthShort) ?? T("old.item"), isUnread ? T("old.badge") : nil].compactMap { $0 }.joined(separator: ", "))
            .accessibilityAction { toggle() }
            .accessibilityAction(named: Text(T("viewer.open"))) { viewing = shot }
    }
}
