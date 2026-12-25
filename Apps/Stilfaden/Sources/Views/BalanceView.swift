import SwiftUI
import SwiftData
import PhotoCore

/// Rechnungen der Bilanz, ohne Ansicht, damit sie sich prüfen lassen.
enum BalanceMath {
    /// Genutzt = in den letzten 90 Tagen getragen; neue Teile zählen die ersten zwei Wochen mit.
    static func used(_ pieces: [PlannerPiece], now: Date = .now) -> Int {
        pieces.filter { !WearMath.isSleeper(lastWorn: $0.lastWorn, addedAt: $0.addedAt, now: now) }.count
    }

    /// Kosten pro Tragen über alle Teile mit Preis, die schon getragen wurden.
    static func averageCost(_ items: [(price: Double?, wears: Int)]) -> Double? {
        let counted = items.filter { ($0.price ?? 0) > 0 && $0.wears > 0 }
        let wears = counted.reduce(0) { $0 + $1.wears }
        guard wears > 0 else { return nil }
        return counted.reduce(0) { $0 + ($1.price ?? 0) } / Double(wears)
    }

    /// Länge des Fadens (0 bis 1) im Vergleich zum meistgetragenen Teil; nie ganz verschwunden.
    static func threadLength(_ wears: Int, most: Int) -> Double {
        guard most > 0 else { return 0.08 }
        return max(Double(wears) / Double(most), 0.08)
    }
}

/// Bilanz: ein Satz, wie viel vom Schrank man trägt. Dazu Fäden, die mit jedem Tragen länger werden, und der Monat.
struct BalanceView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Query private var garments: [Garment]
    @Query private var looks: [Look]
    @Query private var events: [WearEvent]
    let start: (StartAction) -> Void
    let openToday: () -> Void

    private var average: Double? { BalanceMath.averageCost(garments.map { ($0.price, $0.wearCount) }) }
    private var used: Int { BalanceMath.used(garments.map(\.piece)) }
    private var open: Int { Unconfirmed.count(garments.map(\.needsCheck)) }
    private var favourites: [Garment] {
        Array(garments.filter { $0.wearCount > 0 }.sorted { $0.wearCount > $1.wearCount }.prefix(5))
    }
    private var resting: [Garment] {
        garments.filter { WearMath.isSleeper(lastWorn: $0.lastWorn, addedAt: $0.addedAt) }
            .sorted { ($0.lastWorn ?? $0.addedAt) < ($1.lastWorn ?? $1.addedAt) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head.padding(.horizontal, 24)
                    if !favourites.isEmpty { threads.padding(.top, 20) }
                    VStack(alignment: .leading, spacing: 0) {
                        MonthCalendar(events: events, garments: garments).padding(.top, 28)
                        if !resting.isEmpty { restingList.padding(.top, 32) }
                        if let step = nextStep {
                            SectionTitle(T("road.title")).padding(.top, 32)
                            Button(action: step.action) { TapRow(title: step.title, detail: step.detail) }
                        }
                        NavigationLink { BadgesView() } label: {
                            TapRow(title: T("balance.badges"), detail: T("balance.badges.sub", badges.unlocked.count, badges.all.count))
                        }
                        if !garments.isEmpty {
                            ShareLink(item: T("balance.share.text", used, garments.count)) {
                                TapRow(title: T("balance.share"), symbol: "square.and.arrow.up")
                            }
                        }
                        Text(T("balance.note")).font(Face.small).foregroundStyle(Tone.muted)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 24)
                }
                .padding(.top, 6).padding(.bottom, 28)
            }
            // Nur für automatische Bildschirmfotos (`-shotScroll bottom`).
            .defaultScrollAnchor(UserDefaults.standard.string(forKey: "shotScroll") == "bottom" ? .bottom : nil)
            .page()
            .underClock()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let garment = garments.first(where: { $0.uid == id }) { GarmentDetailView(garment: garment) }
            }
        }
    }

    // MARK: Kopf

    private var head: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(garments.isEmpty ? T("balance.empty") : T("balance.used", used, garments.count))
                .font(Face.hero).tracking(-0.6).foregroundStyle(Tone.ink)
                .minimumScaleFactor(0.6).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(costLine).font(Face.body).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
            if open > 0 {
                Text(T("unsure.balance", open)).font(Face.small).foregroundStyle(Tone.warn).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 4)
    }

    private var costLine: String {
        if garments.isEmpty { return T("balance.empty.sub") }
        guard let average else { return T("balance.cost.none") }
        return T("balance.cost", average.money)
    }

    // MARK: Fäden

    private var threads: some View {
        let most = favourites.first?.wearCount ?? 1
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(favourites, id: \.uid) { garment in
                NavigationLink(value: garment.uid) {
                    ThreadRow(garment: garment, length: BalanceMath.threadLength(garment.wearCount, most: most), big: typeSize.isAccessibilitySize)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var restingList: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("balance.resting"))
            Text(T("balance.resting.sub")).font(Face.small).foregroundStyle(Tone.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 4).padding(.bottom, 12)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 10) {
                    ForEach(resting.prefix(12), id: \.uid) { garment in
                        NavigationLink(value: garment.uid) { ClosetCell(garment: garment).frame(width: 104) }
                    }
                }
            }
            .scrollClipDisabled()
        }
    }

    // MARK: Nächster Schritt

    private struct Step { let title: String; let detail: String; let action: () -> Void }

    /// Nur der erste offene Schritt, keine Aufgabenliste.
    private var nextStep: Step? {
        let target = AppRecipe.closetTarget(OnboardingStore.load())
        if garments.count < target {
            return Step(title: T("road.closet", target), detail: T("road.closet.d", garments.count, target)) { start(.series) }
        }
        if events.isEmpty { return Step(title: T("road.wear"), detail: T("road.wear.d"), action: openToday) }
        if looks.isEmpty { return Step(title: T("road.look"), detail: T("road.look.d")) { start(.checkOutfit) } }
        if !badges.isUnlocked("sleeper"), !resting.isEmpty { return Step(title: T("road.sleeper"), detail: T("road.sleeper.d"), action: openToday) }
        return nil
    }
}

