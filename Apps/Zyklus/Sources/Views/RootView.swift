import SwiftUI
import SwiftData
import PhotoCore

/// Menü wie im Leitbild, eigene Namen: Heute · Kalender · Verlauf · Ich. Ruhige Leiste über die ganze Breite (Kern-`quiet`,
/// Blindtest v9): zwei Reiter links, zwei rechts, Eintragen („+“) als flache orange Taste in der Mitte, auf jedem
/// Reiter erreichbar. Vorher schwebende Pille mit rundem Extraknopf rechts (`floating`), gleich wie bei Leichtraum.
/// `scanTitle` und `labelsAllTabs` wirken nur bei anderen Leisten und bleiben für einen Wechsel zurück stehen.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "today"
    @State private var entryDay: Date?
    @State private var draft = EntryDraft()

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "circle.dotted") {
                    TodayView(onAdd: { entryDay = .now })
                },
                ShellTab(id: "calendar", title: T("tab.calendar"), systemImage: "calendar") {
                    CalendarView(onAdd: { entryDay = $0 })
                },
                ShellTab(id: "history", title: T("tab.history"), systemImage: "chart.bar") {
                    HistoryView()
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person.crop.circle") {
                    MeView()
                }
            ],
            selection: $tab,
            scanLabel: T("entry.add"),
            scanTitle: T("tab.add"),
            labelsAllTabs: true,
            onScan: { entryDay = .now }
        )
        .badgeCelebration(store: badges)
        .sheet(isPresented: Binding(get: { entryDay != nil }, set: { if !$0 { entryDay = nil } })) {
            EntryView(day: entryDay ?? .now, draft: $draft) { entryDay = nil }
        }
        .onAppear {
            if let start = UserDefaults.standard.string(forKey: "startTab") { tab = start }
            DemoData.seedIfRequested(context: context)
            if UserDefaults.standard.string(forKey: "shotOpen") == "entry" { entryDay = .now }
        }
        .reviewPrompt(core: core, isBusy: entryDay != nil)
    }
}
