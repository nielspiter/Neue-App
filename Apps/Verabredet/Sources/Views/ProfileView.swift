import SwiftUI
import PhotosUI
import PhotoCore

/// Ich / Steckbrief (Platz 1 „Steckbrief mit Foto-Rat“, SOLL.md P5, P6, V4, P10; Entwurf astra-5B): oben „So sehen dich
/// andere“ mit Name, Alter, Stadt, Absicht und den drei Sätzen groß wie in der Vorschau; darunter Fotos (2–6), Echtheit,
/// Foto-Rat, Einstellungen, Sprache, Plus und Pausieren als offene Zeilen.
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @AppStorage(AppLang.key) private var language = ""

    @State private var draft = MyProfile()
    @State private var loaded = false
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var showSelfie = false
    @State private var job: CheckJob?
    @State private var pendingSelfie = false
    @State private var showPaywall = false
    @State private var showPreview = false
    @State private var showEdit = false
    @State private var message: String?
    @State private var editingSentences = false
    @State private var editingIntent = false
    @AppStorage(Prefs.pausedKey) private var paused = false

    private var plus: Bool { core.purchases.hasAccess }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    BrandBar {
                        Button(T("me.edit")) { showEdit = true }
                            .buttonStyle(.plain)
                            .font(Typo.text(15, .semibold, .subheadline))
                            .foregroundStyle(Palette.accent)
                    }
                    previewHeading.padding(.top, 22)
                    nameLine.padding(.top, 6)
                    Text(infoLine).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)
                    missingHints
                    sentences.padding(.top, 16)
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
                    NavigationLink {
                        SettingsView()
                    } label: {
                        row(T("me.settings"))
                    }
                    .buttonStyle(.plain)
                    languageRow
                    if !plus {
                        Button { showPaywall = true } label: {
                            row(T("paywall.headline", T("app.name")), accent: true)
                        }
                        .buttonStyle(.plain)
                    }
                    pauseRow
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear(perform: load)
        .onChange(of: dating.me) { _, new in draft = new }
        .onChange(of: pickerItems) { _, items in addPhotos(items) }
        .sheet(isPresented: $showEdit) {
            ProfileEditView(profile: draft) { edited in
                draft = edited
                dating.saveProfile(edited)
            }
        }
        .sheet(isPresented: $showPreview) {
            ProfilePreview(profile: draft)
        }
        .fullScreenCover(isPresented: $showSelfie, onDismiss: startVerifyIfReady) {
            SelfiePicker { image in
                if let image { selfie = image }
                showSelfie = false
            }
            .ignoresSafeArea()
        }
        .fullScreenCover(item: $job) { job in
            ScanFlowView<CheckOutput, CheckResultView>(
                config: AppRecipe.checkConfig(job.mode, photoCount: job.photoFiles.count),
                presetImages: job.images,
                rejection: { output in
                    output.usable ? nil : ScanRejection(tip: output.note.isEmpty ? T("check.reject") : output.note)
                },
                onClose: { self.job = nil }
            ) { scan in
                CheckResultView(job: job, scan: scan, onResult: { output, demo in
                    save(output, demo: demo, job: job)
                }, onNewSelfie: {
                    self.job = nil
                    pendingSelfie = true
                })
            }
            .environment(core)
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

    private var photoGrid: some View {
        let flagged = Set(draft.advice.filter { $0.kind != "ok" }.map(\.photoFile))
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
            ForEach(Array(draft.photoFiles.enumerated()), id: \.element) { index, file in
                let hasAdvice = flagged.contains(file)
                Color.clear
                    .aspectRatio(0.8, contentMode: .fit)
                    .overlay {
                        if let image = PhotoStore.load(file) {
                            Image(uiImage: image).resizable().scaledToFill()
                        } else {
                            Silhouette(size: 100)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                    .overlay(alignment: .topLeading) {
                        HStack(spacing: 2) {
                            Text("\(index + 1)").font(Typo.mono(12, .caption))
                            if hasAdvice { Text(T("me.photo.advice")).font(Typo.text(11, .bold, .caption2)) }
                        }
                        .foregroundStyle(Palette.onMarker)
                        .padding(.horizontal, 4).padding(.vertical, 1)
                        .background(Palette.marker, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .padding(6)
                    }
                    .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(hasAdvice ? Palette.marker : Color.clear, lineWidth: 2))
                    .contextMenu {
                        if index > 0 {
                            Button(T("me.photo.first")) { movePhoto(file) }
                        }
                        Button(T("me.photo.delete"), role: .destructive) { deletePhoto(file) }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T("me.photo.a11y", index + 1) + (hasAdvice ? ", " + T("me.photo.advice") : ""))
                    .accessibilityAction(named: Text(T("me.photo.delete"))) { deletePhoto(file) }
            }
            if draft.photoFiles.count < MyProfile.maxPhotos {
                PhotosPicker(selection: $pickerItems, maxSelectionCount: MyProfile.maxPhotos - draft.photoFiles.count, matching: .images) {
                    VStack(spacing: 6) {
                        Image(systemName: "plus").font(.system(size: 24, weight: .light))
                        Text(T("me.photo.add")).font(Typo.text(13, .medium, .footnote))
                    }
                    .foregroundStyle(Palette.accent)
                    .frame(minWidth: 0, maxWidth: .infinity, minHeight: 90)
                    .aspectRatio(0.8, contentMode: .fit)
                    .background(Palette.tint, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.sub.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
                    .contentShape(Rectangle())
                }
                .accessibilityLabel(T("me.photo.add"))
            }
        }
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
            Text(draft.firstName.isEmpty ? T("me.noName") : draft.firstName + (draft.age().map { ", \($0)" } ?? ""))
                .font(Typo.head(34, .largeTitle)).foregroundStyle(Palette.ink)
                .lineLimit(2).minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            if let v = draft.verification, v.isValid(at: .now) {
                VerifiedMark(demo: v.isDemo)
            }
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
        HStack(alignment: .firstTextBaseline) {
            Button(editingSentences ? T("common.done") : T("me.sentences.edit")) { editingSentences.toggle() }
            Spacer(minLength: 12)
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

    private func sentenceBinding(_ i: Int) -> Binding<String> {
        Binding(
            get: { i < draft.sentences.count ? draft.sentences[i] : "" },
            set: { value in
                while draft.sentences.count < 3 { draft.sentences.append("") }
                draft.sentences[i] = String(value.replacingOccurrences(of: "\n", with: " ").prefix(120))
                dating.saveProfile(draft)
            }
        )
    }

    private var intentPicker: some View {
        VStack(alignment: .leading, spacing: 6) {
            Kicker(text: T("me.intent"))
            HStack(spacing: 0) {
                ForEach(Intent.allCases) { intent in
                    SegmentCell(title: T(intent.titleKey), selected: draft.intent == intent) {
                        draft.intent = intent
                        dating.saveProfile(draft)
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
        let v = draft.verification
        let valid = v?.isValid(at: .now) ?? false
        let detail: String
        if let v, valid {
            detail = T("verified.short.date", v.checkedAt.dayMonth) + " · " + T("me.verified.until", v.validUntil.numericDay)
        } else if v?.confirmed == false {
            detail = T("me.verify.not")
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
                }
                Spacer(minLength: 8)
                if let v, valid {
                    VerifiedMark(demo: v.isDemo)
                } else {
                    Text(T("me.verify.action")).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                }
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
        let left = Quota.adviceLeft(used: dating.adviceUses, now: .now, plus: plus)
        let first = draft.advice.first { $0.kind != "ok" }
        return VStack(spacing: 0) {
            Hair()
            Button { startAdvice(left: left) } label: {
                HStack(alignment: .center, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("advice.title")).font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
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

    /// Pausieren als eigene Zeile (nicht mit Plus zusammen): blendet Steckbrief und Pläne aus, die Daten bleiben.
    private var pauseRow: some View {
        VStack(spacing: 0) {
            Hair()
            Toggle(isOn: $paused) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("pause.toggle")).font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
                    if paused {
                        Text(T("pause.banner")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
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
            job = CheckJob(mode: .verify, images: [], photoFiles: [])
        }
    }

    private func addPhotos(_ items: [PhotosPickerItem]) {
        guard !items.isEmpty else { return }
        Task { @MainActor in
            var profile = dating.me
            for item in items where profile.photoFiles.count < MyProfile.maxPhotos {
                if let data = try? await item.loadTransferable(type: Data.self), let name = PhotoStore.save(data) {
                    profile.photoFiles.append(name)
                }
            }
            pickerItems = []
            draft = profile
            dating.saveProfile(profile)
        }
    }

    private func deletePhoto(_ name: String) {
        var profile = dating.me
        profile.photoFiles.removeAll { $0 == name }
        profile.advice.removeAll { $0.photoFile == name }
        PhotoStore.delete(name)
        draft = profile
        dating.saveProfile(profile)
    }

    private func movePhoto(_ name: String) {
        var profile = dating.me
        guard let i = profile.photoFiles.firstIndex(of: name) else { return }
        profile.photoFiles.remove(at: i)
        profile.photoFiles.insert(name, at: 0)
        draft = profile
        dating.saveProfile(profile)
    }

    private func startVerify() {
        message = nil
        guard !draft.photoFiles.isEmpty else {
            message = T("me.verify.needPhoto")
            return
        }
        selfie = nil
        showSelfie = true
    }

    private func startVerifyIfReady() {
        guard let selfie else { return }
        self.selfie = nil
        let files = Array(draft.photoFiles.prefix(3))
        let images = files.compactMap { PhotoStore.load($0) }
        guard !images.isEmpty else {
            message = T("me.verify.needPhoto")
            return
        }
        job = CheckJob(mode: .verify, images: [selfie] + images, photoFiles: files)
    }

    private func startAdvice(left: Int?) {
        message = nil
        guard !draft.photoFiles.isEmpty else {
            message = T("advice.needPhoto")
            return
        }
        if let left, left == 0 {
            showPaywall = true
            return
        }
        let files = Array(draft.photoFiles.prefix(4))
        let images = files.compactMap { PhotoStore.load($0) }
        guard images.count == files.count else { return }
        job = CheckJob(mode: .advice, images: images, photoFiles: files)
    }

    private func save(_ output: CheckOutput, demo: Bool, job: CheckJob) {
        var profile = dating.me
        switch job.mode {
        case .verify:
            profile.verification = Verification.make(confirmed: output.verification.isConfirmed, isDemo: demo, now: .now)
        case .advice:
            dating.noteAdviceUse(.now)
            profile.advice = output.photoAdvice.compactMap { item in
                guard item.photo >= 1, item.photo <= job.photoFiles.count else { return nil }
                return StoredAdvice(photoFile: job.photoFiles[item.photo - 1], kind: item.kind, advice: item.advice, because: item.because)
            }
        }
        draft = profile
        dating.saveProfile(profile)
    }
}

/// Steckbrief bearbeiten: Vorname, Geburtsdatum (ab 18), Stadt, Beruf.
struct ProfileEditView: View {
    @Environment(\.dismiss) private var dismiss
    @State var profile: MyProfile
    let onSave: (MyProfile) -> Void
    @State private var birth = Date.now
    @State private var error: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("edit.name"), text: $profile.firstName)
                        .textContentType(.givenName)
                    TextField(T("edit.job"), text: $profile.job)
                } footer: {
                    Text(T("edit.name.footer"))
                }
                Section {
                    DatePicker(T("edit.birth"), selection: $birth, in: ...AgeRule.latestBirthDate(now: .now), displayedComponents: .date)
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
            .navigationTitle(T("me.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save")) { save() } }
            }
            .onAppear {
                birth = profile.birthDate ?? AgeRule.latestBirthDate(now: .now)
            }
        }
    }

    private func save() {
        guard AgeRule.isAdult(birthDate: birth, now: .now) else {
            error = T("edit.birth.minor")
            return
        }
        profile.firstName = String(profile.firstName.trimmingCharacters(in: .whitespaces).prefix(30))
        profile.job = String(profile.job.trimmingCharacters(in: .whitespaces).prefix(40))
        profile.birthDate = birth
        onSave(profile)
        dismiss()
    }
}

/// „So sehen dich andere“: ehrliche Vorschau des Steckbriefs, wie er an einem Plan erscheint.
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
                        Silhouette(size: 160)
                    }
                    Text(profile.firstName.isEmpty ? T("me.noName") : profile.firstName + (profile.age().map { ", \($0)" } ?? ""))
                        .font(Typo.head(30)).foregroundStyle(Palette.ink)
                    Text("\(profile.job.isEmpty ? "" : profile.job + " · ")\(T(profile.intent.titleKey)) · \(Cities.city(profile.cityID).name)")
                        .font(Typo.body).foregroundStyle(Palette.sub)
                    if let v = profile.verification, v.isValid(at: .now) { VerifiedMark(date: v.checkedAt, demo: v.isDemo) }
                    DoubleRule()
                    ForEach(Array(profile.sentences.enumerated()), id: \.offset) { i, s in
                        if !s.isEmpty {
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Text("\(i + 1)").font(Typo.mono(14)).foregroundStyle(Palette.sub)
                                Text(s).font(Typo.body).foregroundStyle(Palette.ink)
                            }
                        }
                    }
                    Text(T("preview.note")).font(Typo.small).foregroundStyle(Palette.sub).padding(.top, 8)
                }
                .padding(16)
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
