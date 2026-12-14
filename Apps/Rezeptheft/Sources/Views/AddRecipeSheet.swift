import SwiftUI
import SwiftData
import PhotosUI
import VisionKit
import UIKit
import PhotoCore

/// Plus-Blatt „Neues Rezept holen“ (Bonschiene): erkannter Link groß oben (Einfügen und Lesen in einem Tipp),
/// drei Felder (Kochbuch-Seite, Bildschirmfoto, Text), von Hand schreiben, Lochstreifen mit den freien Importen;
/// danach Prüfen und Speichern. Scheitert ein Import, führt „Trotzdem prüfen“ mit dem Gelesenen weiter.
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
            .steelBackground()
            .overlay {
                if flow.busy && flow.screen != .review { busyOverlay }
            }
        }
        .tint(Palette.accent)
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
            // Vom Link-Bon der Startseite: jetzt (nach dem Tipp) die Zwischenablage lesen und gleich holen.
            if nav.pasteLinkOnOpen {
                nav.pasteLinkOnOpen = false
                if flow.screen != .review && !flow.busy { readClipboardAndImport() }
            }
        }
    }

    // MARK: Wege

    private var chooseScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 12) {
                    Text(T("add.sheet.title"))
                        .font(Typo.screenTitle(26))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 8)
                    SquareIconButton(symbol: "xmark", label: T("common.close")) { nav.showAdd = false }
                }
                .padding(.top, 20)
                .padding(.bottom, 4)

                if let error = flow.error { errorBlock(error) }

                linkBlock

                // Foto ohne Rückfrage: zwei getrennte Felder, Texterkennung danach gleich.
                HStack(alignment: .top, spacing: 10) {
                    wayField(symbol: "camera", stamp: core.purchases.hasAccess ? nil : T("common.plus"),
                             title: T("add.photo")) {
                        startPhoto()
                    }
                    wayField(symbol: "photo.on.rectangle", stamp: core.purchases.hasAccess ? nil : T("common.plus"),
                             title: T("add.screenshot")) {
                        startScreenshot()
                    }
                }
                .fixedSize(horizontal: false, vertical: true)

                wayField(symbol: "text.alignleft", stamp: core.purchases.hasAccess ? nil : T("add.way.free"),
                         title: T("add.way.text"), minHeight: 96) {
                    startImport(.text)
                }

                if !core.purchases.hasAccess {
                    // Kurze Erklärung der Etiketten (ehrliche Bezahlseite: was kostet, was zählt).
                    (Text(T("common.plus")).font(Typo.bodyBold(15)) + Text(" " + T("add.legend.plus")).font(Typo.note())
                        + Text("\n" + T("add.way.free")).font(Typo.bodyBold(15)) + Text(" " + T("add.legend.free")).font(Typo.note()))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Button {
                    guard !flow.busy else { return }
                    Haptics.tap()
                    startManual()
                } label: {
                    Text(T("add.way.manual"))
                        .font(Typo.button(18))
                        .underline()
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(flow.busy)

                punchStrip
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    /// Erkannter Link groß oben (ohne ihn vorab zu lesen); ohne Link „Link einfügen“ an derselben Stelle.
    private var linkBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            if clipboardHasLink {
                HStack(alignment: .center, spacing: 10) {
                    Stamp(T("add.link.found"))
                    Text(T("add.link.clipboard"))
                        .font(Typo.note())
                        .foregroundStyle(Palette.mute)
                        .lineLimit(2)
                }
                Text(T("add.link.ready"))
                    .font(Typo.rowTitle(20))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("add.link"))
                    .font(Typo.rowTitle(20))
                    .foregroundStyle(Palette.ink)
                Text(T("add.link.sub"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if clipboardHasLink {
                // Einfügen und Lesen in einem Tipp (wie der Link-Bon auf Start; iOS fragt beim ersten Mal, ob eingefügt werden darf).
                Button {
                    guard !flow.busy else { return }
                    Haptics.tap()
                    readClipboardAndImport()
                } label: {
                    HStack(spacing: 8) {
                        Text(T("add.link.read"))
                        Image(systemName: "chevron.right").font(.system(size: 16, weight: .bold))
                    }
                }
                .buttonStyle(FilledButtonStyle(height: 60))
                .disabled(flow.busy)
                if !core.purchases.hasAccess {
                    Text(T("add.link.counts"))
                        .font(Typo.note())
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button {
                    guard !flow.busy else { return }
                    Haptics.tap()
                    startImport(.link)
                } label: {
                    Text(T("add.link.other"))
                        .font(Typo.button(16))
                        .underline()
                        .foregroundStyle(Palette.ink)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(flow.busy)
            } else {
                Button {
                    guard !flow.busy else { return }
                    Haptics.tap()
                    startImport(.link)
                } label: {
                    HStack(spacing: 8) {
                        Text(T("add.link"))
                        Image(systemName: "chevron.right").font(.system(size: 16, weight: .bold))
                    }
                }
                .buttonStyle(FilledButtonStyle(height: 62))
                .disabled(flow.busy)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.bg)
        .overlay(Rectangle().strokeBorder(Palette.ink, lineWidth: Bon.border))
    }

    /// Einfügen-Knopf von iOS: fügt den kopierten Link ein und holt das Rezept sofort.
    private var pasteAndReadButton: some View {
        PasteButton(payloadType: String.self) { strings in
            let text = strings.first ?? ""
            Task { @MainActor in
                pasteAndImport(text)
            }
        }
        .buttonBorderShape(.roundedRectangle(radius: 0))
        .labelStyle(.titleAndIcon)
        .controlSize(.large)
        .tint(Palette.accent)
        .disabled(flow.busy)
        .accessibilityHint(T("add.link.paste.hint"))
    }

    /// Breites Feld mit Symbol oben links, Etikett oben rechts und Text unten.
    private func wayField(symbol: String, stamp: String?, title: String, minHeight: CGFloat = 150,
                          action: @escaping () -> Void) -> some View {
        Button {
            guard !flow.busy else { return }
            Haptics.tap()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    Image(systemName: symbol)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(Palette.ink)
                    Spacer(minLength: 4)
                    if let stamp { Stamp(stamp, color: Palette.ink) }
                }
                Spacer(minLength: 8)
                Text(title)
                    .font(Typo.rowTitle(19))
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: minHeight, maxHeight: .infinity, alignment: .topLeading)
            .background(Palette.card)
            .overlay(Rectangle().strokeBorder(Palette.ink, lineWidth: Bon.border))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(flow.busy)
    }

    /// Lochstreifen: freie Importe dieser Woche und der Teilen-Tipp.
    private var punchStrip: some View {
        let free = ImportAllowance.freePerWeek
        let remaining = ImportAllowance.remaining()
        return VStack(alignment: .leading, spacing: 10) {
            if !core.purchases.hasAccess {
                HStack(spacing: 8) {
                    ForEach(0..<free, id: \.self) { i in
                        Rectangle()
                            .fill(i < free - remaining ? Palette.ink : Color.clear)
                            .overlay(Rectangle().strokeBorder(Palette.ink, lineWidth: Bon.border))
                            .frame(width: 26, height: 26)
                    }
                    Text(Self.freeUntilText(remaining))
                        .font(Typo.bodyBold(16))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.leading, 6)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("add.remaining", remaining, free))
            }
            Text(T("add.fast"))
                .font(Typo.note())
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dashedBox()
    }

    /// „Noch 3 kostenlose Importe bis Sonntag“: letzter Tag der laufenden Kalenderwoche (wie `ImportAllowance` zählt).
    static func freeUntilText(_ remaining: Int, now: Date = .now, calendar: Calendar = .current) -> String {
        var day = ""
        if let week = calendar.dateInterval(of: .weekOfYear, for: now) {
            let last = week.end.addingTimeInterval(-1)
            day = last.formatted(.dateTime.weekday(.wide).locale(AppLanguage.locale))
        }
        switch remaining {
        case 0: return T("add.free.until.none", day)
        case 1: return T("add.free.until.one", day)
        default: return T("add.free.until", remaining, day)
        }
    }

    private func errorBanner(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle")
            Text(text)
                .font(Typo.bodyBold(16))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Palette.onHi)
        .padding(14)
        .background(Palette.hi)
        .accessibilityElement(children: .combine)
    }

    /// Fehlermeldung; wurde dabei etwas gelesen (Titel, Text), führt „Trotzdem prüfen“ damit in die Prüfansicht.
    @ViewBuilder
    private func errorBlock(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            errorBanner(text)
            if flow.partial != nil {
                Text(T("add.partial.text"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    reviewPartial()
                } label: {
                    HStack(spacing: 8) {
                        Text(T("add.partial.review"))
                        Image(systemName: "chevron.right").font(.system(size: 15, weight: .bold))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(OutlineButtonStyle())
                .disabled(flow.busy)
            }
        }
    }

    private var busyOverlay: some View {
        ZStack {
            Palette.bg.opacity(0.9).ignoresSafeArea()
            VStack(spacing: 14) {
                ProgressView().controlSize(.large).tint(Palette.accent)
                Text(T("add.reading"))
                    .font(Typo.section())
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
                    .font(Typo.note())
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
                pasteAndReadButton
                TextField(T("add.link.placeholder"), text: $flow.linkText, axis: .vertical)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($fieldFocused)
                    .lineLimit(1...4)
                    .font(Typo.body())
                    .bonField(padding: 14)
                if let error = flow.error { errorBlock(error) }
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
                .font(Typo.note())
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
            TextEditor(text: $flow.pasteText)
                .focused($fieldFocused)
                .scrollContentBackground(.hidden)
                .font(Typo.body())
                .bonField(padding: 8)
            if let error = flow.error { errorBlock(error) }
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
                flow.partial = nil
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
        flow.partial = nil
        flow.screen = way == .link ? .link : .text
    }

    /// Erst jetzt (nach dem Tipp auf den Link-Bon) wird die Zwischenablage gelesen.
    private func readClipboardAndImport() {
        let board = UIPasteboard.general
        let text = board.url?.absoluteString ?? board.string ?? ""
        pasteAndImport(text)
    }

    /// Link übernehmen, Link-Bildschirm zeigen und sofort lesen.
    private func pasteAndImport(_ text: String) {
        guard !flow.busy, allowImport() else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        flow.linkText = Importer.firstURL(in: trimmed)?.absoluteString ?? trimmed
        flow.error = nil
        flow.partial = nil
        flow.screen = .link
        guard !flow.linkText.isEmpty else {
            flow.error = T("import.error.link")
            return
        }
        Task { await importLink() }
    }

    /// Das Gelesene eines gescheiterten Imports in die Prüfansicht übernehmen.
    private func reviewPartial() {
        guard var draft = flow.partial, !flow.busy else { return }
        if draft.title.trimmingCharacters(in: .whitespaces).isEmpty { draft.title = T("draft.untitled") }
        flow.draft = draft
        flow.books = []
        flow.partial = nil
        flow.error = nil
        flow.screen = .review
        Haptics.tap()
    }

    private func startPhoto() {
        guard core.purchases.hasAccess else { nav.presentPaywall(core); return }
        guard VNDocumentCameraViewController.isSupported else {
            flow.error = T("add.photo.unsupported")
            flow.partial = nil
            return
        }
        flow.error = nil
        flow.partial = nil
        showScanner = true
    }

    private func startScreenshot() {
        guard core.purchases.hasAccess else { nav.presentPaywall(core); return }
        flow.error = nil
        flow.partial = nil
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
        flow.partial = nil
        let outcome = await Importer.readLink(flow.linkText)
        flow.busy = false
        handle(outcome.result, partial: outcome.partial)
    }

    private func importText() {
        guard !flow.busy, allowImport() else { return }
        fieldFocused = false
        let draft = RecipeReader.parseText(flow.pasteText)
        if draft.ingredients.isEmpty && draft.steps.isEmpty {
            flow.error = T("add.text.empty")
            flow.partial = nil
            return
        }
        handle(.success(draft))
    }

    private func importImages(_ images: [UIImage], origin: String) async {
        guard !flow.busy, !images.isEmpty else { return }
        flow.busy = true
        flow.error = nil
        flow.partial = nil
        let outcome = await Importer.readImages(images, origin: origin)
        flow.busy = false
        handle(outcome.result, partial: outcome.partial)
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
            flow.partial = nil
            return
        }
        await importImages(images, origin: "screenshot")
    }

    private func handle(_ result: Result<RecipeDraft, Importer.Failure>, partial: RecipeDraft? = nil) {
        switch result {
        case .success(var draft):
            if draft.title.trimmingCharacters(in: .whitespaces).isEmpty { draft.title = T("draft.untitled") }
            flow.draft = draft
            flow.books = []
            flow.error = nil
            flow.partial = nil
            flow.screen = .review
            Haptics.success()
        case .failure(let failure):
            flow.error = Importer.message(failure)
            flow.partial = partial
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
