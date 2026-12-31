import SwiftUI
import SwiftData
import PhotoCore

/// Start „Heute“: Unter dem Datum hängen die Fänge des Tages groß und vergleichbar am selben Lineal, darunter alle Worte auf einer Höhe: Art,
/// Länge, Rekord und Zeit. Ein einzelner Fang hat seine Worte neben sich. Fänge ohne Länge stehen als Zeile. Jeder Fang ist nur einmal da,
/// sein Foto zeigt die Seite dahinter. Ohne Fang von heute steht dort der letzte. Danach Gewässer und Köder, eine Zeile Schonzeiten.
/// Der volle Knopf ist die Kamera.
struct WaterView: View {
    static let waterKey = "fangbuch.water"

    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @AppStorage(WaterView.waterKey) private var water = ""
    @AppStorage(Bait.storageKey) private var baitRaw = Bait.other.rawValue
    @State private var showManual = false
    @State private var editing = false
    /// Heute: stellt sich um Mitternacht und beim Zurückkehren neu.
    @State private var now = FangClock.now
    /// Bisherige oder neue Gestaltung (nur in Testversionen wählbar).
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let onScan: () -> Void
    @Binding var opened: Catch?
    @Binding var showsCalendar: Bool
    /// Zeigt diese Seite gerade Wasser bis an die Menüleiste? Dann färbt sich die Leiste mit.
    @Binding var isUnderWater: Bool

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
    private var bait: Bait { Bait(rawValue: baitRaw) ?? .other }

    /// Die Fänge von heute, neueste zuerst; ohne sie der letzte überhaupt.
    private var shown: [Catch] {
        let today = CatchInsights.today(catches, now: now).sorted { $0.date > $1.date }
        return today.isEmpty ? Array(catches.prefix(1)) : today
    }

    var body: some View {
        NavigationStack {
            Group {
                if isBold { boldPage } else { classicPage }
            }
            .navigationTitle(T("tab.today"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $opened) { item in CatchDetailView(item: item) }
            .navigationDestination(isPresented: $showsCalendar) {
                SeasonCalendarView(region: profile.region, targets: profile.targets)
            }
            .sheet(isPresented: $showManual) { ManualEntryView() }
            .sheet(isPresented: $editing) {
                EntrySheet(water: $water, bait: Binding(get: { bait }, set: { baitRaw = $0.rawValue }))
            }
            .keepsFresh($now)
        }
    }

    private var classicPage: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Füllt das erste Bild: Die Zeilen darunter beginnen erst hinter dem festen Knopf, nie halb verdeckt.
                    VStack(alignment: .leading, spacing: 0) {
                        title
                        placeLine
                        if shown.isEmpty { empty } else { fish(room: geo.size) }
                        // Bei großer Schrift kommt der Weg ins Fangbuch gleich nach den Fischen.
                        if typeSize.isAccessibilitySize, !catches.isEmpty { logLink.padding(.horizontal, FangStyle.gutter) }
                        footer
                    }
                    .frame(minHeight: fillsFirstPage ? geo.size.height : nil, alignment: .top)
                    rows
                }
                .padding(.bottom, 12)
                .frame(minHeight: geo.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .scanBar(onScan)
        .fangBackground()
        .fangTopBar(line: false)
    }

    // MARK: Neue Gestaltung

