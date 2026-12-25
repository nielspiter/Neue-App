import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Seite „Selbst ausfüllen“: Foto, Titel, Beschreibung, Zustand, Preis. Ein Knopf unten; er nennt, was noch fehlt.
struct ManualItemView: View {
    /// Fotos aus einer gescheiterten Auswertung, damit nichts noch einmal aufgenommen werden muss.
    let photos: [UIImage]
    let onDone: (ClosetItem) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var draft = ManualItem()
    @State private var picked: [PhotosPickerItem] = []
    @State private var loading = false
    @State private var failed = 0
    @State private var showsCamera = false
    @State private var confirmClose = false
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    photoRow
                    field(T("boerse.field.title")) {
                        TextField(T("boerse.field.title"), text: $draft.title, prompt: Text(verbatim: ""), axis: .vertical)
                            .lineLimit(1...3)
                            .focused($focused)
                            .accessibilityIdentifier("manualTitle")
                    }
                    field(T("boerse.field.description")) {
                        TextField(T("boerse.field.description"), text: $draft.text, prompt: Text(verbatim: ""), axis: .vertical)
                            .lineLimit(2...10)
                            .frame(minHeight: 48, alignment: .topLeading)
                            .focused($focused)
                            .accessibilityIdentifier("manualText")
                    }
                    grades
                    field(T("boerse.field.price")) {
                        HStack(spacing: 6) {
                            TextField(T("boerse.field.price"), text: $draft.price, prompt: Text(verbatim: ""))
                                .keyboardType(.decimalPad)
                                .focused($focused)
                                .accessibilityIdentifier("manualPrice")
                            Text(verbatim: BoerseCountry.current == .ch ? "CHF" : "€").accessibilityHidden(true)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
            .scrollIndicatorsFlash(onAppear: true)
            .scrollDismissesKeyboard(.interactively)
            .pageGround()
            .safeAreaInset(edge: .bottom, spacing: 0) { bottom }
            .pageBar(T("manual.title"), closes: true, sheet: true) { if draft.isEmpty { dismiss() } else { confirmClose = true } }
            .toolbar {
                ToolbarItem(placement: .keyboard) { Group { Button(T("common.done")) { focused = false } }.barInk() }
            }
            .confirmationDialog(T("manual.close.title"), isPresented: $confirmClose, titleVisibility: .visible) {
                Button(T("result.close.discard"), role: .destructive) { dismiss() }
                Button(T("common.cancel"), role: .cancel) {}
            }
        }
        .shotFrame(sheet: true)
        .interactiveDismissDisabled(!draft.isEmpty)
        .fullScreenCover(isPresented: $showsCamera) {
            RetakeCamera { image in add([image]) }.ignoresSafeArea()
        }
        .onChange(of: picked) { _, new in load(new) }
        .onAppear {
            guard draft.photos.isEmpty else { return }
            draft.photos = Array(photos.prefix(ItemPhotos.maxPhotos))
            // Nur für Belegbilder (`-shotManual filled`).
            if TaskShots.manual == "filled" { draft = TaskShots.sampleManual(photos: draft.photos) }
        }
    }

    private func add(_ images: [UIImage]) {
        draft.photos = Array((draft.photos + images).prefix(ItemPhotos.maxPhotos))
    }

    private func load(_ new: [PhotosPickerItem]) {
        guard !new.isEmpty else { return }
        loading = true
        Task { @MainActor in
            var images: [UIImage] = []
            for entry in new {
                if let data = try? await entry.loadTransferable(type: Data.self),
                   let image = ImagePrep.downsampled(data: data, maxSide: ItemPhotos.longEdge) { images.append(image) }
            }
            add(images)
            failed = ItemPhotos.failedCount(requested: new.count, loaded: images.count)
            picked = []
            loading = false
        }
    }

    // MARK: Fotos

