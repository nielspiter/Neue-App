import SwiftUI
import UIKit
import PhotoCore

/// Wohin der Start führt.
enum StartRoute: Hashable {
    case area(AreaKind)
    case series(String)
}

/// Start „Nächster Schritt zuerst“ (Entwurf 5) mit MB-Maßstab aus Entwurf 2: oben groß der nächste Bereich mit
/// Megabyte und „Jetzt prüfen“, darunter der Maßstab und die übrigen Bereiche nummeriert mit MB, „zusammen 2,4 GB“.
struct StartView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var path: [StartRoute] = []
    let onPass: () -> Void

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if !store.hasAccess {
                    AccessView()
                } else if let report = store.report {
                    content(report)
                } else {
                    ScrollView { ScanningCard().padding(LStyle.gutter).padding(.top, 40) }
                }
            }
            .lichtBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: StartRoute.self) { route in
                switch route {
                case .area(let area): AreaScreen(area: area)
                case .series(let id): SeriesDetailView(seriesID: id)
                }
            }
            .onAppear {
                if ScreenshotSupport.startTab == "videos", path.isEmpty { path = [.area(.videos)] }
            }
        }
    }

    /// Reihenfolge: das gewählte Ziel aus dem Fragebogen (falls etwas da ist), sonst Abgelaufenes, dann nach Größe;
    /// große Videos zum Schluss (die wählt man selbst).
    static func order(_ report: LibraryReport, goal: String?) -> [AreaKind] {
        var counted = LibraryReport.counted.filter { report.count($0) > 0 }
        counted.sort { a, b in
            if a == .expired { return true }
            if b == .expired { return false }
            return report.bytes(a) > report.bytes(b)
        }
        var all = counted
        if report.count(.videos) > 0 { all.append(.videos) }
        let preferred: AreaKind? = {
            switch goal {
            case "screenshots": return .expired
            case "series": return .series
            case "videos": return .videos
            default: return nil
            }
        }()
        if let p = preferred, let i = all.firstIndex(of: p) { all.insert(all.remove(at: i), at: 0) }
        return all
    }

    private func content(_ report: LibraryReport) -> some View {
        let order = Self.order(report, goal: OnboardingStore.load()["goal"])
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(T("start.kicker", Fmt.dayMonth(report.scannedAt))).lFont(.label).foregroundStyle(LStyle.mute)
                    Spacer()
                    if store.isScanning {
                        ProgressView().controlSize(.small)
                    } else {
                        Text(T("start.asOf", Fmt.time(report.scannedAt))).lFont(.label).foregroundStyle(LStyle.mute)
                    }
                }
                .padding(.bottom, 10)

                if store.access == .limited {
                    limitedHint.padding(.bottom, 12)
                }

                if let next = order.first {
                    NextBlock(area: next, index: 1, total: order.count, report: report) {
                        path.append(.area(next))
                    }
                } else {
                    emptyBlock
                }

                if order.count > 1 {
                    Text(T("start.after")).lFont(.label).foregroundStyle(LStyle.mute)
                        .padding(.top, 22)
                    MBRuler(segments: LibraryReport.counted.map { RulerSegment(area: $0, bytes: report.bytes($0)) })
                        .padding(.vertical, 8)
                    ForEach(Array(order.dropFirst().enumerated()), id: \.element) { offset, area in
                        Button { path.append(.area(area)) } label: {
                            AreaRow(number: offset + 2, area: area, report: report)
                        }
                        .buttonStyle(.plain)
                    }
                }
                HStack {
                    Spacer()
                    Text(T("start.total", Fmt.bytes(report.proposedBytes)))
                        .lFont(.mono(12, .medium)).foregroundStyle(LStyle.mute)
                }
                .padding(.top, 10)

                Button(action: onPass) {
                    HStack {
                        Text(T("start.pass", report.passOrder.count, Fmt.month(.now))).textRole(.bodyStrong)
                        Image(systemName: "arrow.right").foregroundStyle(LStyle.ac)
                    }
                    .foregroundStyle(LStyle.fg)
                }
                .buttonStyle(.plain)
                .padding(.top, 22)

                Text(T("start.footer", Fmt.number(report.scannedCount), Fmt.bytes(report.scannedBytes)))
                    .textRole(.note).foregroundStyle(LStyle.mute)
                    .padding(.top, 14)
            }
            .padding(.horizontal, LStyle.gutter)
            .padding(.top, 12)
        }
        .refreshable { await store.scan() }
    }

    private var limitedHint: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("start.limited")).textRole(.note).foregroundStyle(LStyle.fg)
            Button(T("start.limited.change")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .textRole(.note)
            .foregroundStyle(LStyle.ac)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(Rectangle().strokeBorder(LStyle.line, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
    }

    private var emptyBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("start.empty.title")).lFont(.head(26)).foregroundStyle(LStyle.fg)
            Text(T("start.empty.body")).textRole(.body).foregroundStyle(LStyle.mute)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(Rectangle().strokeBorder(LStyle.fg, lineWidth: 2))
    }
}

