import SwiftUI
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    // Bleibt beim Sprachwechsel erhalten (die Oberfläche wird dann neu aufgebaut).
    @SceneStorage("pendelplan.tab") private var tab = "today"
    @State private var showScan = false

    private static let tabIDs: Set<String> = ["today", "plan", "expenses", "children", "me"]

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "sun.max") {
                    TodayView(onScan: { showScan = true }, onOpenTab: { tab = $0 })
                },
                ShellTab(id: "plan", title: T("tab.plan"), systemImage: "calendar") {
                    PlanScreen()
                },
                ShellTab(id: "expenses", title: T("tab.expenses"), systemImage: "eurosign") {
                    ExpensesScreen(onScan: { showScan = true })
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
            onScan: { showScan = true }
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
        .reviewPrompt(core: core, isBusy: showScan)
        // Pflicht: öffnet die Kamera, wenn der Kern es wünscht (Bildschirmfotos mit `-shotScan YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab plan`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    /// Beispieldaten wie in den Entwürfen: Leo (8) und Mia (5), Jana, 2-2-5-5, Bayern.
    static func seedIfRequested(_ store: DataStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), store.data.plan == nil else { return }
        store.replace(with: demoData(today: .today))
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
        // Montag vor heute als Start, damit die Leiste beide Farben zeigt.
        let monday = today.adding(days: -(today.isoWeekday - 1))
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
        let saturday = today.adding(days: 6 - today.isoWeekday + (today.isoWeekday >= 6 ? 7 : 0))
        data.swaps = [SwapRequest(day: saturday, newCaretaker: .other, requestedBy: .other, note: T("demo.swap"))]
        return data
    }
}
