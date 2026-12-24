import SwiftUI
import PhotoCore
import StoreKit

/// „Ich“: genutzte Gratis-Papiere, wo die Papiere liegen, Haushalt, Einstellungen, eigene Daten, Kauf, Hilfe und Rechtliches.
/// Eigene Seite statt `CoreSettingsView` des Kerns: Dessen Datenschutz-Block beschreibt die Übertragung von Fotos an einen
/// KI-Dienst und lässt sich nicht abwählen; Folenda überträgt nichts. Kauf, Wiederherstellen, Abo verwalten, Rechtliches
/// und „Alle Daten löschen“ stehen deshalb hier.
struct MeView: View {
    @Environment(DocStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.remindersKey) private var reminders = true
    @AppStorage(Prefs.lockKey) private var lock = false
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @State private var status: ReminderStatus = .off
    @State private var household = ""
    @State private var newPerson = ""
    @State private var addingPerson = false
    @State private var exporting = false
    @State private var exported: SharedFile?
    @State private var exportFailed = false
    @State private var confirmDelete = false
    @State private var deleteFailed = false
    @State private var showManage = false
    @State private var restored: RestoreNotice?
    @State private var isRestoring = false
    @State private var versionTaps = 0

    var body: some View {
        NavigationStack {
            page
                // Nur für Bildschirmfotos der CI: `-shotScreen ichmitte|ichunten` zeigt Mitte oder Ende der Seite.
                .defaultScrollAnchor(Self.shotAnchor)
                .background(Palette.paper.ignoresSafeArea())
                .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(item: $exported, onDismiss: ArchiveExport.clear) { file in ActivitySheet(items: [file.url]).ignoresSafeArea() }
        .manageSubscriptionsSheet(isPresented: $showManage)
        .modifier(MeAlerts(exportFailed: $exportFailed, deleteFailed: $deleteFailed, restored: $restored))
        .alert(T("me.addPerson"), isPresented: $addingPerson) {
            TextField(T("me.personName"), text: $newPerson)
            Button(T("common.save")) { store.addPerson(newPerson) }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .alert(T("me.delete.title"), isPresented: $confirmDelete) {
            Button(T("me.delete.confirm"), role: .destructive, action: deleteAll)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("me.delete.body"))
        }
        .task(id: scenePhase) { status = await ReminderStatus.current() }
        .onAppear {
            household = store.index.household
            // Nur für Bildschirmfotos der CI: Export mit der Beispiel-Akte auslösen, Rückfrage zum Löschen zeigen.
            guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
            switch UserDefaults.standard.string(forKey: "shotScreen") {
            case "export": exportAll()
            case "loeschen": confirmDelete = true
            default: break
            }
        }
        .onDisappear(perform: saveHousehold)
    }

    private static var shotAnchor: UnitPoint? {
        switch UserDefaults.standard.string(forKey: "shotScreen") {
        case "ichmitte": return .center
        case "ichunten": return .bottom
        default: return nil
        }
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(meta: "", title: T("tab.me")).padding(.horizontal, -20)
                usageHero.padding(.top, 16)
                location.padding(.top, 12)
                householdCard
                settingsCard
                dataCard
                purchaseCard
                helpCard
                version
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
    }

    // MARK: Oben

    /// Große Zahl der abgelegten Papiere von den Gratis-Papieren, Balken und der Weg zu „Voll“.
    private var usageHero: some View {
        let used = store.docs.count
        let free = DocStore.freeDocuments
        let fraction = CGFloat(min(Double(used) / Double(max(free, 1)), 1))
        let full = core.purchases.hasAccess
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(used)").font(Typo.hero(56)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.5)
                Text(full ? T("me.fullUsed") : T("me.freeUsed", free))
                    .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            if !full {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Palette.surface)
                        Capsule().fill(Palette.ink).frame(width: geo.size.width * fraction)
                    }
                }
                .frame(height: 6)
                .padding(.top, 8)
                .accessibilityHidden(true)
            }
            Rectangle().fill(Palette.hair).frame(height: 1).padding(.top, 18)
            Button { core.isPaywallPresented = true } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(AppBrand.displayName + " " + T("me.voll")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                        Text(full ? T("me.vollActive") : PriceLine.text(core.purchases) ?? T("me.price.none"))
                            .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    if !full { chevron }
                }
                .padding(.vertical, 14)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(full)
        }
        .padding(.horizontal, 18).padding(.top, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceBox()
    }

    /// Wo die Papiere liegen, auch das iPhone-Backup.
    private var location: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("me.stamp.title")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
            Text(T("me.stamp.body")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.quiet)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 18).padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceBox()
        .accessibilityElement(children: .combine)
    }

    // MARK: Haushalt und Einstellungen

    private var householdCard: some View {
        group(T("me.household")) {
            TextField(T("me.householdName"), text: $household)
                .font(Typo.text(17)).foregroundStyle(Palette.ink)
                .onSubmit(saveHousehold)
                .submitLabel(.done)
                .padding(.horizontal, 18).frame(minHeight: 52)
            ForEach(store.people) { person in
                line
                HStack(spacing: 12) {
                    Text(person.name).font(Typo.text(17)).foregroundStyle(Palette.ink)
                    Spacer(minLength: 8)
                    Text(T("me.papers", store.count(for: person))).font(Typo.text(15, .regular, .subheadline))
                        .foregroundStyle(Palette.sub)
                    Menu {
                        Button(T("me.removePerson"), role: .destructive) { store.removePerson(person) }
                    } label: {
                        Image(systemName: "ellipsis").font(.system(size: 17)).foregroundStyle(Palette.quiet)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(T("me.removePerson") + ": " + person.name)
                }
                .padding(.leading, 18).padding(.trailing, 6).frame(minHeight: 52)
            }
            line
            Button { newPerson = ""; addingPerson = true } label: { row(T("me.addPerson"), symbol: "plus") }.buttonStyle(.plain)
        }
    }

    private var settingsCard: some View {
        group(T("me.settings")) {
            Toggle(isOn: $lock) { Text(T("me.faceID")).font(Typo.text(17)).foregroundStyle(Palette.ink) }
                .disabled(!AppLock.isAvailable && !lock)
                .onChange(of: lock) { _, on in
                    guard on else { return }
                    Task { if !(await AppLock.unlock()) { lock = false } }
                }
                .padding(.horizontal, 18).frame(minHeight: 52)
            line
            Toggle(isOn: $reminders) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("me.reminders")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                    // Schalter an, aber das iPhone lässt keine Mitteilungen durch: nicht so tun, als kämen welche.
                    if status == .notAsked || status == .denied {
                        Text(T("me.reminders.blocked")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.missing)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .onChange(of: reminders) { _, on in
                Task {
                    if on { await ReminderPlanner.askAndPlan(store: store) } else { await ReminderPlanner.refresh(store: store) }
                    status = await ReminderStatus.current()
                }
            }
            .padding(.horizontal, 18).padding(.vertical, 8).frame(minHeight: 52)
            if status == .notAsked || status == .denied {
                Button(action: allowReminders) {
                    row(status == .denied ? T("camera.settings") : T("deadlines.allow"), symbol: status == .denied ? "arrow.up.right" : "chevron.right")
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("allowReminders")
            }
            line
            picker(T("settings.language"), $language) {
                Text(T("settings.language.system")).tag("")
                ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
            }
            line
            picker(T("settings.appearance"), $appearance) {
                Text(T("settings.appearance.system")).tag(0)
                Text(T("settings.appearance.light")).tag(1)
                Text(T("settings.appearance.dark")).tag(2)
            }
        }
        .tint(Palette.ok)
    }

    // MARK: Daten, Kauf, Hilfe

    private var dataCard: some View {
        group(T("me.data")) {
            exportRow
            line
            NavigationLink { DataSheetView() } label: { row(T("me.datasheet"), symbol: "chevron.right") }.buttonStyle(.plain)
            line
            Button { confirmDelete = true } label: { row(T("me.delete"), color: Palette.warn) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("deleteAll")
        }
    }

    private var exportRow: some View {
        Button(action: exportAll) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("me.export")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                    Text(exporting ? T("me.export.working") : T("me.export.detail"))
                        .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if exporting {
                    ProgressView()
                } else {
                    Image(systemName: "square.and.arrow.up").font(.system(size: 17)).foregroundStyle(Palette.quiet)
                }
            }
            .padding(.horizontal, 18).padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(exporting || store.docs.isEmpty)
        .opacity(store.docs.isEmpty ? 0.45 : 1)
        .accessibilityIdentifier("exportAll")
    }

    private var purchaseCard: some View {
        group(T("me.purchase"), note: purchaseNote) {
            Button {
                isRestoring = true
                Task {
                    restored = RestoreNotice.make(await core.purchases.restorePurchases())
                    isRestoring = false
                }
            } label: { row(T("access.restoreLong")) }
                .buttonStyle(.plain)
                .disabled(isRestoring)
                .overlay(alignment: .trailing) { if isRestoring { ProgressView().padding(.trailing, 18) } }
            line
            Button { showManage = true } label: { row(T("me.manage"), symbol: "chevron.right") }.buttonStyle(.plain)
            if core.purchases.developerUnlock {
                line
                Button { core.purchases.setDeveloperUnlock(false) } label: { row(T("me.testOff")) }.buttonStyle(.plain)
            }
        }
    }

    private var purchaseNote: String {
        if core.purchases.hasLifetime { return T("me.purchase.lifetime") }
        return core.purchases.isPremium ? T("me.purchase.active") : T("me.purchase.none")
    }

    private var helpCard: some View {
        group(T("me.help")) {
            if let support = core.config.legal.support {
                Button { openURL(support) } label: { row(T("me.support"), symbol: "arrow.up.right") }.buttonStyle(.plain)
                line
            }
            Button { UserDefaults.standard.set(0, forKey: AppRoot.stageKey) } label: { row(T("me.intro"), symbol: "chevron.right") }
                .buttonStyle(.plain)
            line
            Button { openURL(core.config.legal.terms) } label: { row(T("me.terms"), symbol: "arrow.up.right") }.buttonStyle(.plain)
            line
            Button { openURL(core.config.legal.privacy) } label: { row(T("me.privacy"), symbol: "arrow.up.right") }.buttonStyle(.plain)
        }
    }

    private var version: some View {
        let info = Bundle.main.infoDictionary
        let number = info?["CFBundleShortVersionString"] as? String ?? "1.0", build = info?["CFBundleVersion"] as? String ?? "1"
        return Text(AppBrand.displayName + " \(number) (\(build))")
            .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
            // Testzugang für TestFlight (im App Store ohne Wirkung).
            .onTapGesture {
                versionTaps += 1
                guard versionTaps >= 7, core.purchases.canUseDeveloperUnlock else { return }
                versionTaps = 0
                core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
                Haptics.success()
            }
            .padding(.top, 16)
    }

    // MARK: Bausteine

    private func group<Content: View>(_ title: String, note: String? = nil, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(Typo.fitting(title, 19, .semibold, .title3, inset: 40)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 28).padding(.bottom, 10)
            VStack(spacing: 0) { content() }.surfaceBox()
            if let note {
                Text(note).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 18).padding(.top, 8)
            }
        }
    }

    private var line: some View { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 18) }

    private var chevron: some View {
        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.sub).accessibilityHidden(true)
    }

    private func row(_ title: String, symbol: String? = nil, color: Color = Palette.ink) -> some View {
        HStack(spacing: 12) {
            Text(title).font(Typo.fitting(title, 17, .regular, inset: 106)).foregroundStyle(color)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            if let symbol {
                Image(systemName: symbol).font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.sub).accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 18).padding(.vertical, 8)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }

    private func picker<Value: Hashable, Options: View>(_ title: String, _ value: Binding<Value>,
                                                        @ViewBuilder options: () -> Options) -> some View {
        HStack(spacing: 8) {
            Text(title).font(Typo.text(17)).foregroundStyle(Palette.ink).accessibilityHidden(true)
            Spacer(minLength: 8)
            Picker(title, selection: value, content: options)
                .labelsHidden()
                .tint(Palette.quiet)
        }
        .padding(.leading, 18).padding(.trailing, 6).frame(minHeight: 52)
    }

    // MARK: Handlungen

    /// Erlaubnis gleich hier einholen; hat iOS sie schon abgelehnt, hilft nur der Weg in die iPhone-Einstellungen.
    private func allowReminders() {
        if status == .denied {
            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            return
        }
        Task {
            await ReminderPlanner.askAndPlan(store: store)
            status = await ReminderStatus.current()
        }
    }

    private func saveHousehold() {
        if household != store.index.household { store.setHousehold(household) }
    }

    /// Alle Papiere als ZIP packen (im Hintergrund) und das Teilen-Menü öffnen. Auch ohne Abo: Es sind Ihre Papiere.
    private func exportAll() {
        let docs = store.docs, people = store.people, root = store.root
        exporting = true
        Task {
            let url = await Task.detached(priority: .userInitiated) {
                try? ArchiveExport.build(docs: docs, people: people) { root.appendingPathComponent($0.fileName) }
            }.value
            exporting = false
            if let url { exported = SharedFile(url: url) } else { exportFailed = true }
        }
    }

    private func deleteAll() {
        Task {
            guard await Cleanup.eraseEverything(store: store) else {
                deleteFailed = true
                return
            }
            household = ""
            nav.tab = .archive
            core.resetOnboarding()
        }
    }
}

