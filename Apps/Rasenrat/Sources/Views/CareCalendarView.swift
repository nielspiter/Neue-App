import SwiftUI
import SwiftData
import PhotoCore

/// Jahres-Pflegekalender: Monatsleiste, Aufgaben mit Zeitfenster und Menge für die eigene Fläche, abhaken,
/// Erinnerungen, Mengenrechner (gratis) und der ganze Plan zum Teilen.
struct CareCalendarView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    @AppStorage(CareReminders.storageKey) private var remindersOn = false

    @State private var selected = Calendar.current.component(.month, from: .now)
    @State private var calculatorMaterial: Material?

    private var currentMonth: Int { Calendar.current.component(.month, from: .now) }
    private var year: Int { Calendar.current.component(.year, from: .now) }
    private var southern: Bool { Hemisphere.isSouthern() }
    private var profile: LawnProfile { LawnProfile(answers: OnboardingStore.load()) }
    private var markKeys: Set<String> { Set(marks.map(\.key)) }

    private var allTasks: [CareTask] {
        let latest = checks.first { $0.countsForTraits }
        let problems = Set(latest?.analysis?.problems.map(\.kind) ?? [])
        return CareCalendar.tasks(profile: profile, problems: problems, southern: southern)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    yearProgress
                    monthStrip
                    tasksOfMonth
                    calculatorCard
                    reminderCard
                    if southern {
                        Label(T("calendar.southern"), systemImage: "globe.americas.fill")
                            .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                    Text(T("calendar.source", CareCalendar.tableVersion)).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 110)
            }
            .screenBackground()
            .navigationTitle(T("calendar.title"))
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    ShareLink(item: PlanText.make(tasks: allTasks, profile: profile, year: year)) {
                        Label(T("calendar.share"), systemImage: "square.and.arrow.up")
                    }
                }
            }
            .sheet(item: $calculatorMaterial) { material in
                CalculatorView(material: material)
                    .presentationDetents([.medium, .large])
            }
            .onAppear {
                // Nur für Bildschirmfotos in der CI (`-shotCalc YES`).
                if UserDefaults.standard.bool(forKey: "shotCalc"), calculatorMaterial == nil { calculatorMaterial = .fertilizer }
            }
        }
    }

    private var yearProgress: some View {
        let done = allTasks.filter { CareCalendar.isDone($0, marks: markKeys, year: year) }.count
        let total = max(allTasks.count, 1)
        return Card {
            HStack(spacing: 16) {
                ProgressRing(progress: Double(done) / Double(total), lineWidth: 10)
                    .frame(width: 62, height: 62)
                    .overlay(Text("\(done)").font(.system(.title3, design: .serif, weight: .heavy)))
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("calendar.year", String(year))).font(theme.heading(.headline))
                    Text(T("calendar.year.d", done, allTasks.count)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var monthStrip: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(1...12, id: \.self) { month in
                        monthChip(month).id(month)
                    }
                }
                .padding(.vertical, 2)
            }
            .onAppear { proxy.scrollTo(selected, anchor: .center) }
        }
    }

    private func monthChip(_ month: Int) -> some View {
        let tasks = CareCalendar.tasks(in: month, of: allTasks)
        let isSelected = month == selected
        let focus = tasks.contains { $0.isFocus }
        return Button {
            Haptics.tick()
            withAnimation(.snappy) { selected = month }
        } label: {
            VStack(spacing: 6) {
                Text(MonthName.short(month)).font(theme.font(.subheadline, weight: .bold))
                HStack(spacing: 3) {
                    ForEach(0..<min(tasks.count, 4), id: \.self) { _ in
                        Capsule().frame(width: 4, height: 10)
                    }
                }
                .frame(height: 10)
                .foregroundStyle(isSelected ? theme.onAccent : (focus ? theme.accentSecondary : theme.accent.opacity(0.6)))
            }
            .foregroundStyle(isSelected ? theme.onAccent : Color.primary)
            .frame(width: 58, height: 64)
            .background(isSelected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.cardBackground),
                        in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                if month == currentMonth && !isSelected {
                    RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(theme.accent, lineWidth: 2)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(MonthName.long(month)), \(tasks.count)")
    }

    @ViewBuilder private var tasksOfMonth: some View {
        let tasks = CareCalendar.tasks(in: selected, of: allTasks)
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(MonthName.long(selected), trailing: selected == currentMonth ? T("calendar.now") : nil)
            if tasks.isEmpty {
                Card {
                    Label(T("calendar.rest"), systemImage: "moon.zzz.fill")
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
            }
            ForEach(tasks) { task in taskCard(task) }
        }
    }

    private func taskCard(_ task: CareTask) -> some View {
        let done = CareCalendar.isDone(task, marks: markKeys, year: year)
        let months = task.months.map(MonthName.long)
        let window = months.count > 1 ? "\(months.first ?? "") – \(months.last ?? "")" : (months.first ?? "")
        return Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Image(systemName: task.symbol)
                        .font(.title3)
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 42, height: 42)
                        .background(done ? Color.secondary.opacity(0.5) : theme.accent, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T(task.titleKey)).font(theme.heading(.headline))
                        Text(window).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if task.isFocus { FocusTag() }
                }
                Text(T(task.detailKey)).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                if let material = task.material {
                    Button { calculatorMaterial = material } label: {
                        Label(amountText(material, showTotal: task.id != "soil_test"), systemImage: "scalemass.fill")
                            .font(theme.font(.footnote, weight: .semibold))
                            .foregroundStyle(theme.accent)
                            .multilineTextAlignment(.leading)
                    }
                    .buttonStyle(.plain)
                }
                Button { toggle(task, done: done) } label: {
                    Label(done ? T("calendar.done") : T("calendar.markDone"),
                          systemImage: done ? "checkmark.circle.fill" : "circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondary)
            }
        }
        .opacity(done ? 0.75 : 1)
    }

    private func amountText(_ material: Material, showTotal: Bool) -> String {
        guard showTotal else { return T("calendar.limeAfterTest") }
        let result = Calculator.compute(material, perSquareMeter: PackValue.value(material), area: profile.area)
        let total = Calculator.format(material, total: result.total)
        return material.isWater
            ? T("amount.water", Int(PackValue.value(material)), total, Int(profile.area))
            : T("amount.grams", Int(PackValue.value(material)), total, Int(profile.area))
    }

    private var calculatorCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("calc.title"), systemImage: "scalemass.fill").font(theme.heading(.headline))
                Text(T("calc.sub")).font(theme.font(.caption)).foregroundStyle(.secondary)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(Material.allCases) { material in
                        Button { calculatorMaterial = material } label: {
                            Label(T("material.\(material.rawValue)"), systemImage: material.symbol)
                                .font(theme.font(.subheadline, weight: .semibold))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(10)
                                .background(theme.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var reminderCard: some View {
        Card {
            Toggle(isOn: $remindersOn) {
                VStack(alignment: .leading, spacing: 3) {
                    Label(T("calendar.reminders"), systemImage: "bell.fill").font(theme.font(.headline, weight: .semibold))
                    Text(T("calendar.reminders.d")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
            .tint(theme.accent)
            .onChange(of: remindersOn) { _, on in
                if on { CareReminders.schedule(allTasks) } else { CareReminders.cancelAll() }
            }
        }
    }

    private func toggle(_ task: CareTask, done: Bool) {
        if done {
            let key = CareMark.key(task.id, year)
            for mark in marks where mark.key == key { context.delete(mark) }
        } else {
            context.insert(CareMark(taskID: task.id, year: year))
            Haptics.success()
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}

/// Mengenrechner: Fläche bestätigen, Wert von der Packung einstellen, Gesamtmenge mit Warnung bei zu viel.
struct CalculatorView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let material: Material

    @State private var area: Double = LawnProfile(answers: OnboardingStore.load()).area
    @State private var perSquareMeter: Double = 0

    private var result: Calculator.Result { Calculator.compute(material, perSquareMeter: perSquareMeter, area: area) }
    private var unit: String { material.isWater ? T("calc.unit.water") : T("calc.unit.grams") }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(value: $area, in: 5...20_000, step: area >= 500 ? 50 : 5) {
                        HStack {
                            Text(T("calc.area"))
                            Spacer()
                            Text("\(Int(area)) m²").monospacedDigit().foregroundStyle(.secondary)
                        }
                    }
                    Stepper(value: $perSquareMeter, in: material.range, step: material.step) {
                        HStack {
                            Text(T("calc.per"))
                            Spacer()
                            Text("\(Int(perSquareMeter)) \(unit)").monospacedDigit().foregroundStyle(.secondary)
                        }
                    }
                } footer: {
                    Text(T("calc.per.footer", Int(material.perSquareMeter), unit) + " " + T("calc.per.remember"))
                }
                Section {
                    HStack {
                        Text(T("calc.total")).font(theme.heading(.headline))
                        Spacer()
                        Text(Calculator.format(material, total: result.total))
                            .font(.system(.title, design: .serif, weight: .heavy))
                            .foregroundStyle(theme.accent)
                            .monospacedDigit()
                    }
                    if result.warns {
                        Label(T("calc.warn.\(material.rawValue)"), systemImage: "exclamationmark.triangle.fill")
                            .font(theme.font(.footnote)).foregroundStyle(TraitLevel.weak.color)
                    }
                    Text(T("calc.hint.\(material.rawValue)")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                } footer: {
                    Text(T("calendar.source", CareCalendar.tableVersion))
                }
            }
            .navigationTitle(T("material.\(material.rawValue)"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
            .onAppear { if perSquareMeter == 0 { perSquareMeter = PackValue.value(material) } }
            .onChange(of: perSquareMeter) { _, new in if new > 0 { PackValue.save(new, for: material) } }
        }
    }
}

/// Der Jahresplan als Text zum Teilen oder Drucken (frei, auch ohne Abo).
enum PlanText {
    static func make(tasks: [CareTask], profile: LawnProfile, year: Int) -> String {
        var lines = [T("share.title", String(year)), T("share.sub", Int(profile.area), T("use.\(profile.use.rawValue)")), ""]
        for month in 1...12 {
            let monthTasks = CareCalendar.tasks(in: month, of: tasks)
            guard !monthTasks.isEmpty else { continue }
            lines.append(MonthName.long(month).uppercased())
            for task in monthTasks {
                var line = "• " + T(task.titleKey)
                if let material = task.material, task.id != "soil_test" {
                    let total = Calculator.compute(material, perSquareMeter: PackValue.value(material), area: profile.area).total
                    line += " (" + Calculator.format(material, total: total) + ")"
                }
                lines.append(line)
            }
            lines.append("")
        }
        lines.append(T("calendar.source", CareCalendar.tableVersion))
        return lines.joined(separator: "\n")
    }
}
