import SwiftUI
import SwiftData
import PhotoCore

/// Die Kombi als Bild der eigenen Teile (Vorbild: Kombi-Ansicht bei Alta, Whering, Indyx): Fotos nebeneinander,
/// Teile ohne Foto als großer Farbtupfer. Wird auf Heute, beim Vormerken, im Wochenplan und im Kalender gezeigt.
struct OutfitPhotoStrip: View {
    @Environment(\.theme) private var theme
    let pieces: [Garment]
    var height: CGFloat = 150
    var corner: CGFloat = 14

    var body: some View {
        HStack(spacing: 6) {
            ForEach(ordered, id: \.uid) { garment in
                GarmentArt(garment: garment)
                    .frame(maxWidth: .infinity)
                    .frame(height: height)
                    .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
                    .overlay(alignment: .bottomLeading) {
                        if garment.needsCheck {
                            Image(systemName: "questionmark.circle.fill")
                                .font(.caption.weight(.bold)).foregroundStyle(.orange)
                                .padding(4).background(.regularMaterial, in: Circle()).padding(5)
                        }
                    }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(pieces.map(\.name).joined(separator: ", "))
    }

    /// Von oben nach unten wie am Körper: Jacke, Oberteil/Kleid, Hose, Schuhe, Rest.
    private var ordered: [Garment] {
        let order: [GarmentCategory] = [.outerwear, .top, .dress, .bottom, .shoes, .bag, .accessory]
        return pieces.sorted { (order.firstIndex(of: $0.category) ?? 9) < (order.firstIndex(of: $1.category) ?? 9) }
    }
}

/// Von Hand gebaute Kombis („Deine Kombi“). Nur auf dem iPhone (Einstellungen der App), in der Sicherung enthalten.
enum OwnOutfits {
    struct Entry: Codable, Equatable, Identifiable {
        var id = UUID()
        var pieceIDs: [UUID]
        var createdAt = Date()
    }

    static let key = "stilfaden.own.outfits"
    static let maxCount = 30

    static func all(defaults: UserDefaults = .standard) -> [Entry] {
        guard let data = defaults.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([Entry].self, from: data)) ?? []
    }

    static func replaceAll(_ entries: [Entry], defaults: UserDefaults = .standard) {
        defaults.set(try? JSONEncoder().encode(Array(entries.prefix(maxCount))), forKey: key)
    }

    /// Speichert eine Kombi vorn in der Liste; dieselbe Auswahl gibt es nur einmal. Gibt false zurück, wenn zu wenig Teile.
    @discardableResult
    static func add(_ ids: [UUID], defaults: UserDefaults = .standard, now: Date = .now) -> Bool {
        guard ids.count >= 2 else { return false }
        var list = all(defaults: defaults).filter { Set($0.pieceIDs) != Set(ids) }
        list.insert(Entry(pieceIDs: ids, createdAt: now), at: 0)
        replaceAll(list, defaults: defaults)
        return true
    }

    static func remove(_ id: UUID, defaults: UserDefaults = .standard) {
        replaceAll(all(defaults: defaults).filter { $0.id != id }, defaults: defaults)
    }
}

/// Kombi von Hand bauen: Teile antippen, oben erscheint die Kombi als Bild, dann speichern.
struct BuildOutfitView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Garment.addedAt, order: .reverse) private var garments: [Garment]
    @State private var chosen: [UUID] = []
    @State private var saved: [OwnOutfits.Entry] = []
    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    private var chosenPieces: [Garment] { chosen.compactMap { id in garments.first { $0.uid == id } } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Group {
                        if chosenPieces.isEmpty {
                            Text(T("build.empty"))
                                .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, minHeight: 120)
                                .background(Color.secondary.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        } else {
                            OutfitPhotoStrip(pieces: chosenPieces, height: 120)
                        }
                    }
                    .animation(.snappy, value: chosen)
                    ForEach(categories) { category in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(category.title).font(theme.font(.subheadline, weight: .semibold))
                            LazyVGrid(columns: columns, spacing: 10) {
                                ForEach(garments.filter { $0.category == category }) { garment in tile(garment) }
                            }
                        }
                    }
                    if !savedRows.isEmpty {
                        SectionHeader(T("build.saved"))
                        ForEach(savedRows) { row in
                            HStack(spacing: 10) {
                                OutfitPhotoStrip(pieces: row.pieces, height: 56, corner: 8)
                                Button(role: .destructive) {
                                    OwnOutfits.remove(row.id)
                                    saved = OwnOutfits.all()
                                } label: { Image(systemName: "trash") }
                                .accessibilityLabel(T("build.delete"))
                            }
                        }
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle(T("build.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("build.save")) {
                        if OwnOutfits.add(chosen) {
                            Haptics.success()
                            chosen = []
                            saved = OwnOutfits.all()
                        }
                    }
                    .disabled(chosen.count < 2)
                }
            }
            .onAppear {
                saved = OwnOutfits.all()
                // Nur für automatische Bildschirmfotos (`-shotBuild YES`): eine Auswahl mit Fotos zeigen.
                if UserDefaults.standard.bool(forKey: "shotBuild") && chosen.isEmpty {
                    chosen = [GarmentCategory.top, .bottom, .shoes].compactMap { category in
                        garments.first { $0.category == category && $0.photo != nil }?.uid
                    }
                }
            }
        }
    }

    /// Je Art höchstens ein Teil (außer Accessoires), und ein Kleid ersetzt Oberteil und Hose (und umgekehrt).
    static func adding(_ category: GarmentCategory, to chosen: [UUID], categoryOf: (UUID) -> GarmentCategory?) -> [UUID] {
        chosen.filter { id in
            guard let other = categoryOf(id) else { return false }
            if category != .accessory && other == category { return false }
            if category == .dress && (other == .top || other == .bottom) { return false }
            if (category == .top || category == .bottom) && other == .dress { return false }
            return true
        }
    }

    private var categories: [GarmentCategory] {
        GarmentCategory.allCases.filter { category in garments.contains { $0.category == category } }
    }

    private struct SavedRow: Identifiable { let id: UUID; let pieces: [Garment] }

    private var savedRows: [SavedRow] {
        saved.compactMap { entry in
            let pieces = entry.pieceIDs.compactMap { id in garments.first { $0.uid == id } }
            return pieces.isEmpty ? nil : SavedRow(id: entry.id, pieces: pieces)
        }
    }

    private func tile(_ garment: Garment) -> some View {
        let isOn = chosen.contains(garment.uid)
        return Button {
            Haptics.tick()
            if isOn {
                chosen.removeAll { $0 == garment.uid }
            } else {
                chosen = Self.adding(garment.category, to: chosen) { id in garments.first { $0.uid == id }?.category }
                chosen.append(garment.uid)
            }
        } label: {
            VStack(spacing: 4) {
                GarmentArt(garment: garment)
                    .frame(height: 96)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(theme.accent, lineWidth: isOn ? 3 : 0))
                    .overlay(alignment: .topTrailing) {
                        if isOn {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(theme.accent)
                                .background(Circle().fill(.white)).padding(6)
                        }
                    }
                Text(garment.name).font(theme.font(.caption)).lineLimit(1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(garment.name)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
