import SwiftUI
import PhotosUI
import PhotoCore

/// Ich: oben die Fotos, darunter Name und Text wie an einem Plan, dann offene Zeilen.
/// Name, Stadt, Absicht und Sätze ändert man auf einer Seite („Bearbeiten“). Sprache, Aussehen und Pause stehen in den Einstellungen.
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav

    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var showIntro = false
    /// Auf der Erklär-Seite wurde „Selfie aufnehmen“ getippt: nach dem Schließen geht es weiter.
    @State private var introDone = false
    @State private var showSelfie = false
    @State private var selfie: UIImage?
    /// Bilder, für die noch die Zustimmung fehlt.
    @State private var asking: CheckJob?
    /// Zugestimmt: Die Prüfung beginnt, sobald die Zustimmungs-Seite zu ist.
    @State private var agreed: CheckJob?
    @State private var job: CheckJob?
    @State private var pendingSelfie = false
    @State private var showPaywall = false
    @State private var showPreview = false
    /// „Bearbeiten“ offen, und warum: selbst getippt oder weil für die Foto-Prüfung noch etwas fehlt.
    private enum EditReason: Identifiable {
        case own, check
        var id: Self { self }
    }
    @State private var editing: EditReason?
    @State private var message: String?
    /// Zuletzt gelöschtes Foto: liegt bis zum Verlassen der Seite im Arbeitsspeicher und lässt sich zurückholen.
    @State private var removed: (photo: MyProfile.RemovedPhoto, data: Data)?

    private var me: MyProfile { dating.me }
    private var plus: Bool { core.purchases.hasAccess }

    var body: some View {
        @Bindable var nav = nav
        NavigationStack(path: $nav.mePath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(text: T("me.edit.title")) {
                        RoundButton(symbol: "pencil", label: T("me.edit")) { editing = .own }
                    }
                    SaveNotice()
                    ProfilePhotos(pickerItems: $pickerItems, onFirst: movePhoto, onDelete: deletePhoto).padding(.top, 14)
                    if removed != nil { removedPhotoRow }
                    missingHints
                    MyText(profile: me).padding(.top, 22)
                    if let message { Txt(message, .note, Palette.warn, weight: .medium).padding(.top, 14) }
                    rows.padding(.top, 16)
                }
                .padding(.horizontal, Palette.margin)
                .padding(.bottom, 24)
            }
            .scrollForScreenshots()
            .clearStatusBar()
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: AppNav.MeRoute.self) { route in
                switch route {
                case .settings: SettingsView()
                case .blocked: BlockedView()
                case .datasheet: DataSheetView()
                case .consent: PhotoConsentView()
                case .cancel: CancelView()
                }
            }
        }
        .tint(Palette.ink)
        .onAppear(perform: load)
        .onDisappear { removed = nil }
        .onChange(of: pickerItems) { _, items in addPhotos(items) }
        .sheet(item: $editing) { reason in
            // Nur die Felder der Seite übernehmen: Fotos können währenddessen fertig geladen sein.
            ProfileEditView(profile: dating.me, hint: reason == .check ? T("edit.needed.check") : nil) { dating.saveBasics($0) }
        }
        .sheet(isPresented: $showPreview) { ProfilePreview(profile: dating.me) }
        .modifier(CheckFlow(showIntro: $showIntro, showSelfie: $showSelfie, asking: $asking, job: $job, isDemo: core.analysis.isDemo,
                            onIntroDone: { introDone = true; showIntro = false }, afterIntro: continueAfterIntro,
                            onSelfie: { selfie = $0 ?? selfie; showSelfie = false }, afterSelfie: startVerifyIfReady,
                            onAgree: { agreed = asking; asking = nil }, afterConsent: startAgreed) { job in checkPage(job) })
        .onChange(of: job == nil) { _, closed in
            // „Neues Selfie“ im Ergebnis: erst schließen, dann die Kamera öffnen.
            if closed && pendingSelfie {
                pendingSelfie = false
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    showSelfie = true
                }
            }
        }
        .paywallCover($showPaywall)
    }

    // MARK: Inhalt

    /// Was außer Fotos noch fehlt (Vorname, Geburtsdatum, Sätze, Absicht). Fehlende Fotos stehen groß unter den Kreisen.
    @ViewBuilder
    private var missingHints: some View {
        let missing = me.missing(now: nav.now).filter { $0 != "profile.missing.photos" }
        if !missing.isEmpty {
            Button { editing = .own } label: {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(missing, id: \.self) { key in ListRow(title: T(key), color: Palette.accent) }
                }
            }
            .buttonStyle(.plain)
            .padding(.top, 14)
        }
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            row(T("me.preview"), icon: "eye") { showPreview = true }.accessibilityIdentifier("profilePreview")
            verifyRow
            adviceRow
            if !plus {
                row(T("paywall.headline", T("app.name")), value: AppRecipe.sellsPlus ? nil : T("plus.later"), icon: "plus.circle") { showPaywall = true }
            }
            row(T("me.settings"), icon: "gearshape") { nav.mePath.append(.settings) }
        }
    }

    private func row(_ title: String, value: String? = nil, detail: String? = nil, icon: String,
                     action: @escaping () -> Void) -> some View {
        Button(action: action) { ListRow(title: title, value: value, detail: detail, icon: icon) }.buttonStyle(.plain)
    }

    /// Echtheits-Prüfung: rechts „ab 1 Foto“ oder „echt“, darunter nur dann etwas, wenn es einen Stand gibt.
    private var verifyRow: some View {
        let valid = me.isVerified(at: nav.now)
        let value = me.photoFiles.isEmpty ? T("verify.fromOne") : valid ? T("verified.short") : nil
        return row(T("verify.title"), value: value, detail: verifyDetail, icon: "checkmark.shield", action: startVerify)
            .accessibilityHint(valid ? T("me.verify.again") : "")
    }

    private var verifyDetail: String? {
        guard let check = me.verification, !check.isDemo else { return nil }
        switch check.standing(at: nav.now, photoFiles: me.photoFiles) {
        case .valid: return T("verified.short.date", check.checkedAt.dayMonth) + ", " + T("me.verified.until", check.validUntil.numericDay)
            + (check.uncomparedNote(photoFiles: me.photoFiles).map { "\n" + $0 } ?? "")
        case .moveToFront(let number): return T("verify.first.body", number)
        case .notConfirmed: return T("me.verify.not")
        case .outdated: return T("me.verify.renew")
        }
    }

    /// Foto-Rat: rechts, was in diesem Monat noch frei ist, darunter der erste gespeicherte Rat.
    private var adviceRow: some View {
        let left = Quota.adviceLeft(used: dating.adviceUses, now: nav.now, plus: plus)
        if core.analysis.isDemo {
            // Vor dem Tipp sagen, dass es nur ein Beispiel mit Musterfotos gibt.
            return row(T("advice.title"), value: T("common.sample"), detail: T("advice.demo"), icon: "camera") { startAdvice(left: left) }
        }
        var detail: String?
        if let first = me.advice.first(where: { $0.kind != "ok" }), let index = me.photoFiles.firstIndex(of: first.photoFile) {
            detail = T("advice.box.title", index + 1) + " " + first.advice + " " + first.because
        }
        return row(T("advice.title"), value: left.map { T("advice.leftInMonth", $0, nav.now.monthLong) }, detail: detail, icon: "camera") {
            startAdvice(left: left)
        }
    }

    // MARK: Abläufe

    private func load() {
        // Bildschirmfotos (`-shotScan YES`): Beispiel-Ergebnis der Echtheits-Prüfung, mit `-shotConsent YES` die Zustimmung davor.
        if core.wantsImmediateScan {
            core.wantsImmediateScan = false
            #if DEBUG
            // Gezeichnete Bilder statt Fotos: So bleibt erkennbar, dass hier niemand Echtes geprüft wird.
            let example = SampleContent.checkJob(.verify)
            if UserDefaults.standard.bool(forKey: "shotConsent") { asking = example } else { job = example }
            #endif
        }
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotEdit") { editing = .own }
        if UserDefaults.standard.bool(forKey: "shotPreview") { showPreview = true }
        if UserDefaults.standard.bool(forKey: "shotVerifyIntro") { showIntro = true }
        // `-shotDeletedPhoto YES`: Zeile „Foto gelöscht, Rückgängig“.
        if UserDefaults.standard.bool(forKey: "shotDeletedPhoto"), let file = dating.me.photoFiles.last { deletePhoto(file) }
        #endif
    }

    private func addPhotos(_ items: [PhotosPickerItem]) {
        guard !items.isEmpty else { return }
        Task { @MainActor in
            var names: [String] = []
            for item in items {
                if let data = try? await item.loadTransferable(type: Data.self), let name = PhotoStore.save(data) { names.append(name) }
            }
            // Erst jetzt lesen: Während des Ladens kann der Steckbrief geändert worden sein.
            var profile = dating.me
            // Neue Fotos belegen den Platz: Danach gibt es nichts mehr zurückzuholen.
            removed = nil
            let room = max(0, MyProfile.maxPhotos - profile.photoFiles.count)
            profile.photoFiles += names.prefix(room)
            names.dropFirst(room).forEach(PhotoStore.delete)
            message = names.count < items.count ? T("me.photo.failed") : nil
            pickerItems = []
            dating.saveProfile(profile)
        }
    }

    private var removedPhotoRow: some View {
        VStack(alignment: .leading, spacing: 0) {
            Txt(T("me.photo.removed"), .note, Palette.sub)
            LinkButton(T("undo"), action: undoDeletePhoto).accessibilityIdentifier("undoPhoto")
        }
        .padding(.top, 14)
    }

    private func deletePhoto(_ name: String) {
        var profile = dating.me
        let data = PhotoStore.data(name)
        let photo = profile.removePhoto(name)
        PhotoStore.delete(name)
        dating.saveProfile(profile)
        if let photo, let data { removed = (photo, data) } else { removed = nil }
    }

    private func undoDeletePhoto() {
        guard let last = removed else { return }
        var profile = dating.me
        guard profile.restorePhoto(last.photo) else {
            removed = nil
            return
        }
        guard PhotoStore.restore(last.data, as: last.photo.file) else {
            message = T("me.photo.failed")
            return
        }
        dating.saveProfile(profile)
        removed = nil
        Haptics.tick()
    }

    private func movePhoto(_ name: String) {
        var profile = dating.me
        guard let i = profile.photoFiles.firstIndex(of: name) else { return }
        profile.photoFiles.remove(at: i)
        profile.photoFiles.insert(name, at: 0)
        dating.saveProfile(profile)
    }

    /// Vor Echtheits-Prüfung und Foto-Rat dieselbe Bedingung wie vor einem Plan: genaues Geburtsdatum, heute 18. Sonst öffnet sich
    /// „Bearbeiten“, und kein Foto wird vorbereitet.
    private func mayCheck() -> Bool {
        if me.isReady(now: nav.now) { return true }
        editing = .check
        return false
    }

    private func startVerify() {
        message = nil
        guard mayCheck() else { return }
        guard !me.photoFiles.isEmpty else {
            message = T("me.verify.needPhoto")
            return
        }
        selfie = nil
        introDone = false
        showIntro = true
    }

    private func continueAfterIntro() {
        guard introDone else { return }
        introDone = false
        if core.analysis.isDemo {
            begin(SampleContent.checkJob(.verify))
        } else {
            showSelfie = true
        }
    }

    /// Fotos und Dateinamen immer paarweise, damit eine fehlende Datei die Zuordnung nicht verschiebt.
    private func loadPhotos(limit: Int) -> [(file: String, image: UIImage)] {
        Array(me.photoFiles.compactMap { file in PhotoStore.load(file).map { (file: file, image: $0) } }.prefix(limit))
    }

    private func startVerifyIfReady() {
        guard let selfie else { return }
        self.selfie = nil
        let set = loadPhotos(limit: 3)
        guard !set.isEmpty else {
            message = T("me.verify.needPhoto")
            return
        }
        begin(CheckJob(mode: .verify, selfie: selfie, photos: set.map(\.image), photoFiles: set.map(\.file), profilePhotos: me.photoFiles))
    }

    private func startAdvice(left: Int?) {
        message = nil
        guard mayCheck() else { return }
        if core.analysis.isDemo {
            begin(SampleContent.checkJob(.advice))
            return
        }
        let set = loadPhotos(limit: 4)
        guard !set.isEmpty else {
            message = T("advice.needPhoto")
            return
        }
        if let left, left == 0 {
            // Solange Plus nicht verkauft wird, führt der Tipp nicht auf eine Seite, auf der es nichts zu kaufen gibt.
            if AppRecipe.sellsPlus { showPaywall = true } else { message = T("advice.nextMonth") }
            return
        }
        begin(CheckJob(mode: .advice, photos: set.map(\.image), photoFiles: set.map(\.file)))
    }

    /// Ohne Zustimmung verlässt kein Bild das iPhone: Erst fragt die App mit genau diesen Bildern. Die Beispiel-Prüfung sendet nichts.
    private func begin(_ wanted: CheckJob) {
        guard let next = wanted.allowed(for: me, now: nav.now) else {
            editing = .check
            return
        }
        if core.analysis.isDemo || core.hasAIConsent { job = next } else { asking = next }
    }

    private func startAgreed() {
        guard let next = agreed else { return }
        agreed = nil
        job = next
    }

    @ViewBuilder
    private func checkPage(_ job: CheckJob) -> some View {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotNotConfirmed") {
            // Wie ein echtes Ergebnis gezeigt, aber nie gespeichert.
            CheckResultView(job: job, output: DemoCheck.notConfirmed, isDemo: false, belongsToJob: true, onResult: { _ in },
                            onNewSelfie: newSelfie, onRestart: {}, onClose: { self.job = nil })
        } else {
            checkedPage(job)
        }
        #else
        checkedPage(job)
        #endif
    }

    @ViewBuilder
    private func checkedPage(_ job: CheckJob) -> some View {
        if core.analysis.isDemo {
            // Foto-KI noch nicht verbunden: gleich das Beispiel zeigen, ohne eine Prüfung vorzuspielen.
            result(job, output: DemoCheck.output, isDemo: true, belongs: true)
        } else {
            CheckRun(job: job, onNewSelfie: newSelfie, onClose: { self.job = nil }) { output, isDemo, belongs, restart in
                result(job, output: output, isDemo: isDemo, belongs: belongs, onRestart: restart)
            }
            .environment(core)
        }
    }

    /// Erst schließen, dann öffnet sich die eigene Selfie-Kamera.
    private func newSelfie() {
        job = nil
        pendingSelfie = true
    }

    private func result(_ job: CheckJob, output: CheckOutput, isDemo: Bool, belongs: Bool, onRestart: @escaping () -> Void = {}) -> CheckResultView {
        CheckResultView(job: job, output: output, isDemo: isDemo, belongsToJob: belongs, onResult: { output in
            save(output, demo: isDemo, job: job)
        }, onNewSelfie: newSelfie, onRestart: onRestart, onClose: { self.job = nil })
    }

    /// Ein Beispiel-Ergebnis ändert nichts: kein Zeichen „echt“, kein Rat am Foto, kein verbrauchter Foto-Rat.
    private func save(_ output: CheckOutput, demo: Bool, job: CheckJob) {
        guard !demo else { return }
        dating.record(output, mode: job.mode, checked: job.photoFiles, now: .now)
    }
}

