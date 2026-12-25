import SwiftUI
import UIKit
import PhotoCore

/// Wohin der Start führt.
enum StartRoute: Hashable {
    case area(AreaKind)
    case series(String)
}

/// Start als Auszug (dritter Durchgang, Entwurf B): große Zahl mit doppelter Linie, der Balken ihrer Posten, die Posten selbst, dann was
/// nicht mitzählt (große Videos, Durchgang). Unter der Abrisskante der eine Knopf.
struct StartView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var path: [StartRoute] = []
    @State private var showsInfo = false
    let onPass: () -> Void

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if !store.hasAccess {
                    AccessView()
                } else if let report = store.report {
                    statement(report)
                } else {
                    StatementPage(title: "FotoSaldo") { ScanningBlock() }
                }
            }

            .navigationDestination(for: StartRoute.self) { route in
                switch route {
                case .area(let area): AreaScreen(area: area)
                case .series(let id): SeriesDetailView(seriesID: id)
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

    /// Posten der großen Zahl, der größte zuerst: So stehen Zeilen und Balken in derselben Reihenfolge. Was noch keinen Betrag hat
    /// („8 zum Prüfen“), steht am Ende.
    static func rows(_ report: LibraryReport) -> [AreaKind] {
        let areas = LibraryReport.counted.filter { report.count($0) > 0 }
        return areas.enumerated().sorted { a, b in
            let x = report.bytes(a.element), y = report.bytes(b.element)
            return x == y ? a.offset < b.offset : x > y
        }.map(\.element)
    }

    /// Anteile der Posten mit Betrag an der großen Zahl, in der Reihenfolge der Zeilen.
    static func shares(_ report: LibraryReport) -> [Double] {
        let bytes = rows(report).map { report.bytes($0) }.filter { $0 > 0 }
        let whole = Double(max(1, bytes.reduce(0, +)))
        return bytes.map { Double($0) / whole }
    }

    /// Beschriftung und Ziel des einen Hauptknopfs: was im Fragebogen gewählt wurde, sonst der größte Posten.
    static func primary(_ report: LibraryReport, goal: String? = nil) -> (title: String, area: AreaKind)? {
        let wanted: AreaKind? = {
            switch goal {
            case "screenshots": return report.bytes(.expired) > 0 ? .expired : .oldScreenshots
            case "series": return .series
            case "videos": return .videos
            default: return nil
            }
        }()
        let first: AreaKind
        if let wanted, report.bytes(wanted) > 0 {
            first = wanted
        } else if let top = rows(report).first {
            first = top
        } else if report.count(.videos) > 0 {
            first = .videos
        } else {
            return nil
        }
        let sum = report.sum(first)
        return (sum.bytes > 0 ? T("start.begin", first.title, Fmt.size(sum)) : T("start.checkArea", first.title), first)
    }

    private func statement(_ report: LibraryReport) -> some View {
        let primary = Self.primary(report, goal: OnboardingStore.load()["goal"])
        let rows = Self.rows(report)
        let hasVideos = report.count(.videos) > 0
        let isEmpty = rows.isEmpty && !hasVideos
        let foot = Button {
            if let primary { path.append(.area(primary.area)) } else { onPass() }
        } label: {
            Text(primary?.title ?? T("start.passRow", Fmt.month(report.passMonth))).lineLimit(1).frame(maxWidth: .infinity)
        }
        .buttonStyle(LButtonStyle())
        .accessibilityIdentifier("start.primary")

        return StatementPage(title: "FotoSaldo", trailing: AnyView(stamp(report)), trailingIsText: true, foot: AnyView(foot)) {
            if store.access == .limited { limitedHint.padding(.top, 8) }
            if isEmpty { empty(report) } else { saldo(report) }
            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.element) { i, area in areaRow(area, report, mark: LStyle.step(i)) }
            }
            .padding(.top, 10)
            if !isEmpty {
                DashRule().padding(.vertical, 4)
                // Zählt nicht in die große Zahl, darum unter der gestrichelten Linie, mit Bild und mit dem Grund.
                if hasVideos {
                    Button { path.append(.area(.videos)) } label: {
                        pictured(report.videos.first) {
                            LedgerRow(title: AreaKind.videos.title, value: Fmt.size(report.sum(.videos)), note: report.proposed.bytes > 0 ? T("videos.pick") : nil, opens: true)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(AreaText.detail(.videos, report))
                    .accessibilityIdentifier("start.area.videos")
                }
                Button(action: onPass) {
                    let marked = store.choices.trash.count
                    pictured(nextInPass(report)) {
                        LedgerRow(title: T("start.passRow", Fmt.month(report.passMonth)), value: T("start.passOpen", passCount(report)),
                                  note: marked > 0 ? T("start.marked", marked) : nil, opens: true)
                    }
                }
                .buttonStyle(.plain)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(T("start.footer", Fmt.number(report.scannedCount), Self.whole(report)) + (report.scannedIsEstimate ? " " + T("start.footer.estimate") : ""))
                if report.seriesUnchecked > 0 { Text(T("start.seriesUnchecked", Fmt.number(report.seriesUnchecked))) }
                if report.copiesUnchecked > 0 { Text(T("start.copiesUnchecked", Fmt.number(report.copiesUnchecked))) }
            }
            .textRole(.note).foregroundStyle(LStyle.mute)
            .padding(.top, 12)
        }
        .refreshable { await store.scan() }
        .saldoDialog($showsInfo, title: T("start.info"), message: T("start.saldo.note"))
    }

    @ViewBuilder private func stamp(_ report: LibraryReport) -> some View {
        if store.isScanning {
            ProgressView().controlSize(.small).accessibilityLabel(T("scan.running"))
        } else {
            Text(T("start.asOf", Fmt.stamp(report.scannedAt))).textRole(.note).foregroundStyle(LStyle.mute).lineLimit(1)
        }
    }

    /// Alles, was durchgesehen wurde. Steht unten bei der Anzahl und nicht am Balken: Der zeigt nur, woraus die große Zahl besteht.
    private static func whole(_ report: LibraryReport) -> String {
        Fmt.size(ByteSum(bytes: report.scannedBytes, isEstimate: report.scannedIsEstimate))
    }

    /// Große Zahl = Summe der Posten darunter ohne Videos. Gibt es nur große Videos, steht deren Summe da und heißt auch so.
    @ViewBuilder private func saldo(_ report: LibraryReport) -> some View {
        let proposed = report.proposed, videos = report.sum(.videos)
        let onlyVideos = proposed.bytes == 0 && videos.bytes > 0
        let main = onlyVideos ? videos : proposed
        Saldo(number: main.bytes > 0 ? Fmt.bytes(main.bytes) : ByteFormat.zero(), circa: main.isEstimate)
            .padding(.top, 14)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("start.saldo.a11y", Fmt.size(main)))
        Button { showsInfo = true } label: {
            HStack(spacing: 6) {
                Text(onlyVideos ? T("start.onlyVideos") : T("start.canGo")).textRole(.body).multilineTextAlignment(.leading)
                Image(systemName: "info.circle").font(.system(size: 16))
            }
            .foregroundStyle(LStyle.sub)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("start.info"))
        if proposed.bytes > 0 {
            // „Davon“: Der Balken teilt die große Zahl auf, nicht die ganze Mediathek.
            Text(T("start.of")).textRole(.note).foregroundStyle(LStyle.mute).padding(.top, 4).accessibilityHidden(true)
            SaldoBar(shares: Self.shares(report)).padding(.top, 6)
        }
    }

    /// Nichts gefunden: Der Auszug steht auf null, und das ist ein gutes Ergebnis.
    private func empty(_ report: LibraryReport) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Saldo(number: ByteFormat.zero()).padding(.top, 14).padding(.bottom, 14)
            Text(T("start.empty.title")).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
            Text(T("start.empty.body")).textRole(.body).foregroundStyle(LStyle.sub).fixedSize(horizontal: false, vertical: true)
            past.padding(.top, 18)
        }
    }

    /// Was bisher gelöscht wurde, Monat für Monat, mit Summe. Vor dem ersten Löschen steht hier nichts.
    @ViewBuilder private var past: some View {
        let months = store.ledger.past(6)
        if let first = store.ledger.firstMonth.flatMap({ Ledger.date(ofMonth: $0) }), !months.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                DashRule().padding(.bottom, 6)
                ForEach(months) { month in
                    LedgerRow(title: Fmt.month(month.date), value: Fmt.size(ByteSum(bytes: month.freed, isEstimate: month.isEstimate)), minHeight: 42)
                }
                DashRule().padding(.vertical, 8)
                TotalRow(title: T("start.since", Fmt.month(first)),
                         value: Fmt.size(ByteSum(bytes: store.ledger.totalFreed, isEstimate: store.ledger.totalIsEstimate)))
                    .padding(.top, 4)
            }
        }
    }

    /// Zeile mit echtem Bild davor.
    private func pictured<Row: View>(_ item: LibItem?, @ViewBuilder row: () -> Row) -> some View {
        HStack(spacing: 12) {
            if let item { AssetThumb(item: item).frame(width: 44, height: 44).lEdge(radius: 7) }
            row()
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }

    private func nextInPass(_ report: LibraryReport) -> LibItem? {
        let marked = store.choices.trashIDs, kept = store.choices.kept
        return report.monthItems.first { !kept.contains($0.id) && !marked.contains($0.id) }
    }

    private func areaRow(_ area: AreaKind, _ report: LibraryReport, mark: Color?) -> some View {
        let sum = report.sum(area)
        let value: String
        if sum.bytes > 0 {
            value = Fmt.size(sum)
        } else if area == .expired {
            // Nichts davon ist eindeutig vorbei: Dann steht da, was zu tun ist, und nicht „0 MB“.
            value = T("expired.unsure", report.expired.count)
        } else {
            value = T("old.badge")
        }
        return Button { path.append(.area(area)) } label: {
            LedgerRow(title: area.title, value: value, mark: sum.bytes > 0 ? mark : nil, indented: true, opens: true)
        }
        .buttonStyle(.plain)
        .accessibilityHint(AreaText.detail(area, report))
        .accessibilityIdentifier("start.area.\(area.rawValue)")
    }

    /// Wie viele Bilder im Monat des Durchgangs noch zu entscheiden sind.
    private func passCount(_ report: LibraryReport) -> Int {
        let marked = store.choices.trashIDs, kept = store.choices.kept
        return report.monthItems.filter { !kept.contains($0.id) && !marked.contains($0.id) }.count
    }

    private var limitedHint: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("start.limited")).textRole(.note).foregroundStyle(LStyle.sub).fixedSize(horizontal: false, vertical: true)
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            } label: {
                Text(T("start.limited.change")).font(LType.font(.footnote, .semibold)).foregroundStyle(LStyle.link)
                    .frame(minHeight: 32).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}

/// Ein Satz je Bereich, wird bei den Zeilen des Starts vorgelesen.
enum AreaText {
    static func detail(_ area: AreaKind, _ r: LibraryReport) -> String {
        switch area {
        case .expired: return T("detail.expired")
        case .series: return TCount("detail.series", r.count(.series))
        case .duplicates: return T("detail.duplicates", r.count(.duplicates))
        case .oldScreenshots: return T("detail.old")
        case .videos: return T("detail.videos", Fmt.size(r.sum(.videos)))
        }
    }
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
