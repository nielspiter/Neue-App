import SwiftUI
import SwiftData
import StoreKit
import PhotoCore
import UniformTypeIdentifiers

/// Profil „Ich“: das eigene Revier groß als Ausschnitt mit drei Zahlen, darunter drei Einstellungen und zwei leise Verweise.
/// Eigene Seite statt `CoreSettingsView`, damit die Reviere vorne stehen.
struct ProfileScreen: View {
    /// Unterseiten.
    enum Page: String, Hashable { case look, language, data, about, help }

    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(MapFocus.self) private var focus
    @Environment(WindStore.self) private var wind
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @Query private var harvests: [Harvest]
    @AppStorage(DuskMode.storageKey) private var dusk = DuskMode.auto.rawValue
    @AppStorage(LanguageChoice.storageKey) private var language = ""
    @AppStorage("map.revier") private var revierRaw = ""
    @State private var path: [Page] = []
    @State private var manage = false
    @State private var renaming: Revier?
    @State private var deleting: Revier?
    @State private var newName = ""

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageHead(title: T("tab.me")) { EmptyView() }.padding(.horizontal, 20)
                    grounds.padding(.top, 14)
                    VStack(alignment: .leading, spacing: 0) {
                        premiumRow
                        JKLine()
                        row(.look, T("look.title"), (DuskMode(rawValue: dusk) ?? .auto).title)
                        row(.language, T("me.language"), language.isEmpty ? T("me.language.system") : LanguageChoice.ownName(language))
                        row(.data, T("me.data"), nil)
                        links
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }
                .padding(.bottom, TabStrip.reserve)
            }
            .jkCoversStatusBar()
            .background(AppRecipe.page.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { page in
                switch page {
                case .look: LookView()
                case .language: LanguageView()
                case .data: DataView()
                case .about: AboutView()
                case .help: HelpView()
                }
            }
            .onAppear {
                if ScreenshotSupport.open == "about", path.isEmpty { path = [.about] }
                if ScreenshotSupport.open == "data", path.isEmpty { path = [.data] }
            }
        }
        .tint(AppRecipe.ink)
        .manageSubscriptionsSheet(isPresented: $manage)
        .alert(T("me.rename"), isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } }), presenting: renaming) { revier in
            TextField(T("draw.name.placeholder"), text: $newName)
            Button(T("common.save")) {
                let n = newName.trimmingCharacters(in: .whitespaces)
                if !n.isEmpty { revier.name = n }
                try? context.save()
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .confirmationDialog(T("form.delete.named", deleting?.name ?? ""), isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                            titleVisibility: .visible, presenting: deleting) { revier in
            Button(T("common.delete"), role: .destructive) {
                context.delete(revier)
                try? context.save()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { _ in
            Text(T("me.revier.delete.note"))
        }
    }

    // MARK: Reviere

    @ViewBuilder private var grounds: some View {
        if reviere.isEmpty {
            Text(T("me.noReviere")).jk(16).foregroundStyle(AppRecipe.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
        } else if reviere.count == 1 || big {
            VStack(alignment: .leading, spacing: 28) { ForEach(reviere) { ground($0) } }.padding(.horizontal, 20)
        } else {
            // Mehrere Reviere: waagerecht blättern, das nächste schaut am Rand hervor.
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 24) {
                    ForEach(reviere) { ground($0).containerRelativeFrame(.horizontal) { width, _ in width - 20 }.id($0.id) }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, 20, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollClipDisabled()
        }
    }

    private func ground(_ r: Revier) -> some View {
        let seats = facilities.filter { $0.revierID == r.id && $0.kind.isSeat }
        let year = HuntingYear.range(startYear: HuntingYear.startYear(of: ScreenshotSupport.now))
        let pieces = harvests.filter { $0.revierID == r.id && year.contains($0.date) }.count
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        return VStack(alignment: .leading, spacing: 4) {
            RevierCutout(boundary: r.boundary, seats: seats.map { SeatMark($0) }, wind: wind.direction, strength: wind.strength)
                .frame(maxWidth: .infinity)
                .frame(height: 300)
            MapCredit()
            Menu {
                Button { newName = r.name; renaming = r } label: { Label(T("me.rename"), systemImage: "pencil") }
                Button(role: .destructive) { deleting = r } label: { Label(T("me.revier.delete"), systemImage: "trash") }
            } label: {
                HStack(spacing: 6) {
                    Text(r.name).jk(20, .semibold).lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.leading)
                    Image(systemName: "chevron.down").jk(13, .semibold).foregroundStyle(AppRecipe.muted)
                }
                .foregroundStyle(AppRecipe.ink)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            layout {
                figure(r.hectares.whole, T("me.unit.hectares")) { open(r, "map") }
                figure("\(seats.count)", T(seats.count == 1 ? "me.unit.seat" : "me.unit.seats")) { open(r, "sit") }
                figure("\(pieces)", T("me.unit.harvest")) { open(r, "log") }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func open(_ r: Revier, _ tab: String) {
        revierRaw = r.id.uuidString
        focus.tab = tab
    }

    private func figure(_ value: String, _ unit: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                Text(value).jk(40, .light).foregroundStyle(AppRecipe.ink).lineLimit(1).minimumScaleFactor(0.6)
                Text(unit).jk(13).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    // MARK: Zeilen

    /// Gratis: was noch frei ist und die Marke. Mit Premium: Stand und Verwaltung bei Apple.
    private var premiumRow: some View {
        let active = core.purchases.hasAccess
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 12))
        return Button { if active { manage = true } else { focus.showsPremium = true } } label: {
            layout {
                VStack(alignment: .leading, spacing: 1) {
                    Text(T(active ? "me.premium.active" : "entry.revier.more")).jk(16, .semibold).foregroundStyle(AppRecipe.ink)
                    Text(active ? T("me.manage") : T("me.free", min(facilities.count, AppRecipe.freeFacilities), AppRecipe.freeFacilities))
                        .jk(13).foregroundStyle(AppRecipe.muted)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                if !big { Spacer(minLength: 0) }
                if active { Image(systemName: "chevron.right").jk(13, .semibold).foregroundStyle(AppRecipe.muted).accessibilityHidden(true) } else { PremiumTag() }
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private func row(_ page: Page, _ title: String, _ value: String?) -> some View {
        NavigationLink(value: page) { JKRow(title: title, value: value) }.buttonStyle(.plain)
        JKLine()
    }

    /// Selten gebraucht: zwei Wörter statt zweier Zeilen.
    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 28) { linkItems }
            VStack(alignment: .leading, spacing: 0) { linkItems }
        }
        .padding(.top, 8)
    }

    @ViewBuilder private var linkItems: some View {
        link(.about, T("about.title"))
        link(.help, T("me.help"))
    }

    private func link(_ page: Page, _ title: String) -> some View {
        NavigationLink(value: page) {
            Text(title).jk(15).foregroundStyle(AppRecipe.muted).multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Auswahlzeile mit Haken.
private struct ChoiceRow: View {
    let title: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button { Haptics.tick(); action() } label: {
            HStack(spacing: 12) {
                Text(title).jk(16).foregroundStyle(AppRecipe.ink).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if isOn { Image(systemName: "checkmark").jk(16, .semibold).foregroundStyle(AppRecipe.ink) }
            }
            .frame(minHeight: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Unterseite „Aussehen“.
private struct LookView: View {
    @AppStorage(DuskMode.storageKey) private var dusk = DuskMode.auto.rawValue

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(DuskMode.allCases) { mode in
                    ChoiceRow(title: mode.title, isOn: dusk == mode.rawValue) { dusk = mode.rawValue }
                    JKLine()
                }
                Text(T("look.footer")).jk(13).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 14)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, TabStrip.reserve)
        }
        .jkSubpage(T("look.title"))
    }
}

/// Unterseite „Sprache“.
private struct LanguageView: View {
    @AppStorage(LanguageChoice.storageKey) private var code = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ChoiceRow(title: T("me.language.system"), isOn: code.isEmpty) { code = "" }
                ForEach(LanguageChoice.codes, id: \.self) { c in
                    JKLine()
                    ChoiceRow(title: LanguageChoice.ownName(c), isOn: code == c) { code = c }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, TabStrip.reserve)
        }
        .jkSubpage(T("me.language"))
    }
}

/// Unterseite „Hilfe und Datenschutz“.
private struct HelpView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @State private var message: String?
    @State private var isRestoring = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let support = core.config.legal.support { link(T("me.support"), support) }
                link(T("me.privacy"), core.config.legal.privacy)
                Button { Task { await restore() } } label: { JKRow(title: T("me.restore")) }.buttonStyle(.plain).disabled(isRestoring)
                JKLine()
                Text(T("plan.privacy")).jk(13).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 14)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, TabStrip.reserve)
        }
        .jkSubpage(T("me.help"))
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.close"), role: .cancel) {}
        }
    }

    @ViewBuilder private func link(_ title: String, _ url: URL) -> some View {
        Button { openURL(url) } label: { JKRow(title: title, symbol: "arrow.up.right") }.buttonStyle(.plain).accessibilityAddTraits(.isLink)
        JKLine()
    }

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        message = await core.purchases.restorePurchases().text
    }
}

