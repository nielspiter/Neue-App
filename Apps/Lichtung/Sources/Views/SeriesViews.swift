import SwiftUI
import PhotoCore

/// Reiter „Serien“: Liste der Serien, dahinter das beste Bild je Serie.
struct SeriesTab: View {
    @Environment(LibraryStore.self) private var store
    @State private var path: [StartRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if store.hasAccess { SeriesListView() } else { AccessView() }
            }

            .navigationDestination(for: StartRoute.self) { route in
                switch route {
                case .area(let area): AreaScreen(area: area)
                case .series(let id): SeriesDetailView(seriesID: id)
                }
            }
            .onAppear {
                if ScreenshotSupport.startTab == "serie", path.isEmpty, let first = store.report?.series.first {
                    path = [.series(first.id)]
                }
            }
        }
    }
}

/// Alle Serien als Posten mit Bildstreifen, mit „alle Vorschläge löschen“.
struct SeriesListView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var busy = false

    private var series: [PhotoSeries] { store.report?.series ?? [] }
    private var proposal: [LibItem] { store.report?.proposal(.series) ?? [] }

    var body: some View {
        let series = self.series, proposal = self.proposal
        StatementPage(title: T("series.title"),
                      foot: series.isEmpty ? nil : AnyView(foot(proposal))) {
            if store.report == nil {
                ScanningBlock()
            } else {
                if !series.isEmpty {
                    Text(T("series.top")).textRole(.note).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
                }
                if let dups = store.report?.duplicates, !dups.isEmpty {
                    NavigationLink(value: StartRoute.area(.duplicates)) {
                        LedgerRow(title: AreaKind.duplicates.title, value: Fmt.size(store.report?.sum(.duplicates) ?? ByteSum()), opens: true)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 6)
                    DashRule().padding(.bottom, 6)
                }
                if series.isEmpty {
                    Text(T("series.empty")).textRole(.body).foregroundStyle(LStyle.mute).padding(.vertical, 16)
                }
                LazyVStack(alignment: .leading, spacing: 18) {
                    ForEach(series) { s in
                        NavigationLink(value: StartRoute.series(s.id)) {
                            SeriesRow(series: s)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("series.row")
                    }
                }
                if !series.isEmpty { AfterNote() }
            }
        }
    }

    private func foot(_ proposal: [LibItem]) -> some View {
        DeleteFoot(items: proposal, title: T("total.away", proposal.count), busy: busy) {
            busy = true
            Task {
                _ = await deleteItems(proposal, area: .series, store: store, core: core)
                busy = false
            }
        }
    }
}

/// Eine Serie als Posten: Tag, Uhrzeit, Anzahl, was weg kann; darunter der Bildstreifen, das bleibende Bild voll, die anderen blass.
private struct SeriesRow: View {
    let series: PhotoSeries

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            LedgerRow(title: SeriesText.title(series), value: Fmt.size(series.deletable().map(\.item)), note: SeriesText.detail(series),
                      opens: true, minHeight: 44)
            PhotoStrip(items: series.members.map(\.item), keep: series.keepIndex)
        }
        .contentShape(Rectangle())
    }
}

/// Der Name einer Serie: der Augenblick, in dem sie entstand. Was darauf zu sehen ist, weiß die App nicht und behauptet es nicht.
enum SeriesText {
    /// „Montag, 12. Okt.“
    static func title(_ s: PhotoSeries) -> String { s.date.map { Fmt.weekday($0) } ?? T("series.count", s.members.count) }

    /// „16:04 · 7 Bilder“
    static func detail(_ s: PhotoSeries) -> String {
        [s.date.map(Fmt.time), T("series.count", s.members.count)].compactMap { $0 }.joined(separator: " · ")
    }
}

/// Schlichter Bildstreifen: was bleibt, steht voll und zuerst; was weg kann, ist blass.
struct PhotoStrip: View {
    let items: [LibItem]
    let keep: Int
    /// Vorgeschlagen, soll aber bleiben.
    var spared: Set<String> = []
    /// Antippen und Halten; ohne sie ist der Streifen reine Anzeige.
    var onPick: ((LibItem) -> Void)? = nil
    var onOpen: ((LibItem) -> Void)? = nil

    private var ordered: [LibItem] {
        guard items.indices.contains(keep) else { return items }
        return [items[keep]] + items.enumerated().filter { $0.offset != keep }.map(\.element)
    }

