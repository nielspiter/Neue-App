import SwiftUI
import PhotoCore

/// Große Videos als Feld: Fläche ist Dateigröße. Nichts vorausgewählt, Videos wählt man selbst. Ein einzelnes lässt sich statt zu löschen
/// auch verkleinern (`ShrinkSheet`).
struct VideosView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selected: Set<String> = []
    @State private var busy = false
    @State private var viewing: LibItem?
    /// Dieses Video wird gerade verkleinert.
    @State private var shrinking: LibItem?
    @State private var width: CGFloat = 353
    /// Von der leeren Seite weiter zum nächsten Bereich.
    let go: (AreaKind) -> Void

    var body: some View {
        let videos = store.report?.videos ?? []
        let chosen = videos.filter { selected.contains($0.id) }
        LPage(title: T("videos.title"), head: .sub, foot: videos.isEmpty ? AnyView(EmptyFoot(area: .videos, go: go)) : AnyView(foot(chosen)), footRolls: false) {
            if videos.isEmpty {
                EmptyArea(text: T("videos.empty"))
            } else {
                Text(videos.count == 1 ? TCount("videos.count", 1) : T("videos.sum", videos.count, Fmt.size(videos)))
                    .lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 4)
                if typeSize.isAccessibilitySize {
                    VStack(spacing: 0) { ForEach(videos) { row($0) } }.padding(.top, 10)
                } else {
                    VStack(spacing: 16) {
                        ForEach(Array(SpaceLayout.chunks(videos).enumerated()), id: \.offset) { field($0.element) }
                    }
                    .padding(.top, 14)
                }
                Hint(T("videos.hold")).padding(.top, 12)
                Hint(T("videos.original")).padding(.top, 6)
                if videos.contains(where: \.isEstimate) { Hint(T("videos.icloud")).padding(.top, 6) }
                AfterNote()
            }
        }
        .mediaViewer($viewing)
        .sheet(item: $shrinking) { video in
            ShrinkSheet(video: video, onReplace: { replace($0, with: $1) }, onRemoveCopy: { removeCopy($0, of: video) })
        }
        .onAppear {
            if ScreenshotSupport.picks { selected = Set(videos.prefix(2).map(\.id)) }
            if ScreenshotSupport.opens("shrink") { shrinking = videos.first }
        }
    }

    private func foot(_ chosen: [LibItem]) -> some View {
        VStack(spacing: 4) {
            DeleteFoot(items: chosen, busy: busy) { delete(chosen) }
            // Geschätzt heißt: Das Video liegt nur in iCloud, hier gibt es nichts zu verkleinern.
            if chosen.count == 1, let one = chosen.first, !one.isEstimate {
                TextLink(title: T("videos.shrink")) { if store.mayReplace(premium: core.purchases.hasAccess) { shrinking = one } }
                    .disabled(busy)
                    .accessibilityIdentifier("videos.shrink")
            }
        }
    }

    private func delete(_ videos: [LibItem]) {
        busy = true
        Task {
            let ok = await deleteItems(videos, area: .videos, store: store, core: core)
            if ok { selected = [] }
            busy = false
        }
    }

    /// Die kleinere Fassung ist gesichert und geprüft, und das Ja zum Löschen des Originals ist gegeben.
    private func replace(_ original: LibItem, with copy: String) {
        busy = true
        Task {
            // Erst das Blatt schließen, dann fragt iOS nach.
            try? await Task.sleep(nanoseconds: 700_000_000)
            if await store.replace(original, with: copy, premium: core.purchases.hasAccess) {
                selected = []
                core.notePositiveMoment()
            }
            busy = false
        }
    }

    /// Die gesicherte Fassung ließ sich nicht belegen und soll wieder weg. Das Original bleibt.
    private func removeCopy(_ copy: String, of video: LibItem) {
        busy = true
        Task {
            try? await Task.sleep(nanoseconds: 700_000_000)
            _ = await store.removeCopy(BothKept(original: video.id, copy: copy))
            busy = false
        }
    }

    private func field(_ videos: [LibItem]) -> some View {
        let layout = SpaceLayout.videos(videos.map(\.bytes), width: width)
        return FixedField(height: layout.height) {
            ForEach(Array(zip(videos, layout.tiles)), id: \.0.id) { video, rect in
                tile(video, rect.size).offset(x: rect.minX, y: rect.minY)
            }
        }
        .background { GeometryReader { geo in Color.clear.onAppear { measure(geo.size.width) }.onChange(of: geo.size.width) { _, new in measure(new) } } }
    }

    /// Die Kacheln sind aus dieser Breite gerechnet. Rundungsreste dürfen sie nicht wieder ändern, sonst rechnet das Feld immer weiter.
    private func measure(_ new: CGFloat) {
        if abs(new - width) >= 0.5 { width = new }
    }

    private func tile(_ video: LibItem, _ size: CGSize) -> some View {
        let on = selected.contains(video.id)
        let radius: CGFloat = 8
        return Tile(item: video, radius: radius)
            .frame(width: size.width, height: size.height)
            .overlay { if on { RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(LStyle.away, lineWidth: 4) } }
            .verdict(on ? .goes : .open)
            .overlay(alignment: .bottomLeading) { mark(video, isSmall: size.height < 110).padding(7) }
            .pick(on: on, tap: { toggle(video) }, hold: { viewing = video })
            .accessibilityLabel(VideoText.spoken(video))
            .accessibilityIdentifier("video.play")
    }

    /// Abspielzeichen, Größe und Länge. Auf kleinen Flächen ohne Länge, sonst verdeckte das Schild das Bild.
    private func mark(_ video: LibItem, isSmall: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 5) {
                Image(systemName: "play.fill").font(.system(size: isSmall ? 9 : 11))
                Text(Fmt.size(video)).font(.custom(LType.strong, fixedSize: isSmall ? 12 : 14))
            }
            if !isSmall { Text(ByteFormat.duration(video.duration)).font(.custom(LType.regular, fixedSize: 13)) }
        }
        .lineLimit(1).minimumScaleFactor(0.7)
        .foregroundStyle(Color.white)
        .padding(.horizontal, 7).padding(.vertical, isSmall ? 2 : 4)
        .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(Color.black.opacity(0.72)))
    }

    private func row(_ video: LibItem) -> some View {
        let on = selected.contains(video.id)
        return HStack(spacing: 14) {
            Tile(item: video).frame(width: 104, height: 104).overlay { PlayMark(size: 26) }
            VStack(alignment: .leading, spacing: 2) {
                Text(VideoText.title(video)).lFont(.strong).foregroundStyle(LStyle.fg)
                Text(Fmt.size(video)).lFont(.body).foregroundStyle(LStyle.mute)
                Sign(kind: on ? .goes : .open).padding(.top, 4)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) { ThinRule() }
        .pick(on: on, tap: { toggle(video) }, hold: { viewing = video })
        .accessibilityLabel(VideoText.spoken(video))
        .accessibilityIdentifier("video.play")
    }

    private func toggle(_ video: LibItem) {
        if selected.contains(video.id) { selected.remove(video.id) } else { selected.insert(video.id) }
    }
}

