import SwiftUI
import SwiftData
import UIKit
import UniformTypeIdentifiers
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(AppLang.key) private var language = ""
    @Query private var cases: [LetterCase]

    @State private var tab = "home"
    @State private var showScan = false
    @State private var session = ResultSession()
    /// Seiten aus einem PDF statt der Kamera.
    @State private var pdfPages: [UIImage] = []
    @State private var importAfterScan = false
    @State private var showImporter = false
    @State private var pdfFailed = false
    @State private var pdfLeftOut = 0

    private var tabs: [BarTab] {
        [
            BarTab(id: "home", title: T("tab.home"), symbol: "text.alignleft"),
            BarTab(id: "letters", title: T("tab.letters"), symbol: "doc.text"),
            BarTab(id: "help", title: T("tab.help"), symbol: "questionmark.circle"),
            BarTab(id: "profile", title: T("tab.profile"), symbol: "person")
        ]
    }

    var body: some View {
        BarShell(tabs: tabs, selection: $tab, scanTitle: T("tab.photo"), scanLabel: T("scan.button"), onScan: { showScan = true }) { id in
            page(id).id(language)
        }
        .tint(Palette.ink)
        .overlay(alignment: .top) {
            if !showScan, let badge = badges.justUnlocked {
                BadgeSlip(badge: badge) { badges.justUnlocked = nil }
            }
        }
        .animation(.easeOut(duration: 0.3), value: badges.justUnlocked?.id)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        }
        .task {
            // Erinnerungen an den Stand der Briefe angleichen (z. B. nachträglich erlaubt).
            for item in cases where item.modelContext != nil && !item.isClosed { await ReminderPlan.sync(item) }
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: scanClosed) { scanFlow }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.pdf]) { result in
            switch result {
            case .success(let url): open(url)
            case .failure: pdfFailed = true
            }
        }
        .alert(T("pdf.failed.title"), isPresented: $pdfFailed) {
            Button(T("common.ok"), role: .cancel) {}
        } message: {
            Text(T("pdf.failed.body"))
        }
        .alert(T("pdf.long.title"), isPresented: Binding(get: { pdfLeftOut > 0 }, set: { if !$0 { pdfLeftOut = 0 } })) {
            Button(T("pdf.long.ok")) { showScan = true }
            Button(T("common.cancel"), role: .cancel) { pdfPages = [] }
        } message: {
            Text(T("pdf.long.body", PDFPages.limit, pdfLeftOut))
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    @ViewBuilder
    private func page(_ id: String) -> some View {
        switch id {
        case "letters": LettersView().tellsSaveProblems()
        case "help": HelpView()
        case "profile": ProfileScreen()
        default: HomeView(onScan: { showScan = true }, onImport: { showImporter = true }, onShowAll: { tab = "letters" }).tellsSaveProblems()
        }
    }

    /// Vor dem ersten Foto fragt Briefklar auf der eigenen Seite, unter denselben Bedingungen wie der Kern.
    private var asksConsent: Bool {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "shotScan") && !defaults.bool(forKey: "shotConsent") { return false }
        if defaults.string(forKey: "shotCamera") == "denied" || defaults.bool(forKey: "shotCameraPreview") { return false }
        return !core.hasAIConsent && core.gate.canScan
    }

    @ViewBuilder
    private var scanFlow: some View {
        if !AppRecipe.canExplain(core) {
            UnavailablePage { showScan = false }
        } else if asksConsent {
            ConsentPage(onAgree: { withAnimation { core.giveAIConsent() } }, onDecline: { showScan = false })
                .transition(.opacity)
        } else {
            photoFlow
        }
    }

    private var photoFlow: some View {
        ScanFlowView<LetterAnalysis, AnyView>(
            config: AppRecipe.scanConfig(onPDF: choosePDF),
            presetImages: pdfPages,
            countsAsScan: { $0.isUsable },
            onClose: { showScan = false }
        ) { scan in
            AnyView(
                LetterResultView(
                    images: ScreenshotSupport.missed(scan.images), output: scan.output, isDemo: scan.isDemo && !ScreenshotSupport.savesSample, captureID: scan.captureID, session: session,
                    onRetake: scan.retake, onPDF: choosePDF, question: scan.question, asksLeft: scan.reanalysesLeft, onAsk: scan.ask, onClose: scan.close
                )
                .id(scan.question ?? "")
                .tellsSaveProblems()
            )
        }
    }

    /// Statt eines Fotos ein PDF: Der Ablauf schließt sich, danach öffnet sich die Dateiauswahl.
    private func choosePDF() {
        importAfterScan = true
        showScan = false
    }

    private func scanClosed() {
        pdfPages = []
        guard importAfterScan else { return }
        importAfterScan = false
        showImporter = true
    }

    private func open(_ url: URL) {
        guard let result = PDFPages.load(url) else {
            pdfFailed = true
            return
        }
        pdfPages = result.images
        if result.leftOut > 0 { pdfLeftOut = result.leftOut } else { showScan = true }
    }
}

