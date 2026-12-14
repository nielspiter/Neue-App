import SwiftUI
import SwiftData
import PhotoCore

/// Menüleiste nach Design-Abstimmung (Astra Runde 2, Änderung 2): unten nur Heute · Verlauf · Bericht, „Einstellungen“ oben
/// rechts auf jeder Hauptseite (öffnet „Ich“), kein Mittel-Plus. Eintragen ist eine Handlung (Knopf auf Heute und Verlauf), kein Bereich. Eigene Leiste statt `TabShell`,
/// weil der Kern-Leiste immer ein Kamera-/Plus-Knopf gehört.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "today"
    @State private var showEntry = false
    @State private var showSettings = false

    private var tabs: [(id: String, title: String)] {
        [("today", T("tab.today")), ("history", T("tab.history")), ("report", T("tab.report"))]
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button(T("settings.open")) { showSettings = true }
                    .font(Praxis.text(17, .semibold, relativeTo: .callout))
                    .foregroundStyle(Praxis.accent)
                    .frame(minHeight: 44)
                    .padding(.horizontal, Praxis.gutter)
                    .accessibilityIdentifier("settings.open")
            }
            Group {
                switch tab {
                case "history": HistoryView(onAdd: { showEntry = true })
                case "report": ReportView()
                default: TodayView(onAdd: { showEntry = true })
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            wordBar
        }
        .background(Praxis.paper)
        .badgeCelebration(store: badges)
        .sheet(isPresented: $showSettings) { MeView() }
        .sheet(isPresented: $showEntry) {
            EntryView(existing: nil) { tab = "today" }
        }
        .onAppear {
            if let start = UserDefaults.standard.string(forKey: "startTab") {
                if start == "me" { showSettings = true } else { tab = start }
            }
            DemoData.seedIfRequested(context: context)
            if UserDefaults.standard.string(forKey: "shotOpen") == "entry" { showEntry = true }
        }
        .reviewPrompt(core: core, isBusy: showEntry)
    }

    private var wordBar: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.id) { item in
                let on = item.id == tab
                Button {
                    tab = item.id
                } label: {
                    Text(item.title)
                        .font(Praxis.text(17, on ? .bold : .semibold, relativeTo: .callout))
                        .foregroundStyle(on ? Praxis.ink : Praxis.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.top, 10)
                        .frame(maxWidth: .infinity, minHeight: 50, alignment: .top)
                        .overlay(alignment: .top) {
                            Rectangle().fill(on ? Praxis.accent : Color.clear).frame(height: 4)
                        }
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

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES`): erfundene Beispielwerte der letzten zwei Wochen.
@MainActor
enum DemoData {
    static func seedIfRequested(context: ModelContext) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Reading>())) ?? 0) == 0 else { return }
        if TargetRange.load() == nil { TargetRange.save(TargetRange(systolicBelow: 135, diastolicBelow: 85)) }
        for reading in samples() { context.insert(reading) }
        try? context.save()
    }

    static func samples(now: Date = .now, calendar: Calendar = .current) -> [Reading] {
        let sys = [132, 127, 141, 129, 126, 133, 128, 136, 130, 131, 124, 134, 129, 127, 130, 125, 133, 128, 131, 126]
        let dia = [84, 80, 89, 83, 79, 85, 81, 86, 82, 84, 78, 85, 83, 80, 82, 79, 84, 81, 83, 80]
        let pul = [68, 72, 70, 66, 71, 69, 67, 73, 68, 70, 66, 71, 69, 72, 68, 67, 70, 69, 71, 68]
        var result: [Reading] = []
        for i in 0..<sys.count {
            let day = calendar.date(byAdding: .day, value: -(i / 2), to: now) ?? now
            let morning = i % 2 == 0
            let date = calendar.date(bySettingHour: morning ? 7 : 19, minute: morning ? 42 - i : 30 + i, second: 0, of: day) ?? day
            guard date <= now else { continue }
            var tags: Set<ReadingTag> = [.sitting, .leftArm]
            if morning && i % 4 == 0 { tags.insert(.medication) }
            result.append(Reading(date: date, systolic: sys[i], diastolic: dia[i], pulse: pul[i],
                                  weightKg: i == 0 ? 78.4 : nil, tags: tags))
        }
        return result
    }
}
