import SwiftUI
import UniformTypeIdentifiers
import PhotoCore

/// Vorgemerkte Kombi für einen Tag (Vorbild der Idee: Wochenplaner bei Whering). Nur auf dem iPhone, in den Einstellungen.
enum PlanStore {
    static func key(for date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "stilfaden.plan.%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func ids(for date: Date, defaults: UserDefaults = .standard) -> [UUID] {
        (defaults.string(forKey: key(for: date)) ?? "").split(separator: ",").compactMap { UUID(uuidString: String($0)) }
    }

    static func set(_ ids: [UUID], for date: Date, defaults: UserDefaults = .standard) {
        if ids.isEmpty { defaults.removeObject(forKey: key(for: date)) }
        else { defaults.set(ids.map(\.uuidString).joined(separator: ","), forKey: key(for: date)) }
    }

    static var tomorrow: Date { Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now }
}

/// Bild einer Kombi aus den eigenen Teilen zum Teilen (Vorbild: Collagen bei Fits); entsteht auf dem Gerät.
struct CollageExport: Transferable {
    struct Tile: Sendable { let name: String; let hex: String; let category: GarmentCategory; let photo: Data? }
    let title: String
    let tiles: [Tile]

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { export in
            try await MainActor.run {
                let renderer = ImageRenderer(content: CollageView(title: export.title, tiles: export.tiles).environment(\.theme, AppRecipe.theme))
                renderer.scale = 3
                guard let data = renderer.uiImage?.pngData() else { throw CocoaError(.fileWriteUnknown) }
                return data
            }
        }
    }
}

struct CollageView: View {
    @Environment(\.theme) private var theme
    let title: String
    let tiles: [CollageExport.Tile]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).font(theme.heading(.title2)).foregroundStyle(theme.accent)
            LazyVGrid(columns: [GridItem(.fixed(150), spacing: 12), GridItem(.fixed(150), spacing: 12)], spacing: 12) {
                ForEach(Array(tiles.enumerated()), id: \.offset) { _, tile in
                    VStack(spacing: 6) {
                        ZStack {
                            if let data = tile.photo, let image = UIImage(data: data) {
                                Color.clear.overlay { Image(uiImage: image).resizable().scaledToFill() }.clipped()
                            } else {
                                Color(hexString: tile.hex).opacity(0.18)
                                Swatch(hex: tile.hex, category: tile.category, size: 64)
                            }
                        }
                        .frame(width: 150, height: 170)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        Text(tile.name).font(.caption.weight(.semibold)).lineLimit(2).multilineTextAlignment(.center)
                    }
                }
            }
            Text("Stilfaden").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(width: 352)
        .background(Color(white: 0.98))
        .environment(\.colorScheme, .light)
    }
}
