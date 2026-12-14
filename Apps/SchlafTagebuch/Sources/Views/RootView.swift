import SwiftUI
import SwiftData
import PhotoCore

/// Menü wie beim Leitbild: Nacht · Tagebuch · [Gute Nacht] · Verlauf · Ich.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AlarmEngine.self) private var engine
    @Environment(\.modelContext) private var context
    @State private var tab = "night"
    @State private var showNight = false
    @State private var morning: Night?
    @MainActor private static var didSeed = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "night", title: T("tab.night"), systemImage: "moon") {
                    NightHomeView(onSleep: { showNight = true }, onOpenNight: { morning = $0 })
                },
                ShellTab(id: "diary", title: T("tab.diary"), systemImage: "book.closed") {
                    DiaryView(onOpen: { morning = $0 })
                },
                ShellTab(id: "trend", title: T("tab.trend"), systemImage: "chart.bar") {
                    TrendView()
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("sleep.button"),
            scanTitle: T("sleep.button"),
            onScan: { showNight = true }
        )
        .fullScreenCover(isPresented: $showNight) {
            NightFlowView(onFinish: { night in
                showNight = false
                if let night { morning = night }
            })
        }
        .sheet(item: $morning) { night in
            MorningEntryView(night: night)
        }
        .onAppear(perform: prepareForScreenshots)
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab diary`, `-shotOpen morning|night`).
    private func prepareForScreenshots() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        if defaults.bool(forKey: "seedDemo"), !Self.didSeed,
           ((try? context.fetchCount(FetchDescriptor<Night>())) ?? 0) == 0 {
            Self.didSeed = true
            DemoNights.insert(into: context)
        }
        switch defaults.string(forKey: "shotOpen") {
        case "night": showNight = true
        case "morning":
            let latest = try? context.fetch(FetchDescriptor<Night>(sortBy: [SortDescriptor(\.bedtime, order: .reverse)])).first
            morning = latest
        default: break
        }
    }
}
