import SwiftUI
import PhotosUI
import PhotoCore

/// Ich / Steckbrief (Platz 1 „Steckbrief mit Foto-Rat“, SOLL.md P5, P6, V4, P10): oben Name, Alter, Stadt, Absicht und die
/// drei Sätze groß wie in der Vorschau; darunter Fotos (2–6), Echtheit,
/// Foto-Rat, Einstellungen, Sprache, Plus und Pausieren als offene Zeilen.
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @AppStorage(AppLang.key) private var language = ""
    @Environment(\.dynamicTypeSize) private var typeSize

    @State private var draft = MyProfile()
    @State private var loaded = false
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var showIntro = false
    /// Auf der Erklär-Seite wurde „Selfie aufnehmen“ getippt: nach dem Schließen geht es weiter.
    @State private var introDone = false
    @State private var showSelfie = false
    @State private var job: CheckJob?
    @State private var pendingSelfie = false
    @State private var showPaywall = false
    @State private var showPreview = false
    @State private var showEdit = false
    @State private var message: String?
    @State private var editingSentences = false
    @State private var editingIntent = false

    private var plus: Bool { core.purchases.hasAccess }

    var body: some View {
        @Bindable var nav = nav
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    BrandBar {
                        Button(T("me.edit")) { showEdit = true }
                            .buttonStyle(.plain)
                            .font(Typo.text(15, .semibold, .subheadline))
                            .foregroundStyle(Palette.accent)
                            .frame(minHeight: 44)
                    }
                    previewHeading.padding(.top, 14)
                    nameLine.padding(.top, 6)
                    Text(infoLine).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)
                    missingHints
                    sentences.padding(.top, 16)
                    if let problem = sentenceProblem {
                        Text(T(problem.messageKey) + (editingSentences ? " " + T("me.sentences.unsaved") : "")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 8)
                    }
                    editLinks.padding(.top, 14)
                    if editingIntent {
                        intentPicker.padding(.top, 12)
                    }
                    Hair().padding(.top, 14)
                    photosSection.padding(.top, 16)
                    if let message {
                        Text(message).font(Typo.small).foregroundStyle(Palette.warn)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 8)
                    }
                    verifyRow.padding(.top, 10)
                    adviceRow
                    Button { nav.showSettings = true } label: {
                        row(T("me.settings"))
                    }
                    .buttonStyle(.plain)
                    languageRow
                    if !plus {
                        Button { showPaywall = true } label: {
                            row(T("me.plus"), accent: true)
                        }
                        .buttonStyle(.plain)
                    }
                    pauseRow
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .atBottomForScreenshots()
            .clearStatusBar()
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $nav.showSettings) { SettingsView() }
        }
        .onAppear(perform: load)
        .onChange(of: dating.me) { _, new in adopt(new) }
        .onChange(of: pickerItems) { _, items in addPhotos(items) }
        .sheet(isPresented: $showEdit) {
            // Nur die vier Felder übernehmen: Fotos können währenddessen fertig geladen sein.
            ProfileEditView(profile: dating.me) { dating.saveBasics($0) }
        }
        .sheet(isPresented: $showPreview) {
            ProfilePreview(profile: dating.me)
        }
        .sheet(isPresented: $showIntro, onDismiss: continueAfterIntro) {
            VerifyIntroView(isDemo: core.analysis.isDemo) {
                introDone = true
                showIntro = false
            }
        }
        .fullScreenCover(isPresented: $showSelfie, onDismiss: startVerifyIfReady) {
            SelfiePicker { image in
                if let image { selfie = image }
                showSelfie = false
            }
            .ignoresSafeArea()
        }
        .fullScreenCover(item: $job) { job in
            if core.analysis.isDemo, !UserDefaults.standard.bool(forKey: "shotConsent") {
                // Foto-KI noch nicht verbunden: gleich das Beispiel zeigen, ohne eine Prüfung vorzuspielen.
                result(job, output: DemoCheck.output, isDemo: true, belongs: true)
            } else {
                ScanFlowView<CheckOutput, CheckResultView>(
                    config: AppRecipe.checkConfig(job.mode, photoCount: job.photoFiles.count),
                    presetImages: job.images,
                    onClose: { self.job = nil }
                ) { scan in
                    result(job, output: scan.output, isDemo: scan.isDemo, belongs: scan.isDemo || job.matches(scan.images))
                }
                .environment(core)
            }
        }
        .onChange(of: job == nil) { _, closed in
            // „Neues Selfie“ im Protokoll: erst schließen, dann die Kamera öffnen.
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

    @State private var selfie: UIImage?

    // MARK: Fotos

    @ViewBuilder
    private var photoGrid: some View {
        if draft.photoFiles.isEmpty {
            addPhotoButton {
                Label(T("me.photo.add"), systemImage: "plus")
                    .font(Typo.text(17, .semibold, .headline))
                    .foregroundStyle(Palette.accent)
                    .frame(maxWidth: .infinity, minHeight: 96)
                    .background(Palette.soft, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                    .contentShape(Rectangle())
            }
        } else {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(Array(draft.photoFiles.enumerated()), id: \.element) { index, file in
                    photoTile(file, index: index)
                }
                if draft.photoFiles.count < MyProfile.maxPhotos {
                    addPhotoButton {
                        Palette.soft
                            .aspectRatio(0.8, contentMode: .fit)
                            .overlay { Image(systemName: "plus").font(.system(size: 26, weight: .regular)).foregroundStyle(Palette.accent) }
                            .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                            .contentShape(Rectangle())
                    }
                }
            }
        }
    }

    private func addPhotoButton<Tile: View>(@ViewBuilder _ tile: () -> Tile) -> some View {
        PhotosPicker(selection: $pickerItems, maxSelectionCount: MyProfile.maxPhotos - draft.photoFiles.count, matching: .images) { tile() }
            .buttonStyle(.plain)
            .accessibilityLabel(T("me.photo.add"))
    }

    /// Ein Tipp auf ein Foto öffnet „Als erstes Foto“ und „Foto löschen“ (früher nur mit langem Drücken zu finden).
    private func photoTile(_ file: String, index: Int) -> some View {
        let advised = draft.advice.contains { $0.photoFile == file && $0.kind != "ok" }
        return Menu {
            if index > 0 {
                Button(T("me.photo.first"), systemImage: "star") { movePhoto(file) }
            }
            Button(T("me.photo.delete"), systemImage: "trash", role: .destructive) { deletePhoto(file) }
        } label: {
            Palette.tint
                .aspectRatio(0.8, contentMode: .fit)
                .overlay {
                    if let image = PhotoStore.load(file) {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        Image(systemName: "photo").font(.system(size: 24)).foregroundStyle(Palette.sub)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                .overlay(alignment: .bottomLeading) {
                    if advised {
                        Text(T("me.photo.advice")).font(Typo.text(12, .semibold, .caption)).foregroundStyle(Palette.onAccent)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Palette.accent, in: Capsule())
                            .padding(8)
                    }
                }
                .contentShape(Rectangle())
        }
        .accessibilityLabel(T("me.photo.a11y", index + 1) + (advised ? ", " + T("me.photo.advice") : ""))
    }

    /// Kleine Überschrift über Name und Sätzen; ein Tipp öffnet die ehrliche Vorschau.
    private var previewHeading: some View {
        Button { showPreview = true } label: {
            HStack(spacing: 4) {
                Text(T("me.preview").uppercased())
                    .font(Typo.kicker)
                    .tracking(0.6)
                    .foregroundStyle(Palette.sub)
                Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Palette.sub)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("me.preview"))
    }

    private var nameLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(draft.displayName)
                .font(Typo.head(34, .largeTitle)).foregroundStyle(Palette.ink)
                .lineLimit(2).minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            if draft.isVerified() { VerifiedMark() }
        }
    }

    /// „Wien · Beruf · ernst gemeint“
    private var infoLine: String {
        var parts = [Cities.city(draft.cityID).name]
        let job = draft.job.trimmingCharacters(in: .whitespaces)
        if !job.isEmpty { parts.append(job) }
        parts.append(T(draft.intent.titleKey))
        return parts.joined(separator: " · ")
    }

    @ViewBuilder
    private var missingHints: some View {
        let missing = draft.missing()
        if !missing.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                ForEach(missing, id: \.self) { key in
                    Text("· " + T(key)).font(Typo.small).foregroundStyle(Palette.sub)
                }
            }
            .padding(.top, 6)
        }
    }

    /// Die drei Sätze groß wie in der Vorschau; „Sätze bearbeiten“ zeigt die Eingabefelder.
    @ViewBuilder
    private var sentences: some View {
        if editingSentences {
            sentenceFields
        } else {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(draft.sentences.enumerated()), id: \.offset) { _, sentence in
                    if !sentence.trimmingCharacters(in: .whitespaces).isEmpty {
                        Text(sentence).font(Typo.text(19, .regular, .title3)).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    /// „Sätze bearbeiten“ und „Absicht ändern“ als leise Verweise (keine zweite „Bearbeiten“-Aktion).
    private var editLinks: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
        return layout {
            Button(editingSentences ? T("common.done") : T("me.sentences.edit")) {
                // Ein Satz mit Kontaktdaten wird nicht gesichert: Felder offen lassen, bis er passt.
                guard !editingSentences || sentenceProblem == nil else {
                    Haptics.warning()
                    return
                }
                editingSentences.toggle()
            }
            if !typeSize.isAccessibilitySize { Spacer(minLength: 12) }
            Button(editingIntent ? T("common.done") : T("me.intent.edit")) { editingIntent.toggle() }
        }
        .buttonStyle(.plain)
        .font(Typo.text(15, .semibold, .subheadline))
        .foregroundStyle(Palette.accent)
    }

    private var sentenceFields: some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker(text: T("me.sentences"))
            Rectangle().fill(Palette.hair).frame(height: Palette.hairline).padding(.top, 4)
            ForEach(0..<3, id: \.self) { i in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(i + 1)").font(Typo.mono(14, .body)).foregroundStyle(Palette.sub)
                    TextField(T("me.sentence.placeholder.\(i + 1)"), text: sentenceBinding(i), axis: .vertical)
                        .font(Typo.text(15, .regular, .body))
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1...3)
                        .submitLabel(.done)
                }
                .padding(.vertical, 9)
                Hair()
            }
        }
    }

    /// Textfilter: Der Steckbrief ist für andere gedacht, also keine Kontaktdaten und keine Beleidigungen.
    private var sentenceProblem: TextGuard.Problem? {
        draft.sentences.lazy.compactMap { TextGuard.problem(in: $0) }.first
    }

    private func sentenceBinding(_ i: Int) -> Binding<String> {
        Binding(
            get: { i < draft.sentences.count ? draft.sentences[i] : "" },
            set: { value in
                while draft.sentences.count < 3 { draft.sentences.append("") }
                draft.sentences[i] = String(value.replacingOccurrences(of: "\n", with: " ").prefix(120))
                var profile = dating.me
                profile.sentences = draft.sentences
                dating.saveProfile(profile)
            }
        )
    }

    private var intentPicker: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        return VStack(alignment: .leading, spacing: 6) {
            Kicker(text: T("me.intent"))
            layout {
                ForEach(Intent.allCases) { intent in
                    SegmentCell(title: T(intent.titleKey), selected: draft.intent == intent) {
                        var profile = dating.me
                        profile.intent = intent
                        dating.saveProfile(profile)
                    }
                }
            }
        }
    }

    // MARK: Foto-Rat und Echtheit

    private var photosSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("me.photos")).font(Typo.head(17, .headline)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Text(T("me.photos.count", draft.photoFiles.count, MyProfile.maxPhotos))
                    .font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.sub)
            }
            photoGrid
        }
    }

    /// Selfie-Prüfung (Echtheit) als Zeile: Stand links, Zeichen „echt“ oder Aufforderung rechts; Tipp startet die Prüfung.
    private var verifyRow: some View {
        let v = draft.verification.flatMap { $0.isDemo ? nil : $0 }
        let valid = draft.isVerified()
        let detail: String
        if let v {
            switch v.standing(at: nav.now, photoFiles: draft.photoFiles) {
            case .valid:
                detail = T("verified.short.date", v.checkedAt.dayMonth) + " · " + T("me.verified.until", v.validUntil.numericDay)
            case .moveToFront(let number): detail = T("verify.first.body", number)
            case .notConfirmed: detail = T("me.verify.not")
            case .outdated: detail = T("me.verify.renew")
            }
        } else {
            detail = T("me.verify.intro")
        }
        return Button { startVerify() } label: {
            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("verify.title")).font(Typo.text(16, .semibold, .body)).foregroundStyle(Palette.ink)
                    Text(detail).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if !valid {
                        Text(T("me.verify.action")).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                    }
                }
                Spacer(minLength: 8)
                if valid { VerifiedMark() }
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Palette.sub)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(valid ? T("me.verify.again") : T("me.verify.action"))
    }

    /// Foto-Rat als Zeile: erster Rat (oder kurze Erklärung) und die Aktion mit dem freien Kontingent.
    private var adviceRow: some View {
        let left = Quota.adviceLeft(used: dating.adviceUses, now: nav.now, plus: plus)
        let first = draft.advice.first { $0.kind != "ok" }
        return VStack(spacing: 0) {
            Hair()
            Button { startAdvice(left: left) } label: {
                HStack(alignment: .center, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("advice.title")).font(Typo.text(16, .semibold, .body)).foregroundStyle(Palette.ink)
                        Group {
                            if let first, let index = draft.photoFiles.firstIndex(of: first.photoFile) {
                                Text(T("advice.box.title", index + 1)).bold() + Text(" " + first.advice + " " + first.because)
                            } else {
                                Text(T("advice.box.intro"))
                            }
                        }
                        .font(Typo.text(13, .regular, .footnote))
                        .foregroundStyle(Palette.sub)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        Text(left.map { T("advice.box.action.left", $0) } ?? T("advice.box.action"))
                            .font(Typo.text(14, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Palette.sub)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    /// Pausieren als eigene Zeile (nicht mit Plus zusammen): kein Vorschlagen und Bewerben, bis man fortsetzt.
    private var pauseRow: some View {
        VStack(spacing: 0) {
            Hair()
            Toggle(isOn: Binding(get: { dating.paused }, set: { dating.setPaused($0) })) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("pause.toggle")).font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
                    Text(T("pause.detail")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .tint(Palette.accent)
            .padding(.vertical, 10)
            Hair()
        }
    }

    private var languageRow: some View {
        Menu {
            Picker(selection: $language) {
                Text(T("settings.language.system")).tag("")
                ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
            } label: {
                Text(T("settings.language"))
            }
        } label: {
            row(T("settings.language"),
                value: language.isEmpty ? T("settings.language.system") : AppLang.nativeName(language))
        }
        .buttonStyle(.plain)
    }

    /// Offene Zeile: Titel links, Wert grau rechts, Pfeil; Haarlinie darüber.
    private func row(_ title: String, value: String? = nil, accent: Bool = false) -> some View {
        VStack(spacing: 0) {
            Hair()
            HStack(spacing: 10) {
                Text(title).font(Typo.text(16, accent ? .semibold : .regular, .body))
                    .foregroundStyle(accent ? Palette.accent : Palette.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                if let value { Text(value).font(Typo.text(15, .regular, .body)).foregroundStyle(Palette.sub) }
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Palette.sub)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Palette.ink)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
    }

    // MARK: Abläufe

    /// Gesicherten Stand zeigen. Beim Tippen bleiben die Sätze stehen, auch einer, der so noch nicht gesichert wird.
    private func adopt(_ profile: MyProfile) {
        let typed = draft.sentences
        draft = profile
        if editingSentences { draft.sentences = typed }
    }

    private func load() {
        if !loaded {
            loaded = true
            draft = dating.me
            // Noch keine Sätze: gleich die Eingabefelder zeigen.
            editingSentences = draft.sentences.allSatisfy { $0.trimmingCharacters(in: .whitespaces).isEmpty }
        }
        // Bildschirmfotos (`-shotScan YES`): Beispiel-Protokoll der Echtheits-Prüfung.
        if core.wantsImmediateScan {
            core.wantsImmediateScan = false
            job = CheckJob(mode: .verify, photos: [], photoFiles: [])
        }
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotEdit") { showEdit = true }
        if UserDefaults.standard.bool(forKey: "shotVerifyIntro") { showIntro = true }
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
            let room = max(0, MyProfile.maxPhotos - profile.photoFiles.count)
            profile.photoFiles += names.prefix(room)
            names.dropFirst(room).forEach(PhotoStore.delete)
            message = names.count < items.count ? T("me.photo.failed") : nil
            pickerItems = []
            adopt(profile)
            dating.saveProfile(profile)
        }
    }

    private func deletePhoto(_ name: String) {
        var profile = dating.me
        profile.photoFiles.removeAll { $0 == name }
        profile.advice.removeAll { $0.photoFile == name }
        PhotoStore.delete(name)
        adopt(profile)
        dating.saveProfile(profile)
    }

    private func movePhoto(_ name: String) {
        var profile = dating.me
        guard let i = profile.photoFiles.firstIndex(of: name) else { return }
        profile.photoFiles.remove(at: i)
        profile.photoFiles.insert(name, at: 0)
        adopt(profile)
        dating.saveProfile(profile)
    }

    private func startVerify() {
        message = nil
        guard !draft.photoFiles.isEmpty else {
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
            let set = loadPhotos(limit: 3)
            job = CheckJob(mode: .verify, photos: set.map(\.image), photoFiles: set.map(\.file), profilePhotos: draft.photoFiles)
        } else {
            showSelfie = true
        }
    }

    /// Fotos und Dateinamen immer paarweise, damit eine fehlende Datei die Zuordnung nicht verschiebt.
    private func loadPhotos(limit: Int) -> [(file: String, image: UIImage)] {
        Array(draft.photoFiles.compactMap { file in PhotoStore.load(file).map { (file: file, image: $0) } }.prefix(limit))
    }

    private func startVerifyIfReady() {
        guard let selfie else { return }
        self.selfie = nil
        let set = loadPhotos(limit: 3)
        guard !set.isEmpty else {
            message = T("me.verify.needPhoto")
            return
        }
        job = CheckJob(mode: .verify, selfie: selfie, photos: set.map(\.image), photoFiles: set.map(\.file),
                       profilePhotos: draft.photoFiles)
    }

    private func startAdvice(left: Int?) {
        message = nil
        let set = loadPhotos(limit: 4)
        guard !set.isEmpty else {
            message = T("advice.needPhoto")
            return
        }
        if let left, left == 0 {
            showPaywall = true
            return
        }
        job = CheckJob(mode: .advice, photos: set.map(\.image), photoFiles: set.map(\.file))
    }

    private func result(_ job: CheckJob, output: CheckOutput, isDemo: Bool, belongs: Bool) -> CheckResultView {
        CheckResultView(job: job, output: output, isDemo: isDemo, belongsToJob: belongs, onResult: { output in
            save(output, demo: isDemo, job: job)
        }, onNewSelfie: {
            self.job = nil
            pendingSelfie = true
        }, onClose: { self.job = nil })
    }

    /// Ein Beispiel-Ergebnis ändert nichts: kein Zeichen „echt“, kein Rat am Foto, kein verbrauchter Foto-Rat.
    private func save(_ output: CheckOutput, demo: Bool, job: CheckJob) {
        guard !demo else { return }
        dating.record(output, mode: job.mode, checked: job.photoFiles, now: .now)
        adopt(dating.me)
    }
}

/// Steckbrief bearbeiten: Vorname, Geburtsdatum (ab 18), Stadt, Beruf.
struct ProfileEditView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var profile: MyProfile
    /// Gesetzt, wenn Vorname und Geburtsdatum gerade gebraucht werden (Plan aushängen, Bewerbung senden).
    private let hint: String?
    private let onSave: (MyProfile) -> Void
    /// Schon gesichertes Geburtsdatum: Danach wird nicht noch einmal gefragt.
    private let savedBirth: Date?
    /// Startwert, den die App nach „Geburtsdatum wählen“ gezeigt hat.
    @State private var suggested: Date?
    @State private var error: String?
    /// In dieser Sitzung schon bestätigt: Fehlt noch der Vorname, wird nicht ein zweites Mal gefragt.
    @State private var confirmedBirth: Date?
    /// Rückfrage zum Geburtsdatum.
    @State private var question: String?

    init(profile: MyProfile, hint: String? = nil, onSave: @escaping (MyProfile) -> Void) {
        _profile = State(initialValue: profile)
        savedBirth = profile.birthDate
        self.hint = hint
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                if let hint {
                    Section { Text(hint).font(Typo.body).foregroundStyle(Palette.ink) }
                }
                Section {
                    TextField(T("edit.name"), text: $profile.firstName)
                        .textContentType(.givenName)
                    TextField(T("edit.job"), text: $profile.job)
                } footer: {
                    Text(T("edit.name.footer"))
                }
                Section {
                    if let birth = profile.birthDate {
                        // Bis heute wählbar: Wer jünger ist, soll sein echtes Datum finden und bekommt beim Sichern die Auskunft.
                        DatePicker(T("edit.birth"), selection: Binding(get: { birth }, set: { profile.birthDate = $0; error = nil }),
                                   in: ...Date.now, displayedComponents: .date)
                    } else {
                        // Nichts vorbelegen: Ein nie gewähltes Datum darf nicht als Geburtsdatum gelten.
                        Button(T("edit.birth.choose")) {
                            let start = AgeRule.suggestedBirthDate(year: toldYear, now: .now)
                            suggested = start
                            profile.birthDate = start
                        }
                    }
                } footer: {
                    Text(T("edit.birth.footer"))
                }
                Section {
                    Picker(T("edit.city"), selection: $profile.cityID) {
                        ForEach(Cities.all) { Text($0.name).tag($0.id) }
                    }
                } footer: {
                    Text(T("edit.city.footer"))
                }
                if let error {
                    Section { Text(error).foregroundStyle(Palette.warn) }
                }
            }
            .paperList()
            .navigationTitle(T("me.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save")) { save() } }
            }
        }
        .tint(Palette.accent)
        .alert(T("edit.birth"), isPresented: Binding(get: { question != nil }, set: { if !$0 { question = nil } })) {
            Button(T("edit.birth.askYes")) {
                confirmedBirth = profile.birthDate
                save(birthConfirmed: true)
            }
            Button(T("edit.birth.askNo"), role: .cancel) {}
        } message: {
            Text(question ?? "")
        }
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

    private func save(birthConfirmed: Bool = false) {
        error = nil
        guard birthAllowsSaving(confirmed: birthConfirmed) else { return }
        profile.firstName = String(profile.firstName.trimmingCharacters(in: .whitespaces).prefix(30))
        profile.job = String(profile.job.trimmingCharacters(in: .whitespaces).prefix(40))
        if hint != nil, !profile.isReady() {
            error = T("edit.needed")
            return
        }
        if let problem = TextGuard.problem(in: profile.firstName) ?? TextGuard.problem(in: profile.job) {
            error = T(problem.messageKey)
            return
        }
        onSave(profile)
        dismiss()
    }
}

/// „So sehen andere Sie“: ehrliche Vorschau des Steckbriefs, wie er an einem Plan erscheint.
struct ProfilePreview: View {
    @Environment(\.dismiss) private var dismiss
    let profile: MyProfile

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if let file = profile.photoFiles.first, let image = PhotoStore.load(file) {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(maxWidth: .infinity).frame(height: 320).clipped()
                    } else {
                        InitialCircle(name: profile.firstName, size: 120)
                    }
                    Text(profile.displayName)
                        .font(Typo.head(30)).foregroundStyle(Palette.ink)
                    Text("\(profile.job.isEmpty ? "" : profile.job + " · ")\(T(profile.intent.titleKey)) · \(Cities.city(profile.cityID).name)")
                        .font(Typo.body).foregroundStyle(Palette.sub)
                    if let v = profile.verification, profile.isVerified() { VerifiedMark(date: v.checkedAt) }
                    Hair()
                    SentenceList(sentences: profile.sentences)
                    Text(T("preview.note")).font(Typo.small).foregroundStyle(Palette.sub).padding(.top, 8)
                }
                .padding(20)
            }
            .paperBackground()
            .navigationTitle(T("me.preview"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }
}
