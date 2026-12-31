import SwiftUI
import SwiftData
import PhotoCore

/// Bezahlseite: der eigene Fehler, daran Frage, Tipp und Weg, dann ein Satz, zwei Preise, die erste Abbuchung und der Kaufknopf.
/// Ohne Antwort von Apple gibt es keinen Preis und keinen Kauf. Bei großer Schrift stehen beide Preise, Abbuchung und
/// Kaufknopf unten fest, das Heft entfällt.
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
            .navigationTitle(own == nil && !typeSize.isLarge ? T("example.caption") : "")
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

    /// Passt alles auf den Bildschirm, steht es fest; sonst rollt die Seite und Abbuchung und Kaufknopf bleiben unten stehen.
    private func normalLayout(_ plans: [PremiumPlan], _ selected: PremiumPlan?) -> some View {
        let example = PayExample.shown(own?.analysis)
        return ViewThatFits(in: .vertical) {
            page(plans, selected, example: example)
            scrollingPage(plans, selected, example: example)
        }
    }

    private func page(_ plans: [PremiumPlan], _ selected: PremiumPlan?, example: PayExample?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            pitch(example).frame(maxHeight: .infinity, alignment: .top)
            VStack(spacing: 0) {
                planList(plans, selected).padding(.top, 14)
                charge(selected).padding(.top, 14)
                buyButton(selected).padding(.top, 12)
                small(selected).padding(.top, 12)
                links
            }
            .padding(.horizontal, Raster.side)
        }
    }

    private func scrollingPage(_ plans: [PremiumPlan], _ selected: PremiumPlan?, example: PayExample?) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                pitch(example)
                VStack(spacing: 0) {
                    planList(plans, selected).padding(.top, 14)
                    small(selected).padding(.top, 14)
                    links
                }
                .padding(.horizontal, Raster.side)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 10) {
                charge(selected, renews: true)
                buyButton(selected)
            }
            .padding(.horizontal, Raster.side)
            .padding(.vertical, 12)
            .background(Color.ground)
            .overlay(alignment: .top) { HairLine() }
        }
    }

    /// Der eigene Fehler mit Frage, Tipp und Weg, darunter ein Titel und ein Satz.
    private func pitch(_ example: PayExample?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            sheet(only: example?.task).padding(.top, 8)
            if let example { ladder(example).padding(.top, 10) }
            title.padding(.top, 24)
            offer.padding(.top, 6)
        }
    }

    private func largeLayout(_ plans: [PremiumPlan], _ selected: PremiumPlan?) -> some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                title.dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 12)
                // Ohne Preise von Apple gibt es nichts festzuhalten: Meldung und „Erneut versuchen“ rollen mit.
                if plans.isEmpty { planList(plans, selected).padding(.horizontal, Raster.side).padding(.top, 20) }
                Group {
                    if let selected { Text(selected.renewal) }
                    Text(T("paywall.free"))
                }
                .sized(13)
                .foregroundStyle(Color.subtleText)
                .wraps()
                .frame(maxWidth: .infinity, alignment: .leading)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, Raster.side)
                .padding(.top, 12)
                offer.padding(.top, 20)
                if let example = PayExample.shown(own?.analysis) { ladder(example).padding(.top, 20) }
                links.padding(.horizontal, Raster.side).padding(.top, 18).padding(.bottom, 16)
            }
            .defaultScrollAnchor(ScreenshotSupport.showsEnd ? .bottom : nil)
            largeFoot(plans, selected)
        }
    }

    private func largeFoot(_ plans: [PremiumPlan], _ selected: PremiumPlan?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if !plans.isEmpty { planList(plans, selected) }
            charge(selected, renews: true)
            buyButton(selected)
        }
        // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
        .fixedSize(horizontal: false, vertical: true)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, Raster.side)
        .padding(.vertical, 10)
        .background(Color.ground)
        .overlay(alignment: .top) { HairLine() }
    }

    // MARK: Teile

    @ViewBuilder private func sheet(only: Int?) -> some View {
        if let own, let analysis = own.analysis, let image = SheetImages.cover(of: own) {
            SheetRows(image: image, marks: PhotoMark.from(analysis.tasks, pageCount: 1), count: 1, only: only)
        } else {
            ExampleSheet(count: 1, only: only)
        }
    }

    private var title: some View {
        Text(T("paywall.headline")).sized(27, .bold).foregroundStyle(Color.ink).wraps()
            .padding(.horizontal, Raster.side)
            .accessibilityAddTraits(.isHeader)
    }

    /// Dass die Gratis-Korrekturen aufgebraucht sind, steht nur da, wenn es stimmt.
    private var offer: some View {
        let left = ScreenshotSupport.freeLeft(core.gate.freeScansLeft)
        let text = left == 0 && core.config.freeScans > 1 ? T("paywall.used", core.config.freeScans) : T("paywall.sub")
        return Text(text).sized(15).foregroundStyle(Color.subtleText).wraps()
            .padding(.horizontal, Raster.side)
    }

    /// Frage, Tipp und Weg zum gezeigten Fehler; so arbeitet Margino mit jedem.
    @ViewBuilder private func ladder(_ example: PayExample) -> some View {
        let rows = [(T("pay.step.1"), example.think), (T("pay.step.2"), example.hint), (T("pay.step.3"), example.way)]
        Group {
            if typeSize.isLarge {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(rows, id: \.0) { row in
                        VStack(alignment: .leading, spacing: 2) { rowLabel(row.0); rowText(row.1) }
                            .accessibilityElement(children: .combine)
                    }
                }
            } else {
                Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 14, verticalSpacing: 10) {
                    ForEach(rows, id: \.0) { row in
                        GridRow {
                            rowLabel(row.0)
                            rowText(row.1).frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, Raster.side)
    }

    private func rowLabel(_ text: String) -> some View {
        Text(text).sized(15, .semibold).foregroundStyle(Color.ink).fixedSize(horizontal: !typeSize.isLarge, vertical: true)
    }

    private func rowText(_ text: String) -> some View {
        Text(text.keepingSums).sized(15).foregroundStyle(Color.ink).wraps()
    }

    @ViewBuilder private func planList(_ plans: [PremiumPlan], _ selected: PremiumPlan?) -> some View {
        if !plans.isEmpty {
            VStack(spacing: 8) {
                ForEach(plans) { plan in
                    PlanRow(plan: plan, isOn: plan.id == selected?.id, showsTrial: plans.contains { $0.trialDays > 0 }) { selectedID = plan.id }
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
            if isBuying {
                ProgressView().tint(Color.onInk)
            } else {
                Text(plan?.button ?? CoreText.current("paywall.cta.start"))
                    .lineLimit(typeSize.isLarge ? 1 : nil)
                    .minimumScaleFactor(typeSize.isLarge ? 0.6 : 1)
            }
        }
        .buttonStyle(InkButtonStyle())
        .disabled(plan == nil || isBuying)
    }

    /// `renews`: Die Seite rollt; dann steht auch die Verlängerung fest am Knopf.
    @ViewBuilder private func charge(_ plan: PremiumPlan?, renews: Bool = false) -> some View {
        if let plan {
            let large = typeSize.isLarge
            VStack(alignment: large ? .leading : .center, spacing: 4) {
                Text(plan.charge()).sized(15).foregroundStyle(Color.ink)
                if renews { Text(plan.renewal).sized(13).foregroundStyle(Color.ink) }
                if PremiumPlan.showsSamples { Text(CoreText.current("paywall.fine.sample")).sized(11) }
            }
            .foregroundStyle(Color.subtleText)
            .multilineTextAlignment(large ? .leading : .center)
            .wraps()
            .frame(maxWidth: .infinity, alignment: large ? .leading : .center)
        }
    }

    /// Unter dem Knopf: wie es weitergeht, wie man kündigt und was ohne Abo frei bleibt.
    private func small(_ plan: PremiumPlan?) -> some View {
        VStack(spacing: 2) {
            if let plan { Text(plan.renewal).wraps() }
            Text(T("paywall.free")).wraps()
        }
        .sized(13)
        .foregroundStyle(Color.subtleText)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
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
        think = usable.thinkQuestion
        hint = usable.hintChild
        way = usable.explanationChild
    }

    /// Steht das eigene Blatt oben, gehört auch das Beispiel dazu; ohne eigene Arbeit gilt das Beispielblatt.
    @MainActor
    static func shown(_ own: CorrectionAnalysis?) -> PayExample? {
        own == nil ? PayExample(ExampleWork.analysis) : PayExample(own)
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

/// Preiszeile: Kreis, Name mit Gratistagen, Preis mit Monatspreis; gewählt mit kräftigem Rand und Haken.
private struct PlanRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: PremiumPlan
    let isOn: Bool
    /// Hat ein Tarif Gratistage, steht bei jedem, ob er welche hat.
    let showsTrial: Bool
    let select: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        Button { Haptics.tick(); select() } label: {
            HStack(spacing: 12) {
                radio
                if typeSize.isLarge {
                    // Zwei Zeilen je Preis: So passen beide und der Kaufknopf auf jedes iPhone.
                    VStack(alignment: .leading, spacing: 0) {
                        Text(plan.title + ": " + plan.price).sized(17, .semibold).foregroundStyle(Color.ink)
                        if !largeDetail.isEmpty { Text(largeDetail).sized(13).foregroundStyle(Color.subtleText) }
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    VStack(alignment: .leading, spacing: 1) { name; trial }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .trailing, spacing: 1) { price; perMonth }
                }
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 16)
            .padding(.vertical, typeSize.isLarge ? 6 : 7)
            .frame(minHeight: 62)
            .overlay(shape.strokeBorder(isOn ? Color.ink : Color.hairline, lineWidth: isOn ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    /// „7 Tage gratis, 2,50 € im Monat“.
    private var largeDetail: String {
        let monthly: String? = plan.perMonth.map { T("paywall.permonth", $0) }
        return [showsTrial ? plan.trialNote : nil, monthly].compactMap { $0 }.joined(separator: ", ")
    }

    private var name: some View { Text(plan.title).sized(17, .semibold).foregroundStyle(Color.ink).wraps() }
    @ViewBuilder private var trial: some View {
        if showsTrial { Text(plan.trialNote).sized(13).foregroundStyle(Color.subtleText).wraps() }
    }

    private var price: some View {
        Text(plan.price).sized(20).monospacedDigit().foregroundStyle(Color.ink).lineLimit(1).minimumScaleFactor(0.6)
    }

    @ViewBuilder private var perMonth: some View {
        if let month = plan.perMonth { Text(T("paywall.permonth", month)).sized(13).foregroundStyle(Color.subtleText).wraps() }
    }

    private var radio: some View {
        let size: CGFloat = typeSize.isLarge ? 36 : 24
        return Circle().strokeBorder(isOn ? Color.ink : Color.ringOff, lineWidth: isOn ? 2 : 1)
            .frame(width: size, height: size)
            .overlay {
                if isOn {
                    Circle().fill(Color.ink)
                        .overlay { Image(systemName: "checkmark").font(.system(size: size * 0.46, weight: .bold)).foregroundStyle(Color.onInk) }
                }
            }
            .accessibilityHidden(true)
    }
}
