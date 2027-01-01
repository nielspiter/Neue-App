import SwiftUI
import PhotosUI
import StoreKit
import PhotoCore

/// Bereich „Mehr“: oben der eigene Briefkopf wie auf jeder Rechnung, darunter schlichte Zeilen (Wert rechts, Pfeil). Was
/// man selten ändert, liegt eine Seite tiefer.
struct MoreView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(CoreServices.self) private var core
    @State private var managesPlus = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Nur für Bildschirmfotos (`-startTab more -shotOpen overview`).
    @State private var showOverview = ScreenshotSupport.shotOpen == "overview"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageHeader(title: T("tab.more")).padding(.top, 8).padding(.horizontal, 20)
                    LetterheadCard(company: store.company).padding(.top, 10)
                    VStack(alignment: .leading, spacing: 0) {
                        business
                        appGroup
                        Text(T("more.local"))
                            .font(.app(.footnote))
                            .foregroundStyle(Palette.muted)
                            .padding(.top, 22)
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 32)
            }
            .coversStatusBar()
            .background(Palette.canvas.ignoresSafeArea())
            .navigationTitle(T("tab.more"))
            .toolbar(.hidden, for: .navigationBar)
            .manageSubscriptionsSheet(isPresented: $managesPlus)
            .navigationDestination(isPresented: $showOverview) { OverviewView() }
        }
    }

    @ViewBuilder
    private var business: some View {
        link(T("more.letterhead.edit"), isStrong: true) { CompanyForm().subpage(T("more.company")) }
        link(T("articles.title"), value: store.articles.isEmpty ? "" : "\(store.articles.count)") { ArticlesView() }
        NavigationLink { InvoiceDefaultsView() } label: {
            MoreRow(title: T("more.defaults"), value: T("more.grid.days", store.company.paymentDays).unbroken, termDays: store.company.paymentDays)
        }
        .buttonStyle(.plain)
        link(T("overview.andTax"), value: String(Calendar.inApp.component(.year, from: store.today)), isLast: true) { OverviewView() }
    }

    @ViewBuilder
    private var appGroup: some View {
        GroupTitle(title: T("more.app"))
        // Mit Abo führt die Zeile dorthin, wo man es verwaltet und kündigt (Apple), sonst zur Bezahlseite.
        Button {
            if core.purchases.hasAccess { managesPlus = true } else { core.isPaywallPresented = true }
        } label: {
            MoreRow(title: T("more.plus"), value: core.purchases.hasAccess ? T("more.plus.active") : T("more.plus.free"))
        }
        .buttonStyle(.plain)
        link(T("backup.title")) { BackupView().subpage(T("backup.title")) }
        link(T("language.title"), value: LanguageSettings.shared.choice.nativeName) { LanguageView() }
        link(T("more.core"), isLast: true) { corePage }
        if LookVariant.isTestBuild { lookMenu }
    }

    /// Nur in Testversionen: die neue Gestaltung zum Vergleichen.
    private var lookMenu: some View {
        VStack(spacing: 0) {
            Hairline()
            Menu {
                Picker(T("look.title"), selection: $lookRaw) {
                    ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
                }
            } label: {
                MoreRow(title: T("look.title"), value: LookVariant.shown(lookRaw).title, isLast: true)
            }
            .buttonStyle(.plain)
        }
    }

    private func link<Destination: View>(_ title: String, value: String = "", isLast: Bool = false, isStrong: Bool = false,
                                         @ViewBuilder destination: () -> Destination) -> some View {
        NavigationLink(destination: destination) { MoreRow(title: title, value: value, isLast: isLast, isStrong: isStrong) }
            .buttonStyle(.plain)
    }

    /// Datenschutz, Hilfe und „Alle Daten löschen“ aus dem Kern; dessen Abo-Block steht am Ende.
    private var corePage: some View {
        CoreSettingsView(
            layout: CoreSettingsLayout(order: [.privacy, .help, .legal, .app, .subscription], titles: [.subscription: T("more.plus")]),
            onDeleteAllData: { AppReset.deleteAll(store: store, navigator: navigator) }
        ) { InvoiceArchiveSection() }
            .scrollContentBackground(.hidden)
            .background(Palette.soft.ignoresSafeArea())
            .subpage(T("more.core"))
            // Der Text vor dem Löschen nennt die letzte Rechnungsnummer.
            .onChange(of: store.lastInvoiceNumber, initial: true) { _, number in CoreTexts.apply(lastNumber: number) }
    }
}

/// So steht der Betrieb auf jeder Rechnung: Name, Anschrift, Steuernummern und Konto, flach auf hellem Grund.
private struct LetterheadCard: View {
    let company: Company

