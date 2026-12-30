import SwiftUI
import PhotosUI
import PencilKit

/// Fotos zur Leistung und Unterschrift des Kunden (Leitbild K2: „Unterschrift, Bilder, Notizen“).
/// Beides erscheint im PDF als Anhang; die Bilder bleiben als Dateien auf dem Gerät.
struct AttachmentsSection: View {
    @Binding var doc: BillingDocument
    @Environment(BillingStore.self) private var store
    @State private var picked: [PhotosPickerItem] = []
    @State private var showSignature = false
    @State private var signatureVersion = 0
    /// Was gleich entfernt wird; ein Bild lässt sich danach nicht zurückholen, darum erst fragen.
    @State private var removing: Removal?
    @State private var problem: String?

    private enum Removal: Equatable { case photo(String), signature }

    private static let maxPhotos = 6

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Bei sehr großer Schrift ohne Symbol und nur so groß, dass „Unterschrift“ in eine Zeile passt.
    @ViewBuilder private func addLabel(_ key: String, symbol: String) -> some View {
        if typeSize.isAccessibilitySize {
            Text(T(key)).dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            Label(T(key), systemImage: symbol)
        }
    }

    var body: some View {
        Section {
            if !doc.photoFileNames.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(doc.photoFileNames, id: \.self) { name in
                            Thumbnail(name: name)
                                .accessibilityLabel(T("attach.photo.a11y"))
                                .overlay(alignment: .topTrailing) { removeButton(name) }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            if doc.photoFileNames.count < Self.maxPhotos {
                PhotosPicker(selection: $picked, maxSelectionCount: Self.maxPhotos - doc.photoFileNames.count, matching: .images) {
                    addLabel("attach.photo.add", symbol: "photo.on.rectangle.angled")
                }
            }
            if doc.hasSignature, let image = ImageStore.load(ImageStore.signatureName(for: doc.id)) {
                HStack {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 56)
                        .accessibilityLabel(T("attach.signature.done"))
                        .id(signatureVersion)
                    Spacer()
                    Button(T("attach.signature.remove"), role: .destructive) { removing = .signature }
                    .buttonStyle(.borderless)
                }
            } else {
                Button {
                    showSignature = true
                } label: {
                    addLabel("attach.signature.add", symbol: "signature")
                }
            }
            if let problem {
                Text(problem).font(.app(.subheadline)).foregroundStyle(Palette.alert)
            }
        } header: {
            Text(T("attach.title"))
        } footer: {
            Text(T("attach.footer"))
        }
        .onChange(of: picked) { _, items in
            guard !items.isEmpty else { return }
            Task { await load(items) }
        }
        .alert(removing == .signature ? T("attach.signature.confirm") : T("attach.photo.confirm"),
               isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }), presenting: removing) { target in
            Button(T("attach.signature.remove"), role: .destructive) { remove(target) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { _ in
            Text(T("attach.remove.final"))
        }
        .sheet(isPresented: $showSignature) {
            SignatureSheet { image in
                if ImageStore.saveSignature(image, for: doc.id) {
                    doc.hasSignature = true
                    signatureVersion += 1
                    problem = nil
                } else {
                    problem = T("attach.signature.failed")
                }
            }
        }
    }

    private func load(_ items: [PhotosPickerItem]) async {
        var names: [String] = []
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data),
               let name = ImageStore.save(image, prefix: "foto") {
                names.append(name)
            }
        }
        await MainActor.run {
            doc.photoFileNames.append(contentsOf: names)
            picked = []
            problem = names.count < items.count ? T("attach.failed") : nil
        }
    }

    private func remove(_ target: Removal) {
        switch target {
        case .photo(let name): remove(name)
        case .signature:
            ImageStore.delete(ImageStore.signatureName(for: doc.id))
            doc.hasSignature = false
        }
    }

    /// Kleines Kreuz in der Ecke, 44 Punkt Tippfläche.
    private func removeButton(_ name: String) -> some View {
        Button { removing = .photo(name) } label: {
            Image(systemName: "xmark")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color.white)
                .frame(width: 24, height: 24)
                .background(Color.black.opacity(0.65), in: Circle())
                .padding(4)
                .frame(width: 44, height: 44, alignment: .topTrailing)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(T("attach.photo.remove"))
    }

    private func remove(_ name: String) {
        // Angebot und Rechnung teilen sich Fotos: Die Datei bleibt, solange ein anderes Dokument sie zeigt.
        if !store.documents.contains(where: { $0.id != doc.id && $0.photoFileNames.contains(name) }) { ImageStore.delete(name) }
        doc.photoFileNames.removeAll { $0 == name }
    }
}

private struct Thumbnail: View {
    let name: String

    var body: some View {
        Group {
            if let image = ImageStore.load(name) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Color.secondary.opacity(0.2)
            }
        }
        .frame(width: 72, height: 72)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

/// Unterschrift mit dem Finger auf einem weißen Feld.
struct SignatureSheet: View {
    let onSave: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var canvas = PKCanvasView()
    @State private var isEmpty = true
    @State private var asksDiscard = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Text(T("attach.signature.hint"))
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                SignatureCanvas(canvas: canvas, isEmpty: $isEmpty)
                    .frame(height: 220)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.secondary.opacity(0.4)))
                    .accessibilityLabel(T("attach.signature.field"))
                Button(T("attach.signature.clear")) {
                    canvas.drawing = PKDrawing()
                    isEmpty = true
                }
                .disabled(isEmpty)
                Spacer()
            }
            .padding()
            .navigationTitle(T("attach.signature.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { if isEmpty { dismiss() } else { asksDiscard = true } }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("attach.signature.save")) {
                        let bounds = canvas.drawing.bounds.insetBy(dx: -8, dy: -8)
                        // Immer schwarz auf weiß speichern, auch im dunklen Modus.
                        var image = UIImage()
                        UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
                            image = canvas.drawing.image(from: bounds, scale: 2)
                        }
                        onSave(image)
                        dismiss()
                    }
                    .disabled(isEmpty)
                }
            }
        }
        .guardsInput(!isEmpty, asking: $asksDiscard) { dismiss() }
        .presentationDetents([.medium, .large])
        .presentationBackground(Palette.canvas)
    }
}

private struct SignatureCanvas: UIViewRepresentable {
    let canvas: PKCanvasView
    @Binding var isEmpty: Bool

    func makeUIView(context: Context) -> PKCanvasView {
        canvas.drawingPolicy = .anyInput
        canvas.tool = PKInkingTool(.pen, color: .black, width: 3)
        canvas.backgroundColor = .white
        canvas.overrideUserInterfaceStyle = .light
        canvas.delegate = context.coordinator
        return canvas
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(isEmpty: $isEmpty) }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        var isEmpty: Binding<Bool>
        init(isEmpty: Binding<Bool>) { self.isEmpty = isEmpty }
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            isEmpty.wrappedValue = canvasView.drawing.strokes.isEmpty
        }
    }
}
