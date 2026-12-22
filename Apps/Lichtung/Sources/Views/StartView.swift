import SwiftUI
import UIKit
import PhotoCore

/// Wohin der Start führt.
enum StartRoute: Hashable {
    case area(AreaKind)
    case series(String)
}

/// Start (Lichtung-D1/D2, zweiter Durchgang): große Zahl = Summe der Zeilen ohne Videos, darunter „+ … große Videos“, blau
/// abgestufter Balken der Mediathek, der eine gefüllte Knopf und die Bereiche als ruhige Zeilen in den Farben des Balkens.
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

    /// Beschriftung und Ziel des einen Hauptknopfs: mit sicher Abgelaufenem anfangen, sonst mit dem größten Bereich.
    static func primary(_ report: LibraryReport, order: [AreaKind]) -> (title: String, area: AreaKind)? {
        let first: AreaKind? = report.bytes(.expired) > 0 ? .expired : order.first
        guard let first else { return nil }
        let sum = report.sum(first)
        return (sum.bytes > 0 ? T("start.begin", first.title, Fmt.size(sum)) : T("start.checkArea", first.title), first)
    }

    private func content(_ report: LibraryReport) -> some View {
        let order = Self.order(report, goal: OnboardingStore.load()["goal"])
        let rows = LibraryReport.counted.filter { report.count($0) > 0 }
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("FotoSaldo").lFont(.label).foregroundStyle(LStyle.fg)
                    Spacer()
                    if store.isScanning {
                        ProgressView().controlSize(.small)
                    } else {
                        Text(T("start.asOf", Fmt.stamp(report.scannedAt))).textRole(.note).foregroundStyle(LStyle.mute)
                    }
                }
                .padding(.bottom, 14)

                if store.access == .limited {
                    limitedHint.padding(.bottom, 16)
                }

                if report.proposed.bytes == 0 && report.bytes(.videos) == 0 { emptyBlock } else { saldo(report, order: order) }

                VStack(spacing: 0) {
                    ForEach(rows, id: \.self) { area in areaRow(area, report); ThinRule() }
                    // Nicht in der großen Zahl, darum mit Plus davor und zuletzt.
                    if report.count(.videos) > 0 { areaRow(.videos, report); ThinRule() }
                    Button(action: onPass) {
                        let marked = store.choices.trash.count
                        row(T("start.passRow", Fmt.month(report.passMonth)), Fmt.number(passCount(report)),
                            detail: marked > 0 ? T("start.marked", marked) : nil, dot: nil)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .lCard(padding: 0)
                .padding(.top, 20)

                VStack(alignment: .leading, spacing: 4) {
                    Text(T("start.footer", Fmt.number(report.scannedCount)) + (report.scannedIsEstimate ? " " + T("start.footer.estimate") : ""))
                    if report.seriesUnchecked > 0 { Text(T("start.seriesUnchecked", Fmt.number(report.seriesUnchecked))) }
                    if report.copiesUnchecked > 0 { Text(T("start.copiesUnchecked", Fmt.number(report.copiesUnchecked))) }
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

    /// Große Zahl = Summe der Zeilen darunter ohne Videos. Gibt es nur große Videos, steht deren Summe da und heißt auch so.
    @ViewBuilder private func saldo(_ report: LibraryReport, order: [AreaKind]) -> some View {
        let proposed = report.proposed, videos = report.sum(.videos)
        let onlyVideos = proposed.bytes == 0 && videos.bytes > 0
        let main = onlyVideos ? videos : proposed
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if main.isEstimate { Text(T("size.circa")).lFont(.display(24)).foregroundStyle(LStyle.sub) }
            Text(Fmt.bytes(main.bytes)).lFont(.display(60)).foregroundStyle(LStyle.fg)
                .lineLimit(1).minimumScaleFactor(0.6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("start.saldo.a11y", Fmt.size(main)))
        HStack(spacing: 6) {
            Text(T(onlyVideos ? "start.onlyVideos" : "start.canGo")).font(.system(.body)).foregroundStyle(LStyle.sub)
            Button { showsInfo = true } label: {
                Image(systemName: "info.circle").font(.system(size: 17)).foregroundStyle(LStyle.sub)
                    .frame(width: 32, height: 32).contentShape(Rectangle())
            }
            .accessibilityLabel(T("start.info"))
        }
        if videos.bytes > 0 && !onlyVideos {
            Text(T("start.plusVideos", Fmt.size(videos))).font(.system(.subheadline)).foregroundStyle(LStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        LibraryBar(report: report).padding(.top, 12)
        Text(T("start.ofTotal", Fmt.size(ByteSum(bytes: report.scannedBytes, isEstimate: report.scannedIsEstimate))))
            .textRole(.note).foregroundStyle(LStyle.mute)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.top, 6)
        if let main = Self.primary(report, order: order) {
            Button { path.append(.area(main.area)) } label: {
                Text(main.title).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
            }
            .buttonStyle(LButtonStyle())
            .padding(.top, 12)
            .accessibilityIdentifier("start.primary")
        }
    }

    private func areaRow(_ area: AreaKind, _ report: LibraryReport) -> some View {
        let sum = report.sum(area)
        // Alte Screenshots, von denen noch keiner gelesen ist, zählen nicht mit.
        let value = sum.bytes == 0 && area == .oldScreenshots ? T("old.badge") : (area == .videos ? "+ " : "") + Fmt.size(sum)
        return Button { path.append(.area(area)) } label: { row(area.title, value, detail: nil, dot: LStyle.color(area)) }
            .buttonStyle(.plain)
            .accessibilityHint(AreaText.detail(area, report))
            .accessibilityIdentifier("start.area.\(area.rawValue)")
    }

    /// Wie viele Bilder im Monat des Durchgangs noch zu entscheiden sind.
    private func passCount(_ report: LibraryReport) -> Int {
        let marked = store.choices.trashIDs, kept = store.choices.kept
        return report.monthItems.filter { !kept.contains($0.id) && !marked.contains($0.id) }.count
    }

    /// Zeile von mindestens 56 Punkt Höhe: Punkt in der Farbe des Balkens, Name links, Größe rechts.
    private func row(_ title: String, _ value: String, detail: String?, dot: Color?) -> some View {
        // Bei Bedienhilfen-Schrift steht der Wert unter dem Namen, sonst werden lange Namen getrennt oder gekürzt.
        let large = typeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
        return HStack(spacing: 12) {
            Circle().fill(dot ?? Color.clear).frame(width: 9, height: 9).accessibilityHidden(true)
            layout {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).foregroundStyle(LStyle.fg)
                    if let detail { Text(detail).textRole(.note).foregroundStyle(LStyle.mute) }
                }
                if !large { Spacer(minLength: 8) }
                Text(value).foregroundStyle(LStyle.sub)
            }
            if large { Spacer(minLength: 8) }
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(LStyle.edge)
                .accessibilityHidden(true)
        }
        .padding(.vertical, large ? 8 : 0)
        .textRole(.body)
        .lineLimit(1).minimumScaleFactor(0.7)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var limitedHint: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("start.limited")).textRole(.note).foregroundStyle(LStyle.fg)
            Button(T("start.limited.change")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .textRole(.bodyStrong)
            .foregroundStyle(LStyle.ac)
            .buttonStyle(.plain)
            .frame(minHeight: 32)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: LStyle.smallRadius, style: .continuous).fill(LStyle.ac2))
    }

    private var emptyBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("start.empty.title")).lFont(.head(26)).foregroundStyle(LStyle.fg)
            Text(T("start.empty.body")).textRole(.body).foregroundStyle(LStyle.mute)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
        case .videos: return T("detail.videos", Fmt.size(r.sum(.videos)))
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
