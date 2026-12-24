import SwiftUI
import SwiftData
import PhotoCore

/// Bester Sitz für einen Wind. Ein Sitz, an dem der Wind nicht passt, ist nie „der beste“.
enum SeatRanking {
    /// Passende zuerst, dann knappe, dann unpassende, zuletzt Sitze ohne Angabe; bei Gleichstand nach Name.
    static func sorted(_ seats: [Facility], wind: WindDir?) -> [Facility] {
        seats.sorted { ($0.fit(wind), $0.name) < ($1.fit(wind), $1.name) }
    }

    static func best(_ seats: [Facility], wind: WindDir?) -> Facility? {
        sorted(seats, wind: wind).first.flatMap { [.good, .borderline].contains($0.fit(wind)) ? $0 : nil }
    }
}

/// Ansitz: Windscheibe des besten Sitzes, Wind und Büchsenlicht als zwei große Angaben, dann die übrigen Sitze mit Begründung,
/// Sonne und Mond. Alles auf dem iPhone gerechnet.
struct SitView: View {
    @Environment(WindStore.self) private var wind
    @Environment(LocationProvider.self) private var location
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query private var harvests: [Harvest]
    @AppStorage("map.revier") private var revierRaw = ""
    @State private var date = ScreenshotSupport.now
    /// Heute gewählt: die Uhr läuft mit (Restzeit zählt herunter, nach Mitternacht der neue Tag) – Nachprüfung P4/D5.
    @State private var followNow = true
    @State private var showWind = false
    @Environment(\.scenePhase) private var scenePhase
    @State private var pickDay = false