    var body: some View {
        let party = company.party
        let address = [party.street, [party.postcode, party.city].filter { !$0.isEmpty }.joined(separator: " ")]
            .filter { !$0.isEmpty }.joined(separator: ", ")
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(party.name.isEmpty ? T("more.company.missing") : party.name)
                        .font(.app(.title2, .semibold))
                        .foregroundStyle(party.name.isEmpty ? Palette.alert : Palette.ink)
                    if !address.isEmpty { Text(address).font(.app(.subheadline)).foregroundStyle(Palette.muted) }
                }
                Spacer(minLength: 0)
                if let logo = ImageStore.load(company.logoFileName) {
                    Image(uiImage: logo).resizable().scaledToFit().frame(maxWidth: 88, maxHeight: 44, alignment: .topTrailing)
                        .accessibilityHidden(true)
                }
            }
            Rectangle().fill(Palette.ink).frame(height: 1).padding(.vertical, 14)
            VStack(alignment: .leading, spacing: 7) {
                fact(T("more.grid.taxNumber"), party.taxNumber)
                fact(T("more.grid.vatID"), party.vatID)
                fact("IBAN", company.iban.inGroupsOfFour)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.soft)
        .accessibilityElement(children: .combine)
    }

    private func fact(_ title: String, _ value: String) -> some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(title).foregroundStyle(Palette.muted)
        } trailing: {
            Text(value.isEmpty ? T("more.fact.missing") : value)
                .monospacedDigit()
                .foregroundStyle(value.isEmpty ? Palette.muted : Palette.ink)
        }
        .font(.app(.subheadline))
    }
}

/// Eine Zeile in „Mehr“: Titel, rechts leise der heutige Wert, Pfeil. Vor einem Zahlungsziel steht es als kleine Skala.
struct MoreRow: View {
    let title: String
    var value = ""
    var isLast = false
    var isStrong = false
    var termDays = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                SideBySide {
                    Text(title).font(.app(.body, isStrong ? .semibold : .regular)).foregroundStyle(Palette.ink)
                } trailing: {
                    HStack(spacing: 10) {
                        if termDays > 0 { TermScale(days: termDays) }
                        if !value.isEmpty { Text(value).font(.app(.body)).monospacedDigit().foregroundStyle(Palette.muted) }
                    }
                }
                .multilineTextAlignment(.leading)
                RowArrow()
            }
            .padding(.vertical, 11)
            .frame(minHeight: 53)
            if !isLast { Hairline() }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Vorgaben für neue Rechnungen: Zahlungsziel, Abschlag, Kleinunternehmer, XRechnung, Erinnerung bei Fälligkeit.
struct InvoiceDefaultsView: View {
    @Environment(BillingStore.self) private var store

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Stepper(value: binding(\.paymentDays), in: 0...90, step: 7) {
                        Text(T("more.paymentDays", store.company.paymentDays))
                    }
                    if store.company.paymentDays > 0 { termTape }
                }
                DepositStepper()
                Toggle(T("more.prefersEInvoice"), isOn: binding(\.prefersEInvoice)).toggleStyle(InkSwitchStyle())
            }
            Section {
                Toggle(T("more.smallBusiness"), isOn: binding(\.isSmallBusiness)).toggleStyle(InkSwitchStyle())
            } footer: {
                Text(T("more.smallBusiness.footer"))
            }
            Section {
                DueReminderToggle()
            }
        }
        .scrollContentBackground(.hidden)
        .background(Palette.soft.ignoresSafeArea())
        .subpage(T("more.defaults"))
    }

    /// Dieselbe Frist als Maßband ab heute, ein Strich je Tag, wie sie auf der nächsten Rechnung steht.
    private var termTape: some View {
        let end = Calendar.inApp.date(byAdding: .day, value: store.company.paymentDays, to: store.today) ?? store.today
        return TermRuler(start: store.today, end: end)
    }

    private func binding<Value>(_ path: WritableKeyPath<Company, Value>) -> Binding<Value> {
        Binding(get: { store.company[keyPath: path] }, set: { value in
            var company = store.company
            company[keyPath: path] = value
            store.saveCompany(company)
        })
    }
}

/// „Alle Daten löschen“: Dokumente, Kunden, Artikel, Firmendaten, Bilder, erzeugte Dateien, geplante Mitteilungen und
/// die Einstellungen der App. Danach ist alles wie beim ersten Start.
@MainActor
enum AppReset {
    static let settingKeys = [InvoiceReminders.settingKey, DepositSetting.key, LookVariant.storageKey]

