import SwiftUI
import SwiftData
import PhotoCore

/// Ansitz: der Zeitplan für heute. Oben groß das Ende des Büchsenlichts, darunter der beste Sitz mit Tagesachse und Balken, die nächsten zwei
/// Sitze als schmale Zeilen über derselben Achse, dann der Knopf und die übrigen Sitze. Die Karte sagt, wo es jetzt passt; hier steht, wann. Weiter unten Tageszeiten (aufklappbar), Sonne, Mond und Strecke je Sitz.
struct SitView: View {
    /// Öffnet einen Eintrag, z. B. den ersten Sitz.
    let onEntry: (EntryKind) -> Void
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
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Ein anderer Tag; `nil` = heute: Dann läuft die Uhr mit (Restzeit zählt herunter, nach Mitternacht der neue Tag).
    @State private var otherDay: Date?
    @State private var showWind = false
    @State private var pickDay = false
    @State private var showAbout = false
    @State private var editingSitting: Sitting?
    /// Die Tabelle „Morgens, mittags, abends“ ist zu, bis man sie öffnet: Sie nennt dieselben Sitze noch einmal.
    @State private var showDayParts = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL

    private var big: Bool { typeSize.isAccessibilitySize }
    private var revier: Revier? { reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first }
    /// Ort für Licht und Mond: gewähltes Revier, sonst eigener Standort. Ohne Ort kein erfundener Ort.
    private var place: Coord? { revier?.center ?? location.last }
    private var day: Astro.Day? { place.map { Astro.day(date, lat: $0.lat, lon: $0.lon) } }
    /// Dieselbe Uhr wie auf der Karte.
    private var now: Date { focus.clock.now }
    private var isToday: Bool { otherDay.map { Calendar.current.isDate($0, inSameDayAs: now) } ?? true }
    private var date: Date { isToday ? now : otherDay ?? now }

    private var timeline: WindTimeline { wind.timeline(on: date, now: now, place: place) }

    private func isLocked(_ f: Facility) -> Bool { GuestGate.locks(f.sharedAt, hasAccess: core.purchases.hasAccess, now: now) }
    private func winds(_ f: Facility) -> [WindDir] { GuestGate.winds(f, hasAccess: core.purchases.hasAccess, now: now) }

    /// Nur Sitze des gewählten Reviers: Wind und Licht oben gelten für dieses.
    private var seats: [Facility] {
        let own = facilities.filter { $0.kind.isSeat && $0.belongs(to: revier, known: reviere) }
        // Sitze ohne Urteil (Mitjäger ohne Abo) stehen am Ende, nach Namen.
        return SeatRanking.sorted(own.filter { !isLocked($0) }, wind: timeline.now?.direction) + own.filter { isLocked($0) }
    }

    var body: some View {
        // Einmal je Zeichnung gerechnet und weitergereicht.
        let timeline = self.timeline, seats = self.seats
        let lead = boldLead(seats, timeline)
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageHead(title: T("sit.title"), size: lead == nil ? 30 : 17) {
                        if reviere.count > 1 { revierMenu }
                        dayButton
                    }
                    if let running = sittings.running {
                        RunningSittingRow(sitting: running) { open(running) }
                            .background(AppRecipe.soft, in: RoundedRectangle(cornerRadius: 23, style: .continuous))
                            .padding(.top, 8)
                    }
                    if let lead {
                        boldPlan(lead, planned(seats, timeline), timeline)
                    } else {
                        lightPart(hasPlan: timeline.hasForecast && !seats.isEmpty)
                        if seats.isEmpty { noSeats } else { plan(planned(seats, timeline), timeline) }
                    }
                    dayParts(seats)
                    weatherPart(hasCredit: !seats.isEmpty && timeline.now?.isApple == true)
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
        // Ein vorab gewählter Tag, der inzwischen heute ist, läuft ab da mit.
        .onChange(of: now) { _, _ in if isToday { otherDay = nil } }
    }

