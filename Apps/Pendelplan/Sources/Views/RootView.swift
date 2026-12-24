import SwiftUI
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    // Bleibt beim Sprachwechsel erhalten (die Oberfläche wird dann neu aufgebaut).
    @SceneStorage("pendelplan.tab") private var tab = "today"
    @State private var showScan = false
    @State private var showPlus = false

    private static let tabIDs: Set<String> = ["today", "plan", "expenses", "children", "me"]

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "sun.max") {
                    TodayView(onScan: scan, onOpenTab: { tab = $0 })
                },
                ShellTab(id: "plan", title: T("tab.plan"), systemImage: "calendar") {
                    PlanScreen()
                },
                ShellTab(id: "expenses", title: T("tab.expenses"), systemImage: "eurosign") {
                    ExpensesScreen(onScan: scan)
                },
                ShellTab(id: "children", title: T("tab.children"), systemImage: "person.text.rectangle") {
                    ChildrenScreen()
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person.crop.circle") {
                    MeScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // „Heute“ und „Ausgaben“ haben ihren eigenen Foto-Knopf; ein zweiter schwebender Knopf wäre doppelt.
            hidesScanButtonOn: Self.tabIDs,
            onScan: scan
        )
        .timecardBackground()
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
    private static var sheetTaken = false

    /// Blatt, das ein Bildschirmfoto gleich öffnen soll (`-shotSheet day`); nur einmal und nur für die passende Seite.
    static func takeSheet(_ names: Set<String>) -> String? {
        guard !sheetTaken, let name = UserDefaults.standard.string(forKey: "shotSheet"), names.contains(name) else { return nil }
        sheetTaken = true
        return name
    }

    /// Beispieldaten wie in den Entwürfen: Leo (8) und Mia (5), Jana, 2-2-5-5, Bayern.
    static func seedIfRequested(_ store: DataStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), store.data.plan == nil else { return }
        var data = demoData(today: store.today)
        // `-shotNoExpenses YES`: das Beispiel auf der Ausgaben-Seite zeigen.
        if UserDefaults.standard.bool(forKey: "shotNoExpenses") { data.expenses = [] }
        store.replace(with: data)
    }

    static func demoData(today: CivilDay) -> AppData {
        var data = AppData()
        data.otherParentName = "Jana"
        data.state = .BY
        var leo = Child(name: "Leo", birthday: CivilDay(today.year - 8, 3, 14))
        leo.school = "Grundschule am Park, 2b"
        leo.shoeSize = "33"
        leo.clothingSize = "134"
        leo.doctors = [CareContact(role: T("demo.doctor"), name: "Dr. Weber", phone: "089 123456")]
        var mia = Child(name: "Mia", birthday: CivilDay(today.year - 5, 9, 2))
        mia.school = "Kita Sonnenblume"
        mia.allergies = T("demo.allergy")
        mia.medications = T("demo.medication")
        mia.shoeSize = "28"
        mia.clothingSize = "110"
        mia.doctors = [CareContact(role: T("demo.doctor"), name: "Dr. Weber", phone: "089 123456")]
        mia.contacts = [CareContact(role: T("demo.contact.parent"), name: "Jana", phone: "0170 2204187"),
                        CareContact(role: T("demo.contact"), name: "Oma Gerda", phone: "0170 5550123")]
        mia.sizesMeasured = today.adding(days: -16)
        leo.sizesMeasured = today.adding(days: -16)
        data.children = [leo, mia]
        data.packList = [PackItem(title: T("demo.pack.backpack")), PackItem(title: T("demo.pack.gym"))]
        // Ein Montag vor acht Wochen: so hat auch der Bericht über den Vormonat schon Tage.
        let monday = today.adding(days: -(today.isoWeekday - 1) - 56)
        data.plan = CarePlan(model: .twoTwoFiveFive, start: monday, starter: .me, handoverMinutes: 16 * 60 + 30,
                             handoverPlace: "Kita Sonnenblume")
        data.expenses = [
            Expense(title: T("demo.expense.jacket"), amountCents: 5990, day: today.adding(days: -6), category: .clothing,
                    myShare: 50, paidBy: .me),
            Expense(title: T("demo.expense.kita"), amountCents: 18200, day: today.adding(days: -10), category: .childcare,
                    myShare: 50, paidBy: .other, status: .paid, statusDay: today.adding(days: -3)),
            Expense(title: T("demo.expense.glasses"), amountCents: 12000, day: today.adding(days: -2), category: .health,
                    myShare: 60, paidBy: .me)
        ]
        var evening = FamilyEvent(title: T("demo.event"), day: today.adding(days: 9), startMinutes: 19 * 60)
        evening.responsible = .me
        data.events = [evening]
        let saturday = today.adding(days: 6 - today.isoWeekday + (today.isoWeekday >= 6 ? 7 : 0))
        data.swaps = [SwapRequest(day: saturday, newCaretaker: .other, requestedBy: .other, note: T("demo.swap"))]
        return data
    }
}
