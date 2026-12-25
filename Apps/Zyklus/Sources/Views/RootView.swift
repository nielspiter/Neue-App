import Combine
import SwiftUI
import SwiftData
import PhotoCore

/// Menü wie im Leitbild, eigene Namen: Heute · Kalender · Verlauf · Ich. Klassische Leiste über die ganze Breite (Kern
/// `classic`, Blindtest v10) ohne Eintragen-Knopf: Er ist auf allen vier Reitern ausgeblendet (`hidesScanButtonOn`).
/// Eintragen geht über den Knopf „Eintragen“ auf Heute und im Kalender (ein Tipp). Vorher: schwebende Pille mit rundem
/// Knopf (glich Leichtraum), dann `quiet` mit eckigem farbigem „+“ in der Mitte (glich GainPlate).
/// `scanLabel`, `scanTitle` und `labelsAllTabs` wirken hier nicht und bleiben für einen Wechsel zurück stehen.
/// Symbole: Heute = Ring mit Punkt, derselbe Punkt, der in der Linie auf „Heute“ für den heutigen Tag steht; Kalender,
/// Verlauf (Uhr mit Pfeil) und Ich als Umriss.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(CycleStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var entryDay: EntryDay?
    /// Alle Reiter: Der Knopf der Leiste fehlt überall (Eintragen nur auf Heute und im Kalender).
    private static let allTabs: Set<String> = ["today", "calendar", "history", "me"]

    struct EntryDay: Identifiable, Equatable {
        let day: Date
        var id: Date { day }
    }

    /// Ändert sich etwas davon, werden die Mitteilungen neu geplant.
    private var reminders: ReminderPlan.Request {
        ReminderPlan.Request(plan: store.plan, settings: store.settings, forecast: store.forecast(Diary.periodSpans(logs)),
                             showsFertile: store.showsFertile(logs), language: AppLanguageChoice.resolvedCode,
                             allowed: store.notificationsAllowed, today: store.today)
    }

    var body: some View {
        @Bindable var store = store
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "smallcircle.filled.circle") {
                    TodayView(onAdd: { entryDay = EntryDay(day: $0) })
                },
                ShellTab(id: "calendar", title: T("tab.calendar"), systemImage: "calendar") {
                    CalendarView(onAdd: { entryDay = EntryDay(day: $0) })
                },
                ShellTab(id: "history", title: T("tab.history"), systemImage: "clock.arrow.circlepath") {
                    HistoryView()
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person") {
                    MeView()
                }
            ],
            selection: $store.tab,
            scanLabel: T("entry.add"),
            scanTitle: T("tab.add"),
            hidesScanButtonOn: Self.allTabs,
            labelsAllTabs: true,
            onScan: { entryDay = EntryDay(day: store.today) }
        )
        // Akzent-Schrift der Systemteile in der dunkleren Text-Koralle (mindestens 4,5:1 auf dem Grund).
        .tint(Palette.coralText)
        .badgeCelebration(store: badges)
        .sheet(item: $entryDay) { entry in
            EntryView(day: entry.day) { entryDay = nil }
        }
        .fullScreenCover(isPresented: $store.showsPaywall) {
            CyclePaywall { store.showsPaywall = false }
        }
        .onAppear {
            if let start = UserDefaults.standard.string(forKey: "startTab") { store.tab = start }
            DemoData.seedIfRequested(context: context)
            store.refreshDay(in: context)
            if UserDefaults.standard.string(forKey: "shotOpen") == "entry" { entryDay = EntryDay(day: store.today) }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            store.refreshDay(in: context)
            Task { await store.refreshPermission() }
        }
        .onReceive(Self.dayChanges) { _ in store.refreshDay(in: context) }
        .task { await store.refreshPermission() }
        .task(id: reminders) { await ReminderPlan.schedule(reminders) }
        .reviewPrompt(core: core, isBusy: entryDay != nil || store.showsPaywall)
        .limitsLargestType()
    }

    /// Mitternacht, gestellte Uhr oder neue Zeitzone, während die App offen ist.
    private static let dayChanges = NotificationCenter.default.publisher(for: .NSCalendarDayChanged)
        .merge(with: NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification),
               NotificationCenter.default.publisher(for: .NSSystemTimeZoneDidChange))
        .receive(on: DispatchQueue.main)
}
