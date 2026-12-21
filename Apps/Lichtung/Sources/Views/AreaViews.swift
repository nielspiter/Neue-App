import SwiftUI
import PhotoCore

/// Große Videos (Entwurf 2 „Größenbalken am MB-Maßstab“): große Summe, jede Zeile mit Länge, Qualität, Datum
/// und einem Balken am gemeinsamen MB-Maßstab. Nichts vorausgewählt: Videos wählt man selbst.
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
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    BackLabel()
                    Text(T("videos.title")).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                    HStack(alignment: .lastTextBaseline, spacing: 10) {
                        Text(Fmt.bytes(videos.reduce(0) { $0 + $1.bytes })).lFont(.display(48)).foregroundStyle(LStyle.fg)
                            .lineLimit(1).minimumScaleFactor(0.6)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("videos.count", videos.count)).textRole(.note).foregroundStyle(LStyle.fg)
                            Text(T("videos.largest")).textRole(.note).foregroundStyle(LStyle.mute)
                        }
                    }
                    if videos.isEmpty {
                        Text(T("videos.empty")).textRole(.body).foregroundStyle(LStyle.mute).padding(.vertical, 20)
                    }
                    ForEach(videos) { video in row(video) }
                    Text(T("videos.icloud")).textRole(.note).foregroundStyle(LStyle.mute).padding(.top, 6)
                }
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }
            DeleteBar(title: T("bar.selected", chosen.count, Fmt.bytes(chosen.reduce(0) { $0 + $1.bytes })),
                      detail: T("videos.original"), enabled: !chosen.isEmpty && !busy) {
                busy = true
                Task {
                    let ok = await deleteItems(chosen, area: .videos, store: store, core: core)
                    if ok { selected = [] }
                    busy = false
                }
            }
        }
        .lichtBackground()
        .toolbar(.hidden, for: .navigationBar)
        .mediaViewer($viewing)
    }

    private func row(_ video: LibItem) -> some View {
        let on = selected.contains(video.id)
        return HStack(spacing: 10) {
            Button { viewing = video } label: {
                AssetThumb(item: video)
                    .frame(width: 72, height: 54)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay {
                        Image(systemName: "play.fill").font(.system(size: 12)).foregroundStyle(.white)
                            .frame(width: 28, height: 28).background(Circle().fill(Color.black.opacity(0.45)))
                    }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("viewer.play"))
            .accessibilityIdentifier("video.play")
            Button {
                if on { selected.remove(video.id) } else { selected.insert(video.id) }
            } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(VideoText.title(video)).textRole(.bodyStrong).foregroundStyle(LStyle.fg).lineLimit(1)
                            Spacer(minLength: 4)
                            Text(Fmt.bytes(video.bytes)).lFont(.mono(15, .semibold)).foregroundStyle(LStyle.fg)
                        }
                        Text(VideoText.detail(video)).textRole(.note).foregroundStyle(LStyle.mute)
                        LengthBar(fraction: Double(video.bytes) / Double(maxBytes), color: on ? LStyle.ac : LStyle.mute.opacity(0.45), height: 4)
                    }
                    CheckBox(on: on)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(on ? .isSelected : [])
        }
        .padding(.vertical, 8)
        .overlay(alignment: .bottom) { ThinRule() }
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
        var parts = [ByteFormat.duration(video.duration), video.qualityLabel]
        if let d = video.date { parts.append(Fmt.dayMonth(d)) }
        if video.isFavorite { parts.append(T("reason.favorite")) }
        return parts.joined(separator: " · ")
    }
}

/// Zurück-Knopf im Stil des Kontaktbogens.
struct BackLabel: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isPresented) private var isPresented
    var body: some View {
        if isPresented {
            backButton
        }
    }

    private var backButton: some View {
        Button { dismiss() } label: {
            Text(T("nav.back")).lFont(.label).foregroundStyle(LStyle.fg)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("nav.back.label"))
    }
}

