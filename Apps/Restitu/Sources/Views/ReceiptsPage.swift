import SwiftUI
import SwiftData
import PhotosUI
import QuickLook

/// „Belege“ einer Akte: Fotos und PDF ansehen, anhängen, entfernen. Fotos kommen aus der Mediathek oder „Dateien“; die Kamera
/// bleibt der Bordkarte vorbehalten, deren Bild nie gespeichert wird.
@MainActor
struct ReceiptsPage: View {
    let file: CaseFile
    @Environment(\.modelContext) private var context
    @State private var store = ReceiptStore.shared
    @State private var picked: [PhotosPickerItem] = []
    @State private var importing = false
    @State private var working = false
    @State private var preview: URL?
    @State private var removing: URL?
    @State private var problem: String?

    var body: some View {
        let list = store.list(file.uuid)
        let free = ReceiptStore.maxPerCase - list.count
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(T("receipts.note")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(list, id: \.self) { url in
                        row(url)
                        Hairline()
                    }
                    if free > 0 {
                        PhotosPicker(selection: $picked, maxSelectionCount: free, matching: .images) {
                            LinkRow(title: T("receipts.addPhoto"), opens: false, color: Palette.accent)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("receiptPhoto")
                        Hairline()
                        Button { importing = true } label: { LinkRow(title: T("receipts.addFile"), opens: false, color: Palette.accent) }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("receiptFile")
                    } else {
                        Text(T("receipts.full", ReceiptStore.maxPerCase)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.vertical, 12)
                    }
                }
                .disabled(working)
                if working { ProgressView().frame(maxWidth: .infinity) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
        .navigationTitle(T("receipts.title"))
        .navigationBarTitleDisplayMode(.inline)
        .quickLookPreview($preview)
        .onChange(of: picked) { _, items in
            guard !items.isEmpty else { return }
            picked = []
            Task { await addPhotos(items) }
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf, .image], allowsMultipleSelection: true) { result in
            switch result {
            case .success(let urls): Task { await addFiles(urls) }
            case .failure: problem = T("receipts.bad.unreadable")
            }
        }
        .confirmationDialog(T("receipts.remove.q", removing?.lastPathComponent ?? ""),
                            isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }), titleVisibility: .visible,
                            presenting: removing) { url in
            Button(T("receipts.remove"), role: .destructive) { store.remove(url) }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .alert(problem ?? "", isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } })) {
            Button(T("common.done"), role: .cancel) {}
        }
    }

    private func row(_ url: URL) -> some View {
        HStack(spacing: 8) {
            Button { preview = url } label: { LinkRow(title: url.lastPathComponent) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("receipt")
            Button { removing = url } label: {
                Image(systemName: "xmark").font(Typo.fixed(14, .semibold, max: 22)).foregroundStyle(Palette.subtle)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("receipts.remove") + ": " + url.lastPathComponent)
            .accessibilityIdentifier("receiptRemove")
        }
    }

    private func addPhotos(_ items: [PhotosPickerItem]) async {
        working = true
        defer { working = false }
        let id = file.uuid
        for item in items {
            let data = try? await item.loadTransferable(type: Data.self)
            await add(data, name: "", to: id)
        }
    }

    private func addFiles(_ urls: [URL]) async {
        working = true
        defer { working = false }
        let id = file.uuid
        for url in urls {
            let scoped = url.startAccessingSecurityScopedResource()
            let data = try? Data(contentsOf: url, options: .mappedIfSafe)
            await add(data, name: url.lastPathComponent, to: id)
            if scoped { url.stopAccessingSecurityScopedResource() }
        }
    }

    private func add(_ raw: Data?, name: String, to id: UUID) async {
        do {
            guard let raw else { throw ReceiptFile.Problem.unreadable }
            // Große Fotos nicht im Vordergrund verkleinern.
            let ready = try await Task.detached { try ReceiptFile(raw) }.value
            // Während ein Foto aus der iCloud lud, kann die Akte gelöscht worden sein.
            guard file.modelContext != nil else { return }
            try store.add(ready, name: name, to: id)
            // Die Akte muss gesichert sein, sonst gehörte der Beleg nach einem Abbruch zu niemandem.
            try? context.save()
        } catch {
            let reason = error as? ReceiptFile.Problem ?? .failed
            problem = T("receipts.bad.\(reason.rawValue)")
        }
    }
}

/// Zeile „Belege“ in der Akte.
@MainActor
struct ReceiptsRow: View {
    let file: CaseFile
    @State private var store = ReceiptStore.shared

    var body: some View {
        let count = store.list(file.uuid).count
        NavigationLink { ReceiptsPage(file: file) } label: { LinkRow(title: T("receipts.title"), value: count > 0 ? String(count) : "") }
            .buttonStyle(.plain)
            .accessibilityIdentifier("caseReceipts")
    }
}
