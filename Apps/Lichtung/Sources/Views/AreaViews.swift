import SwiftUI
import PhotoCore

/// Große Videos (Entwurf 2 „Größenbalken am MB-Maßstab“): große Summe, jede Zeile mit Länge, Qualität, Datum
/// und einem Balken am gemeinsamen MB-Maßstab. Nichts vorausgewählt: Videos wählt man selbst.
struct VideosView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    @State private var selected: Set<String> = []
    @State private var busy = false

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
                    } else {
                        scale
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
    }

    private var scale: some View {
        HStack {
            Text("0").lFont(.mono(10, .medium))
            Spacer()
            Text(Fmt.bytes(maxBytes / 2)).lFont(.mono(10, .medium))
            Spacer()
            Text(Fmt.bytes(maxBytes)).lFont(.mono(10, .medium))
        }
        .foregroundStyle(LStyle.mute)
        .padding(.leading, 104)
        .accessibilityHidden(true)
    }

    private func row(_ video: LibItem) -> some View {
        let on = selected.contains(video.id)
        return Button {
            if on { selected.remove(video.id) } else { selected.insert(video.id) }
        } label: {
            HStack(spacing: 10) {
                CheckBox(on: on)
                AssetThumb(item: video)
                    .frame(width: 64, height: 44)
                    .overlay(alignment: .bottomTrailing) {
                        Text(ByteFormat.duration(video.duration)).lFont(.mono(9, .bold))
                            .padding(.horizontal, 3).background(Color.black.opacity(0.7)).foregroundStyle(.white)
                    }
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(VideoText.title(video)).textRole(.bodyStrong).foregroundStyle(LStyle.fg).lineLimit(1)
                        Spacer(minLength: 4)
                        Text(Fmt.bytes(video.bytes)).lFont(.mono(12, .bold)).foregroundStyle(LStyle.fg)
                    }
                    Text(VideoText.detail(video)).textRole(.note).foregroundStyle(LStyle.mute)
                    LengthBar(fraction: Double(video.bytes) / Double(maxBytes), color: on ? LStyle.ac : LStyle.fg, height: 5)
                }
            }
            .padding(.vertical, 8)
            .overlay(alignment: .bottom) { ThinRule() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? .isSelected : [])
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

/// Exakt gleiche Bilder: das erste bleibt, die Kopien können weg.
struct DuplicatesView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var busy = false

    private var groups: [DuplicateGroup] { store.report?.duplicates ?? [] }
    private var extras: [LibItem] { groups.flatMap(\.extras) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    BackLabel()
                    PageHead(kicker: nil, title: AreaKind.duplicates.title,
                             detail: T("dups.detail", extras.count, Fmt.bytes(extras.reduce(0) { $0 + $1.bytes })))
                    if groups.isEmpty {
                        Text(T("dups.empty")).textRole(.body).foregroundStyle(LStyle.mute).padding(.vertical, 20)
                    }
                    ForEach(groups) { g in
                        VStack(alignment: .leading, spacing: 4) {
                            FilmStrip(items: g.items, keep: 0)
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
    }
}

/// Screenshots älter als ein Jahr, ohne erkanntes Datum. Alle vorausgewählt, abwählen durch Antippen.
struct OldScreenshotsView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var deselected: Set<String> = []
    @State private var busy = false

    private var shots: [LibItem] { store.report?.oldScreenshots ?? [] }
    private var chosen: [LibItem] { shots.filter { !deselected.contains($0.id) } }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    BackLabel()
                    PageHead(kicker: nil, title: AreaKind.oldScreenshots.title, detail: T("old.detail", shots.count))
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 70), spacing: 6)], spacing: 6) {
                        ForEach(shots) { shot in
                            let on = !deselected.contains(shot.id)
                            Button {
                                if on { deselected.insert(shot.id) } else { deselected.remove(shot.id) }
                            } label: {
                                AssetThumb(item: shot)
                                    .frame(height: 110)
                                    .overlay(Rectangle().strokeBorder(LStyle.line, lineWidth: 1))
                                    .overlay(alignment: .topLeading) { CheckBox(on: on).padding(4) }
                                    .opacity(on ? 1 : 0.5)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(shot.date.map(Fmt.dayMonthShort) ?? T("old.item"))
                            .accessibilityAddTraits(on ? .isSelected : [])
                        }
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
                    _ = await deleteItems(chosen, area: .oldScreenshots, store: store, core: core)
                    busy = false
                }
            }
        }
        .lichtBackground()
        .toolbar(.hidden, for: .navigationBar)
    }
}
