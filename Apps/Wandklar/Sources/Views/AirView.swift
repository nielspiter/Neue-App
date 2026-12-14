import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Lüften und Wohnklima: Lüftungsplan mit Erinnerungen, Messwerte vom Hygrometer mit Bewertung.
struct AirView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \ClimateReading.date, order: .reverse) private var readings: [ClimateReading]
    @AppStorage(AiringLog.activeKey) private var active = false
    @AppStorage(AiringLog.peopleKey) private var people = 2
    @AppStorage(AiringLog.laundryKey) private var laundry = false
    @State private var refresh = 0
    @State private var showReading = false
    @State private var permissionDenied = false

    private var plan: AiringPlan {
        AiringPlan.make(people: people, laundryInside: laundry, month: Calendar.current.component(.month, from: .now))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Projektstandard Design, Aufbau aus dem Entwurf „Lüft-Band des Tages“: heute zuerst, dann die Frage des Augenblicks und der Plan.
                    dayBand
                    whyItWorks
                    airNowCard
                    planCard
                    if active { todayCard }
                    climateCard
                    if readings.count >= 2 { humidityChart }
                    tipsCard
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 6)
                .padding(.bottom, 24)
            }
            .wandBackground()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showReading) {
                ReadingSheet { reading in
                    context.insert(reading)
                    try? context.save()
                    let spots = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
                    Achievements.evaluate(spots: spots, readings: readings.count + 1, badges: badges)
                }
                .presentationDetents([.medium, .large])
            }
            .onChange(of: people) { _, _ in reschedule() }
            .onChange(of: laundry) { _, _ in reschedule() }
        }
    }

    // MARK: Lüft-Band des Tages

    /// Große Zahl „2 von 3 Mal“, Tagesband 6 bis 24 Uhr mit den Lüftzeiten des Plans (gefüllt = erledigt,
    /// gelber Kreidestrich = jetzt) und ein breiter Knopf „Jetzt gelüftet“.
    private var dayBand: some View {
        let _ = refresh
        let done = AiringLog.doneHours().intersection(plan.hours)
        let next = nextOpenSlot(done: done)
        return VStack(alignment: .leading, spacing: 0) {
            SmallHeading(text: T("air.band.lab"))
            HStack(alignment: .lastTextBaseline, spacing: 12) {
                BigNumber(value: done.count, tint: Style.accent)
                Text(T("air.band.of", "\(plan.perDay)"))
                    .font(Style.display(30, relativeTo: .title2))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("air.band.a11y", "\(done.count)", "\(plan.perDay)"))
            .padding(.top, 8)
            band(done: done)
                .padding(.top, 14)
                .padding(.bottom, 4)
                .softCard()
                .padding(.top, 8)
                .padding(.bottom, 16)
            Button {
                guard let next else { return }
                AiringLog.toggle(hour: next, plan: plan)
                Haptics.success()
                refresh += 1
                let spots = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
                Achievements.evaluate(spots: spots, readings: readings.count, badges: badges)
            } label: {
                Text(next == nil ? T("air.band.allDone") : T("air.band.now"))
            }
            .buttonStyle(.chalkPrimary)
            .disabled(next == nil)
        }
    }

    /// Lüftzeit, die „Jetzt gelüftet“ abhakt: die letzte offene bis jetzt, sonst die nächste offene.
    private func nextOpenSlot(done: Set<Int>) -> Int? {
        let hour = Calendar.current.component(.hour, from: .now)
        let open = plan.hours.filter { !done.contains($0) }
        return open.last(where: { $0 <= hour }) ?? open.first
    }

    private func band(done: Set<Int>) -> some View {
        let now = Calendar.current.dateComponents([.hour, .minute], from: .now)
        let nowHour = Double(now.hour ?? 0) + Double(now.minute ?? 0) / 60
        return GeometryReader { geo in
            let width = geo.size.width
            let x: (Double) -> CGFloat = { hour in CGFloat((hour - 6) / 18) * max(0, width - 14) }
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Style.line).frame(height: 1).offset(y: 60)
                ForEach(plan.hours, id: \.self) { hour in
                    Group {
                        if done.contains(hour) {
                            RoundedRectangle(cornerRadius: 7, style: .continuous).fill(Style.accent)
                        } else {
                            RoundedRectangle(cornerRadius: 7, style: .continuous).fill(Style.accentTint)
                        }
                    }
                    .frame(width: 14, height: 52)
                    .offset(x: x(Double(hour)), y: 8)
                    Text(String(format: "%d:00", hour))
                        .font(Style.label(11, relativeTo: .caption))
                        .foregroundStyle(Style.mute)
                        .fixedSize()
                        .offset(x: x(Double(hour)), y: 66)
                }
                if nowHour >= 6 && nowHour <= 24 {
                    Capsule().fill(Style.ink)
                        .frame(width: 2, height: 68)
                        .offset(x: x(nowHour) + 6, y: 0)
                }
            }
        }
        .frame(height: 84)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("air.band.slots", plan.hours.map { String(format: "%d:00", $0) }.joined(separator: ", ")))
    }

    /// „So wirkt es“: drei nummerierte Sätze.
    private var whyItWorks: some View {
        VStack(alignment: .leading, spacing: 2) {
            SmallHeading(text: T("air.why"))
            NumberedList(items: [T("air.why.1"), T("air.why.2"), T("air.why.3")])
        }
    }

    private var planCard: some View {
        ReportCard(title: T("air.plan")) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("air.perDay", "\(plan.perDay)")).font(theme.heading(.title2))
                Spacer()
                Text(T("air.minutes", "\(plan.minutes)")).font(theme.font(.headline)).foregroundStyle(theme.accent)
            }
            Text(T("air.plan.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Stepper(value: $people, in: 1...8) {
                Label(T("air.people", "\(people)"), systemImage: "person.2.fill").font(theme.font(.subheadline))
            }
            Toggle(isOn: $laundry) {
                Label(T("air.laundry"), systemImage: "tshirt.fill").font(theme.font(.subheadline))
            }
            Toggle(isOn: Binding(get: { active }, set: { setActive($0) })) {
                Label(T("air.reminders"), systemImage: "bell.fill").font(theme.font(.subheadline, weight: .semibold))
            }
            if permissionDenied {
                Text(T("air.permission")).font(theme.font(.caption)).foregroundStyle(.red)
            }
        }
    }

    private var todayCard: some View {
        let done = AiringLog.doneHours()
        let _ = refresh
        return ReportCard(title: T("air.today")) {
            ForEach(plan.hours, id: \.self) { hour in
                let isDone = done.contains(hour)
                Button {
                    AiringLog.toggle(hour: hour, plan: plan)
                    Haptics.tick()
                    refresh += 1
                    let spots = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
                    Achievements.evaluate(spots: spots, readings: readings.count, badges: badges)
                } label: {
                    HStack {
                        Image(systemName: isDone ? "checkmark.square.fill" : "square")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(Style.accent)
                        Text(String(format: "%02d:00", hour)).font(theme.font(.body, weight: .semibold)).monospacedDigit()
                        Text(T("air.slot", "\(plan.minutes)")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        Spacer()
                    }
                    .frame(minHeight: 36)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isDone ? .isSelected : [])
            }
            let streak = Streaks.compute(dates: AiringLog.fullDays())
            HStack(spacing: 10) {
                StatTile(value: "\(streak.current)", label: T("air.streak"), systemImage: "flame.fill")
                StatTile(value: "\(streak.best)", label: T("air.best"), systemImage: "trophy.fill")
            }
        }
    }

    /// „Bringt Lüften jetzt etwas?“ aus dem letzten Innenwert und den Außenwerten.
    private var airNowCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                if let latest = readings.first {
                    OutsideCheck(insideTemperature: latest.temperature, insideHumidity: latest.humidity)
                } else {
                    Text(T("air.outside.title")).font(theme.font(.subheadline, weight: .bold))
                    Text(T("air.now.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button { showReading = true } label: { Label(T("air.add"), systemImage: "plus") }
                        .buttonStyle(.secondary)
                }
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
                        Text(latest.room.title).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                Label(rating.title, systemImage: "circle.fill").font(theme.font(.subheadline, weight: .bold)).foregroundStyle(rating.tint)
                Text(rating.detail).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                Divider()
                KeyValueRow(T("air.dew"), value: "\(dew.oneDecimal) °C", systemImage: "drop.degreesign")
                KeyValueRow(T("air.corner"), value: "\(corner.whole) %", systemImage: "thermometer.snowflake")
                Text(corner >= Climate.moldSurfaceHumidity ? T("air.corner.risk") : T("air.corner.ok"))
                    .font(theme.font(.caption)).foregroundStyle(corner >= Climate.moldSurfaceHumidity ? .red : .secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Label(T("air.limit", Climate.maxRoomHumidity(temperature: latest.temperature), latest.temperature.whole),
                      systemImage: "target")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("air.climate.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button { showReading = true } label: { Label(T("air.add"), systemImage: "plus") }
                .buttonStyle(.secondary)
        }
    }

    private var humidityChart: some View {
        let points = Array(readings.prefix(14).reversed())
        return ReportCard(title: T("air.chart")) {
            Chart {
                RuleMark(y: .value("min", 40))
                    .foregroundStyle(Color.green.opacity(0.6))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                RuleMark(y: .value("max", 60))
                    .foregroundStyle(Color.green.opacity(0.6))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                ForEach(points) { reading in
                    LineMark(x: .value(T("chart.date"), reading.date), y: .value(T("chart.humidity"), reading.humidity))
                        .foregroundStyle(theme.accent)
                    PointMark(x: .value(T("chart.date"), reading.date), y: .value(T("chart.humidity"), reading.humidity))
                        .foregroundStyle(theme.accent)
                }
            }
            .chartYScale(domain: 20...90)
            .chartYAxisLabel("%")
            .frame(height: 150)
            Text(T("air.chart.sub")).font(theme.font(.caption)).foregroundStyle(.secondary)
        }
    }

    private var tipsCard: some View {
        ReportCard(title: T("air.tips")) {
            // Die übrigen Tipps stehen schon oben unter „So wirkt es“.
            BulletList(items: [T("air.tip.2"), T("air.tip.3")], symbol: "checkmark")
        }
    }

    private func setActive(_ on: Bool) {
        guard on else {
            active = false
            Reminders.cancel(AiringLog.reminderIDs)
            return
        }
        Task {
            if await Reminders.requestPermission() {
                permissionDenied = false
                active = true
                await schedule()
            } else {
                // Auch ohne Mitteilungen kann man den Plan abhaken.
                permissionDenied = true
                active = true
            }
        }
    }

    private func reschedule() {
        guard active else { return }
        Task { await schedule() }
    }

    private func schedule() async {
        Reminders.cancel(AiringLog.reminderIDs)
        let current = plan
        for (index, hour) in current.hours.enumerated() {
            await Reminders.scheduleDaily(id: AiringLog.reminderIDs[index], hour: hour, minute: 0,
                                          title: AppRecipe.config.displayName, body: T("rem.air", "\(current.minutes)"))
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
    @State private var outsideTemperature = 5
    @State private var outsideHumidity = 85

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("air.outside.title")).font(theme.heading(.title3))
            Text(T("air.now.inside", insideHumidity.whole, insideTemperature.oneDecimal))
                .font(theme.font(.footnote)).foregroundStyle(.secondary)
            Stepper(value: $outsideTemperature, in: -20...40) {
                KeyValueRow(T("air.outside.temp"), value: "\(outsideTemperature) °C", systemImage: "thermometer.medium")
            }
            Stepper(value: $outsideHumidity, in: 10...100, step: 5) {
                KeyValueRow(T("air.outside.humidity"), value: "\(outsideHumidity) %", systemImage: "humidity")
            }
            let helps = Climate.airingHelps(insideTemperature: insideTemperature, insideHumidity: insideHumidity,
                                            outsideTemperature: Double(outsideTemperature), outsideHumidity: Double(outsideHumidity))
            Label(helps ? T("air.outside.yes") : T("air.outside.no"), systemImage: helps ? "wind" : "xmark.circle")
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(helps ? Color.green : Color.orange)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
