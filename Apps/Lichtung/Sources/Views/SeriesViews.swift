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
            .dockPadded()
            .navigationDestination(for: StartRoute.self) { route in
                switch route {
                case .area(let area): AreaScreen(area: area).dockPadded()
                case .series(let id): SeriesDetailView(seriesID: id).dockPadded()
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

/// Alle Serien als Filmstreifen, mit „alle Vorschläge löschen“.
struct SeriesListView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var busy = false

    private var series: [PhotoSeries] { store.report?.series ?? [] }
    private var proposal: [LibItem] { store.report?.proposal(.series) ?? [] }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    BackLabel()
                    PageHead(kicker: nil, title: T("series.title"),
                             detail: T("series.detail", series.count, Fmt.size(proposal)))
                    if store.isScanning && series.isEmpty { ScanningCard() }
                    if series.isEmpty && !store.isScanning {
                        Text(T("series.empty")).textRole(.body).foregroundStyle(LStyle.mute).padding(.vertical, 20)
                    }
                    if let dups = store.report?.duplicates, !dups.isEmpty {
                        NavigationLink(value: StartRoute.area(.duplicates)) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(AreaKind.duplicates.title).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                                    Text(T("detail.duplicates", store.report?.count(.duplicates) ?? 0)).textRole(.note).foregroundStyle(LStyle.mute)
                                }
                                Spacer()
                                Text(Fmt.size(store.report?.sum(.duplicates) ?? ByteSum())).textRole(.body).foregroundStyle(LStyle.sub)
                                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(LStyle.edge)
                            }
                            .lCard(padding: 14)
                        }
                        .buttonStyle(.plain)
                    }
                    ForEach(series) { s in
                        NavigationLink(value: StartRoute.series(s.id)) {
                            SeriesRow(series: s)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("series.row")
                    }
                }
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }
            DeleteBar(title: proposal.isEmpty ? T("bar.none") : T("series.bar", proposal.count, Fmt.size(proposal)),
                      detail: T("bar.bestStays"), enabled: !proposal.isEmpty && !busy) {
                busy = true
                Task {
                    _ = await deleteItems(proposal, area: .series, store: store, core: core)
                    busy = false
                }
            }
        }
        .lichtBackground()
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// Eine Serie als Bildstreifen: das bleibende Bild voll, die anderen blass.
private struct SeriesRow: View {
    let series: PhotoSeries

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(series.date.map(Fmt.dayMonthShort) ?? "–").textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                Text(T("series.count", series.members.count)).textRole(.note).foregroundStyle(LStyle.mute)
                Spacer()
                Text(T("series.rowAway", series.deletable().count, Fmt.size(series.deletable().map(\.item))))
                    .textRole(.note).foregroundStyle(LStyle.sub)
            }
            PhotoStrip(items: series.members.map(\.item), keep: series.keepIndex)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}

/// Schlichter Bildstreifen: was bleibt, steht voll und zuerst; was weg kann, ist blass.
struct PhotoStrip: View {
    let items: [LibItem]
    let keep: Int
    var onOpen: ((LibItem) -> Void)? = nil

    private var ordered: [LibItem] {
        guard items.indices.contains(keep) else { return items }
        return [items[keep]] + items.enumerated().filter { $0.offset != keep }.map(\.element)
    }

    var body: some View {
        HStack(spacing: 6) {
            // Höchstens 5 Bilder; sind es mehr, steht auf dem letzten, wie viele noch folgen.
            let rest = ordered.count - 5
            ForEach(ordered.prefix(5)) { item in
                let stays = item.id == ordered.first?.id || item.isProtected
                let isLast = rest > 0 && item.id == ordered[4].id
                AssetThumb(item: item)
                    .frame(maxWidth: .infinity)
                    .frame(height: 64)
                    .opacity(stays ? 1 : 0.45)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(alignment: .bottomTrailing) { if item.isFavorite { FavoriteMark() } }
                    .overlay {
                        if isLast {
                            Text("+\(rest)").lFont(.mono(15, .semibold)).foregroundStyle(LStyle.fg)
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(Capsule().fill(LStyle.card.opacity(0.92)))
                        }
                    }
                    .contentShape(Rectangle())
                    .modifier(OpenOnTap(item: item, action: onOpen))
            }
        }
    }
}

