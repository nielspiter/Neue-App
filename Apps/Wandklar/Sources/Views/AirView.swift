import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Lüften und Wohnklima: Lüftungsplan mit Erinnerungen, Messwerte vom Hygrometer mit Bewertung.
struct AirView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Environment(ReminderCenter.self) private var reminders
    @Query(sort: \ClimateReading.date, order: .reverse) private var readings: [ClimateReading]
    @AppStorage(AiringLog.activeKey) private var active = false
    @AppStorage(AiringLog.peopleKey) private var people = 2
    @AppStorage(AiringLog.laundryKey) private var laundry = false
    @State private var refresh = 0
    @State private var showReading = false
    @State private var showAll = false
    /// Aus dem Fahrplan einer Stelle als Blatt geöffnet: dann mit „Fertig“.
    var closes = false

    private var plan: AiringPlan {
        AiringPlan.make(people: people, laundryInside: laundry, month: Calendar.current.component(.month, from: .now))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    dayBand
                    airNowCard
                    climateCard
                    planCard
                    whyItWorks
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 6)
                .padding(.bottom, 24)
            }
            .statusBarShield()
            .wandBackground()
            .onNewDay { refresh += 1 }
            .toolbar(closes ? .visible : .hidden, for: .navigationBar)
            .toolbar { ToolbarItem(placement: .confirmationAction) { if closes { Button(T("common.done")) { dismiss() } } } }
            .sheet(isPresented: $showReading) {
                ReadingSheet { reading in
                    context.insert(reading)
                    try? context.save()
                    let spots = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
                    Achievements.evaluate(spots: spots, readings: readings.count + 1, badges: badges)
                }
                .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showAll) { ReadingList() }
            .onChange(of: people) { _, _ in replan() }
            .onChange(of: laundry) { _, _ in replan() }
        }
    }

    // MARK: Lüft-Band des Tages

    /// Titel „Heute 2 von 3 Mal gelüftet“, Tagesband 6 bis 24 Uhr mit den Lüftzeiten des Plans (gefüllt = erledigt,
    /// Strich = jetzt) und ein breiter Knopf „Jetzt gelüftet“.
    private var dayBand: some View {
        let _ = refresh
        let done = AiringLog.doneHours().intersection(plan.hours)
        let next = nextOpenSlot(done: done)
        return VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: T("air.band.title", "\(done.count)", "\(plan.perDay)"))
                .padding(.top, 8)
            VStack(alignment: .leading, spacing: 0) {
                // Der Strich „jetzt“ wandert mit der Uhr.
                TimelineView(.everyMinute) { moment in band(done: done, next: next, now: ScreenshotSupport.clock(moment.date)) }
                    .padding(.top, 14)
                    .padding(.bottom, 4)
                slots(done: done, next: next)
            }
            .padding(.top, 8)
            .padding(.bottom, 16)
            Button {
                guard let next else { return }
                toggle(next)
                Haptics.success()
            } label: {
                Text(next == nil ? T("air.band.allDone") : T("air.band.now"))
            }
            .buttonStyle(.chalkPrimary)
            .disabled(next == nil)
        }
    }

    /// Lüftzeit, die „Jetzt gelüftet“ abhakt: die letzte offene bis jetzt, sonst die nächste offene.
    private func nextOpenSlot(done: Set<Int>) -> Int? {
        let hour = Calendar.current.component(.hour, from: ScreenshotSupport.clock())
        let open = plan.hours.filter { !done.contains($0) }
        return open.last(where: { $0 <= hour }) ?? open.first
    }

    /// Der Kringel liegt um die Lüftzeit, die der Knopf „Jetzt gelüftet“ abhakt.
    private func band(done: Set<Int>, next: Int?, now date: Date) -> some View {
        let now = Calendar.current.dateComponents([.hour, .minute], from: date)
        let nowHour = Double(now.hour ?? 0) + Double(now.minute ?? 0) / 60
        return GeometryReader { geo in
            let width = geo.size.width
            let x: (Double) -> CGFloat = { hour in CGFloat((hour - 6) / 18) * max(0, width - 14) }
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Style.line).frame(height: 1).offset(y: 60)
                ForEach(plan.hours, id: \.self) { hour in
                    Group {
                        if done.contains(hour) {
                            RoundedRectangle(cornerRadius: 7, style: .continuous).fill(Style.ink)
                        } else {
                            RoundedRectangle(cornerRadius: 7, style: .continuous).fill(Style.soft)
                                .overlay { RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(Style.mute.opacity(0.35), lineWidth: 1) }
                        }
                    }
                    .frame(width: 14, height: 52)
                    .offset(x: x(Double(hour)), y: 8)
                    Text(String(format: "%d:00", hour))
                        .font(Style.label(11, relativeTo: .caption))
                        // Größer stoßen die Uhrzeiten zusammen; groß lesbar stehen sie in der Liste darunter.
                        .dynamicTypeSize(...DynamicTypeSize.large)
                        .foregroundStyle(Style.mute)
                        .fixedSize()
                        // Mittig unter dem 14 pt breiten Balken.
                        .frame(width: 60)
                        .offset(x: x(Double(hour)) + 7 - 30, y: 66)
                }
                if let next {
                    HandRing(width: 3, fullness: 2.4).fill(Style.kringel)
                        .frame(width: 58, height: 94)
                        .offset(x: x(Double(next)) + 7 - 29, y: -4)
                }
                if nowHour >= 6 && nowHour <= 24 {
                    // Endet auf der Grundlinie, sonst liefe er kurz vor einer Lüftzeit durch deren Uhrzeit.
                    Capsule().fill(Style.ink)
                        .frame(width: 2, height: 60)
                        .offset(x: x(nowHour) + 6, y: 0)
                }
            }
        }
        .frame(height: 90)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("air.band.slots", plan.hours.map { String(format: "%d:00", $0) }.joined(separator: ", ")))
    }

    /// „So wirkt es“: drei nummerierte Sätze.
    private var whyItWorks: some View {
        ReportCard(title: T("air.why")) {
            NumberedList(items: [T("air.why.1"), T("air.why.2"), T("air.why.3"), T("air.why.cellar"), T("air.tip.2"), T("air.tip.3")])
        }
    }

    private var planCard: some View {
        ReportCard(title: T("air.plan")) {
            Text(T("air.plan.line", "\(plan.perDay)", "\(plan.minutes)"))
                .font(Style.heading(20, relativeTo: .title3)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("air.plan.sub")).font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
            Hairline()
            Stepper(value: $people, in: 1...8) {
                Text(people == 1 ? T("air.people.one") : T("air.people", "\(people)")).font(Style.text()).foregroundStyle(Style.ink)
            }
            Hairline()
            Toggle(isOn: $laundry) { Text(T("air.laundry")).font(Style.text()).foregroundStyle(Style.ink) }
                .tint(Style.ink)
            Hairline()
            AiringReminderToggle()
        }
    }

    private func toggle(_ hour: Int) {
        AiringLog.toggle(hour: hour, plan: plan)
        refresh += 1
        let spots = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        Achievements.evaluate(spots: spots, readings: readings.count, badges: badges)
    }

    /// Die Lüftzeiten zum Abhaken, unter dem Tagesband.
    private func slots(done: Set<Int>, next: Int?) -> some View {
        let streak = Streaks.compute(dates: AiringLog.fullDays()).current
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(plan.hours, id: \.self) { hour in
                let isDone = done.contains(hour)
                Button { toggle(hour); Haptics.tick() } label: {
                    HStack(spacing: 12) {
                        Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 22)).foregroundStyle(isDone ? Style.ink : Style.mute)
                        AdaptiveRow(spacing: 4) {
                            // Alle Uhrzeiten so breit wie „00:00“, damit der Text daneben untereinander steht.
                            Text(verbatim: "00:00").hidden()
                                .overlay(alignment: .leading) { Text(String(format: "%d:00", hour)).fixedSize().foregroundStyle(Style.ink) }
                                .font(Style.text(17, bold: true)).monospacedDigit()
                                .padding(.trailing, 8)
                            Text(T(hour == next ? "air.next" : "air.slot", "\(plan.minutes)")).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                    }
                    .frame(minHeight: 48)
                    .overlay(alignment: .bottom) { if hour != plan.hours.last || streak >= 2 { Hairline() } }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isDone ? .isSelected : [])
            }
            if streak >= 2 {
                Text(T("air.streak.line", "\(streak)")).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute)
                    .frame(minHeight: 48, alignment: .leading)
            }
        }
    }

    /// „Bringt Lüften jetzt etwas?“ aus dem letzten Innenwert und den Außenwerten.
    private var airNowCard: some View {
        ReportCard(title: T("air.outside.title")) {
            if let latest = readings.first, !Climate.isCurrent(latest.date) {
                Text(T("air.now.old", latest.date.dayAndMonth)).font(Style.text()).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("air.add")) { showReading = true }.buttonStyle(.chalkOutline)
            } else if let latest = readings.first {
                OutsideCheck(insideTemperature: latest.temperature, insideHumidity: latest.humidity)
            } else {
                Text(T("air.now.empty")).font(Style.text()).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("air.add")) { showReading = true }.buttonStyle(.chalkOutline)
            }
        }
    }

    private var climateCard: some View {
        ReportCard(title: T("air.climate")) {
            if let latest = readings.first {
                let rating = Climate.rating(temperature: latest.temperature, humidity: latest.humidity)
                let dew = Climate.dewPoint(temperature: latest.temperature, humidity: latest.humidity)
                let corner = Climate.surfaceHumidity(temperature: latest.temperature, humidity: latest.humidity)
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(latest.humidity.whole) %").font(theme.heading(.largeTitle)).monospacedDigit()
                    VStack(alignment: .leading) {
                        Text("\(latest.temperature.oneDecimal) °C").font(theme.font(.headline)).monospacedDigit()
                        Text("\(latest.room.title), \(latest.date.shortDay)").font(theme.font(.caption)).foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                }
                Text(rating.title).font(Style.heading(17)).foregroundStyle(rating.tint)
                Text(rating.detail).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                Divider()
                KeyValueRow(T("air.dew"), value: "\(dew.oneDecimal) °C", systemImage: "drop.degreesign")
                KeyValueRow(T("air.corner"), value: "\(corner.whole) %", systemImage: "thermometer.snowflake")
                Text(corner >= Climate.moldSurfaceHumidity ? T("air.corner.risk") : T("air.corner.ok"))
                    .font(theme.font(.caption)).foregroundStyle(corner >= Climate.moldSurfaceHumidity ? Style.warn : Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("air.limit", Climate.maxRoomHumidity(temperature: latest.temperature), latest.temperature.whole))
                    .font(theme.font(.subheadline, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("air.climate.empty")).font(theme.font(.subheadline)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            let points = chartPoints
            if points.count >= 2 { Hairline(); humidityChart(points) }
            if !readings.isEmpty {
                Button(T("air.add")) { showReading = true }.buttonStyle(.chalkOutline)
                Button { showAll = true } label: { TextLink(text: T("air.readings")) }
                    .buttonStyle(.plain)
            }
        }
    }

    /// Nur Werte aus dem Raum des letzten Messwerts: Bad und Schlafzimmer in einer Linie sähen aus wie ein Auf und Ab.
    private var chartPoints: [ClimateReading] {
        guard let room = readings.first?.roomRaw else { return [] }
        return Array(readings.filter { $0.roomRaw == room }.prefix(14).reversed())
    }

    private func humidityChart(_ points: [ClimateReading]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SmallHeading(text: T("air.chart"))
            Chart {
                RuleMark(y: .value("min", 40))
                    .foregroundStyle(Style.mute.opacity(0.7))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                RuleMark(y: .value("max", 60))
                    .foregroundStyle(Style.mute.opacity(0.7))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                ForEach(points) { reading in
                    LineMark(x: .value(T("chart.date"), reading.date), y: .value(T("chart.humidity"), reading.humidity))
                        .foregroundStyle(Style.ink)
                    PointMark(x: .value(T("chart.date"), reading.date), y: .value(T("chart.humidity"), reading.humidity))
                        .foregroundStyle(Style.ink)
                }
            }
            .chartYScale(domain: 20...90)
            .chartYAxisLabel("%")
            .frame(height: 150)
            Text(T("air.chart.sub")).font(theme.font(.caption)).foregroundStyle(Style.mute)
        }
    }

    private func replan() {
        guard active else { return }
        let spots = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        let center = reminders
        Task { await center.sync(spots: spots) }
    }
}

/// Alle Messwerte mit Datum und Raum; falsche lassen sich löschen.
private struct ReadingList: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \ClimateReading.date, order: .reverse) private var readings: [ClimateReading]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(readings) { reading in row(reading) }
                }
                .padding(Style.gutter)
            }
            .wandBackground()
            .navigationTitle(T("air.readings"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
    }

    private func row(_ reading: ClimateReading) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(reading.humidity.whole) %, \(reading.temperature.oneDecimal) °C")
                    .font(Style.heading(17)).foregroundStyle(Style.ink)
                Text("\(reading.room.title), \(reading.date.mediumDay)")
                    .font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button { delete(reading) } label: {
                Image(systemName: "trash").foregroundStyle(Style.mute).frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("air.readings.delete"))
        }
        .padding(.vertical, 8)
        .overlay(alignment: .bottom) { if reading.id != readings.last?.id { Hairline() } }
    }

    private func delete(_ reading: ClimateReading) {
        context.delete(reading)
        try? context.save()
        if ((try? context.fetchCount(FetchDescriptor<ClimateReading>())) ?? 0) == 0 { dismiss() }
    }
}

