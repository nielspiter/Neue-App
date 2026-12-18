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
                             detail: T("series.detail", series.count, Fmt.bytes(proposal.reduce(0) { $0 + $1.bytes })))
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
                                Text(Fmt.bytes(store.report?.bytes(.duplicates) ?? 0)).lFont(.mono(14, .bold)).foregroundStyle(LStyle.fg)
                                Image(systemName: "chevron.right").foregroundStyle(LStyle.mute)
                            }
                            .padding(12)
                            .lEdge()
                        }
                        .buttonStyle(.plain)
                    }
                    ForEach(Array(series.enumerated()), id: \.element.id) { index, s in
                        NavigationLink(value: StartRoute.series(s.id)) {
                            SeriesRow(series: s)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }
            DeleteBar(title: T("bar.seriesAll", proposal.count, Fmt.bytes(proposal.reduce(0) { $0 + $1.bytes })),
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

/// Eine Serie als Filmstreifen: bestes Bild rot umrandet, die anderen durchgekreuzt.
private struct SeriesRow: View {
    let series: PhotoSeries

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(series.date.map(Fmt.dayMonthShort) ?? "–").textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                Text(T("series.row", series.members.count, Fmt.bytes(series.totalBytes))).textRole(.note).foregroundStyle(LStyle.mute)
                Spacer()
                Text(T("series.rowAway", series.members.count - 1, Fmt.bytes(series.deletableBytes)))
                    .lFont(.mono(11, .bold)).foregroundStyle(LStyle.ac)
            }
            FilmStrip(items: series.members.map(\.item), keep: series.keepIndex)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}

/// Schwarzer Filmstreifen mit Perforation.
struct FilmStrip: View {
    let items: [LibItem]
    var keep: Int? = nil

    var body: some View {
        VStack(spacing: 3) {
            perforation
            HStack(spacing: 3) {
                ForEach(Array(items.prefix(6).enumerated()), id: \.element.id) { i, item in
                    AssetThumb(item: item)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .overlay { if let keep, i != keep { CrossMark().padding(4) } }
                        .overlay { if i == keep { RoundedRectangle(cornerRadius: LStyle.smallRadius, style: .continuous).strokeBorder(LStyle.ac, lineWidth: 3) } }
                }
            }
            perforation
        }
        .padding(4)
        .background(Color(white: 0.08))
        .accessibilityHidden(true)
    }

    private var perforation: some View {
        HStack(spacing: 6) {
            ForEach(0..<18, id: \.self) { _ in
                Rectangle().fill(Color(white: 0.85)).frame(width: 6, height: 4)
            }
        }
        .frame(maxWidth: .infinity)
        .clipped()
    }
}

/// Serie (Entwurf 2 „Bestes Bild mit Messwerten“): bestes Bild groß mit Stempel, Messbalken gegen den
/// Serien-Schnitt, der Rest mit Kreuz und kurzem Grund. Antippen wählt ein anderes Bild zum Behalten.
struct SeriesDetailView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    let seriesID: String
    @State private var keep: Int? = nil
    @State private var busy = false

    private var series: PhotoSeries? { store.report?.series.first { $0.id == seriesID } }

    var body: some View {
        if let s = series {
            let k = min(keep ?? s.keepIndex, s.members.count - 1)
            let away = s.deletable(keep: k)
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Button { dismiss() } label: {
                                Text(T("series.back")).lFont(.label).foregroundStyle(LStyle.fg)
                            }
                            .buttonStyle(.plain)
                            Spacer()
                            let pos = (store.report?.series.firstIndex(where: { $0.id == s.id }) ?? 0) + 1
                            Text(T("series.position", pos, store.report?.series.count ?? 0)).lFont(.mono(12, .bold)).foregroundStyle(LStyle.mute)
                        }
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(s.date.map(Fmt.dayMonthShort) ?? "–").lFont(.head(26)).foregroundStyle(LStyle.fg)
                            Text(T("series.row", s.members.count, Fmt.bytes(s.totalBytes))).textRole(.note).foregroundStyle(LStyle.mute)
                        }
                        Text(T("series.ask")).lFont(.head(28)).foregroundStyle(LStyle.fg)
                        Text(T("series.ask.why", k + 1, (k == s.keepIndex ? s.keepReasons.map(\.label) : [T("reason.yourChoice")]).joined(separator: " · ")))
                            .textRole(.note).foregroundStyle(LStyle.mute)
                            .fixedSize(horizontal: false, vertical: true)
                        grid(s, k)
                        Button {
                            store.keepSeries(s)
                            dismiss()
                        } label: {
                            Text(T("series.keepAll")).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(LButtonStyle(kind: .outline))
                        meters(s, k).lCard(padding: 16)
                    }
                    .padding(.horizontal, LStyle.gutter)
                    .padding(.top, 12)
                    .padding(.bottom, 20)
                }
                DeleteBar(title: T("series.bar", away.count, Fmt.bytes(away.reduce(0) { $0 + $1.item.bytes })),
                          detail: T("series.bar.hint"), enabled: !away.isEmpty && !busy) {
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
        } else {
            Text(T("series.gone")).textRole(.body).foregroundStyle(LStyle.mute)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .lichtBackground()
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

    /// Raster „Welches bleibt?“ (Platz 1 Fassung 2, Serie c2): drei Spalten, das bleibende Bild mit Akzent-Rand,
    /// jedes andere mit Auswahl-Kreis und eigenem Grund. Antippen macht ein anderes Bild zum bleibenden.
    private func grid(_ s: PhotoSeries, _ k: Int) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 9), count: 3)
        return LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
            ForEach(Array(s.members.enumerated()), id: \.element.id) { i, member in
                Button { keep = i } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        AssetThumb(item: member.item)
                            .aspectRatio(1, contentMode: .fit)
                            .lEdge(i == k ? LStyle.ac : Color.clear, radius: 14, width: i == k ? 3 : 0)
                            .overlay(alignment: .topTrailing) {
                                if i != k { CheckBox(on: true).padding(6) }
                            }
                            .overlay(alignment: .bottomLeading) {
                                if i == k {
                                    Text(T("series.keepBadge")).lFont(.mono(11, .semibold))
                                        .padding(.horizontal, 8).padding(.vertical, 3)
                                        .background(Capsule().fill(LStyle.ac))
                                        .foregroundStyle(Color.white)
                                        .padding(6)
                                }
                            }
                        Text(i == k ? (k == s.keepIndex ? (s.keepReasons.first?.label ?? T("reason.yourChoice")) : T("reason.yourChoice"))
                                    : s.rejectReason(i, keep: k).label)
                            .textRole(.note)
                            .foregroundStyle(i == k ? LStyle.ac : LStyle.mute)
                            .lineLimit(1)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(i == k ? T("series.keeps", i + 1) : T("series.keepThis", i + 1, s.rejectReason(i, keep: k).label))
            }
        }
    }
}
