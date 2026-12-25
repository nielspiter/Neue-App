import SwiftUI
import SwiftData
import PhotoCore

/// Ansitz: die Rose um den besten Sitz, darunter Name, Wind und Büchsenlicht, dann alle übrigen Sitze. Weiter unten Sonne, Mond und Strecke je Sitz.
/// Eine Seite ohne Kästen: Linien trennen, was nicht zusammengehört.
struct SitView: View {
    @Environment(WindStore.self) private var wind
    @Environment(LocationProvider.self) private var location
    @Environment(CoreServices.self) private var core
    @Environment(MapFocus.self) private var focus
    @Environment(SittingLog.self) private var sittings
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query private var harvests: [Harvest]
    @AppStorage("map.revier") private var revierRaw = ""
    @State private var date = ScreenshotSupport.now
    /// Heute gewählt: die Uhr läuft mit (Restzeit zählt herunter, nach Mitternacht der neue Tag).
    @State private var followNow = true
    @State private var showWind = false
    @State private var pickDay = false
    @State private var showAbout = false
    @State private var editingSitting: Sitting?
    @Environment(\.scenePhase) private var scenePhase

    private var big: Bool { typeSize.isAccessibilitySize }
    private var revier: Revier? { reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first }
    /// Ort für Licht und Mond: gewähltes Revier, sonst eigener Standort. Ohne Ort kein erfundener Ort.
    private var place: Coord? { revier?.center ?? location.last }
    private var day: Astro.Day? { place.map { Astro.day(date, lat: $0.lat, lon: $0.lon) } }
    private var isToday: Bool { Calendar.current.isDate(date, inSameDayAs: ScreenshotSupport.now) }

    /// Heute: Wind von jetzt bis zum Lichtende. An anderen Tagen nur der Apple-Stundenwert zum Lichtende, nie der heutige Handwert.
    private var timeline: WindTimeline {
        if isToday { return wind.timeline(now: date, dusk: day?.civilDusk) }
        guard let h = wind.wind(at: day?.civilDusk ?? date, now: ScreenshotSupport.now) else { return WindTimeline() }
        return WindTimeline(slots: [WindSlot(date: h.date, isNow: false, direction: h.direction, strength: h.strength)], lightEnd: nil)
    }

    /// Nur Sitze des gewählten Reviers: Wind und Licht oben gelten für dieses.
    private var seats: [Facility] {
        SeatRanking.sorted(facilities.filter { $0.kind.isSeat && $0.belongs(to: revier, known: reviere) }, wind: timeline.now?.direction)
    }