/// Ein Faden vom Rand bis zum Teil: je öfter getragen, desto länger.
struct ThreadRow: View {
    let garment: Garment
    let length: Double
    let big: Bool

    var body: some View {
        if big {
            HStack(spacing: 14) {
                GarmentPiece(garment: garment).frame(width: 64, height: 72)
                VStack(alignment: .leading) {
                    Text(garment.name).font(Face.body)
                    Text(T("balance.times", garment.wearCount)).font(Face.strong)
                }
                .foregroundStyle(Tone.ink).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24).padding(.vertical, 8)
        } else {
            GeometryReader { geo in
                let end = 24 + CGFloat(length) * max(geo.size.width - 200, 60)
                ZStack(alignment: .leading) {
                    ThreadLine(points: [CGPoint(x: -0.05, y: 0.58), CGPoint(x: 0.35, y: 0.36), CGPoint(x: 0.7, y: 0.62), CGPoint(x: 1, y: 0.5)],
                               endsUpright: false)
                        .frame(width: end + 12)
                    HStack(spacing: 12) {
                        GarmentPiece(garment: garment).frame(width: 54, height: 58)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(T("balance.times", garment.wearCount)).font(Face.strong).foregroundStyle(Tone.ink)
                            Text(garment.name).font(Face.small).foregroundStyle(Tone.muted).lineLimit(1)
                        }
                    }
                    .padding(.trailing, 12)
                    .offset(x: end)
                    .frame(width: max(geo.size.width - end, 80), alignment: .leading)
                }
                .frame(height: geo.size.height)
            }
            .frame(height: 68)
            .contentShape(Rectangle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(garment.name + ", " + T("balance.times", garment.wearCount))
        }
    }
}

/// Der Monat als Naht: jeder getragene Tag ist ein roter Stich. Antippen zeigt, was es war.
struct MonthCalendar: View {
    let events: [WearEvent]
    let garments: [Garment]
    @State private var month = Date.now
    @State private var selectedDay: Int?

    private var marks: [Int: Int] { WearCalendar.days(events.map(\.date), in: month) }
    private var isCurrent: Bool { Calendar.current.isDate(month, equalTo: .now, toGranularity: .month) }

    private func pieces(on day: Int) -> [Garment] {
        let calendar = Calendar.current
        var seen = Set<UUID>()
        return events
            .filter { calendar.isDate($0.date, equalTo: month, toGranularity: .month) && calendar.component(.day, from: $0.date) == day }
            .flatMap(\.garmentIDs)
            .filter { seen.insert($0).inserted }
            .compactMap { id in garments.first { $0.uid == id } }
    }