/// Die Seiten der Foto-Prüfung nacheinander: Erklärung, Selfie, Zustimmung, Ergebnis. Jede öffnet sich erst, wenn die vorige zu ist.
private struct CheckFlow<Page: View>: ViewModifier {
    @Environment(CoreServices.self) private var core
    @Binding var showIntro: Bool
    @Binding var showSelfie: Bool
    @Binding var asking: CheckJob?
    @Binding var job: CheckJob?
    let isDemo: Bool
    let onIntroDone: () -> Void
    let afterIntro: () -> Void
    let onSelfie: (UIImage?) -> Void
    let afterSelfie: () -> Void
    let onAgree: () -> Void
    let afterConsent: () -> Void
    @ViewBuilder let page: (CheckJob) -> Page

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: $showIntro, onDismiss: afterIntro) {
                VerifyIntroView(isDemo: isDemo, onStart: onIntroDone)
            }
            .fullScreenCover(isPresented: $showSelfie, onDismiss: afterSelfie) {
                SelfiePicker(onImage: onSelfie).ignoresSafeArea()
            }
            .fullScreenCover(item: $asking, onDismiss: afterConsent) { waiting in
                CheckConsentView(job: waiting, onAgree: onAgree) { asking = nil }.environment(core)
            }
            .fullScreenCover(item: $job) { job in page(job) }
    }
}

