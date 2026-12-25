import SwiftUI
import UIKit
import PhotoCore

/// Wohin Start und Serien führen.
enum StartRoute: Hashable {
    case area(AreaKind)
    case series(String)
    /// Der Weg-Stapel
    case marked
}

extension View {
    /// Dieselben Ziele hinter Start und Serien.
    func startDestinations(_ path: Binding<[StartRoute]>) -> some View {
        navigationDestination(for: StartRoute.self) { route in
            switch route {
            case .area(let area): AreaScreen(area: area, open: { path.wrappedValue.append($0) })
            case .series(let id): SeriesDetailView(seriesID: id)
            case .marked: MarkedView()
            }
        }
    }
}

/// Start: die große Zahl, darunter ein Strich je Bild, das weg kann, und das Feld aus den eigenen Bildern. Große Videos zählen nicht mit und stehen
/// darum als eigene Zeile darunter.
struct StartView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var path: [StartRoute]
    @State private var showsInfo = false
    let onPass: () -> Void

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if !store.hasAccess {
                    AccessView()
                } else if let report = store.report {
                    page(report)
                } else {
                    LPage(title: "FotoSaldo") { ScanningBlock() }
                }
            }
            .startDestinations($path)
        }
    }

    // MARK: Rechnung

    /// Bereiche der großen Zahl, der größte zuerst. Was noch keinen Betrag hat („8 zum Prüfen“), steht am Ende.
    static func rows(_ report: LibraryReport) -> [AreaKind] {
        let areas = LibraryReport.counted.filter { report.count($0) > 0 }
        return areas.enumerated().sorted { a, b in
            let x = report.bytes(a.element), y = report.bytes(b.element)
            return x == y ? a.offset < b.offset : x > y
        }.map(\.element)
    }

    /// Anteile der Bereiche mit Betrag an der großen Zahl, in der Reihenfolge der Flächen.
    static func shares(_ report: LibraryReport) -> [Double] {
        let bytes = rows(report).map { report.bytes($0) }.filter { $0 > 0 }
        let whole = Double(max(1, bytes.reduce(0, +)))
        return bytes.map { Double($0) / whole }
    }

    /// Beträge zum Anzeigen: Zusammengezählt ergeben sie genau die große Zahl, auch gerundet.
    static func amounts(_ report: LibraryReport) -> [AreaKind: ByteSum] {
        let areas = rows(report).filter { report.bytes($0) > 0 }
        let bytes = ByteFormat.aligned(areas.map { report.bytes($0) })
        var result: [AreaKind: ByteSum] = [:]
        for (area, value) in zip(areas, bytes) { result[area] = ByteSum(bytes: value, isEstimate: report.sum(area).isEstimate) }
        return result
    }

    /// Beschriftung und Ziel des einen Hauptknopfs: was im Fragebogen gewählt wurde, sonst der größte Bereich.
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
        return (T("start.review.\(first.rawValue)"), first)
    }

    // MARK: Seite

    private func page(_ report: LibraryReport) -> some View {
        let primary = Self.primary(report, goal: OnboardingStore.load()["goal"])
        let foot = Button {
            if let primary { open(primary.area) } else { onPass() }
        } label: {
            primaryLabel(primary?.title ?? T("start.passRow", Fmt.month(report.passMonth)), size: primary.map { size($0.area, report) })
        }
        .buttonStyle(LButtonStyle())
        .accessibilityIdentifier("start.primary")

        return LPage(title: "FotoSaldo", trailing: AnyView(progress), foot: AnyView(foot), footRolls: false, hasMenu: true) {
            if store.access == .limited { limitedHint }
            if primary == nil { empty(report) } else { filled(report) }
            marked(report)
        }
        .refreshable { await store.scan() }
        .saldoDialog($showsInfo, title: T("start.info"), message: explanation(report))
    }

    /// Der Knopf sagt, was er bringt: „Serien durchsehen 1,05 GB“, derselbe Betrag wie am Block. Bei Bedienhilfen-Schrift ohne Betrag,
    /// damit der feste Knopf eine Zeile bleibt; der Betrag steht in der Zeile des Bereichs.
    private func primaryLabel(_ title: String, size: String?) -> some View {
        HStack(spacing: 9) {
            Text(title)
            if let size, !typeSize.isAccessibilitySize { Text(size).lFont(.body) }
        }
        .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
        .frame(maxWidth: .infinity)
    }

    private func size(_ area: AreaKind, _ report: LibraryReport) -> String {
        Fmt.size(Self.amounts(report)[area] ?? report.sum(area))
    }

    /// Serien haben einen eigenen Menüpunkt; dort geht es auch vom Start aus weiter.
    private func open(_ area: AreaKind) {
        if area == .series { store.tab = "series" } else { path.append(.area(area)) }
    }

    /// Neben dem Titel steht nur etwas, wenn gerade gesucht wird. Der Stand der letzten Suche steht hinter dem „i“.
    @ViewBuilder private var progress: some View {
        if store.isScanning { ProgressView().controlSize(.small).accessibilityLabel(T("scan.running")) }
    }

    /// Große Zahl = Summe der Flächen, ohne Videos. Gibt es nur große Videos, steht deren Summe da und heißt auch so.
    @ViewBuilder private func filled(_ report: LibraryReport) -> some View {
        let onlyVideos = report.proposed.bytes == 0 && report.count(.videos) > 0
        let main = onlyVideos ? report.sum(.videos) : report.proposed
        BigNumber(bytes: main.bytes, isEstimate: main.isEstimate)
            .padding(.top, 6)
            .accessibilityLabel(T("start.saldo.a11y", Fmt.size(main)))
        // Die Zahl der Bilder erklärt das Strichband darunter: je Bild ein Strich. Bei Bedienhilfen-Schrift bleibt es bei einer Zeile.
        infoButton(onlyVideos ? T("start.onlyVideos") : canGo(report))
        if onlyVideos {
            SpaceField(areas: [FieldArea(id: AreaKind.videos.rawValue, bytes: main.bytes, items: FieldArea.pictures(.videos, report))],
                       height: LStyle.fieldHeight, onTap: { _ in open(.videos) })
                .padding(.top, 8)
        } else {
            field(report)
        }
        ForEach(Self.rows(report).filter { report.bytes($0) == 0 }, id: \.self) { unread($0, report) }
        if report.count(.videos) > 0, !onlyVideos { videos(report) }
    }

    /// „können weg, 386 Bilder“
    private func canGo(_ report: LibraryReport) -> String {
        typeSize.isAccessibilitySize ? T("start.canGo") : T("start.canGo") + ", " + count(report)
    }

    /// „386 Bilder“; beginnt die Sprache mit dem Wort („zdjęcia: 386“), steht es mitten im Satz klein.
    private func count(_ report: LibraryReport) -> String {
        let text = TCount("series.count", photoCount(report))
        return text.prefix(1).lowercased() + text.dropFirst()
    }

    private func photoCount(_ report: LibraryReport) -> Int {
        FieldArea.all(report).compactMap { AreaKind(rawValue: $0.id) }.reduce(0) { $0 + report.photos($1).count }
    }

    private func infoButton(_ title: String) -> some View {
        Button { showsInfo = true } label: {
            HStack(spacing: 6) {
                Text(title).lFont(.body).multilineTextAlignment(.leading)
                Image(systemName: "info.circle").lFont(.body)
            }
            .foregroundStyle(LStyle.mute)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("start.info"))
        .accessibilityIdentifier("start.info")
    }

    @ViewBuilder private func field(_ report: LibraryReport) -> some View {
        let areas = FieldArea.all(report), amounts = Self.amounts(report)
        let kinds = areas.compactMap { AreaKind(rawValue: $0.id) }
        let go: (String) -> Void = { id in if let area = AreaKind(rawValue: id) { open(area) } }
        // Dieselbe Reihenfolge wie im Feld; jeder Abschnitt führt in seinen Bereich.
        StrokeBar(sections: kinds.map { [PassMark](repeating: .goes, count: report.photos($0).count) }, height: 44, rows: 4,
                  onTap: { if kinds.indices.contains($0) { open(kinds[$0]) } })
            .padding(.bottom, 8)
        if typeSize.isAccessibilitySize {
            SpaceField(areas: areas, height: 168, onTap: go).padding(.vertical, 8)
            ForEach(kinds, id: \.self) { area in
                Button { open(area) } label: {
                    LineRow(title: area.title, value: amounts[area].map { Fmt.size($0) }, opens: true)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("start.area.\(area.rawValue)")
                ThinRule()
            }
        } else {
            SpaceField(areas: areas, height: LStyle.fieldHeight, captions: Self.captions(report), onTap: go).padding(.top, 4)
        }
    }

    /// Name und Betrag je Fläche; „Gelöscht“ zeigt damit, was noch weg kann.
    static func captions(_ report: LibraryReport) -> [String: FieldCaption] {
        var result: [String: FieldCaption] = [:]
        for (area, sum) in amounts(report) {
            result[area.rawValue] = FieldCaption(title: area.title, value: Fmt.size(sum), hint: AreaText.detail(area, report))
        }
        return result
    }

    /// Ein Bereich ohne Betrag: Dann steht da, was zu tun ist, und nicht „0 MB“.
    private func unread(_ area: AreaKind, _ report: LibraryReport) -> some View {
        Button { open(area) } label: {
            LineRow(title: area.title, value: area == .expired ? T("expired.unsure", report.expired.count) : T("old.badge"), opens: true)
        }
        .buttonStyle(.plain)
        .accessibilityHint(AreaText.detail(area, report))
        .accessibilityIdentifier("start.area.\(area.rawValue)")
    }

    /// Oft der größte Posten, zählt aber nicht mit: Videos wählt man selbst.
    private func videos(_ report: LibraryReport) -> some View {
        VStack(spacing: 0) {
            ThinRule().padding(.top, 8)
            Button { open(.videos) } label: {
                HStack(spacing: 12) {
                    if let first = report.videos.first { Tile(item: first, radius: 8).frame(width: 44, height: 44).overlay { PlayMark(size: 14) } }
                    VStack(alignment: .leading, spacing: 0) {
                        Text(AreaKind.videos.title).lFont(.body).foregroundStyle(LStyle.fg)
                        if typeSize.isAccessibilitySize { videoSum(report) }
                        Text(T("videos.pick")).lFont(.small).foregroundStyle(LStyle.mute)
                    }
                    Spacer(minLength: 8)
                    if !typeSize.isAccessibilitySize { videoSum(report) }
                    Chevron()
                }
                .padding(.vertical, 6)
                .frame(minHeight: 58)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(AreaText.detail(.videos, report))
            .accessibilityIdentifier("start.area.videos")
        }
    }

    private func videoSum(_ report: LibraryReport) -> some View {
        Text(Fmt.size(report.sum(.videos))).lFont(.strong).foregroundStyle(LStyle.fg).lineLimit(1).minimumScaleFactor(0.7)
    }

    /// Nichts gefunden: Das ganze Band ist schwarz, jedes Bild bleibt, und das ist ein gutes Ergebnis.
    private func empty(_ report: LibraryReport) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            BigNumber(bytes: 0).padding(.top, 6)
            Text(T("start.empty.title")).lFont(.section).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            Text(T("start.empty.body")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 4)
            // Dasselbe Band wie sonst, nur ohne Blau: Alle angesehenen Bilder bleiben.
            StrokeBar(sections: [[PassMark](repeating: .stays, count: min(report.scannedCount, 5000))], height: 104, rows: 8)
                .padding(.top, 24).padding(.bottom, 24)
            if let first = store.ledger.firstMonth.flatMap({ Ledger.date(ofMonth: $0) }) {
                LineRow(title: T("start.since", Fmt.month(first)),
                        value: Fmt.size(ByteSum(bytes: store.ledger.totalFreed, isEstimate: store.ledger.totalIsEstimate)), mutedTitle: true, minHeight: 36)
            }
            LineRow(title: T("start.seen"), value: TCount("balance.deleted", report.scannedCount), mutedTitle: true, minHeight: 36)
            infoButton(T("start.info"))
        }
    }

    /// Vorgemerktes zählt nicht mehr in die große Zahl. Damit es niemand vergisst, steht es hier.
    @ViewBuilder private func marked(_ report: LibraryReport) -> some View {
        if !store.choices.trash.isEmpty {
            let items = store.trashItems()
            if !items.isEmpty {
                ThinRule().padding(.top, 8)
                MarkedRow(items: items) { path.append(.marked) }
            }
        }
    }

    /// Alles zur großen Zahl an einer Stelle: was sie zählt, was angesehen wurde und was noch nicht.
    private func explanation(_ report: LibraryReport) -> String {
        let whole = Fmt.size(ByteSum(bytes: report.scannedBytes, isEstimate: report.scannedIsEstimate))
        var parts = [T("start.saldo.note"), T("band.note"), T("start.footer", Fmt.number(report.scannedCount), whole) + " (" + T("start.asOf", Fmt.stamp(report.scannedAt)) + ")"]
        if report.scannedIsEstimate { parts.append(T("start.footer.estimate")) }
        if report.seriesUnchecked > 0 { parts.append(T("start.seriesUnchecked", Fmt.number(report.seriesUnchecked))) }
        if report.copiesUnchecked > 0 { parts.append(T("start.copiesUnchecked", Fmt.number(report.copiesUnchecked))) }
        parts.append(T("start.pull"))
        return parts.joined(separator: "\n\n")
    }

    private var limitedHint: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("start.limited")).lFont(.small).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
            TextLink(title: T("start.limited.change")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
        }
    }
}

/// Ein Satz je Bereich, wird auf dem Start vorgelesen.
enum AreaText {
    static func detail(_ area: AreaKind, _ r: LibraryReport) -> String {
        switch area {
        case .expired: return T("detail.expired")
        case .series: return TCount("detail.series", r.count(.series))
        case .duplicates: return TCount("dups.count", r.count(.duplicates))
        case .oldScreenshots: return T("detail.old")
        case .videos: return T("detail.videos", Fmt.size(r.sum(.videos)))
        }
    }
}

/// Bereich hinter dem Start.
struct AreaScreen: View {
    let area: AreaKind
    let open: (StartRoute) -> Void

    var body: some View {
        switch area {
        case .expired: ExpiredView()
        case .series: SeriesListView(open: open)
        case .duplicates: DuplicatesView()
        case .oldScreenshots: OldScreenshotsView()
        case .videos: VideosView()
        }
    }
}