    /// Anfangsbuchstaben der Wochentage, beginnend wie im Kalender des iPhones.
    private var weekdays: [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = AppLang.locale
        let names = calendar.veryShortStandaloneWeekdaySymbols
        let first = Calendar.current.firstWeekday - 1
        return names.indices.map { names[($0 + first) % names.count] }
    }

    private struct Cell: Identifiable { let id: Int; let day: Int? }

    private var cells: [Cell] {
        let layout = WearCalendar.layout(for: month)
        return (0..<(layout.leading + layout.count)).map { index in
            Cell(id: index, day: index >= layout.leading ? index - layout.leading + 1 : nil)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 0) {
                SectionTitle(month.formatted(.dateTime.month(.wide).year().locale(AppLang.locale)).capitalizedFirst)
                Spacer(minLength: 8)
                arrow("chevron.left", T("month.prev")) { shift(-1) }
                arrow("chevron.right", T("month.next")) { shift(1) }.opacity(isCurrent ? 0.3 : 1).disabled(isCurrent)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 2) {
                // Kennungen als Text, damit sie sich nicht mit denen der Tage überschneiden.
                ForEach(weekdays.indices.map { "w\($0)" }, id: \.self) { id in
                    Text(weekdays[Int(id.dropFirst()) ?? 0]).font(Face.small).foregroundStyle(Tone.muted)
                }
                .accessibilityHidden(true)
                ForEach(cells) { cell in
                    if let day = cell.day { dayCell(day) } else { Color.clear.frame(height: 44) }
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            Text(marks.isEmpty ? T("month.empty") : T("month.summary", marks.count)).font(Face.small).foregroundStyle(Tone.muted)
                .fixedSize(horizontal: false, vertical: true)
            if let selectedDay {
                let worn = pieces(on: selectedDay)
                VStack(alignment: .leading, spacing: 8) {
                    if worn.isEmpty {
                        Text(T("month.day.gone")).font(Face.body).foregroundStyle(Tone.muted)
                    } else {
                        OutfitStrip(pieces: worn)
                        Text(worn.map(\.name).joined(separator: ", ")).font(Face.small).foregroundStyle(Tone.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .transition(.opacity)
            }
        }
    }

    private func arrow(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.body.weight(.medium)).foregroundStyle(Tone.ink).frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain).accessibilityLabel(label)
    }

    private func dayCell(_ day: Int) -> some View {
        let worn = (marks[day] ?? 0) > 0
        let on = selectedDay == day
        return Button {
            Haptics.tick()
            withAnimation(.snappy) { selectedDay = on ? nil : day }
        } label: {
            VStack(spacing: 5) {
                Text("\(day)").font(on ? Face.smallStrong : Face.small).monospacedDigit().foregroundStyle(worn ? Tone.ink : Tone.muted)
                Capsule().fill(worn ? Tone.thread : Tone.line).frame(height: on ? 5 : 3)
            }
            .frame(height: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!worn)
        .accessibilityLabel(worn ? T("month.day.worn", day) : "\(day)")
    }

    private func shift(_ months: Int) {
        if let next = Calendar.current.date(byAdding: .month, value: months, to: month) {
            withAnimation(.snappy) { month = next; selectedDay = nil }
        }
    }
}

/// Abzeichen auf einer eigenen Seite, als schlichte Liste.
struct BadgesView: View {
    @Environment(BadgeStore.self) private var badges

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(badges.all) { badge in
                    let done = badges.isUnlocked(badge.id)
                    HStack(spacing: 14) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(badge.title).font(Face.strong).foregroundStyle(done ? Tone.ink : Tone.muted)
                            Text(badge.detail).font(Face.small).foregroundStyle(Tone.muted)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        Image(systemName: done ? "checkmark" : "lock").font(.body.weight(.medium)).foregroundStyle(done ? Tone.ink : Tone.muted)
                    }
                    .padding(.vertical, 14).overlay(alignment: .bottom) { Hairline() }
                    .accessibilityElement(children: .combine)
                    .accessibilityValue(done ? T("badge.done") : T("badge.open"))
                }
            }
            .padding(.horizontal, 24).padding(.vertical, 12)
        }
        .page()
        .navigationTitle(T("balance.badges"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
