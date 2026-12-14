import SwiftUI
import SwiftData
import PhotosUI
import VisionKit
import UIKit
import PhotoCore

/// Plus-Blatt „Rezept speichern“ (Entwurf Speichern-A1): fünf Wege, danach Prüfen und Speichern.
/// Gratis: 5 gelungene Importe pro Woche, von Hand schreiben immer. Foto und Bildschirmfoto nur mit Plus.
struct AddRecipeSheet: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Bindable var flow: AddFlow
    @Query private var allRecipes: [SavedRecipe]
    @State private var showScanner = false
    @State private var showPicker = false
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var clipboardHasLink = false
    @FocusState private var fieldFocused: Bool

    var body: some View {
        NavigationStack {
            Group {
                switch flow.screen {
                case .choose: chooseScreen
                case .link: linkScreen
                case .text: textScreen
                case .review:
                    ReviewRecipeView(draft: $flow.draft, books: $flow.books, isNew: true, isSaving: flow.busy,
                                     onCancel: cancelDraft, onSave: save)
                }
            }
            .paperBackground()
            .overlay {
                if flow.busy && flow.screen != .review { busyOverlay }
            }
        }
        .tint(Palette.tomato)
        .interactiveDismissDisabled(flow.busy)
        .presentationDragIndicator(.visible)
        .fullScreenCover(isPresented: $showScanner) {
            DocumentScanner { images in
                showScanner = false
                Task { await importImages(images, origin: "photo") }
            } onCancel: {
                showScanner = false
            }
            .ignoresSafeArea()
        }
        .photosPicker(isPresented: $showPicker, selection: $pickerItems, maxSelectionCount: 3, matching: .images)
        .onChange(of: pickerItems) { _, items in
            guard !items.isEmpty else { return }
            Task { await importScreenshots(items) }
        }
        .onAppear {
            // Nur nachsehen, ob ein Link bereitliegt (ohne ihn zu lesen: keine Einfügen-Abfrage von iOS).
            clipboardHasLink = UIPasteboard.general.hasURLs
        }
    }

    // MARK: Wege

    private var chooseScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("add.title"))
                            .font(.heft(.largeTitle))
                            .foregroundStyle(Palette.ink)
                        Text(T("add.sub"))
                            .font(.body)
                            .foregroundStyle(Palette.muted)
                    }
                    Spacer()
                    RoundIconButton(symbol: "xmark", label: T("common.close")) { nav.showAdd = false }
                }
                .padding(.top, 20)

                if let error = flow.error { errorBanner(error) }

                VStack(spacing: 0) {
                    wayRow(symbol: "link", title: T("add.link"),
                           detail: clipboardHasLink ? T("add.link.ready") : T("add.link.sub"), plus: false) {
                        startImport(.link)
                    }
                    divider
                    wayRow(symbol: "doc.plaintext", title: T("add.text"), detail: T("add.text.sub"), plus: false) {
                        startImport(.text)
                    }
                    divider
                    wayRow(symbol: "camera", title: T("add.photo"), detail: T("add.photo.sub"), plus: !core.purchases.hasAccess) {
                        startPhoto()
                    }
                    divider
                    wayRow(symbol: "iphone", title: T("add.screenshot"), detail: T("add.screenshot.sub"), plus: !core.purchases.hasAccess) {
                        startScreenshot()
                    }
                    divider
                    wayRow(symbol: "pencil", title: T("add.manual"), detail: T("add.manual.sub"), plus: false) {
                        startManual()
                    }
                }
                .heftCard(padding: 0, radius: 18)

                if !core.purchases.hasAccess {
                    Text(T("add.remaining", ImportAllowance.remaining(), ImportAllowance.freePerWeek))
                        .font(.footnote)
                        .foregroundStyle(Palette.muted)
                }

                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.title3)
                    Text(T("add.fast"))
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(Palette.basil)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.basilSoft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityElement(children: .combine)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var divider: some View {
        Rectangle().fill(Palette.line).frame(height: 1).padding(.leading, 76)
    }

    private func wayRow(symbol: String, title: String, detail: String, plus: Bool, action: @escaping () -> Void) -> some View {
        Button {
            guard !flow.busy else { return }
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(Palette.tomato)
                    .frame(width: 44, height: 44)
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Palette.ink)
                    HStack(spacing: 8) {
                        Text(detail)
                            .font(.subheadline)
                            .foregroundStyle(Palette.muted)
                            .lineLimit(2)
                        if plus { PlusBadge() }
                    }
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.muted)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(flow.busy)
    }

    private func errorBanner(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle")
            Text(text)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Palette.warn)
        .padding(14)
        .background(Palette.warnSoft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var busyOverlay: some View {
        ZStack {
            Palette.paper.opacity(0.85).ignoresSafeArea()
            VStack(spacing: 14) {
                ProgressView().controlSize(.large).tint(Palette.tomato)
                Text(T("add.reading"))
                    .font(.heft(.title3))
                    .foregroundStyle(Palette.ink)
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Link einfügen

    private var linkScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("add.link.help"))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                PasteButton(payloadType: String.self) { strings in
                    let text = strings.first ?? ""
                    Task { @MainActor in
                        flow.linkText = Importer.firstURL(in: text)?.absoluteString ?? text
                    }
                }
                .buttonBorderShape(.capsule)
                .tint(Palette.tomato)
                TextField(T("add.link.placeholder"), text: $flow.linkText, axis: .vertical)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($fieldFocused)
                    .lineLimit(1...4)
                    .heftCard(padding: 14, radius: 14)
                if let error = flow.error { errorBanner(error) }
                Button {
                    Task { await importLink() }
                } label: {
                    Text(T("add.link.go"))
                }
                .buttonStyle(FilledButtonStyle())
                .disabled(flow.busy || flow.linkText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(16)
        }
        .navigationTitle(T("add.link"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { backButton }
    }

    // MARK: Text einfügen

    private var textScreen: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("add.text.help"))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            TextEditor(text: $flow.pasteText)
                .focused($fieldFocused)
                .scrollContentBackground(.hidden)
                .heftCard(padding: 8, radius: 14)
            if let error = flow.error { errorBanner(error) }
            Button {
                importText()
            } label: {
                Text(T("add.text.go"))
            }
            .buttonStyle(FilledButtonStyle())
            .disabled(flow.busy || flow.pasteText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(16)
        .navigationTitle(T("add.text"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { backButton }
    }

    @ToolbarContentBuilder
    private var backButton: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button {
                flow.error = nil
                flow.screen = .choose
            } label: {
                Label(T("common.back"), systemImage: "chevron.left")
            }
            .disabled(flow.busy)
        }
    }

    // MARK: Ablauf

    private enum Way { case link, text }

    /// Gratis-Grenze prüfen. Ohne Abo und ohne freie Importe öffnet sich die Bezahlseite.
    private func allowImport() -> Bool {
        if core.purchases.hasAccess || ImportAllowance.remaining() > 0 { return true }
        nav.presentPaywall(core)
        return false
    }

    private func startImport(_ way: Way) {
        guard allowImport() else { return }
        flow.error = nil
        flow.screen = way == .link ? .link : .text
    }

    private func startPhoto() {
        guard core.purchases.hasAccess else { nav.presentPaywall(core); return }
        guard VNDocumentCameraViewController.isSupported else {
            flow.error = T("add.photo.unsupported")
            return
        }
        flow.error = nil
        showScanner = true
    }

    private func startScreenshot() {
        guard core.purchases.hasAccess else { nav.presentPaywall(core); return }
        flow.error = nil
        showPicker = true
    }

    private func startManual() {
        var d = RecipeDraft()
        d.origin = "manual"
        d.servings = Prefs.household
        flow.draft = d
        flow.books = []
        flow.error = nil
        flow.screen = .review
    }

    private func importLink() async {
        guard !flow.busy, allowImport() else { return }
        fieldFocused = false
        flow.busy = true
        flow.error = nil
        let result = await Importer.fromLink(flow.linkText)
        flow.busy = false
        handle(result)
    }

    private func importText() {
        guard !flow.busy, allowImport() else { return }
        fieldFocused = false
        let draft = RecipeReader.parseText(flow.pasteText)
        if draft.ingredients.isEmpty && draft.steps.isEmpty {
            flow.error = T("add.text.empty")
            return
        }
        handle(.success(draft))
    }

    private func importImages(_ images: [UIImage], origin: String) async {
        guard !flow.busy, !images.isEmpty else { return }
        flow.busy = true
        flow.error = nil
        let result = await Importer.fromImages(images, origin: origin)
        flow.busy = false
        handle(result)
    }

    private func importScreenshots(_ items: [PhotosPickerItem]) async {
        guard !flow.busy else { return }
        flow.busy = true
        var images: [UIImage] = []
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                images.append(image)
            }
        }
        pickerItems = []
        flow.busy = false
        guard !images.isEmpty else {
            flow.error = T("import.error.notext")
            return
        }
        await importImages(images, origin: "screenshot")
    }

    private func handle(_ result: Result<RecipeDraft, Importer.Failure>) {
        switch result {
        case .success(var draft):
            if draft.title.trimmingCharacters(in: .whitespaces).isEmpty { draft.title = T("draft.untitled") }
            flow.draft = draft
            flow.books = []
            flow.error = nil
            flow.screen = .review
            Haptics.success()
        case .failure(let failure):
            flow.error = Importer.message(failure)
            Haptics.warning()
        }
    }

    private func cancelDraft() {
        flow.reset()
    }

    private func save() {
        guard !flow.busy else { return }
        let draft = flow.draft
        guard !draft.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        flow.busy = true
        let wasFirst = allRecipes.isEmpty
        let recipe = SavedRecipe(draft: draft, cookbookIDs: Array(flow.books))
        recipe.apply(draft)
        context.insert(recipe)
        try? context.save()
        if draft.origin != "manual" { ImportAllowance.record() }
        core.notePositiveMoment()
        Haptics.success()
        flow.reset()
        nav.showAdd = false
        offerPlusOnceAfterFirstRecipe(wasFirst: wasFirst)
    }

    /// Bezahlseite einmal von selbst, frühestens nach dem ersten gespeicherten Rezept (SOLL P11, X1).
    private func offerPlusOnceAfterFirstRecipe(wasFirst: Bool) {
        let key = "rezeptheft.firstOfferShown"
        let d = UserDefaults.standard
        guard wasFirst, !core.purchases.hasAccess, !d.bool(forKey: key), !d.bool(forKey: "seedDemo") else { return }
        d.set(true, forKey: key)
        let core = core
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            if !core.purchases.hasAccess { core.isPaywallPresented = true }
        }
    }
}

/// Kamera von Apple für Dokumente (Kochbuch-Seiten, auch mehrere). Texterkennung danach auf dem iPhone.
struct DocumentScanner: UIViewControllerRepresentable {
    var onFinish: ([UIImage]) -> Void
    var onCancel: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish, onCancel: onCancel) }

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let controller = VNDocumentCameraViewController()
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}

    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let onFinish: ([UIImage]) -> Void
        let onCancel: () -> Void
        private var done = false

        init(onFinish: @escaping ([UIImage]) -> Void, onCancel: @escaping () -> Void) {
            self.onFinish = onFinish
            self.onCancel = onCancel
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            guard !done else { return }
            done = true
            let images = (0..<scan.pageCount).map { scan.imageOfPage(at: $0) }
            onFinish(images)
        }

        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            guard !done else { return }
            done = true
            onCancel()
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            guard !done else { return }
            done = true
            onCancel()
        }
    }
}