/// Unterseite „Daten sichern und löschen“.
private struct DataView: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(WindStore.self) private var wind
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @Query private var harvests: [Harvest]
    @Query private var sightings: [Sighting]
    @Environment(SittingLog.self) private var sittings
    @State private var importing = false
    @State private var importNote: String?
    @State private var confirmDelete = false
    @State private var deleteFailed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ShareLink(item: BackupFile(text: Backup.json(reviere: reviere, facilities: facilities, harvests: harvests, sightings: sightings, sittings: sittings.finished), name: backupName),
                          preview: SharePreview(T("me.backup.name"))) {
                    JKRow(title: T("me.backup"), symbol: "square.and.arrow.up")
                }
                .buttonStyle(.plain)
                JKLine()
                Button { importing = true } label: { JKRow(title: T("me.import"), symbol: "square.and.arrow.down") }.buttonStyle(.plain)
                JKLine()
                Text(importNote ?? T("me.backup.short")).jk(13).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10).padding(.bottom, 26)
                JKLine()
                Button(role: .destructive) { confirmDelete = true } label: {
                    Text(T("me.deleteAll")).jk(16).foregroundStyle(AppRecipe.bad)
                        .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                JKLine()
                if deleteFailed {
                    Text(T("me.deleteAll.failed")).jk(13).foregroundStyle(AppRecipe.bad).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, TabStrip.reserve)
        }
        .jkSubpage(T("me.data"))
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json, .plainText, .text], onCompletion: importBackup)
        .confirmationDialog(T("me.deleteAll.q"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("me.deleteAll"), role: .destructive, action: deleteAll)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("me.deleteAll.note"))
        }
    }

    /// „VentoMap-2026-12-24.json“
    private var backupName: String {
        let day = Date().formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
        return "VentoMap-\(day).json"
    }

    private func importBackup(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url), let added = try? Backup.restore(data, into: context, log: sittings) else {
            context.rollback()
            importNote = T("me.import.fail")
            return
        }
        switch added {
        case 0: importNote = T("me.import.nothing")
        case 1: importNote = T("me.import.one")
        default: importNote = T("me.import.ok", added)
        }
    }

    private func deleteAll() {
        do {
            try Wipe.entries(in: context)
        } catch {
            context.rollback()
            deleteFailed = true
            return
        }
        deleteFailed = false
        importNote = nil
        wind.reset()
        sittings.reset()
        Wipe.settings()
        core.resetOnboarding()  // wie frisch geladen: wieder mit der Begrüßung
    }
}

/// „Rechnung und Recht“: woher Licht, Mond, Nachtzeit und Jagdjahr kommen und was die App nicht weiß.
struct AboutView: View {
    /// Amtliche Fassung des Bundesjagdgesetzes.
    private static let law = URL(string: "https://www.gesetze-im-internet.de/bjagdg/")!

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                paragraph("about.light")
                paragraph("about.night")
                paragraph("about.seasons")
                paragraph("about.year")
                paragraph("about.map")
                paragraph("about.offline")
                Link(T("about.law"), destination: Self.law)
                    .jk(16, .semibold).underline()
                    .foregroundStyle(AppRecipe.ink)
                    .frame(minHeight: 44)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .padding(.bottom, TabStrip.reserve)
        }
        .jkSubpage(T("about.title"))
    }

    private func paragraph(_ key: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T(key + ".t")).jk(20, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
            Text(T(key)).jk(16).lineSpacing(3).foregroundStyle(AppRecipe.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