    @discardableResult
    static func deleteAll(store: BillingStore, navigator: Navigator, defaults: UserDefaults = .standard) -> Task<Void, Never> {
        // Ging es nicht, bleibt alles, wie es war; der Hinweis über den Seiten sagt es.
        guard store.deleteAll() else {
            navigator.closeAll()
            // Der Kern beginnt gleich danach den Fragebogen; es ist aber noch alles da, also zurück in die App.
            return Task { @MainActor in defaults.set(2, forKey: "core.stage") }
        }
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
                Text(T("company.footer").keepsHyphen)
            }
            Section {
                TextField(T("party.taxNumber"), text: $company.party.taxNumber)
                TextField(T("party.vatID"), text: $company.party.vatID)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
            } header: {
                Text(T("more.tax"))
            } footer: {
                Text(T("tax.footer"))
            }
            Section {
                BankFields(company: $company)
            } header: {
                Text(T("more.bank"))
            } footer: {
                Text(T("bank.footer").keepsHyphen)
            }
            LogoSection(company: $company)
        }
        .navigationTitle(T("more.company"))
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .background(Palette.soft.ignoresSafeArea())
        .onAppear {
            if !loaded { company = store.company; loaded = true }
        }
        .onChange(of: company) { _, new in
            if loaded { store.saveCompany(new) }
        }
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
    /// Eben gelöschter Artikel; einige Sekunden lang lässt er sich zurückholen.
    @State private var removed: RemovedArticle?

    private struct RemovedArticle: Identifiable {
        let id = UUID()
        let article: Article
        let index: Int
    }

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
                offsets.map { store.articles[$0].id }.forEach(remove)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Palette.soft.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let removed {
                UndoBar(title: removed.article.item.title.isEmpty ? T("item.untitled") : removed.article.item.title) {
                    withMotion {
                        store.restoreArticle(removed.article, at: removed.index)
                        self.removed = nil
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Palette.canvas)
                .transition(.opacity)
            }
        }
        .task(id: removed?.id) {
            guard removed != nil else { return }
            try? await Task.sleep(nanoseconds: UndoBar.seconds * 1_000_000_000)
            if !Task.isCancelled { withMotion { removed = nil } }
        }
        .subpage(T("articles.title")) {
            HeaderButton(symbol: "plus", label: T("item.add")) {
                editing = LineItem(title: "", unitPriceCents: 0, tax: store.company.isSmallBusiness ? .smallBusiness : .full)
            }
        }
        .sheet(item: $editing) { item in
            LineItemEditor(item: item, isSmallBusiness: store.company.isSmallBusiness, onDelete: deletion(of: item.id)) { updated, _ in
                if let existing = store.articles.first(where: { $0.item.id == updated.id }) {
                    store.saveArticle(Article(id: existing.id, item: updated))
                } else {
                    store.saveArticle(Article(item: updated))
                }
            }
        }
    }

    /// Löschen im Blatt des Artikels; ein neuer Artikel ist noch nicht gespeichert.
    private func deletion(of itemID: UUID) -> (() -> Void)? {
        guard let article = store.articles.first(where: { $0.item.id == itemID }) else { return nil }
        return { remove(article.id) }
    }

    private func remove(_ id: UUID) {
        guard let index = store.articles.firstIndex(where: { $0.id == id }) else { return }
        withMotion {
            removed = RemovedArticle(article: store.articles[index], index: index)
            store.deleteArticle(id)
        }
    }
}