/// Großer Block „ALS NÄCHSTES · 1 VON 5“.
private struct NextBlock: View {
    let area: AreaKind
    let index: Int
    let total: Int
    let report: LibraryReport
    let onOpen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("start.next", index, total)).lFont(.label).foregroundStyle(LStyle.mute)
            Text(AreaText.headline(area, report)).lFont(.head(30)).foregroundStyle(LStyle.fg)
                .fixedSize(horizontal: false, vertical: true)
            Text(AreaText.detail(area, report)).textRole(.body).foregroundStyle(LStyle.fg)
            preview
                .frame(height: 120)
                .padding(.vertical, 6)
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(Fmt.bytes(report.bytes(area))).lFont(.mono(30, .heavy)).foregroundStyle(LStyle.fg)
                        .lineLimit(1).minimumScaleFactor(0.6)
                    Text(AreaText.effort(area, report)).textRole(.note).foregroundStyle(LStyle.mute)
                }
                Spacer(minLength: 8)
                Button(T("start.check"), action: onOpen)
                    .buttonStyle(LButtonStyle(kind: .red))
            }
        }
        .padding(18)
        .overlay(Rectangle().strokeBorder(LStyle.fg, lineWidth: 2))
    }

    /// Vorschau: drei Beispiele des Bereichs, bei Abgelaufenem mit Stempel.
    @ViewBuilder
    private var preview: some View {
        let items = AreaText.previewItems(area, report)
        HStack(spacing: 8) {
            ForEach(Array(items.prefix(3).enumerated()), id: \.element.id) { offset, item in
                AssetThumb(item: item)
                    .frame(maxWidth: .infinity)
                    .frame(height: 112)
                    .overlay(Rectangle().strokeBorder(LStyle.line, lineWidth: 1))
                    .overlay(alignment: .bottomTrailing) {
                        if area == .expired, offset == items.prefix(3).count - 1 {
                            Stamp(text: T("stamp.expiredPlain"), size: 11).padding(6)
                        }
                    }
                    .rotationEffect(.degrees(Double(offset - 1) * 2))
            }
            if items.isEmpty { Spacer() }
        }
    }
}

/// Zeile der Liste „DANACH“: Nummer, Titel, Grund, MB.
private struct AreaRow: View {
    let number: Int
    let area: AreaKind
    let report: LibraryReport

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text("\(number)").lFont(.mono(13, .bold)).foregroundStyle(LStyle.mute)
            VStack(alignment: .leading, spacing: 2) {
                Text(area.title).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                Text(AreaText.detail(area, report)).textRole(.note).foregroundStyle(LStyle.mute)
            }
            Spacer(minLength: 8)
            Text(Fmt.bytes(report.bytes(area)))
                .lFont(.mono(14, .bold))
                .foregroundStyle(area == .videos ? LStyle.mute : LStyle.fg)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { ThinRule() }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("start.check"))
    }
}

/// Texte je Bereich (Titel, Grund, Aufwand) für Start und Kopfzeilen.
enum AreaText {
    static func headline(_ area: AreaKind, _ r: LibraryReport) -> String {
        switch area {
        case .expired: return T("next.expired", r.count(.expired))
        case .series: return T("next.series", r.count(.series))
        case .duplicates: return T("next.duplicates", r.count(.duplicates))
        case .oldScreenshots: return T("next.old", r.count(.oldScreenshots))
        case .videos: return T("next.videos", r.count(.videos))
        }
    }

    static func detail(_ area: AreaKind, _ r: LibraryReport) -> String {
        switch area {
        case .expired: return T("detail.expired")
        case .series: return T("detail.series", r.count(.series))
        case .duplicates: return T("detail.duplicates", r.count(.duplicates))
        case .oldScreenshots: return T("detail.old")
        case .videos: return T("detail.videos", Fmt.bytes(r.bytes(.videos)))
        }
    }

    static func effort(_ area: AreaKind, _ r: LibraryReport) -> String {
        let minutes = max(1, r.count(area) / 25)
        return area == .videos ? T("effort.videos") : T("effort.minutes", minutes)
    }

    static func previewItems(_ area: AreaKind, _ r: LibraryReport) -> [LibItem] {
        switch area {
        case .expired: return r.expired.map(\.item)
        case .series: return r.series.compactMap { $0.members[safe: $0.keepIndex]?.item }
        case .duplicates: return r.duplicates.compactMap(\.items.first)
        case .oldScreenshots: return r.oldScreenshots
        case .videos: return r.videos
        }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}

/// Bereichs-Ansicht hinter dem Start.
struct AreaScreen: View {
    let area: AreaKind

    var body: some View {
        switch area {
        case .expired: ExpiredView()
        case .series: SeriesListView()
        case .duplicates: DuplicatesView()
        case .oldScreenshots: OldScreenshotsView()
        case .videos: VideosView()
        }
    }
}
