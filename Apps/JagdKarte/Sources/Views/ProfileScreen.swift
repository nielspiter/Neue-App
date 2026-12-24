import SwiftUI
import SwiftData
import StoreKit
import PhotoCore
import UniformTypeIdentifiers

/// Profil „Ich“: Reviere mit Umriss und Größe, Sprache, Sicherung, Abo, Datenschutz.
/// Eigene Seite statt `CoreSettingsView`, damit die Reviere vorne stehen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(WindStore.self) private var wind
    @Environment(\.openURL) private var openURL
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @Query private var harvests: [Harvest]
    @Query private var sightings: [Sighting]
    @State private var manage = false
    @State private var confirmDelete = false
    @State private var deleteFailed = false
    @State private var renaming: Revier?
    @State private var deleting: Revier?
    @State private var newName = ""
    @State private var restoreNote: String?
    @State private var restoring = false
    @State private var importing = false
    @State private var importNote: String?
    @State private var showAbout = false

    var body: some View {
        NavigationStack {
            Form {
                revierSection
                Section { LanguagePicker() }
                backupSection
                premiumSection
                Section {
                    NavigationLink(T("about.title")) { AboutView() }
                    Button { openURL(core.config.legal.privacy) } label: { rowLabel(T("me.privacy")) }
                    if let support = core.config.legal.support {
                        Button { openURL(support) } label: { rowLabel(T("me.support")) }
                    }
                }
                Section {
                    Button(T("me.deleteAll"), role: .destructive) { confirmDelete = true }
                } footer: {
                    if deleteFailed { Text(T("me.deleteAll.failed")).foregroundStyle(AppRecipe.bad) }
                }
            }
            .tint(AppRecipe.ink)
            .navigationTitle(T("tab.me"))
            .navigationDestination(isPresented: $showAbout) { AboutView() }
            .onAppear { if ScreenshotSupport.open == "about" { showAbout = true } }
            .manageSubscriptionsSheet(isPresented: $manage)
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json, .plainText, .text], onCompletion: importBackup)
            .confirmationDialog(T("me.deleteAll.q"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("me.deleteAll"), role: .destructive, action: deleteAll)
            } message: {
                Text(T("me.deleteAll.note"))
            }
            .alert(T("me.rename"), isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } }), presenting: renaming) { revier in
                TextField(T("draw.name.placeholder"), text: $newName)
                Button(T("common.save")) {
                    let n = newName.trimmingCharacters(in: .whitespaces)
                    if !n.isEmpty { revier.name = n }
                    try? context.save()
                }
                Button(T("common.cancel"), role: .cancel) {}
            }
            .confirmationDialog(T("me.revier.delete.q"), isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                                titleVisibility: .visible, presenting: deleting) { revier in
                Button(T("common.delete"), role: .destructive) {
                    context.delete(revier)
                    try? context.save()
                }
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
                    RevierRow(name: r.name, detail: facilityCount(r), size: T("me.hectares", r.hectares.whole), points: r.boundary,
                              seats: facilities.filter { $0.revierID == r.id && $0.kind.isSeat }.map(\.coord))
                }
                .buttonStyle(.plain)
            }
            if reviere.isEmpty {
                Text(T("me.noReviere")).foregroundStyle(Color.readableSecondary)
            }
        }
    }

    private func facilityCount(_ r: Revier) -> String {
        let count = facilities.filter { $0.revierID == r.id }.count
        return count == 1 ? T("me.facilityCount.one") : T("me.facilityCount", count)
    }

    private var backupSection: some View {
        Section {
            ShareLink(item: BackupFile(text: Backup.json(reviere: reviere, facilities: facilities, harvests: harvests, sightings: sightings), name: backupName),
                      preview: SharePreview(T("me.backup.name"))) {
                rowLabel(T("me.backup"))
            }
            Button { importing = true } label: { rowLabel(T("me.import")) }
        } footer: {
            Text(importNote ?? T("me.backup.short"))
        }
    }

    /// „VentoMap-2026-12-24.json“
    private var backupName: String {
        let day = Date().formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
        return "VentoMap-\(day).json"
    }

    private var premiumSection: some View {
        Section {
            if core.purchases.hasAccess {
                Label(T("me.premium.active"), systemImage: "checkmark")
                Button { manage = true } label: { rowLabel(T("me.manage")) }
            } else {
                Button { core.isPaywallPresented = true } label: { rowLabel(T("me.premium.show")) }
            }
            Button {
                Task { await restore() }
            } label: {
                HStack {
                    Text(T("me.restore")).foregroundStyle(Color.primary)
                    if restoring { Spacer(); ProgressView() }
                }
            }
            .disabled(restoring)
        } footer: {
            Text(restoreNote ?? T("me.abo.short"))
        }
    }

    private func rowLabel(_ title: String) -> some View {
        HStack {
            Text(title).foregroundStyle(Color.primary)
            Spacer()
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary).accessibilityHidden(true)
        }
        .contentShape(Rectangle())
    }

    // MARK: Aktionen

    private func restore() async {
        restoring = true
        defer { restoring = false }
        switch await core.purchases.restorePurchases() {
        case .restored: restoreNote = T("me.restore.ok")
        case .notFound: restoreNote = T("me.restore.none")
        case .unreachable: restoreNote = T("me.restore.offline")
        case .cancelled: restoreNote = nil
        }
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
        restoreNote = nil
        wind.reset()
        Wipe.settings()
        core.resetOnboarding()  // wie frisch geladen: wieder mit der Begrüßung
    }
}

/// Ein Revier im Profil: Umriss, Name, Größe. Bei sehr großer Schrift untereinander.
private struct RevierRow: View {
    let name: String
    let detail: String
    let size: String
    let points: [Coord]
    let seats: [Coord]
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 14))
        layout {
            RevierOutline(points: points, seats: seats)
                .frame(width: 84, height: 84)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(name).font(JKFont.heading(20))
                Text(size).font(JKFont.body).monospacedDigit()
                Text(detail).font(JKFont.note).foregroundStyle(Color.readableSecondary)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            if !typeSize.isAccessibilitySize {
                Spacer(minLength: 0)
                Image(systemName: "ellipsis").foregroundStyle(Color.readableSecondary).accessibilityHidden(true)
            }
        }
        .foregroundStyle(Color.primary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 4)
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
                Link(T("about.law"), destination: Self.law)
                    .font(JKFont.bodyStrong).underline()
                    .foregroundStyle(Color.primary)
                    .frame(minHeight: 44)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(PremiumMetrics.outer)
        }
        .background(Color(uiColor: .systemBackground))
        .navigationTitle(T("about.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func paragraph(_ key: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T(key + ".t")).font(JKFont.heading(20)).accessibilityAddTraits(.isHeader)
            Text(T(key)).font(JKFont.body).lineSpacing(3)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
