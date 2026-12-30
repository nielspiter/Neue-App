import SwiftUI
import PhotoCore

/// Ein geöffnetes PDF für das Blatt „Seiten wählen“.
struct PdfScript: Identifiable {
    let id = UUID()
    let pages: PdfPages
}

/// Bis zu vier Seiten eines PDFs antippen. Danach folgen Zustimmung, Überdecken und Auswertung wie nach einem Foto.
struct PdfPagesView: View {
    let pages: PdfPages
    /// Bilder und dazu die Seitennummern im PDF (ab 1).
    let onDone: ([UIImage], [Int]) -> Void
    let onCancel: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selection = PdfSelection()
    @State private var isRendering = false
    @State private var failed = false
    /// Läuft gerade die Umwandlung? „Abbrechen“ und Wegwischen beenden sie.
    @State private var work: Task<Void, Never>?

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 18, alignment: .top), count: typeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(T("pdf.hint", PdfSelection.limit))
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    if failed {
                        Text(T("pdf.error.open")).foregroundStyle(Palette.redText).fixedSize(horizontal: false, vertical: true)
                    }
                    LazyVGrid(columns: columns, alignment: .leading, spacing: 18) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            PdfPageTile(pages: pages, index: index, isSelected: selection.contains(index),
                                        isBlocked: selection.isFull && !selection.contains(index)) {
                                Haptics.tap()
                                selection.toggle(index)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Palette.margin)
            }
            .disabled(isRendering)
            .bogenHintergrund()
            .bottomArea {
                Button(selection.pages.isEmpty ? T("pdf.pick") : TN("pdf.go", selection.pages.count), action: finish)
                    .buttonStyle(.ink)
                    .disabled(selection.pages.isEmpty || isRendering)
            }
            .navigationTitle(T("pdf.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) {
                        work?.cancel()
                        onCancel()
                    }
                }
            }
        }
        .onDisappear { work?.cancel() }
    }

    private func finish() {
        guard !isRendering, !selection.pages.isEmpty else { return }
        isRendering = true
        failed = false
        let wanted = selection.pages
        work = Task { @MainActor in
            do {
                let images = try await pages.images(wanted)
                // Zwischen dem letzten Bild und hier kann noch „Abbrechen“ gekommen sein.
                try Task.checkCancellation()
                isRendering = false
                onDone(images, wanted.map { $0 + 1 })
            } catch is CancellationError {
                isRendering = false
            } catch {
                isRendering = false
                failed = true
            }
        }
    }
}

/// Eine Seite in der Auswahl: Vorschau, Nummer und Auswahlkreis.
private struct PdfPageTile: View {
    let pages: PdfPages
    let index: Int
    let isSelected: Bool
    let isBlocked: Bool
    let action: () -> Void
    @State private var preview: UIImage?

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    Palette.card
                    if let preview { Image(uiImage: preview).resizable().scaledToFit() }
                }
                .aspectRatio(1 / PageTile.ratio, contentMode: .fit)
                .overlay(Rectangle().stroke(isSelected ? Palette.ink : Palette.line, lineWidth: isSelected ? 2 : 1))
                HStack(spacing: 8) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    Text(T("pdf.page", index + 1))
                }
                .font(.subheadline.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? Palette.ink : Palette.muted)
            }
            .opacity(isBlocked ? 0.5 : 1)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isBlocked)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("pdf.page", index + 1))
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { if !isBlocked { action() } }
        .task { if preview == nil { preview = await pages.preview(index) } }
    }
}
