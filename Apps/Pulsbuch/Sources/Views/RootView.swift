import SwiftUI
import SwiftData
import PhotoCore

/// Menü wie im Leitbild, eigene Namen: Heute · Verlauf · [+ Eintragen] · Bericht · Ich (Entwurf Leiste-A1, Beschriftung aus Leiste-B1).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "today"
    @State private var showEntry = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "house") {
                    TodayView(onAdd: { showEntry = true })
                },
                ShellTab(id: "history", title: T("tab.history"), systemImage: "list.bullet") {
                    HistoryView()
                },
                ShellTab(id: "report", title: T("tab.report"), systemImage: "chart.xyaxis.line") {
                    ReportView()
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person.crop.circle") {
                    MeView()
                }
            ],
            selection: $tab,
            scanLabel: T("entry.add"),
            scanTitle: T("tab.add"),
            onScan: { showEntry = true }
        )
        .badgeCelebration(store: badges)
        .sheet(isPresented: $showEntry) {
            EntryView(existing: nil) { tab = "today" }
        }
        .onAppear {
            if let start = UserDefaults.standard.string(forKey: "startTab") { tab = start }
            DemoData.seedIfRequested(context: context)
            if UserDefaults.standard.string(forKey: "shotOpen") == "entry" { showEntry = true }
        }
        .reviewPrompt(core: core, isBusy: showEntry)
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
