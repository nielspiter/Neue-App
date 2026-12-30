import SwiftUI
import SwiftData
import PhotosUI
import VisionKit
import AVFoundation
import UIKit
import PhotoCore

/// Plus-Blatt „Rezept holen“: oben der Link (Einfügen und Lesen in einem Tipp), darunter die übrigen Wege als Liste;
/// danach Prüfen und Speichern. Scheitert ein Import, führt „Trotzdem prüfen“ mit dem Gelesenen weiter.
/// Gratis: 5 gelungene Importe pro Woche, von Hand schreiben immer. Foto und Bildschirmfoto nur mit Plus.
struct AddRecipeSheet: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.openURL) private var openURL
    @Bindable var flow: AddFlow
    @Query private var allRecipes: [SavedRecipe]
    @State private var showScanner = false
    @State private var showPicker = false
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var clipboardHasLink = false
    @State private var saveFailed = false
    /// Geteiltes, das sich nicht laden ließ oder auf einen freien Import wartet.
    @State private var waiting: [SharedItem] = []
    @FocusState private var fieldFocused: Bool

    var body: some View {
        NavigationStack {
            Group {
                switch flow.screen {
                case .choose: chooseScreen
                case .link: linkScreen
                case .text: textScreen
                case .review:
                    ReviewRecipeView(draft: $flow.draft, books: $flow.books, dishKey: flow.draftID.uuidString,
                                     isNew: true, isSaving: flow.busy, duplicateTitle: flow.duplicateTitle, onCancel: cancelDraft, onSave: save)
                }
            }
            .screenBg()
            .overlay {
                if flow.busy && flow.screen != .review { busyOverlay }
            }
        }
        .tint(Palette.ink)
        .interactiveDismissDisabled(flow.busy)
        .presentationDragIndicator(.visible)
        .saveFailedAlert(isPresented: $saveFailed)
        .fullScreenCover(isPresented: $showScanner) {
            DocumentScanner { images in
                showScanner = false
                startImport { await importImages(images, origin: "photo") }
            } onCancel: {
                showScanner = false
            } onFail: {
                showScanner = false
                // Auch „Nicht erlauben“ in der Kamera-Abfrage landet hier.
                flow.error = Self.cameraDenied ? T("add.photo.denied") : T("add.photo.failed")
                flow.partial = nil
            }
            .ignoresSafeArea()
        }
        .photosPicker(isPresented: $showPicker, selection: $pickerItems, maxSelectionCount: 3, matching: .images)
        .onChange(of: pickerItems) { _, items in
            guard !items.isEmpty else { return }
            startImport { await importScreenshots(items) }
        }
        .onAppear {
            // Nur nachsehen, ob ein Link bereitliegt (ohne ihn zu lesen: keine Einfügen-Abfrage von iOS).
            clipboardHasLink = UIPasteboard.general.hasURLs
            // Vom Link-Karte der Startseite: jetzt (nach dem Tipp) die Zwischenablage lesen und gleich holen.
            if nav.pasteLinkOnOpen {
                nav.pasteLinkOnOpen = false
                if flow.screen != .review && !flow.busy { readClipboardAndImport() }
            }
            readShared()
            waiting = SharedInbox().waiting
        }
        .onChange(of: nav.sharedItem?.id) { _, _ in readShared() }
        .onChange(of: flow.screen) { _, _ in waiting = SharedInbox().waiting }
    }

    // MARK: Wege

    private var chooseScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center, spacing: 12) {
                    FittedTitle(T("add.sheet.title"), size: 28)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 8)
                    RoundIconButton(symbol: "xmark", label: T("common.close")) { nav.showAdd = false }
                }
                .padding(.top, 24)
                .padding(.bottom, 8)

                if let error = flow.error { errorBlock(error) }

                linkBlock

                if !waiting.isEmpty { waitingBlock }

                // Foto ohne Rückfrage: zwei getrennte Zeilen, Texterkennung danach gleich.
                groupTitle(T("add.group.image"))
                    .padding(.top, 18)
                VStack(spacing: 0) {
                    Hairline()
                    wayRow(symbol: "camera", title: T("add.photo"),
                           detail: core.purchases.hasAccess ? nil : T("add.onlyPlus")) {
                        startPhoto()
                    }
                    Hairline()
                    wayRow(symbol: "photo", title: T("add.screenshot"),
                           detail: core.purchases.hasAccess ? nil : T("add.onlyPlus")) {
                        startScreenshot()
                    }
                }

                groupTitle(T("add.group.words"))
                    .padding(.top, 18)
                VStack(spacing: 0) {
                    Hairline()
                    wayRow(symbol: "text.alignleft", title: T("add.text"),
                           detail: core.purchases.hasAccess ? nil : T("add.oneImport")) {
                        startImport(.text)
                    }
                    Hairline()
                    wayRow(symbol: "pencil", title: T("add.manual"), detail: T("add.manual.sub")) {
                        startManual()
                    }
                }

                Text(T("add.fast"))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    /// Geteilt, aber noch nicht gelesen: antippen liest noch einmal, der Papierkorb löscht.
    private var waitingBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            groupTitle(T("add.shared.title"))
                .padding(.top, 18)
            VStack(spacing: 0) {
                ForEach(waiting) { item in
                    let name = Importer.label(item)
                    Hairline()
                    HStack(spacing: 4) {
                        wayRow(symbol: item.link == nil ? "text.alignleft" : "link", title: name, detail: nil) {
                            guard allowImport() else { return }
                            nav.sharedItem = item
                        }
                        Button {
                            Haptics.tap()
                            SharedInbox().remove(item.id)
                            waiting = SharedInbox().waiting
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(Palette.sub)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(flow.busy)
                        .accessibilityLabel(T("common.delete") + ": " + name)
                    }
                }
            }
        }
    }

    private func groupTitle(_ text: String) -> some View {
        Text(text)
            .font(Typo.section())
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// Erkannter Link als ruhige Fläche (ohne ihn vorab zu lesen); ohne Link „Link einfügen“ an derselben Stelle.
    /// Direkt darunter die freien Importe dieser Woche.
    private var linkBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            if clipboardHasLink {
                Text(T("add.link.ready"))
                    .font(Typo.section())
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                // Einfügen und Lesen in einem Tipp (wie die Link-Karte auf Start; iOS fragt beim ersten Mal, ob eingefügt werden darf).
                Button {
                    guard !flow.busy else { return }
                    Haptics.tap()
                    readClipboardAndImport()
                } label: {
                    Text(T("add.link.read"))
                }
                .buttonStyle(FilledButtonStyle())
                .disabled(flow.busy)
                .padding(.top, 4)
            } else {
                Text(T("add.group.web"))
                    .font(Typo.section())
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(T("add.link.sub"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    guard !flow.busy else { return }
                    Haptics.tap()
                    startImport(.link)
                } label: {
                    Text(T("add.link"))
                }
                .buttonStyle(FilledButtonStyle())
                .disabled(flow.busy)
                .padding(.top, 4)
            }
            if !core.purchases.hasAccess { quotaLine }
            if clipboardHasLink {
                Button {
                    guard !flow.busy else { return }
                    Haptics.tap()
                    startImport(.link)
                } label: {
                    Text(T("add.link.other"))
                        .font(Typo.bodyBold())
                        .foregroundStyle(Palette.ink)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(flow.busy)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Einfügen-Knopf von iOS: fügt den kopierten Link ein und holt das Rezept sofort.
    private var pasteAndReadButton: some View {
        PasteButton(payloadType: String.self) { strings in
            let text = strings.first ?? ""
            Task { @MainActor in
                pasteAndImport(text)
            }
        }
        .buttonBorderShape(.capsule)
        .labelStyle(.titleAndIcon)
        .controlSize(.large)
        .tint(Palette.primary)
        .disabled(flow.busy)
        .accessibilityHint(T("add.link.paste.hint"))
    }

    /// Zeile mit Symbol, Titel, Hinweis rechts („nur mit Plus“) und Pfeil.
    private func wayRow(symbol: String, title: String, detail: String?, action: @escaping () -> Void) -> some View {
        Button {
            guard !flow.busy else { return }
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: typeSize.isAccessibilitySize ? 10 : 14) {
                Image(systemName: symbol)
                    .font(.system(.title3, design: .default, weight: .regular))
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .foregroundStyle(Palette.ink)
                    .frame(minWidth: 28)
                Adaptive(spacing: 4) {
                    Text(title)
                        .font(Typo.body())
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
                    if let detail {
                        Text(detail)
                            .font(Typo.small())
                            .foregroundStyle(Palette.sub)
                            .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Palette.sub)
            }
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(flow.busy)
    }

    /// Freie Importe dieser Woche: fünf feine Striche und ein Satz. Dunkel ist, was noch frei ist.
    private var quotaLine: some View {
        let free = ImportAllowance.freePerWeek
        let remaining = ImportAllowance.remaining()
        return HStack(alignment: .top, spacing: 12) {
            HStack(spacing: 3) {
                ForEach(0..<free, id: \.self) { i in
                    Capsule()
                        .fill(i < remaining ? Palette.ink : Palette.line2)
                        .frame(width: 13, height: 5)
                }
            }
            .padding(.top, 7)
            Text(Self.freeUntilText(remaining))
                .font(Typo.small())
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("add.remaining", remaining, free))
    }

    /// „Bis Sonntag lesen Sie noch 3 Rezepte gratis ein, …“: letzter Tag der laufenden Kalenderwoche (wie `ImportAllowance` zählt).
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
            Image(systemName: "exclamationmark.circle")
            Text(text)
                .font(Typo.body())
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Palette.error)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .softFill(Palette.soft)
        .accessibilityElement(children: .combine)
    }

    /// Fehlermeldung; wurde dabei etwas gelesen (Titel, Text), führt „Trotzdem prüfen“ damit in die Prüfansicht.
    @ViewBuilder
    private func errorBlock(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            errorBanner(text)
            if text == T("add.photo.denied") {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                } label: {
                    Text(T("add.photo.settings"))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SoftButtonStyle())
            }
            if flow.partial != nil {
                Text(T("add.partial.text"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    reviewPartial()
                } label: {
                    Text(T("add.partial.review"))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SoftButtonStyle())
                .disabled(flow.busy)
            }
        }
    }

    /// Geteiltes, das noch wartet: sagen, wo es bleibt, und das Verwerfen anbieten.
    @ViewBuilder
    private var sharedBlock: some View {
        if flow.sharedID != nil, flow.sharedWaits, !flow.busy {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("add.shared.stays", T("add.sheet.title")))
                    .font(Typo.note())
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    Haptics.tap()
                    flow.discardShared()
                } label: {
                    Text(T("common.discard"))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SoftButtonStyle())
            }
        }
    }

    private var busyOverlay: some View {
        ZStack {
            Palette.bg.opacity(0.92).ignoresSafeArea()
            VStack(spacing: 14) {
                VStack(spacing: 14) {
                    ProgressView().tint(Palette.ink)
                    Text(T("add.reading"))
                        .font(Typo.section())
                        .foregroundStyle(Palette.ink)
                }
                .accessibilityElement(children: .combine)
                // Eine Seite, die nicht antwortet, hält das Blatt bis zu 45 Sekunden fest.
                if let running = flow.importTask {
                    Button {
                        Haptics.tap()
                        running.cancel()
                    } label: {
                        Text(T("common.cancel"))
                            .font(Typo.bodyBold())
                            .foregroundStyle(Palette.ink)
                            .frame(minWidth: 88, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: Link einfügen

    private var linkScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("add.link.help"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                pasteAndReadButton
                TextField(T("add.link.placeholder"), text: $flow.linkText, axis: .vertical)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($fieldFocused)
                    .lineLimit(1...4)
                    .font(Typo.body())
                    .inputField(padding: 14)
                if let error = flow.error { errorBlock(error) }
                sharedBlock
                Button {
                    startLinkImport()
                } label: {
                    Text(T("add.link.go"))
                }
                .buttonStyle(FilledButtonStyle())
                .disabled(flow.busy || flow.linkText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(20)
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
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
            TextEditor(text: $flow.pasteText)
                .focused($fieldFocused)
                .scrollContentBackground(.hidden)
                .font(Typo.body())
                .inputField(padding: 8)
            if let error = flow.error { errorBlock(error) }
            sharedBlock
            Button {
                importText()
            } label: {
                Text(T("add.text.go"))
            }
            .buttonStyle(FilledButtonStyle())
            .disabled(flow.busy || flow.pasteText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(20)
        .navigationTitle(T("add.text"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { backButton }
    }

    @ToolbarContentBuilder
    private var backButton: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button {
                // Was jetzt kommt, gehört nicht mehr zum geteilten Eintrag; ungelesen bleibt er liegen.
                flow.leaveShared()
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

    /// Erst jetzt (nach dem Tipp auf den Link-Karte) wird die Zwischenablage gelesen.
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
        startLinkImport()
    }

    /// Aus dem Teilen-Menü: denselben Weg gehen wie ein eingefügter Link oder Text, mit derselben Gratis-Grenze.
    private func readShared() {
        guard let item = nav.sharedItem else { return }
        nav.sharedItem = nil
        // Läuft hier schon etwas anderes, bleibt der Eintrag liegen und kommt danach dran.
        guard !flow.busy, flow.screen != .review, !showScanner, !showPicker else { return }
        let shared = Importer.shared(item)
        flow.openShared(item, as: shared)
        guard core.purchases.hasAccess || ImportAllowance.remaining() > 0 else {
            // Nicht ungefragt die Bezahlseite öffnen: Der Link steht im Feld, der Eintrag wartet auf den nächsten freien Import.
            SharedInbox().markShown(item.id)
            flow.error = Self.freeUntilText(0)
            flow.queuePaused = true
            return
        }
        switch shared {
        case .link: startLinkImport()
        case .text: importText()
        }
    }

    /// Das Gelesene eines gescheiterten Imports in die Prüfansicht übernehmen.
    private func reviewPartial() {
        guard var draft = flow.partial, !flow.busy else { return }
        if draft.title.trimmingCharacters(in: .whitespaces).isEmpty { draft.title = T("draft.untitled") }
        flow.draft = draft
        flow.books = []
        flow.partial = nil
        flow.error = nil
        flow.countsAsImport = false
        flow.duplicateTitle = duplicate(of: draft)
        flow.screen = .review
        Haptics.tap()
    }

    /// Hat der Nutzer (oder die Bildschirmzeit) die Kamera für die App gesperrt?
    private static var cameraDenied: Bool {
        [.denied, .restricted].contains(AVCaptureDevice.authorizationStatus(for: .video))
    }

    private func startPhoto() {
        guard core.purchases.hasAccess else { nav.presentPaywall(core); return }
        guard VNDocumentCameraViewController.isSupported else {
            flow.error = T("add.photo.unsupported")
            flow.partial = nil
            return
        }
        guard !Self.cameraDenied else {
            flow.error = T("add.photo.denied")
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
        flow.partial = nil
        flow.countsAsImport = false
        flow.duplicateTitle = nil
        flow.screen = .review
    }

    /// Titel des Rezepts, das schon mit demselben Link gespeichert ist.
    private func duplicate(of draft: RecipeDraft) -> String? {
        guard let link = draft.sourceURL else { return nil }
        return allRecipes.first { recipe in recipe.sourceURL.map { Importer.samePage($0, link) } ?? false }?.title
    }

    private func startLinkImport() {
        startImport { await importLink() }
    }

    /// Jedes Einlesen läuft als Aufgabe, die sich abbrechen lässt.
    private func startImport(_ work: @escaping @MainActor () async -> Void) {
        guard !flow.busy, flow.importTask == nil else { return }
        flow.importTask = Task { @MainActor in
            await work()
            flow.importTask = nil
        }
    }

    private func importLink() async {
        guard !flow.busy, allowImport() else { return }
        flow.releaseShared(ifChanged: flow.linkText)
        fieldFocused = false
        flow.busy = true
        flow.error = nil
        flow.partial = nil
        let outcome = await Importer.readLink(flow.linkText)
        flow.busy = false
        guard !Task.isCancelled else {
            flow.importCancelled()
            return
        }
        handle(outcome.result, partial: outcome.partial)
    }

    private func importText() {
        guard !flow.busy, allowImport() else { return }
        flow.releaseShared(ifChanged: flow.pasteText)
        fieldFocused = false
        let draft = RecipeReader.parseText(flow.pasteText)
        if draft.ingredients.isEmpty && draft.steps.isEmpty {
            flow.error = T("add.text.empty")
            flow.partial = nil
            flow.sharedWaits = false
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
        guard !Task.isCancelled else {
            flow.importCancelled()
            return
        }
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
        guard !Task.isCancelled else {
            flow.importCancelled()
            return
        }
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
            flow.countsAsImport = true
            flow.sharedWaits = false
            flow.queuePaused = false
            flow.duplicateTitle = duplicate(of: draft)
            flow.screen = .review
            Haptics.success()
        case .failure(let failure):
            flow.importFailed(failure, partial: partial)
            Haptics.warning()
        }
    }

    private func cancelDraft() {
        flow.reset()
        flow.finishShared()
    }

    private func save() {
        guard !flow.busy else { return }
        let draft = flow.draft
        guard !draft.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        flow.busy = true
        let wasFirst = allRecipes.isEmpty
        let recipe = SavedRecipe(draft: draft, cookbookIDs: Array(flow.books), id: flow.draftID)
        recipe.apply(draft)
        context.insert(recipe)
        do {
            try context.save()
        } catch {
            // Entwurf bleibt offen, nichts geht verloren.
            context.delete(recipe)
            flow.busy = false
            saveFailed = true
            return
        }
        if flow.countsAsImport { ImportAllowance.record() }
        core.notePositiveMoment()
        Haptics.success()
        flow.reset()
        flow.finishShared()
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
        let nav = nav
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            nav.presentPaywall(core)
        }
    }
}

/// Kamera von Apple für Dokumente (Kochbuch-Seiten, auch mehrere). Texterkennung danach auf dem iPhone.
struct DocumentScanner: UIViewControllerRepresentable {
    var onFinish: ([UIImage]) -> Void
    var onCancel: () -> Void
    /// Die Kamera ist abgebrochen (Fehler von iOS), nicht der Nutzer.
    var onFail: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish, onCancel: onCancel, onFail: onFail) }

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let controller = VNDocumentCameraViewController()
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}

    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let onFinish: ([UIImage]) -> Void
        let onCancel: () -> Void
        let onFail: () -> Void
        private var done = false

        init(onFinish: @escaping ([UIImage]) -> Void, onCancel: @escaping () -> Void, onFail: @escaping () -> Void) {
            self.onFinish = onFinish
            self.onCancel = onCancel
            self.onFail = onFail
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
            onFail()
        }
    }
}