    /// Zum Sitz auf der Karte. Wurde er inzwischen gelöscht, lässt sich der Ansitz hier beenden.
    private func open(_ running: Sitting) {
        guard facilities.contains(where: { $0.id == running.seatID }) else { editingSitting = running; return }
        focus.open(running.seatID)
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
                DatePicker(T("sit.day.pick"), selection: Binding(get: { date }, set: { otherDay = Calendar.current.isDate($0, inSameDayAs: now) ? nil : $0 }), displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .padding()
            }
            .navigationTitle(T("sit.day.pick"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !isToday {
                    ToolbarItem(placement: .cancellationAction) { Button(T("sit.day.today")) { otherDay = nil; pickDay = false } }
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
        isToday && sittings.running == nil ? SeatRanking.best(seats.filter { !isLocked($0) }, timeline: timeline, near: location.last) : nil
    }

    private func beginButton(_ seat: Facility) -> some View {
        Button {
            Haptics.success()
            sittings.begin(seatID: seat.id, name: seat.name, revierID: seat.revierID, at: ScreenshotSupport.now)
            // Gleich zum laufenden Ansitz: Dort trägt man ein und beendet ihn.
            focus.open(seat.id)
        } label: {
            // Der Name steht mit im Knopf: So ist auch unter dem Vergleich klar, welcher Sitz gemeint ist.
            VStack(spacing: 0) {
                Text(T("sitting.begin"))
                Text(seat.name).jk(13).opacity(0.85)
            }
        }
        .buttonStyle(.jkPrimary)
        .accessibilityLabel(T("sitting.begin") + ", " + seat.name)
    }

    /// Reihenfolge des Plans: die beste Wahl zuerst, dann wie überall passend, knapp, unpassend.
    private func planned(_ seats: [Facility], _ timeline: WindTimeline) -> [Facility] {
        let best = SeatRanking.best(seats.filter { !isLocked($0) }, timeline: timeline, near: location.last)
        return seats.filter { $0.id == best?.id } + seats.filter { $0.id != best?.id }
    }

    /// Zuerst der beste Sitz groß, mit Tagesachse und Balken; darunter die übrigen und der Knopf. Ohne Vorhersage nur das Urteil für jetzt.
    private func plan(_ seats: [Facility], _ timeline: WindTimeline) -> some View {
        let open = seats.filter { !isLocked($0) }
        let start = startSeat(seats, timeline), best = SeatRanking.best(open, timeline: timeline, near: location.last)
        let lead = seats.first { $0.id == best?.id }
        let others = seats.filter { $0.id != lead?.id }
        // Uhrzeiten und Balken gehören zusammen, der Knopf steht darunter. Mehr als zwei weitere Sitze folgen erst nach ihm, sonst rutschte er aus dem Bild.
        let near = Array(others.prefix(2)), rest = Array(others.dropFirst(2))
        return VStack(alignment: .leading, spacing: 0) {
            if timeline.now == nil {
                missingWind
            } else {
                if !open.isEmpty, !open.contains(where: { timeline.outlook(good: $0.goodWinds).fit == .good }) { nothingFits(open, timeline) }
                if !timeline.hasForecast {
                    windLine(timeline)
                } else if lead == nil {
                    axisButton(timeline)
                }
            }
            if let lead {
                SeatPlanRow(name: lead.name, good: winds(lead), timeline: timeline, isBest: true, isLocked: false, action: { show(lead) }) {
                    if timeline.now != nil, timeline.hasForecast { axisButton(timeline) }
                }
                // Bei sehr großer Schrift sind die Zeilen hoch: Dort steht der Knopf gleich bei der Empfehlung.
                if big, let start { beginButton(start).padding(.top, 8) }
                if !others.isEmpty { Color.clear.frame(height: big ? 24 : 12).accessibilityHidden(true) }
                if !timeline.hasForecast { JKLine() }
            }
            planRows(near, timeline)
            if timeline.hasForecast {
                PlanLegend(fits: Set(open.flatMap { timeline.spans(good: $0.goodWinds).map(\.fit) }).sorted()).padding(.top, 6)
            }
            // Der Name im Knopf sagt, welcher Sitz gemeint ist.
            if !big, let start { beginButton(start).padding(.top, 14).padding(.bottom, rest.isEmpty ? 0 : 14) }
            planRows(rest, timeline)
            if timeline.hasForecast { windOrigin(timeline) }
            if timeline.hasForecast || start != nil { JKLine().padding(.top, 14) }
        }
    }

    /// Apples Hinweis steht bei den Windwerten, nicht erst am Ende der Seite.
    @ViewBuilder private func windOrigin(_ timeline: WindTimeline) -> some View {
        if let source = timeline.now.flatMap({ SeatText.source($0) }) {
            Text(SeatText.capital(source)).jk(13).foregroundStyle(AppRecipe.muted).padding(.top, 10)
        }
        if showsAppleWind { WeatherCredit().padding(.top, 10) }
    }

    // MARK: Neue Gestaltung (nur in Testversionen)

    /// Der Sitz, mit dem die Seite beginnt. `nil` = bisheriger Aufbau: Ohne Vorhersage, ohne passenden Sitz oder ohne Lichtzeit gibt es nichts,
    /// was führen könnte.
    private func boldLead(_ seats: [Facility], _ timeline: WindTimeline) -> Facility? {
        guard LookVariant.shown(lookRaw) == .bold, timeline.now != nil, timeline.hasForecast, lightTime != nil else { return nil }
        return SeatRanking.best(seats.filter { !isLocked($0) }, timeline: timeline, near: location.last)
    }

    /// Welcher Sitz, bis wann: der Name, sein Satz, das Licht als leise Zeile, die Zeitleiste und gleich der Knopf. Danach alle übrigen Sitze ohne
    /// Unterbrechung und erst unter ihnen, was die Farben heißen.
    private func boldPlan(_ lead: Facility, _ seats: [Facility], _ timeline: WindTimeline) -> some View {
        let open = seats.filter { !isLocked($0) }, others = seats.filter { $0.id != lead.id }
        let fits = Set(open.flatMap { timeline.spans(good: $0.goodWinds).map(\.fit) }).sorted()
        return VStack(alignment: .leading, spacing: 0) {
            SeatPlanRow(name: lead.name, good: winds(lead), timeline: timeline, isBest: true, light: lightLine, action: { show(lead) }) {
                axisButton(timeline)
            }
            .padding(.top, 12)
            if let start = startSeat(seats, timeline) { beginButton(start).padding(.top, 20) }
            VStack(alignment: .leading, spacing: 0) { planRows(others, timeline) }
                .padding(.top, others.isEmpty ? 0 : 20)
            PlanLegend(fits: fits).padding(.top, 8)
            windOrigin(timeline)
            JKLine().padding(.top, 20)
        }
    }

    /// „Büchsenlicht bis 16:59, noch 7 Std. 18 Min., Richtwert“.
    private var lightLine: String? {
        guard let lightTime else { return nil }
        return [lightTitle + " " + lightTime.clock, remaining, T("sit.guide")].compactMap { $0 }.joined(separator: ", ")
    }

    private func planRows(_ seats: [Facility], _ timeline: WindTimeline) -> some View {
        ForEach(seats) { f in
            SeatPlanRow(name: f.name, good: winds(f), timeline: timeline, isLocked: isLocked(f), action: { show(f) }) { EmptyView() }
            if !timeline.hasForecast { JKLine() }
        }
    }

    /// Mit dem gewählten Tag: Die Sitzseite zeigt denselben Wind wie diese Zeile.
    private func show(_ seat: Facility) { focus.open(seat.id, on: isToday ? nil : date) }

    private func axisButton(_ timeline: WindTimeline) -> some View {
        Button { showWind = true } label: { PlanAxis(timeline: timeline) }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(windText(timeline))
            .accessibilityHint(T("wind.choose"))
            .accessibilityAddTraits(.isButton)
    }

    // MARK: Morgens, mittags, abends

    /// Für den gewählten Tag je Sitz drei Urteile aus der stündlichen Vorhersage, mit deren Alter. Hinter einer eigenen Zeile.
    @ViewBuilder private func dayParts(_ seats: [Facility]) -> some View {
        let hours = place.map { DayPlan.hours(on: date, place: $0) } ?? []
        if !seats.isEmpty, !hours.isEmpty {
            if wind.hourly.isEmpty {
                VStack(alignment: .leading, spacing: 14) {
                    Text(T("day.title")).jk(17, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
                    Text(T(wind.forecastEnabled ? "day.noForecast" : "day.needWeather")).jk(15).foregroundStyle(AppRecipe.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("wind.choose")) { showWind = true }.buttonStyle(JKQuietStyle(minHeight: 46))
                }
                .padding(.vertical, 16)
            } else {
                Button {
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { showDayParts.toggle() }
                } label: {
                    JKRow(title: T("day.title"), symbol: showDayParts ? "chevron.up" : "chevron.down")
                }
                .buttonStyle(.plain)
                if showDayParts {
                    VStack(alignment: .leading, spacing: 14) {
                        if !big { DayPlanHead(hours: hours) }
                        ForEach(seats) { f in
                            let good = winds(f)
                            DayPlanRow(name: f.name, fields: fields(hours, good: good), isLocked: isLocked(f))
                        }
                        if let loaded = wind.forecastLoaded {
                            Text(SeatText.loaded("wind.forecast.asOf", loaded, now: now)).jk(13).foregroundStyle(AppRecipe.muted)
                        }
                        WeatherCredit()
                    }
                    .padding(.top, 4)
                    .padding(.bottom, 16)
                }
            }
            JKLine()
        }
    }

    private func fields(_ hours: [DayHour], good: [WindDir]) -> [DayField] {
        hours.map { DayField(hour: $0, state: DayPlan.state(at: $0.date, now: now, hourly: wind.hourly, good: good)) }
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
        let value = SeatText.wind(slot.direction, slot.strength), text: String
        if !isToday {
            text = T("sit.windAtDusk") + " " + value
        } else if let turn = timeline.turn {
            text = T("sit.windTurns", value, SeatText.hour(turn.date), SeatText.wind(turn.direction, turn.strength))
        } else {
            text = T("map.wind", value)
        }
        return [text, SeatText.source(slot)].compactMap { $0 }.joined(separator: ", ")
    }

    /// Noch kein Sitz: der nächste Schritt.
    private var noSeats: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("sit.noSeats.title")).jk(26, .semibold).foregroundStyle(AppRecipe.ink)
            Text(T("sit.noSeats.message")).jk(16).foregroundStyle(AppRecipe.muted)
            Button(T("map.seat.add")) { onEntry(.facility) }.buttonStyle(.jkPrimary).padding(.top, 14)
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

    /// „Büchsenlicht bis“, darunter die eine große Zahl, die Uhrzeit, und klein „noch 7 Std. 18 Min., Richtwert“.
    @ViewBuilder private func lightLines(_ time: Date) -> some View {
        // „Richtwert“ steht immer dabei: gerechnet, nicht gemessen.
        let note: String = [remaining, T("sit.guide")].compactMap { $0 }.joined(separator: ", ")
        let spoken: String = [lightTitle + " " + time.clock, T("sit.guide"), remaining].compactMap { $0 }.joined(separator: ", ")
        VStack(alignment: .leading, spacing: 0) {
            Text(lightTitle).jk(17, .semibold).foregroundStyle(AppRecipe.ink)
            Text(time.clock).jk(56, .regular).monospacedDigit().foregroundStyle(AppRecipe.ink).lineLimit(1)
            Text(note).jk(15).foregroundStyle(AppRecipe.muted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private func findPlace() {
        guard location.isDenied else { return location.request() }
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }

    @ViewBuilder private func lightPart(hasPlan: Bool) -> some View {
        if let day {
            VStack(alignment: .leading, spacing: 0) {
                if let lightTime {
                    lightLines(lightTime)
                    // Der Plan darunter hat dieselbe Achse; zwei Bänder übereinander wären doppelt.
                    if !big, !hasPlan { DaylightBand(day: day, now: isToday ? date : nil).padding(.top, 4) }
                } else {
                    Text(T(day.civilDusk == nil ? "sit.noLight" : "light.over")).jk(20, .semibold).foregroundStyle(AppRecipe.ink)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            // Abstand zum Titel, damit „Büchsenlicht bis“ als eigene Gruppe steht.
            .padding(.top, 14)
            .padding(.bottom, 14)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("sit.noPlace.title")).jk(20, .semibold).foregroundStyle(AppRecipe.ink)
                Text(T("sit.noPlace.message")).jk(15).foregroundStyle(AppRecipe.muted)
                // Ist der Standort abgelehnt, fragt iOS nicht noch einmal: Dann hilft nur der Weg in die Einstellungen.
                Button(T(location.isDenied ? "location.off.settings" : "map.locate"), action: findPlace)
                    .buttonStyle(JKQuietStyle(minHeight: 46)).padding(.top, 10)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 16)
        }
        if !hasPlan || day == nil { JKLine() }
    }

    // MARK: Temperatur und Regen

    /// Nur mit eingeschaltetem Apple Wetter; sonst steht hier nichts.
    @ViewBuilder private func weatherPart(hasCredit: Bool) -> some View {
        let hours = wind.weather(on: date, now: now, place: place)
        if !hours.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("sit.weather")).jk(17, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
                FactRow(facts: hours.map { (SeatText.hour($0.date), $0.temperature.map { SeatText.temperature($0) }) }, notes: hours.map { SeatText.rain($0) })
                // Beim Plan darüber steht Apples Hinweis schon.
                if !hasCredit { WeatherCredit() }
            }
            .padding(.vertical, 16)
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
                if let windSource { Text(windSource) }
                Text(T("sit.footer.short"))
            }
            .jk(13)
            .foregroundStyle(AppRecipe.muted)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 14)
        }
    }

    /// Steht hier gerade ein Wert von Apple Wetter? Dann gehört der Hinweis dazu.
    private var showsAppleWind: Bool { timeline.now?.isApple == true }

    /// Herkunft und Uhrzeit des Windes. Ohne Wind steht der Grund schon oben auf der Seite.
    private var windSource: String? {
        timeline.now.map { SeatText.origin($0, measured: wind.updatedAt) }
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

/// Ein Sitz im Plan: Name, derselbe Satz wie auf der Karte („Passt bis 16 Uhr“, „Passt ab 16 Uhr“, „Braucht N/NO“) und darunter der Tag ohne weitere
/// Wörter. Der beste Sitz steht groß, mit der Tagesachse zwischen Satz und vollem Balken; die übrigen mit dünner Linie. Der feine Strich ist die Stunde,
/// in der der Wind dreht.
private struct SeatPlanRow<Axis: View>: View {
    let name: String
    let good: [WindDir]
    let timeline: WindTimeline
    var isBest = false
    var isLocked = false
    /// Neue Gestaltung: Der Sitz führt die Seite an, und die Zeile zum Büchsenlicht steht unter seinem Satz. `nil` = sie steht schon über ihm.
    var light: String?
    let action: () -> Void
    @ViewBuilder let axis: () -> Axis
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize, outlook = timeline.outlook(good: good)
        if isBest {
            lead(outlook, big)
        } else {
            row(outlook, big)
        }
    }

    private func lead(_ outlook: SeatOutlook, _ big: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: action) {
                VStack(alignment: .leading, spacing: 2) {
                    // Bei sehr großer Schrift bleibt der Name kleiner, damit er nicht mitten im Wort bricht.
                    Text(name).jk(light == nil || big ? 22 : 30, .semibold).foregroundStyle(AppRecipe.ink)
                    verdict(outlook, big)
                    if let light { Text(light).jk(15).foregroundStyle(AppRecipe.muted).padding(.top, 4) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([spoken(outlook), light].compactMap { $0 }.joined(separator: ", "))
            .accessibilityAddTraits(.isButton)
            axis()
            if !timeline.spans(good: good).isEmpty {
                Button(action: action) {
                    bar.frame(maxWidth: .infinity, minHeight: 28).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 4)
    }

    private func row(_ outlook: SeatOutlook, _ big: Bool) -> some View {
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
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(outlook))
        .accessibilityAddTraits(.isButton)
    }

    private func title(_ big: Bool) -> some View { Text(name).jk(big ? 20 : 17, .semibold).foregroundStyle(AppRecipe.ink) }

    @ViewBuilder private func verdict(_ outlook: SeatOutlook, _ big: Bool) -> some View {
        if isLocked {
            Text(T("share.lockedShort")).jk(15).foregroundStyle(AppRecipe.muted)
        } else if isBest, outlook.fit == .good, outlook.fitsToTheEnd {
            // Die Uhrzeit des Lichtendes steht schon gleich darüber, in der neuen Gestaltung gleich darunter.
            FitLabel(fit: outlook.fit, text: SeatText.headline(outlook), size: leadSize(big))
        } else if outlook.fit != .unknown, let line = SeatText.mapLine(outlook, good: good, wind: timeline.now?.direction) {
            FitLabel(fit: outlook.fit, text: line, size: isBest ? leadSize(big) : big ? 17 : 15)
        } else {
            Text(SeatText.note(outlook, good: good)).jk(15).foregroundStyle(AppRecipe.muted)
        }
    }

    /// Der Satz zum besten Sitz; in der neuen Gestaltung ist er nach dem Namen das Größte der Seite.
    private func leadSize(_ big: Bool) -> CGFloat { light == nil || big ? 17 : 22 }

    private func stacked(_ outlook: SeatOutlook, _ big: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            title(big)
            verdict(outlook, big)
        }
    }

    @ViewBuilder private var bar: some View {
        let spans = timeline.spans(good: good), big = typeSize.isAccessibilitySize
        if let start = spans.first?.from, let end = spans.last?.to {
            let line: CGFloat = isBest ? (big ? 27 : 20) : (big ? 6 : 4)
            Canvas { ctx, area in
                let scale = PlanScale(start: start, end: end, width: area.width)
                for span in spans { draw(ctx, span, scale, area, line, isFirst: span == spans.first) }
                if let turn = timeline.turn {
                    ctx.fill(Path(CGRect(x: scale.x(turn.date) - 0.75, y: 0, width: 1.5, height: area.height)), with: .color(AppRecipe.ink))
                }
            }
            .frame(height: line + (isBest ? 5 : 10))
        }
    }

    /// Ein Stück des Tages in der Farbe seines Urteils; „passt nicht“ ist immer nur eine graue Linie.
    private func draw(_ ctx: GraphicsContext, _ span: FitSpan, _ scale: PlanScale, _ area: CGSize, _ line: CGFloat, isFirst: Bool) {
        let isBad = span.fit == .bad, height: CGFloat = isBad ? 2 : line
        // Zwischen zwei Stücken eine schmale Lücke, damit die Grenze auch ohne Farbe zu sehen ist.
        let from = scale.x(span.from) + (isFirst ? 0 : 1.5), to = scale.x(span.to)
        let box = CGRect(x: from, y: (area.height - height) / 2, width: max(to - from, 2), height: height)
        let corner = min(height / 2, box.width / 2, 4)
        ctx.fill(Path(roundedRect: box, cornerRadius: corner), with: .color(isBad ? AppRecipe.other : AppRecipe.flagColor(span.fit)))
    }

    /// Vorgelesen: erst jetzt, dann was sich heute noch ändert.
    private func spoken(_ outlook: SeatOutlook) -> String {
        if isLocked { return name + ", " + T("share.lockedShort") }
        let note = SeatText.note(outlook, good: good), now = SeatText.now(outlook)
        return [name, now, outlook.change == nil && now != nil ? nil : note].compactMap { $0 }.joined(separator: ", ")
    }
}

/// Was die Farben der Balken heißen; nur die, die heute vorkommen. Bei sehr großer Schrift untereinander.
private struct PlanLegend: View {
    let fits: [WindFit]

    var body: some View {
        // Nur Grün erklärt sich durch den Satz daneben.
        if fits.contains(where: { $0 != .good }) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) { items }
                VStack(alignment: .leading, spacing: 4) { items }
            }
            .accessibilityHidden(true)
        }
    }

    private var items: some View {
        ForEach(fits, id: \.self) { fit in
            HStack(spacing: 7) {
                Capsule().fill(fit == .bad ? AppRecipe.other : AppRecipe.flagColor(fit)).frame(width: 20, height: fit == .bad ? 2 : 5)
                Text(fit.title).jk(13).foregroundStyle(AppRecipe.muted).lineLimit(1).fixedSize()
            }
        }
    }
}

/// Zwei bis vier Werte nebeneinander, bei sehr großer Schrift als Zeilen.
private struct FactRow: View {
    let facts: [(title: String, value: String?)]
    /// Je Wert eine kleine Zeile darunter.
    private let notes: [String?]
    @Environment(\.dynamicTypeSize) private var typeSize

    init(facts: [(String, String?)], notes: [String?] = []) {
        self.facts = facts.map { (title: $0.0, value: $0.1) }
        self.notes = notes
    }

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        layout {
            ForEach(Array(facts.enumerated()), id: \.offset) { item in
                VStack(alignment: .leading, spacing: 1) {
                    Text(item.element.title).jk(13).foregroundStyle(AppRecipe.muted)
                    Text(item.element.value ?? "–").jk(17).monospacedDigit().foregroundStyle(AppRecipe.ink)
                    if notes.indices.contains(item.offset), let note = notes[item.offset] { Text(note).jk(13).foregroundStyle(AppRecipe.muted) }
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
