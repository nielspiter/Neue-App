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
    func startDestinations(_ path: Binding<[StartRoute]>) -> some View { modifier(StartDestinations(path: path)) }
}

private struct StartDestinations: ViewModifier {
    @Environment(LibraryStore.self) private var store
    @Binding var path: [StartRoute]

    func body(content: Content) -> some View {
        content.navigationDestination(for: StartRoute.self) { route in
            Group {
                switch route {
                case .area(let area): AreaScreen(area: area, open: { path.append($0) }, go: go)
                case .series(let id): SeriesDetailView(seriesID: id)
                case .marked: MarkedView()
                }
            }
            .shotReady(.page(ScreenshotSupport.startTab ?? ""))
        }
    }

    /// Von einem leeren Bereich weiter: Der nächste tritt an seine Stelle, „Zurück“ führt zum Start und nicht auf die leere Seite.
    private func go(_ area: AreaKind) {
        if area == .series {
            path = []
            store.tab = "series"
        } else {
            path = [.area(area)]
        }
    }
}

/// Start: die große Zahl, darunter der Balken, der sie nach Speicherplatz teilt. Antippen wählt einen Bereich: Höhe des Abschnitts, Bildfläche,
/// erste Zeile und Hauptknopf wechseln mit. Darunter je Bereich eine ruhige Zeile, der größte Posten oben. Große Videos und
/// unscharfe Fotos zählen nicht zur großen Zahl; das steht klein unter ihrem Namen.
struct StartView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var path: [StartRoute]
    @State private var showsInfo = false
    /// Im Band gewählter Bereich; ohne Wahl gilt der Vorschlag aus `primary`.
    @State private var picked: AreaKind?
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let onPass: () -> Void

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if !store.hasAccess {
                    AccessView()
                } else if let report = store.report {
                    page(report)
                } else {
                    LPage(title: "FotoSaldo", head: isBold ? .open : .main) { if isBold { BoldScanning() } else { ScanningBlock() } }
                }
            }
            .hiddenWithItsPage()
            .startDestinations($path)
        }
    }

    /// Neue Gestaltung: erste Durchsicht, klarere Töne, größere Bildfläche und was nicht mitzählt als eigener Block. Ohne Titel: Der Name
    /// steht schon in der Menüleiste.
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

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

    /// Beschriftung und Ziel des einen Hauptknopfs: was im Band gewählt ist, sonst was im Fragebogen gewählt wurde, sonst der größte Bereich.
    static func primary(_ report: LibraryReport, goal: String? = nil, picked: AreaKind? = nil) -> (title: String, area: AreaKind)? {
        // Ist der gewählte Bereich inzwischen leer, gilt wieder der Vorschlag.
        if let picked, report.bytes(picked) > 0 { return (T("start.review.\(picked.rawValue)"), picked) }
        let wanted: AreaKind? = {
            switch goal {
            case "screenshots": return report.bytes(.expired) > 0 ? .expired : .oldScreenshots
            case "series": return .series
            case "videos": return .videos
            default: return nil
            }
        }()
        if let wanted, report.bytes(wanted) > 0 { return (T("start.review.\(wanted.rawValue)"), wanted) }
        return steps(report).first.map { (T("start.review.\($0.rawValue)"), $0) }
    }

    /// Neue Gestaltung: Der Knopf nennt den Betrag eines Bereichs, die große Zahl alle. „Mit Serien beginnen“ sagt, dass danach noch etwas
    /// kommt; ist es der einzige Bereich, bleibt „Serien durchsehen“.
    static func beginTitle(_ area: AreaKind, _ report: LibraryReport) -> String {
        let isFirstOfMany: Bool = area != .blurry && steps(report).contains { $0 != area }
        return T((isFirstOfMany ? "start.begin." : "start.review.") + area.rawValue)
    }

    /// Bereiche, in denen es etwas zu tun gibt: zuerst nach Größe, dann was noch zu prüfen oder zu lesen ist, dann große Videos.
    static func steps(_ report: LibraryReport) -> [AreaKind] {
        let done = reviewed(report)
        return rows(report).filter { !done.contains($0) } + (report.count(.videos) > 0 ? [.videos] : [])
    }

    /// Bereiche, in denen alles Übrige bleiben soll (verschonte Kopien, abgewählte Tickets). Dort ist nichts mehr zu tun; erreichbar bleiben sie.
    static func reviewed(_ report: LibraryReport) -> [AreaKind] {
        rows(report).filter { area in
            guard report.bytes(area) == 0 else { return false }
            switch area {
            case .duplicates: return true
            case .expired: return report.expired.allSatisfy(\.isSure)
            default: return false
            }
        }
    }

    /// Wohin es von einem leeren Bereich aus weitergeht; nil = nirgends mehr etwas.
    static func next(_ report: LibraryReport, after area: AreaKind) -> (title: String, area: AreaKind)? {
        steps(report).first { $0 != area }.map { (T("start.review.\($0.rawValue)"), $0) }
    }

    /// Betrag, wie er in der Zeile steht; nil, wo es noch keinen gibt.
    static func size(_ area: AreaKind, _ report: LibraryReport) -> String? {
        report.bytes(area) > 0 ? Fmt.size(amounts(report)[area] ?? report.sum(area)) : nil
    }

    // MARK: Seite

    private func page(_ report: LibraryReport) -> some View {
        let primary = Self.primary(report, goal: OnboardingStore.load()["goal"], picked: picked)
        let passTitle: String = T("start.passRow", Fmt.month(report.passMonth))
        let areaTitle: String? = primary.map { isBold ? Self.beginTitle($0.area, report) : $0.title }
        let foot = Button {
            if let primary { open(primary.area) } else { onPass() }
        } label: {
            PrimaryLabel(title: areaTitle ?? passTitle, size: primary.flatMap { Self.size($0.area, report) })
        }
        .buttonStyle(LButtonStyle())
        .accessibilityIdentifier("start.primary")
        let isLimited: Bool = isBold && BoldAccess.seesTooLittle(store.access, report)
        let shownFoot: AnyView = isLimited ? AnyView(BoldLimitedFoot(passTitle: passTitle, onPass: onPass)) : AnyView(foot)

        return LPage(title: "FotoSaldo", head: isBold ? .open : .main, trailing: isLimited ? nil : AnyView(progress), foot: shownFoot,
                     footRolls: false, hasMenu: true) {
            if store.access == .limited && !isLimited { limitedHint.padding(.top, isBold ? 12 : 0) }
            if isLimited { limited(report, passTitle).padding(.top, 12) } else if let primary { filled(report, next: primary.area) } else { empty(report) }
            marked(report)
        }
        .refreshable { await store.scan() }
        .saldoDialog($showsInfo, title: T("start.info"), message: explanation(report))
        .onAppear { if ScreenshotSupport.opens("info") { showsInfo = true } }
    }

    /// Serien haben einen eigenen Menüpunkt; dort geht es auch vom Start aus weiter.
    private func open(_ area: AreaKind) {
        if area == .series { store.tab = "series" } else { path.append(.area(area)) }
    }

    /// Oben rechts steht nur etwas, wenn gerade gesucht wird. Der Stand der letzten Suche steht hinter dem „i“.
    @ViewBuilder private var progress: some View {
        if store.isScanning { ProgressView().controlSize(.small).accessibilityLabel(T("scan.running")) }
    }

    /// Große Zahl = Summe der Abschnitte im Band, ohne Videos. Gibt es nur große Videos, steht deren Summe da und heißt auch so.
    @ViewBuilder private func filled(_ report: LibraryReport, next: AreaKind) -> some View {
        let onlyVideos = report.proposed.bytes == 0 && report.count(.videos) > 0
        let main = onlyVideos ? report.sum(.videos) : report.proposed
        // Hat der nächste Schritt noch keinen Betrag („8 zum Prüfen“), zeigt die Bildfläche die Videos.
        let shown: AreaKind? = report.bytes(next) > 0 ? next : (onlyVideos ? .videos : nil)
        let parts = Self.bandParts(report)
        let photos: Int = parts.reduce(0) { $0 + $1.count }
        let canGo: String = isBold ? TCount("start.canGo.count", photos) : T("start.canGo") + ", " + count(photos)
        let selected: Int? = parts.firstIndex { $0.area == shown }
        // Neue Gestaltung auf kleinen iPhones enger, damit der Block darunter ganz über dem Knopf steht.
        let isTight: Bool = isBold && LStyle.isShortScreen && !typeSize.isAccessibilitySize
        let numberSize: CGFloat = isTight ? 54 : (LStyle.isShortScreen ? 64 : 76)
        BigNumber(bytes: main.bytes, isEstimate: main.isEstimate, size: numberSize)
            .padding(.top, isBold || LStyle.isShortScreen ? 0 : 6)
            .padding(.bottom, isTight ? -10 : (LStyle.isShortScreen ? -8 : 0))
            .accessibilityLabel(T("start.saldo.a11y", Fmt.size(main)))
            .accessibilityAddTraits(isBold ? .isHeader : [])
        let pictures: [NextPicture.Part] = shown.map { NextPicture.parts($0, report) } ?? []
        let tall: CGFloat = pictureHeight(report, onlyVideos: onlyVideos)
        infoButton(onlyVideos ? T("start.onlyVideos") : canGo, isStrong: isBold && (onlyVideos || photos > 0))
        if !parts.isEmpty {
            GroupBand(parts: parts, selected: selected, height: typeSize.isAccessibilitySize ? 34 : (isBold ? 22 : 26)) { picked = $0 }
                .padding(.top, typeSize.isAccessibilitySize ? 12 : 0)
                .padding(.bottom, isBold ? 0 : 12)
        }
        if let shown {
            Button { open(shown) } label: {
                VStack(spacing: 0) {
                    // Neue Gestaltung: Name und Betrag über dem Bild, damit klar ist, zu welchem Bereich es gehört.
                    if isBold { row(shown, report, isNext: true, hasNote: !onlyVideos) }
                    NextPicture(parts: pictures, height: tall, fillsFrame: isBold && shown == .oldScreenshots,
                                hasWords: isBold)
                        // Neuer Bereich, neue Bilder: nie kurz das alte Bild unter dem neuen Namen.
                        .id(shown)
                    // Steht die Summe der Videos als große Zahl da, sind sie mitgezählt.
                    if !isBold { row(shown, report, isNext: true).padding(.top, 16) }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(isBold && onlyVideos ? "" : AreaText.detail(shown, report))
            .accessibilityIdentifier("start.area.\(shown.rawValue)")
            // Ohne Band (nur Videos) braucht das Bild eigene Luft.
            .padding(.top, parts.isEmpty ? (isBold ? 6 : 18) : 0)
            .padding(.bottom, isBold ? (isTight ? 14 : 10) : 0)
        }
        ForEach(Self.others(report, next: shown), id: \.self) { area in
            ThinRule()
            Button { open(area) } label: { row(area, report) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityHint(AreaText.detail(area, report))
                .accessibilityIdentifier("start.area.\(area.rawValue)")
        }
        ForEach(Self.rows(report).filter { report.bytes($0) == 0 }, id: \.self) {
            ThinRule()
            unread($0, report)
        }
        if isBold {
            NotCounted(areas: NotCounted.areas(report, shown: shown), report: report, hasNote: !onlyVideos, isTight: isTight, open: open)
        } else {
            uncounted(report, shown: shown)
        }
    }

    /// Bisherige Gestaltung: Videos und Unscharfes als letzte Zeilen.
    @ViewBuilder private func uncounted(_ report: LibraryReport, shown: AreaKind?) -> some View {
        if shown != .videos, report.bytes(.videos) > 0 {
            ThinRule()
            Button { open(.videos) } label: { row(.videos, report) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityHint(AreaText.detail(.videos, report))
                .accessibilityIdentifier("start.area.videos")
        }
        blurry(report)
    }

    /// Verwackelte Einzelfotos zum Prüfen, immer zuletzt: Die App schlägt sie nicht zum Löschen vor.
    @ViewBuilder private func blurry(_ report: LibraryReport) -> some View {
        if report.count(.blurry) > 0 {
            ThinRule()
            Button { open(.blurry) } label: { row(.blurry, report) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityHint(AreaText.detail(.blurry, report))
                .accessibilityIdentifier("start.area.blurry")
        }
    }

    /// Höhe der Bildfläche. Auf kleinen iPhones 72, damit auch „Große Videos“ ohne Rollen zu sehen ist.
    static func pictureHeight(large: Bool, screen: CGFloat) -> CGFloat {
        if large { return 150 }
        return LStyle.isShort(screen) ? 72 : max(108, 132 + min(0, screen - 852))
    }

    private func pictureHeight(_ report: LibraryReport, onlyVideos: Bool) -> CGFloat {
        let large: Bool = typeSize.isAccessibilitySize
        let screen: CGFloat = UIScreen.main.bounds.height
        guard isBold else { return Self.pictureHeight(large: large, screen: screen) }
        // Vorgemerktes und der Hinweis zum Zugriff brauchen den freien Platz selbst.
        let hasRoom: Bool = store.choices.trash.isEmpty && store.access != .limited
        if onlyVideos && hasRoom {
            return BoldStart.videoHeight(large: large, screen: screen, rows: Self.rows(report).count, hasMore: report.count(.blurry) > 0)
        }
        return BoldStart.pictureHeight(large: large, screen: screen, rows: hasRoom ? Self.rows(report).count : 4)
    }

    /// Die gezählten Bereiche außer dem nächsten Schritt, der größte zuerst.
    static func others(_ report: LibraryReport, next: AreaKind?) -> [AreaKind] {
        rows(report).filter { $0 != next && report.bytes($0) > 0 }
    }

    /// Ton aus dem Balken, Name und Betrag. Videos und Unscharfes wählt man selbst, sie haben ein Zeichen statt des Tons.
    private func row(_ area: AreaKind, _ report: LibraryReport, isNext: Bool = false, hasNote: Bool = true) -> some View {
        let title = Text(area.name(isClear: isBold)).lFont(isNext ? .strong : .body).foregroundStyle(LStyle.fg)
        let sum = Text(Self.size(area, report) ?? "").lFont(.body).foregroundStyle(LStyle.mute)
        let isOwnChoice = !LibraryReport.counted.contains(area)
        let showsNote: Bool = isOwnChoice && hasNote
        return HStack(spacing: 10) {
            Group {
                if !isOwnChoice { SpaceKey(area: area) } else {
                    Image(systemName: area == .videos ? "play.fill" : "eye").font(.system(size: 11)).foregroundStyle(LStyle.ring).accessibilityHidden(true)
                }
            }
            .frame(width: 12)
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) {
                    title
                    sum
                    if showsNote { videoNote }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    title
                    if showsNote { videoNote }
                }
                .lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 8)
                sum.lineLimit(1).fixedSize()
            }
            Chevron()
        }
        .padding(.vertical, typeSize.isAccessibilitySize ? 10 : 0)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    private var videoNote: some View { Text(T("videos.pick")).lFont(.small).foregroundStyle(LStyle.mute) }

    /// „386 Bilder“; beginnt die Sprache mit dem Wort („zdjęcia: 386“), steht es mitten im Satz klein.
    private func count(_ photos: Int) -> String {
        let text = TCount("series.count", photos)
        return text.prefix(1).lowercased() + text.dropFirst()
    }

    /// Die Bereiche des Bands: alle mit Betrag, der größte zuerst.
    static func bandParts(_ report: LibraryReport) -> [GroupBand.Part] {
        let sums = amounts(report)
        return rows(report).compactMap { area in
            let photos = report.photos(area)
            let bytes = ByteSum(photos).bytes
            guard bytes > 0, let sum = sums[area] else { return nil }
            return GroupBand.Part(area: area, count: photos.count, bytes: bytes, sum: Fmt.size(sum))
        }
    }

    /// `isStrong`: der Satz zur großen Zahl in der neuen Gestaltung, groß und dunkel, denn einen Titel hat die Seite dort nicht.
    private func infoButton(_ title: String, isStrong: Bool = false) -> some View {
        Button { showsInfo = true } label: {
            HStack(spacing: 6) {
                Text(title).lFont(isStrong ? .section : .body).foregroundStyle(isStrong ? LStyle.fg : LStyle.mute).multilineTextAlignment(.leading)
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
            LineRow(title: area.name(isClear: isBold), value: Self.openValue(area, report), opens: true, minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityHint(AreaText.detail(area, report))
        .accessibilityIdentifier("start.area.\(area.rawValue)")
    }

    /// „8 zum Prüfen“, „1 Bild“ (abgewähltes Ticket), „3 Kopien“ (alle verschont), „ungelesen“
    static func openValue(_ area: AreaKind, _ report: LibraryReport) -> String {
        switch area {
        case .expired:
            let unsure = report.expired.filter { !$0.isSure }.count
            return unsure > 0 ? T("expired.unsure", unsure) : TCount("series.count", report.expired.count)
        case .duplicates: return TCount("dups.copies", report.count(.duplicates))
        default: return T("old.badge")
        }
    }

    /// Neue Gestaltung: begrenzter Zugriff und nichts gefunden. Was noch zu prüfen ist, bleibt erreichbar.
    private func limited(_ report: LibraryReport, _ passTitle: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            BoldLimited(count: report.scannedCount, photos: Self.newest(report, without: store.choices.trashIDs))
            blurry(report)
            ForEach(Self.reviewed(report), id: \.self) { area in
                ThinRule()
                unread(area, report)
            }
            if typeSize.isAccessibilitySize { BoldPassButton(title: passTitle, action: onPass).padding(.top, 16) }
        }
    }

    /// Nichts gefunden: Zu sehen sind die eigenen Bilder, die bleiben, und das ist ein gutes Ergebnis.
    private func empty(_ report: LibraryReport) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            BigNumber(bytes: 0).padding(.top, 6)
            Text(T("start.empty.title")).lFont(.section).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            Text(T("start.empty.body")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 4)
            KeptGrid(photos: Self.newest(report, without: store.choices.trashIDs)).padding(.bottom, 16)
            if report.count(.blurry) > 0 {
                blurry(report)
                ThinRule()
            }
            ForEach(Self.reviewed(report), id: \.self) { area in
                unread(area, report)
                ThinRule()
            }
            if let first = store.ledger.firstMonth.flatMap({ Ledger.date(ofMonth: $0) }) {
                LineRow(title: T("start.since", Fmt.since(first)),
                        value: Fmt.size(ByteSum(bytes: store.ledger.totalFreed, isEstimate: store.ledger.totalIsEstimate)), mutedTitle: true, minHeight: 36)
            }
            LineRow(title: T("start.seen"), value: TCount("balance.deleted", report.scannedCount), mutedTitle: true, minHeight: 36)
            infoButton(T("start.info"))
        }
    }

    /// Die neuesten Fotos, die wirklich bleiben: ohne Vorgemerktes, ohne jeden Vorschlag und ohne alles, was noch zu prüfen ist. Volle Reihen
    /// zu vier; bei weniger als vier Fotos eine kurze Reihe. Fallen neue Bilder weg, rücken keine älteren als „neueste“ nach.
    static func newest(_ report: LibraryReport, without away: Set<String>, most: Int = 12) -> [LibItem] {
        var open = Set(LibraryReport.counted.flatMap { report.candidates($0).map(\.id) })
        open.formUnion(report.expired.map(\.id))
        open.formUnion(report.oldScreenshots.map(\.id))
        open.formUnion(report.blurry.map(\.id))
        let photos = report.items.filter { !$0.isVideo }.prefix(most).filter { !away.contains($0.id) && !open.contains($0.id) }
        let whole = photos.count < 4 ? photos.count : photos.count / 4 * 4
        return Array(photos.prefix(whole))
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

    /// Hinter dem „i“: drei kurze Sätze zur großen Zahl und der Stand der Suche. Was noch nicht verglichen ist, steht auf den Seiten selbst.
    private func explanation(_ report: LibraryReport) -> String {
        let whole = Fmt.size(ByteSum(bytes: report.scannedBytes, isEstimate: report.scannedIsEstimate))
        return T("start.saldo.note") + "\n\n" + T("start.footer", Fmt.number(report.scannedCount), whole) + " (" + T("start.asOf", Fmt.stamp(report.scannedAt)) + ")"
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
        case .blurry: return TCount("blurry.count", r.count(.blurry))
        }
    }
}

/// Bereich hinter dem Start.
struct AreaScreen: View {
    let area: AreaKind
    let open: (StartRoute) -> Void
    /// Von einem leeren Bereich weiter zum nächsten.
    let go: (AreaKind) -> Void

    var body: some View {
        switch area {
        case .expired: ExpiredView(go: go)
        case .series: SeriesListView(open: open, go: go)
        case .duplicates: DuplicatesView(go: go)
        case .oldScreenshots: OldScreenshotsView(go: go)
        case .videos: VideosView(go: go)
        case .blurry: BlurryView(go: go)
        }
    }
}