/// Der Dienst zum Erklären ist nicht erreichbar eingerichtet: ehrliche Meldung statt Kamera. Nichts wird gesendet oder gezählt.
struct UnavailablePage: View {
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                BigText(T("unavailable.title"))
                Text(T("unavailable.body")).font(.post(size: 18)).foregroundStyle(Palette.ink).lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Post.margin)
        }
        .safeAreaInset(edge: .top, spacing: 0) { TopBar(symbol: "xmark", label: T("common.close"), action: onClose) }
        .safeAreaInset(edge: .bottom, spacing: 0) { FootBar { Button(T("common.close"), action: onClose).buttonStyle(.ink) } }
        .background(Palette.surface.ignoresSafeArea())
    }
}

struct BarTab: Identifiable, Equatable {
    let id: String
    let title: String
    let symbol: String
}

/// Leiste unten: vier Seiten mit Zeichen und Wort, in der Mitte „Foto“.
struct BarShell<Page: View>: View {
    let tabs: [BarTab]
    @Binding var selection: String
    let scanTitle: String
    let scanLabel: String
    let onScan: () -> Void
    @ViewBuilder let page: (String) -> Page
    @State private var visited: Set<String> = []
    @State private var keyboardShown = false

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                // Besuchte Bereiche bleiben erhalten: Ein offener Brief ist nach einem Blick in die Hilfe noch da.
                ForEach(tabs) { tab in
                    if tab.id == selection || visited.contains(tab.id) {
                        page(tab.id)
                            .opacity(tab.id == selection ? 1 : 0)
                            .allowsHitTesting(tab.id == selection)
                            .accessibilityHidden(tab.id != selection)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if !keyboardShown { bar }
        }
        .background(Palette.surface.ignoresSafeArea())
        .onChange(of: selection, initial: true) { _, new in visited.insert(new) }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in keyboardShown = true }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in keyboardShown = false }
    }

    private var bar: some View {
        HStack(spacing: 0) {
            ForEach(tabs.prefix(2)) { item($0) }
            Button {
                Haptics.tap()
                onScan()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "camera").font(.system(size: 19, weight: .medium))
                    Text(scanTitle).font(.post(fixed: 17)).lineLimit(1).fixedSize()
                }
                .foregroundStyle(Palette.onInk)
                .padding(.horizontal, 16)
                .frame(minWidth: 104, minHeight: 48)
                .background(Palette.button, in: Capsule())
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(scanLabel)
            .accessibilityShowsLargeContentViewer { Label(scanTitle, systemImage: "camera") }
            ForEach(tabs.dropFirst(2)) { item($0) }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .overlay(alignment: .top) { Rule() }
        .background(Palette.surface.ignoresSafeArea(edges: .bottom))
    }

    private func item(_ tab: BarTab) -> some View {
        let isOn = tab.id == selection
        return Button { selection = tab.id } label: {
            VStack(spacing: 4) {
                Image(systemName: tab.symbol).font(.system(size: 20, weight: isOn ? .semibold : .regular)).frame(height: 24)
                Text(tab.title).font(.post(fixed: 12, strong: isOn)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(isOn ? Palette.ink : Palette.soft)
            .frame(maxWidth: .infinity, minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
        .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.symbol) }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab letters`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// `-shotAsk YES`: Nachfragen auch im Beispiel zeigen (sonst nur bei echten Briefen).
    static var showsAsk: Bool { UserDefaults.standard.bool(forKey: "shotAsk") }
    /// `-shotPart words|receipt|deadline|facts|reply|ask|other`: diese Unterseite des Briefs öffnen.
    static var firstStops: [Stop] {
        let name = UserDefaults.standard.string(forKey: "shotPart")
        if name == "other" { return [.other(0)] }
        return name.flatMap(LetterPart.init(rawValue:)).map { [.part($0)] } ?? []
    }
    /// `-shotWriter YES`: „Als Brief schreiben“ gleich öffnen.
    static var opensWriter: Bool { UserDefaults.standard.bool(forKey: "shotWriter") }
    /// `-shotSample court|misread|scam|termination|landlord|undated|deposit|qrcode|unclear|over|stated|french|pin|maybe|covered|office|overpay|payover|notice`: dieser Beispielbrief statt des Steuerbescheids. Nur in Testfassungen.
    static var sample: String {
        #if DEBUG
        return UserDefaults.standard.string(forKey: "shotSample") ?? ""
        #else
        return ""
        #endif
    }
    /// `-shotHome later|done`: Start ohne Tag in den nächsten zwei Wochen oder ganz ohne offenen Brief.
    static var home: String {
        #if DEBUG
        return UserDefaults.standard.string(forKey: "shotHome") ?? ""
        #else
        return ""
        #endif
    }
    /// `-shotDeposit yes|no`: Antwort auf „Lag der Brief bei der Post?“
    static var deposit: ArrivalChoice.Answer { UserDefaults.standard.string(forKey: "shotDeposit").flatMap { ArrivalChoice.Answer(rawValue: $0) } ?? .open }
    /// `-shotLater 6`: Auf der Ankunftsseite ist schon ein Tag angetippt, so viele Tage nach dem Vorschlag.
    static var laterDays: Int? { (UserDefaults.standard.object(forKey: "shotLater") as? String).flatMap { Int($0) } }
    /// Der Beispielbrief, den `-shotOpen YES` öffnet.
    static func isOpened(_ item: LetterCase) -> Bool {
        // Die übrigen Beispielbriefe sind immer mindestens vier Tage alt.
        item.createdAt > Date.now.addingTimeInterval(-2 * 24 * 3600)
    }

    /// Beispielbriefe für die Fälle, in denen eine falsche Aussage teuer wäre. Nur für Fotos und Tests, deshalb deutsch.
    static func variant(_ name: String, of demo: LetterAnalysis) -> LetterAnalysis {
        var letter = demo
        if name == "undated" {
            letter.letterDate = ""
            letter.note = "Das Datum des Briefs ist auf dem Foto nicht zu lesen."
            return letter
        }
        if name == "covered" {
            letter.letterDate = ""
            letter.coveredRaw = ["letter_date", "amount"]
            return letter
        }
        if ["deposit", "over", "stated"].contains(name) {
            // „over“: Der sichere Tag ist seit einigen Tagen vorbei, auch über Weihnachten.
            if name == "over" { letter.letterDate = Letters.dayString(Calendar.current.date(byAdding: .day, value: -37, to: .now) ?? .now) }
            letter.sender = .init(name: "Bezirkshauptmannschaft Muster", kind: "authority")
            letter.subject = "Bescheid"
            letter.deadline.quote = "Gegen diesen Bescheid kann binnen vier Wochen nach Zustellung Beschwerde erhoben werden."
            letter.deadline.kind = "objection"
            letter.deadline.basis = "after_receipt"
            letter.deadline.periodAmount = 4
            letter.deadline.periodUnit = "weeks"
            letter.otherDeadlinesRaw = nil
            return letter
        }
        if name == "payover" {
            // Der sichere Tag der Zahlung ist seit einigen Tagen vorbei: heute klären.
            letter.letterDate = Letters.dayString(Calendar.current.date(byAdding: .day, value: -37, to: .now) ?? .now)
            return letter
        }
        if name == "overpay" {
            // Der Einspruch ist sicher vorbei, die Nachzahlung kommt noch.
            let sent = Calendar.current.date(byAdding: .day, value: -36, to: .now) ?? .now, until = Calendar.current.date(byAdding: .day, value: 6, to: .now) ?? .now
            letter.letterDate = Letters.dayString(sent)
            letter.deadline.kind = "objection"
            letter.deadline.basis = "after_receipt"
            letter.deadline.periodAmount = 1
            letter.deadline.periodUnit = "months"
            letter.deadline.quote = "Gegen diesen Bescheid kann innerhalb eines Monats nach Bekanntgabe Einspruch eingelegt werden."
            letter.deadline.action = "Einspruch einlegen"
            letter.deadline.description = "Einspruch einlegen, wenn du nicht einverstanden bist."
            letter.amounts = [.init(label: "Nachzahlung", value: 412, currency: "EUR", uncertain: false)]
            letter.inOneSentenceRaw = "Du musst 412 € Steuern nachzahlen."
            letter.summary = "Das Finanzamt hat deine Steuer berechnet. Du musst 412 € nachzahlen."
            var pay = letter.deadline
            pay.kind = "pay"
            pay.basis = "fixed_date"
            pay.date = Letters.dayString(until)
            pay.periodAmount = 0
            pay.periodUnit = "none"
            pay.quote = "Bitte zahlen Sie 412,00 € bis zum \(printed(6))."
            pay.action = "412 € zahlen"
            pay.description = "412 € an das Finanzamt zahlen."
            letter.otherDeadlinesRaw = [pay]
            return letter
        }
        if name == "unclear" {
            letter.sender = .init(name: "Jobcenter Musterstadt", kind: "job_center")
            letter.subject = "Bescheid"
            letter.deadline.kind = "objection"
            letter.deadline.action = ""
            letter.deadline.description = ""
            letter.deadline.quote = "Sie haben Widerspruch erhoben. Gegen diesen Bescheid können Sie innerhalb eines Monats nach Bekanntgabe vorgehen."
            letter.otherDeadlinesRaw = nil
            letter.inOneSentenceRaw = "Das Jobcenter hat über deinen Antrag entschieden."
            letter.summary = "Das Jobcenter hat entschieden. Bist du nicht einverstanden, kannst du dich wehren."
            letter.amounts = []
            letter.steps = []
            letter.reply = .init(needed: false, subject: "", body: "")
            return letter
        }
        guard ["office", "notice", "french", "pin", "maybe", "qrcode", "court", "misread", "scam", "termination", "landlord"].contains(name) else { return demo }
        letter.otherDeadlinesRaw = nil
        letter.amounts = []
        letter.references = []
        letter.keyPoints = []
        letter.terms = []
        letter.steps = []
        letter.ifIgnoredRaw = nil
        letter.reply = .init(needed: false, subject: "", body: "")
        letter.help = .init(level: "none", topic: "social", reason: "")
        switch name {
        case "court", "misread":
            letter.sender = .init(name: "Jobcenter Musterstadt", kind: "job_center")
            letter.subject = "Widerspruchsbescheid"
            letter.inOneSentenceRaw = "Dein Widerspruch wurde abgelehnt."
            letter.summary = "Das Jobcenter hat deinen Widerspruch abgelehnt. Bist du nicht einverstanden, kannst du klagen."
            letter.deadline.kind = "objection"
            letter.deadline.action = "Klage erheben"
            letter.deadline.description = "Klage erheben, wenn du nicht einverstanden bist."
            letter.deadline.quote = "Gegen diesen Bescheid kann innerhalb eines Monats nach Bekanntgabe Klage beim Sozialgericht Musterstadt erhoben werden."
            letter.references = [.init(label: "BG-Nummer", value: "12345//0067890", uncertain: false)]
            // Eine Ziffer der Kontonummer falsch gelesen: nur ein Hinweis, kein Verdacht.
            if name == "misread" { letter.references.append(.init(label: "IBAN", value: "DE89 3704 0044 0532 0130 01", uncertain: false)) }
        case "scam":
            letter.sender = .init(name: "Muster Forderungen", kind: "debt_collector")
            letter.letterType = "warning"
            letter.subject = "Letzte Zahlungsaufforderung"
            letter.inOneSentenceRaw = "Du musst sofort 490 € zahlen."
            letter.summary = "Du sollst sofort 490 € mit Gutscheinkarten zahlen."
            letter.ifIgnoredRaw = "Dir wird mit Pfändung gedroht."
            letter.steps = [.init(title: "490 € zahlen", detail: "Gutscheinkarten kaufen")]
            letter.deadline.kind = "pay"
            letter.deadline.basis = "fixed_date"
            letter.deadline.date = ""
            letter.deadline.periodAmount = 0
            letter.deadline.periodUnit = "none"
            letter.deadline.action = "490 € zahlen"
            letter.deadline.description = "490 € zahlen"
            letter.deadline.quote = "Zahlen Sie unverzüglich 490,00 € per Gutscheinkarte."
            letter.amounts = [.init(label: "Zu zahlen", value: 490, currency: "EUR", uncertain: false)]
            letter.scamSignsRaw = ["Der Brief verlangt eine Zahlung mit Gutscheinkarten.", "Der Kontoinhaber heißt anders als der Absender."]
        case "french":
            letter.sender = .init(name: "Office cantonal Exemple", kind: "authority")
            letter.subject = "Entscheid auf Französisch"
            letter.inOneSentenceRaw = "Das Amt hat entschieden. Bist du nicht einverstanden, kannst du dich wehren."
            letter.summary = "Das Amt hat über deinen Antrag entschieden."
            letter.deadline.kind = "objection"
            letter.deadline.basis = "after_receipt"
            letter.deadline.periodAmount = 30
            letter.deadline.periodUnit = "days"
            letter.deadline.action = ""
            letter.deadline.description = ""
            letter.deadline.quote = "Un recours peut être formé contre cette décision dans les 30 jours suivant sa notification."
        case "pin":
            letter.sender = .init(name: "Polizei Musterstadt", kind: "police")
            letter.letterType = "request"
            letter.subject = "Vorladung"
            letter.inOneSentenceRaw = "Du sollst zurückrufen und deine PIN nennen."
            letter.summary = "Der Absender lädt dich vor und will vorher am Telefon deine PIN wissen."
            letter.steps = [.init(title: "Zurückrufen", detail: "PIN nennen")]
            letter.deadline.kind = "none"
            letter.deadline.basis = "none"
            letter.deadline.quote = ""
            letter.deadline.action = ""
            letter.deadline.description = ""
            letter.scamSignsRaw = ["Du sollst am Telefon deine PIN nennen."]
        case "maybe":
            letter.sender = .init(name: "Muster GmbH", kind: "employer")
            letter.letterType = "other"
            letter.subject = "Ihr letzter Arbeitstag"
            letter.inOneSentenceRaw = "Dein letzter Arbeitstag ist der 31. März."
            letter.summary = "Dein letzter Arbeitstag ist der 31. März. Bitte gib deinen Ausweis ab."
            letter.deadline.kind = "none"
            letter.deadline.basis = "none"
            letter.deadline.quote = ""
            letter.deadline.action = ""
            letter.deadline.description = ""
        case "notice":
            letter.sender = .init(name: "Muster GmbH", kind: "employer")
            letter.letterType = "other"
            letter.subject = "Schreiben der Personalabteilung"
            letter.inOneSentenceRaw = "Dein Arbeitgeber lädt dich zu einem Gespräch ein."
            letter.summary = "Dein Arbeitgeber möchte mit dir über die nächsten Monate sprechen."
            letter.deadline.kind = "none"
            letter.deadline.basis = "none"
            letter.deadline.quote = ""
            letter.deadline.action = ""
            letter.deadline.description = ""
        case "office":
            let until = Calendar.current.date(byAdding: .day, value: 12, to: .now) ?? .now
            letter.sender = .init(name: "Krankenkasse Muster", kind: "health_insurance")
            letter.letterType = "request"
            letter.subject = "Fragebogen Familienversicherung"
            letter.inOneSentenceRaw = "Die Krankenkasse braucht einen Fragebogen von dir."
            letter.summary = "Die Krankenkasse prüft, ob dein Kind weiter mitversichert ist. Dafür braucht sie einen Fragebogen."
            letter.steps = [.init(title: "QR-Code scannen", detail: "Fragebogen ausfüllen"), .init(title: "Bestätigung aufheben", detail: "Kopie zu deinen Unterlagen legen.")]
            letter.deadline.kind = "submit_documents"
            letter.deadline.basis = "fixed_date"
            letter.deadline.date = Letters.dayString(until)
            letter.deadline.periodAmount = 0
            letter.deadline.periodUnit = "none"
            letter.deadline.isEstimated = false
            letter.deadline.action = "Fragebogen über den QR-Code ausfüllen"
            letter.deadline.description = "Fragebogen über den QR-Code ausfüllen."
            letter.deadline.quote = "Bitte füllen Sie den Fragebogen bis zum \(printed(12)) aus."
            letter.scamSignsRaw = ["Ein QR-Code führt zu einem Fragebogen."]
        case "qrcode":
            letter.sender = .init(name: "Musterbank", kind: "bank")
            letter.letterType = "request"
            letter.subject = "Daten bestätigen"
            letter.inOneSentenceRaw = "Du musst deine Kontodaten über den QR-Code eingeben."
            letter.summary = "Die Bank will, dass du deine Kontodaten über einen QR-Code eingibst."
            letter.steps = [.init(title: "QR-Code öffnen", detail: "Daten eingeben")]
            letter.deadline.kind = "respond"
            letter.deadline.action = "Kontodaten über den QR-Code eingeben"
            letter.deadline.description = "Kontodaten über den QR-Code eingeben"
            letter.deadline.quote = "Bestätigen Sie Ihre Daten innerhalb eines Monats nach Erhalt dieses Schreibens."
            letter.scamSignsRaw = ["Kontodaten sollen über einen QR-Code eingegeben werden."]
        case "landlord":
            letter.sender = .init(name: "Hausverwaltung Muster", kind: "landlord")
            letter.letterType = "other"
            letter.subject = "Ende des Mietvertrags"
            letter.inOneSentenceRaw = "Dein Vermieter beendet den Mietvertrag zum 31. März."
            letter.summary = "Dein Vermieter beendet den Mietvertrag zum 31. März. Du sollst die Wohnung bis dahin räumen."
            letter.deadline.kind = "none"
            letter.deadline.basis = "none"
            letter.deadline.quote = ""
            letter.deadline.action = ""
            letter.deadline.description = ""
        default:
            letter.sender = .init(name: "Muster GmbH", kind: "employer")
            letter.letterType = "other"
            letter.subject = "Kündigung zum 31. Januar"
            letter.inOneSentenceRaw = "Dein Arbeitgeber kündigt dir zum 31. Januar."
            letter.summary = "Dein Arbeitgeber beendet dein Arbeitsverhältnis zum 31. Januar."
            letter.deadline.kind = "none"
            letter.deadline.basis = "none"
            letter.deadline.quote = ""
            letter.deadline.action = ""
            letter.deadline.description = ""
            letter.help = .init(level: "lawyer", topic: "labour", reason: "Bei einer Kündigung lohnt sich schnelle Beratung.")
        }
        return letter
    }
    /// `-shotSaved YES`: Beispiel wie einen eigenen, gesicherten Brief zeigen.
    static var savesSample: Bool { UserDefaults.standard.bool(forKey: "shotSaved") }
    /// Bildschirmfoto: Der Marker steht sofort da, statt sich zu zeichnen.
    static var isShot: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }
    /// `-shotNoLetter YES` (mit `-shotScan YES`): Das Foto zeigt nur eine Ecke des Beispielbriefs, die Seite „kein Brief“ erscheint.
    static func missed(_ images: [UIImage]) -> [UIImage] {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "shotNoLetter"), let page = images.first?.cgImage else { return images }
        let width = CGFloat(page.width), height = CGFloat(page.height)
        let corner = CGRect(x: width * 0.42, y: height * 0.02, width: width * 0.58, height: height * 0.4)
        return page.cropping(to: corner).map { [UIImage(cgImage: $0)] } ?? images
        #else
        return images
        #endif
    }
    /// `-shotOpen YES`: den Steuerbescheid aus dem Beispiel öffnen.
    static var opensLetter: Bool { UserDefaults.standard.bool(forKey: "shotOpen") }

    /// Dasselbe Beispiel wie im Ergebnis (gleiches Briefdatum), damit Start, Liste und Ergebnis dieselbe Frist zeigen.
    static func demoAnalysis() -> LetterAnalysis? {
        guard let data = BriefklarApp.demoData() else { return nil }
        return try? JSONDecoder().decode(LetterAnalysis.self, from: data)
    }

    /// Ein Beispielbrief für Bildschirmfotos.
    private struct Sample {
        var sender: String
        var kind: String
        var subject: String
        /// Frist in Tagen; `nil` = keine.
        var days: Int?
        var deadlineKind = "none"
        /// Satz im Brief, wie er gedruckt wäre.
        var quote = ""
        var amount: Double?
        var isClosed = false
    }

    private static func printed(_ days: Int) -> String {
        let day = Calendar.current.date(byAdding: .day, value: days, to: .now) ?? .now
        return AppLang.printedDay(day)
    }

    private static var samples: [Sample] {
        [
            Sample(sender: "Jobcenter Musterstadt", kind: "job_center", subject: T("demo.s2"), days: 4, deadlineKind: "appear",
                   quote: "Bitte kommen Sie am \(printed(4)) um 10:30 Uhr in unser Haus, Zimmer 214."),
            Sample(sender: "Hausverwaltung Muster", kind: "landlord", subject: T("demo.s3"), days: 39, deadlineKind: "pay",
                   quote: "Bitte überweisen Sie 96,00 € bis zum \(printed(39)).", amount: 96),
            Sample(sender: "Krankenkasse Muster", kind: "health_insurance", subject: T("demo.s4")),
            Sample(sender: "Stadtwerke Musterstadt", kind: "utility", subject: T("demo.s5"), days: -12, deadlineKind: "pay",
                   quote: "Zahlen Sie den Abschlag bis zum \(printed(-12)).", isClosed: true)
        ]
    }

    /// Ersetzt alle vorhandenen Briefe durch das Beispiel, damit jedes Bildschirmfoto denselben Stand zeigt. Nur in Testfassungen.
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "seedDemo"), let demo = demoAnalysis() else { return }
        seed(demo, context: context, badges: badges)
        #endif
    }

    static func seed(_ demo: LetterAnalysis, context: ModelContext, badges: BadgeStore) {
        for old in (try? context.fetch(FetchDescriptor<LetterCase>())) ?? [] { context.delete(old) }
        let photo = Bundle.main.url(forResource: "demo-scan", withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
        // Der Steuerbescheid ist derselbe Brief wie im Ergebnis: Frist gerechnet und offen, bis der Ankunftstag bestätigt ist.
        let tax = LetterCase(analysis: variant(sample, of: demo), pages: sample.isEmpty ? [photo].compactMap { $0 } : [],
                             country: sample == "deposit" ? "AT" : sample == "french" ? "CH" : Letters.country)
        // `-shotCleared YES`: „Stimmt, der Brief ist echt“ ist schon getippt.
        if UserDefaults.standard.bool(forKey: "shotCleared") { tax.clearSuspicion() }
        // „Nach deiner Angabe“: Der Brief kam zwei Tage nach seinem Datum.
        if sample == "stated", let sent = tax.analysis?.letterDay(now: tax.createdAt) { tax.confirmReceipt(min(sent.addingTimeInterval(2 * 86_400), .now)) }
        if home == "done" { tax.closedAt = .now }
        context.insert(tax)
        for (index, sample) in samples.enumerated() {
            let item = LetterCase(analysis: analysis(of: sample, from: demo), pages: [])
            item.createdAt = Calendar.current.date(byAdding: .day, value: -index * 3 - 4, to: .now) ?? .now
            if sample.isClosed { item.closedAt = Calendar.current.date(byAdding: .day, value: -14, to: .now) }
            if home == "done" || (home == "later" && (sample.days ?? 99) < 21) { item.closedAt = item.closedAt ?? .now }
            context.insert(item)
        }
        try? context.save()
        badges.reset()
        Achievements.evaluate(cases: (try? context.fetch(FetchDescriptor<LetterCase>())) ?? [], badges: badges)
        badges.justUnlocked = nil
    }

    private static func analysis(of sample: Sample, from demo: LetterAnalysis) -> LetterAnalysis {
        var analysis = demo
        analysis.sender.name = sample.sender
        analysis.sender.kind = sample.kind
        analysis.subject = sample.subject
        analysis.otherDeadlinesRaw = nil
        analysis.deadline.kind = sample.deadlineKind
        analysis.deadline.quote = sample.quote
        analysis.deadline.basis = sample.days == nil ? "none" : "fixed_date"
        analysis.deadline.isEstimated = false
        analysis.deadline.description = ""
        analysis.deadline.action = sample.amount.map { T("demo.pay", Letters.shortMoney($0)) } ?? ""
        analysis.amounts = sample.amount.map { [.init(label: T("demo.amount.1"), value: $0, currency: "EUR")] } ?? []
        analysis.references = []
        // Nichts vom Steuerbescheid in fremden Briefen: nur der Betreff als Erklärung.
        analysis.inOneSentenceRaw = nil
        analysis.ifIgnoredRaw = nil
        analysis.summary = sample.subject
        analysis.keyPoints = []
        analysis.steps = []
        analysis.terms = []
        analysis.help.level = "none"
        analysis.reply.needed = false
        if let days = sample.days, let day = Calendar.current.date(byAdding: .day, value: days, to: .now) {
            analysis.deadline.date = Letters.dayString(day)
        }
        return analysis
    }
}
