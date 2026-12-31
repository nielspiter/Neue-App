import SwiftUI
import PhotoCore
import StoreKit

/// „Ich“: die genutzten Gratis-Papiere, darunter zwei Gruppen mit allem, was man einstellt oder nachschlägt.
/// Eigene Seite statt `CoreSettingsView` des Kerns: Dessen Datenschutz-Block beschreibt die Übertragung von Fotos an einen
/// KI-Dienst und lässt sich nicht abwählen; Folenda überträgt nichts. Kauf, Wiederherstellen, Abo verwalten, Rechtliches
/// und „Alle Daten löschen“ stehen deshalb hier.
struct MeView: View {
    enum Page: Hashable { case household, data, help, sheet }

    @Environment(DocStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.lockKey) private var lock = false
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var path: [Page] = Self.shotPath

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenHeader(title: T("tab.me"))
                    usage.padding(.top, 14)
                    // Wenig Luft: Die Zeile bringt eigene mit, und die letzte Gruppe steht so ganz über der Leiste. Bei sehr großer Schrift
                    // füllt der Text die Zeile aus, dann braucht sie den Abstand.
                    fullRow.padding(.top, isLarge ? 20 : 6)
                    settings.padding(.top, 18)
                    more.padding(.top, 24)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Palette.paper.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { page in
                switch page {
                case .household: HouseholdPage()
                case .data: DataPage()
                case .help: HelpPage()
                case .sheet: DataSheetView()
                }
            }
        }
    }

    /// Nur für Bildschirmfotos der CI: `-shotScreen ichhaushalt|ichdaten|ichhilfe|export|loeschen` öffnet die Unterseite.
    private static var shotPath: [Page] {
        switch UserDefaults.standard.string(forKey: "shotScreen") {
        case "ichhaushalt": return [.household]
        case "ichdaten", "export", "loeschen": return [.data]
        case "ichhilfe": return [.help]
        default: return []
        }
    }

    // MARK: Oben

    /// Große Zahl der abgelegten Papiere, darunter die fünfzehn Gratis-Plätze in zwei Reihen: belegt ist das Papier selbst zu sehen.
    private var usage: some View {
        let filed = store.docs.count, isFull = core.purchases.hasAccess
        let caption = isFull ? T("me.fullUsed", count: filed) : T("me.freeUsed", DocStore.freeDocuments)
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .bottom, spacing: 11))
        return VStack(alignment: .leading, spacing: 18) {
            layout {
                BigText(text: "\(filed)", size: 60, limit: 80, width: 200)
                Text(caption).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, isLarge ? 0 : 7)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(filed) " + caption)
            if !isFull, !isLarge { places }
        }
    }

    private var places: some View {
        let free = DocStore.freeDocuments
        let docs = Array(store.docs.prefix(free))
        let perRow = 8, gap: CGFloat = 8
        let width = ((Typo.contentWidth - CGFloat(perRow - 1) * gap) / CGFloat(perRow)).rounded(.down)
        let columns = Array(repeating: GridItem(.fixed(width), spacing: gap), count: perRow)
        return LazyVGrid(columns: columns, alignment: .leading, spacing: gap) {
            ForEach(0..<free, id: \.self) { i in
                if i < docs.count {
                    PageMini(url: store.pdfURL(for: docs[i]), width: width, radius: 3)
                } else {
                    PageGap(width: width, radius: 3)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityHidden(true)
    }

    @ViewBuilder private var fullRow: some View {
        let name = Text(AppBrand.displayName + " " + T("me.voll")).font(Typo.text(17, .semibold)).foregroundColor(Palette.ink)
        if core.purchases.hasAccess {
            Text(T("me.vollActive")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44)
        } else {
            Button { core.isPaywallPresented = true } label: {
                HStack(spacing: 10) {
                    (name + Text(", " + T("me.noLimit")).font(Typo.text(17)).foregroundColor(Palette.quiet))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    Chevron()
                }
                .padding(.trailing, 4)
                .frame(minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("openPaywall")
        }
    }

    // MARK: Einstellungen

    private var householdTitle: String {
        store.index.household.isEmpty ? T("me.household") : T("me.householdNamed", store.index.household)
    }

    private var lockTitle: String {
        switch AppLock.method {
        case .faceID: return T("me.lock.faceID")
        case .touchID: return T("me.lock.touchID")
        case .code: return T("me.lock.code")
        }
    }

    private var settings: some View {
        MeGroup {
            Button { path.append(.household) } label: { MeRow(title: householdTitle, value: store.people.map(\.name).joined(separator: ", ")) }
                .accessibilityIdentifier("household")
            MeLine()
            Toggle(isOn: $lock) { switchLabel(lockTitle) }
                .toggleStyle(.ink)
                .disabled(!AppLock.isAvailable && !lock)
                .opacity(AppLock.isAvailable || lock ? 1 : 0.45)
                .onChange(of: lock) { _, on in
                    guard on, !AppClock.isDemo else { return }
                    Task { if !(await AppLock.unlock()) { lock = false } }
                }
                .modifier(MeRowSpace())
            MeLine()
            reminderSwitch
            MeLine()
            languageRow
            MeLine()
            appearanceRow
            if LookVariant.isTestBuild {
                MeLine()
                lookRow
            }
        }
    }

    private func switchLabel(_ title: String) -> some View {
        Text(title).font(Typo.fitting(title, 17, .regular, inset: 150)).foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Der Schalter ist nur an, wenn das iPhone Mitteilungen auch durchlässt.
    @ViewBuilder private var reminderSwitch: some View {
        Toggle(isOn: Binding(get: { nav.reminders == .on }, set: { setReminders($0) })) {
            VStack(alignment: .leading, spacing: 2) {
                switchLabel(T("me.reminders"))
                if nav.reminders == .denied {
                    Text(T("me.reminders.blocked")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .toggleStyle(.ink)
        .disabled(nav.reminders == nil)
        .accessibilityIdentifier("reminderSwitch")
        .modifier(MeRowSpace())
        if nav.reminders == .denied {
            MeLine()
            Button { setReminders(true) } label: { MeRow(title: T("camera.settings")) }
                .accessibilityIdentifier("allowReminders")
        }
    }

    private var languageRow: some View {
        Menu {
            Picker(T("settings.language"), selection: $language) {
                Text(T("settings.language.system")).tag("")
                ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
            }
        } label: { MeRow(title: T("settings.language"), value: AppLang.nativeName(AppLang.current)) }
            .accessibilityIdentifier("language")
    }

    private var appearanceRow: some View {
        let names = [T("settings.appearance.system"), T("settings.appearance.light"), T("settings.appearance.dark")]
        return Menu {
            Picker(T("settings.appearance"), selection: $appearance) {
                ForEach(names.indices, id: \.self) { Text(names[$0]).tag($0) }
            }
        } label: { MeRow(title: T("settings.appearance"), value: names.indices.contains(appearance) ? names[appearance] : names[0]) }
    }

    /// Nur in Testversionen: bisherige oder neue Startseite.
    private var lookRow: some View {
        let chosen: LookVariant = LookVariant(rawValue: lookRaw) ?? .classic
        return Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: { MeRow(title: T("look.title"), value: chosen.title) }
            .accessibilityIdentifier("lookVariant")
    }

    private var more: some View {
        MeGroup {
            Button { path.append(.data) } label: { MeRow(title: T("me.data"), value: T("me.data.where")) }
                .accessibilityIdentifier("yourData")
            MeLine()
            Button { path.append(.help) } label: { MeRow(title: T("me.help")) }
                .accessibilityIdentifier("help")
        }
    }

    /// Einschalten holt gleich die Erlaubnis ein; hat iOS sie schon abgelehnt, führt es in die iPhone-Einstellungen. Der
    /// Schalter springt erst um, wenn Erinnerungen wirklich kommen.
    private func setReminders(_ on: Bool) {
        Task {
            if on {
                await nav.enableReminders(store: store) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            } else {
                await nav.turnOffReminders(store: store)
            }
        }
    }
}

// MARK: Bausteine

/// Weiße Gruppe mit Zeilen.
struct MeGroup<Rows: View>: View {
    @ViewBuilder var rows: () -> Rows

    var body: some View {
        VStack(alignment: .leading, spacing: 0, content: rows)
            .buttonStyle(.plain)
            .surfaceBox()
    }
}

struct MeLine: View {
    var body: some View { Hairline().padding(.leading, 16) }
}

struct MeRowSpace: ViewModifier {
    func body(content: Content) -> some View {
        content.padding(.horizontal, 16).padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
    }
}

/// Zeile einer Gruppe: Titel, ruhiger Wert, Pfeil. Bei sehr großer Schrift steht der Wert unter dem Titel.
struct MeRow: View {
    let title: String
    var value = ""
    var detail = ""
    var color: Color = Palette.ink
    var hasArrow = true
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(Typo.fitting(title, 17, .regular, inset: 110)).foregroundStyle(color)
                if !detail.isEmpty { quiet(detail) }
                if isLarge, !value.isEmpty { quiet(value) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if !isLarge, !value.isEmpty { quiet(value).lineLimit(1) }
            if hasArrow { Chevron() }
        }
        .modifier(MeRowSpace())
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func quiet(_ text: String) -> some View {
        Text(text).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
    }
}

/// Unterseite von „Ich“ mit eigenem Zurück.
struct MeSubpage<Content: View>: View {
    let title: String
    @ViewBuilder var content: () -> Content
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Button { dismiss() } label: {
                    HStack(spacing: 4) {
                        GlyphView(glyph: .back, size: 20, weight: 2)
                        Text(T("tab.me")).font(Typo.text(17))
                    }
                    .foregroundStyle(Palette.quiet)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.back"))
                .padding(.leading, -5).padding(.top, 5)
                Text(title).font(Typo.title(for: title)).tracking(-0.5).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 3).padding(.bottom, 18)
                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.bottom, 28)
        }
        .background(Palette.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct MeNote: View {
    let text: String

    var body: some View {
        Text(text).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.quiet)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: Unterseiten

/// Name des Haushalts und die Personen darin.
struct HouseholdPage: View {
    @Environment(DocStore.self) private var store
    @State private var household = ""
    @State private var newPerson = ""
    @State private var addingPerson = false
    /// Zuletzt entfernt: „Rückgängig“ steht da, bis die Seite verlassen wird.
    @State private var removed: DocStore.RemovedPerson?
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        MeSubpage(title: T("me.household")) {
            MeGroup {
                TextField(T("me.householdName"), text: $household)
                    .font(Typo.text(17)).foregroundStyle(Palette.ink)
                    .onSubmit(save)
                    .submitLabel(.done)
                    .modifier(MeRowSpace())
                    .accessibilityIdentifier("householdName")
                ForEach(store.people) { person in
                    MeLine()
                    personRow(person)
                }
                MeLine()
                Button {
                    newPerson = ""
                    addingPerson = true
                } label: { MeRow(title: T("me.addPerson")) }
            }
            if let removed { undoRow(removed).padding(.top, 14) }
        }
        .holdsIncoming(when: addingPerson)
        .alert(T("me.addPerson"), isPresented: $addingPerson) {
            TextField(T("me.personName"), text: $newPerson)
            Button(T("common.save")) { store.addPerson(newPerson) }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .onAppear { household = store.index.household }
        .onDisappear(perform: save)
        // Beendet das iPhone die App im Hintergrund, ist der halb getippte Name sonst weg.
        .onChange(of: scenePhase) { _, phase in if phase != .active { save() } }
    }

    private func undoRow(_ removed: DocStore.RemovedPerson) -> some View {
        MeGroup {
            Button {
                if store.restorePerson(removed) { self.removed = nil }
            } label: { MeRow(title: T("common.undo"), detail: T("me.personRemoved", removed.person.name), hasArrow: false) }
                .accessibilityIdentifier("undoRemovePerson")
        }
    }

    private func personRow(_ person: Person) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(person.name).font(Typo.text(17)).foregroundStyle(Palette.ink)
                Text(T("me.papers", count: store.count(for: person))).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Menu {
                Button(T("me.removePerson"), role: .destructive) { removed = store.removePerson(person) }
            } label: {
                Image(systemName: "ellipsis").font(.system(size: 17)).foregroundStyle(Palette.quiet)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(T("me.removePerson") + ": " + person.name)
        }
        .padding(.leading, 16).padding(.trailing, 4).padding(.vertical, 6)
        .frame(minHeight: 50)
    }

    private func save() {
        if household != store.index.household { store.setHousehold(household) }
    }
}

/// Wo die Papiere liegen, Export, Datenblatt und Löschen.
struct DataPage: View {
    @Environment(DocStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @State private var exporting = false
    @State private var exported: SharedFile?
    @State private var exportFailed = false
    @State private var confirmDelete = false
    @State private var deleteFailed = false

    var body: some View {
        MeSubpage(title: T("me.data")) {
            MeNote(text: T("me.stamp.body")).padding(.bottom, 20)
            MeGroup {
                Button(action: exportAll) {
                    MeRow(title: T("me.export"), detail: exporting ? T("me.export.working") : T("me.export.detail"), hasArrow: !exporting)
                        .overlay(alignment: .trailing) { if exporting { ProgressView().padding(.trailing, 16) } }
                }
                .disabled(exporting || store.docs.isEmpty)
                .opacity(store.docs.isEmpty ? 0.45 : 1)
                .accessibilityIdentifier("exportAll")
                MeLine()
                NavigationLink(value: MeView.Page.sheet) { MeRow(title: T("me.datasheet")) }
            }
            MeGroup {
                Button { confirmDelete = true } label: { MeRow(title: T("me.delete"), color: Palette.warn, hasArrow: false) }
                    .accessibilityIdentifier("deleteAll")
            }
            .padding(.top, 20)
        }
        .sheet(item: $exported, onDismiss: ArchiveExport.clear) { file in ActivitySheet(items: [file.url]).ignoresSafeArea() }
        .holdsIncoming(when: exported != nil || exportFailed || deleteFailed || confirmDelete)
        .alert(T("me.export.failed"), isPresented: $exportFailed) { Button(T("common.close"), role: .cancel) {} }
        .alert(T("me.delete.failed"), isPresented: $deleteFailed) { Button(T("common.close"), role: .cancel) {} }
        .alert(T("me.delete.title"), isPresented: $confirmDelete) {
            Button(T("me.delete.confirm"), role: .destructive, action: deleteAll)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("me.delete.body"))
        }
        .onAppear {
            // Nur für Bildschirmfotos der CI: Export mit der Beispiel-Akte auslösen, Rückfrage zum Löschen zeigen.
            guard AppClock.isDemo else { return }
            switch UserDefaults.standard.string(forKey: "shotScreen") {
            case "export": exportAll()
            case "loeschen": confirmDelete = true
            default: break
            }
        }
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
            nav.tab = .archive
            core.resetOnboarding()
        }
    }
}

/// Hilfe, Käufe und Rechtliches.
struct HelpPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @State private var showManage = false
    @State private var restored: RestoreNotice?
    @State private var isRestoring = false
    @State private var versionTaps = 0

    private var purchaseNote: String {
        if core.purchases.hasLifetime { return T("me.purchase.lifetime") }
        return core.purchases.isPremium ? T("me.purchase.active") : T("me.purchase.none")
    }

    var body: some View {
        MeSubpage(title: T("me.help")) {
            help
            SectionLabel(title: T("me.purchase")).padding(.top, 28)
            MeNote(text: purchaseNote).padding(.top, 4).padding(.bottom, 12)
            purchase
            SectionLabel(title: T("me.legal")).padding(.top, 28).padding(.bottom, 12)
            legal
            version.padding(.top, 20)
        }
        .manageSubscriptionsSheet(isPresented: $showManage)
        .holdsIncoming(when: showManage || restored != nil)
        .alert(restored?.title ?? "", isPresented: Binding(get: { restored != nil }, set: { if !$0 { restored = nil } }),
               presenting: restored) { _ in
            Button(T("common.close"), role: .cancel) {}
        } message: { info in
            if !info.message.isEmpty { Text(info.message) }
        }
    }

    private var help: some View {
        MeGroup {
            if let support = core.config.legal.support {
                Button { openURL(support) } label: { MeRow(title: T("me.support")) }
                MeLine()
            }
            Button { UserDefaults.standard.set(0, forKey: AppRoot.stageKey) } label: { MeRow(title: T("me.intro")) }
        }
    }

    private var purchase: some View {
        MeGroup {
            Button(action: restore) {
                MeRow(title: T("access.restoreLong"), hasArrow: !isRestoring)
                    .overlay(alignment: .trailing) { if isRestoring { ProgressView().padding(.trailing, 16) } }
            }
            .disabled(isRestoring)
            MeLine()
            Button { showManage = true } label: { MeRow(title: T("me.manage")) }
            if core.purchases.developerUnlock {
                MeLine()
                Button { core.purchases.setDeveloperUnlock(false) } label: { MeRow(title: T("me.testOff")) }
            }
        }
    }

    private var legal: some View {
        MeGroup {
            Button { openURL(core.config.legal.terms) } label: { MeRow(title: T("me.terms")) }
            MeLine()
            Button { openURL(core.config.legal.privacy) } label: { MeRow(title: T("me.privacy")) }
        }
    }

    private var version: some View {
        let info = Bundle.main.infoDictionary
        let number = info?["CFBundleShortVersionString"] as? String ?? "1.0", build = info?["CFBundleVersion"] as? String ?? "1"
        return Text(AppBrand.displayName + " \(number) (\(build))")
            .font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.sub)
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
    }

    private func restore() {
        isRestoring = true
        Task {
            restored = RestoreNotice.make(await core.purchases.restorePurchases())
            isRestoring = false
        }
    }
}

/// Datenblatt der App (SOLL.md 10): was auf dem iPhone gespeichert wird und was hinausgeht.
struct DataSheetView: View {
    private struct Part: Identifiable {
        let id: String
        let lines: [String]
    }

    private var parts: [Part] {
        [Part(id: T("sheet.local.title"), lines: [T("sheet.local.1"), T("sheet.local.2"), T("sheet.local.3")]),
         Part(id: T("sheet.backup.title"), lines: [T("sheet.backup.1")]),
         Part(id: T("sheet.out.title"), lines: [T("sheet.out.1"), T("sheet.out.3"), T("sheet.out.2")]),
         Part(id: T("sheet.never.title"), lines: [T("sheet.never.1")])]
    }

    var body: some View {
        MeSubpage(title: T("me.datasheet")) {
            VStack(alignment: .leading, spacing: 26) {
                ForEach(parts) { part in
                    VStack(alignment: .leading, spacing: 8) {
                        SectionLabel(title: part.id)
                        ForEach(part.lines, id: \.self) { MeNote(text: $0) }
                    }
                }
            }
        }
    }
}