    private var revier: Revier? { reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first }
    /// Ort für Licht und Mond: gewähltes Revier, sonst eigener Standort. Ohne Ort kein erfundener Ort (Prüfung 22.12., P2).
    private var place: Coord? { revier?.center ?? location.last }
    private var day: Astro.Day? { place.map { Astro.day(date, lat: $0.lat, lon: $0.lon) } }
    private var isToday: Bool { Calendar.current.isDate(date, inSameDayAs: ScreenshotSupport.now) }
    /// Wind für den gewählten Tag: heute der aktuelle, sonst Apple-Stundenwert zum Lichtende – nie der heutige Handwert (P4).
    private var shown: WindStore.HourWind? { wind.wind(at: isToday ? date : (day?.civilDusk ?? date), now: ScreenshotSupport.now) }
    private var dir: WindDir? { shown?.direction }
    /// Nur Sitze des gewählten Reviers: Wind und Licht oben gelten für dieses.
    private var seats: [Facility] {
        SeatRanking.sorted(facilities.filter { $0.kind.isSeat && $0.belongs(to: revier, known: reviere) }, wind: dir)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    if !seats.isEmpty { bestSeatDial }
                    headline
                    seatSection
                    if day != nil {
                        lightCard
                        moonTile
                    } else {
                        JKHint(title: T("sit.noPlace.title"), message: T("sit.noPlace.message"))
                    }
                    perSeatSection
                    footer
                }
                .padding(PremiumMetrics.outer)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle(T("sit.title"))
            .toolbar {
                if reviere.count > 1 {
                    ToolbarItem(placement: .topBarLeading) { revierMenu }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { pickDay = true } label: {
                        HStack(spacing: 4) {
                            Text(isToday ? T("sit.day.today") : date.formatted(.dateTime.day().month(.abbreviated).locale(LanguageChoice.locale)))
                            Image(systemName: "chevron.down").font(.caption.weight(.semibold))
                        }
                        .jkRole(.bodyStrong)
                    }
                    .accessibilityLabel(T("sit.day.pick"))
                }
            }
            .sheet(isPresented: $showWind) { WindPicker().presentationDetents([.large]) }
            .task {
                while !Task.isCancelled {
                    // Nachprüfung R2: ein vorab gewählter Tag, der inzwischen heute ist, läuft ebenfalls mit.
                    if followNow || Calendar.current.isDate(date, inSameDayAs: ScreenshotSupport.now) {
                        followNow = true
                        date = ScreenshotSupport.now
                    }
                    try? await Task.sleep(for: .seconds(60))
                }
            }
            .onChange(of: date) { _, d in followNow = Calendar.current.isDate(d, inSameDayAs: ScreenshotSupport.now) }
            .onChange(of: scenePhase) { _, phase in if phase == .active, followNow { date = ScreenshotSupport.now } }
            .sheet(isPresented: $pickDay) { dayPicker }
        }
    }

    private var revierMenu: some View {
        Menu {
            ForEach(reviere) { r in
                Button { revierRaw = r.id.uuidString } label: {
                    if r.id == revier?.id { Label(r.name, systemImage: "checkmark") } else { Text(r.name) }
                }
            }
        } label: {
            Label(revier?.name ?? T("me.reviere"), systemImage: "map").labelStyle(.titleOnly)
        }
    }

    private var dayPicker: some View {
        NavigationStack {
            ScrollView {
                DatePicker(T("sit.day.pick"), selection: $date, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .padding()
            }
            .navigationTitle(T("sit.day.pick"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !isToday {
                    ToolbarItem(placement: .cancellationAction) { Button(T("sit.day.today")) { date = ScreenshotSupport.now; pickDay = false } }
                }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { pickDay = false } }
            }
        }
        .presentationDetents([.large])
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("sit.footer.short")).font(JKFont.note).foregroundStyle(Color.readableSecondary)
                .fixedSize(horizontal: false, vertical: true)
            NavigationLink { AboutView() } label: {
                Text(T("about.title")).font(JKFont.note).underline().foregroundStyle(Color.primary)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    /// Anteil des Büchsenlichts, der heute noch bleibt (für den Bogen um die Scheibe).
    private var lightLeft: Double {
        guard let day, let dawn = day.civilDawn, let dusk = day.civilDusk, dusk > dawn else { return 0 }
        guard isToday else { return 1 }
        return min(max(dusk.timeIntervalSince(date) / dusk.timeIntervalSince(dawn), 0), 1)
    }

    private var lightStatus: Astro.LightStatus? {
        isToday ? place.flatMap { Astro.light(date, lat: $0.lat, lon: $0.lon) } : day?.civilDusk.map { Astro.LightStatus.until($0) }
    }

    // MARK: Windscheibe des besten Sitzes

    private var bestSeatDial: some View {
        let best = SeatRanking.best(seats, wind: dir)
        return VStack(spacing: 14) {
            ZStack {
                Circle().stroke(AppRecipe.hairline, lineWidth: 6).frame(width: 220, height: 220)
                Circle().trim(from: 0, to: lightLeft)
                    .stroke(AppRecipe.light, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 220, height: 220)
                WindCompass(good: best?.goodWinds ?? [], wind: dir, size: 196)
            }
            .accessibilityHidden(true)
            .padding(.top, 8)
            VStack(spacing: 4) {
                if let best {
                    let fit = best.fit(dir)
                    Text(T("sit.best")).font(JKFont.sub).foregroundStyle(Color.readableSecondary)
                    Text(best.name).font(JKFont.heading(30))
                    if let symbol = fit.symbol {
                        Label(fit.title, systemImage: symbol).font(JKFont.bodyStrong).foregroundStyle(AppRecipe.color(fit))
                    }
                } else {
                    Text(noBestText).font(JKFont.heading(24))
                }
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            if dir == nil, isToday {
                Button(T("wind.choose")) { showWind = true }.buttonStyle(.jkPrimary)
            }
            // Der gelbe Bogen braucht eine Erklärung; ohne Bogen auch keine.
            if isToday, lightLeft > 0 {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Circle().fill(AppRecipe.light).frame(width: 8, height: 8).accessibilityHidden(true)
                    Text(T("sit.lightRing"))
                }
                .font(JKFont.note).foregroundStyle(Color.readableSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .jkCard()
    }

    /// Warum kein Sitz vorn steht: Wind fehlt, Windrichtungen fehlen oder es passt wirklich keiner.
    private var noBestText: String {
        if dir == nil { return isToday ? T("sit.reason.noWind") : T("sit.wind.unknownDay") }
        if seats.allSatisfy({ $0.goodWinds.isEmpty }) { return T("sit.reason.noWinds") }
        return isToday ? T("map.fitNone") : T("sit.fitNone.day")
    }

    // MARK: Kopf: Wind und Büchsenlicht als zwei große Angaben

    private var headline: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        return VStack(alignment: .leading, spacing: 0) {
            layout {
                Button { showWind = true } label: { windFigure }
                    .buttonStyle(.plain)
                    // Kein `disabled`: das würde die Vorhersage blass zeichnen.
                    .allowsHitTesting(isToday)
                    .accessibilityRemoveTraits(isToday ? [] : .isButton)
                Rectangle().fill(AppRecipe.hairline)
                    .frame(width: stacked ? nil : 1, height: stacked ? 1 : nil)
                    .padding(.vertical, stacked ? 0 : 12)
                    .accessibilityHidden(true)
                lightFigure
            }
            .fixedSize(horizontal: false, vertical: true)
            if showsAppleWind {
                WeatherCredit().padding(.horizontal, 12).padding(.bottom, 10)
            }
        }
        .jkCard()
    }

    /// Steht hier gerade ein Wert von Apple Wetter? Dann gehört der Hinweis dazu.
    private var showsAppleWind: Bool {
        guard shown != nil else { return false }
        return isToday ? (wind.fromForecast || duskWind != nil) : true
    }

    /// Heute, noch vor Lichtende: Apple-Vorhersage für das Lichtende, wenn sie sich von jetzt unterscheidet.
    private var duskWind: WindStore.HourWind? {
        guard isToday, wind.fromForecast, let dusk = day?.civilDusk, dusk.timeIntervalSince(date) > 3600,
              let later = wind.forecast(at: dusk), later.direction != dir else { return nil }
        return later
    }

    private var windFigure: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(isToday ? T("sit.windNow") : T("sit.windAtDusk")).font(JKFont.note).foregroundStyle(Color.readableSecondary)
            if let shown {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(WindText.short(shown.direction, shown.strength)).font(JKFont.display(36))
                        .lineLimit(1).minimumScaleFactor(0.6)
                    Image(systemName: "location.north.fill")
                        .rotationEffect(.degrees(shown.direction.scentDegrees))
                        .accessibilityHidden(true)
                }
            } else {
                Text(isToday ? T("wind.choose") : T("sit.wind.unknownDay")).font(JKFont.heading(20))
            }
            Text(windNote).font(JKFont.note).foregroundStyle(Color.readableSecondary)
            if let duskWind {
                Text(T("sit.windLater", WindText.short(duskWind.direction, duskWind.strength))).font(JKFont.note)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
        .padding(12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var lightFigure: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(lightTitle).font(JKFont.note).foregroundStyle(Color.readableSecondary)
            Text(lightTime?.clock ?? "–").font(JKFont.display(36)).monospacedDigit().minimumScaleFactor(0.6).lineLimit(1)
            Text(lightNote).font(JKFont.note).foregroundStyle(Color.readableSecondary)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
        .padding(12)
        .accessibilityElement(children: .combine)
    }

    private var lightTitle: String {
        switch lightStatus {
        case .some(.before): return T("sit.lightFrom")
        case .some(.over): return T("sit.lightAgain")
        default: return T("sit.lightUntil")
        }
    }

    private var lightTime: Date? {
        switch lightStatus {
        case .some(.before(let d)), .some(.until(let d)): return d
        case .some(.over(let next)): return next
        case .none: return nil
        }
    }

    private var lightNote: String {
        if isToday, case .some(.until(let dusk)) = lightStatus { return T("sit.remaining", dusk.timeIntervalSince(date).hoursMinutes) }
        return T("sit.guide")
    }

    /// Herkunft und Uhrzeit des Windes (P1/P4).
    private var windNote: String {
        guard let shown else { return isToday ? T("sit.wind.manual") : T("sit.wind.unknownDay.note") }
        if !isToday { return T("wind.forecastHour", shown.date.clock) }
        return wind.updatedAt.map { T(wind.fromForecast ? "wind.asOf.apple" : "wind.asOf.hand", $0.clock) } ?? T("sit.wind.manual")
    }

    // MARK: Licht

    @ViewBuilder private var lightCard: some View {
        if let day {
            VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                Text(T("sit.light")).font(JKFont.note).foregroundStyle(Color.readableSecondary)
                if let dawn = day.civilDawn, let dusk = day.civilDusk {
                    Text("\(dawn.clock) – \(dusk.clock)").font(JKFont.heading(20)).monospacedDigit()
                } else {
                    Text(T("sit.noLight")).font(JKFont.bodyStrong)
                }
                SunArc(day: day, now: date)
                    .frame(height: 84)
                    .accessibilityHidden(true)
                FactRow(facts: [(T("sit.sunrise"), day.sunrise?.clock), (T("sit.sunset"), day.sunset?.clock), (T("sit.night"), day.nightStarts?.clock)])
            }
            .padding(PremiumMetrics.outer)
            .jkCard()
        }
    }

    // MARK: Mond

    @ViewBuilder private var moonTile: some View {
        if let place {
            let moon = Astro.moon(date)
            let times = Astro.moonTimes(date, lat: place.lat, lon: place.lon)
            VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                HStack(spacing: 14) {
                    MoonDisc(moon: moon).frame(width: 44, height: 44).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T(moon.phaseKey)).font(JKFont.heading(20))
                        Text(T("sit.moonLit", Int((moon.illumination * 100).rounded()))).font(JKFont.note).foregroundStyle(Color.readableSecondary)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                FactRow(facts: [(T("sit.moonrise"), times.rise?.clock), (T("sit.moonset"), times.set?.clock)])
            }
            .padding(PremiumMetrics.outer)
            .frame(maxWidth: .infinity, alignment: .leading)
            .jkCard()
        }
    }

    // MARK: Sitze

    private var seatSection: some View {
        let best = SeatRanking.best(seats, wind: dir)
        // Der beste Sitz steht schon groß in der Scheibe; hier die übrigen.
        let others = seats.filter { $0.id != best?.id }
        return VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            if seats.isEmpty {
                JKHint(title: T("sit.noSeats.title"), message: T("sit.noSeats.message"))
            } else if !others.isEmpty {
                Text(T(best == nil ? "sit.seats" : "sit.which")).font(JKFont.heading(22)).accessibilityAddTraits(.isHeader)
                VStack(spacing: 0) {
                    ForEach(others) { f in
                        SeatRow(seat: f, wind: dir, reason: reason(f))
                        if f.id != others.last?.id { Divider().padding(.leading, 80) }
                    }
                }
                .jkCard()
            }
        }
    }

    private func reason(_ f: Facility) -> String {
        let good = orList(f.goodWinds.map(\.title))
        if f.goodWinds.isEmpty { return T("sit.reason.noWinds") }
        guard let w = dir else { return T("seat.goodWinds", good) }
        switch f.fit(w) {
        case .good: return T("sit.reason.good", w.title, good)
        case .borderline: return T("sit.reason.borderline", good)
        case .bad: return T("sit.reason.bad", WindDir.nearest(w.scentDegrees).title, good)
        case .unknown: return T("seat.goodWinds", good)
        }
    }

    /// Strecke je Sitz – mit Premium.
    private var perSeatSection: some View {
        let counts = Tally.perFacility(harvests.map(\.facilityID))
        let rows = seats.map { SeatCount(seat: $0, count: counts[$0.id] ?? 0) }.filter { $0.count > 0 }.sorted { $0.count > $1.count }
        let maxCount = rows.first?.count ?? 1
        return VStack(alignment: .leading, spacing: 14) {
            Text(T("sit.perSeat")).font(JKFont.heading(22)).accessibilityAddTraits(.isHeader)
            if core.purchases.hasAccess {
                if rows.isEmpty {
                    Text(T("sit.perSeat.empty")).font(JKFont.sub).foregroundStyle(Color.readableSecondary)
                }
                ForEach(rows) { row in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(row.seat.name)
                            Spacer()
                            Text("\(row.count)").monospacedDigit()
                        }
                        .font(JKFont.bodyStrong)
                        GeometryReader { g in
                            Capsule().fill(AppRecipe.signal).frame(width: max(8, g.size.width * CGFloat(row.count) / CGFloat(maxCount)))
                        }
                        .frame(height: 8)
                        .accessibilityHidden(true)
                    }
                    .accessibilityElement(children: .combine)
                }
            } else {
                Button { core.isPaywallPresented = true } label: {
                    Label(T("sit.perSeat.locked"), systemImage: "lock").font(JKFont.bodyStrong)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .overlay(Capsule().strokeBorder(AppRecipe.chipLine, lineWidth: 1))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Ein Sitz in der Liste: kleine Windscheibe, Name, Urteil und Begründung.
private struct SeatRow: View {
    let seat: Facility
    let wind: WindDir?
    let reason: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let fit = seat.fit(wind)
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        HStack(alignment: .top, spacing: 14) {
            WindCompass(good: seat.goodWinds, wind: wind, size: 52)
            VStack(alignment: .leading, spacing: 4) {
                layout {
                    Text(seat.name).font(JKFont.heading(20))
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                    if fit != .unknown {
                        Text(fit.title).font(JKFont.bodyStrong).foregroundStyle(AppRecipe.color(fit))
                    }
                }
                Text(reason).font(JKFont.sub).foregroundStyle(Color.readableSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Zwei bis drei Uhrzeiten nebeneinander, bei sehr großer Schrift als Zeilen.
private struct FactRow: View {
    let facts: [(title: String, value: String?)]
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        layout {
            ForEach(Array(facts.enumerated()), id: \.offset) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.element.value ?? "–").font(JKFont.bodyStrong).monospacedDigit()
                    Text(item.element.title).font(JKFont.note).foregroundStyle(Color.readableSecondary)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
    }
}

/// Der Mond, wie er am Himmel steht (Nordhalbkugel: zunehmend rechts hell), mit dem richtigen beleuchteten Anteil.
struct MoonDisc: View {
    let moon: Astro.Moon

    var body: some View {
        Canvas { ctx, size in
            let r = min(size.width, size.height) / 2 - 1
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            let disc = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
            ctx.fill(disc, with: .color(Color(red: 0x3A / 255, green: 0x3D / 255, blue: 0x45 / 255)))
            // Licht-Schatten-Grenze als halbe Ellipse: Breite von +r (Neumond) bis −r (Vollmond).
            let side: CGFloat = moon.waxing ? 1 : -1
            let edge = r * CGFloat(1 - 2 * moon.illumination)
            var lit = Path()
            let steps = 40
            for i in 0...steps {
                let a = Double(i) / Double(steps) * .pi - .pi / 2
                let p = CGPoint(x: c.x + side * r * CGFloat(cos(a)), y: c.y + r * CGFloat(sin(a)))
                if i == 0 { lit.move(to: p) } else { lit.addLine(to: p) }
            }
            for i in 0...steps {
                let a = .pi / 2 - Double(i) / Double(steps) * .pi
                lit.addLine(to: CGPoint(x: c.x + side * edge * CGFloat(cos(a)), y: c.y + r * CGFloat(sin(a))))
            }
            lit.closeSubpath()
            ctx.fill(lit, with: .color(Color(red: 0xF4 / 255, green: 0xF1 / 255, blue: 0xE4 / 255)))
            ctx.stroke(disc, with: .color(AppRecipe.chipLine), lineWidth: 1)
        }
    }
}

/// Sonnenbogen vom Aufgang bis zum Untergang; die helle Fläche reicht von Dämmerungsbeginn bis -ende.
struct SunArc: View {
    let day: Astro.Day
    let now: Date

    var body: some View {
        Canvas { ctx, size in
            guard let rise = day.sunrise, let set = day.sunset, let dawn = day.civilDawn, let dusk = day.civilDusk else { return }
            let start = dawn.timeIntervalSince1970, end = dusk.timeIntervalSince1970
            func x(_ d: Date) -> CGFloat { CGFloat((d.timeIntervalSince1970 - start) / (end - start)) * size.width }
            let base = size.height - 6
            var horizon = Path()
            horizon.move(to: CGPoint(x: 0, y: base))
            horizon.addLine(to: CGPoint(x: size.width, y: base))
            ctx.stroke(horizon, with: .color(.secondary.opacity(0.4)), lineWidth: 1)
            var arc = Path()
            let x0 = x(rise), x1 = x(set)
            arc.move(to: CGPoint(x: x0, y: base))
            arc.addQuadCurve(to: CGPoint(x: x1, y: base), control: CGPoint(x: (x0 + x1) / 2, y: -size.height * 0.6))
            ctx.stroke(arc, with: .color(AppRecipe.borderline), lineWidth: 3)
            var twilight = Path()
            twilight.addRoundedRect(in: CGRect(x: 0, y: base - 3, width: size.width, height: 6), cornerSize: CGSize(width: 3, height: 3))
            ctx.fill(twilight, with: .color(AppRecipe.ink.opacity(0.35)))
            let t = min(max(now.timeIntervalSince1970, start), end)
            let tx = CGFloat((t - start) / (end - start)) * size.width
            let p = (tx - x0) / max(x1 - x0, 1)
            let ty: CGFloat = (p >= 0 && p <= 1) ? base - 4 * p * (1 - p) * (base + size.height * 0.6) / 2 : base
            ctx.fill(Path(ellipseIn: CGRect(x: tx - 7, y: ty - 7, width: 14, height: 14)), with: .color(AppRecipe.borderline))
        }
    }
}

struct SeatCount: Identifiable {
    var seat: Facility
    var count: Int
    var id: UUID { seat.id }
}

extension TimeInterval {
    /// Restzeit „2 h 18 min“ in der gewählten App-Sprache.
    var hoursMinutes: String {
        Duration.seconds(self).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated).locale(LanguageChoice.locale))
    }
}
