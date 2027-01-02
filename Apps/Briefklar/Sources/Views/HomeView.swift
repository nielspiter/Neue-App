import SwiftUI
import SwiftData
import PhotoCore

/// Start: Der nächste Brief ist die Überschrift, die anderen folgen nach Frist.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Query(sort: \LetterCase.createdAt, order: .reverse) private var cases: [LetterCase]
    @State private var path: [Stop] = []
    /// Der sichtbare Teil der Seite über der Fußzeile, in Bildschirmkoordinaten (nur neue Gestaltung).
    @State private var window: CGRect = .zero
    @State private var hasMoreBelow = false
    let onScan: () -> Void
    let onImport: () -> Void
    let onShowAll: () -> Void

    /// So viele weitere Briefe stehen auf dem Start, der Rest in der Liste.
    private static let limit = 5

    /// Neue Gestaltung mit Streifen; bei sehr großer Schrift bleibt der bisherige Aufbau.
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold && !typeSize.isAccessibilitySize }
    /// Neue Gestaltung vor dem ersten Brief; sie gilt in jeder Schriftgröße.
    private var showsFirstSheet: Bool { LookVariant.shown(lookRaw) == .bold && cases.isEmpty }

    private var showsHead: Bool { isBold && !cases.isEmpty }

    var body: some View {
        let open: [LetterCase] = isBold ? Dringlichkeit.sorted(cases, now: today) : Letters.sortedOpen(cases, now: today)
        // Ohne einen einzigen Brief mit Tag gibt es keinen Streifen, dann steht hier die bisherige Seite.
        let board: FristKalender? = isBold ? FristKalender.board(open, now: today) : nil
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if !showsHead {
                        Text(T("home.title")).font(.post(.title3, strong: true)).foregroundStyle(Palette.ink)
                            .accessibilityAddTraits(.isHeader)
                    }
                    if showsFirstSheet {
                        ErsterBriefStart(freeText: freeText, onScan: onScan, onImport: onImport)
                    } else if cases.isEmpty {
                        firstLetter
                    } else if let board {
                        KalenderStart(items: open, board: board, onOpen: { path = $0 }, onShowAll: onShowAll)
                            .padding(.top, 10)
                    } else if let next = open.first {
                        NextLetter(item: next) { path = [.letter(next)] }.padding(.top, 14)
                        others(Array(open.dropFirst()))
                    } else {
                        allDone
                    }
                    if !showsHead, !showsFirstSheet, let freeText {
                        Text(freeText).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 32)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Post.margin)
                .padding(.top, showsHead ? 0 : 12)
                .padding(.bottom, Self.bottomPadding)
                .coordinateSpace(name: KalenderStart.contentSpace)
                .environment(\.postFold, firstScreen)
                .background { if showsHead { endReader } }
            }
            .overlay { if showsHead { windowReader } }
            .overlay(alignment: .bottom) { if showsHead, board != nil, hasMoreBelow { MoreLettersCue() } }
            .safeAreaInset(edge: .top, spacing: 0) {
                // Neue Gestaltung: „Keine Rechtsberatung“ bleibt beim Rollen stehen, auch ohne Streifen und auf dem iPhone SE.
                if showsHead {
                    KalenderKopf(freeText: freeText)
                        .padding(.horizontal, Post.margin)
                        .padding(.top, 12)
                        .padding(.bottom, KalenderStart.isTight ? 2 : 6)
                        .background(Palette.surface)
                }
            }
            .coversStatusBar()
            .background(Palette.surface)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Stop.self) { StopView(stop: $0, path: $path) }
            .task(id: open.map(\.id)) {
                // Erst wenn die Beispielbriefe neu angelegt sind: Der vorherige Satz wird dabei gelöscht, die Seite bliebe leer.
                guard ScreenshotSupport.opensLetter, (try? await Task.sleep(for: .milliseconds(800))) != nil else { return }
                if path.isEmpty, let tax = open.first(where: { ScreenshotSupport.isOpened($0) }) {
                    path = [.letter(tax)] + ScreenshotSupport.firstStops
                }
            }
        }
    }

    private static let bottomPadding: CGFloat = 24

    private var firstScreen: PostFold? {
        guard showsHead, window.height > 0 else { return nil }
        return PostFold(limit: window.height, next: window.height)
    }

    private var windowReader: some View {
        GeometryReader { geo in
            let frame: CGRect = geo.frame(in: .global)
            Color.clear
                .onAppear { window = frame }
                .onChange(of: frame) { _, new in window = new }
        }
        .allowsHitTesting(false)
    }

    /// Kommen unter dem sichtbaren Teil noch Briefe? Der leere Rand am Ende zählt nicht.
    private var endReader: some View {
        GeometryReader { geo in
            let end: CGFloat = geo.frame(in: .global).maxY - Self.bottomPadding
            let isMore: Bool = window.height > 0 && end > window.maxY + 8
            Color.clear
                .onAppear { hasMoreBelow = isMore }
                .onChange(of: isMore) { _, new in hasMoreBelow = new }
        }
    }

    private var freeText: String? { core.purchases.hasAccess ? nil : T("home.free", core.gate.freeScansLeft) }

    @ViewBuilder
    private func others(_ items: [LetterCase]) -> some View {
        VStack(alignment: .leading, spacing: 24) {
            ForEach(items.prefix(Self.limit)) { item in
                LaterLetter(item: item) { path = [.letter(item)] }
            }
            if items.count > Self.limit {
                Button(T("home.all"), action: onShowAll).buttonStyle(.textLink)
            }
        }
        .padding(.top, items.isEmpty ? 0 : 44)
    }

    private var firstLetter: some View {
        VStack(alignment: .leading, spacing: 0) {
            BigText(T("home.empty.title"))
            Text(T("home.empty.body")).font(.post(size: 18)).foregroundStyle(Palette.ink).lineSpacing(4).padding(.top, 16)
            Button(T("scan.button"), action: onScan).buttonStyle(.ink).padding(.top, 28)
            Button(T("pdf.open"), action: onImport).buttonStyle(.textLink).frame(maxWidth: .infinity).padding(.top, 8)
            Text(T("home.privacy")).font(.post(.subheadline)).foregroundStyle(Palette.soft).lineSpacing(3).padding(.top, 24)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 14)
    }

    private var allDone: some View {
        VStack(alignment: .leading, spacing: 0) {
            BigText(T("home.done.title"))
            Text(T("home.done.body")).font(.post(size: 18)).foregroundStyle(Palette.ink).lineSpacing(4).padding(.top, 14)
            Button(T("home.all.done"), action: onShowAll).buttonStyle(.textLink).padding(.top, 14)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 14)
    }
}

