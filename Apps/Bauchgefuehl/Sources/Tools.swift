import SwiftUI
import SwiftData
import PhotoCore

/// Alle Werkzeuge der App.
enum Tool: String, CaseIterable, Identifiable, Hashable {
    case contractions, kicks, measure, symptoms, supplement, caffeine
    case appointments, care, bag, plan, names, bump
    case lexicon, checks, report

    var id: String { rawValue }
    var title: String { T("tool.\(rawValue)") }

    var symbol: String {
        switch self {
        case .kicks: return "hand.tap"
        case .contractions: return "stopwatch"
        case .measure: return "scalemass"
        case .symptoms: return "face.smiling"
        case .supplement: return "pills"
        case .caffeine: return "cup.and.saucer"
        case .appointments: return "calendar"
        case .care: return "list.bullet.rectangle"
        case .bag: return "bag"
        case .plan: return "list.clipboard"
        case .names: return "textformat"
        case .bump: return "camera"
        case .lexicon: return "book.closed"
        case .checks: return "fork.knife"
        case .report: return "doc.text"
        }
    }

    /// Plus: Geburtsplan, Namen, Bauchfotos, Bericht. Alles zum Eintragen für die Gesundheit bleibt gratis.
    var isPlus: Bool { [.plan, .names, .bump, .report].contains(self) }

    /// Ab Woche 36 steht der Wehen-Timer an erster Stelle.
    static func putsContractionsFirst(week: Int?) -> Bool { (week ?? 0) >= 36 }

    /// Gesperrt nur ohne Zugang und ohne eigene Einträge: Was sie selbst angelegt hat, bleibt auch nach dem Abo offen.
    static func isLocked(_ tool: Tool, hasAccess: Bool, hasOwnEntries: Bool) -> Bool {
        tool.isPlus && !hasAccess && !hasOwnEntries
    }
}

/// Kurzer Stand unter dem Namen („64,8 kg“, „in 3 Tagen“). Leer, wenn es nichts zu sagen gibt.
@MainActor
enum ToolStatus {
    static func text(_ tool: Tool, context: ModelContext, now: Date = .now) -> String {
        switch tool {
        case .kicks:
            return kicks(all(KickSession.self, context), now: now)
        case .measure:
            let last = all(HealthValue.self, context).filter { $0.kind == .weight }.max { $0.date < $1.date }
            return last.map(MeasureView.text) ?? ""
        case .supplement: return SupplementLog.isTaken(on: now) ? T("status.done") : T("status.open")
        case .caffeine: return T("home.caffeine.value", Caffeine.total(all(CaffeineEntry.self, context), on: now), Caffeine.dailyLimit)
        case .appointments:
            let next = all(Appointment.self, context).filter { $0.date >= now }.min { $0.date < $1.date }
            return next.map { AppointmentText.days(until: $0.date, now: now) } ?? ""
        case .bag, .plan:
            let items = all(ListItem.self, context).filter { $0.list == tool.rawValue }
            let done = items.filter(\.done).count
            return done == 0 ? "" : T("status.of", done, items.count)
        case .contractions, .symptoms, .care, .names, .bump, .lexicon, .checks, .report: return ""
        }
    }

    /// „heute 7“, sonst „gestern 10“. Älteres sagt hier nichts mehr.
    static func kicks(_ sessions: [KickSession], now: Date, calendar: Calendar = CalendarDay.calendar) -> String {
        func sum(_ day: Date) -> Int { sessions.filter { calendar.isDate($0.start, inSameDayAs: day) }.reduce(0) { $0 + $1.count } }
        let today = sum(now)
        if today > 0 { return T("status.today", today) }
        let before = calendar.date(byAdding: .day, value: -1, to: now).map(sum) ?? 0
        return before > 0 ? T("status.yesterday", before) : ""
    }

    static func hasOwnEntries(_ tool: Tool, context: ModelContext) -> Bool {
        switch tool {
        case .plan, .names: return Checklists.hasOwnEntries(all(ListItem.self, context), list: tool.rawValue)
        case .bump: return !all(BumpPhoto.self, context).isEmpty
        default: return false
        }
    }

    private static func all<Model: PersistentModel>(_ type: Model.Type, _ context: ModelContext) -> [Model] {
        (try? context.fetch(FetchDescriptor<Model>())) ?? []
    }
}

/// Zeile eines Werkzeugs; der Stand wird bei jedem Zeigen neu gelesen.
struct ToolRow: View {
    @Environment(\.modelContext) private var context
    let tool: Tool
    var locked = false
    @Environment(DayClock.self) private var day
    @State private var status = ""

    var body: some View {
        let detail = locked ? T("tools.plus") : status
        PassRow(title: tool.title, detail: detail, minHeight: detail.isEmpty ? 44 : 52, locked: locked)
            .onAppear { status = ToolStatus.text(tool, context: context, now: day.now) }
            .onChange(of: day.now) { _, now in status = ToolStatus.text(tool, context: context, now: now) }
    }
}

/// Ziel eines Werkzeugs.
struct ToolDestination: View {
    let tool: Tool
    /// `nil` nach dem Ende der Begleitung: Dann bietet kein Werkzeug mehr eine neue Prüfung an.
    let onScan: (() -> Void)?
    let onOpenCheck: (FoodCheck) -> Void

    var body: some View {
        switch tool {
        case .kicks: KickCounterView()
        case .contractions: ContractionTimerView()
        case .measure: MeasureView(kind: .weight)
        case .symptoms: SymptomsView()
        case .supplement: SupplementView()
        case .caffeine: CaffeineView()
        case .appointments: AppointmentsView()
        case .care: CarePlanView()
        case .bag: ChecklistView(list: "bag")
        case .plan: ChecklistView(list: "plan")
        case .names: ChecklistView(list: "names")
        case .bump: BumpPhotosView()
        case .lexicon: LexiconView(onScan: onScan ?? {})
        case .checks: HistoryView(onScan: onScan, onOpen: onOpenCheck)
        case .report: ReportView()
        }
    }
}