    var body: some View {
        let ordered = self.ordered
        // Höchstens 5 Bilder; sind es mehr, steht auf dem letzten, wie viele noch folgen. Lassen sie sich wählen, sind alle da.
        let limit = onPick == nil ? 5 : ordered.count
        let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: max(1, min(5, ordered.count)))
        LazyVGrid(columns: columns, spacing: 6) {
            ForEach(Array(ordered.prefix(limit).enumerated()), id: \.element.id) { index, item in
                picture(item, stays: index == 0 || item.isProtected || spared.contains(item.id),
                        more: index == limit - 1 ? ordered.count - limit : 0)
            }
        }
    }

    @ViewBuilder private func picture(_ item: LibItem, stays: Bool, more: Int) -> some View {
        let tile = AssetThumb(item: item)
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .fadedAway(!stays)
            .lEdge(stays ? LStyle.ac : LStyle.line, radius: LStyle.thumbRadius, width: stays ? 2 : 1)
            .overlay(alignment: .bottomTrailing) { if item.isFavorite { FavoriteMark() } }
            .overlay {
                if more > 0 {
                    Text("+\(more)").lFont(.mono(15, .semibold)).foregroundStyle(LStyle.fg)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Capsule().fill(LStyle.card.opacity(0.92)))
                }
            }
        if let onPick {
            tile
                .accessibilityElement()
                .accessibilityLabel(T(stays ? "series.keepBadge" : "reason.duplicate"))
                .pick(on: !stays, tap: { onPick(item) }, hold: { onOpen?(item) })
        } else {
            tile.accessibilityHidden(true)
        }
    }
}

/// Kleines Herz: in der Fotos-App als Favorit markiert.
struct FavoriteMark: View {
    var body: some View {
        Image(systemName: "heart.fill").font(.system(size: 11)).foregroundStyle(.white)
            .padding(5)
            .background(Circle().fill(Color.black.opacity(0.35)))
            .padding(4)
            .accessibilityHidden(true)
    }
}