/// Große Überschrift einer Seite ohne Frist.
struct BigText: View {
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 40
    let text: String
    let color: Color

    init(_ text: String, color: Color = Palette.ink) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text).font(.post(fixed: min(size, 50))).foregroundStyle(color).lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Der nächste Brief als Satz über die ganze Breite: „Am Freitag um 10:30 Uhr zum Termin gehen.“
struct NextLetter: View {
    @Environment(\.today) private var today
    @ScaledMetric(relativeTo: .largeTitle) private var bigSize: CGFloat = 40
    @ScaledMetric(relativeTo: .body) private var noteSize: CGFloat = 17
    let item: LetterCase
    let onOpen: () -> Void

    var body: some View {
        let headline = Headline(item, now: today)
        let size: CGFloat = min(bigSize, 56)
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    if let when = headline.when {
                        Text(when).lineLimit(1).minimumScaleFactor(0.5).marked(tail: 26).padding(.bottom, 2)
                    }
                    if let time = headline.time { Text(time).foregroundStyle(Palette.ink) }
                    Text(headline.what).foregroundStyle(Palette.ink).lineLimit(4).minimumScaleFactor(0.7)
                }
                .font(.post(fixed: size))
                HStack(spacing: 10) {
                    Text(headline.note).font(.post(fixed: min(noteSize, 34), strong: false)).foregroundStyle(Palette.soft)
                    Spacer(minLength: 0)
                    Chevron()
                }
                .padding(.top, 8)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(item.title)
    }
}

/// Ein späterer Brief in zwei Zeilen: „Bis 24. Dez. 412 € zahlen.“, darunter Absender und Restzeit. Das Datum ist nur unterstrichen.
struct LaterLetter: View {
    /// Nur die neue Gestaltung weicht ab: auf schmalen iPhones knapper, auf großen größer.
    enum Size {
        case classic, standard, compact, roomy
        /// Unter „Heute klären“: So passt „um 10:30 Uhr zum Termin gehen.“ in eine Zeile.
        case calm, calmCompact

        var line: CGFloat {
            switch self {
            case .classic, .standard, .compact: return 24
            case .roomy: return 26
            case .calm: return 22
            case .calmCompact: return 20
            }
        }
        var note: CGFloat {
            switch self {
            case .classic, .standard: return 17
            case .compact, .calmCompact: return 15.5
            case .calm: return 16
            case .roomy: return 18
            }
        }
        /// Abstand zum Pfeil. Enger, damit „Krankenkasse Muster, keine Frist gefunden“ in eine Zeile passt.
        var chevronGap: CGFloat { self == .classic ? 10 : 5 }
    }

    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric private var lineSize: CGFloat
    @ScaledMetric private var noteSize: CGFloat
    let item: LetterCase
    private let chevronGap: CGFloat
    let onOpen: () -> Void

    init(item: LetterCase, size: Size = .classic, onOpen: @escaping () -> Void) {
        self.item = item
        self.onOpen = onOpen
        chevronGap = size.chevronGap
        _lineSize = ScaledMetric(wrappedValue: size.line, relativeTo: .title2)
        _noteSize = ScaledMetric(wrappedValue: size.note, relativeTo: .body)
    }

    var body: some View {
        let headline = Headline(item, now: today, short: true)
        Button(action: onOpen) {
            HStack(spacing: chevronGap) {
                VStack(alignment: .leading, spacing: 4) {
                    line(headline)
                    Text(headline.note).font(.post(fixed: min(noteSize, 34), strong: false)).foregroundStyle(Palette.soft)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Chevron()
            }
            .multilineTextAlignment(.leading)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(item.title)
    }

    @ViewBuilder
    private func line(_ headline: Headline) -> some View {
        if let when = headline.when {
            // Passt beides nicht nebeneinander, steht die Handlung darunter.
            ViewThatFits(in: .horizontal) {
                if !typeSize.isAccessibilitySize {
                    HStack(alignment: .firstTextBaseline, spacing: 14) {
                        date(when)
                        action(headline).lineLimit(1).fixedSize()
                    }
                }
                VStack(alignment: .leading, spacing: 7) {
                    date(when)
                    action(headline)
                }
            }
        } else {
            action(headline)
        }
    }

    private func date(_ text: String) -> some View {
        Text(text).font(.post(fixed: min(lineSize, 40), strong: false)).lineLimit(1).minimumScaleFactor(0.6).underMarked(seed: 5)
    }

    private func action(_ headline: Headline) -> some View {
        Text([headline.time, headline.what].compactMap { $0 }.joined(separator: " "))
            .font(.post(fixed: min(lineSize, 40), strong: false)).foregroundStyle(Palette.ink)
    }
}
