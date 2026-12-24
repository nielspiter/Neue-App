import SwiftUI
import PhotosUI
import PhotoCore

/// Bereich „Mehr“ (Entwurf Mehr-A1): Betrieb, Arbeiten, Konto (Abo, Hilfe, Datenschutz aus dem Kern).
struct MoreView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(\.theme) private var theme

    /// Mehr (Schlussfassung v2, s6, Astras Gegenentwurf): oben der Briefkopf als gesetztes Blatt mit Raster –
    /// Name, Inhaber, Anschrift, dann Steuernummer, USt-IdNr., Zahlungsziel, Kleinunternehmer und IBAN als Zeilen.
    private var letterhead: some View {
        let c = store.company
        let p = c.party
        let address = [p.street, [p.postcode, p.city].filter { !$0.isEmpty }.joined(separator: " ")]
            .filter { !$0.isEmpty }.joined(separator: " · ")
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(p.name.isEmpty ? T("more.company.missing") : p.name)
                        .font(.app(.title3, .semibold))
                        .foregroundStyle(p.name.isEmpty ? Palette.alert : Palette.ink)
                        .lineLimit(2)
                    if !p.contactPerson.isEmpty {
                        Text(p.contactPerson).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                    }
                    if !address.isEmpty {
                        Text(address).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                    }
                }
                Spacer(minLength: 8)
                if let logo = ImageStore.load(c.logoFileName) {
                    Image(uiImage: logo).resizable().scaledToFit().frame(width: 44, height: 44)
                        .accessibilityHidden(true)
                }
            }
            Rectangle().fill(Palette.line).frame(height: 1).padding(.vertical, 14)
            VStack(spacing: 8) {
                gridRow(T("more.grid.taxNumber"), p.taxNumber)
                gridRow(T("more.grid.vatID"), p.vatID)
                gridRow(T("more.grid.terms"), T("more.grid.days", c.paymentDays))
                gridRow(T("more.grid.small"), c.isSmallBusiness ? T("common.yes") : T("common.no"))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("IBAN").font(.app(.subheadline)).foregroundStyle(Palette.muted)
                Text(c.iban.isEmpty ? "–" : c.iban)
                    .font(.app(.body)).monospacedDigit()
                    .foregroundStyle(c.iban.isEmpty ? Palette.muted : Palette.ink)
            }
            .padding(.top, 12)
            .accessibilityElement(children: .combine)
        }
        .accessibilityElement(children: .contain)
    }

    private func gridRow(_ title: String, _ value: String) -> some View {
        SideBySide {
            Text(title).foregroundStyle(Palette.muted)
        } trailing: {
            Text(value.isEmpty ? "–" : value)
                .monospacedDigit()
                .foregroundStyle(value.isEmpty ? Palette.muted : Palette.ink)
        }
        .font(.app(.subheadline))
        .accessibilityElement(children: .combine)
    }

    var body: some View {
        NavigationStack {
            CoreSettingsView(
                layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal],
                                           titles: [.subscription: T("more.account")]),
                onDeleteAllData: { AppReset.deleteAll(store: store, navigator: navigator) }
            ) {
                Section {
                    VStack(spacing: 0) {
                        letterhead
                        NavigationLink {
                            CompanyForm()
                        } label: {
                            Text(T("more.letterhead.edit"))
                                .font(.app(.subheadline, .semibold))
                                .foregroundStyle(Palette.ink)
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 10)
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text(T("more.letterhead.onInvoices"))
                }
                Section {
                    NavigationLink {
                        TaxForm()
                    } label: {
                        Label(T("more.tax"), systemImage: "number")
                    }
                    NavigationLink {
                        BankForm()
                    } label: {
                        Label(T("more.bank"), systemImage: "banknote")
                    }
                    Toggle(isOn: Binding(get: { store.company.isSmallBusiness }, set: { on in
                        var company = store.company
                        company.isSmallBusiness = on
                        store.saveCompany(company)
                    })) {
                        Label(T("more.smallBusiness"), systemImage: "percent")
                    }
                    .tint(theme.accent)
                    Toggle(isOn: Binding(get: { store.company.prefersEInvoice }, set: { on in
                        var company = store.company
                        company.prefersEInvoice = on
                        store.saveCompany(company)
                    })) {
                        Label(T("more.prefersEInvoice"), systemImage: "doc.badge.gearshape")
                    }
                    .tint(theme.accent)
                    Stepper(value: Binding(get: { store.company.paymentDays }, set: { days in
                        var company = store.company
                        company.paymentDays = days
                        store.saveCompany(company)
                    }), in: 0...90, step: 7) {
                        Label(T("more.paymentDays", store.company.paymentDays), systemImage: "calendar")
                    }
                } header: {
                    Text(T("more.business"))
                } footer: {
                    Text(T("more.smallBusiness.footer"))
                }
                Section {
                    NavigationLink {
                        ArticlesView()
                    } label: {
                        Label(T("articles.title"), systemImage: "tray.full")
                    }
                    NavigationLink {
                        OverviewView()
                    } label: {
                        Label(T("overview.title"), systemImage: "chart.bar")
                    }
                } header: {
                    Text(T("more.work"))
                } footer: {
                    Text(T("more.local"))
                }
                Section {
                    DepositStepper()
                }
                Section {
                    DueReminderToggle()
                }
                Section {
                    NavigationLink {
                        LanguageView()
                    } label: {
                        LabeledContent {
                            Text(LanguageSettings.shared.choice.nativeName)
                        } label: {
                            Label(T("language.title"), systemImage: "globe")
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Palette.canvas.ignoresSafeArea())
            .safeAreaInset(edge: .top, spacing: 0) {
                PageHeader(title: T("tab.more"))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(Palette.canvas.ignoresSafeArea(edges: .top))
            }
            .navigationTitle(T("tab.more"))
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

/// „Alle Daten löschen“: Dokumente, Kunden, Artikel, Firmendaten, Bilder, erzeugte Dateien, geplante Mitteilungen und
/// die Einstellungen der App. Danach ist alles wie beim ersten Start.
@MainActor
enum AppReset {
    static let settingKeys = [InvoiceReminders.settingKey, DepositSetting.key]

    @discardableResult
    static func deleteAll(store: BillingStore, navigator: Navigator, defaults: UserDefaults = .standard) -> Task<Void, Never> {
        store.deleteAll()
        settingKeys.forEach(defaults.removeObject(forKey:))
        LanguageSettings.shared.select(.system)
        navigator.closeAll()
        navigator.tab = "invoices"
        return Task { await DueReminders.cancelAll(group: InvoiceReminders.group) }
    }
}

/// Firma und Kontakt (Pflichtangaben auf jeder Rechnung, Kontakt für die E-Rechnung).
struct CompanyForm: View {
    @Environment(BillingStore.self) private var store
    @State private var company = Company()
    @State private var loaded = false

    var body: some View {
        Form {
            Section {
                PartyFields(party: $company.party)
            } footer: {
                Text(T("company.footer"))
            }
            Section(T("more.tax")) {
                TextField(T("party.taxNumber"), text: $company.party.taxNumber)
                TextField(T("party.vatID"), text: $company.party.vatID)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
            }
            Section(T("more.bank")) {
                BankFields(company: $company)
            }
            LogoSection(company: $company)
        }
        .navigationTitle(T("more.company"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if !loaded { company = store.company; loaded = true }
        }
        .onChange(of: company) { _, new in
            if loaded { store.saveCompany(new) }
        }
    }
}

/// Steuernummer und USt-IdNr.
struct TaxForm: View {
    @Environment(BillingStore.self) private var store

    var body: some View {
        Form {
            Section {
                TextField(T("party.taxNumber"), text: binding(\.party.taxNumber))
                TextField(T("party.vatID"), text: binding(\.party.vatID))
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
            } footer: {
                Text(T("tax.footer"))
            }
        }
        .navigationTitle(T("more.tax"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func binding(_ path: WritableKeyPath<Company, String>) -> Binding<String> {
        Binding(get: { store.company[keyPath: path] }, set: { value in
            var company = store.company
            company[keyPath: path] = value
            store.saveCompany(company)
        })
    }
}

struct BankForm: View {
    @Environment(BillingStore.self) private var store

    var body: some View {
        Form {
            Section {
                BankFields(company: Binding(get: { store.company }, set: { store.saveCompany($0) }))
            } footer: {
                Text(T("bank.footer"))
            }
        }
        .navigationTitle(T("more.bank"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct BankFields: View {
    @Binding var company: Company

    var body: some View {
        TextField(T("bank.iban"), text: $company.iban)
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled()
        TextField(T("bank.bic"), text: $company.bic)
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled()
        TextField(T("bank.name"), text: $company.bankName)
    }
}

/// Artikel und Preise (Arbeitsstunde, Anfahrt, Material …).
struct ArticlesView: View {
    @Environment(BillingStore.self) private var store
    @State private var editing: LineItem?

    var body: some View {
        List {
            if store.articles.isEmpty {
                Text(T("articles.empty")).foregroundStyle(Palette.muted)
            }
            ForEach(store.articles) { article in
                Button { editing = article.item } label: {
                    LineItemRow(item: article.item, isSmallBusiness: store.company.isSmallBusiness)
                }
            }
            .onDelete { offsets in
                let ids = offsets.map { store.articles[$0].id }
                ids.forEach(store.deleteArticle)
            }
        }
        .navigationTitle(T("articles.title"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    editing = LineItem(title: "", unitPriceCents: 0, tax: store.company.isSmallBusiness ? .smallBusiness : .full)
                } label: {
                    Image(systemName: "plus").accessibilityLabel(T("item.add"))
                }
            }
        }
        .sheet(item: $editing) { item in
            LineItemEditor(item: item, isSmallBusiness: store.company.isSmallBusiness) { updated, _ in
                if let existing = store.articles.first(where: { $0.item.id == updated.id }) {
                    store.saveArticle(Article(id: existing.id, item: updated))
                } else {
                    store.saveArticle(Article(item: updated))
                }
            }
        }
    }
}

/// Übersicht: offen, überfällig, im Jahr eingenommen, Angebote angenommen.
struct OverviewView: View {
    @Environment(BillingStore.self) private var store

    var body: some View {
        let summary = store.openSummary()
        let offers = store.offers
        let accepted = offers.filter { $0.decision == .accepted }.count
        let decided = offers.filter { $0.decision != nil }.count
        List {
            Section {
                SumRow(title: T("overview.open"), cents: summary.open)
                SumRow(title: T("overview.overdue"), cents: summary.overdue)
                SumRow(title: T("overview.paidYear"), cents: store.paidThisYear(), bold: true)
            } footer: {
                Text(T("overview.footer"))
            }
            Section {
                LabeledContent(T("overview.invoices"), value: "\(store.invoices.count)")
                LabeledContent(T("overview.offers"), value: "\(offers.count)")
                if decided > 0 {
                    LabeledContent(T("overview.acceptRate"), value: "\(accepted * 100 / decided) %")
                }
            }
            CSVExportSection()
        }
        .navigationTitle(T("overview.title"))
    }
}

/// Sprachauswahl (Inhaber 14.12.2026): „Wie das iPhone“ und 8 Sprachen, wirkt sofort.
struct LanguageView: View {
    @Environment(\.theme) private var theme
    private var settings: LanguageSettings { LanguageSettings.shared }

    var body: some View {
        List {
            Section {
                ForEach(AppLanguageChoice.allCases) { choice in
                    Button {
                        settings.select(choice)
                    } label: {
                        HStack {
                            Text(choice.nativeName).foregroundStyle(.primary)
                            Spacer()
                            if settings.choice == choice {
                                Image(systemName: "checkmark").foregroundStyle(theme.accent).accessibilityHidden(true)
                            }
                        }
                    }
                    .accessibilityAddTraits(settings.choice == choice ? .isSelected : [])
                }
            } footer: {
                Text(T("language.footer"))
            }
        }
        .navigationTitle(T("language.title"))
    }
}

/// Firmenlogo für das PDF (oben rechts auf der ersten Seite).
struct LogoSection: View {
    @Environment(BillingStore.self) private var store
    @Binding var company: Company
    @State private var picked: PhotosPickerItem?

    var body: some View {
        Section {
            if let logo = ImageStore.load(company.logoFileName) {
                HStack {
                    Image(uiImage: logo).resizable().scaledToFit().frame(height: 48)
                        .accessibilityLabel(T("logo.current"))
                    Spacer()
                    Button(T("logo.remove"), role: .destructive) {
                        store.discardLogo(company.logoFileName)
                        company.logoFileName = ""
                    }
                    .buttonStyle(.borderless)
                }
            }
            PhotosPicker(selection: $picked, matching: .images) {
                Label(company.logoFileName.isEmpty ? T("logo.add") : T("logo.change"), systemImage: "photo.badge.plus")
            }
        } header: {
            Text(T("logo.title"))
        } footer: {
            Text(T("logo.footer"))
        }
        .onChange(of: picked) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data),
                   let name = ImageStore.save(image, prefix: "logo", maxSide: 600, png: true) {
                    await MainActor.run {
                        store.discardLogo(company.logoFileName)
                        company.logoFileName = name
                        picked = nil
                    }
                }
            }
        }
    }
}

/// Schalter „Erinnern, wenn eine Rechnung fällig ist“; fragt beim Einschalten nach der Mitteilungs-Erlaubnis.
/// Sagt nie „an“, wenn iOS keine Mitteilungen zulässt, und nennt ehrlich, wie viele gerade geplant sind.
struct DueReminderToggle: View {
    @Environment(BillingStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @AppStorage(InvoiceReminders.settingKey) private var isOn = false
    @State private var isDenied = false

    private var planned: Int {
        DueReminders.plan(InvoiceReminders.items(from: store.data.documents), group: InvoiceReminders.group, leadDays: 0)
            .reduce(0) { $0 + $1.items.count }
    }

    var body: some View {
        Toggle(isOn: Binding(get: { isOn && !isDenied }, set: { on in
            Task { @MainActor in
                let allowed = on ? await Reminders.requestPermission() : false
                isOn = on && allowed
                isDenied = on && !allowed
                await InvoiceReminders.refresh(store.data.documents)
            }
        })) {
            Label(T("due.toggle"), systemImage: "bell")
        }
        .task(id: scenePhase) {
            // In den iPhone-Einstellungen kann sich die Erlaubnis geändert haben.
            if isOn { isDenied = await !Reminders.isAuthorized() }
        }
        if isDenied {
            Button(T("due.denied")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .font(.app(.footnote))
        } else {
            Text(isOn ? (planned == 0 ? T("due.noneNow") : T("due.planned", planned)) : T("due.footer"))
                .font(.app(.footnote))
                .foregroundStyle(Palette.muted)
        }
    }
}

private struct CSVKey: Equatable {
    let year: Int
    let documents: [BillingDocument]
}

/// Rechnungen eines Jahres als CSV-Datei für den Steuerberater teilen.
struct CSVExportSection: View {
    @Environment(BillingStore.self) private var store
    @State private var year = Calendar.current.component(.year, from: .now)
    @State private var file: URL?

    var body: some View {
        let years = CSVExport.years(store.data.documents)
        Section {
            if years.count > 1 {
                Picker(T("csv.year"), selection: $year) {
                    ForEach(years, id: \.self) { Text(String($0)).tag($0) }
                }
            }
            if let file {
                ShareLink(item: file) {
                    Label(T("csv.share", String(year)), systemImage: "tablecells")
                }
            }
        } header: {
            Text(T("csv.title"))
        } footer: {
            Text(T("csv.footer"))
        }
        .task(id: CSVKey(year: year, documents: store.data.documents)) {
            if let first = years.first, !years.contains(year) { year = first }
            file = CSVExport.write(CSVExport.invoices(store.data.documents, year: year), year: year)
        }
    }
}

/// Abschlag in Prozent für „Erst … % Abschlag abrechnen“ beim Angebot.
struct DepositStepper: View {
    @AppStorage(DepositSetting.key) private var percent = 30

    var body: some View {
        Stepper(value: $percent, in: 10...50, step: 5) {
            Label(T("deposit.setting", percent), systemImage: "percent")
        }
    }
}
