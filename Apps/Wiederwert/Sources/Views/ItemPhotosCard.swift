import SwiftUI
import PhotosUI
import PhotoCore

/// WW-0088 (nur mit `NewSurface.isOn`): Fotos eines Teils im Stapel. „Fotos hinzufügen“ öffnet die Galerie mit
/// Mehrfachwahl (das System zeigt nur die gewählten Bilder, kein Vollzugriff auf die Mediathek), bis zusammen 10 Fotos.
/// Gespeichert über `ItemPhotos` (2048 Pixel, nur lokal). Langes Drücken: als Hauptfoto oder entfernen.
/// Ohne eigene Animation; Änderungen über `WWMotion`.
struct ItemPhotosCard: View {
    @Environment(\.modelContext) private var context
    @Bindable var item: ClosetItem
    @State private var picked: [PhotosPickerItem] = []
    @State private var loading = false

    private var photos: [Data] { item.scanPhotos.isEmpty ? (item.handoverPhoto.map { [$0] } ?? []) : item.scanPhotos }

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("photos.card.title", photos.count, ItemPhotos.maxPhotos)).textRole(.bodyStrong)
                    .accessibilityAddTraits(.isHeader)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(photos.enumerated()), id: \.offset) { index, data in
                            ItemThumb(data: data, size: 64)
                                .overlay(alignment: .topLeading) {
                                    if index == 0 {
                                        Text(T("photos.main")).textRole(.note).padding(.horizontal, 4)
                                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                                    }
                                }
                                .contextMenu {
                                    if index > 0 {
                                        Button(T("photos.toFront")) { update(ItemPhotos.toFront(index, in: photos)) }
                                    }
                                    if photos.count > 1 {
                                        Button(T("photos.remove"), role: .destructive) { update(ItemPhotos.removing(at: index, from: photos)) }
                                    }
                                }
                                .accessibilityLabel(index == 0 ? T("photos.a11y.main", index + 1) : T("photos.a11y", index + 1))
                        }
                    }
                }
                if ItemPhotos.remaining(photos) > 0 {
                    PhotosPicker(selection: $picked, maxSelectionCount: ItemPhotos.remaining(photos), matching: .images) {
                        Label(T("photos.add"), systemImage: "photo.on.rectangle.angled")
                            .frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
                    }
                    .disabled(loading)
                }
                Text(T("photos.note")).textRole(.note).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onChange(of: picked) { _, new in
            guard !new.isEmpty else { return }
            loading = true
            Task { @MainActor in
                var images: [UIImage] = []
                for entry in new {
                    if let data = try? await entry.loadTransferable(type: Data.self),
                       let image = ImagePrep.downsampled(data: data, maxSide: ItemPhotos.longEdge) {
                        images.append(image)
                    }
                }
                update(ItemPhotos.adding(ItemPhotos.stored(from: images), to: item.scanPhotos, handover: item.handoverPhoto))
                picked = []
                loading = false
            }
        }
    }

    private func update(_ list: [Data]) {
        Haptics.tick()
        WWMotion.change { item.scanPhotos = list }
        try? context.save()
    }
}