    private var photoRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            if draft.photos.count == 1, !typeSize.isAccessibilitySize {
                // Ein Foto: links das Bild, rechts die zwei Knöpfe untereinander.
                HStack(alignment: .top, spacing: 12) {
                    photo(draft.photos[0], index: 0)
                    VStack(spacing: 8) { sources(height: 44) }
                }
            } else {
                if !draft.photos.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(Array(draft.photos.enumerated()), id: \.offset) { index, image in photo(image, index: index) }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.horizontal, -20)
                }
                if draft.photos.count < ItemPhotos.maxPhotos {
                    let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
                    layout { sources(height: 48) }
                }
            }
            if loading { ProgressView().accessibilityLabel(T("photos.loading")) }
            if failed > 0 {
                Text(T("photos.failed.body", failed)).font(.subheadline).foregroundStyle(SurfaceStyle.current.accentText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private func sources(height: CGFloat) -> some View {
        Group {
            if RetakeCamera.isAvailable {
                Button { showsCamera = true } label: { sourceLabel(T("flow.step.photos.action"), "camera", height: height) }
            }
            PhotosPicker(selection: $picked, maxSelectionCount: ItemPhotos.maxPhotos - draft.photos.count, matching: .images) {
                sourceLabel(T("manual.photos.library"), "photo.on.rectangle", height: height)
            }
            .disabled(loading)
            .accessibilityIdentifier("manualLibrary")
        }
        .buttonStyle(.plain)
    }

    private func photo(_ image: UIImage, index: Int) -> some View {
        Image(uiImage: image).resizable().scaledToFill()
            .frame(width: 96, height: 96)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(alignment: .topTrailing) {
                Button { draft.photos.remove(at: index) } label: {
                    Image(systemName: "xmark").font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(SurfaceStyle.current.primaryText.color)
                        .frame(width: 28, height: 28)
                        .background(SurfaceStyle.current.floating.color, in: Circle())
                        .padding(4)
                        .frame(width: 44, height: 44, alignment: .topTrailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("photos.remove") + ", " + T("photos.a11y", index + 1))
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(T("photos.a11y", index + 1))
    }

    private func sourceLabel(_ title: String, _ symbol: String, height: CGFloat) -> some View {
        let style = SurfaceStyle.current
        return HStack(spacing: 8) {
            Image(systemName: symbol).accessibilityHidden(true)
            Text(title).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
        }
        .font(PhoneSize.isNarrow ? Font.subheadline.weight(.medium) : .body.weight(.medium))
        .foregroundStyle(style.primaryText.color)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: height)
        .background(style.secondaryButtonFill.color, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .contentShape(Rectangle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    // MARK: Felder

    private func field<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.subheadline).foregroundStyle(style.secondaryText.color).accessibilityHidden(true)
            content()
                .font(.body).foregroundStyle(style.primaryText.color)
                .padding(.horizontal, 16).padding(.vertical, 14)
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                .background(style.secondaryButtonFill.color, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private var grades: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("boerse.field.condition")).font(.subheadline).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                .accessibilityAddTraits(.isHeader)
            ChipFlow {
                ForEach(FactPick.grades, id: \.self) { grade in
                    ChoiceChip(label: FactPick.gradeTitle(grade), on: draft.grade == grade) { draft.grade = grade }
                }
            }
        }
    }

    // MARK: Knopf

    private var bottom: some View {
        let missing = draft.missing
        return BottomArea {
            if draft.isEmpty {
                Text(T("manual.note")).font(.footnote).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 6)
            } else if !missing.isEmpty {
                Text(T("ww277.offer.missing", missing.map(ManualItem.name).joined(separator: ", ")))
                    .font(.footnote).foregroundStyle(SurfaceStyle.current.accentText.color)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 4)
                    .accessibilityIdentifier("manualMissing")
            }
            Button(action: save) { ButtonText(T("manual.save")) }
                .buttonStyle(SurfacePrimaryButtonStyle())
                .disabled(!missing.isEmpty)
                .accessibilityIdentifier("manualSave")
        }
    }

    private func save() {
        guard let item = draft.makeItem() else { return }
        Haptics.success()
        context.insert(item)
        try? context.save()
        dismiss()
        onDone(item)
    }
}