/// Fläche mit frei gesetzten Kacheln. Sie nimmt genau die angebotene Breite, auch wenn die Kacheln noch für ein breiteres iPhone gerechnet
/// sind: Sonst schöben sie die ganze Seite über den Rand (Gestaltung 28.12.2026, E3).
struct FixedField<Tiles: View>: View {
    let height: CGFloat
    @ViewBuilder let tiles: () -> Tiles

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay(alignment: .topLeading) { ZStack(alignment: .topLeading) { tiles() } }
    }
}

/// Dreieck auf einem Vorschaubild: Das ist ein Video.
struct PlayMark: View {
    let size: CGFloat

    var body: some View {
        Image(systemName: "play.fill").font(.system(size: size)).foregroundStyle(Color.white)
            .shadow(color: .black.opacity(0.5), radius: 3)
            .accessibilityHidden(true)
    }
}

enum VideoText {
    static func title(_ video: LibItem) -> String {
        if let label = video.demo?.label, !label.isEmpty { return label }
        if video.isScreenRecording { return T("videos.screenRecording") }
        if let d = video.date { return T("videos.from", Fmt.dayMonthShort(d)) }
        return T("videos.video")
    }

    /// „Video vom 7. Sept., 1,21 GB, 6:40, 4K“
    static func spoken(_ video: LibItem) -> String {
        [title(video), Fmt.size(video), ByteFormat.duration(video.duration), video.qualityLabel].joined(separator: ", ")
    }
}

