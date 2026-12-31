import ImageIO
import SwiftData
import SwiftUI
import UIKit
import PhotoCore

/// Das Fangbuch in der neuen Gestaltung (`LookVariant.bold`): die eigenen Fotos groß, breit und paarweise im Wechsel, darunter Art, Länge,
/// Zeit und Gewässer. Ohne Foto liegt die Zeichnung der Art auf hellem Grund. Oben der Monat mit der Zahl der Fänge und die Arten als Menü,
/// die Suche öffnet sich über die Lupe. Langer Druck löscht einen Fang, einige Sekunden lang mit „Rückgängig“ (`CatchUndo`).
/// Mit nur einem Fang füllt sein Foto die Breite, darunter die beiden Wege zum nächsten.
struct BoldLog: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    let catches: [Catch]
    /// Eigener Reiter statt Unterseite: ohne „Zurück“, dafür mit dem Weg zur Kamera.
    let isTab: Bool
    let onScan: () -> Void
    let onManual: () -> Void
    let onOpen: (Catch) -> Void
    let onBackup: () -> Void
    @State private var speciesFilter: String?
    @State private var search = ""
    @State private var searches = false
    @State private var deleteFailed = false

    private var large: Bool { typeSize.isAccessibilitySize }
    /// Ein einziger Fang: nichts zu suchen und nichts zu ordnen.
    private var isSingle: Bool { catches.count == 1 }

    private var filtered: [Catch] {
        let bySpecies = speciesFilter.map { key in catches.filter { CatchInsights.groupKey($0) == key } } ?? catches
        return CatchInsights.search(bySpecies, for: searches ? search : "")
    }

    var body: some View {
        framed
            .alert(T("delete.failed.title"), isPresented: $deleteFailed) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("delete.failed.body"))
            }
            // Ist der letzte Fang der gewählten Art gelöscht, stehen wieder alle da.
            .onChange(of: catches.count) { _, _ in
                if let key = speciesFilter, !catches.contains(where: { CatchInsights.groupKey($0) == key }) { speciesFilter = nil }
            }
    }

    @ViewBuilder private var framed: some View {
        if isTab {
            content
                .safeAreaInset(edge: .top, spacing: 0) {
                    HStack(spacing: 10) {
                        FangTabTitle(text: T("tab.log"), onScan: onScan)
                        searchButton
                    }
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.vertical, 4)
                    .background(FangStyle.paper.ignoresSafeArea(edges: .top))
                }
                .navigationTitle(T("tab.log"))
                .toolbar(.hidden, for: .navigationBar)
        } else {
            content.fangSubpage(T("tab.log"), size: 30, ruled: false) { searchButton }
        }
    }

    @ViewBuilder private var searchButton: some View {
        if catches.count > 1 {
            FangCircleButton(symbol: searches ? "xmark" : "magnifyingglass", label: searches ? T("common.close") : T("log.search")) {
                withAnimation(FangMotion.quick) { searches.toggle() }
                search = ""
            }
        }
    }

    @ViewBuilder private var content: some View {
        if catches.isEmpty {
            empty
        } else if isSingle, let only = catches.first {
            single(only)
        } else {
            list
        }
    }

    // MARK: Leer

    private var empty: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                EmptyTape(title: T("log.empty.title"), message: T("log.empty.body"), actionTitle: T("scan.button"), action: onScan)
                FangLink(title: T("manual.button"), action: onManual).padding(.horizontal, FangStyle.gutter)
            }
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .fangBackground()
    }

    // MARK: Ein Fang

    private func single(_ item: Catch) -> some View {
        let width = FangScreen.bounds.width
        return FangActionPage(holds: true) {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("records.bait.count", 1))
                    .font(FangStyle.font(17))
                    .foregroundStyle(FangStyle.sub)
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, 4)
                    .padding(.bottom, 14)
                tile(item, size: CGSize(width: width, height: (width * 2 / 3).rounded()), isWide: true, isFull: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } actions: {
            Button {
                Haptics.tap()
                onScan()
            } label: {
                HStack(spacing: 10) {
                    if !large { Image(systemName: "camera").font(.system(size: 18, weight: .semibold)).accessibilityHidden(true) }
                    Text(large ? T("scan.short") : T("scan.button"))
                }
            }
            .buttonStyle(FangPrimaryButtonStyle())
            .accessibilityLabel(T("scan.button"))
            Button(T("manual.button"), action: onManual).buttonStyle(FangTextButtonStyle())
        } more: {
            EmptyView()
        }
    }

    // MARK: Liste

    private var list: some View {
        let shown = filtered
        let rows = BoldLogMath.rows(LogPage.days(shown), isSingleColumn: large)
        return ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    if rows.isEmpty {
                        head(nil, count: 0, of: 0, hasFilter: true)
                        Text(T("log.none"))
                            .font(FangStyle.font(17))
                            .foregroundStyle(FangStyle.sub)
                            .padding(.vertical, 16)
                    }
                    ForEach(rows) { row in
                        rowView(row, total: shown.count, isFirst: row.id == rows.first?.id)
                    }
                    ways.id("logEnd")
                }
                .padding(.horizontal, FangStyle.gutter)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.immediately)
            .onAppear {
                if ScreenshotSupport.shotFocus == "logEnd" { proxy.scrollTo("logEnd", anchor: .bottom) }
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            if searches {
                FangSearchField(text: $search, prompt: T("log.search"), focusesOnAppear: true)
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.vertical, 6)
                    .background(FangStyle.paper)
            }
        }
        .fangBackground()
    }

    @ViewBuilder private func rowView(_ row: BoldLogMath.Row, total: Int, isFirst: Bool) -> some View {
        let full: CGFloat = FangScreen.bounds.width - 2 * FangStyle.gutter
        switch row.kind {
        case .month(let start, let count):
            head(start, count: count, of: total, hasFilter: isFirst)
        case .wide(let item):
            tile(item, size: CGSize(width: full, height: BoldLogMath.wideHeight(full)), isWide: true)
        case .pair(let left, let right):
            let half: CGFloat = ((full - BoldLogMath.gap) / 2).rounded(.down)
            let size = CGSize(width: half, height: (half * 2 / 3).rounded())
            HStack(alignment: .top, spacing: BoldLogMath.gap) {
                tile(left, size: size, isWide: false)
                tile(right, size: size, isWide: false)
            }
        }
    }

    /// „Juni, 4 von 12 Fängen“, beim obersten Monat rechts die Arten.
    private func head(_ start: Date?, count: Int, of total: Int, hasFilter: Bool) -> some View {
        FangStack(alignment: .firstTextBaseline, spacing: large ? 0 : 10) {
            if let start {
                Text(monthText(start))
                    .font(FangStyle.font(20, .semibold))
                    .foregroundStyle(FangStyle.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                Text(count == total ? T("records.bait.count", total) : T("log.month.of", count, total))
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .lineLimit(large ? nil : 1)
                    .minimumScaleFactor(0.7)
            }
            if !large { Spacer(minLength: 0) }
            if hasFilter { filterMenu.layoutPriority(1) }
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .padding(.top, hasFilter ? 0 : 6)
        .padding(.bottom, 6)
    }

    private func monthText(_ date: Date) -> String {
        let sameYear = WaterTime.calendar.isDate(date, equalTo: FangClock.now, toGranularity: .year)
        let style = sameYear ? Date.FormatStyle.dateTime.month(.wide) : Date.FormatStyle.dateTime.month(.wide).year()
        return date.formatted(style.locale(FangLanguage.locale).local(WaterTime.calendar))
    }

    /// Dieselben Gruppen und Zahlen wie bisher die Textreiter.
    private var filterMenu: some View {
        let records = CatchInsights.records(catches)
        let name: String = records.first { $0.key == speciesFilter }?.name ?? T("log.filter.all")
        return Menu {
            Picker(T("log.filter.all"), selection: $speciesFilter) {
                Text(T("log.chip.all") + " \(catches.count)").tag(String?.none)
                ForEach(records) { record in
                    Text("\(record.name) \(record.count)").tag(Optional(record.key))
                }
            }
        } label: {
            HStack(spacing: 5) {
                Text(name)
                    .font(FangStyle.font(16, .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Image(systemName: "chevron.down").font(.system(size: 12, weight: .semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(FangStyle.chartreuse)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
    }

    private func tile(_ item: Catch, size: CGSize, isWide: Bool, isFull: Bool = false) -> some View {
        Button { onOpen(item) } label: {
            BoldLogTile(item: item, size: size, isWide: isWide, isFull: isFull)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) { delete(item) } label: { Label(T("detail.delete"), systemImage: "trash") }
        }
    }

    private func delete(_ item: Catch) {
        do {
            try withAnimation(FangMotion.quick) { try CatchUndo.shared.delete(item, from: context) }
        } catch {
            deleteFailed = true
        }
    }

    /// Unter den Fängen: Eintrag ohne Foto, Teilen und Sichern samt Hinweis.
    private var ways: some View {
        VStack(alignment: .leading, spacing: 0) {
            FangLink(title: T("manual.button"), action: onManual)
            FangLink(title: T("backup.title"), action: onBackup)
            Text(T("log.export.hint"))
                .font(FangStyle.text(.footnote))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
        .padding(.top, 8)
    }
}

/// Ein Fang: Bild, darunter Art und Länge, dann Zeit und auf der breiten Kachel das Gewässer. Schonzeit, Untermaß und unbestätigte Art
/// stehen in Rot darunter, wie in jeder Liste.
private struct BoldLogTile: View {
    let item: Catch
    let size: CGSize
    let isWide: Bool
    /// Bis an die Ränder des Bildschirms, ohne Rundung.
    let isFull: Bool

    var body: some View {
        // Beim Ausblenden nach dem Löschen darf der Fang nicht mehr gelesen werden.
        if item.isDeleted || item.modelContext == nil {
            Color.clear.frame(width: size.width, height: size.height)
        } else {
            VStack(alignment: .leading, spacing: 6) {
                BoldLogPhoto(item: item, size: size)
                    .clipShape(RoundedRectangle(cornerRadius: isFull ? 0 : FangStyle.corner, style: .continuous))
                caption.padding(.horizontal, isFull ? FangStyle.gutter : 0)
            }
            .frame(width: size.width, alignment: .leading)
            .padding(.bottom, 20)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
    }

    private var caption: some View {
        let label = item.lengthLabel
        return VStack(alignment: .leading, spacing: 0) {
            FangStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(item.displaySpecies)
                    .font(FangStyle.font(17, .semibold))
                    .foregroundStyle(FangStyle.ink)
                    .wholeWords(item.displaySpecies, lines: 3)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if label.origin == .none {
                    Text(label.text).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub).lineLimit(1).fixedSize()
                } else {
                    BigNumber(number: label.number, unit: T("table.cm"), size: 26).layoutPriority(1)
                }
            }
            Text(BoldLogMath.detail(item, isWide: isWide))
                .font(FangStyle.font(15))
                .foregroundStyle(FangStyle.sub)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            if let note = CatchTable.note(item.verdict, released: item.released) {
                Text(note)
                    .font(FangStyle.font(15, .semibold))
                    .foregroundStyle(FangStyle.bad)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Das eigene Foto in der Größe der Kachel, der Fisch in der Mitte. Ohne lesbares Foto die Zeichnung der Art auf heller Fläche.
private struct BoldLogPhoto: View {
    let item: Catch
    let size: CGSize
    @State private var loaded: UIImage?
    @State private var failed = false

    var body: some View {
        let data: Data? = item.photo.flatMap { $0.isEmpty ? nil : $0 }
        let key = data.map { BoldLogImages.key($0, size: size) }
        let image = key.flatMap { BoldLogImages.cached($0) } ?? loaded
        ZStack {
            FangStyle.shade
            if let image {
                let frame = PhotoFrame.rect(image: image.size, box: size, ends: item.analysis?.ends)
                Image(uiImage: image)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: frame.width, height: frame.height)
                    .position(x: frame.midX, y: frame.midY)
            } else if data == nil || failed {
                let picture = FishPicture.of(item)
                FishView(picture: picture, width: min(size.width * 0.8, size.height * 0.74 / max(picture.ratio, 0.01)))
            }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
        .accessibilityHidden(true)
        .task(id: key) {
            loaded = nil
            failed = false
            guard let data, let key else { return }
            let image = await BoldLogImages.load(data, key: key, size: size)
            guard !Task.isCancelled else { return }
            loaded = image
            failed = image == nil
        }
    }
}

/// Verkleinerte Fotos der großen Kacheln. Gelesen wird abseits der Oberfläche, damit das Rollen bei vielen Fängen glatt bleibt.
@MainActor
enum BoldLogImages {
    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.totalCostLimit = 120_000_000
        return cache
    }()

    static func key(_ data: Data, size: CGSize) -> String { "\(data.count)-\(data.hashValue)-\(Int(size.width))x\(Int(size.height))" }

    static func cached(_ key: String) -> UIImage? { cache.object(forKey: key as NSString) }

    static func load(_ data: Data, key: String, size: CGSize) async -> UIImage? {
        if let hit = cached(key) { return hit }
        let pixels = BoldLogMath.pixels(size)
        let image = await Task.detached(priority: .userInitiated) { shrink(data, pixels: pixels) }.value
        guard let image else { return nil }
        let cost = Int(image.size.width * image.scale * image.size.height * image.scale) * 4
        cache.setObject(image, forKey: key as NSString, cost: cost)
        return image
    }

    /// Richtig gedreht und höchstens `pixels` lang.
    nonisolated static func shrink(_ data: Data, pixels: Int) -> UIImage? {
        let source = CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache: false] as CFDictionary)
        guard let source else { return nil }
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: pixels
        ] as CFDictionary
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options).map { UIImage(cgImage: $0) }
    }
}

/// Aufteilung und Maße des Fangbuchs (reine Logik, getestet).
enum BoldLogMath {
    /// Abstand zwischen zwei Kacheln.
    static let gap: CGFloat = 16

    struct Row: Identifiable {
        enum Kind {
            /// Erster Tag des Monats in der Liste und Zahl der Fänge darin.
            case month(Date, Int)
            case wide(Catch)
            case pair(Catch, Catch)
        }

        let id: AnyHashable
        let kind: Kind
    }

    /// Kacheln je Reihe für `count` Fänge: breit, zwei, breit, zwei … Am Ende eines Monats bleibt nie eine Lücke.
    static func shape(_ count: Int) -> [Int] {
        var rest = count
        var result: [Int] = []
        while rest > 0 {
            let afterPair = result.last == 2
            let isPair = !result.isEmpty && rest >= 2 && (!afterPair || rest == 2)
            result.append(isPair ? 2 : 1)
            rest -= isPair ? 2 : 1
        }
        return result
    }

    /// Reihen der Seite. `isSingleColumn`: Bei großer Schrift steht jeder Fang für sich.
    static func rows(_ days: [LogPage.Day], isSingleColumn: Bool = false) -> [Row] {
        var months: [(start: Date, items: [Catch])] = []
        for day in days {
            if day.startsMonth || months.isEmpty { months.append((start: day.id, items: [])) }
            months[months.count - 1].items += day.items
        }
        var rows: [Row] = []
        for month in months {
            rows.append(Row(id: AnyHashable(month.start), kind: .month(month.start, month.items.count)))
            let parts = isSingleColumn ? Array(repeating: 1, count: month.items.count) : shape(month.items.count)
            var next = 0
            for part in parts {
                let first = month.items[next]
                let id = AnyHashable(first.persistentModelID)
                if part == 2 {
                    rows.append(Row(id: id, kind: .pair(first, month.items[next + 1])))
                } else {
                    rows.append(Row(id: id, kind: .wide(first)))
                }
                next += part
            }
        }
        return rows
    }

    /// Höhe der breiten Kachel: 170 auf dem großen iPhone, 158 auf dem kleinsten.
    static func wideHeight(_ width: CGFloat) -> CGFloat {
        (158 + (width - 335) * 12 / 45).rounded()
    }

    /// Längste Kante des verkleinerten Fotos: Auch ein hochkant aufgenommenes füllt die Breite noch scharf.
    static func pixels(_ size: CGSize) -> Int { Int(max(size.width, size.height * 1.5) * 4) }

    /// „Heute, 09:12, Bergfluss“, in der schmalen Kachel ohne Gewässer (es steht in der Einzelansicht). Geschätztes sagt das dazu.
    static func detail(_ item: Catch, now: Date = FangClock.now, isWide: Bool) -> String {
        let clock = item.clock
        let time = CatchTable.timeText(item.date, calendar: clock)
        let isToday = clock.isDate(item.date, inSameDayAs: now)
        // Das Jahr steht schon beim Monat.
        let day = isToday ? T("calendar.today", time).glued : CatchTable.list(CatchTable.dayText(item.date, calendar: clock), time)
        let guessed = item.lengthLabel.origin == .estimated ? T("length.estimated.word") : ""
        return CatchTable.list(day, guessed, isWide ? item.water : "")
    }
}

/// „Hecht gelöscht“ und der Weg zurück, über der Menüleiste und auf allen Seiten: Wer in der Einzelansicht löscht, ist danach wieder in der
/// Liste. In der bisherigen Gestaltung gibt es nie etwas zu zeigen.
struct CatchUndoBar: View {
    @Environment(\.modelContext) private var context
    @State private var failed = false
    private var undo: CatchUndo { .shared }

    var body: some View {
        ZStack {
            if let step = undo.step { bar(step).transition(.opacity) }
        }
        .animation(FangMotion.quick, value: undo.step?.id)
        .alert(T("save.failed.title"), isPresented: $failed) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("save.failed.body"))
        }
    }

    private func bar(_ step: CatchUndo.Step) -> some View {
        FangStack(spacing: 12) {
            Text(T("log.deleted", step.name))
                .font(FangStyle.font(15))
                .foregroundStyle(FangStyle.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                Haptics.tap()
                do { try withAnimation(FangMotion.quick) { try undo.restore(into: context) } } catch { failed = true }
            } label: {
                Text(T("common.undo"))
                    .font(FangStyle.font(15, .semibold))
                    .foregroundStyle(FangStyle.chartreuse)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(minHeight: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .layoutPriority(1)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 3)
        .background {
            RoundedRectangle(cornerRadius: FangStyle.corner, style: .continuous)
                .fill(FangStyle.paper)
                .shadow(color: .black.opacity(0.12), radius: 12, y: 3)
        }
        .overlay { RoundedRectangle(cornerRadius: FangStyle.corner, style: .continuous).strokeBorder(FangStyle.hairline, lineWidth: 1) }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.bottom, 12)
        .task(id: step.id) {
            UIAccessibility.post(notification: .announcement, argument: T("log.deleted", step.name))
            guard !ScreenshotSupport.isRunning else { return }
            // Mit VoiceOver braucht der Weg zum Knopf länger.
            try? await Task.sleep(for: .seconds(UIAccessibility.isVoiceOverRunning ? 30 : 6))
            guard !Task.isCancelled else { return }
            // Solange „Nicht gespeichert“ offen ist, bleibt der Weg zurück stehen.
            if !failed { undo.forget(step.id) }
        }
    }
}