/// Übersicht: auf einer gemeinsamen Skala zuerst das Offene mit seinem überfälligen Teil, dann das eingegangene Geld des Jahres
/// (`MoneyScaleView`). Gleich darunter, dass das keine Buchhaltung ist. Es folgen die Dateien für den Steuerberater, Rechnungen,
/// Angebote und Zusagen als drei Spalten, zuletzt leise der gewährte Skonto.
struct OverviewView: View {
    @Environment(BillingStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                MoneyScaleView(scale: scale).padding(.horizontal, -20)
                Text(T("overview.footer"))
                    .font(.app(.footnote))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
                CSVExportSection()
                counts.padding(.top, Self.gap)
                InvoiceArchiveSection(isInForm: false)
                skonto.padding(.top, Self.gap)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 32)
        }
        .background(Palette.canvas.ignoresSafeArea())
        .subpage(T("overview.title"))
    }

    /// Abstand zwischen den Gruppen der Seite.
    private static let gap: CGFloat = 24

    private var scale: MoneyScale {
        let summary = store.openSummary()
        return MoneyScale(open: summary.open, overdue: summary.overdue, paid: store.paidThisYear())
    }

    /// Eigene Gruppe: Die Teile gehören zum Skonto, nicht zum Jahreseingang.
    @ViewBuilder
    private var skonto: some View {
        let parts = store.skontoThisYear()
        if !parts.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                line(T("overview.skonto"), parts.reduce(0) { $0 + $1.netCents + $1.taxCents }.euro)
                    .foregroundStyle(Palette.ink)
                ForEach(parts, id: \.rate) { part in
                    Group {
                        line(T("overview.skonto.net", part.rate.shortText), part.netCents.euro)
                        if part.taxCents != 0 { line(T("overview.skonto.tax", part.rate.shortText), part.taxCents.euro) }
                    }
                    .padding(.leading, 14)
                }
            }
            .font(.app(.subheadline))
            .foregroundStyle(Palette.muted)
        }
    }

    /// Drei gleich breite Spalten zwischen zwei Linien, bei sehr großer Schrift untereinander. Der Anteil der Zusagen steht erst da, wenn
    /// ein Angebot beantwortet ist.
    private var counts: some View {
        let offers = store.offers
        let accepted = offers.filter { $0.decision == .accepted }.count
        let decided = offers.filter { $0.decision != nil }.count
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        return VStack(spacing: 0) {
            Hairline()
            layout {
                column(T("overview.invoices"), "\(store.invoices.count)")
                column(T("overview.offers"), "\(offers.count)")
                if decided > 0 { column(T("overview.accepted"), "\(accepted * 100 / decided)\u{00A0}%", spoken: T("overview.acceptRate")) }
            }
            .padding(.vertical, 16)
            Hairline()
        }
    }

    private func column(_ title: String, _ value: String, spoken: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.app(.title, .medium))
                .monospacedDigit()
                .foregroundStyle(Palette.ink)
            Text(title)
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken ?? title)
        .accessibilityValue(value)
    }

    /// Name links, Wert rechts, in der Schrift und Farbe der Gruppe.
    private func line(_ title: String, _ value: String) -> some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(title).fixedSize(horizontal: false, vertical: true)
        } trailing: {
            Text(value).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6).layoutPriority(1)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Eine Zeile, die eine Datei zum Teilen erzeugt: Text links, Zeichen rechts, Linie darunter.
private struct ShareRow: View {
    let title: String
    var isWorking = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                Text(title).font(.app(.body, .medium)).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if isWorking { ProgressView() } else { RowArrow(symbol: "square.and.arrow.up") }
            }
            .padding(.vertical, 11)
            .frame(minHeight: 56)
            Hairline()
        }
        .contentShape(Rectangle())
    }
}

/// Sprachauswahl (Inhaber 14.12.2026): „Wie das iPhone“ und 8 Sprachen, wirkt sofort.
struct LanguageView: View {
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
                                Image(systemName: "checkmark").foregroundStyle(Palette.ink).accessibilityHidden(true)
                            }
                        }
                    }
                    .accessibilityAddTraits(settings.choice == choice ? .isSelected : [])
                }
            } footer: {
                Text(T("language.footer"))
            }
        }
        .scrollContentBackground(.hidden)
        .background(Palette.soft.ignoresSafeArea())
        .subpage(T("language.title"))
    }
}

/// Firmenlogo für das PDF (oben rechts auf der ersten Seite).
struct LogoSection: View {
    @Environment(BillingStore.self) private var store
    @Binding var company: Company
    @State private var picked: PhotosPickerItem?
    @State private var hasFailed = false

