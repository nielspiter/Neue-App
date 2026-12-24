import SwiftUI
import SwiftData
import PhotoCore

/// Unten nur Heute · Verlauf · Bericht, „Einstellungen“ oben rechts auf jeder Hauptseite. Eintragen ist eine Handlung (der eine
/// Knopf auf Heute und Verlauf), kein Bereich. Eigene Leiste statt `TabShell`, weil der Kern-Leiste immer ein Mittelknopf gehört.
/// Bei mehreren Personen steht oben links, wessen Werte zu sehen sind.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(People.self) private var people
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Query(sort: \Reading.date, order: .reverse) private var everyone: [Reading]
    @State private var tab = "today"
    @State private var sheet: Page?

    enum Page: String, Identifiable {
        case entry, settings, guide
        var id: String { rawValue }
    }

    private var tabs: [(id: String, title: String)] {
        [("today", T("tab.today")), ("history", T("tab.history")), ("report", T("tab.report"))]
    }

    /// Messungen der angezeigten Person, neueste zuerst.
    private var readings: [Reading] { everyone.filter { $0.person == people.activeID } }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            Group {
                switch tab {
                case "history": HistoryView(readings: readings, onAdd: { sheet = .entry })
                case "report": ReportView(readings: readings)
                default: TodayView(readings: readings, onAdd: { sheet = .entry }, onGuide: { sheet = .guide })
                }
            }
            // Andere Person oder andere Schriftgröße: Seite frisch aufbauen.
            .id("\(people.activeID)-\(dynamicTypeSize)")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .readableWidth()
            wordBar
        }
        .background(Praxis.paper)
        .badgeCelebration(store: badges)
        .sheet(item: $sheet) { page in
            switch page {
            case .entry: EntryView(existing: nil) { tab = "today" }
            case .settings: MeView()
            case .guide: MeasuringGuideView()
            }
        }
        .onAppear(perform: start)
        .task { await HealthSync.importNew(into: context) }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { await HealthSync.importNew(into: context) }
            // Mitteilungen inzwischen in den iPhone-Einstellungen erlaubt: Erinnerungen nachholen.
            ReminderScheduler.apply(ask: false)
        }
        .reviewPrompt(core: core, isBusy: sheet != nil)
    }

    /// Startargumente für automatische Bildschirmfotos.
    private func start() {
        let defaults = UserDefaults.standard
        DemoData.seedIfRequested(context: context, people: people)
        if let wanted = defaults.string(forKey: "startTab") {
            if wanted == "me" { sheet = .settings } else { tab = wanted }
        }
        switch defaults.string(forKey: "shotOpen") {
        case "entry": sheet = .entry
        case "guide": sheet = .guide
        default: break
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            if people.hasSeveral {
                Menu {
                    ForEach(people.list) { person in
                        Button { people.select(person.id) } label: {
                            if person.id == people.activeID { Label(person.title, systemImage: "checkmark") } else { Text(person.title) }
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(people.active.title).lineLimit(1)
                        Image(systemName: "chevron.down").font(.system(size: 12, weight: .semibold)).accessibilityHidden(true)
                    }
                    .font(Praxis.text(17, .semibold, relativeTo: .callout, max: 28))
                    .foregroundStyle(Praxis.ink)
                    .frame(minHeight: 44)
                }
                .accessibilityLabel(T("people.shown", people.active.title))
                .accessibilityIdentifier("people.menu")
            }
            Spacer(minLength: 0)
            Button { sheet = .settings } label: {
                Text(T("settings.open")).lineLimit(1).minimumScaleFactor(0.7)
                    .font(Praxis.text(17, .regular, relativeTo: .callout, max: 28))
                    .foregroundStyle(Praxis.accent)
                    .frame(minHeight: 44)
            }
            .accessibilityIdentifier("settings.open")
        }
        .padding(.horizontal, Praxis.gutter)
    }

    private var wordBar: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.id) { item in
                let on = item.id == tab
                Button {
                    tab = item.id
                } label: {
                    Text(item.title)
                        .font(Praxis.text(17, on ? .semibold : .regular, relativeTo: .callout, max: 24))
                        .foregroundStyle(on ? Praxis.ink : Praxis.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.top, 10)
                        .frame(maxWidth: .infinity, minHeight: 50, alignment: .top)
                        .overlay(alignment: .top) {
                            Rectangle().fill(on ? Praxis.accent : Color.clear).frame(width: 36, height: 2)
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? [.isSelected] : [])
                .accessibilityIdentifier("tab.\(item.id)")
            }
        }
        .padding(.horizontal, 8)
        .background(Praxis.card)
        .overlay(alignment: .top) { Rectangle().fill(Praxis.line).frame(height: Praxis.border) }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES`): erfundene Beispielwerte der letzten drei Wochen.
@MainActor
enum DemoData {
    static func seedIfRequested(context: ModelContext, people: People) {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        if UserDefaults.standard.bool(forKey: "shotPeople"), !people.hasSeveral {
            people.add(name: "Helga")
            people.select(Person.mainID)
        }
        guard ((try? context.fetchCount(FetchDescriptor<Reading>())) ?? 0) == 0 else { return }
        if people.active.target == nil {
            people.setTarget(TargetRange(systolicBelow: 135, diastolicBelow: 85), for: Person.mainID)
        }
        ReminderPlan().save()
        for reading in samples() { context.insert(reading) }
        try? context.save()
        #endif
    }

    static func samples(now: Date = .now, calendar: Calendar = .current) -> [Reading] {
        let upper = [132, 135, 127, 141, 137, 129, 126, 133, 128, 136, 130, 131, 124, 134]
        let lower = [84, 86, 80, 89, 87, 83, 79, 85, 81, 86, 82, 84, 78, 85]
        let beats = [68, 70, 72, 70, 69, 66, 71, 69, 67, 73, 68, 70, 66, 71]
        var result: [Reading] = []
        for index in 0..<60 {
            // Je Tag vier Werte: zwei morgens, zwei abends, mit einer Minute Abstand.
            let day = calendar.date(byAdding: .day, value: -(index / 4), to: now) ?? now
            let isMorning = index % 4 < 2
            let minute = (isMorning ? 38 : 24) + (index / 4) % 9 + index % 2
            let date = calendar.date(bySettingHour: isMorning ? 7 : 19, minute: minute, second: 0, of: day) ?? day
            // Heute nur, was schon war; an manchen Abenden fehlt etwas, wie im echten Leben.
            guard date <= now, index % 23 != 11 else { continue }
            var tags: Set<ReadingTag> = [.sitting, .leftArm]
            if index % 17 == 5 { tags.insert(.stressed) }
            let shift = index / 14
            result.append(Reading(date: date, systolic: upper[index % 14] + shift, diastolic: lower[index % 14] + shift,
                                  pulse: beats[index % 14], weightKg: index == 0 ? 78.4 : nil, tags: tags))
        }
        return result
    }
}
