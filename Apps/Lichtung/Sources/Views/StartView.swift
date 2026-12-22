import SwiftUI
import UIKit
import PhotoCore

/// Wohin der Start führt.
enum StartRoute: Hashable {
    case area(AreaKind)
    case series(String)
}

/// Start (Lichtung-D1/D2): große Zahl, eine Zeile, blau abgestufter Balken der Mediathek, darunter der eine gefüllte
/// Knopf und die Bereiche als ruhige Zeilen.
struct StartView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var path: [StartRoute] = []
    @State private var showsInfo = false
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
            .dockPadded()
            .lichtBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: StartRoute.self) { route in
                switch route {
                case .area(let area): AreaScreen(area: area).dockPadded()
                case .series(let id): SeriesDetailView(seriesID: id).dockPadded()
                }
            }
            .onAppear {
                guard path.isEmpty else { return }
                switch ScreenshotSupport.startTab {
                case "videos": path = [.area(.videos)]
                case "duplicates": path = [.area(.duplicates)]
                case "old": path = [.area(.oldScreenshots)]
                default: break
                }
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

    /// Beschriftung und Ziel des einen Hauptknopfs: sicher Abgelaufenes löschen, sonst den größten Bereich prüfen.
    static func primary(_ report: LibraryReport, order: [AreaKind]) -> (title: String, area: AreaKind)? {
        if report.bytes(.expired) > 0 { return (T("start.deleteSafe", Fmt.bytes(report.bytes(.expired))), .expired) }
        guard let next = order.first else { return nil }
        return (T("start.checkArea", next.title), next)
    }

    private func content(_ report: LibraryReport) -> some View {
        let order = Self.order(report, goal: OnboardingStore.load()["goal"])
        let total = report.proposedBytes + report.bytes(.videos)
        let rows = AreaKind.allCases.filter { report.count($0) > 0 }
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("FotoSaldo").lFont(.label).foregroundStyle(LStyle.fg)
                    Spacer()
                    if store.isScanning {
                        ProgressView().controlSize(.small)
                    } else {
                        Text(T("start.asOf", Fmt.time(report.scannedAt))).textRole(.note).foregroundStyle(LStyle.mute)
                    }
                }
                .padding(.bottom, 14)

                if store.access == .limited {
                    limitedHint.padding(.bottom, 12)
                }

                if order.isEmpty {
                    emptyBlock
                } else {
                    Text(Fmt.bytes(total))
                        .lFont(.display(60))
                        .foregroundStyle(LStyle.fg)
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .accessibilityLabel(T("start.saldo.a11y", Fmt.bytes(total)))
                    HStack(spacing: 6) {
                        Text(T("start.canGo")).font(.system(.body)).foregroundStyle(LStyle.sub)
                        Button { showsInfo = true } label: {
                            Image(systemName: "info.circle").font(.system(size: 17)).foregroundStyle(LStyle.sub)
                                .frame(width: 32, height: 32).contentShape(Rectangle())
                        }
                        .accessibilityLabel(T("start.info"))
                    }
                    LibraryBar(report: report).padding(.top, 10)
                    Text(T("start.ofTotal", Fmt.bytes(report.scannedBytes))).textRole(.note).foregroundStyle(LStyle.mute)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.top, 6)

                    if let main = Self.primary(report, order: order) {
                        Button { path.append(.area(main.area)) } label: {
                            Text(main.title).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(LButtonStyle())
                        .padding(.top, 14)
                        .accessibilityIdentifier("start.primary")
                    }
                }

                VStack(spacing: 0) {
                    ForEach(rows, id: \.self) { area in
                        Button { path.append(.area(area)) } label: { row(area.title, Fmt.bytes(report.bytes(area))) }
                            .buttonStyle(.plain)
                            .accessibilityHint(AreaText.detail(area, report))
                            .accessibilityIdentifier("start.area.\(area.rawValue)")
                        ThinRule()
                    }
                    Button(action: onPass) {
                        row(T("start.passRow", Fmt.month(report.passMonth)), Fmt.number(passCount(report)))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .lCard(padding: 0)
                .padding(.top, 20)

                VStack(alignment: .leading, spacing: 4) {
                    Text(T("start.footer", Fmt.number(report.scannedCount), Fmt.bytes(report.scannedBytes)))
                    if report.seriesUnchecked > 0 { Text(T("start.seriesUnchecked", Fmt.number(report.seriesUnchecked))) }
                }
                .textRole(.note).foregroundStyle(LStyle.mute)
                .padding(.top, 14)
            }
            .padding(.horizontal, LStyle.gutter)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .refreshable { await store.scan() }
        .alert(T("start.info"), isPresented: $showsInfo) {
            Button(T("action.ok"), role: .cancel) {}
        } message: {
            Text(T("start.saldo.note") + "\n\n" + T("start.info.bar"))
        }
    }

    /// Wie viele Bilder im Monat des Durchgangs noch zu entscheiden sind.
    private func passCount(_ report: LibraryReport) -> Int {
        let marked = Set(store.passTrash)
        return report.monthItems.filter { !store.passKept.contains($0.id) && !marked.contains($0.id) }.count
    }

    /// Zeile von 60 Punkt Höhe: Name links, Größe rechts.
    private func row(_ title: String, _ value: String) -> some View {
        HStack(spacing: 12) {
            Text(title).foregroundStyle(LStyle.fg)
            Spacer(minLength: 8)
            Text(value).foregroundStyle(LStyle.sub)
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(LStyle.edge)
                .accessibilityHidden(true)
        }
        .textRole(.body)
        .lineLimit(typeSize.isAccessibilitySize ? 2 : 1).minimumScaleFactor(0.8)
        .frame(minHeight: 60)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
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
        .lEdge()
    }

    private var emptyBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("start.empty.title")).lFont(.head(26)).foregroundStyle(LStyle.fg)
            Text(T("start.empty.body")).textRole(.body).foregroundStyle(LStyle.mute)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .lEdge()
    }
}

/// Ein Satz je Bereich, wird bei den Zeilen des Starts vorgelesen.
enum AreaText {
    static func detail(_ area: AreaKind, _ r: LibraryReport) -> String {
        switch area {
        case .expired: return T("detail.expired")
        case .series: return T("detail.series", r.count(.series))
        case .duplicates: return T("detail.duplicates", r.count(.duplicates))
        case .oldScreenshots: return T("detail.old")
        case .videos: return T("detail.videos", Fmt.bytes(r.bytes(.videos)))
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
