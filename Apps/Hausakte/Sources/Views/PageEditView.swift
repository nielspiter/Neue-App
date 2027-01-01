import SwiftUI
import PDFKit
import PhotoCore
import PhotosUI
import AVFoundation
import UniformTypeIdentifiers
import VisionKit

/// „Seiten bearbeiten“ an einem abgelegten Papier: hinzufügen, umordnen, drehen, entfernen. Das Papier in der Akte ändert erst „Sichern“;
/// die Fassung davor bleibt liegen (`Doc.previous`). „Abbrechen“ lässt alles, wie es war.
struct PageEditView: View {
    let docID: UUID
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var draft: PageDraft?
    @State private var showCamera = false
    @State private var showPicker = false
    @State private var showFiles = false
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var notice: ScanNotice?
    /// Seiten werden geladen, hinzugefügt oder gesichert.
    @State private var isBusy = true
    @State private var saveFailed = false
    @State private var confirmDiscard = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            head
            if let draft {
                PageOrderList(pages: Binding(get: { draft.pages }, set: { self.draft?.pages = $0 }),
                              onTurn: { id in self.draft?.turn(id) }, onRemove: { id in self.draft?.remove(id) })
                    .allowsHitTesting(!isBusy)
            } else {
                Spacer()
            }
        }
        .overlay { if isBusy { ProgressView() } }
        .bottomButton(isPinned: true) {
            Button(T("common.save"), action: save)
                .buttonStyle(.slab)
                .disabled(isBusy || draft?.isChanged != true)
                .accessibilityIdentifier("pagesSave")
        }
        .background(Palette.paper.ignoresSafeArea())
        .interactiveDismissDisabled()
        .task { await load() }
        .holdsIncoming()
        .fullScreenCover(isPresented: $showCamera) {
            DocumentCamera { result in
                showCamera = false
                switch result {
                case .pages(let images): if !images.isEmpty { add(.images(images)) }
                case .failed: notice = .cameraFailed
                }
            }
            .ignoresSafeArea()
        }
        .photosPicker(isPresented: $showPicker, selection: $pickerItems, maxSelectionCount: 10, selectionBehavior: .ordered, matching: .images)
        .onChange(of: pickerItems) { _, items in loadPicked(items) }
        .fileImporter(isPresented: $showFiles, allowedContentTypes: [.pdf, .image]) { result in
            switch result {
            case .success(let url): addFile(url)
            case .failure: notice = .notLoaded
            }
        }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }), presenting: notice) { item in
            if item == .cameraDenied, let url = URL(string: UIApplication.openSettingsURLString) {
                Button(T("camera.settings")) { openURL(url) }
            }
            Button(T("common.close"), role: .cancel) {}
        } message: { item in
            if item == .cameraDenied { Text(T("camera.denied.body")) }
        }
        .alert(T("pages.failed"), isPresented: $saveFailed) { Button(T("common.close"), role: .cancel) {} }
        .alert(T("pages.discard.title"), isPresented: $confirmDiscard) {
            Button(T("common.discard"), role: .destructive) { dismiss() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("pages.discard.body"))
        }
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Button {
                    if draft?.isChanged == true { confirmDiscard = true } else { dismiss() }
                } label: { RoundLabel(glyph: .close) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.cancel"))
                Spacer(minLength: 8)
                Menu {
                    Button(action: scan) { Label(T("import.camera"), systemImage: "camera") }
                    Button { pickerItems = []; showPicker = true } label: { Label(T("import.photos"), systemImage: "photo") }
                    Button { showFiles = true } label: { Label(T("import.files"), systemImage: "folder") }
                } label: { Text(T("pages.add")) }
                    .buttonStyle(.pill)
                    .disabled(isBusy)
                    .accessibilityIdentifier("pagesAdd")
            }
            ScreenHeader(title: T("pages.edit")).padding(.top, 6)
            if (draft?.pages.count ?? 0) > 1 {
                Text(T("order.body")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
        .padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 10)
    }

    private func load() async {
        guard draft == nil, let doc = store.docs.first(where: { $0.id == docID }) else { return }
        let url = store.pdfURL(for: doc)
        let made = await Task.detached(priority: .userInitiated) { PDFDocument(url: url).map { PageDraft($0) } }.value
        isBusy = false
        guard let made, !made.pages.isEmpty else {
            notice = .unreadable
            return
        }
        draft = made
    }

    // MARK: Hinzufügen

    private func scan() {
        guard VNDocumentCameraViewController.isSupported else {
            pickerItems = []
            showPicker = true
            return
        }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .denied, .restricted: notice = .cameraDenied
        default: showCamera = true
        }
    }

    private func loadPicked(_ items: [PhotosPickerItem]) {
        guard !items.isEmpty else { return }
        isBusy = true
        Task {
            var images: [UIImage] = []
            var hasLoaded = true
            for item in items {
                guard let data = try? await item.loadTransferable(type: Data.self) else {
                    hasLoaded = false
                    continue
                }
                if let image = UIImage(data: data) { images.append(image) }
            }
            pickerItems = []
            isBusy = false
            guard images.count == items.count else {
                notice = hasLoaded ? .unreadable : .notLoaded
                return
            }
            add(.images(images))
        }
    }

    private func addFile(_ url: URL) {
        do {
            add(try PageSource.read(url))
        } catch PageSource.ReadError.locked {
            notice = .locked
        } catch PageSource.ReadError.notLoaded {
            notice = .notLoaded
        } catch {
            notice = .unreadable
        }
    }

    private func add(_ source: PageSource) {
        guard let before = draft else { return }
        isBusy = true
        Task {
            let made = await Task.detached(priority: .userInitiated) { () -> PageDraft? in
                guard let pdf = PDFDocument(data: source.pdfData()) else { return nil }
                var next = before
                next.append(pdf)
                return next
            }.value
            isBusy = false
            if let made { draft = made } else { notice = .unreadable }
        }
    }

    // MARK: Sichern

    private func save() {
        guard let draft, draft.isChanged, !isBusy else { return }
        isBusy = true
        Task {
            do {
                let pdf = try await Task.detached(priority: .userInitiated) { try draft.data() }.value
                let hadDeadline = store.docs.first { $0.id == docID }?.deadline != nil
                let saved = try store.setPages(of: docID, pdf: pdf, origins: draft.origins, rereads: draft.needsReading)
                Haptics.success()
                if saved.needsText { read(hadDeadline: hadDeadline) }
                dismiss()
            } catch {
                isBusy = false
                saveFailed = true
            }
        }
    }

    /// Den Text der neuen Seiten im Hintergrund lesen. Endet die App vorher, holt der nächste Start es nach.
    private func read(hadDeadline: Bool) {
        Task { [store, nav, docID] in
            await store.readText(of: docID)
            if !hadDeadline, store.docs.first(where: { $0.id == docID })?.deadline?.remind == true {
                await nav.askForReminders(store: store)
            }
        }
    }
}
