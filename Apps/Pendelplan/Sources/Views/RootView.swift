import SwiftUI
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    // Bleibt beim Sprachwechsel erhalten (die Oberfläche wird dann neu aufgebaut).
    @SceneStorage("pendelplan.tab") private var tab = "today"
    @State private var showScan = false
    @State private var showPlus = false
    @State private var reminded: RemindedDay?

    private struct RemindedDay: Identifiable {
        let day: CivilDay
        var id: String { day.iso }
    }

    private static let tabIDs: Set<String> = ["today", "plan", "expenses", "children", "me"]

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "house") {
                    TodayView(onScan: scan, onOpenTab: { tab = $0 }).undoBar()
                },
                // Die Zahl sagt, wie viele Anfragen auf eine Antwort warten.
                ShellTab(id: "plan", title: T("tab.plan"), systemImage: "calendar", badge: store.pendingSwaps.count) {
                    PlanScreen().undoBar()
                },
                ShellTab(id: "expenses", title: T("tab.expenses"), systemImage: "banknote") {
                    ExpensesScreen(onScan: scan).undoBar()
                },
                ShellTab(id: "children", title: T("tab.children"), systemImage: "person.text.rectangle") {
                    ChildrenScreen().undoBar()
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person.crop.circle") {
                    MeScreen().undoBar()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // „Heute“ und „Ausgaben“ haben ihren eigenen Foto-Knopf; ein zweiter schwebender Knopf wäre doppelt.
            hidesScanButtonOn: Self.tabIDs,
            onScan: scan
        )
        .pageBackground()
        .onAppear {
            if let start = ScreenshotSupport.startTab, Self.tabIDs.contains(start) { tab = start }
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<DocumentAnalysis, DocumentReviewView>(
                config: AppRecipe.scanConfig(),
                countsAsScan: { $0.isUsable },
                rejection: { analysis in
                    analysis.isUsable ? nil : ScanRejection(title: T("scan.reject.title"), tip: T("scan.reject.tip"))
                },
                onClose: { showScan = false }
            ) { scan in
                DocumentReviewView(image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                                   onRetake: scan.retake, onDone: scan.close)
            }
            .environment(store)
        }
        .plusPage(isPresented: $showPlus)
        .sheet(item: $reminded) { DaySheet(day: $0.day) }
        .onChange(of: ReminderRouter.shared.day, initial: true) { _, day in
            guard let day else { return }
            ReminderRouter.shared.day = nil
            tab = "plan"
            reminded = RemindedDay(day: day)
        }
        .reviewPrompt(core: core, isBusy: showScan || showPlus)
        // Pflicht: öffnet die Kamera, wenn der Kern es wünscht (Bildschirmfotos mit `-shotScan YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    /// Die Foto-Auswertung gehört zu Plus: Ohne Plus kommt die Bezahlseite vor der Kamera, nicht erst nach dem Foto.
    private func scan() {
        if core.gate.canScan { showScan = true } else { showPlus = true }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab plan`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    /// Beispielbrief als Ergebnis, nur im Testbau und nur für Bildschirmfotos (`-shotScan YES`). Sonst nil: Ohne eingerichteten
    /// Dienst meldet der Foto-Ablauf ehrlich, dass keine Auswertung möglich ist, und nichts zählt als verbraucht.
    nonisolated static var sampleLetter: Data? {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "shotScan") else { return nil }
        return Bundle.main.url(forResource: "DemoDocument", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        #else
        return nil
        #endif
    }

    private static var sheetTaken = false

    /// Blatt, das ein Bildschirmfoto gleich öffnen soll (`-shotSheet day`); nur einmal und nur für die passende Seite.
    static func takeSheet(_ names: Set<String>) -> String? {
        guard !sheetTaken, let name = UserDefaults.standard.string(forKey: "shotSheet"), names.contains(name) else { return nil }
        sheetTaken = true
        return name
    }

    /// Fester Tag der Beispieldaten: Dienstag, 9. März 2027.
    nonisolated static let demoDay = CivilDay(2027, 3, 9)

    /// `-seedDemo YES` ersetzt alle Daten durch das Beispiel, `-seedEmpty YES` leert sie; beide stellen die Uhr auf den
    /// Beispieltag (`-shotDay 10` = 10. März), 9:41 Uhr. Nur im Testbau, damit nie echte Einträge überschrieben werden.
    static func seedIfRequested(_ store: DataStore) {
        #if DEBUG
        let defaults = UserDefaults.standard
        let isEmpty = defaults.bool(forKey: "seedEmpty")
        guard isEmpty || defaults.bool(forKey: "seedDemo") else { return }
        let shotDay = defaults.integer(forKey: "shotDay")
        let today = CivilDay(demoDay.year, demoDay.month, shotDay > 0 ? shotDay : demoDay.day)
        store.freeze(at: today.date(minutes: 9 * 60 + 41))
        var data = isEmpty ? AppData() : demoData(today: today)
        // `-shotNoExpenses YES`: das Beispiel auf der Ausgaben-Seite zeigen.
        if defaults.bool(forKey: "shotNoExpenses") { data.expenses = [] }
        // `-shotLetter YES`: die Termine aus dem Beispielbrief sind schon im Plan.
        if defaults.bool(forKey: "shotLetter") { data.events += letterEvents() }
        store.replace(with: data)
        // `-shotUndo YES`: die Zeile „Rückgängig“ nach dem Löschen der ersten Ausgabe.
        if defaults.bool(forKey: "shotUndo"), let first = data.expenses.first?.id {
            store.remove(T("undo.expense")) { $0.expenses.removeAll { $0.id == first } }
        }
        #endif
    }

    /// Beispielfamilie wie in den Entwürfen: Leo (8) und Mia (5), Jana, 2-2-5-5, Bayern.
    static func demoData(today: CivilDay = demoDay) -> AppData {
        var data = AppData()
        data.ownName = "Alex"
        data.otherParentName = "Jana"
        data.state = .BY
        let children = demoChildren()
        data.children = children
        var plan = CarePlan(model: .twoTwoFiveFive, start: CivilDay(2027, 1, 4), starter: .me, handoverMinutes: 16 * 60 + 30)
        plan.handoverPlace = T("demo.place")
        data.plan = plan
        // Am Vortag der Übergabe ist der Rucksack schon gepackt, am Tag selbst alles.
        let next = CivilDay(2027, 3, 10)
        data.packList = [PackItem(title: T("demo.pack.backpack"), checkedFor: next),
                         PackItem(title: T("demo.pack.gym"), checkedFor: today >= next ? next : nil)]
        data.expenses = demoExpenses(children)
        var swap = SwapRequest(day: CivilDay(2027, 3, 20), newCaretaker: .other, requestedBy: .other, note: T("demo.swap"))
        swap.returnDay = CivilDay(2027, 3, 27)
        swap.createdAt = CivilDay(2027, 3, 8).date(minutes: 19 * 60)
        data.swaps = [swap]
        data.handoverReminder = true
        return data
    }

    private static func letterEvents() -> [FamilyEvent] {
        guard let url = Bundle.main.url(forResource: "DemoDocument", withExtension: "json"), let file = try? Data(contentsOf: url),
              let letter = try? JSONDecoder().decode(DocumentAnalysis.self, from: file) else { return [] }
        return letter.events.map { EventDraft($0, today: demoDay).event }
    }

    private static func demoChildren() -> [Child] {
        var leo = Child(name: "Leo", birthday: CivilDay(2018, 6, 14))
        leo.school = T("demo.school")
        leo.shoeSize = "33"
        leo.clothingSize = "134"
        var mia = Child(name: "Mia", birthday: CivilDay(2021, 9, 2))
        mia.school = "Kita Sonnenblume"
        mia.allergies = T("demo.allergy")
        mia.shoeSize = "28"
        mia.clothingSize = "110"
        return [leo, mia].map { child in
            var child = child
            child.doctors = [CareContact(role: T("demo.doctor"), name: "Dr. Weber", phone: "089 123456")]
            child.contacts = [CareContact(role: T("demo.contact.parent"), name: "Jana", phone: "0170 2204187"),
                              CareContact(role: T("demo.contact"), name: "Oma Gerda", phone: "0170 5550123")]
            child.sizesMeasured = CivilDay(2027, 2, 20)
            child.updatedAt = CivilDay(2027, 2, 20).date(minutes: 18 * 60)
            return child
        }
    }

    private static func demoExpenses(_ children: [Child]) -> [Expense] {
        var glasses = Expense(title: T("demo.expense.glasses"), amountCents: 12000, day: CivilDay(2027, 3, 6), category: .health,
                              myShare: 60, paidBy: .me)
        var jacket = Expense(title: T("demo.expense.jacket"), amountCents: 5990, day: CivilDay(2027, 3, 3), category: .clothing,
                             myShare: 50, paidBy: .me)
        jacket.childIDs = [children[0].id]
        glasses.childIDs = [children[1].id]
        let fees = [CivilDay(2027, 3, 1), CivilDay(2027, 2, 1)].map { day in
            Expense(title: T("demo.expense.kita", Fmt.monthName(day)), amountCents: 18200, day: day, category: .childcare,
                    myShare: 50, paidBy: .other, status: .paid, statusDay: day.adding(days: 2))
        }
        return [glasses, jacket] + fees
    }
}
