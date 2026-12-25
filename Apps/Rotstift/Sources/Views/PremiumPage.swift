import SwiftUI
import SwiftData
import PhotoCore

/// Bezahlseite: die eigene letzte Arbeit, ein Satz, die drei Schritte mit dem echten Beispiel dazu, zwei Preise, ein Knopf und
/// ein Satz zur Abbuchung. Ohne Antwort von Apple gibt es keinen Preis und keinen Kauf. Bei großer Schrift stehen die Preise gleich unter
/// der Überschrift, das Blatt entfällt.
struct PremiumPage: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Correction.createdAt, order: .reverse) private var corrections: [Correction]
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var notice: Notice?

    private struct Notice: Identifiable {
        let id = UUID()
        let title: String
        var text = ""
    }

    private var purchases: Purchases { core.purchases }
    private var own: Correction? { PremiumPage.shownWork(corrections) }

    /// Die letzte eigene Arbeit, an der sich alle drei Schritte zeigen lassen; ohne eine solche gilt das Beispielblatt.
    static func shownWork(_ corrections: [Correction]) -> Correction? {
        corrections.first { work in
            guard let analysis = work.analysis, !analysis.isOpenWork, PayExample(analysis) != nil else { return false }
            return SheetImages.cover(of: work) != nil && !PhotoMark.from(analysis.tasks, pageCount: 1).isEmpty
        }
    }

    var body: some View {
        let plans = PremiumPlan.all(purchases)
        let selected = plans.first { $0.id == selectedID } ?? plans.first
        // Gleiche Kopfleiste wie auf allen Seiten; bei großer Schrift eine eigene, in der das Kreuz mitwächst.
        NavigationStack {
            VStack(spacing: 0) {
                if typeSize.isLarge {
                    largeBar
                    largeLayout(plans, selected)
                } else {
                    normalLayout(plans, selected)
                }
            }
            .background(Color.ground.ignoresSafeArea())
            .navigationTitle(own == nil ? T("example.caption") : T("pay.own"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.ground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar { ToolbarItem(placement: .cancellationAction) { CloseButton(action: onClose) } }
            .toolbar(typeSize.isLarge ? .hidden : .visible, for: .navigationBar)
        }
        .task { await purchases.loadProducts() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in if hasAccess { onClose() } }
        .alert(item: $notice) { notice in
            Alert(title: Text(notice.title), message: notice.text.isEmpty ? nil : Text(notice.text),
                  dismissButton: .cancel(Text(T("common.close"))))
        }
    }

    private var largeBar: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(Color.ink)
                .frame(width: 60, height: 60)
                .background(Color.surface, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
        .padding(.leading, 12)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { HairLine() }
    }

    // MARK: Aufbau

    /// Das echte Beispiel steht immer zu jedem Schritt. Wird es eng, zeigt das Blatt statt zwei Zeilen nur die mit dem Fehler;
    /// passt auch das nicht, rollt die ganze Seite. Preise und Bedingungen werden nie angeschnitten.
    private func normalLayout(_ plans: [PremiumPlan], _ selected: PremiumPlan?) -> some View {
        let example = PayExample.shown(own?.analysis)
        return ViewThatFits(in: .vertical) {
            page(plans, selected, example: example, oneRow: false)
            page(plans, selected, example: example, oneRow: true)
            GeometryReader { geo in
                ScrollView { page(plans, selected, example: example, oneRow: true).frame(minHeight: geo.size.height, alignment: .top) }
                    .scrollBounceBehavior(.basedOnSize)
            }
        }
    }

    private func page(_ plans: [PremiumPlan], _ selected: PremiumPlan?, example: PayExample?, oneRow: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                sheet(only: oneRow ? example?.task : nil)
                MarginRow(vertical: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        title
                        Text(T("paywall.sub")).sized(17).foregroundStyle(Color.subtleText).wraps()
                    }
                }
                steps(example)
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .background(alignment: .topLeading) { MarginLine() }
            VStack(spacing: 0) {
                planList(plans, selected).padding(.top, 16)
                buyButton(selected).padding(.top, 14)
                charge(selected).padding(.top, 10)
                freeNote.padding(.top, 8)
                links
            }
            .padding(.horizontal, Raster.side)
        }
    }

    private func largeLayout(_ plans: [PremiumPlan], _ selected: PremiumPlan?) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 18) {
                    title
                    planList(plans, selected)
                    charge(selected)
                    buyButton(selected)
                }
                .padding(.horizontal, Raster.side)
                steps(nil).background(alignment: .topLeading) { MarginLine() }
                VStack(alignment: .leading, spacing: 18) {
                    freeNote
                    links
                }
                .padding(.horizontal, Raster.side)
            }
            .padding(.bottom, 16)
        }
        .defaultScrollAnchor(ScreenshotSupport.showsEnd ? .bottom : nil)
    }

    // MARK: Teile

    @ViewBuilder private func sheet(only: Int?) -> some View {
        if let own, let analysis = own.analysis, let image = SheetImages.cover(of: own) {
            SheetRows(image: image, marks: PhotoMark.from(analysis.tasks, pageCount: 1), count: 2, only: only)
        } else {
            ExampleSheet(count: 2, only: only)
        }
    }

    private var title: some View {
        Text(T("paywall.headline")).sized(25, .bold).foregroundStyle(Color.ink).wraps()
            .accessibilityAddTraits(.isHeader)
    }

    private func steps(_ example: PayExample?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            step("1", T("pay.step.1"), example?.think)
            step("2", T("pay.step.2"), example?.hint)
            step("3", T("pay.step.3"), example?.way)
        }
    }

    private func step(_ number: String, _ text: String, _ example: String?) -> some View {
        MarginRow(.label(number, current: false), vertical: 6) {
            VStack(alignment: .leading, spacing: 2) {
                Text(text).sized(16, example == nil ? .regular : .semibold).foregroundStyle(Color.ink).wraps()
                if let example { Text(example.keepingSums).sized(15).foregroundStyle(Color.subtleText).wraps() }
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private func planList(_ plans: [PremiumPlan], _ selected: PremiumPlan?) -> some View {
        if !plans.isEmpty {
            VStack(spacing: 8) {
                ForEach(plans) { plan in
                    PlanRow(plan: plan, isOn: plan.id == selected?.id) { selectedID = plan.id }
                }
            }
        } else if purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 124)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text(CoreText.current("paywall.unavailable")).sized(16).foregroundStyle(Color.ink).wraps()
                Button(CoreText.current("common.retry")) { Task { await purchases.reloadProducts() } }
                    .buttonStyle(QuietButtonStyle())
                if purchases.canUseDeveloperUnlock {
                    Button(CoreText.current("paywall.devUnlock")) { purchases.setDeveloperUnlock(true) }
                        .buttonStyle(QuietButtonStyle())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func buyButton(_ plan: PremiumPlan?) -> some View {
        Button { Task { await buy(plan) } } label: {
            if isBuying { ProgressView().tint(Color.onInk) } else { Text(plan?.button ?? CoreText.current("paywall.cta.start")) }
        }
        .buttonStyle(InkButtonStyle())
        .disabled(plan == nil || isBuying)
    }

    @ViewBuilder private func charge(_ plan: PremiumPlan?) -> some View {
        if let plan {
            let large = typeSize.isLarge
            VStack(alignment: large ? .leading : .center, spacing: 4) {
                Text(plan.charge()).sized(14)
                if PremiumPlan.showsSamples { Text(CoreText.current("paywall.fine.sample")).sized(11) }
            }
            .foregroundStyle(Color.subtleText)
            .multilineTextAlignment(large ? .leading : .center)
            .wraps()
            .frame(maxWidth: .infinity, alignment: large ? .leading : .center)
        }
    }

    private var freeNote: some View {
        let large = typeSize.isLarge
        return Text(T("paywall.free")).sized(13).foregroundStyle(Color.subtleText)
            .multilineTextAlignment(large ? .leading : .center).wraps()
            .frame(maxWidth: .infinity, alignment: large ? .leading : .center)
    }

    private var links: some View {
        let large = typeSize.isLarge
        // Alle drei immer gleich groß: die größte Schrift, bei der auch das längste Wort („Nutzungsbedingungen“) in eine Zeile
        // passt. Reicht selbst die kleinste nicht, brechen sie um.
        return ViewThatFits(in: .horizontal) {
            linkGroup(large ? 15 : 13)
            linkGroup(large ? 13 : 12)
            linkGroup(11)
            linkGroup(11, breaks: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func linkGroup(_ size: CGFloat, breaks: Bool = false) -> some View {
        let large = typeSize.isLarge
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            link(T("pay.restore"), size, breaks) { Task { await restore() } }
            if !large { Spacer(minLength: 0) }
            link(CoreText.current("paywall.terms"), size, breaks) { openURL(core.config.legal.terms) }
            if !large { Spacer(minLength: 0) }
            link(CoreText.current("paywall.privacy"), size, breaks) { openURL(core.config.legal.privacy) }
        }
    }

    private func link(_ title: String, _ size: CGFloat, _ breaks: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(breaks ? title.softHyphenated : title).sized(size).foregroundStyle(Color.subtleText)
                .lineLimit(breaks ? nil : 1)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: typeSize.isLarge ? 56 : 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Kauf

    private func buy(_ plan: PremiumPlan?) async {
        guard let plan, let product = plan.product, !isBuying else { return }
        isBuying = true
        defer { isBuying = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                if plan.trialDays > 1, await Reminders.requestPermission() {
                    // Kennung wie im Kern: Es gibt nie zwei Erinnerungen an denselben Gratis-Test.
                    await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: plan.trialDays),
                                                 title: core.config.displayName, body: CoreText.current("trial.notification"))
                }
                onClose()
            case .pending:
                notice = Notice(title: CoreText.current("paywall.pending.title"), text: CoreText.current("paywall.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            notice = Notice(title: CoreText.current("paywall.error.title"), text: error.localizedDescription)
        }
    }

    private func restore() async {
        let outcome = await purchases.restorePurchases()
        if outcome == .restored { Haptics.success() }
        if let text = RestoreText(outcome) { notice = Notice(title: text.title, text: text.text) }
    }
}

/// Frage, Tipp und Weg zu einem echten Fehler: aus der letzten eigenen Arbeit, sonst aus dem mitgelieferten Beispiel.
struct PayExample: Equatable {
    /// Stelle der Aufgabe in der Arbeit, damit das Blatt genau ihre Zeile zeigen kann.
    let task: Int
    let think: String
    let hint: String
    let way: String

    /// Erster Fehler, zu dem es alle drei Stufen gibt und dessen Tipp die Lösung nicht verrät.
    init?(_ analysis: CorrectionAnalysis?) {
        guard let tasks = analysis?.tasks else { return nil }
        let found = ThinkFlow.order(tasks).first { index in
            let task = tasks[index]
            return !task.thinkQuestion.isEmpty && !task.explanationChild.isEmpty
                && !PracticeSheet.safeHint(task.hintChild, answer: task.correctAnswer).isEmpty
        }
        guard let found else { return nil }
        let usable = tasks[found]
        task = found
        think = usable.question.withoutEquals + ": " + usable.thinkQuestion
        hint = usable.hintChild
        way = usable.explanationChild
    }

    /// Steht das eigene Blatt oben, gehört auch das Beispiel dazu; ohne eigene Arbeit gilt das Beispielblatt.
    @MainActor
    static func shown(_ own: CorrectionAnalysis?) -> PayExample? {
        own == nil ? PayExample(ScreenshotSupport.demo()) : PayExample(own)
    }
}

/// Rückmeldung nach „Wiederherstellen“; nichts, wenn der Kauf gefunden wurde oder man abgebrochen hat.
struct RestoreText {
    let title: String
    let text: String

    init?(_ outcome: Purchases.RestoreOutcome) {
        switch outcome {
        case .restored, .cancelled: return nil
        case .notFound:
            title = CoreText.current("paywall.restore.none.title")
            text = CoreText.current("paywall.restore.none.message")
        case .unreachable:
            title = CoreText.current("paywall.error.title")
            text = CoreText.current("paywall.restore.unreachable")
        }
    }
}

/// Preiszeile: Kreis, Name, Preis; gewählt mit kräftigem Rand.
private struct PlanRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: PremiumPlan
    let isOn: Bool
    let select: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        Button { Haptics.tick(); select() } label: {
            HStack(alignment: typeSize.isLarge ? .top : .center, spacing: 12) {
                radio
                if typeSize.isLarge {
                    VStack(alignment: .leading, spacing: 2) { name; price; perMonth }
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    VStack(alignment: .leading, spacing: 0) { name; perMonth }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    price
                }
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 16)
            .padding(.vertical, typeSize.isLarge ? 14 : 7)
            .frame(minHeight: 58)
            .overlay(shape.strokeBorder(isOn ? Color.ink : Color.hairline, lineWidth: isOn ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private var name: some View { Text(plan.title).sized(17, .semibold).foregroundStyle(Color.ink).wraps() }
    private var price: some View {
        Text(plan.price).sized(20).monospacedDigit().foregroundStyle(Color.ink).lineLimit(1).minimumScaleFactor(0.6)
    }

    @ViewBuilder private var perMonth: some View {
        if let month = plan.perMonth { Text(T("paywall.permonth", month)).sized(15).foregroundStyle(Color.subtleText).wraps() }
    }

    private var radio: some View {
        let size: CGFloat = typeSize.isLarge ? 36 : 24
        return Circle().strokeBorder(isOn ? Color.ink : Color.ringOff, lineWidth: isOn ? 2 : 1)
            .frame(width: size, height: size)
            .overlay { if isOn { Circle().fill(Color.ink).frame(width: size / 2, height: size / 2) } }
            .accessibilityHidden(true)
    }
}
