import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Profil „Ich“ (Platz 1: Ich-B1): Reviere mit Größe, Region, Daten sichern, Abo verwalten und kündigen, Datenschutz.
/// Eigene Seite statt `CoreSettingsView`, weil diese App keine KI-Auswertung hat (deren Zustimmungs-Zeilen wären falsch).
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @Query private var harvests: [Harvest]
    @Query private var sightings: [Sighting]
    @AppStorage("region") private var regionRaw = OnboardingStore.load()["region"] ?? HuntingRegion.he.rawValue
    @State private var manage = false
    @State private var confirmDelete = false
    @State private var renaming: Revier?
    @State private var newName = ""
    @State private var restoreNote: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        stat("\(reviere.count)", T("me.reviere"))
                        stat("\(facilities.count)", T("me.facilities"))
                        stat("\(harvests.count + sightings.count)", T("me.entries"))
                    }
                    .padding(.vertical, 4)
                }
                Section(T("me.section.reviere")) {
                    ForEach(reviere) { r in
                        Button {
                            newName = r.name
                            renaming = r
                        } label: {
                            LabeledContent {
                                Text(T("me.facilityCount", facilities.filter { $0.revierID == r.id }.count))
                            } label: {
                                Text(r.name).foregroundStyle(.primary)
                                Text(T("me.hectares", r.hectares.whole))
                            }
                        }
                    }
                    .onDelete { idx in
                        idx.forEach { context.delete(reviere[$0]) }
                        try? context.save()
                    }
                    if reviere.isEmpty {
                        Text(T("me.noReviere")).foregroundStyle(.secondary)
                    }
                }
                Section {
                    LanguagePicker()
                } footer: {
                    Text(T("me.language.footer"))
                }
                Section {
                    Picker(T("me.region"), selection: $regionRaw) {
                        ForEach(HuntingRegion.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                    ShareLink(item: Backup.json(reviere: reviere, facilities: facilities, harvests: harvests, sightings: sightings),
                              preview: SharePreview(T("me.backup.name"))) {
                        Label(T("me.backup"), systemImage: "square.and.arrow.up")
                    }
                } header: {
                    Text(T("me.section.hunt"))
                } footer: {
                    Text(T("me.backup.footer"))
                }
                Section {
                    if core.purchases.hasAccess {
                        Label(T("me.premium.active"), systemImage: "checkmark.seal")
                        Button(T("me.manage")) { manage = true }
                    } else {
                        Button { core.isPaywallPresented = true } label: { Label(T("me.premium.show"), systemImage: "star") }
                    }
                    Button(T("me.restore")) {
                        Task { restoreNote = await core.purchases.restore() ? T("me.restore.ok") : T("me.restore.none") }
                    }
                } header: {
                    Text(T("me.section.abo"))
                } footer: {
                    Text(restoreNote ?? T("me.abo.footer"))
                }
                Section {
                    Button { openURL(core.config.legal.privacy) } label: { Label(T("me.privacy"), systemImage: "hand.raised") }
                    if let support = core.config.legal.support {
                        Button { openURL(support) } label: { Label(T("me.support"), systemImage: "questionmark.circle") }
                    }
                    Button(T("me.deleteAll"), role: .destructive) { confirmDelete = true }
                } header: {
                    Text(T("me.section.privacy"))
                } footer: {
                    Text(T("me.privacy.footer"))
                }
            }
            .navigationTitle(T("tab.me"))
            .manageSubscriptionsSheet(isPresented: $manage)
            .confirmationDialog(T("me.deleteAll.q"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("me.deleteAll"), role: .destructive, action: deleteAll)
            }
            .alert(T("me.rename"), isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
                TextField(T("draw.name.placeholder"), text: $newName)
                Button(T("common.save")) {
                    let n = newName.trimmingCharacters(in: .whitespaces)
                    if !n.isEmpty { renaming?.name = n }
                    try? context.save()
                    renaming = nil
                }
                Button(T("common.cancel"), role: .cancel) { renaming = nil }
            }
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.title2.weight(.bold)).foregroundStyle(AppRecipe.rust).monospacedDigit()
            Text(label).textRole(.note).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func deleteAll() {
        try? context.delete(model: Harvest.self)
        try? context.delete(model: Sighting.self)
        try? context.delete(model: Facility.self)
        try? context.delete(model: Revier.self)
        try? context.save()
    }
}

/// Sicherung als lesbare JSON-Datei (Text), zum Ablegen in „Dateien“ oder per Nachricht an sich selbst.
enum Backup {
    struct Payload: Codable {
        var version = 1
        var reviere: [R]
        var facilities: [F]
        var harvests: [H]
        var sightings: [S]
    }
    struct R: Codable { var id: UUID; var name: String; var boundary: [Coord] }
    struct F: Codable { var id: UUID; var name: String; var kind: String; var lat: Double; var lon: Double; var goodWinds: String; var note: String; var revierID: UUID? }
    struct H: Codable { var species: String; var sex: String; var age: String; var weightKg: Double?; var date: Date; var lat: Double; var lon: Double; var facilityID: UUID?; var hunt: String; var note: String }
    struct S: Codable { var species: String; var count: Int; var date: Date; var lat: Double; var lon: Double; var facilityID: UUID?; var note: String }

    static func json(reviere: [Revier], facilities: [Facility], harvests: [Harvest], sightings: [Sighting]) -> String {
        let p = Payload(
            reviere: reviere.map { R(id: $0.id, name: $0.name, boundary: $0.boundary) },
            facilities: facilities.map { F(id: $0.id, name: $0.name, kind: $0.kindRaw, lat: $0.lat, lon: $0.lon, goodWinds: $0.goodWindsRaw, note: $0.note, revierID: $0.revierID) },
            harvests: harvests.map { H(species: $0.speciesRaw, sex: $0.sexRaw, age: $0.ageRaw, weightKg: $0.weightKg, date: $0.date, lat: $0.lat, lon: $0.lon, facilityID: $0.facilityID, hunt: $0.huntRaw, note: $0.note) },
            sightings: sightings.map { S(species: $0.speciesRaw, count: $0.count, date: $0.date, lat: $0.lat, lon: $0.lon, facilityID: $0.facilityID, note: $0.note) }
        )
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        enc.dateEncodingStrategy = .iso8601
        return (try? enc.encode(p)).flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
    }
}
