import SwiftUI
import SwiftData
import PhotoCore

/// Reise packen: Tage, Anlässe und Wetter wählen; Stilfaden stellt Kombis für jeden Tag und eine Packliste zusammen.
struct TripView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Query private var garments: [Garment]
    @AppStorage("stilfaden.trip.days") private var days = 4
    @AppStorage("stilfaden.trip.weather") private var weatherRaw = Weather.mild.rawValue
    @State private var occasions: Set<Occasion> = [.casual]
    @State private var packed: Set<UUID> = []

    private var weather: Weather { Weather(rawValue: weatherRaw) ?? .mild }
    private var plan: TripPlanner.Plan {
        TripPlanner.plan(from: garments.map(\.piece), days: days,
                         occasions: Occasion.allCases.filter(occasions.contains), weather: weather)
    }
    private func garment(_ id: UUID) -> Garment? { garments.first { $0.uid == id } }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(T("trip.days", days), value: $days, in: 1...14)
                    Picker(T("trip.weather"), selection: $weatherRaw) {
                        ForEach(Weather.allCases) { Label($0.title, systemImage: $0.symbol).tag($0.rawValue) }
                    }
                    FlowLayout(spacing: 6) {
                        ForEach(Occasion.allCases) { occasion in
                            Button {
                                if occasions.contains(occasion) { if occasions.count > 1 { occasions.remove(occasion) } } else { occasions.insert(occasion) }
                            } label: {
                                TagLabel(text: occasion.title, systemImage: occasion.symbol, selected: occasions.contains(occasion))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                } footer: {
                    Text(T("trip.footer"))
                }

                let current = plan
                if current.days.isEmpty {
                    Section { Text(T("trip.empty")).foregroundStyle(.secondary) }
                } else {
                    Section(T("trip.packlist", current.pieces.count)) {
                        ForEach(current.pieces) { piece in
                            Button {
                                if packed.contains(piece.id) { packed.remove(piece.id) } else { packed.insert(piece.id) }
                            } label: {
                                HStack(spacing: 12) {
                                    Swatch(hex: piece.hex, category: piece.category, size: 32)
                                    Text(garment(piece.id)?.name ?? piece.category.title).foregroundStyle(.primary)
                                    Spacer()
                                    Image(systemName: packed.contains(piece.id) ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(packed.contains(piece.id) ? theme.accent : Color.secondary)
                                }
                            }
                            .accessibilityAddTraits(packed.contains(piece.id) ? .isSelected : [])
                        }
                    }
                    Section(T("trip.outfits")) {
                        ForEach(Array(current.days.enumerated()), id: \.offset) { index, outfit in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(T("trip.day", index + 1)).font(theme.font(.subheadline, weight: .semibold))
                                Text(outfit.pieces.compactMap { garment($0.id)?.name }.joined(separator: " · "))
                                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(T("trip.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
                ToolbarItem(placement: .primaryAction) {
                    ShareLink(item: shareText) { Image(systemName: "square.and.arrow.up") }
                        .accessibilityLabel(T("trip.share"))
                        .disabled(plan.days.isEmpty)
                }
            }
        }
    }

    private var shareText: String {
        let current = plan
        var lines = [T("trip.share.head", days)]
        lines += current.pieces.map { "☐ " + (garment($0.id)?.name ?? $0.category.title) }
        lines.append("")
        for (index, outfit) in current.days.enumerated() {
            lines.append(T("trip.day", index + 1) + ": " + outfit.pieces.compactMap { garment($0.id)?.name }.joined(separator: ", "))
        }
        return lines.joined(separator: "\n")
    }
}
