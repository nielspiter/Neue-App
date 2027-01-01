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
    /// WW-0106: Hinweis, wenn Fotos nicht geladen werden konnten.
    @State private var failedNotice: QuietNotice?
    /// WW-0269 (Vorschau „Nach Fotowechsel“): Sache, deren Fotos hier gerade hinzugefügt oder entfernt wurden.
    @State private var photosChangedFor: UUID?

    private var photos: [Data] { item.scanPhotos.isEmpty ? (item.handoverPhoto.map { [$0] } ?? []) : item.scanPhotos }

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("photos.card.title", photos.count, ItemPhotos.maxPhotos)).textRole(.bodyStrong)
                    .accessibilityAddTraits(.isHeader)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(photos.enumerated()), id: \.offset) { index, data in
                            PhotoThumb(data: data, isMain: index == 0)
                                .contextMenu { actions(index) }
                                // VoiceOver: eigenes Element mit Name und denselben Aktionen wie das lange Drücken.
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel(index == 0 ? T("photos.a11y.main", index + 1) : T("photos.a11y", index + 1))
                                .accessibilityActions { actions(index) }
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
                // WW-0106: Laden und Fehler sichtbar (iCloud-Fotos können dauern oder ohne Netz fehlen).
                if loading {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text(T("photos.loading")).textRole(.note).foregroundStyle(Color.quietText)
                    }
                    .accessibilityElement(children: .combine)
                }
                if let failedNotice {
                    QuietNoticeCard(notice: failedNotice, surfaced: true) { _ in self.failedNotice = nil }
                }
                // WW-0269: Hinweis nach dem Fotowechsel (nur Vorschau). Ehrlich: Neu auswerten geht hier nicht.
                if photosChangedFor == item.id, PhotoChangeReanalyze.isOn {
                    Label {
                        Text(T("photos.changed.again")).fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(systemName: "arrow.triangle.2.circlepath")
                    }
                    .textRole(.note)
                    .accessibilityElement(children: .combine)
                }
                Text(T("photos.note")).textRole(.note).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onChange(of: picked) { _, new in
            guard !new.isEmpty else { return }
            loading = true
            failedNotice = nil
            Task { @MainActor in
                var images: [UIImage] = []
                for entry in new {
                    if let data = try? await entry.loadTransferable(type: Data.self),
                       let image = ImagePrep.downsampled(data: data, maxSide: ItemPhotos.longEdge) {
                        images.append(image)
                    }
                }
                // Während des Ladens gelöscht: nichts mehr lesen oder schreiben.
                guard item.modelContext != nil, !item.isDeleted else { return }
                update(ItemPhotos.adding(ItemPhotos.stored(from: images), to: item.scanPhotos, handover: item.handoverPhoto))
                if !images.isEmpty { photosChangedFor = item.id }
                failedNotice = QuietNotice.photosFailed(ItemPhotos.failedCount(requested: new.count, loaded: images.count))
                picked = []
                loading = false
            }
        }
    }

    @ViewBuilder
    private func actions(_ index: Int) -> some View {
        if index > 0 {
            Button(T("photos.toFront")) { update(ItemPhotos.toFront(index, in: photos)) }
        }
        if photos.count > 1 {
            Button(T("photos.remove"), role: .destructive) {
                update(ItemPhotos.removing(at: index, from: photos))
                photosChangedFor = item.id
            }
        }
    }

    private func update(_ list: [Data]) {
        Haptics.tick()
        WWMotion.change { item.scanPhotos = list }
        context.keep()
    }
}

/// WW-0088: kleines Vorschaubild, einmal verkleinert und gemerkt (statt bei jedem Zeichnen ein 2048-Pixel-Foto zu entschlüsseln).
private struct PhotoThumb: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let data: Data
    let isMain: Bool
    @State private var thumb: UIImage?

    var body: some View {
        ZStack(alignment: .topLeading) {
            Group {
                if let thumb {
                    Image(uiImage: thumb).resizable().scaledToFill()
                } else {
                    Color.secondary.opacity(0.1)
                }
            }
            .frame(width: 64, height: 64 * ItemPhoto.aspect)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            if isMain {
                // WW-0103: Bei größter Schrift passt das Wort nicht ins 64-pt-Bild: dann ein Stern (VoiceOver nennt das Hauptfoto an der Zeile).
                Group {
                    if LargeType.stacks(dynamicTypeSize) {
                        Image(systemName: "star.fill").font(.caption).padding(4)
                    } else {
                        Text(T("photos.main")).textRole(.note).padding(.horizontal, 4)
                    }
                }
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                .accessibilityHidden(true)
            }
        }
        .task(id: data) {
            thumb = ImagePrep.downsampled(data: data, maxSide: 192)
        }
    }
}