/// Serie (Lichtung-D5): Das bleibende Bild groß, die übrigen klein und blass in einer Wischreihe. Antippen eines kleinen
/// Bildes macht es zum bleibenden, Antippen des großen öffnet es bildschirmfüllend.
struct SeriesDetailView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    let seriesID: String
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var busy = false
    @State private var viewing: LibItem?

    /// Bei Bedienhilfen-Schrift kleineres Bild, damit man auch sieht, was gelöscht wird (Nachprüfung 22.12.2026, Gestaltung 2).
    private var large: Bool { typeSize.isAccessibilitySize }

    private var series: PhotoSeries? { store.report?.series.first { $0.id == seriesID } }

    var body: some View {
        if let s = series {
            // Die Wahl steht im Bericht selbst: Sie gilt auch für „alle Vorschläge löschen“ und bleibt gemerkt.
            let k = s.keepIndex
            let away = s.deletable().map(\.item)
            StatementPage(title: T("series.ask"), trailing: AnyView(position(s)), trailingIsText: true,
                          foot: AnyView(foot(away))) {
                Text(SeriesText.title(s) + " · " + SeriesText.detail(s)).textRole(.note).foregroundStyle(LStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
                keeper(s, k).padding(.top, 12)
                // „Alle behalten“ steht beim Namen der Reihe, nicht darunter: Dort lag es bei großer Schrift halb in der Ausblendung.
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(T("series.rest")).textRole(.bodyStrong).foregroundStyle(LStyle.fg).lineLimit(1).minimumScaleFactor(0.7)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 0)
                    Button {
                        store.keepSeries(s)
                        dismiss()
                    } label: {
                        Text(T("series.keepAll")).textRole(.bodyStrong).foregroundStyle(LStyle.link).lineLimit(1).minimumScaleFactor(0.7)
                            .frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 8)
                others(s, k)
                Text(T("series.hint")).textRole(.note).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                measures(s, k).padding(.top, 8)
                AfterNote()
            }
            .mediaViewer($viewing)
        } else {
            StatementPage(title: T("series.title")) {
                Text(T("series.gone")).textRole(.body).foregroundStyle(LStyle.mute).padding(.vertical, 16)
            }
        }
    }

    private func position(_ s: PhotoSeries) -> some View {
        let all = store.report?.series ?? []
        let place = (all.firstIndex { $0.id == s.id } ?? 0) + 1
        return Text(T("series.position", place, all.count)).textRole(.note).foregroundStyle(LStyle.mute).lineLimit(1)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func foot(_ away: [LibItem]) -> some View {
        DeleteFoot(items: away, title: T("total.away", away.count), busy: busy) {
            busy = true
            Task {
                let ok = await deleteItems(away, area: .series, store: store, core: core)
                busy = false
                if ok { dismiss() }
            }
        }
    }

    private func keeper(_ s: PhotoSeries, _ k: Int) -> some View {
        let item = s.members[k].item
        let why = s.keepReasons.map(\.label).joined(separator: " · ")
        return VStack(alignment: .leading, spacing: 8) {
            AssetThumb(item: item)
                .frame(maxWidth: .infinity)
                .frame(height: large ? 150 : 250)
                .lEdge(radius: LStyle.radius)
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
            if large {
                // Der Grund steht unter dem Bild und nie darauf: Er hat sonst gerade die Augen verdeckt, um die es geht.
                Text(([T("series.keepBadge")] + s.keepReasons.prefix(1).map(\.label)).joined(separator: " · "))
                    .textRole(.bodyStrong).foregroundStyle(LStyle.link).lineLimit(1).minimumScaleFactor(0.5)
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(T("series.keepBadge")).textRole(.bodyStrong).foregroundStyle(LStyle.link)
                    Text(why).textRole(.body).foregroundStyle(LStyle.sub)
                }
            }
        }
    }

    private func others(_ s: PhotoSeries, _ k: Int) -> some View {
        let width: CGFloat = large ? 150 : 104
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 8) {
                ForEach(Array(s.members.enumerated()).filter { $0.offset != k }, id: \.element.id) { i, member in
                    let stays = member.item.isProtected
                    let reason = s.rejectReason(i).label
                    VStack(alignment: .leading, spacing: 4) {
                        AssetThumb(item: member.item)
                            .frame(width: width, height: 92)
                            .lEdge(stays ? LStyle.ac : LStyle.line, radius: LStyle.thumbRadius, width: stays ? 2 : 1)
                            .overlay(alignment: .bottomTrailing) { if member.item.isFavorite { FavoriteMark() } }
                        Text(reason).textRole(.note).foregroundStyle(LStyle.mute).lineLimit(1).minimumScaleFactor(0.7).frame(width: width, alignment: .leading)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { store.choose(member.id, in: s) }
                    .accessibilityIdentifier("series.other")
                    .onLongPressGesture(minimumDuration: 0.35) { viewing = member.item }
                    .accessibilityElement(children: .ignore)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityLabel(T("series.keepThis", i + 1, reason))
                    .accessibilityAction { store.choose(member.id, in: s) }
                    .accessibilityAction(named: Text(T("viewer.open"))) { viewing = member.item }
                }
            }
            .padding(.horizontal, LStyle.gutter)
        }
        // Die Reihe läuft bis an den Bildschirmrand, statt am Seitenrand abgeschnitten zu enden.
        .padding(.horizontal, -LStyle.gutter)
    }

    /// Messwerte des bleibenden Bildes, dahinter der Durchschnitt der Serie: warum gerade dieses bleibt.
    private func measures(_ s: PhotoSeries, _ k: Int) -> some View {
        let m = s.members[k].metrics
        let all = s.members.map(\.metrics)
        let best = max(1, all.map(\.sharpness).max() ?? 1)
        let average = all.map(\.sharpness).reduce(0, +) / Double(max(1, all.count)) / best
        let exposure = m.brightness < 0.12 ? T("series.exp.dark") : (m.brightness > 0.92 ? T("series.exp.bright") : T("series.exp.good"))
        return VStack(spacing: 0) {
            LedgerRow(title: T("series.sharpness"),
                      value: T("series.sharpness.value", Int((m.sharpness / best * 100).rounded()), Int((average * 100).rounded())), minHeight: 40)
            // Ohne Gesicht gibt es dazu nichts zu sagen.
            if m.faces > 0 { LedgerRow(title: T("series.eyes"), value: T("series.eyes.value", m.eyesOpen, m.faces), minHeight: 40) }
            LedgerRow(title: T("series.exposure"), value: exposure, minHeight: 40)
        }
    }
}
