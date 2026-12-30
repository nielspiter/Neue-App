import SwiftUI
import PhotoCore

/// Reiter „Serien“: Liste der Serien, dahinter das beste Bild je Serie.
struct SeriesTab: View {
    @Environment(LibraryStore.self) private var store
    @Binding var path: [StartRoute]

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if store.hasAccess { SeriesListView(open: { path.append($0) }, go: { path = [.area($0)] }) } else { AccessView() }
            }
            .shotReady(.page("series"))
            .hiddenWithItsPage()
            .startDestinations($path)
        }
    }
}

/// Alle Serien: das bleibende Bild groß, die anderen daneben. „Durchsehen“ führt der Reihe nach hindurch.
struct SeriesListView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var busy = false
    let open: (StartRoute) -> Void
    /// Von der leeren Seite weiter zum nächsten Bereich.
    let go: (AreaKind) -> Void

    var body: some View {
        let series = store.report?.series ?? []
        let proposal = store.report?.proposal(.series) ?? []
        let marked = store.trashItems()
        LPage(title: T("series.title"), foot: series.isEmpty ? AnyView(EmptyFoot(area: .series, go: go)) : AnyView(foot(series)), footRolls: false, hasMenu: true) {
            if store.report == nil {
                ScanningBlock()
            } else {
                if series.isEmpty { EmptyArea(text: T("series.empty")) } else { Hint(intro(series.count, proposal.count)).padding(.top, 2) }
                if !marked.isEmpty { MarkedRow(items: marked) { open(.marked) }.padding(.top, 8) }
                LazyVStack(alignment: .leading, spacing: 18) {
                    ForEach(series) { s in
                        Button { open(.series(s.id)) } label: { SeriesRow(series: s) }
                            .buttonStyle(.plain)
                            .accessibilityLabel([SeriesText.title(s), TCount("series.count", s.members.count), Fmt.size(s.deletable().map(\.item))].joined(separator: ", "))
                            .accessibilityIdentifier("series.row")
                    }
                }
                .padding(.top, 14)
                if !series.isEmpty {
                    deleteAll(proposal).padding(.top, 20)
                    AfterNote()
                }
                if let left = store.report?.seriesUnchecked, left > 0 { Hint(T("start.seriesUnchecked", Fmt.number(left))).padding(.top, 20) }
            }
        }
    }

    private func intro(_ series: Int, _ photos: Int) -> String {
        series == 1 ? T("series.intro.one", photos) : T("series.intro", series, photos)
    }

    /// Fest steht nur „Durchsehen“; „Alle löschen“ folgt am Ende der Liste, wenn man alle gesehen hat.
    private func foot(_ series: [PhotoSeries]) -> some View {
        Button { if let first = series.first { open(.series(first.id)) } } label: {
            Text(T("series.review")).frame(maxWidth: .infinity)
        }
        .buttonStyle(LButtonStyle())
        .accessibilityIdentifier("series.review")
    }

    @ViewBuilder private func deleteAll(_ proposal: [LibItem]) -> some View {
        if !proposal.isEmpty {
            TextLink(title: proposal.count == 1 ? T("delete.n", Fmt.number(1)) : T("series.deleteAll", Fmt.number(proposal.count)), symbol: "trash", tint: LStyle.danger) {
                guard !busy else { return }
                busy = true
                Task {
                    _ = await deleteItems(proposal, area: .series, store: store, core: core)
                    busy = false
                }
            }
            .disabled(busy)
            .accessibilityIdentifier("bar.delete")
        }
    }
}