/// Exakt gleiche Bilder: das älteste (oder der Favorit) bleibt, die Kopien können weg.
struct DuplicatesView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var busy = false
    @State private var viewing: LibItem?

    private var groups: [DuplicateGroup] { store.report?.duplicates ?? [] }
    private var extras: [LibItem] { groups.flatMap(\.extras) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    BackLabel()
                    PageHead(kicker: nil, title: AreaKind.duplicates.title,
                             detail: T("dups.detail", extras.count, Fmt.bytes(extras.reduce(0) { $0 + $1.bytes })))
                    if groups.isEmpty {
                        Text(T("dups.empty")).textRole(.body).foregroundStyle(LStyle.mute).padding(.vertical, 20)
                    } else {
                        Text(T("viewer.hint.thumb")).textRole(.note).foregroundStyle(LStyle.mute)
                    }
                    ForEach(groups) { g in
                        VStack(alignment: .leading, spacing: 6) {
                            PhotoStrip(items: g.items, keep: 0) { viewing = $0 }
                            Text(T("dups.row", g.items.count, g.extras.count, Fmt.bytes(g.extraBytes)))
                                .textRole(.note).foregroundStyle(LStyle.mute)
                        }
                    }
                }
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }
            DeleteBar(title: T("bar.selected", extras.count, Fmt.bytes(extras.reduce(0) { $0 + $1.bytes })),
                      detail: T("dups.bar"), enabled: !extras.isEmpty && !busy) {
                busy = true
                Task {
                    _ = await deleteItems(extras, area: .duplicates, store: store, core: core)
                    busy = false
                }
            }
        }
        .lichtBackground()
        .toolbar(.hidden, for: .navigationBar)
        .mediaViewer($viewing)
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
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    BackLabel()
                    HStack(alignment: .firstTextBaseline) {
                        PageHead(kicker: nil, title: AreaKind.oldScreenshots.title, detail: T("old.detail", shots.count))
                        if !read.isEmpty {
                            Button(allOn ? T("expired.selectNone") : T("expired.selectAll")) {
                                if allOn { selected.subtract(read) } else { selected.formUnion(read) }
                            }
                            .textRole(.bodyStrong)
                            .foregroundStyle(LStyle.ac)
                            .buttonStyle(.plain)
                        }
                    }
                    if !unread.isEmpty { unreadNote(unread.count) }
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 74), spacing: 8)], spacing: 8) {
                        ForEach(shots) { shot in cell(shot, isUnread: unread.contains(shot.id)) }
                    }
                }
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }
            DeleteBar(title: T("bar.selected", chosen.count, Fmt.bytes(chosen.reduce(0) { $0 + $1.bytes })),
                      detail: T("bar.iosAsks"), enabled: !chosen.isEmpty && !busy) {
                busy = true
                Task {
                    let ok = await deleteItems(chosen, area: .oldScreenshots, store: store, core: core)
                    if ok { selected = [] }
                    busy = false
                }
            }
        }
        .lichtBackground()
        .toolbar(.hidden, for: .navigationBar)
        .mediaViewer($viewing)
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
                    Text(T("old.readMore", next)).textRole(.bodyStrong).foregroundStyle(LStyle.ac).frame(minHeight: 32)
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
            .lEdge(on ? LStyle.ac : LStyle.line, width: on ? 2 : 1)
            .overlay(alignment: .topTrailing) { CheckBox(on: on).background(Circle().fill(LStyle.card.opacity(0.8))).padding(5) }
            .overlay(alignment: .bottom) {
                if isUnread {
                    Text(T("old.badge")).font(.system(size: 10, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                        .foregroundStyle(LStyle.fg).padding(.horizontal, 6).padding(.vertical, 3)
                        .background(Capsule().fill(LStyle.card.opacity(0.92))).padding(5)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: toggle)
            .onLongPressGesture { viewing = shot }
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
            .accessibilityLabel([shot.date.map(Fmt.dayMonthShort) ?? T("old.item"), isUnread ? T("old.badge") : nil].compactMap { $0 }.joined(separator: ", "))
            .accessibilityAction { toggle() }
            .accessibilityAction(named: Text(T("viewer.open"))) { viewing = shot }
    }
}