/// Solange Fotos fehlen: die zwei großen Kreise der App, leer gestrichelt, mit dem Hinweis, welches Foto dort gut steht. Danach alle
/// Fotos (bis sechs) gleich groß in Dreierreihen, am Ende gestrichelt der Platz für das nächste. Ein Tipp auf ein Foto öffnet „Als erstes Foto“ und „Foto löschen“.
private struct ProfilePhotos: View {
    @Environment(ActiveDatingService.self) private var dating
    @Binding var pickerItems: [PhotosPickerItem]
    let onFirst: (String) -> Void
    let onDelete: (String) -> Void
    private let size: CGFloat = 148
    private static let gap: CGFloat = 12
    /// Drei gleiche Kreise füllen die Seitenbreite.
    private var tile: CGFloat { ((Typo.screenWidth - 2 * Palette.margin - 2 * Self.gap) / 3).rounded(.down) }

    var body: some View {
        let files = dating.me.photoFiles
        VStack(spacing: 0) {
            if files.count >= MyProfile.minPhotos {
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(tile), spacing: Self.gap), count: 3), alignment: .leading, spacing: Self.gap) {
                    ForEach(files, id: \.self) { file in photo(file, files: files, size: tile) }
                    if files.count < MyProfile.maxPhotos { picker(files) { dashed(tile) { plusSign } } }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: -24) {
                    slot(files, 0, label: T("me.photo.face")).zIndex(1)
                    slot(files, 1, label: T("me.photo.out"))
                }
                .frame(maxWidth: .infinity)
            }
            if dating.me.missingPhotos > 0 {
                Txt(P("me.photos.missing", dating.me.missingPhotos), .heading)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 16)
                    .accessibilityAddTraits(.isHeader)
            }
        }
    }

    @ViewBuilder
    private func slot(_ files: [String], _ index: Int, label: String) -> some View {
        Group {
            if files.indices.contains(index) {
                photo(files[index], files: files, size: size)
            } else {
                picker(files) {
                    dashed(size) {
                        VStack(spacing: 5) {
                            plusSign
                            Txt(label, .chip, Palette.accent, weight: .semibold, inset: Typo.screenWidth - 112)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.horizontal, 14)
                    }
                }
                .accessibilityLabel(T("me.photo.add") + ", " + label)
            }
        }
        .padding(5)
        .background(Palette.paper, in: Circle())
    }

    private var plusSign: some View {
        Image(systemName: "plus").font(.system(size: 20, weight: .medium)).foregroundStyle(Palette.accent)
    }

    private func dashed<Inner: View>(_ size: CGFloat, @ViewBuilder _ inner: () -> Inner) -> some View {
        ZStack {
            Circle().strokeBorder(Palette.accent, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [6, 5]))
            inner()
        }
        .frame(width: size, height: size)
        .contentShape(Circle())
    }

    private func picker<Tile: View>(_ files: [String], @ViewBuilder _ tile: () -> Tile) -> some View {
        PhotosPicker(selection: $pickerItems, maxSelectionCount: max(1, MyProfile.maxPhotos - files.count), matching: .images) { tile() }
            .buttonStyle(.plain)
            .accessibilityLabel(T("me.photo.add"))
    }

    private func photo(_ file: String, files: [String], size: CGFloat) -> some View {
        let index = files.firstIndex(of: file) ?? 0
        let advised = dating.me.advice.contains { $0.photoFile == file && $0.kind != "ok" }
        return Menu {
            if index > 0 {
                Button(T("me.photo.first"), systemImage: "star") { onFirst(file) }
            }
            Button(T("me.photo.delete"), systemImage: "trash", role: .destructive) { onDelete(file) }
        } label: {
            Group {
                if let image = PhotoStore.load(file) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Image(systemName: "photo").font(.system(size: 24)).foregroundStyle(Palette.sub)
                        .frame(width: size, height: size)
                        .background(Palette.card)
                }
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
            // Feiner Rand: Auch ein Foto mit weißem Grund bleibt ein ganzer Kreis.
            .overlay { Circle().strokeBorder(Palette.line, lineWidth: 1) }
            .overlay(alignment: .bottom) {
                if advised { adviceMark.offset(y: 6) }
            }
            .contentShape(Circle())
        }
        .accessibilityLabel(T("me.photo.a11y", index + 1) + (advised ? ", " + T("me.photo.advice") : ""))
    }

    private var adviceMark: some View {
        Text(T("me.photo.advice")).font(Typo.inter(12, .semibold)).foregroundStyle(Palette.onAccent)
            .padding(.horizontal, 9)
            .padding(.vertical, 3)
            .background(Palette.accent, in: Capsule())
    }
}