/// Exakt gleiche Bilder: Eines bleibt immer, die anderen sind vorgewählt. Antippen nimmt eine Kopie heraus.
struct DuplicatesView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var busy = false
    @State private var viewing: LibItem?
    /// Kopien, die doch bleiben sollen. Im Speicher der App, damit sie beim nächsten Öffnen nicht wieder vorgewählt sind.
    private var spared: Set<String> { store.choices.spared ?? [] }
    /// Von der leeren Seite weiter zum nächsten Bereich.
    let go: (AreaKind) -> Void

    var body: some View {
        let groups = store.report?.duplicates ?? []
        let copies = groups.flatMap(\.extras)
        let away = copies.filter { !spared.contains($0.id) }
        LPage(title: AreaKind.duplicates.title, head: .sub, foot: groups.isEmpty ? AnyView(EmptyFoot(area: .duplicates, go: go)) : AnyView(foot(away)), footRolls: false) {
            if groups.isEmpty {
                EmptyArea(text: T("dups.empty"))
            } else {
                Text(TCount("dups.count", copies.count)).lFont(.body).foregroundStyle(LStyle.mute)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
                StrokeBar(marks: groups.flatMap { g in g.items.map { isGoing($0, in: g) ? PassMark.goes : .stays } }).padding(.top, 12)
                LazyVStack(alignment: .leading, spacing: 16) {
                    ForEach(groups) { group($0) }
                }
                .padding(.top, 12)
                Hint(T("dups.hint")).padding(.top, 20)
                AfterNote()
            }
            if let left = store.report?.copiesUnchecked, left > 0 { Hint(T("start.copiesUnchecked", Fmt.number(left))).padding(.top, 20) }
        }
        .mediaViewer($viewing)
    }

    private func isGoing(_ item: LibItem, in g: DuplicateGroup) -> Bool {
        item.id != g.items.first?.id && !item.isProtected && !spared.contains(item.id)
    }

    /// Links groß das bleibende Bild mit Haken, daneben klein die Kopien. Wie viele gehen, zählt die Zeile darüber einmal für die Gruppe.
    private func group(_ g: DuplicateGroup) -> some View {
        let copies = Array(g.items.dropFirst())
        let beside = Array(copies.prefix(6)), below = Array(copies.dropFirst(6))
        // Zwei kleine übereinander sind so hoch wie das Original.
        let columns = (beside.count + 1) / 2
        return VStack(alignment: .leading, spacing: Self.gap) {
            head(g).padding(.bottom, 2)
            HStack(alignment: .top, spacing: Self.gap) {
                if let original = g.items.first { cell(original, in: g).frame(height: Self.side * 2 + Self.gap) }
                VStack(alignment: .leading, spacing: Self.gap) {
                    ForEach(SpaceLayout.lines(beside, of: columns), id: \.first?.id) { small($0, in: g) }
                }
            }
            ForEach(SpaceLayout.lines(below, of: 5), id: \.first?.id) { small($0, in: g) }
        }
    }

    private static let gap: CGFloat = 4
    /// Seite einer Kopie.
    private static let side: CGFloat = 62

    private func small(_ line: [LibItem], in g: DuplicateGroup) -> some View {
        HStack(spacing: Self.gap) {
            ForEach(line) { cell($0, in: g).frame(width: Self.side, height: Self.side) }
        }
    }

    private func head(_ g: DuplicateGroup) -> some View {
        let away = g.extras.filter { !spared.contains($0.id) }
        let title = g.items.first?.date.map { Fmt.day($0) } ?? T("dups.same", g.items.count)
        let value = away.isEmpty ? ByteFormat.zero() : TCount("dups.copies", away.count) + ", " + Fmt.size(away)
        return LineRow(title: title, value: value, strongTitle: true, minHeight: 32)
    }

    /// Was geht, trägt den Papierkorb, was bleibt, den Haken.
    private func cell(_ item: LibItem, in g: DuplicateGroup) -> some View {
        let goes = isGoing(item, in: g)
        let isOriginal = item.id == g.items.first?.id
        return Tile(item: item)
            .verdict(goes ? .goes : .stays, size: isOriginal ? 28 : 22)
            .overlay(alignment: .bottomTrailing) { if item.isFavorite { FavoriteMark() } }
            .pick(on: goes, tap: { if g.extras.contains(where: { $0.id == item.id }) { toggle(item) } }, hold: { viewing = item })
            .accessibilityLabel(T(goes ? "reason.duplicate" : "series.keepBadge"))
    }

    private func toggle(_ item: LibItem) {
        store.spare(item.id, !spared.contains(item.id))
    }

    private func foot(_ away: [LibItem]) -> some View {
        DeleteFoot(items: away, busy: busy) {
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
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selected: Set<String> = []
    @State private var busy = false
    @State private var viewing: LibItem?
    /// Von der leeren Seite weiter zum nächsten Bereich.
    let go: (AreaKind) -> Void

    var body: some View {
        let shots = store.report?.oldScreenshots ?? []
        let unread = store.report?.unread ?? []
        let read = shots.filter { !unread.contains($0.id) }.map(\.id)
        let allOn = !read.isEmpty && read.allSatisfy { selected.contains($0) }
        let chosen = shots.filter { selected.contains($0.id) }

        LPage(title: AreaKind.oldScreenshots.title, head: .sub,
              foot: shots.isEmpty ? AnyView(EmptyFoot(area: .oldScreenshots, go: go)) : AnyView(foot(chosen)), footRolls: false) {
            if !shots.isEmpty { Hint(TCount("old.detail", shots.count)).padding(.top, 2) }
            if !unread.isEmpty { unreadLine(unread.count) }
            if shots.isEmpty {
                EmptyArea(text: T("old.empty"))
            } else {
                pickLine(chosen.count, of: shots.count, title: read.isEmpty ? nil : T(allOn ? "expired.selectNone" : "expired.selectAll")) {
                    if allOn { selected.subtract(read) } else { selected.formUnion(read) }
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: typeSize.isAccessibilitySize ? 2 : 3), spacing: 6) {
                    ForEach(shots) { cell($0, isUnread: unread.contains($0.id)) }
                }
                .padding(.top, 4)
                Hint(T("gesture.hint")).padding(.top, 20)
            }
            if !unread.isEmpty { Hint(T(nextUnread > 0 ? "old.unread" : "old.unreadable", unread.count)).padding(.top, shots.isEmpty ? 20 : 8) }
            if !shots.isEmpty { AfterNote() }
        }
        .mediaViewer($viewing)
        .onAppear { if ScreenshotSupport.picks { selected = Set(shots.prefix(2).map(\.id)) } }
    }

    private func foot(_ chosen: [LibItem]) -> some View {
        DeleteFoot(items: chosen, busy: busy) {
            busy = true
            Task {
                let ok = await deleteItems(chosen, area: .oldScreenshots, store: store, core: core)
                if ok { selected = [] }
                busy = false
            }
        }
    }

    /// So viele Screenshots liest der nächste Tipp.
    private var nextUnread: Int { store.report?.nextUnread(limit: LibraryScanner.screenshotsPerRun).count ?? 0 }

    /// Angabe links, blauer Befehl rechts, zusammen 44 hoch; bei Bedienhilfen-Schrift untereinander.
    private func line<Command: View>(_ text: String, @ViewBuilder command: () -> Command) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Text(text).lFont(.small).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            command()
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }

    private func command(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).lFont(.smallStrong).foregroundStyle(LStyle.link).frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// „2 von 212 gewählt“ und daneben „Alle wählen“. `title` nil = noch keiner gelesen, dann lässt sich nicht alles auf einmal wählen.
    private func pickLine(_ chosen: Int, of all: Int, title: String?, action: @escaping () -> Void) -> some View {
        line(T("old.picked", chosen, all)) { if let title { command(title, action: action).accessibilityIdentifier("old.all") } }
    }

    /// „71 noch nicht gelesen“ und daneben „Jetzt lesen“; warum das zählt, steht am Ende der Seite.
    private func unreadLine(_ count: Int) -> some View {
        line(T("old.unreadShort", count)) {
            if store.isReading {
                ShareBar(fraction: store.progress).frame(maxWidth: 120)
            } else if nextUnread > 0 {
                command(T("old.readNow")) { Task { await store.readMoreScreenshots() } }.disabled(store.isScanning)
            }
        }
    }

    private func cell(_ shot: LibItem, isUnread: Bool) -> some View {
        let on = selected.contains(shot.id)
        return Tile(item: shot)
            .frame(maxWidth: .infinity)
            .frame(height: 132)
            .verdict(on ? .goes : .open, size: 22)
            .overlay(alignment: .bottomLeading) {
                if isUnread {
                    Text(T("old.badge")).font(.custom(LType.strong, fixedSize: 12)).lineLimit(1).minimumScaleFactor(0.7)
                        .foregroundStyle(Color.white).padding(.horizontal, 7).padding(.vertical, 2)
                        .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(Color.black.opacity(0.72))).padding(6)
                }
            }
            .pick(on: on, tap: { if on { selected.remove(shot.id) } else { selected.insert(shot.id) } }, hold: { viewing = shot })
            .accessibilityLabel([shot.date.map { Fmt.day($0) } ?? T("old.item"), isUnread ? T("old.badge") : nil].compactMap { $0 }.joined(separator: ", "))
    }
}

