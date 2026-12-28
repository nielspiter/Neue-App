import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Begleitung beenden. Fragt nur, was sie wissen muss, und sagt vorher, was passiert.
struct EndPregnancySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var appointments: [Appointment]
    @State private var chosen: PregnancyPhase?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(T("end.title")).font(Pass.head(30, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                        .accessibilityAddTraits(.isHeader)
                    PassGroup {
                        choice(.born, T("end.born"))
                        PassRule()
                        choice(.loss, T("end.loss"))
                    }
                    Text(T("end.what")).font(Pass.body(16)).foregroundStyle(Pass.mute)
                }
                .padding(20)
            }
            .passBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } } }
            .safeAreaInset(edge: .bottom) {
                Button(T("end.confirm")) {
                    guard let chosen else { return }
                    // Künftige Termine bleiben stehen, erinnern aber nicht mehr.
                    appointments.filter { $0.date > .now }.forEach { $0.remind = false }
                    try? context.save()
                    dismiss()
                    PregnancyPhase.close(chosen)
                    Task { await OwnReminders.cancelAll() }
                }
                .buttonStyle(PassButtonStyle())
                .disabled(chosen == nil)
                .padding(20)
                .background(Pass.background)
            }
        }
    }

    private func choice(_ phase: PregnancyPhase, _ title: String) -> some View {
        Button { chosen = phase } label: {
            HStack {
                Text(title).font(Pass.body(17)).foregroundStyle(Pass.ink).multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: chosen == phase ? "checkmark.circle.fill" : "circle").font(.system(size: 22)).foregroundStyle(Pass.ink)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(chosen == phase ? .isSelected : [])
    }
}

/// Nach Geburt oder Verlust: wenige Worte, Hilfe, die eigenen Einträge. Keine Wochen, keine Baby-Inhalte, keine Werbung.
struct ClosingView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    let phase: PregnancyPhase
    @State private var showsSettings = false
    @State private var showsSupport = false
    @State private var showsManage = false

    /// Der Satz zum Abo erscheint nur, wenn wirklich eines läuft; ohne Abo gibt es hier nichts zu Geld.
    static func showsSubscription(isPremium: Bool) -> Bool { isPremium }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("closing.\(phase.rawValue).title")).font(Pass.head(30, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(T("closing.\(phase.rawValue).body")).font(Pass.body(17)).lineSpacing(3).foregroundStyle(Pass.ink)
                    }
                    PassGroup {
                        NavigationLink { UrgentView(afterwards: true) } label: { PassRow(symbol: "cross.case", title: T("urgent.title")) }
                            .buttonStyle(.plain)
                        if phase != .cleared {
                            PassRule()
                            NavigationLink { SupportView(phase: phase) } label: { PassRow(symbol: "heart", title: T("closing.help")) }
                                .buttonStyle(.plain)
                        }
                    }
                    PassGroup {
                        if phase != .cleared {
                            NavigationLink { ArchiveView() } label: { PassRow(symbol: "tray", title: T("closing.entries")) }.buttonStyle(.plain)
                            PassRule()
                            NavigationLink { AppointmentsView() } label: { PassRow(symbol: "calendar", title: T("tool.appointments")) }.buttonStyle(.plain)
                            PassRule()
                        }
                        NavigationLink { ClosedSettingsView(phase: phase) } label: { PassRow(symbol: "gearshape", title: T("closing.settings")) }.buttonStyle(.plain)
                    }
                    // Nur bei laufendem Abo: leise, aber ohne Suchen.
                    if Self.showsSubscription(isPremium: core.purchases.isPremium) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(T("closing.sub")).font(Pass.body(16)).foregroundStyle(Pass.mute).fixedSize(horizontal: false, vertical: true)
                            Button(CoreText.current("settings.cancel")) { showsManage = true }.buttonStyle(PassLinkStyle())
                        }
                    }
                }
                .padding(20)
            }
            .passBackground()
            .navigationBarTitleDisplayMode(.inline)
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .navigationDestination(isPresented: $showsSettings) { ClosedSettingsView(phase: phase) }
            .navigationDestination(isPresented: $showsSupport) { SupportView(phase: phase) }
        }
        .onAppear {
            // Ein noch offenes Angebot verfällt mit dem Ende.
            core.isPaywallPresented = false
            core.wantsImmediateScan = false
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            showsSettings = ScreenshotSupport.showsClosedSettings
            showsSupport = ScreenshotSupport.showsClosedSupport
        }
    }
}

/// Wer jetzt hilft. Rechte nur für Deutschland, Nummern nur mit Quelle, sonst allgemein.
struct SupportView: View {
    let phase: PregnancyPhase

    private var keys: [String] {
        let base = phase == .loss ? ["midwife", "practice", "talk"] : ["postnatal", "mood"]
        return phase == .loss && region == "DE" ? base + ["leave.de"] : base
    }

    private let region = PhotoCore.AppLanguage.region

    var body: some View {
        List {
            ForEach(keys, id: \.self) { key in
                Section {
                    Text(T("support.\(key)")).font(Pass.body(17)).lineSpacing(3).foregroundStyle(Pass.ink).padding(.vertical, 4)
                }
            }
            if let line = Warning.talkLine(region: region) {
                Section {
                    Text(region == "DE" ? T("support.phone.de") : T("support.phone.other", line.name))
                        .font(Pass.body(17)).lineSpacing(3).foregroundStyle(Pass.ink).padding(.vertical, 4)
                    TalkLineLink(line: line)
                }
            }
        }
        .passBackground()
        .navigationTitle(T("closing.help"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Eigene Einträge nach dem Ende: ansehen, teilen, löschen. Nur, was es wirklich gibt.
struct ArchiveView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @State private var opened: FoodCheck?
    @State private var tools: [Tool] = []

    var body: some View {
        List {
            if tools.isEmpty { Text(T("closing.entries.none")).foregroundStyle(Pass.mute) }
            ForEach(tools) { tool in
                NavigationLink { ToolDestination(tool: tool, onScan: nil, onOpenCheck: { opened = $0 }) } label: {
                    Label { Text(tool.title).foregroundStyle(Pass.ink) } icon: { Image(systemName: tool.symbol).foregroundStyle(Pass.ink) }
                        .font(Pass.body(17)).frame(minHeight: 44)
                }
            }
        }
        .passBackground()
        .navigationTitle(T("closing.entries"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $opened) { CheckDetailSheet(check: $0) }
        .onAppear { tools = Archive.tools(context, hasAccess: core.purchases.hasAccess) }
    }
}

@MainActor
enum Archive {
    static func tools(_ context: ModelContext, hasAccess: Bool) -> [Tool] {
        func has<Model: PersistentModel>(_ type: Model.Type) -> Bool { ((try? context.fetchCount(FetchDescriptor<Model>())) ?? 0) > 0 }
        var out: [Tool] = []
        if has(HealthValue.self) { out.append(.measure) }
        if has(SymptomLog.self) { out.append(.symptoms) }
        if has(KickSession.self) { out.append(.kicks) }
        if has(Contraction.self) { out.append(.contractions) }
        if has(BumpPhoto.self) { out.append(.bump) }
        for tool in [Tool.plan, .names] where ToolStatus.hasOwnEntries(tool, context: context) { out.append(tool) }
        if has(FoodCheck.self) { out.append(.checks) }
        if hasAccess, out.contains(where: { [.measure, .symptoms, .kicks, .contractions].contains($0) }) { out.append(.report) }
        return out
    }
}