/// Meldungen auf „Ich“ (Export, Löschen, Käufe).
private struct MeAlerts: ViewModifier {
    @Binding var exportFailed: Bool
    @Binding var deleteFailed: Bool
    @Binding var restored: RestoreNotice?

    func body(content: Content) -> some View {
        content
            .alert(T("me.export.failed"), isPresented: $exportFailed) { Button(T("common.close"), role: .cancel) {} }
            .alert(T("me.delete.failed"), isPresented: $deleteFailed) { Button(T("common.close"), role: .cancel) {} }
            .alert(restored?.title ?? "", isPresented: Binding(get: { restored != nil }, set: { if !$0 { restored = nil } }),
                   presenting: restored) { _ in
                Button(T("common.close"), role: .cancel) {}
            } message: { info in
                if !info.message.isEmpty { Text(info.message) }
            }
    }
}

/// Datenblatt der App (SOLL.md 10): was auf dem iPhone gespeichert wird und was hinausgeht.
struct DataSheetView: View {
    var body: some View {
        List {
            Section(T("sheet.local.title")) {
                Text(T("sheet.local.1"))
                Text(T("sheet.local.2"))
                Text(T("sheet.local.3"))
            }
            Section(T("sheet.backup.title")) {
                Text(T("sheet.backup.1"))
            }
            Section(T("sheet.out.title")) {
                Text(T("sheet.out.1"))
                Text(T("sheet.out.3"))
                Text(T("sheet.out.2"))
            }
            Section(T("sheet.never.title")) {
                Text(T("sheet.never.1"))
            }
        }
        .font(Typo.text(16))
        .scrollContentBackground(.hidden)
        .background(Palette.paper.ignoresSafeArea())
        .navigationTitle(T("me.datasheet"))
        .toolbar(.visible, for: .navigationBar)
    }
}
