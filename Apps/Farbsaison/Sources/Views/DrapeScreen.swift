import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// "Tücher-Probe": Farben unter das eigene Gesicht legen. Nutzt das behaltene Selfie oder ein Foto aus der
/// Fotomediathek, das nur auf diesem iPhone bleibt. Läuft ohne Netz und ohne KI.
struct DrapeScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @State private var pickerItem: PhotosPickerItem?
    let onScan: () -> Void

    private var photo: UIImage? { readings.lazy.compactMap(\.photo).first.flatMap(UIImage.init(data:)) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let reading = readings.first {
                        if let photo {
                            DrapeView(image: photo, type: reading.type,
                                      neighbour: ColorInsights.latestAnalysis(readings)?.runnerUpType)
                            Text(T("drape.how")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            Label(T("drape.local"), systemImage: "lock.fill")
                                .font(theme.font(.caption))
                                .foregroundStyle(.secondary)
                            picker(T("drape.change"))
                                .buttonStyle(.secondary)
                        } else {
                            noPhoto
                        }
                    } else {
                        EmptyStateView(systemImage: "person.crop.square", title: T("drape.empty.title"),
                                       message: T("drape.empty.body"), actionTitle: T("welcome.start"), action: onScan)
                            .padding(.top, 40)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.drape"))
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task { await load(item) }
            }
        }
    }

    private var noPhoto: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: "person.crop.square.filled.and.at.rectangle")
                    .font(.largeTitle)
                    .foregroundStyle(theme.accent)
                Text(T("drape.title")).font(theme.font(.headline, weight: .semibold))
                Text(T("drape.none")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                picker(T("drape.pick"))
                    .buttonStyle(.primary)
                Label(T("drape.local"), systemImage: "lock.fill")
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func picker(_ title: String) -> some View {
        PhotosPicker(selection: $pickerItem, matching: .images) {
            Label(title, systemImage: "photo.on.rectangle")
        }
    }

    /// Foto verkleinert beim neuesten Eintrag ablegen (bleibt auf dem iPhone, wird nie hochgeladen).
    private func load(_ item: PhotosPickerItem) async {
        defer { pickerItem = nil }
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data),
              let reading = readings.first else { return }
        readings.forEach { $0.photo = nil }
        reading.photo = ImagePrep.resized(image, maxSide: 1200).jpegData(compressionQuality: 0.8)
        try? context.save()
    }
}