    var body: some View {
        // Einmal je Zeichnung gerechnet und weitergereicht.
        let timeline = self.timeline, seats = self.seats
        let best = SeatRanking.best(seats, timeline: timeline, near: location.last)
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageHead(title: T("sit.title")) {
                        if reviere.count > 1 { revierMenu }
                        dayButton
                    }
                    if let running = sittings.running {
                        RunningSittingRow(sitting: running) { open(running) }
                            .background(AppRecipe.soft, in: RoundedRectangle(cornerRadius: 23, style: .continuous))
                            .padding(.top, 8)
                    }
                    if seats.isEmpty { noSeats } else { choice(best, seats, timeline) }
                    lightPart
                    seatRows(seats.filter { $0.id != best?.id }, timeline)
                    sunPart
                    moonPart
                    perSeatSection(seats)
                    footer
                }
                .padding(.horizontal, 20)
                .padding(.bottom, TabStrip.reserve)
            }
            .jkCoversStatusBar()
            .background(AppRecipe.page.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(isPresented: $showWind) { WindPicker().presentationDetents([.large]) }
        .sheet(isPresented: $pickDay) { dayPicker }
        .sheet(item: $editingSitting) { item in
            SittingSheet(sitting: item) { sittings.correct(item.id, start: $0, end: $1) } onDelete: { sittings.remove(item.id) }
        }
        .sheet(isPresented: $showAbout) {
            NavigationStack {
                AboutView().toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { showAbout = false } } }
            }
            .tint(AppRecipe.ink)
        }
        .task {
            while !Task.isCancelled {
                // Ein vorab gewählter Tag, der inzwischen heute ist, läuft ebenfalls mit.
                if followNow || Calendar.current.isDate(date, inSameDayAs: ScreenshotSupport.now) {
                    followNow = true
                    date = ScreenshotSupport.now
                }
                try? await Task.sleep(for: .seconds(60))
            }
        }
        .onChange(of: date) { _, d in followNow = Calendar.current.isDate(d, inSameDayAs: ScreenshotSupport.now) }
        .onChange(of: scenePhase) { _, phase in if phase == .active, followNow { date = ScreenshotSupport.now } }
    }

    /// Zum Sitz auf der Karte. Wurde er inzwischen gelöscht, lässt sich der Ansitz hier beenden.
    private func open(_ running: Sitting) {
        guard facilities.contains(where: { $0.id == running.seatID }) else { editingSitting = running; return }
        focus.seatID = running.seatID
        focus.tab = "map"
    }

    // MARK: Kopf

    private var dayButton: some View {
        Button { pickDay = true } label: {
            HStack(spacing: 6) {
                Text(isToday ? T("sit.day.today") : date.shortDay).jk(16)
                Image(systemName: "chevron.down").jk(12, .semibold)
            }
            .foregroundStyle(AppRecipe.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("sit.day.pick"))
    }

    private var revierMenu: some View {
        Menu {
            ForEach(reviere) { r in
                Button { revierRaw = r.id.uuidString } label: {
                    if r.id == revier?.id { Label(r.name, systemImage: "checkmark") } else { Text(r.name) }
                }
            }
        } label: {
            Text(revier?.name ?? T("me.reviere")).jk(16).lineLimit(1).foregroundStyle(AppRecipe.muted).frame(minHeight: 44).contentShape(Rectangle())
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
        .tint(AppRecipe.ink)
        .presentationDetents([.large])
        .presentationBackground(AppRecipe.page)
    }

    // MARK: Beste Wahl

    @ViewBuilder private func choice(_ best: Facility?, _ seats: [Facility], _ timeline: WindTimeline) -> some View {
        let slot = timeline.now
        if let best, let slot {
            let outlook = timeline.outlook(good: best.goodWinds)
            Button { focus.seatID = best.id; focus.tab = "map" } label: { rose(best, slot) }
                .buttonStyle(.plain)
                .allowsHitTesting(isToday)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                if !big {
                    Text(T(!isToday ? "sit.best" : timeline.hasForecast ? "sit.best.today" : "sit.best.now")).jk(13, .medium).foregroundStyle(AppRecipe.muted)
                }
                let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
                layout {
                    Text(best.name).jk(26, .semibold).foregroundStyle(AppRecipe.ink)
                    if !big { Spacer(minLength: 0) }
                    // Groß geschrieben „passt bis 16:59“, sonst reicht „bis 16:59“ neben dem Haken.
                    FitLabel(fit: .good, text: big ? SeatText.state(outlook) : SeatText.until(outlook).map { T("fit.until", $0) } ?? outlook.fit.title, size: big ? 20 : 17)
                        .accessibilityLabel(SeatText.state(outlook))
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            windLine(timeline)
        } else if let slot {
            RevierCutout(boundary: revier?.boundary ?? [], seats: seats.map { SeatMark($0) }, wind: slot.direction, strength: slot.strength)
                .frame(width: 226, height: 232)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            if revier != nil { MapCredit() }
            let message = NoSeat(seats: seats, timeline: timeline)
            Text(isToday || seats.allSatisfy { $0.goodWinds.isEmpty } ? message.title : T("sit.fitNone.day"))
                .jk(26, .semibold).foregroundStyle(AppRecipe.ink).fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            if let detail = message.detail { Text(detail).jk(16).foregroundStyle(AppRecipe.muted) }
            windLine(timeline)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text(isToday ? T("sit.reason.noWind") : T("sit.wind.unknownDay")).jk(26, .semibold).foregroundStyle(AppRecipe.ink)
                Text(isToday ? T(wind.forecastFailed ? "wind.unavailable" : "sit.wind.why") : T("sit.wind.unknownDay.note")).jk(16).foregroundStyle(AppRecipe.muted)
                if isToday { Button(T("wind.choose")) { showWind = true }.buttonStyle(.jkPrimary).padding(.top, 14) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 14)
        }
    }

    private func rose(_ best: Facility, _ slot: WindSlot) -> some View {
        VStack(spacing: 0) {
            ZStack {
                SeatLens(center: best.coord, boundary: revier?.boundary ?? [], radius: 84, reach: 690,
                         plumes: [(bearing: slot.direction.scentDegrees, color: AppRecipe.flagGood)], plumeMeters: ScentFlag.length(slot.strength), fit: .good)
                WindRing(good: best.goodWinds, wind: slot.direction, radius: 96, labels: big ? .four : .all, labelSize: big ? 22 : 15)
            }
            .frame(height: big ? 290 : 262)
            .frame(maxWidth: .infinity)
            // Unter der Rose, nicht auf ihren Buchstaben.
            MapCredit().frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.bottom, 8)
    }

    /// „Wind SW 3 Bft, ab 16 Uhr W 4 Bft“, darunter Herkunft und Uhrzeit. Heute zum Ändern antippbar.
    private func windLine(_ timeline: WindTimeline) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { showWind = true } label: {
                Text(windText(timeline)).jk(big ? 17 : 15).foregroundStyle(AppRecipe.muted)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .allowsHitTesting(isToday)
            .accessibilityRemoveTraits(isToday ? [] : .isButton)
            .accessibilityHint(isToday ? T("wind.choose") : "")
            // Apples Hinweis steht beim Windwert, nicht erst am Ende der Seite.
            if showsAppleWind { WeatherCredit() }
            JKLine().padding(.top, 8)
        }
    }

    private func windText(_ timeline: WindTimeline) -> String {
        guard let slot = timeline.now else { return "" }
        let value = SeatText.wind(slot.direction, slot.strength)
        if !isToday { return T("sit.windAtDusk") + " " + value }
        if let turn = timeline.turn { return T("sit.windTurns", value, SeatText.hour(turn.date), SeatText.wind(turn.direction, turn.strength)) }
        return T("map.wind", value)
    }

    /// Noch kein Sitz: der nächste Schritt.
    private var noSeats: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("sit.noSeats.title")).jk(26, .semibold).foregroundStyle(AppRecipe.ink)
            Text(T("sit.noSeats.message")).jk(16).foregroundStyle(AppRecipe.muted)
            JKLine().padding(.top, 16)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 14)
    }

    // MARK: Licht

    private var lightStatus: Astro.LightStatus? {
        isToday ? place.flatMap { Astro.light(date, lat: $0.lat, lon: $0.lon) } : day?.civilDusk.map { Astro.LightStatus.until($0) }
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

    /// „noch 7 Std. 18 Min.“, nur solange heute Licht ist.
    private var remaining: String? {
        guard isToday, case .some(.until(let dusk)) = lightStatus else { return nil }
        return T("sit.remaining", dusk.timeIntervalSince(date).hoursMinutes)
    }

    @ViewBuilder private var lightPart: some View {
        if let day {
            VStack(alignment: .leading, spacing: 0) {
                if let lightTime {
                    Text(lightTitle).jk(15).foregroundStyle(AppRecipe.muted)
                    let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .lastTextBaseline, spacing: 12))
                    layout {
                        Text(lightTime.clock).jk(52, .light).monospacedDigit().foregroundStyle(AppRecipe.ink).lineLimit(1).fixedSize()
                        if !big { Spacer(minLength: 0) }
                        // „Richtwert“ steht immer dabei: gerechnet, nicht gemessen.
                        VStack(alignment: big ? .leading : .trailing, spacing: 1) {
                            if let remaining { Text(remaining) }
                            Text(T("sit.guide"))
                        }
                        .jk(15).foregroundStyle(AppRecipe.muted)
                    }
                    if !big { DaylightBand(day: day, now: isToday ? date : nil).padding(.top, 4) }
                } else {
                    Text(T(day.civilDusk == nil ? "sit.noLight" : "light.over")).jk(20, .semibold).foregroundStyle(AppRecipe.ink)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 14)
            .padding(.bottom, 12)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("sit.noPlace.title")).jk(20, .semibold).foregroundStyle(AppRecipe.ink)
                Text(T("sit.noPlace.message")).jk(15).foregroundStyle(AppRecipe.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 16)
        }
        JKLine()
    }

    // MARK: Übrige Sitze

    private func seatRows(_ others: [Facility], _ timeline: WindTimeline) -> some View {
        ForEach(others) { f in
            SeatRow(name: f.name, outlook: timeline.outlook(good: f.goodWinds), good: f.goodWinds) {
                focus.seatID = f.id
                focus.tab = "map"
            }
            JKLine()
        }
    }

    // MARK: Sonne und Mond

    @ViewBuilder private var sunPart: some View {
        if let day {
            // Bei sehr großer Schrift entfällt das Band; der Morgen steht dann hier.
            let dawn: [(String, String?)] = big ? [(T("sit.lightFrom"), day.civilDawn?.clock)] : []
            let sun: [(String, String?)] = [(T("sit.sunrise"), day.sunrise?.clock), (T("sit.sunset"), day.sunset?.clock), (T("sit.night"), day.nightStarts?.clock)]
            FactRow(facts: dawn + sun)
            .padding(.vertical, 16)
            JKLine()
        }
    }

    @ViewBuilder private var moonPart: some View {
        if let place {
            let moon = Astro.moon(date)
            let times = Astro.moonTimes(date, lat: place.lat, lon: place.lon)
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 14) {
                    MoonDisc(moon: moon).frame(width: 44, height: 44).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(T(moon.phaseKey)).jk(17, .semibold).foregroundStyle(AppRecipe.ink)
                        Text(T("sit.moonLit", Int((moon.illumination * 100).rounded()))).jk(15).foregroundStyle(AppRecipe.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                FactRow(facts: [(T("sit.moonrise"), times.rise?.clock), (T("sit.moonset"), times.set?.clock)])
            }
            .padding(.vertical, 16)
            JKLine()
        }
    }

    // MARK: Strecke je Sitz, mit Premium

    @ViewBuilder private func perSeatSection(_ seats: [Facility]) -> some View {
        if core.purchases.hasAccess {
            let counts = Tally.perFacility(harvests.map(\.facilityID))
            let rows = seats.map { SeatCount(seat: $0, count: counts[$0.id] ?? 0) }.filter { $0.count > 0 }.sorted { $0.count > $1.count }
            let most = rows.first?.count ?? 1
            VStack(alignment: .leading, spacing: 12) {
                Text(T("sit.perSeat")).jk(17, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
                if rows.isEmpty { Text(T("sit.perSeat.empty")).jk(15).foregroundStyle(AppRecipe.muted) }
                ForEach(rows) { row in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(row.seat.name)
                            Spacer()
                            Text("\(row.count)")
                        }
                        .jk(16).foregroundStyle(AppRecipe.ink)
                        Capsule().fill(AppRecipe.ring).frame(height: 6)
                            .overlay(alignment: .leading) {
                                GeometryReader { g in
                                    Capsule().fill(AppRecipe.ink).frame(width: max(6, g.size.width * CGFloat(row.count) / CGFloat(most)))
                                }
                            }
                            .accessibilityHidden(true)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.vertical, 16)
            JKLine()
        } else {
            Button { focus.showsPremium = true } label: {
                let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 12))
                layout {
                    Text(T("sit.perSeat")).jk(16).foregroundStyle(AppRecipe.ink).fixedSize(horizontal: false, vertical: true)
                    if !big { Spacer(minLength: 0) }
                    PremiumTag()
                }
                .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            JKLine()
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { showAbout = true } label: { JKRow(title: T("about.title")) }.buttonStyle(.plain)
            JKLine()
            VStack(alignment: .leading, spacing: 4) {
                Text(windSource)
                Text(T("sit.footer.short"))
            }
            .jk(13)
            .foregroundStyle(AppRecipe.muted)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 14)
        }
    }

    /// Steht hier gerade ein Wert von Apple Wetter? Dann gehört der Hinweis dazu.
    private var showsAppleWind: Bool { timeline.now != nil && (!isToday || wind.fromForecast) }

    /// Herkunft und Uhrzeit des Windes.
    private var windSource: String {
        guard let slot = timeline.now else { return isToday ? T("sit.wind.why") : T("sit.wind.unknownDay.note") }
        if !isToday { return T("wind.forecastHour", slot.date.clock) }
        return T(wind.fromForecast ? "wind.asOf.apple" : "wind.asOf.hand", (wind.updatedAt ?? date).clock)
    }
}