/// Schalter „Ans Lüften erinnern“. Er steht nur auf „an“, wenn iOS Mitteilungen erlaubt und die Zeiten wirklich geplant sind.
struct AiringReminderToggle: View {
    @Environment(\.modelContext) private var context
    @Environment(ReminderCenter.self) private var reminders
    @AppStorage(AiringLog.activeKey) private var active = false
    var showsHint = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(isOn: Binding(get: { active && reminders.isAllowed }, set: set)) {
                Text(T("air.reminders")).font(Style.text()).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .tint(Style.ink)
            .disabled(reminders.isDenied)
            if showsHint, reminders.isDenied { ReminderHint() }
        }
    }

    private func set(_ on: Bool) {
        let spots = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        let center = reminders
        active = on
        Task {
            guard on else { await center.sync(spots: spots); return }
            // Ohne Erlaubnis bleibt der Schalter aus; der Hinweis zeigt den Weg in die Einstellungen.
            if await !center.enable(spots: spots) { active = false }
        }
    }
}

/// Neuer Messwert vom Hygrometer.
struct ReadingSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let onSave: (ClimateReading) -> Void

    @State private var room: Room = .bedroom
    @State private var humidity: Double = 55
    @State private var temperature: Double = 20

    var body: some View {
        NavigationStack {
            Form {
                Picker(T("reading.room"), selection: $room) {
                    ForEach(Room.allCases) { item in Label(item.title, systemImage: item.symbol).tag(item) }
                }
                Section {
                    Stepper(value: $humidity, in: 10...99, step: 1) {
                        KeyValueRow(T("reading.humidity"), value: "\(humidity.whole) %", systemImage: "humidity.fill")
                    }
                    Stepper(value: $temperature, in: 5...35, step: 0.5) {
                        KeyValueRow(T("reading.temperature"), value: "\(temperature.oneDecimal) °C", systemImage: "thermometer.medium")
                    }
                } footer: {
                    let rating = Climate.rating(temperature: temperature, humidity: humidity)
                    Text("\(rating.title): \(rating.detail)")
                }
            }
            .scrollContentBackground(.hidden)
            .wandBackground()
            .navigationTitle(T("reading.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        onSave(ClimateReading(room: room, humidity: humidity, temperature: temperature))
                        Haptics.success()
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
        }
    }
}

/// "Bringt Lüften jetzt etwas?" Außenwerte vom Wetterbericht oder Thermometer eintragen; ohne Standort, nur Rechnung.
private struct OutsideCheck: View {
    @Environment(\.theme) private var theme
    let insideTemperature: Double
    let insideHumidity: Double
    @State private var outsideTemperature: Int?
    @State private var outsideHumidity: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("air.now.inside", insideHumidity.whole, insideTemperature.oneDecimal))
                .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            Stepper(value: Binding(get: { outsideTemperature ?? 10 }, set: { outsideTemperature = $0 }), in: -20...40) {
                KeyValueRow(T("air.outside.temp"), value: outsideTemperature.map { "\($0) °C" } ?? "–")
            }
            Stepper(value: Binding(get: { outsideHumidity ?? 70 }, set: { outsideHumidity = $0 }), in: 10...100, step: 5) {
                KeyValueRow(T("air.outside.humidity"), value: outsideHumidity.map { "\($0) %" } ?? "–")
            }
            if let helps = Climate.outsideAnswer(insideTemperature: insideTemperature, insideHumidity: insideHumidity,
                                                 outsideTemperature: outsideTemperature, outsideHumidity: outsideHumidity) {
                Text(helps ? T("air.outside.yes") : T("air.outside.no"))
                    .font(Style.text(16, bold: true))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
