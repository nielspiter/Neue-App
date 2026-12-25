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

/// Ansitz: die Sitzscheibe mit dem Stück Revier rund um den besten Sitz, darunter Name und Wind, dann der Tag als Lichtband,
/// die übrigen Sitze und der Mond. Eine Seite ohne Kästen: Linien trennen, was nicht zusammengehört.
struct SitView: View {
    @Environment(WindStore.self) private var wind
    @Environment(LocationProvider.self) private var location
    @Environment(CoreServices.self) private var core
    @Environment(MapFocus.self) private var focus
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
                VStack(alignment: .leading, spacing: 0) {
                    if seats.isEmpty { noSeats } else { bestSeat }
                    windRow
                    lightPart
                    seatSection
                    moonPart
                    perSeatSection
                    footer
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(AppRecipe.page.ignoresSafeArea())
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
                        .font(JKFont.bodyStrong)
                        .frame(minHeight: 44)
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
            line.padding(.top, 28).padding(.bottom, 16)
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

    private var lightStatus: Astro.LightStatus? {
        isToday ? place.flatMap { Astro.light(date, lat: $0.lat, lon: $0.lon) } : day?.civilDusk.map { Astro.LightStatus.until($0) }
    }

    private var line: some View { Rectangle().fill(AppRecipe.hairline).frame(height: 1) }

    // MARK: Der beste Sitz

    private var bestSeat: some View {
        let best = SeatRanking.best(seats, wind: dir)
        let fit = best?.fit(dir) ?? .unknown
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return VStack(alignment: .leading, spacing: 4) {
            Button { showWind = true } label: { dial(best, size: big ? 250 : 330) }
                .buttonStyle(.plain)
                .allowsHitTesting(isToday)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                if let best {
                    Text(T("sit.best")).font(JKFont.sub).foregroundStyle(Color.readableSecondary)
                    layout {
                        Text(best.name).font(JKFont.heading(34)).foregroundStyle(AppRecipe.ink)
                        if !big { Spacer(minLength: 0) }
                        Text(fit.title).font(JKFont.heading(20)).foregroundStyle(AppRecipe.color(fit))
                    }
                    // Der Wind selbst steht schon an der Scheibe und in der Zeile darunter.
                    Text(fit == .good ? T("seat.goodWinds", orList(best.goodWinds.map(\.title))) : reason(best)).font(JKFont.body).foregroundStyle(Color.readableSecondary)
                } else {
                    Text(noBestText).font(JKFont.heading(30)).foregroundStyle(AppRecipe.ink)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            if dir == nil, isToday {
                Button(T("wind.choose")) { showWind = true }.buttonStyle(.jkPrimary).padding(.top, 16)
            }
        }
    }

    /// Mit bestem Sitz die Scheibe um ihn herum; passt keiner, das ganze Revier mit allen Zeichen.
    @ViewBuilder private func dial(_ best: Facility?, size: CGFloat) -> some View {
        if let best {
            WindCompass(good: best.goodWinds, wind: dir, size: size, rim: true, strength: shown?.strength,
                        boundary: revier?.boundary ?? [], center: best.coord,
                        others: seats.filter { $0.id != best.id }.map { RevierPicture.Seat($0) })
                .frame(maxWidth: .infinity)
                .padding(.vertical, -10)
        } else {
            RevierPicture(boundary: revier?.boundary ?? seats.map(\.coord), seats: seats.map { RevierPicture.Seat($0) }, wind: dir,
                          showsNames: true, markRadius: 13, padding: 34)
                .frame(height: size - 30)
                .padding(.horizontal, -20)
                .padding(.bottom, 16)
        }
    }

    /// Noch kein Sitz: das Revier ohne Zeichen, dazu der nächste Schritt.
    private var noSeats: some View {
        VStack(alignment: .leading, spacing: 8) {
            RevierPicture(boundary: revier?.boundary ?? RevierPicture.sampleBoundary, wind: dir, isPlaceholder: revier == nil)
                .frame(height: 240)
                .padding(.horizontal, -20)
                .padding(.bottom, 10)
            Text(T("sit.noSeats.title")).font(JKFont.heading(30)).foregroundStyle(AppRecipe.ink)
            Text(T("sit.noSeats.message")).font(JKFont.body).foregroundStyle(Color.readableSecondary)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Warum kein Sitz vorn steht: Wind fehlt, Windrichtungen fehlen oder es passt wirklich keiner.
    private var noBestText: String {
        if dir == nil { return isToday ? T("sit.reason.noWind") : T("sit.wind.unknownDay") }
        if seats.allSatisfy({ $0.goodWinds.isEmpty }) { return T("sit.reason.noWinds") }
        return isToday ? T("map.fitNone") : T("sit.fitNone.day")
    }

    // MARK: Wind

    /// Wert, Herkunft und Uhrzeit des Windes; heute zum Ändern antippbar.
    @ViewBuilder private var windRow: some View {
        if dir != nil || !isToday || seats.isEmpty {
            line.padding(.top, 20)
            Button { showWind = true } label: {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(windTitle).font(JKFont.heading(20)).foregroundStyle(AppRecipe.ink)
                        Text(windNote).font(JKFont.sub).monospacedDigit().foregroundStyle(Color.readableSecondary)
                        if let duskWind {
                            Text(T("sit.windLater", WindText.short(duskWind.direction, duskWind.strength))).font(JKFont.sub).foregroundStyle(AppRecipe.ink)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    if isToday {
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Color.readableSecondary)
                    }
                }
                .padding(.vertical, 14)
                .frame(minHeight: 64)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // Kein `disabled`: das würde die Vorhersage blass zeichnen.
            .allowsHitTesting(isToday)
            .accessibilityElement(children: .combine)
            .accessibilityRemoveTraits(isToday ? [] : .isButton)
            if showsAppleWind { WeatherCredit().padding(.bottom, 14) }
        }
    }

    private var windTitle: String {
        guard let shown else { return isToday ? T("wind.choose") : T("sit.wind.unknownDay") }
        let value = WindText.short(shown.direction, shown.strength)
        return isToday ? T("map.wind", value) : T("sit.windAtDusk") + " " + value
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
        // „Richtwert“ steht immer dabei: gerechnet, nicht gemessen.
        guard isToday, case .some(.until(let dusk)) = lightStatus else { return T("sit.guide") }
        return T("sit.remaining", dusk.timeIntervalSince(date).hoursMinutes) + " · " + T("sit.guide")
    }

    /// Herkunft und Uhrzeit des Windes (P1/P4).
    private var windNote: String {
        guard let shown else { return isToday ? T("sit.wind.manual") : T("sit.wind.unknownDay.note") }
        if !isToday { return T("wind.forecastHour", shown.date.clock) }
        return wind.updatedAt.map { T(wind.fromForecast ? "wind.asOf.apple" : "wind.asOf.hand", $0.clock) } ?? T("sit.wind.manual")
    }

    // MARK: Licht

    @ViewBuilder private var lightPart: some View {
        line
        if let day {
            VStack(alignment: .leading, spacing: 4) {
                if let lightTime {
                    Text(lightTitle + "\u{00A0}" + lightTime.clock).font(JKFont.heading(24)).monospacedDigit().foregroundStyle(AppRecipe.ink)
                    Text(lightNote).font(JKFont.sub).monospacedDigit().foregroundStyle(Color.readableSecondary)
                    DaylightBand(day: day, now: isToday ? date : nil).padding(.vertical, 10)
                } else {
                    Text(T(day.civilDusk == nil ? "sit.noLight" : "light.over")).font(JKFont.heading(24)).foregroundStyle(AppRecipe.ink)
                }
                FactRow(facts: [(T("sit.sunrise"), day.sunrise?.clock), (T("sit.sunset"), day.sunset?.clock), (T("sit.night"), day.nightStarts?.clock)])
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 18)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("sit.noPlace.title")).font(JKFont.heading(22)).foregroundStyle(AppRecipe.ink)
                Text(T("sit.noPlace.message")).font(JKFont.sub).foregroundStyle(Color.readableSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 18)
        }
    }

    // MARK: Mond

    @ViewBuilder private var moonPart: some View {
        if let place {
            let moon = Astro.moon(date)
            let times = Astro.moonTimes(date, lat: place.lat, lon: place.lon)
            VStack(alignment: .leading, spacing: 14) {
                line
                HStack(spacing: 16) {
                    MoonDisc(moon: moon).frame(width: 56, height: 56).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T(moon.phaseKey)).font(JKFont.heading(20)).foregroundStyle(AppRecipe.ink)
                        Text(T("sit.moonLit", Int((moon.illumination * 100).rounded()))).font(JKFont.sub).foregroundStyle(Color.readableSecondary)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                FactRow(facts: [(T("sit.moonrise"), times.rise?.clock), (T("sit.moonset"), times.set?.clock)])
            }
            .padding(.top, 22)
        }
    }

    // MARK: Sitze

    private var seatSection: some View {
        let best = SeatRanking.best(seats, wind: dir)
        // Der beste Sitz steht schon groß in der Scheibe; hier die übrigen.
        let others = seats.filter { $0.id != best?.id }
        return VStack(alignment: .leading, spacing: 0) {
            if !others.isEmpty {
                line
                Text(T(best == nil ? "sit.seats" : "sit.which")).font(JKFont.heading(22)).foregroundStyle(AppRecipe.ink)
                    .padding(.top, 20).padding(.bottom, 4)
                    .accessibilityAddTraits(.isHeader)
                ForEach(others) { f in
                    SeatRow(seat: f, wind: dir, reason: reason(f))
                    if f.id != others.last?.id { line.padding(.leading, 74) }
                }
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
            line.padding(.bottom, 6)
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
                            Capsule().fill(AppRecipe.ink).frame(width: max(8, g.size.width * CGFloat(row.count) / CGFloat(maxCount)))
                        }
                        .frame(height: 8)
                        .accessibilityHidden(true)
                    }
                    .accessibilityElement(children: .combine)
                }
            } else {
                Button { focus.showsPremium = true } label: {
                    Text(T("sit.perSeat.locked")).frame(maxWidth: .infinity)
                }
                .buttonStyle(.jkOutline)
            }
        }
        .padding(.top, 22)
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
        HStack(alignment: .center, spacing: 16) {
            WindCompass(good: seat.goodWinds, wind: wind, size: 58).accessibilityHidden(true)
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
        .padding(.vertical, 14)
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