/// Steckbrief bearbeiten: Vorname, Geburtsdatum (ab 18), Beruf, Stadt, Absicht und die drei Sätze. Erst „Sichern“ übernimmt alles.
struct ProfileEditView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var profile: MyProfile
    /// Gesetzt, wenn Vorname und Geburtsdatum gerade gebraucht werden (Plan veröffentlichen, Anfrage senden).
    private let hint: String?
    /// Für Plan und Anfrage muss auch gewählt sein, was man sucht.
    private let needsIntent: Bool
    private let onSave: (MyProfile) -> Void
    private let original: MyProfile
    /// Startwert, den die App nach „Geburtsdatum wählen“ gezeigt hat.
    @State private var suggested: Date?
    @State private var error: String?
    /// In dieser Sitzung schon bestätigt: Fehlt noch der Vorname, wird nicht ein zweites Mal gefragt.
    @State private var confirmedBirth: Date?
    /// Rückfrage zum Geburtsdatum.
    @State private var question: String?
    /// Vorname, nach dem gerade gefragt wird, weil dahinter ein Nachname stehen könnte.
    @State private var askingName: String?
    /// Rückfrage vor dem Schließen, wenn etwas geändert wurde.
    @State private var askingDiscard = false

    init(profile: MyProfile, hint: String? = nil, needsIntent: Bool = false, onSave: @escaping (MyProfile) -> Void) {
        _profile = State(initialValue: profile)
        original = profile
        self.hint = hint
        self.needsIntent = needsIntent
        self.onSave = onSave
    }

    /// Schon gesichertes Geburtsdatum: Danach wird nicht noch einmal gefragt.
    private var savedBirth: Date? { original.birthDate }

    var body: some View {
        VStack(spacing: 0) {
            SheetTop { if profile == original { dismiss() } else { askingDiscard = true } }.padding(.top, 8)
            FootPage {
                Txt(T("me.edit.title"), .title).padding(.top, 8).accessibilityAddTraits(.isHeader)
                if let hint { Txt(hint).padding(.top, 8) }
                section(T("edit.name"), note: T("edit.name.footer")) {
                    TextField(T("edit.name"), text: $profile.firstName, prompt: fieldPrompt(T("edit.name")))
                        .textContentType(.givenName)
                        .modifier(FieldBox())
                }
                section(T("edit.birth"), note: T("edit.birth.footer")) { birthField }
                section(T("edit.job")) {
                    TextField(T("edit.job"), text: $profile.job, prompt: fieldPrompt(T("edit.job.placeholder"))).modifier(FieldBox())
                }
                section(T("edit.city"), note: T("edit.city.footer")) {
                    ChipRow {
                        ForEach(Cities.all) { city in
                            Chip(title: city.name, selected: profile.cityID == city.id) { profile.cityID = city.id }
                        }
                    }
                }
                section(T("me.intent")) {
                    ChipRow {
                        ForEach(Intent.allCases) { intent in
                            Chip(title: T(intent.titleKey), selected: profile.intent == intent) { profile.intent = intent }
                        }
                    }
                    ForEach(Intent.allCases) { intent in
                        FootLine(text: T(intent.titleKey) + ": " + T(intent.subKey))
                    }
                }
                section(T("me.sentences")) {
                    ForEach(0..<3, id: \.self) { index in
                        let hint = T("me.sentence.placeholder.\(index + 1)")
                        TextField(hint, text: sentence(index), prompt: fieldPrompt(hint), axis: .vertical)
                            .lineLimit(1...4)
                            .modifier(FieldBox())
                    }
                }
            } foot: {
                if let error {
                    Txt(error, .note, Palette.warn, weight: .medium).frame(maxWidth: .infinity, alignment: .leading)
                }
                Pill(T("common.save")) { save() }.accessibilityIdentifier("saveProfile")
            }
        }
        .paperBackground()
        // Geändertes geht nicht durch versehentliches Wischen verloren.
        .interactiveDismissDisabled(profile != original)
        .confirmationDialog(T("edit.discard.title"), isPresented: $askingDiscard, titleVisibility: .visible) {
            Button(T("edit.discard"), role: .destructive) { dismiss() }
            Button(T("edit.keep"), role: .cancel) {}
        }
        .onChange(of: profile) { _, _ in error = nil }
        .alert(T("edit.birth"), isPresented: Binding(get: { question != nil }, set: { if !$0 { question = nil } })) {
            Button(T("edit.birth.askYes")) {
                confirmedBirth = profile.birthDate
                save(birthConfirmed: true)
            }
            Button(T("edit.birth.askNo"), role: .cancel) {}
        } message: {
            Text(question ?? "")
        }
        .alert(T("edit.name.ask.title"), isPresented: Binding(get: { askingName != nil }, set: { if !$0 { askingName = nil } })) {
            Button(T("edit.name.askYes")) { save(birthConfirmed: true, nameConfirmed: true) }
            Button(T("edit.name.askNo"), role: .cancel) {}
        } message: {
            Text(T("edit.name.ask", askingName ?? ""))
        }
    }

    private func section<Fields: View>(_ title: String, note: String? = nil, @ViewBuilder fields: () -> Fields) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Heading(title)
            fields()
            if let note { FootLine(text: note) }
        }
        .padding(.top, 26)
    }

    @ViewBuilder
    private var birthField: some View {
        if let birth = profile.birthDate {
            // Bis heute wählbar: Wer jünger ist, soll sein echtes Datum finden und bekommt beim Sichern die Auskunft.
            DatePicker(T("edit.birth"), selection: Binding(get: { birth }, set: { profile.birthDate = $0 }), in: ...Date.now,
                       displayedComponents: .date)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .environment(\.locale, AppLang.locale)
                .environment(\.calendar, TextLanguage.calendar)
                .frame(maxWidth: .infinity)
                .frame(height: 150)
                .clipped()
        } else {
            // Nichts vorbelegen: Ein nie gewähltes Datum darf nicht als Geburtsdatum gelten.
            Pill(T("edit.birth.choose"), .second) {
                let start = AgeRule.suggestedBirthDate(year: toldYear, now: .now)
                suggested = start
                profile.birthDate = start
            }
        }
    }

    private func sentence(_ index: Int) -> Binding<String> {
        Binding(
            get: { index < profile.sentences.count ? profile.sentences[index] : "" },
            set: { value in
                while profile.sentences.count < 3 { profile.sentences.append("") }
                profile.sentences[index] = String(value.replacingOccurrences(of: "\n", with: " ").prefix(120))
            }
        )
    }

    /// Geburtsjahr aus dem Fragebogen am Anfang.
    private var toldYear: Int? { OnboardingStore.load().int("birthYear") }

    /// Unter 18 wird nie gesichert; ein unberührter Startwert und ein anderes Jahr als am Anfang nur nach Rückfrage.
    private func birthAllowsSaving(confirmed: Bool) -> Bool {
        guard let birth = profile.birthDate else { return true }
        let known = confirmed || birth == savedBirth || birth == confirmedBirth
        switch AgeRule.check(birthDate: birth, untouched: birth == suggested, toldYear: toldYear, now: .now) {
        case .ok:
            return true
        case .minor:
            error = T("edit.birth.minor")
            return false
        case .confirmDate:
            if known { return true }
            question = T("edit.birth.ask", birth.numericDay)
            return false
        case .confirmYear(let told, _):
            if known { return true }
            // Als Text: Eine Zahl bekäme in manchen Sprachen einen Tausenderpunkt.
            question = T("edit.birth.askYear", String(told), birth.numericDay)
            return false
        }
    }

    private func save(birthConfirmed: Bool = false, nameConfirmed: Bool = false) {
        error = nil
        guard birthAllowsSaving(confirmed: birthConfirmed) else { return }
        var clean = profile
        clean.firstName = String(profile.firstName.trimmingCharacters(in: .whitespaces).prefix(30))
        clean.job = String(profile.job.trimmingCharacters(in: .whitespaces).prefix(40))
        clean.sentences = profile.sentences.map { $0.trimmingCharacters(in: .whitespaces) }
        if hint != nil, !(needsIntent ? clean.canMeet() : clean.isReady()) {
            error = hint
            return
        }
        // Der Steckbrief ist für andere gedacht, also keine Kontaktdaten und keine Beleidigungen.
        let texts = [clean.firstName, clean.job] + clean.sentences
        if let problem = texts.lazy.compactMap({ TextGuard.problem(in: $0) }).first {
            error = T(problem.messageKey)
            return
        }
        // Bevor andere ihn sehen: Steht im Feld für den Vornamen vielleicht auch ein Nachname?
        if !nameConfirmed, clean.firstName != original.firstName, NameGuard.mayHoldLastName(clean.firstName) {
            askingName = clean.firstName
            return
        }
        onSave(clean)
        dismiss()
    }
}