    var body: some View {
        Section {
            if let logo = ImageStore.load(company.logoFileName) {
                HStack {
                    Image(uiImage: logo).resizable().scaledToFit().frame(height: 48)
                        .accessibilityLabel(T("logo.current"))
                    Spacer()
                    Button(T("logo.remove"), role: .destructive) {
                        store.discardImage(company.logoFileName)
                        company.logoFileName = ""
                    }
                    .buttonStyle(.borderless)
                }
            }
            PhotosPicker(selection: $picked, matching: .images) {
                Text(company.logoFileName.isEmpty ? T("logo.add") : T("logo.change"))
            }
            if hasFailed {
                Text(T("attach.failed")).font(.app(.subheadline)).foregroundStyle(Palette.alert)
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
                        store.discardImage(company.logoFileName)
                        company.logoFileName = name
                        picked = nil
                        hasFailed = false
                    }
                } else {
                    await MainActor.run {
                        picked = nil
                        hasFailed = true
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
            Text(T("due.toggle"))
        }
        .toggleStyle(InkSwitchStyle())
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
    @State private var year = Calendar.inApp.component(.year, from: .now)
    @State private var file: URL?
    @State private var hasFailed = false
    @State private var showsNote = false

    var body: some View {
        let years = CSVExport.years(store.data.documents)
        VStack(alignment: .leading, spacing: 0) {
            GroupTitle(title: T("csv.title")).padding(.top, 20)
            if years.count > 1 {
                SideBySide {
                    Text(T("csv.year")).font(.app(.body)).foregroundStyle(Palette.ink).accessibilityHidden(true)
                } trailing: {
                    Picker(T("csv.year"), selection: $year) {
                        ForEach(years, id: \.self) { Text(String($0)).tag($0) }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                }
                .frame(minHeight: 53)
                Hairline()
            }
            if let file {
                ShareLink(item: file) {
                    HStack(spacing: 10) {
                        Text(T("csv.share", String(year))).frame(maxWidth: .infinity)
                        Image(systemName: "square.and.arrow.up").accessibilityHidden(true)
                    }
                }
                .buttonStyle(InkPillStyle())
                .padding(.top, 10)
            } else if hasFailed {
                Text(T("archive.failed"))
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.alert)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
                Button(T("storage.retry"), action: writeFile)
                    .buttonStyle(InkPillStyle())
                    .padding(.top, 8)
            }
            Text(T("csv.footer")).font(.app(.footnote)).foregroundStyle(Palette.muted).padding(.top, 8)
            if showsNote {
                Text(T("csv.footer.more")).font(.app(.footnote)).foregroundStyle(Palette.muted).padding(.top, 8)
            } else {
                Button {
                    Haptics.tap()
                    showsNote = true
                } label: {
                    HStack(spacing: 6) {
                        Text(T("csv.more")).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
                        RowArrow(symbol: "chevron.down")
                    }
                    .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .task(id: CSVKey(year: year, documents: store.data.documents)) {
            if let first = years.first, !years.contains(year) { year = first }
            writeFile()
        }
    }

    private func writeFile() {
        file = CSVExport.write(CSVExport.invoices(store.data.documents, year: year), year: year)
        hasFailed = file == nil
    }
}

/// Alle vergebenen Rechnungen auf einmal sichern (PDF und XRechnung als ZIP), vor dem Löschen oder für die Aufbewahrung.
struct InvoiceArchiveSection: View {
    @Environment(BillingStore.self) private var store
    /// Im Formular des Kerns als Abschnitt, auf der weißen Übersicht als Zeile mit Linie.
    var isInForm = true
    @State private var isWorking = false
    @State private var hasFailed = false
    @State private var file: ArchiveFile?

    private struct ArchiveFile: Identifiable {
        let id = UUID()
        let url: URL
    }

    var body: some View {
        let count = InvoiceArchive.documents(in: store).count
        if count > 0 {
            if isInForm {
                Section {
                    button {
                        HStack {
                            Text(T("archive.share", count))
                            Spacer(minLength: 8)
                            if isWorking { ProgressView() }
                        }
                    }
                } footer: {
                    note
                }
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    button { ShareRow(title: T("archive.share", count), isWorking: isWorking) }.buttonStyle(.plain)
                    note.font(.app(.footnote)).foregroundStyle(Palette.muted).padding(.top, 8)
                }
                .padding(.top, 16)
            }
        }
    }

    private var note: Text { Text(hasFailed ? T("archive.failed") : T("archive.footer")) }

    private func button<Label: View>(@ViewBuilder label: () -> Label) -> some View {
        Button(action: collect, label: label)
            .disabled(isWorking)
            .sheet(item: $file) { item in
                ShareSheet(items: [item.url], subject: item.url.lastPathComponent, message: nil) { _ in file = nil }
                    .ignoresSafeArea()
                    .presentationDetents([.medium, .large])
            }
    }

    private func collect() {
        isWorking = true
        Task { @MainActor in
            // Erst den Fortschritt zeigen, dann schreiben.
            try? await Task.sleep(nanoseconds: 50_000_000)
            let url = InvoiceArchive.write(from: store)
            isWorking = false
            hasFailed = url == nil
            file = url.map(ArchiveFile.init(url:))
        }
    }
}

/// Abschlag in Prozent für „Erst … % Abschlag abrechnen“ beim Angebot.
struct DepositStepper: View {
    @AppStorage(DepositSetting.key) private var percent = 30

    var body: some View {
        Stepper(value: $percent, in: 10...50, step: 5) {
            Text(T("deposit.setting", percent))
        }
    }
}
