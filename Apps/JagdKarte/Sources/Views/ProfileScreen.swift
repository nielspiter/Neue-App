import SwiftUI
import SwiftData
import StoreKit
import PhotoCore
import UniformTypeIdentifiers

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
    @State private var importing = false
    @State private var importNote: String?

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
                    Button { importing = true } label: { Label(T("me.import"), systemImage: "square.and.arrow.down") }
                } header: {
                    Text(T("me.section.hunt"))
                } footer: {
                    Text(importNote ?? T("me.backup.footer"))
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
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json, .plainText, .text]) { result in
                guard case .success(let url) = result else { return }
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                if let data = try? Data(contentsOf: url), let added = try? Backup.restore(data, into: context) {
                    importNote = T("me.import.ok", added)
                } else {
                    importNote = T("me.import.fail")
                }
            }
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
            Text(value).font(.title2.weight(.bold)).foregroundStyle(AppRecipe.signal).monospacedDigit()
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

    /// Liest eine Sicherung ein. Schon vorhandene Reviere und Einrichtungen (gleiche Kennung) und gleiche Einträge
    /// (gleiche Wildart, Zeit und Stelle) werden übersprungen. Gibt die Zahl neu angelegter Einträge zurück.
    @MainActor
    static func restore(_ data: Data, into context: ModelContext) throws -> Int {
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        let p = try dec.decode(Payload.self, from: data)
        let reviere = Set(try context.fetch(FetchDescriptor<Revier>()).map(\.id))
        let facilities = Set(try context.fetch(FetchDescriptor<Facility>()).map(\.id))
        let harvests = Set(try context.fetch(FetchDescriptor<Harvest>()).map { key($0.speciesRaw, $0.date, $0.lat, $0.lon) })
        let sightings = Set(try context.fetch(FetchDescriptor<Sighting>()).map { key($0.speciesRaw, $0.date, $0.lat, $0.lon) })
        var added = 0
        for r in p.reviere where !reviere.contains(r.id) {
            let n = Revier(name: r.name, boundary: r.boundary)
            n.id = r.id
            context.insert(n); added += 1
        }
        for f in p.facilities where !facilities.contains(f.id) {
            let n = Facility(name: f.name, kind: FacilityKind(rawValue: f.kind) ?? .highSeat, at: Coord(lat: f.lat, lon: f.lon), revierID: f.revierID)
            n.id = f.id
            n.goodWindsRaw = f.goodWinds
            n.note = f.note
            context.insert(n); added += 1
        }
        for h in p.harvests where !harvests.contains(key(h.species, h.date, h.lat, h.lon)) {
            let n = Harvest(species: Species(rawValue: h.species) ?? .sonstige, sex: Sex(rawValue: h.sex) ?? .unknown,
                            age: AgeClass(rawValue: h.age) ?? .unknown, date: h.date, at: Coord(lat: h.lat, lon: h.lon))
            n.weightKg = h.weightKg
            n.facilityID = h.facilityID
            n.huntRaw = h.hunt
            n.note = h.note
            context.insert(n); added += 1
        }
        for s in p.sightings where !sightings.contains(key(s.species, s.date, s.lat, s.lon)) {
            let n = Sighting(species: Species(rawValue: s.species) ?? .sonstige, count: s.count, date: s.date, at: Coord(lat: s.lat, lon: s.lon))
            n.facilityID = s.facilityID
            n.note = s.note
            context.insert(n); added += 1
        }
        try context.save()
        return added
    }

    /// Vergleichsschlüssel: Sekunden genau (ISO-Datum verliert Bruchteile), Stelle auf etwa 1 m.
    static func key(_ species: String, _ date: Date, _ lat: Double, _ lon: Double) -> String {
        "\(species)|\(Int(date.timeIntervalSince1970))|\(Int((lat * 1e5).rounded()))|\(Int((lon * 1e5).rounded()))"
    }
}