/// Verwackelte Einzelfotos zum Prüfen. Nichts vorausgewählt und kein „Alle wählen“: Ein weiches Bild kann das einzige von diesem Moment sein.
/// Groß angesehen lässt es sich behalten, dann steht es hier nicht mehr.
struct BlurryView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selected: Set<String> = []
    @State private var busy = false
    @State private var viewing: LibItem?
    /// Von der leeren Seite weiter zum nächsten Bereich.
    let go: (AreaKind) -> Void

    var body: some View {
        let photos = store.report?.blurry ?? []
        let chosen = photos.filter { selected.contains($0.id) }
        LPage(title: AreaKind.blurry.title, head: .sub,
              foot: photos.isEmpty ? AnyView(EmptyFoot(area: .blurry, go: go)) : AnyView(foot(chosen)), footRolls: false) {
            if photos.isEmpty {
                EmptyArea(text: T("blurry.empty"))
            } else {
                Text(TCount("blurry.count", photos.count)).lFont(.body).foregroundStyle(LStyle.mute)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: typeSize.isAccessibilitySize ? 1 : 2), spacing: 6) {
                    ForEach(photos) { cell($0) }
                }
                .padding(.top, 12)
                Hint(T("gesture.hint")).padding(.top, 20)
                AfterNote()
            }
            if let left = store.report?.blurUnchecked, left > 0 { Hint(T("blurry.unchecked", Fmt.number(left))).padding(.top, 20) }
        }
        .mediaViewer($viewing) { store.keep($0.id) }
        .onAppear { if ScreenshotSupport.picks { selected = Set(photos.prefix(2).map(\.id)) } }
    }

    private func foot(_ chosen: [LibItem]) -> some View {
        DeleteFoot(items: chosen, busy: busy) {
            busy = true
            Task {
                let ok = await deleteItems(chosen, area: .blurry, store: store, core: core)
                if ok { selected = [] }
                busy = false
            }
        }
    }

    private func cell(_ photo: LibItem) -> some View {
        let on = selected.contains(photo.id)
        return Tile(item: photo)
            .frame(maxWidth: .infinity)
            .frame(height: 168)
            .verdict(on ? .goes : .open)
            .pick(on: on, tap: { if on { selected.remove(photo.id) } else { selected.insert(photo.id) } }, hold: { viewing = photo })
            .accessibilityLabel([photo.date.map { Fmt.day($0) }, T("reason.blurry")].compactMap { $0 }.joined(separator: ", "))
            .accessibilityIdentifier("blurry.photo")
    }
}
