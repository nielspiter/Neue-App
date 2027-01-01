import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Ich (Platz 1 „Ich-2“): Wochenziel mit − / +, Einheiten, Sprache, Bestleistungen, Daten sichern, Plus mit beiden Preisen.
/// Eigene Ansicht statt `CoreSettingsView`, weil dessen Datenschutz-Block von Fotos und KI spricht – Hausrunde überträgt nichts.
struct MeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(Recorder.self) private var recorder
    @Environment(UndoCenter.self) private var undo
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]
    @AppStorage(Prefs.goalKey) private var goal = 20.0
    @AppStorage(Prefs.milesKey) private var miles = false
    @AppStorage(LiveRun.defaultsKey) private var live = true
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @AppStorage(HealthLink.defaultsKey) private var health = false
    @State private var healthNote: String?
    @State private var showManage = false
    @State private var showsPlus = false
    @State private var confirmDelete = false
    @State private var restoreNote: String?
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.scenePhase) private var scenePhase
    /// Zählt hoch, wenn die Tabelle noch einmal geschrieben werden soll.
    @State private var exportAttempt = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(T("tab.me"))
                    weekGoal.padding(.top, large ? 22 : 10).padding(.bottom, 24)
                    settings
                    plus.padding(.top, 42)
                    account.padding(.top, 24)
                    legal.padding(.top, 16)
                }
                .padding(.horizontal, 16).padding(.top, 2).padding(.bottom, 24)
            }
            .hrPage()
            .task(id: activities.map(\.id)) { await readBests() }
            .manageSubscriptionsSheet(isPresented: $showManage)
            .fullScreenCover(isPresented: $showsPlus) { PlusView() }
            .confirmationDialog(T("me.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("me.delete"), role: .destructive) {
                    if Library.deleteAll(context: context, keepsDraft: recorder.isActive) { undo.clear() }
                }
            } message: {
                Text(T("me.delete.keeps"))
            }
        }
    }

    private var large: Bool { size.isAccessibilitySize }

    private var weekGoal: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("me.goal")).font(S.text(17, weight: .medium)).foregroundStyle(S.ink).accessibilityAddTraits(.isHeader)
            HStack(spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(goal.whole).font(S.num(60)).foregroundStyle(S.ink).monospacedDigit().hrLine(60, 72)
                        .lineLimit(1).minimumScaleFactor(0.6)
                    Text(Units.distanceUnit).font(S.text(17)).foregroundStyle(S.sub)
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
                stepButton("minus", T("me.goal.less")) { goal = max(5, goal - 5) }
                stepButton("plus", T("me.goal.more")) { goal = min(300, goal + 5) }
            }
        }
    }

    private func stepButton(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button {
            action()
            Haptics.tick()
        } label: {
            Image(systemName: symbol).font(.system(size: large ? 24 : 18, weight: .semibold)).foregroundStyle(S.ink)
                .frame(width: large ? 56 : 44, height: large ? 56 : 44)
                .background(Circle().fill(S.tint))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private var settings: some View {
        VStack(spacing: 0) {
            Hairline()
            row(T("me.units")) {
                SegmentRow(items: [("km", T("unit.km")), ("mi", T("unit.mi"))],
                           selection: Binding(get: { miles ? "mi" : "km" }, set: { miles = $0 == "mi" }), stacks: false)
                    .frame(width: large ? nil : 124)
            }
            Hairline()
            row(T("me.language")) { LanguagePicker() }
            Hairline()
            // Nur in Testversionen: die neue Gestaltung von „Heute“ ansehen.
            if LookVariant.isTestBuild {
                row(T("look.title")) { lookChoice }
                Hairline()
            }
            Toggle(isOn: $live) {
                words(T("me.live"), T("me.live.detail"))
            }
            .toggleStyle(InkToggleStyle())
            .padding(.vertical, 9).frame(minHeight: 60)
            .onChange(of: live) { _, on in if !on { LiveRun.end() } }
            Hairline()
            NavigationLink { BestsView() } label: {
                rowContent(T("me.bests"), detail: bestsLine)
            }
            .buttonStyle(.plain)
            if !activities.isEmpty {
                Hairline()
                if let url = exportFile(attempt: exportAttempt) {
                    ShareLink(item: url) { rowContent(T("me.export"), detail: T("me.export.detail")) }
                        .buttonStyle(.plain)
                } else {
                    // Ließ sich nicht schreiben: Die Zeile bleibt stehen und sagt, was zu tun ist, statt still zu fehlen.
                    Button {
                        exportAttempt += 1
                        Export.retry({ exportFile(attempt: exportAttempt) }, failed: { SaveNotice.shared.isShown = true })
                    } label: { rowContent(T("me.export"), detail: T("me.export.detail")) }
                        .buttonStyle(.plain)
                        // Zurück aus den Einstellungen, vielleicht mit freiem Speicher: noch einmal versuchen.
                        .onChange(of: scenePhase) { _, phase in if phase == .active { exportAttempt += 1 } }
                }
            }
            if HealthLink.isAvailable {
                Hairline()
                Toggle(isOn: $health) {
                    words(T("me.health"), healthNote ?? T("me.health.detail"))
                }
                .toggleStyle(InkToggleStyle())
                .padding(.vertical, 9).frame(minHeight: 60)
                .onChange(of: health) { _, on in
                    guard on else { return }
                    healthNote = nil
                    Task {
                        guard await HealthLink.requestAccess() else {
                            health = false
                            healthNote = T("me.health.failed")
                            return
                        }
                        let added = await HealthLink.importNew(context: context)
                        healthNote = added > 0 ? T("me.health.imported", added) : nil
                    }
                }
            }
            Hairline()
        }
    }

    private func exportFile(attempt: Int) -> URL? { Export.csv(activities, routes: routes) }

    private var lookChoice: some View {
        let items: [(id: String, title: String)] = LookVariant.allCases.map { (id: $0.rawValue, title: $0.title) }
        let chosen: LookVariant = LookVariant(rawValue: lookRaw) ?? .classic
        return SegmentRow(items: items, selection: Binding(get: { chosen.rawValue }, set: { lookRaw = $0 }), stacks: false)
            .frame(width: large ? nil : 160)
            .accessibilityIdentifier("me.lookVariant")
    }

    private func words(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: Hyphens.soft(title)).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
            Text(detail).font(S.text(14)).foregroundStyle(S.sub).multilineTextAlignment(.leading)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func row<C: View>(_ title: String, @ViewBuilder control: () -> C) -> some View {
        // Bei sehr großer Schrift steht die Auswahl unter dem Namen.
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            Text(title).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
            if !large { Spacer() }
            control().dynamicTypeSize(...DynamicTypeSize.accessibility3).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, large ? 12 : 6).frame(minHeight: 56)
    }

    private func rowContent(_ title: String, detail: String) -> some View {
        HStack(spacing: 14) {
            words(title, detail)
            Spacer(minLength: 0)
            Chevron()
        }
        .padding(.vertical, 9).frame(minHeight: 60)
        .contentShape(Rectangle())
    }

    /// 5 und 10 km, sobald sie gerechnet sind; bis dahin bleibt die Zeile leer statt „noch keine“ zu behaupten.
    @State private var bestsLine = " "

    private func readBests() async {
        await Library.prepareBests(activities)
        guard !Task.isCancelled else { return }
        bestsLine = Self.bestsLine(activities)
    }

    static func bestsLine(_ activities: [Activity]) -> String {
        let bests = Library.personalBests(activities, sport: .run).filter { $0.meters == 5000 || $0.meters == 10_000 }
        guard !bests.isEmpty else { return T("me.bests.none") }
        return bests.map { "\(BestsView.label($0.meters)) \(RouteMath.durationText($0.time))" }.joined(separator: " · ")
    }

    private var plus: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(core.purchases.hasAccess ? T("me.plus.active") : T("plus.title")).font(S.head(22)).foregroundStyle(S.ink).accessibilityAddTraits(.isHeader)
                .padding(.bottom, 2)
            PlusLines(spacing: 0)
            if !core.purchases.hasAccess {
                WrapLayout(spacing: 22) {
                    // Nur echte Preise aus dem App Store; solange sie fehlen, steht hier keiner.
                    if let year = core.purchases.yearly?.textPrice ?? samplePrice(core.config.subscriptions.sampleYearlyPrice) {
                        price(year, T("me.plus.year"))
                    }
                    if let month = core.purchases.monthly?.textPrice ?? samplePrice(core.config.subscriptions.sampleMonthlyPrice) {
                        price(month, T("me.plus.month"))
                    }
                }
                .padding(.vertical, 12)
                Button { showsPlus = true } label: { Text(trialDays > 0 ? T("plus.try", trialDays) : T("plus.buy")) }
                    .buttonStyle(StartButtonStyle())
            }
            Text(T("me.plus.fair")).font(S.text(14)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
        }
    }

    /// Gratis-Tage nur nennen, wenn Apple sie diesem Nutzer auch gibt.
    private var trialDays: Int {
        core.purchases.yearly.map { core.purchases.trialDays(for: $0) } ?? core.config.subscriptions.trialDays
    }

    /// Beispielpreis nur für Bildschirmfotos, nie in der App aus dem App Store.
    private func samplePrice(_ value: Double) -> String? {
        #if DEBUG
        return DemoData.requested ? value.formatted(.currency(code: "EUR").locale(LanguageChoice.locale)) : nil
        #else
        return nil
        #endif
    }

    private func price(_ value: String, _ per: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(value).font(S.num(26, bold: false)).foregroundStyle(S.ink).hrLine(26, 34)
            Text(per).font(S.text(14)).foregroundStyle(S.sub)
        }
    }

    private var account: some View {
        VStack(alignment: .leading, spacing: 0) {
            accountRow(T("me.manage")) { showManage = true }
            accountRow(T("me.restore")) {
                Task { restoreNote = await core.purchases.restorePurchases().note }
            }
            if let restoreNote { Text(restoreNote).font(S.text(14)).foregroundStyle(S.sub).padding(.bottom, 12) }
            accountRow(T("me.delete"), color: S.warn) { confirmDelete = true }
            Hairline()
        }
    }

    private func accountRow(_ title: String, color: Color = S.ink, action: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            Button(action: action) {
                Text(title).font(S.text(17, weight: .medium)).foregroundStyle(color).multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: 49, alignment: .leading).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private var legal: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("me.privacy.body")).font(S.text(14)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
            WrapLayout(spacing: 18, lineSpacing: 0) {
                link(T("me.privacy.link")) { openURL(core.config.legal.privacy) }
                link(T("me.terms")) { openURL(core.config.legal.terms) }
                if let support = core.config.legal.support { link(T("me.support")) { openURL(support) } }
            }
            Text(T("me.notMedical")).font(S.text(14)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(S.text(14, weight: .medium)).foregroundStyle(S.ink).frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Bestleistungen (aus allen Einheiten auf dem Gerät berechnet).
struct BestsView: View {
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @State private var isReady = false

    static func label(_ meters: Double) -> String {
        if meters == 21_097.5 { return T("bests.half") }
        return "\(Int(meters / 1000)) km"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(T("me.bests"))
                if isReady {
                    ForEach([Sport.run, Sport.ride]) { sport in section(sport) }
                } else {
                    ProgressView().frame(maxWidth: .infinity).padding(.top, 60)
                }
            }
            .padding(.horizontal, 16).padding(.bottom, 24)
        }
        .hrPage()
        .task {
            await Library.prepareBests(activities)
            isReady = true
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    private func section(_ sport: Sport) -> some View {
        let bests = Library.personalBests(activities, sport: sport)
        return VStack(alignment: .leading, spacing: 0) {
            Text(sport.title).font(S.head(22)).foregroundStyle(S.ink).accessibilityAddTraits(.isHeader).padding(.top, 20).padding(.bottom, 6)
            if bests.isEmpty {
                Hairline()
                Text(T("me.bests.none")).font(S.text(17)).foregroundStyle(S.sub).padding(.vertical, 14)
            }
            ForEach(0..<bests.count, id: \.self) { i in
                Hairline()
                HStack {
                    Text(Self.label(bests[i].meters)).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                    Spacer(minLength: 8)
                    Text(RouteMath.durationText(bests[i].time)).font(S.num(20)).foregroundStyle(S.ink).monospacedDigit()
                }
                .frame(minHeight: 55)
                .accessibilityElement(children: .combine)
            }
            Hairline()
        }
    }
}