    /// Nur mit mindestens einem Fang mit Länge: Ohne ihn hat das Lineal nichts zu messen, dann bleibt die bisherige Seite.
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold && shown.contains { $0.lengthCm > 0 } }

    private var boldPage: some View {
        let measured: [Catch] = shown.filter { $0.lengthCm > 0 }
        let isRecord: [Bool] = measured.map { CatchInsights.isRecord($0, among: catches) }
        let leads: [Catch] = BoldTodayMath.leads(measured.map(\.lengthCm), records: isRecord).map { measured[$0] }
        let records = Set(zip(measured, isRecord).filter { $0.1 }.map { $0.0.persistentModelID })
        let shownIDs = Set(leads.map(\.persistentModelID))
        let others: [Catch] = shown.filter { !shownIDs.contains($0.persistentModelID) }
        return BoldToday(title: dateText, place: TodayMath.commonPlace(shown.map(\.water)) ?? "", items: leads, records: records, now: now,
                         line: freeLine, onScan: onScan, onManual: { showManual = true }, onOpen: { opened = $0 }) {
            boldLogLink
        } rows: {
            more(others, namesPlace: true)
            rows
        }
        .onAppear { isUnderWater = true }
        .onDisappear { isUnderWater = false }
    }

    /// Auf dem Uferbild braucht der Verweis einen hellen Grund.
    private var boldLogLink: some View {
        NavigationLink {
            LogView(onScan: onScan, embedded: true)
        } label: {
            FangChange(word: T("today.all", catches.count))
                .padding(.horizontal, 13)
                .frame(minHeight: 36)
                .background(Capsule().fill(FangStyle.paper.opacity(0.9)))
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var dateText: String {
        let day = typeSize.isAccessibilitySize ? Date.FormatStyle.dateTime.day().month(.wide)
            : Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide)
        return now.formatted(day.locale(FangLanguage.locale).local(WaterTime.calendar(for: profile.region)))
    }

    private var fillsFirstPage: Bool { !typeSize.isAccessibilitySize && !catches.isEmpty }

    private var title: some View {
        let large = typeSize.isAccessibilitySize
        return FangStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(dateText)
                .font(FangStyle.font(28, .semibold))
                .foregroundStyle(FangStyle.ink)
                .lineLimit(large ? 2 : 1)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            // Bei großer Schrift steht der Weg ins Fangbuch weiter unten, damit der Fisch im ersten Bild bleibt.
            if !catches.isEmpty, !large { logLink }
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, 4)
        .padding(.bottom, commonPlace == nil ? 10 : 0)
        .frame(minHeight: 48)
    }

    /// Alle Fänge des Tages am selben Gewässer: Es steht einmal unter dem Datum und nicht unter jedem Fisch.
    @ViewBuilder private var placeLine: some View {
        if let commonPlace {
            Text(commonPlace)
                .font(FangStyle.font(15))
                .foregroundStyle(FangStyle.sub)
                .lineLimit(1)
                .padding(.horizontal, FangStyle.gutter)
                .padding(.bottom, 16)
        }
    }

    private var commonPlace: String? {
        guard !typeSize.isAccessibilitySize, shown.filter({ $0.lengthCm > 0 }).count > 1 else { return nil }
        return TodayMath.commonPlace(shown.map(\.water))
    }

    private var logLink: some View {
        NavigationLink {
            LogView(onScan: onScan, embedded: true)
        } label: {
            FangChange(word: T("today.all", catches.count))
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Die eigenen Fänge

    @ViewBuilder private func fish(room: CGSize) -> some View {
        let measured = shown.filter { $0.lengthCm > 0 }
        if typeSize.isAccessibilitySize {
            // Untereinander, jeder an seinem eigenen Lineal: So bleiben Zahl und Worte groß.
            VStack(alignment: .leading, spacing: 32) {
                ForEach(measured.isEmpty ? Array(shown.prefix(1)) : measured) { item in
                    single(item, height: CGFloat(TapeMath.top(length: item.lengthCm, range: item.shownLength.span)) * 5)
                }
            }
            more(measured.isEmpty ? Array(shown.dropFirst()) : shown.filter { $0.lengthCm <= 0 })
        } else if measured.count > 1 {
            let others = shown.filter { $0.lengthCm <= 0 }
            let place = commonPlace
            let height = TodayMath.columns(room: room.height, others: others.count)
            CatchColumns(items: measured, records: Set(measured.filter { CatchInsights.isRecord($0, among: catches) }.map(\.persistentModelID)),
                         now: now, height: height, width: room.width, namesPlaces: place == nil) { opened = $0 }
            more(others)
        } else if let first = measured.first {
            let height = TodayMath.height(room: room.height, others: shown.count - 1)
            let free = TodayMath.free(first, height: height)
            // Ein kurzer Fisch hängt zu hoch für Worte neben sich, dann stehen sie darunter.
            if free >= TodayMath.head {
                beside(first, height: height)
            } else {
                single(first, height: height)
            }
            more(shown.filter { $0.persistentModelID != first.persistentModelID })
        } else if let first = shown.first {
            single(first, height: 0)
            more(Array(shown.dropFirst()))
        }
    }

    /// Ein Fang allein: Art, Rekord und Zeit stehen neben dem hängenden Fisch, über seiner Länge.
    private func beside(_ item: Catch, height: CGFloat) -> some View {
        Button { opened = item } label: {
            HangingCard(picture: .of(item), info: item.shownLength, height: height,
                        note: item.lengthLabel.origin == .measured ? "" : item.lengthLabel.word, action: nil) {
                CatchHeadline(item: item, now: now, isRecord: CatchInsights.isRecord(item, among: catches), showsOrigin: false, splitsPlace: true, size: 22)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Bei großer Schrift, kurzem Fisch und ohne Länge: Lineal oder Foto, darunter Art und Zeit.
    private func single(_ item: Catch, height: CGFloat) -> some View {
        Button { opened = item } label: {
            VStack(alignment: .leading, spacing: 0) {
                CatchPicture(item: item, height: height, showsPhoto: false)
                CatchHeadline(item: item, now: now, isRecord: CatchInsights.isRecord(item, among: catches), showsMeasured: false)
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, HangMath.air - HangingScale.foot)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Weitere Fänge des Tages als Zeilen.
    @ViewBuilder private func more(_ items: [Catch], namesPlace: Bool? = nil) -> some View {
        let place: Bool = namesPlace ?? (commonPlace == nil)
        if !items.isEmpty {
            VStack(spacing: 0) {
                Rectangle().fill(FangStyle.hairline).frame(height: 1)
                ForEach(items) { item in
                    Button { opened = item } label: {
                        CatchRow(item: item, detail: CatchTable.list(CatchTable.timeText(item.date, calendar: item.clock), place ? item.water : ""), minHeight: 68)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 14)
        }
    }

    private var empty: some View {
        EmptyTape(species: SeasonToday.exampleSpecies(region: profile.region, now: now), title: T("today.empty.title"),
                  message: T("today.empty.body"))
    }

    // MARK: Zeilen

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(FangStyle.hairline).frame(height: 1)
            sessionRow
            seasonRow
        }
        .padding(.horizontal, FangStyle.gutter)
        // Unter der ersten Seite 24: Der weiche Auslauf über dem Knopf ist 16 hoch, darin darf noch keine Schrift stehen.
        .padding(.top, fillsFirstPage ? 24 : 4)
    }

    /// Gewässer und Köder für heute, sie stehen beim nächsten Fang schon da.
    private var sessionRow: some View {
        let known = !water.trimmingCharacters(in: .whitespaces).isEmpty
        return Button { editing = true } label: {
            if known {
                FangRow(title: T("today.water", water), detail: T("today.bait", bait == .other ? T("water.at.bait.none") : bait.title)) {
                    FangChange(word: T("water.at.change"))
                }
            } else {
                FangRow(title: T("water.at.none"), detail: T("today.water.empty")) { FangChevron() }
            }
        }
        .buttonStyle(.plain)
    }

    private var seasonRow: some View {
        SeasonRow(profile: profile, water: water, now: now, onOpen: isBold ? { showsCalendar = true } : nil)
    }

    /// „Heute noch 5 Bestimmungen“: nur mit Abo oder Testwoche und nur kurz vor der Grenze (`FairCap.showsHint`).
    private var capHint: String? {
        if FairCap.shotHint { return FairCap.hintText(left: 5) }
        let inTrial: Bool = FangbuchTrial.isInTrial
        let usage: AnalysisUsage = AnalysisQuota.standard.usage()
        guard FairCap.showsHint(hasAccess: core.purchases.hasAccess, inTrial: inTrial, usage: usage) else { return nil }
        return FairCap.hintText(left: FairCap.left(inTrial: inTrial, usage: usage))
    }

    private var freeLine: String? { core.purchases.hasAccess ? capHint : FreePhotos.text(core) }

    // MARK: Leise Wege unter dem Fang

    private var footer: some View {
        let line = freeLine
        return FangStack(spacing: 8) {
            if let line {
                Text(line)
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
            }
            FangLink(title: T("manual.button")) { showManual = true }
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, 8)
    }
}

/// Zahl der freien Fotos in Worten.
@MainActor
enum FreePhotos {
    static func text(_ core: CoreServices) -> String {
        let left = ScreenshotSupport.shownFreePhotos ?? core.gate.freeScansLeft
        return left >= core.gate.freeScans ? T("free.start", left) : T("free.left", left)
    }
}

/// Mehrere Fänge eines Tages nebeneinander am selben Lineal. Jede Längenlinie endet mit ihrer Spalte. 16 Punkte unter dem Ende des Lineals
/// stehen alle Worte auf einer Höhe: Art, Länge, dann Rekord und Zeit. Auf der Latte zeigt je ein kräftiger Strich die Länge. Passen nicht
/// alle, rollt die Reihe.
struct CatchColumns: View {
    let items: [Catch]
    let records: Set<PersistentIdentifier>
    let now: Date
    let height: CGFloat
    let width: CGFloat
    /// Das Gewässer unter jedem Fang; aus, wenn alle am selben hängen.
    var namesPlaces = true
    let onOpen: (Catch) -> Void

    var body: some View {
        let ends = items.map { $0.shownLength.span?.upperBound ?? $0.lengthCm }
        let top = TapeMath.top(length: ends.max() ?? 0)
        let scale = height / CGFloat(top)
        let fish = items.map { CGFloat($0.lengthCm) * scale * FishPicture.of($0).ratio }
        let columns = HangMath.columns(fish, room: width - HangMath.fish - FangStyle.gutter)
        ZStack(alignment: .topLeading) {
            HangingScale(top: top, scale: scale, marks: items.map(\.lengthCm))
            if columns.scrolls {
                ScrollView(.horizontal, showsIndicators: false) {
                    row(columns.widths, scale: scale).padding(.trailing, FangStyle.gutter)
                }
                // Die Latte bleibt stehen, die Fische rollen neben ihr.
                .padding(.leading, HangMath.fish)
            } else {
                row(columns.widths, scale: scale).padding(.leading, HangMath.fish)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    private func row(_ widths: [CGFloat], scale: CGFloat) -> some View {
        HStack(alignment: .top, spacing: HangMath.gap) {
            ForEach(Array(items.enumerated()), id: \.element.persistentModelID) { index, item in
                Button { onOpen(item) } label: { column(item, width: widths[index], scale: scale) }
                    .buttonStyle(.plain)
            }
        }
        .padding(.top, HangMath.zero)
    }

    private func column(_ item: Catch, width: CGFloat, scale: CGFloat) -> some View {
        let label = item.lengthLabel
        let span = item.shownLength.span
        return VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                if let span {
                    Rectangle().fill(FangStyle.band)
                        .frame(height: CGFloat(span.upperBound - span.lowerBound) * scale)
                        .offset(y: CGFloat(span.lowerBound) * scale)
                }
                if span == nil {
                    Rectangle().fill(FangStyle.ink).frame(height: 1).offset(y: CGFloat(item.lengthCm) * scale - 1)
                }
                HungFish(picture: .of(item), length: CGFloat(item.lengthCm) * scale)
            }
            // So hoch wie das ganze Lineal: Erst darunter beginnen die Worte, in allen Spalten gleich.
            .frame(width: width, height: height, alignment: .topLeading)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                // Eine Zeile, ein langer Name wird kleiner: So stehen auch die Zahlen aller Spalten auf einer Grundlinie.
                Text(item.displaySpecies)
                    .font(FangStyle.font(17, .semibold))
                    .foregroundStyle(FangStyle.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(height: 22, alignment: .bottomLeading)
                BigNumber(number: label.number, unit: T("table.cm"), size: 48)
                Text(TodayMath.caption(origin: label.origin == .estimated ? T("length.estimated.word") : "",
                                       isRecord: records.contains(item.persistentModelID),
                                       time: CatchTable.timeText(item.date, calendar: item.clock)))
                    .font(FangStyle.font(13))
                    .foregroundStyle(FangStyle.sub)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                if namesPlaces, !item.water.isEmpty {
                    Text(item.water).font(FangStyle.font(13)).foregroundStyle(FangStyle.sub).lineLimit(1).minimumScaleFactor(0.7)
                }
            }
            .padding(.top, HangMath.air)
        }
        .frame(width: width, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Höhe des Lineals auf „Heute“: Titel, Fisch, seine Worte, bis zu zwei weitere Fänge und die leisen Wege stehen zusammen über dem Knopf.
/// Reine Rechnung, getestet.
enum TodayMath {
    static let least: CGFloat = 200
    static let most: CGFloat = 460
    /// Titel 62, Fuß des Lineals 11, Worte 66, leise Wege 52, Luft 8.
    static let fixed: CGFloat = 199
    /// Eine Zeile „weiterer Fang“ und die Luft darüber.
    static let row: CGFloat = 68
    static let rowsTop: CGFloat = 15

    /// So viel Platz über der Zahl brauchen Art (bis zwei Zeilen), Rekord und Zeit neben dem Fisch.
    static let head: CGFloat = 122

    /// „Rekord · 09:12“, geschätzt „geschätzt · 09:12“.
    static func caption(origin: String, isRecord: Bool, time: String) -> String {
        [isRecord ? T("record.word") : "", origin, time].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Das Gewässer, wenn alle Fänge des Tages dasselbe haben; sonst `nil`.
    static func commonPlace(_ waters: [String]) -> String? {
        let names = waters.map { $0.trimmingCharacters(in: .whitespaces) }
        guard let first = names.first, !first.isEmpty, names.allSatisfy({ $0 == first }) else { return nil }
        return first
    }

    /// Platz zwischen Anschlag und Zahl neben einem einzelnen Fisch.
    static func free(_ item: Catch, height: CGFloat) -> CGFloat {
        let layout = CardLayout(picture: .of(item), info: item.shownLength, minSize: 0, height: height)
        return layout.low - layout.numberSize
    }

    /// Mehrere Fische nebeneinander: Titel 62, Luft 18, Art 22, Zahl 58, Rekord und Zeit 17, leise Wege 52, Luft 8; dazu 24 für das
    /// Gewässer, das einmal unter dem Datum oder unter jedem Fisch steht.
    static let words: CGFloat = 261

    /// Höhe des gemeinsamen Lineals.
    static func columns(room: CGFloat, others: Int) -> CGFloat {
        let rows = others > 0 ? rowsTop + row * CGFloat(min(others, 2)) : 0
        return min(most, max(room - words - rows, least))
    }

    /// `room` = sichtbare Höhe der Seite, `others` = weitere Fänge des Tages.
    static func height(room: CGFloat, others: Int) -> CGFloat {
        let rows = others > 0 ? rowsTop + row * CGFloat(min(others, 2)) : 0
        return min(most, max(room - fixed - rows, least))
    }
}

/// Bild eines Fangs: die Zeichnung der Art am Lineal, daneben die Zahl. Das eigene Foto steht darüber, nie am Lineal: Es sähe sonst aus,
/// als mäße es den angeschnittenen Fisch. Ohne Länge gibt es nur das Foto.
struct CatchPicture: View {
    let item: Catch
    var showsMinimum = false
    var height: CGFloat = 300
    /// Das Foto auch zeigen, wenn die Länge bekannt ist.
    var showsPhoto = true

    var body: some View {
        VStack(spacing: 0) {
            if showsPhoto || item.lengthCm <= 0 { CatchPhotoStrip(item: item) }
            if item.lengthCm > 0 {
                HangingHero(picture: .of(item), info: item.shownLength, minSize: showsMinimum ? item.minSizeCm : 0, height: height,
                            numberSize: item.shownLength.span == nil ? 72 : 44)
            }
        }
    }
}

/// Das eigene Foto über die volle Breite, ohne Foto nichts.
struct CatchPhotoStrip: View {
    let item: Catch
    var height: CGFloat = 200
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let photo = FangPhoto.image(item.photo) {
            MeasuredPhoto(image: photo, ends: item.analysis?.ends, height: typeSize.isAccessibilitySize ? 156 : height)
        }
    }
}

/// Worte zu einem Fang, unter seiner Zahl: woher die Länge kommt, Art, Rekord, wann und wo.
struct CatchHeadline: View {
    let item: Catch
    let now: Date
    var isRecord = false
    /// „Selbst gemessen“ dazusagen. „Geschätzt“ steht immer da.
    var showsMeasured = true
    /// Aus, wo die Herkunft der Länge schon an der Zahl steht.
    var showsOrigin = true
    /// Das Gewässer in einer eigenen Zeile, sonst hinter der Zeit.
    var splitsPlace = false
    /// Aus, wo das Gewässer gleich darunter in seiner Zeile steht.
    var showsPlace = true
    /// Schriftgröße der Art.
    var size: CGFloat = 17
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if showsOrigin, item.lengthCm > 0, showsMeasured || item.lengthLabel.origin != .measured {
                Text(item.lengthLabel.word)
                    .font(FangStyle.font(13))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 4)
            }
            Text(item.displaySpecies)
                .font(FangStyle.font(typeSize.isAccessibilitySize ? 20 : size, .semibold))
                .foregroundStyle(FangStyle.ink)
                .wholeWords(item.displaySpecies)
                .fixedSize(horizontal: false, vertical: true)
            if isRecord {
                // Eine Auszeichnung, kein Verweis: darum in Schriftfarbe.
                Text(T("record.new")).font(FangStyle.font(15, .semibold)).foregroundStyle(FangStyle.ink)
            }
            quiet(CatchTable.list(item.lengthCm > 0 ? "" : T("length.none"), whenText, splitsPlace || !showsPlace ? "" : item.water))
            if splitsPlace, !item.water.isEmpty { quiet(item.water) }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Heute nur die Uhrzeit, sonst der Tag.
    private var whenText: String {
        let isToday = item.clock.isDate(item.date, inSameDayAs: now)
        return isToday ? CatchTable.timeText(item.date, calendar: item.clock) : CatchTable.whenText(item.date, now: now, calendar: item.clock)
    }

    private func quiet(_ text: String) -> some View {
        Text(text)
            .font(FangStyle.font(15))
            .foregroundStyle(FangStyle.sub)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Eine Zeile Schonzeiten, führt zum Kalender.
struct SeasonRow: View {
    /// „laut Tabelle“ steht einmal im Titel und nur dort, wo die Zeile darunter wirklich aus einer Tabelle kommt (reine Logik, getestet).
    static func title(region: FishingRegion, excluded: Bool, now: Date = FangClock.now) -> String {
        guard !excluded, RulesTables.table(for: region, now: now) != nil else { return T("calendar.title") }
        return T("season.row.title", region.title)
    }

    let profile: AnglerProfile
    var water = ""
    let now: Date
    var ruled = true
    /// Eigener Weg zum Kalender; `nil` = die Zeile öffnet ihn selbst.
    var onOpen: (() -> Void)? = nil

    var body: some View {
        // Am Bodensee und an der Küste sagt die Landestabelle nichts: dann steht hier der Hinweis.
        let excluded = WaterScope.exclusion(water: water, region: profile.region)
        let row = FangRow(title: Self.title(region: profile.region, excluded: excluded != nil, now: now),
                          detail: excluded.map { T($0) } ?? SeasonToday.line(targets: profile.targets, region: profile.region, now: now),
                          ruled: ruled) { FangChevron() }
        Group {
            if let onOpen {
                Button(action: onOpen) { row }
            } else {
                NavigationLink {
                    SeasonCalendarView(region: profile.region, targets: profile.targets)
                } label: {
                    row
                }
            }
        }
        .buttonStyle(.plain)
    }
}

/// Lage einer Uhrzeit auf der 24-Stunden-Linie unter „Beißzeit“ (0 bis 1, reine Logik, getestet).
enum DayLine {
    static func position(_ date: Date, calendar: Calendar = WaterTime.calendar) -> Double {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return min(max((Double(parts.hour ?? 0) * 60 + Double(parts.minute ?? 0)) / 1440, 0), 1)
    }
}

extension Catch {
    /// „Heute, 09:12, Loisach“, an anderen Tagen mit Datum (reine Logik, getestet).
    func whenAndWhere(now: Date = FangClock.now, calendar: Calendar? = nil) -> String {
        CatchTable.list(CatchTable.whenText(date, now: now, calendar: calendar ?? clock), water)
    }
}

/// Schonzeit-Hinweis auf „Heute“ (reine Logik, getestet).
enum SeasonToday {
    /// Was die Aussage „keiner ist geschont“ einschränkt: Zielfische, deren Schonzeit heute nur in bestimmten Gewässern gilt,
    /// und Zielfische, die gar nicht in der Regel-Tabelle stehen. Nie weglassen, sonst wirkt der Satz zu günstig.
    static func hints(targets: [FishSpecies], region: FishingRegion, now: Date = FangClock.now, calendar: Calendar = RuleCheck.calendar) -> [String] {
        guard let table = RulesTables.table(for: region, now: now) else { return [] }
        let area = targets.filter { SeasonCalendarView.status(species: $0, region: region, now: now, calendar: calendar) == .checkArea }
        let unknown = targets.filter { $0 != .other && table.rule(for: $0) == nil }
        var lines: [String] = []
        if !area.isEmpty { lines.append(T("season.today.area", names(area))) }
        if !unknown.isEmpty { lines.append(T("season.today.unknown", names(unknown))) }
        return lines
    }

    /// Die nächste Schonzeit unter den Zielfischen (ohne Zielfische: aller Arten der Tabelle), die heute noch nicht läuft.
    static func next(targets: [FishSpecies], region: FishingRegion, now: Date = FangClock.now,
                     calendar: Calendar = RuleCheck.calendar) -> (species: FishSpecies, from: MonthDay)? {
        guard let table = RulesTables.table(for: region, now: now) else { return nil }
        let pool = targets.isEmpty ? Array(table.rules.keys) : targets
        let today = MonthDay(date: now, calendar: calendar)
        var best: (species: FishSpecies, from: MonthDay, date: Date)?
        for species in pool.sorted(by: FishSpecies.byTitle) {
            for season in table.rule(for: species)?.seasons ?? [] where season.area == nil && !season.contains(today) {
                guard let from = season.from, let date = from.next(after: now, calendar: calendar) else { continue }
                if best == nil || date < best!.date { best = (species, from, date) }
            }
        }
        return best.map { ($0.species, $0.from) }
    }

    /// Eine Zeile zur Schonzeit: was heute geschont ist, sonst die nächste Schonzeit. Nie „keiner ist geschont“.
    /// Woher das stammt, sagt jede Seite einmal selbst (Titel der Zeile, Fußzeile, amtliche Stelle).
    static func line(targets: [FishSpecies], region: FishingRegion, now: Date = FangClock.now,
                     calendar: Calendar = RuleCheck.calendar) -> String {
        guard RulesTables.table(for: region, now: now) != nil else { return T("region.notVerified") }
        var lines: [String] = []
        let resting = closed(targets: targets, region: region, now: now, calendar: calendar)
        if !resting.isEmpty {
            lines.append(T("season.row.closed", names(resting)))
        } else if let coming = next(targets: targets, region: region, now: now, calendar: calendar) {
            lines.append(T("season.row.next", coming.species.title, coming.from.text.glued))
        } else {
            lines.append(T("season.row.table"))
        }
        // Zielfische mit Gewässer-Schonzeit oder ohne Eintrag nie unterschlagen.
        lines += hints(targets: targets, region: region, now: now, calendar: calendar)
        return lines.joined(separator: "\n")
    }

    /// Dieselben Aussagen einzeln, ohne den Verweis auf die Tabelle: für Seiten, auf denen die Tabelle schon steht (getestet).
    static func statements(targets: [FishSpecies], region: FishingRegion, now: Date = FangClock.now,
                           calendar: Calendar = RuleCheck.calendar) -> [String] {
        line(targets: targets, region: region, now: now, calendar: calendar).components(separatedBy: "\n")
            .filter { $0 != T("season.row.table") }
    }

    /// Woher die gezeigten Regeln kommen: der Vergleichstag nur für belegte Arten, die übrigen mit Namen als „nicht bestätigt“.
    static func proofLines(_ species: [FishSpecies], table: RegionTable) -> [String] {
        let listed = species.filter { table.rule(for: $0) != nil }
        let open = listed.filter { table.proof(for: $0) == nil }
        var lines: [String] = []
        // Datumsangaben „22.12.2026“ sind nach Jahr, Monat, Tag zu vergleichen; genannt wird der älteste Vergleich.
        let dates = listed.compactMap { table.proof(for: $0)?.checked }
        let oldest = dates.min {
            (RegionTable.date($0, endOfDay: false) ?? .distantPast) < (RegionTable.date($1, endOfDay: false) ?? .distantPast)
        }
        if let oldest { lines.append(T("season.today.proven", oldest)) }
        if !open.isEmpty { lines.append(T("season.today.unproven", names(open))) }
        return lines
    }

    /// Fußzeile unter dem Band: Stand der Belege und wo die Tabelle nicht gilt. Ist in der Tabelle gar nichts belegt, steht das
    /// einmal für alle Werte da, mit der amtlichen Stelle, statt Art für Art.
    static func footer(_ species: [FishSpecies], table: RegionTable) -> String {
        var lines = table.hasProofs ? proofLines(species, table: table) : [table.coverageText]
        if let scope = table.scopeNote { lines.append(T(scope)) }
        return lines.joined(separator: "\n")
    }

    static func names(_ species: [FishSpecies]) -> String {
        species.sorted(by: FishSpecies.byTitle).map(\.title).joined(separator: ", ")
    }

    /// Arten, die heute laut Tabelle in Schonzeit sind. Mit Zielfischen nur diese (dann auch ganzjährig geschonte),
    /// sonst alle Arten der Tabelle mit laufender Schonzeit. Ohne Tabelle leer.
    static func closed(targets: [FishSpecies], region: FishingRegion, now: Date = FangClock.now,
                       calendar: Calendar = RuleCheck.calendar) -> [FishSpecies] {
        guard let table = RulesTables.table(for: region, now: now) else { return [] }
        let pool = targets.isEmpty ? Array(table.rules.keys) : targets
        return pool.filter {
            let status = SeasonCalendarView.status(species: $0, region: region, now: now, calendar: calendar)
            return status == .closedSeason || (!targets.isEmpty && status == .protected)
        }
        .sorted(by: FishSpecies.byTitle)
    }

    /// Art für den Umriss der leeren Seite: nie eine, die laut Tabelle gerade geschont ist.
    static func exampleSpecies(region: FishingRegion, now: Date = FangClock.now) -> FishSpecies {
        let choices: [FishSpecies] = [.perch, .roach, .bream, .carp]
        let resting = closed(targets: choices, region: region, now: now)
        return choices.first { !resting.contains($0) } ?? .roach
    }
}

/// Ziele für die Saison (reine Logik, getestet).
enum SeasonGoals {
    struct Goal: Equatable {
        let id: String
        let target: Int
        let value: Int
        var done: Bool { value >= target }
    }

    static func goals(_ catches: [Catch]) -> [Goal] {
        [
            Goal(id: "first", target: 1, value: catches.count),
            Goal(id: "measured", target: 1, value: catches.filter(\.measured).count),
            Goal(id: "species", target: 5, value: CatchInsights.speciesCount(catches)),
            Goal(id: "waters", target: 3, value: CatchInsights.waters(catches).count),
            Goal(id: "catches", target: 25, value: catches.count)
        ]
    }
}
