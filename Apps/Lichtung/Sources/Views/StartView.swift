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

/// Start: die große Zahl, darunter für jedes Bild dahinter ein Strich. Es folgt der nächste Schritt als große Bildfläche und je Bereich eine
/// Zeile mit eigenem Vorschaubild, der größte Posten oben. Große Videos zählen nicht zur großen Zahl und stehen darum als eigener Block
/// unter den gezählten Bereichen.
struct StartView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var path: [StartRoute]
    @State private var showsInfo = false
    /// Seite der quadratischen Vorschaubilder in den Zeilen
    @ScaledMetric(relativeTo: .body) private var thumbSide: CGFloat = 36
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
            if let primary { filled(report, next: primary.area) } else { empty(report) }
            marked(report)
        }
        .refreshable { await store.scan() }
        .saldoDialog($showsInfo, title: T("start.info"), message: explanation(report))
    }

    /// Der Knopf sagt, was er bringt: „Serien durchsehen 1,05 GB“, derselbe Betrag wie in der Zeile. Bei Bedienhilfen-Schrift ohne Betrag,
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

    /// Große Zahl = Summe der gezählten Bereiche, ohne Videos. Gibt es nur große Videos, steht deren Summe da und heißt auch so.
    @ViewBuilder private func filled(_ report: LibraryReport, next: AreaKind) -> some View {
        let onlyVideos = report.proposed.bytes == 0 && report.count(.videos) > 0
        let main = onlyVideos ? report.sum(.videos) : report.proposed
        // Hat der nächste Schritt noch keinen Betrag („8 zum Prüfen“), zeigt die Bildfläche die Videos.
        let shown: AreaKind? = report.bytes(next) > 0 ? next : (onlyVideos ? .videos : nil)
        let parts = Self.bandParts(report)
        let photos: Int = parts.reduce(0) { $0 + $1.count }
        BigNumber(bytes: main.bytes, isEstimate: main.isEstimate)
            .padding(.top, 6)
            .accessibilityLabel(T("start.saldo.a11y", Fmt.size(main)))
        infoButton(onlyVideos ? T("start.onlyVideos") : TCount("start.canGo", photos))
        if !parts.isEmpty {
            CountBar(parts: Self.bar(parts))
                .padding(.top, typeSize.isAccessibilitySize ? 12 : 0)
                .padding(.bottom, 12)
        }
        if let shown {
            Button { open(shown) } label: {
                VStack(spacing: 0) {
                    NextPicture(parts: NextPicture.parts(shown, report), height: typeSize.isAccessibilitySize ? 150 : LStyle.fitted(148, least: 108))
                    row(shown, report, parts, isNext: true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(AreaText.detail(shown, report))
            .accessibilityIdentifier("start.area.\(shown.rawValue)")
            // Ohne Strichleiste (nur Videos) braucht das Bild eigene Luft.
            .padding(.top, parts.isEmpty ? 18 : 0)
        }
        ForEach(Self.others(report, next: shown), id: \.self) { area in
            ThinRule()
            Button { open(area) } label: { row(area, report, parts) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityHint(AreaText.detail(area, report))
                .accessibilityIdentifier("start.area.\(area.rawValue)")
        }
        ForEach(Self.rows(report).filter { report.bytes($0) == 0 }, id: \.self) {
            ThinRule()
            unread($0, report)
        }
        if shown != .videos, report.bytes(.videos) > 0 { videoBlock(report) }
    }

    /// Eigener Block für das, was nicht in der großen Zahl steckt.
    private func videoBlock(_ report: LibraryReport) -> some View {
        Button { open(.videos) } label: {
            row(.videos, report, [])
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: LStyle.fieldRadius, style: .continuous).fill(LStyle.card))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(AreaText.detail(.videos, report))
        .accessibilityIdentifier("start.area.videos")
        .padding(.top, 8)
    }

    /// Die gezählten Bereiche außer dem nächsten Schritt, der größte zuerst.
    static func others(_ report: LibraryReport, next: AreaKind?) -> [AreaKind] {
        rows(report).filter { $0 != next && report.bytes($0) > 0 }
    }

    /// Vorschaubild, Name mit Anzahl, Betrag. Der nächste Schritt hat sein großes Bild schon darüber.
    private func row(_ area: AreaKind, _ report: LibraryReport, _ parts: [Part], isNext: Bool = false) -> some View {
        let large = typeSize.isAccessibilitySize
        let sum = Text(size(area, report)).lFont(.body).foregroundStyle(LStyle.mute)
        return HStack(spacing: 12) {
            if !isNext, let picture = FieldArea.pictures(area, report).first { thumb(picture) }
            VStack(alignment: .leading, spacing: large ? 2 : 0) {
                Text(area.title).lFont(isNext ? .strong : .body).foregroundStyle(LStyle.fg)
                if area == .videos {
                    videoNote
                } else if let rank = parts.firstIndex(where: { $0.area == area }) {
                    countLine(parts[rank].count, rank: rank)
                }
                if large { sum }
            }
            .lineLimit(large ? nil : 1)
            .minimumScaleFactor(large ? 1 : 0.7)
            .multilineTextAlignment(.leading)
            Spacer(minLength: large ? 0 : 8)
            if !large { sum.lineLimit(1).fixedSize() }
            Chevron()
        }
        .padding(.vertical, large ? 10 : 0)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    /// Immer quadratisch, auch bei größter Schrift.
    private func thumb(_ item: LibItem) -> some View {
        let side = min(max(thumbSide, 36), 64)
        return Tile(item: item, radius: 8)
            .frame(width: side, height: side)
            .overlay { if item.isVideo { PlayMark(size: 13) } }
            .accessibilityHidden(true)
    }

    /// Ein Strich im Ton der Strichleiste, dahinter die Anzahl.
    private func countLine(_ count: Int, rank: Int) -> some View {
        HStack(spacing: 6) {
            StrokeKey(rank: rank)
            Text(TCount("series.count", count)).lFont(.small).foregroundStyle(LStyle.mute)
        }
    }

    private var videoNote: some View { Text(T("videos.pick")).lFont(.small).foregroundStyle(LStyle.mute) }

    /// Ein Bereich der Strichleiste.
    struct Part: Equatable {
        let area: AreaKind
        let count: Int
        let bytes: Int64
    }

    /// Alle Bereiche mit Betrag, der größte zuerst.
    static func bandParts(_ report: LibraryReport) -> [Part] {
        rows(report).compactMap { area in
            let photos = report.photos(area)
            let bytes = ByteSum(photos).bytes
            return bytes > 0 ? Part(area: area, count: photos.count, bytes: bytes) : nil
        }
    }

    /// Dieselben Bereiche als Striche.
    static func bar(_ parts: [Part]) -> [CountBar.Part] {
        parts.enumerated().map { CountBar.Part(count: $0.element.count, lit: $0.element.count, tone: LStyle.shareTone($0.offset)) }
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

    /// Name und Betrag je Fläche; „Gelöscht“ zeigt damit, was noch weg kann.
    static func captions(_ report: LibraryReport) -> [String: FieldCaption] {
        var result: [String: FieldCaption] = [:]
        for (area, sum) in amounts(report) {
            result[area.rawValue] = FieldCaption(title: area.title, value: Fmt.size(sum))
        }
        return result
    }

    /// Ein Bereich ohne Betrag: Dann steht da, was zu tun ist, und nicht „0 MB“.
    private func unread(_ area: AreaKind, _ report: LibraryReport) -> some View {
        Button { open(area) } label: {
            LineRow(title: area.title, value: area == .expired ? T("expired.unsure", report.expired.count) : T("old.badge"), opens: true, minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityHint(AreaText.detail(area, report))
        .accessibilityIdentifier("start.area.\(area.rawValue)")
    }

    /// Nichts gefunden: Zu sehen sind die eigenen Bilder, die bleiben, und das ist ein gutes Ergebnis.
    private func empty(_ report: LibraryReport) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            BigNumber(bytes: 0).padding(.top, 6)
            Text(T("start.empty.title")).lFont(.section).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            Text(T("start.empty.body")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 4)
            keptGrid(Self.newest(report, without: store.choices.trashIDs)).padding(.bottom, 16)
            if let first = store.ledger.firstMonth.flatMap({ Ledger.date(ofMonth: $0) }) {
                LineRow(title: T("start.since", Fmt.month(first)),
                        value: Fmt.size(ByteSum(bytes: store.ledger.totalFreed, isEstimate: store.ledger.totalIsEstimate)), mutedTitle: true, minHeight: 36)
            }
            LineRow(title: T("start.seen"), value: TCount("balance.deleted", report.scannedCount), mutedTitle: true, minHeight: 36)
            infoButton(T("start.info"))
        }
    }

    /// Die neuesten Fotos, ohne Vorgemerktes. Volle Reihen zu vier, höchstens drei; bei weniger als vier Fotos eine kurze Reihe.
    static func newest(_ report: LibraryReport, without away: Set<String>) -> [LibItem] {
        let photos = report.items.filter { !$0.isVideo && !away.contains($0.id) }.prefix(12)
        let whole = photos.count < 4 ? photos.count : photos.count / 4 * 4
        return Array(photos.prefix(whole))
    }

    @ViewBuilder private func keptGrid(_ photos: [LibItem]) -> some View {
        if !photos.isEmpty {
            let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 4)
            VStack(alignment: .leading, spacing: 8) {
                Text(T("start.empty.kept")).lFont(.strong).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                LazyVGrid(columns: columns, spacing: 4) {
                    ForEach(photos) { Tile(item: $0).frame(maxWidth: .infinity).frame(height: LStyle.fitted(70, least: 54)).verdict(.stays, size: 20) }
                }
                .accessibilityHidden(true)
            }
            .padding(.top, 24)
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
