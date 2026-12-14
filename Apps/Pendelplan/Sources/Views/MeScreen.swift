import SwiftUI
import UniformTypeIdentifiers
import PhotoCore

/// Profil (Entwurf ich-2): oben die „Zeitkarte“ (Inhaber, Modell, seit wann), alle acht Sprachen ohne Unterseite,
/// Übersicht „was liegt auf diesem iPhone“ (Idee aus ich-3), kurze Einstellungsliste. Abo, Datenschutz und
/// „Alle Daten löschen“ (mit Bestätigung) kommen aus dem Kern.
struct MeScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(AppLock.self) private var lock
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AppStorage(LanguageSettings.storageKey) private var language = ""
    @State private var showReport = false
    @State private var showBackup = false
    @State private var showImport = false
    @State private var showPlus = false
    @State private var importData: Data?
    @State private var lockFailed = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: { store.deleteAll() }) {
                Section {
                    timecard
                        .listRowInsets(EdgeInsets(top: 10, leading: 0, bottom: 10, trailing: 0))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
                Section {
                    languageGrid
                        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                } header: {
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("me.language"))
                            .font(Style.head(.title3))
                            .foregroundStyle(Style.ink)
                            .textCase(nil)
                        Spacer()
                        Text(T("me.language.count", "\(LanguageSettings.codes.count)"))
                            .font(Style.text(.footnote))
                            .foregroundStyle(Style.mute)
                            .textCase(nil)
                    }
                } footer: {
                    Text(T("me.language.footer")).font(Style.text(.footnote))
                }
                Section {
                    toggleRow
                    row(T("me.backup"), symbol: "externaldrive", value: T("me.backup.value")) { showBackup = true }
                    row(T("me.restore"), symbol: "square.and.arrow.down", value: nil) { showImport = true }
                    Picker(selection: Binding(
                        get: { store.data.state?.rawValue ?? "" },
                        set: { raw in store.update { $0.state = GermanState(rawValue: raw) } }
                    )) {
                        Text(T("q.state.none")).tag("")
                        ForEach(GermanState.allCases) { state in
                            Text(state.officialName).tag(state.rawValue)
                        }
                    } label: {
                        Label(T("me.state.holidays"), systemImage: "map")
                            .font(Style.text(.body))
                            .foregroundStyle(Style.ink)
                    }
                    row(Brand.plusName, symbol: "ticket", value: plusValue) { showPlus = true }
                    row(T("me.report"), symbol: "doc.richtext", value: nil) { showReport = true }
                } header: {
                    Text(T("me.section.settings")).font(Style.number(.footnote)).foregroundStyle(Style.mute)
                } footer: {
                    Text(T("me.lock.footer")).font(Style.text(.footnote))
                }
                Section {
                    overview
                        .listRowInsets(EdgeInsets(top: 12, leading: 0, bottom: 12, trailing: 0))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Style.background.ignoresSafeArea())
            .tint(Style.action)
            .navigationTitle(T("tab.me"))
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showReport) { ReportSheet() }
            .sheet(isPresented: $showBackup) { BackupSheet() }
            .sheet(item: Binding(get: { importData.map(ImportedFile.init(data:)) }, set: { importData = $0?.data })) { file in
                RestoreSheet(file: file.data)
            }
            .fileImporter(isPresented: $showImport, allowedContentTypes: [.data]) { result in
                guard case .success(let url) = result else { return }
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                importData = try? Data(contentsOf: url)
            }
            .alert(T("me.lock.failed"), isPresented: $lockFailed) {
                Button(T("common.ok"), role: .cancel) {}
            }
            .plusPage(isPresented: $showPlus)
        }
    }

    // MARK: Zeitkarte

    private var childNames: [String] { store.data.children.map(\.name).filter { !$0.isEmpty } }

    private var timecard: some View {
        HStack(alignment: .top, spacing: 0) {
            PunchHoles(count: 5, spacing: 12)
                .padding(.top, 14)
                .frame(width: 24)
                .frame(maxHeight: .infinity, alignment: .top)
                .overlay(alignment: .trailing) { DashedRule(vertical: true) }
            VStack(alignment: .leading, spacing: 3) {
                Text(childNames.isEmpty ? T("me.card.title.none") : T("me.card.title", childNames.joined(separator: " & ")))
                    .font(Style.head(.title2))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Group {
                    Text(T("me.card.holder", store.name(.other)))
                    if let plan = store.data.plan {
                        Text(T("me.card.model", T("model.\(plan.model.rawValue)")))
                        Text(T("me.card.since", Fmt.day(plan.start)))
                    }
                }
                .font(Style.number(.subheadline, weight: .regular))
                .foregroundStyle(Style.ink)
                Stamp(text: core.purchases.hasAccess ? Brand.plusName : T("me.card.free"),
                      color: Style.homeB,
                      detail: core.purchases.hasAccess ? nil : [T("tab.plan"), T("tab.today"), T("tab.children")].joined(separator: " · "),
                      kind: .double, tilted: false)
                    .padding(.top, 6)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .fixedSize(horizontal: false, vertical: true)
        .background(Style.card, in: RoundedRectangle(cornerRadius: Style.radius))
        .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
        .overlay(alignment: .topLeading) {
            Text(T("me.card.label").uppercased())
                .font(Style.number(.footnote, weight: .bold))
                .tracking(1.4)
                .foregroundStyle(Style.mute)
                .offset(x: 0, y: -22)
                .accessibilityHidden(true)
        }
        .padding(.top, 22)
        .accessibilityElement(children: .combine)
    }

    // MARK: Sprache

    private var columns: Int {
        if dynamicTypeSize.isAccessibilitySize { return 1 }
        return dynamicTypeSize >= .xLarge ? 2 : 4
    }

    private var languageGrid: some View {
        let current = LanguageSettings.nativeName(LanguageSettings.effectiveCode)
        return VStack(spacing: 0) {
            Button { LanguageSettings.select("") } label: {
                ViewThatFits(in: .horizontal) {
                    HStack {
                        systemLabel(selected: language.isEmpty)
                        Spacer(minLength: 8)
                        Text(T("me.language.current", current)).font(Style.text(.footnote))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        systemLabel(selected: language.isEmpty)
                        Text(T("me.language.current", current)).font(Style.text(.footnote))
                    }
                }
                .foregroundStyle(language.isEmpty ? Color.white : Style.ink)
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                .background(language.isEmpty ? Style.action : Style.card)
                .overlay(Rectangle().stroke(Style.line, lineWidth: Style.lineWidth))
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(language.isEmpty ? .isSelected : [])
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: columns), spacing: 0) {
                ForEach(LanguageSettings.codes, id: \.self) { code in
                    let on = language == code
                    Button { LanguageSettings.select(code) } label: {
                        Text(LanguageSettings.nativeName(code))
                            .font(Style.text(.subheadline, weight: on ? .bold : .regular))
                            .foregroundStyle(on ? Color.white : Style.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(on ? Style.action : Style.card)
                            .overlay(Rectangle().stroke(Style.line, lineWidth: Style.lineWidth / 2))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .overlay(Rectangle().stroke(Style.line, lineWidth: Style.lineWidth))
        }
    }

    private func systemLabel(selected: Bool) -> some View {
        HStack(spacing: 8) {
            if selected {
                Image(systemName: "checkmark").font(.system(size: 15, weight: .bold)).accessibilityHidden(true)
            }
            Text(T("me.language.system")).font(Style.text(.body, weight: .bold))
        }
    }

    // MARK: Einstellungen

    private var toggleRow: some View {
        Toggle(isOn: Binding(
            get: { lock.isEnabled },
            set: { on in
                if on {
                    Task {
                        let ok = await lock.enable()
                        if !ok { lockFailed = true }
                    }
                } else {
                    lock.disable()
                }
            }
        )) {
            Label(T("me.lock", T(AppLock.biometryKey)), systemImage: "lock")
                .font(Style.text(.body))
                .foregroundStyle(Style.ink)
        }
        .disabled(!AppLock.isAvailable)
    }

    private var plusValue: String {
        if core.purchases.hasAccess { return T("me.plus.active") }
        let days = core.config.subscriptions.trialDays
        return days > 0 ? T("me.plus.trial", "\(days)") : T("me.plus.look")
    }

    private func row(_ title: String, symbol: String, value: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Label(title, systemImage: symbol)
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                Spacer(minLength: 8)
                if let value {
                    Text(value)
                        .font(Style.number(.footnote, weight: .regular))
                        .foregroundStyle(Style.mute)
                        .multilineTextAlignment(.trailing)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Style.mute)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: Style.tap)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Übersicht „was liegt auf diesem iPhone“

    private struct OverviewItem: Identifiable {
        let label: String
        let value: String
        var id: String { label }
    }

    private var counts: [OverviewItem] {
        let data = store.data
        return [
            OverviewItem(label: T("me.overview.plan"), value: data.plan.map { T("model.\($0.model.rawValue)") } ?? "–"),
            OverviewItem(label: T("me.overview.expenses"), value: "\(data.expenses.count)"),
            OverviewItem(label: T("me.overview.receipts"), value: "\(data.expenses.filter { $0.receiptFile != nil }.count)"),
            OverviewItem(label: T("me.overview.children"), value: "\(data.children.count)"),
            OverviewItem(label: T("me.overview.events"), value: "\(data.events.count)"),
            OverviewItem(label: T("me.overview.notes"), value: "\(data.handoverNotes.count)")
        ]
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("me.overview.title"))
                .font(Style.head(.title3))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 14) {
                    phone.frame(width: 190)
                    photoNote
                }
                VStack(alignment: .leading, spacing: 12) {
                    phone
                    photoNote
                }
            }
        }
    }

    /// Kleines iPhone mit den Zählern der gespeicherten Einträge.
    private var phone: some View {
        VStack(alignment: .leading, spacing: 0) {
            Capsule().fill(Style.ink).frame(width: 34, height: 4)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 8)
                .accessibilityHidden(true)
            ForEach(counts) { item in
                HStack(alignment: .firstTextBaseline) {
                    Text(item.label).foregroundStyle(Style.ink)
                    Spacer(minLength: 6)
                    Text(item.value).foregroundStyle(Style.homeB)
                }
                .font(Style.number(.footnote, weight: .regular))
                .padding(.vertical, 5)
                .overlay(alignment: .bottom) { DashedRule(color: Style.hairline) }
            }
        }
        .padding(12)
        .background(Style.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Style.ink, lineWidth: 2.5))
        .accessibilityElement(children: .combine)
    }

    private var photoNote: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                ForEach(0..<6, id: \.self) { _ in Rectangle().fill(Style.homeB).frame(width: 6, height: 2) }
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .bold)).foregroundStyle(Style.homeB)
            }
            .accessibilityHidden(true)
            Text(T("me.overview.photos"))
                .font(Style.text(.footnote, weight: .bold))
                .foregroundStyle(Style.ink)
            Text(T("me.overview.photos.rest"))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.ink.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct ImportedFile: Identifiable {
    let data: Data
    var id: Int { data.hashValue }
}