/// Antippen öffnet das Bild groß; ohne `action` bleibt der Streifen reine Anzeige.
private struct OpenOnTap: ViewModifier {
    let item: LibItem
    let action: ((LibItem) -> Void)?

    func body(content: Content) -> some View {
        if let action {
            Button { action(item) } label: { content }
                .buttonStyle(.plain)
                .accessibilityLabel(T("viewer.open"))
        } else {
            content.accessibilityHidden(true)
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
            let away = s.deletable()
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Button { dismiss() } label: {
                                Text(T("series.back")).lFont(.label).foregroundStyle(LStyle.fg)
                            }
                            .buttonStyle(.plain)
                            Spacer()
                            let pos = (store.report?.series.firstIndex(where: { $0.id == s.id }) ?? 0) + 1
                            Text(T("series.position", pos, store.report?.series.count ?? 0)).textRole(.note).foregroundStyle(LStyle.mute)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(T("series.ask")).lFont(.head(28)).foregroundStyle(LStyle.fg)
                                .accessibilityAddTraits(.isHeader)
                            if !large { Text([s.date.map(Fmt.dayMonthShort), T("series.count", s.members.count)].compactMap { $0 }.joined(separator: " · "))
                                .font(.system(.subheadline)).foregroundStyle(LStyle.sub) }
                        }
                        keeper(s, k)
                        others(s, k)
                        if !large { Text(T("series.hint")).textRole(.note).foregroundStyle(LStyle.mute) }
                        Button {
                            store.keepSeries(s)
                            dismiss()
                        } label: {
                            Text(T("series.keepAll")).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(LButtonStyle(kind: .outline))
                        meters(s, k).padding(.top, 4)
                    }
                    .padding(.horizontal, LStyle.gutter)
                    .padding(.top, 12)
                    .padding(.bottom, 20)
                }
                DeleteBar(title: away.isEmpty ? T("bar.none") : T("series.bar", away.count, Fmt.size(away.map(\.item))),
                          detail: T("bar.iosAsks"), enabled: !away.isEmpty && !busy) {
                    busy = true
                    Task {
                        let ok = await deleteItems(away.map(\.item), area: .series, store: store, core: core)
                        busy = false
                        if ok { dismiss() }
                    }
                }
            }
            .lichtBackground()
            .toolbar(.hidden, for: .navigationBar)
            .mediaViewer($viewing)
        } else {
            VStack(spacing: 12) {
                Text(T("series.gone")).textRole(.body).foregroundStyle(LStyle.mute)
                Button(T("series.back")) { dismiss() }.textRole(.bodyStrong).foregroundStyle(LStyle.ac)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .lichtBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func keeper(_ s: PhotoSeries, _ k: Int) -> some View {
        let item = s.members[k].item
        let why = s.keepReasons.map(\.label).joined(separator: " · ")
        return VStack(alignment: .leading, spacing: 8) {
            Button { viewing = item } label: {
                AssetThumb(item: item)
                    .frame(maxWidth: .infinity)
                    .frame(height: large ? 180 : 260)
                    .clipShape(RoundedRectangle(cornerRadius: LStyle.radius, style: .continuous))
                    .overlay(alignment: .bottomTrailing) { if item.isFavorite { FavoriteMark().padding(6) } }
                    .overlay(alignment: .topLeading) {
                        if large {
                            Text(T("series.keepBadge")).textRole(.bodyStrong).foregroundStyle(LStyle.ac)
                                .padding(.horizontal, 12).padding(.vertical, 4)
                                .background(Capsule().fill(LStyle.card)).padding(10)
                        }
                    }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("series.keeps", k + 1))
            .accessibilityHint(T("viewer.open"))
            .accessibilityIdentifier("series.keeper")
            if !large {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(T("series.keepBadge")).textRole(.bodyStrong).foregroundStyle(LStyle.ac)
                    Text(why).textRole(.body).foregroundStyle(LStyle.sub)
                }
            }
        }
    }

    private func others(_ s: PhotoSeries, _ k: Int) -> some View {
        let width: CGFloat = large ? 140 : 84
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 8) {
                ForEach(Array(s.members.enumerated()).filter { $0.offset != k }, id: \.element.id) { i, member in
                    let stays = member.item.isProtected
                    let reason = s.rejectReason(i).label
                    VStack(alignment: .leading, spacing: 4) {
                        AssetThumb(item: member.item)
                            .frame(width: width, height: 84)
                            .opacity(stays ? 1 : 0.45)
                            .clipShape(RoundedRectangle(cornerRadius: LStyle.smallRadius, style: .continuous))
                            .overlay(alignment: .bottomTrailing) { if member.item.isFavorite { FavoriteMark() } }
                        Text(reason).textRole(.note).foregroundStyle(LStyle.mute).lineLimit(1).minimumScaleFactor(0.7).frame(width: width, alignment: .leading)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { store.choose(member.id, in: s) }
                    .accessibilityIdentifier("series.other")
                    .onLongPressGesture { viewing = member.item }
                    .accessibilityElement(children: .ignore)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityLabel(T("series.keepThis", i + 1, reason))
                    .accessibilityAction { store.choose(member.id, in: s) }
                    .accessibilityAction(named: Text(T("viewer.open"))) { viewing = member.item }
                }
            }
        }
    }

    private func meters(_ s: PhotoSeries, _ k: Int) -> some View {
        let m = s.members[k].metrics
        let all = s.members.map(\.metrics)
        let maxSharp = max(1, all.map(\.sharpness).max() ?? 1)
        let avgSharp = all.map(\.sharpness).reduce(0, +) / Double(max(1, all.count)) / maxSharp
        let sharpScore = Int((m.sharpness / maxSharp * 100).rounded())
        let eyesText = m.faces > 0 ? T("series.eyes.value", m.eyesOpen, m.faces) : T("series.eyes.none")
        let avgEyes = all.map { $0.faces > 0 ? Double($0.eyesOpen) / Double($0.faces) : 1 }.reduce(0, +) / Double(max(1, all.count))
        let exposure: String = m.brightness < 0.12 ? T("series.exp.dark") : (m.brightness > 0.92 ? T("series.exp.bright") : T("series.exp.good"))
        return VStack(alignment: .leading, spacing: 8) {
            Text(T("series.meters.note")).lFont(.mono(10, .medium)).foregroundStyle(LStyle.mute)
            meter(T("series.sharpness"), value: m.sharpness / maxSharp, average: avgSharp, text: "\(sharpScore)")
            meter(T("series.eyes"), value: m.faces > 0 ? Double(m.eyesOpen) / Double(m.faces) : 1, average: avgEyes, text: eyesText)
            meter(T("series.exposure"), value: 1 - min(1, abs(m.brightness - 0.5) * 2), average: nil, text: exposure)
        }
    }

    private func meter(_ title: String, value: Double, average: Double?, text: String) -> some View {
        HStack(spacing: 10) {
            Text(title).textRole(.note).foregroundStyle(LStyle.fg).frame(width: 96, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    LengthBar(fraction: value, color: LStyle.ac, height: 8)
                    if let average {
                        Rectangle().fill(LStyle.mute).frame(width: 2, height: 14)
                            .offset(x: geo.size.width * min(1, max(0, average)) - 1)
                    }
                }
                .frame(height: 14)
            }
            .frame(height: 14)
            Text(text).lFont(.mono(12, .bold)).foregroundStyle(LStyle.fg).frame(minWidth: 52, alignment: .trailing)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(text)")
    }
}
