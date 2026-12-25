import SwiftUI
import SwiftData
import StoreKit
import PhotoCore
import UniformTypeIdentifiers

/// Profil „Ich“: die Reviere als Bild, Aussehen und Sprache, Premium, dann Unterseiten für Daten und Erklärungen.
/// Eigene Seite statt `CoreSettingsView`, damit die Reviere vorne stehen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(MapFocus.self) private var focus
    @Environment(WindStore.self) private var wind
    @Environment(\.openURL) private var openURL
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @AppStorage(DuskMode.storageKey) private var dusk = DuskMode.auto.rawValue
    @State private var manage = false
    @State private var renaming: Revier?
    @State private var deleting: Revier?
    @State private var newName = ""
    @State private var showAbout = false

    var body: some View {
        NavigationStack {
            Form {
                revierSection
                Section {
                    Picker(T("look.title"), selection: $dusk) {
                        ForEach(DuskMode.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                    LanguagePicker()
                } footer: {
                    Text(T("look.footer"))
                }
                Section {
                    premiumRow
                    NavigationLink(T("me.data")) { DataView() }
                }
                Section {
                    NavigationLink(T("about.title")) { AboutView() }
                    linkRow(T("me.privacy"), core.config.legal.privacy)
                    if let support = core.config.legal.support { linkRow(T("me.support"), support) }
                }
            }
            .font(JKFont.body)
            .environment(\.defaultMinListRowHeight, 56)
            .jkPage()
            .tint(AppRecipe.ink)
            .navigationTitle(T("tab.me"))
            .navigationDestination(isPresented: $showAbout) { AboutView() }
            .onAppear { if ScreenshotSupport.open == "about" { showAbout = true } }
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
    }

    // MARK: Abschnitte

    private var revierSection: some View {
        Section {
            ForEach(reviere) { r in
                Menu {
                    Button { newName = r.name; renaming = r } label: { Label(T("me.rename"), systemImage: "pencil") }
                    Button(role: .destructive) { deleting = r } label: { Label(T("me.revier.delete"), systemImage: "trash") }
                } label: {
                    RevierRow(name: r.name, detail: facilityCount(r), size: T("me.hectares", r.hectares.whole).replacingOccurrences(of: " ", with: "\u{00A0}"),
                              boundary: r.boundary, seats: facilities.filter { $0.revierID == r.id && $0.kind.isSeat }.map { RevierPicture.Seat($0) },
                              wind: wind.direction, height: reviere.count > 1 ? 130 : 200)
                }
                .buttonStyle(.plain)
                .listRowInsets(EdgeInsets())
            }
            if reviere.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    RevierPicture(boundary: RevierPicture.sampleBoundary, isPlaceholder: true).frame(height: 160)
                    Text(T("me.noReviere")).font(JKFont.bodyStrong).foregroundStyle(AppRecipe.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(18)
                }
                .listRowInsets(EdgeInsets())
            }
        }
    }

    private func facilityCount(_ r: Revier) -> String {
        let count = facilities.filter { $0.revierID == r.id }.count
        return count == 1 ? T("me.facilityCount.one") : T("me.facilityCount", count)
    }

    /// Eine Zeile, der Stand steht rechts: Gratis öffnet die Bezahlseite, Premium die Verwaltung bei Apple.
    private var premiumRow: some View {
        let active = core.purchases.hasAccess
        return Button { if active { manage = true } else { focus.showsPremium = true } } label: {
            HStack(spacing: 8) {
                Text(T("me.premium.name")).foregroundStyle(AppRecipe.ink)
                Spacer(minLength: 8)
                Text(T(active ? "me.premium.on" : "me.premium.off")).foregroundStyle(Color.readableSecondary)
                rowArrow("chevron.right")
            }
            .contentShape(Rectangle())
        }
        .accessibilityHint(T(active ? "me.manage" : "me.premium.show"))
    }

    private func linkRow(_ title: String, _ url: URL) -> some View {
        Button { openURL(url) } label: {
            HStack(spacing: 8) {
                Text(title).foregroundStyle(AppRecipe.ink)
                Spacer(minLength: 8)
                rowArrow("arrow.up.right")
            }
            .contentShape(Rectangle())
        }
    }

    private func rowArrow(_ symbol: String) -> some View {
        Image(systemName: symbol).font(.footnote.weight(.semibold)).foregroundStyle(Color.readableSecondary).accessibilityHidden(true)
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
    @State private var importing = false
    @State private var importNote: String?
    @State private var confirmDelete = false
    @State private var deleteFailed = false

    var body: some View {
        Form {
            Section {
                ShareLink(item: BackupFile(text: Backup.json(reviere: reviere, facilities: facilities, harvests: harvests, sightings: sightings), name: backupName),
                          preview: SharePreview(T("me.backup.name"))) {
                    Label(T("me.backup"), systemImage: "square.and.arrow.up").foregroundStyle(AppRecipe.ink)
                }
                Button { importing = true } label: {
                    Label(T("me.import"), systemImage: "square.and.arrow.down").foregroundStyle(AppRecipe.ink)
                }
            } footer: {
                Text(importNote ?? T("me.backup.short"))
            }
            Section {
                Button(T("me.deleteAll"), role: .destructive) { confirmDelete = true }.foregroundStyle(AppRecipe.bad)
            } footer: {
                if deleteFailed { Text(T("me.deleteAll.failed")).foregroundStyle(AppRecipe.bad) }
            }
        }
        .font(JKFont.body)
        .environment(\.defaultMinListRowHeight, 56)
        .jkPage()
        .navigationTitle(T("me.data"))
        .navigationBarTitleDisplayMode(.inline)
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
        guard let data = try? Data(contentsOf: url), let added = try? Backup.restore(data, into: context) else {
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
        Wipe.settings()
        core.resetOnboarding()  // wie frisch geladen: wieder mit der Begrüßung
    }
}

/// Ein Revier im Profil: sein Bild mit dem Wind von heute, darunter Name und Größe.
private struct RevierRow: View {
    let name: String
    let detail: String
    let size: String
    let boundary: [Coord]
    let seats: [RevierPicture.Seat]
    let wind: WindDir?
    let height: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        VStack(alignment: .leading, spacing: 0) {
            RevierPicture(boundary: boundary, seats: seats, wind: wind, markRadius: 9, padding: 20)
                .frame(height: height)
            VStack(alignment: .leading, spacing: 2) {
                layout {
                    Text(name).font(JKFont.heading(24))
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                    Text(size).font(JKFont.heading(20)).monospacedDigit()
                }
                HStack(spacing: 8) {
                    Text(detail).font(JKFont.sub)
                    Spacer(minLength: 0)
                    Image(systemName: "ellipsis").font(.body.weight(.semibold)).accessibilityHidden(true)
                }
                .foregroundStyle(Color.readableSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .foregroundStyle(AppRecipe.ink)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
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
                    .font(JKFont.bodyStrong).underline()
                    .foregroundStyle(Color.primary)
                    .frame(minHeight: 44)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(PremiumMetrics.outer)
        }
        .background(AppRecipe.page.ignoresSafeArea())
        .navigationTitle(T("about.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func paragraph(_ key: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T(key + ".t")).font(JKFont.heading(20)).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
            Text(T(key)).font(JKFont.body).lineSpacing(3)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