/// Datensicherung als verschlüsselte Datei.
struct BackupSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var password = ""
    @State private var repeated = ""
    @State private var shareItems: ShareItems?

    private var valid: Bool { password.count >= 8 && password == repeated }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField(T("backup.password"), text: $password)
                        .textContentType(.newPassword)
                    SecureField(T("backup.repeat"), text: $repeated)
                        .textContentType(.newPassword)
                } footer: {
                    Text(T("backup.footer"))
                }
                Section {
                    Button(T("backup.create")) {
                        if let url = Backup.writeFile(store.data, password: password) {
                            shareItems = ShareItems(items: [url])
                        }
                    }
                    .disabled(!valid)
                }
            }
            .navigationTitle(T("me.backup"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
            .sheet(item: $shareItems) { items in ShareSheet(items: items.items) }
        }
    }
}

/// Datensicherung einlesen (ersetzt die Daten auf diesem iPhone).
struct RestoreSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let file: Data
    @State private var password = ""
    @State private var failed = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField(T("backup.password"), text: $password)
                } footer: {
                    Text(failed ? T("restore.failed") : T("restore.footer"))
                        .foregroundStyle(failed ? Style.warning : Style.mute)
                }
                Section {
                    Button(T("restore.button"), role: .destructive) {
                        do {
                            let data = try Backup.open(file, password: password)
                            store.replace(with: data)
                            dismiss()
                        } catch {
                            failed = true
                        }
                    }
                    .disabled(password.isEmpty)
                }
            }
            .navigationTitle(T("me.restore"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
    }
}