/// Name und Text in derselben Folge wie bei jeder Person an einem Plan.
private struct MyText: View {
    let profile: MyProfile

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Txt(profile.displayName, .heading).accessibilityAddTraits(.isHeader)
            if !profile.paragraph.isEmpty { Txt(profile.paragraph, .lead).padding(.top, 6) }
            Txt(profile.about, .note, Palette.sub).padding(.top, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// „So sehen andere Sie“: ehrliche Vorschau des Steckbriefs, wie er an einem Plan erscheint.
struct ProfilePreview: View {
    @Environment(\.dismiss) private var dismiss
    let profile: MyProfile

    var body: some View {
        VStack(spacing: 0) {
            SheetTop(title: T("me.preview")) { dismiss() }.padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let file = profile.photoFiles.first, let image = PhotoStore.load(file) {
                        Color.clear.frame(height: 320)
                            .overlay { Image(uiImage: image).resizable().scaledToFill() }
                            .clipShape(RoundedRectangle(cornerRadius: Palette.pictureRadius, style: .continuous))
                            .accessibilityHidden(true)
                    } else {
                        DuoCircles(left: .me, right: .nobody, state: .free, size: 128, spoken: false)
                    }
                    Txt(profile.displayName, .title).padding(.top, 20).accessibilityAddTraits(.isHeader)
                    Txt(profile.about, .note, Palette.sub).padding(.top, 3)
                    if let check = profile.verification, profile.isVerified() {
                        VerifiedMark(date: check.checkedAt).padding(.top, 8)
                        if let note = check.uncomparedNote(photoFiles: profile.photoFiles) { FootLine(text: note).padding(.top, 2) }
                    }
                    if !profile.paragraph.isEmpty { Txt(profile.paragraph).padding(.top, 14) }
                    FootLine(text: T("preview.note")).padding(.top, 26)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Palette.margin)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
        }
        .paperBackground()
    }
}
