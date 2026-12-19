import SwiftUI
import SwiftData
import PhotoCore

/// Menü wie im Leitbild, eigene Namen: Heute · Kalender · Verlauf · Ich. Klassische Leiste über die ganze Breite (Kern
/// `classic`, Blindtest v10) ohne Eintragen-Knopf: Er ist auf allen vier Reitern ausgeblendet (`hidesScanButtonOn`).
/// Eintragen geht über den Knopf „Eintragen“ auf Heute und im Kalender (ein Tipp). Vorher: schwebende Pille mit rundem
/// Knopf (glich Leichtraum), dann `quiet` mit eckigem farbigem „+“ in der Mitte (glich GainPlate).
/// `scanLabel`, `scanTitle` und `labelsAllTabs` wirken hier nicht und bleiben für einen Wechsel zurück stehen.
/// Symbole (Blindtest v13: `sun.max`, `chart.bar` und `person.crop.circle` sind genau die Leistensymbole von Ketoblick,
/// nebeneinander wirkten beide Apps wie Geschwister): Heute = Ring mit Punkt (`smallcircle.filled.circle`, gewählt
/// gefüllt): der Punkt ist der Heute-Kreis von Kalender, Bogen und Zeitleiste, der Ring macht ein Umriss-Zeichen daraus wie
/// die drei anderen (Blindtest v15: `circle.fill` wirkte als einziges gefülltes Zeichen wie ein Platzhalter); Kalender = `calendar` (Ketoblick hat keinen Kalender-Reiter); Verlauf = Uhr mit
/// Pfeil (`clock.arrow.circlepath`, „Verlauf“) statt senkrechter Balken; Ich = `person` ohne Kreis. Vorher: Sonne
/// (v11, davor gepunkteter Kreis = Lade-Kreisel). Nicht die Ringelblume: Sie steht schon klein vor dem Datum auf Heute.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "today"
    @State private var entryDay: Date?
    @State private var draft = EntryDraft()
    /// Alle Reiter: Der Knopf der Leiste fehlt überall (Eintragen nur auf Heute und im Kalender).
    private static let allTabs: Set<String> = ["today", "calendar", "history", "me"]

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "smallcircle.filled.circle") {
                    TodayView(onAdd: { entryDay = .now })
                },
                ShellTab(id: "calendar", title: T("tab.calendar"), systemImage: "calendar") {
                    CalendarView(onAdd: { entryDay = $0 })
                },
                ShellTab(id: "history", title: T("tab.history"), systemImage: "clock.arrow.circlepath") {
                    HistoryView()
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person") {
                    MeView()
                }
            ],
            selection: $tab,
            scanLabel: T("entry.add"),
            scanTitle: T("tab.add"),
            hidesScanButtonOn: Self.allTabs,
            labelsAllTabs: true,
            onScan: { entryDay = .now }
        )
        // System-Akzent (Leisten-Knöpfe wie „Fertig“, Auswahlen ohne eigene Farbe) in Text-Koralle statt Knopf-Koralle
        // (Blindtest v19): Die hellere Knopf-Koralle #D0473C trägt weiße Schrift mit 4,5:1, als Text auf dem Grund #F6F7F9
        // aber nur 4,2:1. `coralText` hat dort 5,4:1. Gilt auch in den Blättern, die von hier aus aufgehen.
        .tint(Palette.coralText)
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