/// Eine Serie in der Liste: Tag, „6 von 7 weg“, ein Strich je Bild (der schwarze zuerst) und Größe, darunter das bleibende Bild mit Haken und bis zu vier von denen, die gehen, mit Papierkorb.
private struct SeriesRow: View {
    let series: PhotoSeries
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let away = series.members.enumerated().filter { $0.offset != series.keepIndex }.map(\.element.item)
        VStack(alignment: .leading, spacing: 0) {
            if typeSize.isAccessibilitySize {
                LineRow(title: SeriesText.title(series), value: SeriesText.away(series) + ", " + size, strongTitle: true, opens: true)
            } else {
                HStack(spacing: 8) {
                    Text(SeriesText.short(series)).lFont(.strong).foregroundStyle(LStyle.fg)
                    Text(SeriesText.away(series)).lFont(.tiny).foregroundStyle(LStyle.mute)
                    StrokeBar.small(series.keptFirst, most: 8)
                    Spacer(minLength: 0)
                    Text(size).lFont(.body).foregroundStyle(LStyle.mute)
                    Chevron()
                }
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(minHeight: 34)
            }
            GeometryReader { geo in
                HStack(spacing: SpaceLayout.gap) {
                    Tile(item: series.members[series.keepIndex].item)
                        .verdict(.stays)
                        .frame(width: geo.size.width * 0.39)
                    others(away)
                }
            }
            .frame(height: 106)
        }
        .contentShape(Rectangle())
    }

    private var size: String { Fmt.size(series.deletable().map(\.item)) }

    /// Eins füllt die Fläche, zwei stehen untereinander, bei dreien ist das letzte breit. Sind es mehr als vier, zählt das vierte Feld den Rest.
    private func others(_ away: [LibItem]) -> some View {
        let shown = Array(away.prefix(away.count > 4 ? 3 : 4))
        let more = away.count - shown.count
        let rows: [[LibItem]] = shown.count < 3 ? shown.map { [$0] } : [Array(shown.prefix(2)), Array(shown.dropFirst(2))]
        return VStack(spacing: SpaceLayout.gap) {
            ForEach(rows.indices, id: \.self) { r in
                HStack(spacing: SpaceLayout.gap) {
                    ForEach(rows[r]) { Tile(item: $0).verdict($0.isProtected ? .stays : .goes, size: 22) }
                    if more > 0, r == rows.count - 1 { MoreCount(count: more) }
                }
            }
        }
    }
}

/// Der Name einer Serie: der Augenblick, in dem sie entstand. Was darauf zu sehen ist, weiß die App nicht und behauptet es nicht.
enum SeriesText {
    /// „Montag, 12. Okt.“
    static func title(_ s: PhotoSeries) -> String { s.date.map { Fmt.weekday($0) } ?? TCount("series.count", s.members.count) }
    /// „Mo., 12. Okt.“ in der Liste, damit Anzahl und Striche daneben Platz haben
    static func short(_ s: PhotoSeries) -> String { s.date.map { Fmt.weekdayShort($0) } ?? TCount("series.count", s.members.count) }
    /// „6 von 7 weg“
    static func away(_ s: PhotoSeries) -> String { T("series.away", s.deletable().count, s.members.count) }
}

extension PhotoSeries {
    /// Ein Strich je Bild in der Reihenfolge der Aufnahme: schwarz bleibt, rot geht.
    var strokes: [PassMark] { members.enumerated().map { $0.offset == keepIndex || $0.element.item.isProtected ? .stays : .goes } }
    /// Dieselben Striche für die Liste: was bleibt immer zuerst, wie das große Bild links.
    var keptFirst: [PassMark] { strokes.filter { $0 == .stays } + strokes.filter { $0 != .stays } }
}

/// Kleines Herz: in der Fotos-App als Favorit markiert.
struct FavoriteMark: View {
    var body: some View {
        Image(systemName: "heart.fill").font(.system(size: 11)).foregroundStyle(.white)
            .padding(5)
            .background(Circle().fill(Color.black.opacity(0.45)))
            .padding(5)
            .accessibilityHidden(true)
    }
}

