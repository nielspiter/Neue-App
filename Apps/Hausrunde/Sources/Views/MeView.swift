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
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]
    @AppStorage(Prefs.goalKey) private var goal = 20.0
    @AppStorage(Prefs.milesKey) private var miles = false
    @AppStorage(LiveRun.defaultsKey) private var live = true
    @AppStorage(HealthLink.defaultsKey) private var health = false
    @State private var healthNote: String?
    @State private var showManage = false
    @State private var showsPlus = false
    @State private var confirmDelete = false
    @State private var restoreNote: String?
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("tab.me")).font(S.head(30)).foregroundStyle(S.ink)
                        .accessibilityAddTraits(.isHeader)
                    goalBib
                    settings
                    plusBib
                    account
                    legal
                }
                .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 24)
            }
            .hrScreen()
            .manageSubscriptionsSheet(isPresented: $showManage)
            .fullScreenCover(isPresented: $showsPlus) { PlusView() }
            .confirmationDialog(T("me.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("me.delete"), role: .destructive) { Library.deleteAll(context: context, keepsDraft: recorder.isActive) }
            } message: {
                Text(T("me.delete.keeps"))
            }
        }
    }

    private var goalBib: some View {
        Bib(header: T("me.goal")) {
            HStack {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(goal.formatted(.number.precision(.fractionLength(0)))).font(S.num(54)).foregroundStyle(S.ink).monospacedDigit()
                    Text(Units.distanceUnit).font(S.text(16)).foregroundStyle(S.sub)
                }
                .accessibilityElement(children: .combine)
                Spacer()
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
            Image(systemName: symbol).font(.system(size: 20, weight: .bold)).foregroundStyle(S.ink)
                .frame(width: 44, height: 44)
                .background(Circle().fill(S.bg))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private var settings: some View {
        VStack(spacing: 0) {
            row(T("me.units")) {
                SegmentRow(items: [("km", T("unit.km")), ("mi", T("unit.mi"))],
                           selection: Binding(get: { miles ? "mi" : "km" }, set: { miles = $0 == "mi" }), stacks: false)
                    .frame(width: size.isAccessibilitySize ? nil : 130)
            }
            line
            row(T("me.language")) { LanguagePicker().tint(S.ink) }
            line
            Toggle(isOn: $live) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("me.live")).font(S.text(16, weight: .medium)).foregroundStyle(S.ink)
                    Text(T("me.live.detail")).font(S.text(13)).foregroundStyle(S.sub)
                }
            }
            .tint(S.ink)
            .padding(.horizontal, 14).padding(.vertical, 10).frame(minHeight: 52)
            .onChange(of: live) { _, on in if !on { LiveRun.end() } }
            line
            NavigationLink { BestsView() } label: {
                rowContent(T("me.bests"), detail: bestsLine)
            }
            .buttonStyle(.plain)
            if !activities.isEmpty, let url = Export.csv(activities, routes: routes) {
                line
                ShareLink(item: url) { rowContent(T("me.export"), detail: T("me.export.detail")) }
                    .buttonStyle(.plain)
            }
            line
            if HealthLink.isAvailable {
                Toggle(isOn: $health) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(T("me.health")).font(S.text(16, weight: .medium)).foregroundStyle(S.ink)
                        Text(healthNote ?? T("me.health.detail")).font(S.text(13)).foregroundStyle(S.sub)
                    }
                }
                .tint(S.ink)
                .padding(.horizontal, 14).padding(.vertical, 10).frame(minHeight: 52)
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
        }
        .background(S.card)
        .hrCardEdge()
    }

    private var line: some View { Rectangle().fill(S.hair).frame(height: 1) }

    private func row<C: View>(_ title: String, @ViewBuilder control: () -> C) -> some View {
        // Bei sehr großer Schrift steht die Auswahl unter dem Namen.
        let large = size.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            Text(title).font(S.text(16, weight: .medium)).foregroundStyle(S.ink)
            if !large { Spacer() }
            // Apples Auswahl schneidet lange Wörter in den größten Stufen ab.
            control().dynamicTypeSize(...DynamicTypeSize.accessibility2).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14).padding(.vertical, large ? 10 : 0).frame(minHeight: 52)
    }

    private func rowContent(_ title: String, detail: String, chevron: Bool = true) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(S.text(16, weight: .medium)).foregroundStyle(S.ink)
                Text(detail).font(S.text(13)).foregroundStyle(S.sub).multilineTextAlignment(.leading)
            }
            Spacer()
            if chevron { Image(systemName: "chevron.right").font(.system(size: 13, weight: .bold)).foregroundStyle(S.sub) }
        }
        .padding(.horizontal, 14).padding(.vertical, 10).frame(minHeight: 52)
        .contentShape(Rectangle())
    }

    private var bestsLine: String {
        let bests = Library.personalBests(activities, sport: .run).filter { $0.meters == 5000 || $0.meters == 10_000 }
        guard !bests.isEmpty else { return T("me.bests.none") }
        return bests.map { "\(BestsView.label($0.meters)) \(RouteMath.durationText($0.time))" }.joined(separator: " · ")
    }

    private var plusBib: some View {
        Bib(header: core.purchases.hasAccess ? T("me.plus.active") : T("plus.title"), headerColor: S.ac) {
            VStack(alignment: .leading, spacing: 10) {
                PlusLines()
                if !core.purchases.hasAccess {
                    FlowLayout(spacing: 18) {
                        // Nur echte Preise aus dem App Store; solange sie fehlen, steht hier keiner.
                        if let year = core.purchases.yearly?.displayPrice ?? samplePrice(core.config.subscriptions.sampleYearlyPrice) {
                            price(year, T("me.plus.year"))
                        }
                        if let month = core.purchases.monthly?.displayPrice ?? samplePrice(core.config.subscriptions.sampleMonthlyPrice) {
                            price(month, T("me.plus.month"))
                        }
                    }
                    Button { showsPlus = true } label: { Text(trialDays > 0 ? T("plus.try", trialDays) : T("plus.buy")) }
                        .buttonStyle(StartButtonStyle())
                }
                Text(T("me.plus.fair")).font(S.text(13)).foregroundStyle(S.sub)
            }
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
            Text(value).font(S.num(28, bold: false)).foregroundStyle(S.ink)
            Text(per).font(S.text(13)).foregroundStyle(S.sub)
        }
    }

    private var account: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(T("me.manage")) { showManage = true }
            Button(T("me.restore")) {
                Task { restoreNote = await core.purchases.restore() ? T("me.restore.ok") : T("me.restore.none") }
            }
            if let restoreNote { Text(restoreNote).font(S.text(13)).foregroundStyle(S.sub) }
            Button(T("me.delete"), role: .destructive) { confirmDelete = true }
        }
        .font(S.text(15, weight: .medium))
        .tint(S.ink)
    }

    private var legal: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("me.privacy.body")).font(S.text(13)).foregroundStyle(S.sub)
            FlowLayout(spacing: 16) {
                Button(T("me.privacy.link")) { openURL(core.config.legal.privacy) }
                Button(T("me.terms")) { openURL(core.config.legal.terms) }
                if let support = core.config.legal.support { Button(T("me.support")) { openURL(support) } }
            }
            .font(S.text(13, weight: .medium))
            .tint(S.ink)
            Text(T("me.notMedical")).font(S.text(13)).foregroundStyle(S.sub)
        }
        .padding(.top, 6)
    }
}

/// Bestleistungen (aus allen Einheiten auf dem Gerät berechnet).
struct BestsView: View {
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]

    static func label(_ meters: Double) -> String {
        if meters == 21_097.5 { return T("bests.half") }
        return "\(Int(meters / 1000)) km"
    }

    var body: some View {
        List {
            ForEach([Sport.run, Sport.ride]) { sport in
                let bests = Library.personalBests(activities, sport: sport)
                Section(sport.title) {
                    if bests.isEmpty {
                        Text(T("me.bests.none")).foregroundStyle(S.sub)
                    }
                    ForEach(0..<bests.count, id: \.self) { i in
                        let b = bests[i]
                        HStack {
                            Text(Self.label(b.meters)).font(S.text(16, weight: .medium))
                            Spacer()
                            Text(RouteMath.durationText(b.time)).font(S.num(20)).monospacedDigit()
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .hrScreen()
        .navigationTitle(T("me.bests"))
    }
}