/// Ein Sitz in der Liste: Name und was sich heute noch ändert, rechts das Urteil.
private struct SeatRow: View {
    let name: String
    let outlook: SeatOutlook
    let good: [WindDir]
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        Button(action: action) {
            layout {
                VStack(alignment: .leading, spacing: 1) {
                    Text(name).jk(big ? 20 : 16, .semibold).foregroundStyle(AppRecipe.ink)
                    Text(SeatText.note(outlook, good: good)).jk(13).foregroundStyle(AppRecipe.muted)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                if !big { Spacer(minLength: 0) }
                if outlook.fit != .unknown { FitLabel(fit: outlook.fit, text: outlook.fit.title, size: 16) }
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

/// Zwei bis drei Uhrzeiten nebeneinander, bei sehr großer Schrift als Zeilen.
private struct FactRow: View {
    let facts: [(title: String, value: String?)]
    @Environment(\.dynamicTypeSize) private var typeSize

    init(facts: [(String, String?)]) { self.facts = facts.map { (title: $0.0, value: $0.1) } }

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        layout {
            ForEach(Array(facts.enumerated()), id: \.offset) { item in
                VStack(alignment: .leading, spacing: 1) {
                    Text(item.element.title).jk(13).foregroundStyle(AppRecipe.muted)
                    Text(item.element.value ?? "–").jk(17).monospacedDigit().foregroundStyle(AppRecipe.ink)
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
            ctx.stroke(disc, with: .color(AppRecipe.hairline), lineWidth: 1)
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
        // Stunden und Minuten einzeln, damit kein „Std., “ mit Komma entsteht.
        let minutes = Int((max(self, 0) / 60).rounded())
        func part(_ value: Duration, _ unit: Duration.UnitsFormatStyle.Unit) -> String {
            value.formatted(.units(allowed: [unit], width: .abbreviated).locale(LanguageChoice.locale)).replacingOccurrences(of: " ", with: "\u{00A0}")
        }
        let hours = part(.seconds(minutes / 60 * 3600), .hours), rest = part(.seconds(minutes % 60 * 60), .minutes)
        if minutes < 60 { return rest }
        return minutes % 60 == 0 ? hours : hours + " " + rest
    }
}