/// Eine Serie: das bleibende Bild groß, darunter die anderen mit Grund. Hier wird nichts gelöscht, nur vorgemerkt; nach der letzten Serie
/// steht der ganze Stapel mit Anzahl und Größe da.
struct SeriesDetailView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let seriesID: String
    /// Reihenfolge beim Öffnen: von dieser Serie an bis ans Ende, dann die davor. Sie bleibt stehen, auch wenn Serien verschwinden.
    @State private var order: [String] = []
    @State private var place = 0
    /// Gegangene Schritte, zum Zurücknehmen.
    @State private var trail: [Step] = []
    @State private var viewing: LibItem?
    @State private var showsWhy = false
    @State private var comparing = false

    private struct Step {
        let place: Int
        /// Hat der Schritt etwas entschieden, das `undoPass` zurücknimmt?
        let decided: Bool
    }

    private var large: Bool { typeSize.isAccessibilitySize }
    private var current: String { order.indices.contains(place) ? order[place] : (order.isEmpty ? seriesID : "") }
    private var series: PhotoSeries? { store.report?.series.first { $0.id == current } }
    private var isOver: Bool { series == nil && store.choices.trash.isEmpty }
    private var canUndo: Bool { trail.last.map { !$0.decided || !store.passHistory.isEmpty } ?? false }

    var body: some View {
        Group {
            if let s = series {
                page(s)
            } else if !store.choices.trash.isEmpty {
                MarkedView(onUndo: canUndo ? { undo() } : nil)
            } else {
                LPage(title: T("series.title"), head: .sub) {
                    Text(T("series.gone")).lFont(.body).foregroundStyle(LStyle.mute).padding(.vertical, 16)
                }
            }
        }
        .onAppear {
            if ScreenshotSupport.opens("why") { showsWhy = true }
            if ScreenshotSupport.opens("viewer") { viewing = series.map { $0.members[$0.keepIndex].item } }
            guard order.isEmpty, let all = store.report?.series.map(\.id) else { return }
            let start = all.firstIndex(of: seriesID) ?? 0
            order = Array(all[start...]) + Array(all[..<start])
        }
        // Letzte Serie durch und nichts vorgemerkt, oder der Stapel ist gelöscht: zurück zur Liste.
        .onChange(of: isOver) { _, over in if over { dismiss() } }
        .mediaViewer($viewing)
        .fullScreenCover(isPresented: $comparing) {
            if let series { SeriesCompareView(series: series) }
        }
    }

    private func page(_ s: PhotoSeries) -> some View {
        // Die Wahl steht im Bericht selbst: Sie gilt auch für „Alle löschen“ und bleibt gemerkt.
        let k = s.keepIndex
        return LPage(title: T("series.ask"), head: .sub, trailing: AnyView(position(s, k)), foot: AnyView(foot(s)), footRolls: false) {
            // Bei Bedienhilfen-Schrift zuerst das Bild; der Satz steht dann bei den anderen Bildern, die man antippt.
            if !large { Hint(T("series.hint")) }
            keeper(s, k).padding(.top, 8)
            if s.members.count > 1 {
                TextLink(title: T("compare.open"), symbol: "rectangle.split.1x2") { comparing = true }
                    .accessibilityIdentifier("series.compare")
            }
            if large { Hint(T("series.hint")).padding(.top, 14) }
            others(s, k).padding(.top, 14)
            if large { keepAll(s, wide: true).padding(.top, 20) }
        }
        .id(s.id)
        .environment(\.namesFlaws, true)
        .saldoDialog($showsWhy, title: T("series.why"), message: explanation(s, k))
    }

    private func position(_ s: PhotoSeries, _ k: Int) -> some View {
        HStack(spacing: 12) {
            let count = max(1, order.count)
            Text(large ? T("count.of", place + 1, count) : T("series.position", place + 1, count))
                .lFont(.small).foregroundStyle(LStyle.mute).lineLimit(1).minimumScaleFactor(0.7)
            Menu {
                Button { showsWhy = true } label: { Label(T("series.why"), systemImage: "info.circle") }
                if canUndo {
                    Button { undo() } label: { Label(T("series.undo"), systemImage: "arrow.uturn.backward") }
                }
            } label: {
                RoundFace(symbol: "ellipsis")
            }
            .accessibilityLabel(T("series.more"))
            .accessibilityIdentifier("series.more")
        }
    }

    // MARK: Fuß

    /// Passt beides nebeneinander, steht die Haupthandlung rechts; sonst zuerst. Bei Bedienhilfen-Schrift steht nur sie fest,
    /// „Alle behalten“ folgt unter den Bildern.
    @ViewBuilder private func foot(_ s: PhotoSeries) -> some View {
        if large {
            mark(s)
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { keepAll(s, wide: false).fixedSize(horizontal: true, vertical: false); mark(s) }
                VStack(spacing: 10) { mark(s); keepAll(s, wide: true) }
            }
        }
    }

    private func mark(_ s: PhotoSeries) -> some View {
        let count = s.deletable().count
        return Button { step(decided: count > 0) { store.markSeries(s) } } label: {
            Text(count == 0 ? T("access.continue") : T("series.mark", count)).lineLimit(large ? nil : 1)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(LButtonStyle())
        .accessibilityIdentifier("series.mark")
    }

    private func keepAll(_ s: PhotoSeries, wide: Bool) -> some View {
        Button { step(decided: true) { store.keepSeries(s) } } label: {
            Text(T("series.keepAll")).lineLimit(1).frame(maxWidth: wide ? .infinity : nil)
        }
        .buttonStyle(LButtonStyle(kind: .soft))
        .accessibilityIdentifier("series.keepAll")
    }

    private func step(decided: Bool, _ change: () -> Void) {
        let from = place
        change()
        trail.append(Step(place: from, decided: decided))
        // Weiter zur nächsten Serie, die es noch gibt; danach folgt der Stapel.
        let left = Set((store.report?.series ?? []).map(\.id))
        var next = from + 1
        while next < order.count, !left.contains(order[next]) { next += 1 }
        withAnimation(.easeOut(duration: 0.2)) { place = next }
    }

    private func undo() {
        guard canUndo, let last = trail.popLast() else { return }
        if last.decided { store.undoPass() }
        withAnimation(.easeOut(duration: 0.2)) { place = last.place }
    }

    // MARK: Bilder

    private func keeper(_ s: PhotoSeries, _ k: Int) -> some View {
        let item = s.members[k].item
        return VStack(alignment: .leading, spacing: 8) {
            Tile(item: item, radius: LStyle.photoRadius)
                .frame(maxWidth: .infinity)
                .frame(height: large ? 200 : LStyle.fitted(276, least: 190))
                .verdict(.stays, size: 34)
                .overlay(alignment: .bottomTrailing) { if item.isFavorite { FavoriteMark().padding(6) } }
                .contentShape(Rectangle())
                // Halten vergrößert wie überall; Antippen auch, denn gewählt ist dieses Bild schon.
                .onTapGesture { viewing = item }
                .onLongPressGesture(minimumDuration: 0.35) { viewing = item }
                .accessibilityElement(children: .ignore)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { viewing = item }
                .accessibilityLabel(T("series.keeps", k + 1))
                .accessibilityHint(T("viewer.open"))
                .accessibilityIdentifier("series.keeper")
            // Der Grund steht unter dem Bild und nie darauf: Er hat sonst gerade die Augen verdeckt, um die es geht.
            // Daneben ein Strich je Bild: Der schwarze wandert mit, wenn man ein anderes Bild wählt.
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                keptLine(s)
                Spacer(minLength: 0)
                if !large { StrokeBar.small(s.strokes).alignmentGuide(.firstTextBaseline) { $0[.bottom] } }
            }
        }
    }

    private func keptLine(_ s: PhotoSeries) -> some View {
        (Text(T("series.keepBadge")).font(.custom(LType.strong, size: 17, relativeTo: .body))
            + Text(s.keepReasons.first.map { $0.keeps.hasPrefix(",") ? $0.keeps : " " + $0.keeps } ?? "").font(.custom(LType.regular, size: 17, relativeTo: .body)).foregroundColor(LStyle.mute))
            .foregroundStyle(LStyle.fg)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func others(_ s: PhotoSeries, _ k: Int) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .top), count: large ? 2 : 3)
        return LazyVGrid(columns: columns, spacing: 10) {
            ForEach(Array(s.members.enumerated()).filter { $0.offset != k }, id: \.element.id) { i, member in
                other(member, number: i + 1, reason: s.rejectReason(i).label) {
                    withAnimation(reduceMotion ? nil : .spring(response: 0.3)) { store.choose(member.id, in: s) }
                }
            }
        }
    }

    private func other(_ member: SeriesMember, number: Int, reason: String, choose: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Tile(item: member.item)
                .frame(maxWidth: .infinity)
                .frame(height: 82)
                .verdict(member.item.isProtected ? .stays : .goes)
                .overlay(alignment: .bottomTrailing) { if member.item.isFavorite { FavoriteMark() } }
            // Alle Gründe gleich groß: Was nicht in eine Zeile passt, bekommt eine zweite, statt kleiner zu werden.
            Text(reason).lFont(.small).foregroundStyle(LStyle.mute).lineLimit(2).fixedSize(horizontal: false, vertical: true)
        }
        .pick(on: false, tap: choose, hold: { viewing = member.item })
        .accessibilityLabel(T("series.keepThis", number, reason))
        .accessibilityIdentifier("series.other")
    }

    /// Messwerte des bleibenden Bildes neben dem Durchschnitt der Serie: warum gerade dieses bleibt, und was nach dem Löschen kommt.
    private func explanation(_ s: PhotoSeries, _ k: Int) -> String {
        let m = s.members[k].metrics
        let all = s.members.map(\.metrics)
        let best = max(1, all.map(\.sharpness).max() ?? 1)
        let average = all.map(\.sharpness).reduce(0, +) / Double(max(1, all.count)) / best
        let exposure = m.brightness < 0.12 ? T("series.exp.dark") : (m.brightness > 0.92 ? T("series.exp.bright") : T("series.exp.good"))
        let own = Int((m.sharpness / best * 100).rounded()), mean = Int((average * 100).rounded())
        var lines = [T("series.sharpness") + ": " + T("series.sharpness.value", own, mean)]
        // Ohne Gesicht gibt es dazu nichts zu sagen.
        if m.faces > 0 { lines.append(T("series.eyes") + ": " + T("count.of", m.eyesOpen, m.faces)) }
        lines.append(T("series.exposure") + ": " + exposure)
        return lines.joined(separator: "\n") + "\n\n" + T("expired.hint")
    }
}

