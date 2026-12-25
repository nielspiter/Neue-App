import SwiftUI
import SwiftData
import PhotoCore

/// Ansitz: der Zeitplan für heute. Oben das Ende des Büchsenlichts, darunter je Sitz eine Zeile über derselben Tagesachse. Die Karte sagt, wo es jetzt
/// passt; hier steht, wann. Weiter unten Sonne, Mond und Strecke je Sitz.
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
                    lightPart(hasPlan: timeline.hasForecast && !seats.isEmpty)
                    if seats.isEmpty { noSeats } else { plan(planned(seats, timeline), timeline) }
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

    // MARK: Plan

    /// Der Sitz, bei dem „Ansitz beginnen“ steht: die beste Wahl für jetzt. Nicht an anderen Tagen und nicht, solange schon ein Ansitz läuft.
    private func startSeat(_ seats: [Facility], _ timeline: WindTimeline) -> Facility? {
        isToday && sittings.running == nil ? SeatRanking.best(seats, timeline: timeline, near: location.last) : nil
    }

    private func beginButton(_ seat: Facility) -> some View {
        Button(T("sitting.begin")) {
            Haptics.success()
            sittings.begin(seatID: seat.id, name: seat.name, revierID: seat.revierID, at: ScreenshotSupport.now)
            // Gleich zum laufenden Ansitz: Dort trägt man ein und beendet ihn.
            focus.seatID = seat.id
            focus.tab = "map"
        }
        .buttonStyle(.jkPrimary)
        .accessibilityLabel(T("sitting.begin") + ", " + seat.name)
    }

    /// Reihenfolge des Plans: die beste Wahl zuerst, dann wie überall passend, knapp, unpassend.
    private func planned(_ seats: [Facility], _ timeline: WindTimeline) -> [Facility] {
        let best = SeatRanking.best(seats, timeline: timeline, near: location.last)
        return seats.filter { $0.id == best?.id } + seats.filter { $0.id != best?.id }
    }

    /// Mit Vorhersage die Tagesachse und je Sitz ein Balken, sonst nur das Urteil für jetzt.
    private func plan(_ seats: [Facility], _ timeline: WindTimeline) -> some View {
        let start = startSeat(seats, timeline)
        return VStack(alignment: .leading, spacing: 0) {
            if timeline.now == nil {
                missingWind
            } else {
                if !seats.contains(where: { timeline.outlook(good: $0.goodWinds).fit == .good }) { nothingFits(seats, timeline) }
                if timeline.hasForecast {
                    Button { showWind = true } label: { PlanAxis(timeline: timeline) }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(windText(timeline))
                        .accessibilityHint(T("wind.choose"))
                        .accessibilityAddTraits(.isButton)
                        .padding(.bottom, 8)
                } else {
                    windLine(timeline)
                }
            }
            ForEach(seats) { f in
                SeatPlanRow(name: f.name, good: f.goodWinds, timeline: timeline) {
                    focus.seatID = f.id
                    focus.tab = "map"
                }
                // Direkt unter dem besten Sitz: So ist klar, welcher gemeint ist.
                if f.id == start?.id { beginButton(f).padding(.top, 2).padding(.bottom, 10) }
                if !timeline.hasForecast { JKLine() }
            }
            if timeline.hasForecast {
                // Apples Hinweis steht bei den Windwerten, nicht erst am Ende der Seite.
                if showsAppleWind { WeatherCredit().padding(.top, 10) }
                JKLine().padding(.top, 14)
            }
        }
    }

    private func nothingFits(_ seats: [Facility], _ timeline: WindTimeline) -> some View {
        let message = NoSeat(seats: seats, timeline: timeline)
        return VStack(alignment: .leading, spacing: 2) {
            Text(isToday || seats.allSatisfy { $0.goodWinds.isEmpty } ? message.title : T("sit.fitNone.day")).jk(20, .semibold).foregroundStyle(AppRecipe.ink)
            if let detail = message.detail { Text(detail).jk(16).foregroundStyle(AppRecipe.muted) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 14)
        .padding(.bottom, 16)
    }

    private var missingWind: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(isToday ? T("sit.reason.noWind") : T("sit.wind.unknownDay")).jk(26, .semibold).foregroundStyle(AppRecipe.ink)
            Text(isToday ? T(wind.forecastFailed ? "wind.unavailable" : "sit.wind.why") : T("sit.wind.unknownDay.note")).jk(16).foregroundStyle(AppRecipe.muted)
            if isToday { Button(T("wind.choose")) { showWind = true }.buttonStyle(.jkPrimary).padding(.top, 14) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 14)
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

    @ViewBuilder private func lightPart(hasPlan: Bool) -> some View {
        if let day {
            VStack(alignment: .leading, spacing: 0) {
                if let lightTime {
                    Text(lightTitle).jk(15).foregroundStyle(AppRecipe.muted)
                    let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .lastTextBaseline, spacing: 12))
                    layout {
                        Text(lightTime.clock).jk(60, .light).monospacedDigit().foregroundStyle(AppRecipe.ink).lineLimit(1).fixedSize()
                        if !big { Spacer(minLength: 0) }
                        // „Richtwert“ steht immer dabei: gerechnet, nicht gemessen.
                        VStack(alignment: big ? .leading : .trailing, spacing: 1) {
                            if let remaining { Text(remaining) }
                            Text(T("sit.guide"))
                        }
                        .jk(15).foregroundStyle(AppRecipe.muted)
                    }
                    // Der Plan darunter hat dieselbe Achse; zwei Bänder übereinander wären doppelt.
                    if !big, !hasPlan { DaylightBand(day: day, now: isToday ? date : nil).padding(.top, 4) }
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
        if !hasPlan || day == nil { JKLine() }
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

/// Kopf des Plans: jetzt, die Stunde, in der der Wind dreht, und dazwischen so viele Stunden, wie Platz haben.
/// Der Wind steht unter „jetzt“ und dort, wo er dreht.
private struct PlanAxis: View {
    let timeline: WindTimeline
    @ScaledMetric(relativeTo: .body) private var scaled: CGFloat = 17

    private struct Mark: Identifiable {
        let id: Date
        let top: String
        /// Leer = der Wind bleibt, wie er war.
        let bottom: String
        let isNow: Bool
    }

    var body: some View {
        // Wächst mit bis 28: Dann haben „Jetzt“ und die Stunde der Drehung nebeneinander noch Platz.
        let size = min(scaled, 28), small = size * 0.82
        GeometryReader { g in
            if let first = timeline.slots.first, let end = timeline.lightEnd {
                let scale = PlanScale(start: first.date, end: end, width: g.size.width)
                let marks = self.marks
                let wanted = marks.map { (id: $0.id, x: scale.x($0.id), width: Self.width($0, size, small)) }
                let places = LightScale.labels(wanted, in: g.size.width, gap: 18, slack: 20)
                ForEach(marks) { mark in
                    if let x = places[mark.id] {
                        VStack(spacing: 1) {
                            Text(mark.top).font(.system(size: size, weight: mark.isNow ? .semibold : .regular)).foregroundStyle(AppRecipe.ink)
                            // Ein Leerzeichen hält die Zeile: So stehen alle Uhrzeiten auf einer Höhe.
                            Text(mark.bottom.isEmpty ? " " : mark.bottom).font(.system(size: small)).foregroundStyle(AppRecipe.muted)
                        }
                        .monospacedDigit().lineLimit(1).fixedSize()
                        .position(x: x, y: g.size.height / 2)
                    }
                }
            }
        }
        .frame(height: size * 1.25 + small * 1.25 + 4)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    /// Wer vorn steht, hat Vorrang.
    private var marks: [Mark] {
        var slots: [WindSlot] = []
        for slot in [timeline.now, timeline.turn].compactMap({ $0 }) + timeline.picks where !slots.contains(slot) { slots.append(slot) }
        let changes = SeatText.windChanges(slots)
        return slots.map { slot in
            Mark(id: slot.date, top: LightBand.title(slot), bottom: slot.isNow || changes.contains(slot.date) ? SeatText.wind(slot.direction, slot.strength) : "", isNow: slot.isNow)
        }
    }

    private static func width(_ mark: Mark, _ size: CGFloat, _ small: CGFloat) -> CGFloat {
        func measure(_ text: String, _ font: UIFont) -> CGFloat { (text as NSString).size(withAttributes: [.font: font]).width }
        return max(measure(mark.top, .monospacedDigitSystemFont(ofSize: size, weight: .semibold)), measure(mark.bottom, .monospacedDigitSystemFont(ofSize: small, weight: .regular)))
    }
}

/// Ein Sitz im Plan: Name, ein Satz zu jetzt und darunter der Tag als Balken. Jedes Stück trägt sein Wort („passt“, „knapp“), „passt nicht“ ist nur
/// eine graue Linie. Ist ein Stück zu kurz für sein Wort, steht darunter, was sich wann ändert. Der feine Strich ist die Stunde, in der der Wind dreht.
private struct SeatPlanRow: View {
    let name: String
    let good: [WindDir]
    let timeline: WindTimeline
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Gemessene Breite des Balkens: Davon hängt ab, ob jedes Stück sein Wort trägt.
    @State private var barWidth: CGFloat = 0

    var body: some View {
        let big = typeSize.isAccessibilitySize, outlook = timeline.outlook(good: good)
        Button(action: action) {
            VStack(alignment: .leading, spacing: 5) {
                Group {
                    if big {
                        stacked(outlook, big)
                    } else {
                        // Passen Name und Satz nicht in eine Zeile, stehen sie untereinander; „jusqu’à 16:59“ bricht nie um.
                        ViewThatFits(in: .horizontal) {
                            HStack(alignment: .firstTextBaseline, spacing: 12) {
                                title(big)
                                Spacer(minLength: 0)
                                verdict(outlook, big)
                            }
                            stacked(outlook, big)
                        }
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                bar
            }
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(outlook))
        .accessibilityAddTraits(.isButton)
    }

    private func title(_ big: Bool) -> some View { Text(name).jk(big ? 20 : 17, .semibold).foregroundStyle(AppRecipe.ink) }

    @ViewBuilder private func verdict(_ outlook: SeatOutlook, _ big: Bool) -> some View {
        if let now = SeatText.now(outlook) {
            FitLabel(fit: outlook.fit, text: now, size: big ? 17 : 15)
        } else {
            Text(SeatText.note(outlook, good: good)).jk(15).foregroundStyle(AppRecipe.muted)
        }
    }

    private func stacked(_ outlook: SeatOutlook, _ big: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            title(big)
            verdict(outlook, big)
        }
    }

    @ViewBuilder private var bar: some View {
        let spans = timeline.spans(good: good), big = typeSize.isAccessibilitySize
        if let start = spans.first?.from, let end = spans.last?.to {
            let size: CGFloat = big ? 20 : 13
            let hasWords = Self.hasWords(spans, PlanScale(start: start, end: end, width: barWidth), size)
            VStack(alignment: .leading, spacing: 3) {
                Canvas { ctx, area in
                    let scale = PlanScale(start: start, end: end, width: area.width)
                    for span in spans { draw(ctx, span, scale, area, size, isFirst: span == spans.first, hasWord: hasWords || span == spans.first) }
                    if let turn = timeline.turn {
                        ctx.fill(Path(CGRect(x: scale.x(turn.date) - 0.75, y: 0, width: 1.5, height: area.height)), with: .color(AppRecipe.ink))
                    }
                }
                .frame(height: size + 12)
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { barWidth = $0 }
                if barWidth > 0, !hasWords, let change = timeline.outlook(good: good).change {
                    Text(Self.changeText(change)).jk(big ? 17 : 13).foregroundStyle(AppRecipe.muted)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
        }
    }

    /// Ein Stück des Balkens mit seinem Wort am Anfang; bei „passt nicht“ läuft die graue Linie hinter dem Wort weiter.
    private func draw(_ ctx: GraphicsContext, _ span: FitSpan, _ scale: PlanScale, _ area: CGSize, _ size: CGFloat, isFirst: Bool, hasWord: Bool) {
        let mid = area.height / 2, isBad = span.fit == .bad
        // Zwischen zwei Stücken eine schmale Lücke, damit die Grenze auch ohne Farbe zu sehen ist.
        let from = scale.x(span.from) + (isFirst ? 0 : 1.5), to = scale.x(span.to)
        let word = Self.wordWidth(span.fit, size), inset: CGFloat = isBad && isFirst ? 0 : Self.inset
        let shows = hasWord && word + inset + Self.inset <= to - from
        let height: CGFloat = isBad ? 2 : size + 7
        let begin = isBad && shows ? from + inset + word + 6 : from
        let box = CGRect(x: begin, y: mid - height / 2, width: max(to - begin, isBad && shows ? 0 : 2), height: height)
        let corner = min(height / 2, box.width / 2, 4)
        ctx.fill(Path(roundedRect: box, cornerRadius: corner), with: .color(isBad ? AppRecipe.other : AppRecipe.flagColor(span.fit)))
        guard shows else { return }
        let text = Text(span.fit.title).font(.system(size: size, weight: .semibold)).foregroundColor(isBad ? AppRecipe.muted : AppRecipe.page)
        ctx.draw(text, at: CGPoint(x: from + inset, y: mid), anchor: .leading)
    }

    private static let inset: CGFloat = 5

    private static func wordWidth(_ fit: WindFit, _ size: CGFloat) -> CGFloat {
        (fit.title as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold)]).width
    }

    /// Hat jedes Stück Platz für sein Wort?
    private static func hasWords(_ spans: [FitSpan], _ scale: PlanScale, _ size: CGFloat) -> Bool {
        spans.allSatisfy { wordWidth($0.fit, size) + 2 * inset + 1.5 <= scale.x($0.to) - scale.x($0.from) }
    }

    /// „Ab 16 Uhr knapp“
    private static func changeText(_ change: SeatOutlook.Change) -> String {
        let key = change.fit == .good ? "seat.fitsFrom" : change.fit == .borderline ? "seat.tightFrom" : "seat.badFrom"
        return T(key, SeatText.hour(change.date))
    }

    /// Vorgelesen: erst jetzt, dann was sich heute noch ändert.
    private func spoken(_ outlook: SeatOutlook) -> String {
        let note = SeatText.note(outlook, good: good), now = SeatText.now(outlook)
        return [name, now, outlook.change == nil && now != nil ? nil : note].compactMap { $0 }.joined(separator: ", ")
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