/// Der Weg-Stapel: alles Vorgemerkte aus Serien und Durchgang noch einmal im Bild, darunter der eine Löschknopf.
struct MarkedView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    /// Aus dem Durchgang geöffnet: Zurück führt dorthin.
    var onBack: (() -> Void)? = nil
    /// Nach der letzten Serie: letzten Schritt zurücknehmen.
    var onUndo: (() -> Void)? = nil
    @State private var viewing: LibItem?

    var body: some View {
        let items = store.trashItems()
        let undo = onUndo.map { action in
            AnyView(RoundButton(symbol: "arrow.uturn.backward", label: T("series.undo"), action: action))
        }
        LPage(title: T("marked.title"), head: .sub, trailing: undo, onBack: onBack,
              foot: items.isEmpty ? nil : AnyView(StackButton(items: items)), footRolls: false) {
            if items.isEmpty {
                Text(T("marked.empty")).lFont(.body).foregroundStyle(LStyle.mute).padding(.vertical, 16)
            } else {
                BigNumber(bytes: ByteSum(items).bytes, isEstimate: ByteSum(items).isEstimate, size: 64).padding(.top, 6)
                Text(T("pass.marked.note")).lFont(.body).foregroundStyle(LStyle.mute)
                MarkedGrid(items: items, viewing: $viewing).padding(.top, 18)
                AfterNote()
            }
        }
        .mediaViewer($viewing, onKeep: { store.rescue($0.id) })
        .onAppear { if ScreenshotSupport.opens("marked") { viewing = items.first } }
        .onChange(of: items.isEmpty) { _, isEmpty in
            guard isEmpty else { return }
            if let onBack { onBack() } else { dismiss() }
        }
    }
}

/// Vier Bilder je Reihe. Antippen zeigt groß, dort lässt sich eines doch behalten.
struct MarkedGrid: View {
    let items: [LibItem]
    @Binding var viewing: LibItem?

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 4), spacing: 4) {
            ForEach(items) { item in
                Button { viewing = item } label: {
                    // Tickets ganz, mit Rand unter dem Strichcode.
                    Tile(item: item, whole: item.isScreenshot)
                        .frame(maxWidth: .infinity).frame(height: 108)
                        .verdict(.goes, size: 22)
                        .contentShape(Rectangle())
                }
                    .buttonStyle(.plain)
                    .accessibilityLabel([item.date.map { Fmt.day($0) }, Fmt.size(item)].compactMap { $0 }.joined(separator: ", "))
                    .accessibilityHint(T("viewer.open"))
            }
        }
    }
}

/// „12 löschen“ für den ganzen Stapel. iOS fragt danach noch einmal.
struct StackButton: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    let items: [LibItem]
    @State private var busy = false

    var body: some View {
        DeleteButton(count: items.count, busy: busy, id: "pass.delete") {
            guard !busy else { return }
            busy = true
            Task {
                _ = await deleteItems(items, area: nil, store: store, core: core)
                busy = false
            }
        }
    }
}
