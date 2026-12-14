import SwiftUI
import PhotosUI
import PhotoCore

/// Ich / Steckbrief (Platz 1 „Steckbrief mit Foto-Rat“, SOLL.md P5, P6, V4, P10): 2–6 Fotos, Vorname, Alter, Stadt,
/// drei Sätze, Absicht, Echtheit, Foto-Rat, Sprache. Darunter Einstellungen, Abo und Rechtliches aus dem Kern.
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

    private var plus: Bool { core.purchases.hasAccess }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("tab.me")).font(Typo.head(40, .largeTitle)).foregroundStyle(Palette.ink)
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        Button(T("me.preview")) { showPreview = true }
                            .font(Typo.text(14, .medium, .subheadline)).foregroundStyle(Palette.sub)
                    }
                    .padding(.top, 12)
                    photoGrid.padding(.top, 8)
                    nameLine.padding(.top, 12)
                    missingHints
                    sentences.padding(.top, 14)
                    intentPicker.padding(.top, 14)
                    adviceBox.padding(.top, 14)
                    verifyBox.padding(.top, 14)
                    languageRow.padding(.top, 10)
                    NavigationLink {
                        SettingsView()
                    } label: {
                        row(T("me.settings"), symbol: "gearshape")
                    }
                    .buttonStyle(.plain)
                    if let message {
                        Text(message).font(Typo.small).foregroundStyle(Palette.warn).padding(.top, 8)
                    }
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
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
            ForEach(Array(draft.photoFiles.enumerated()), id: \.element) { index, file in
                let hasAdvice = flagged.contains(file)
                Color.clear
                    .aspectRatio(1, contentMode: .fit)
                    .overlay {
                        if let image = PhotoStore.load(file) {
                            Image(uiImage: image).resizable().scaledToFill()
                        } else {
                            Silhouette(size: 100)
                        }
                    }
                    .clipped()
                    .overlay(alignment: .topLeading) {
                        HStack(spacing: 2) {
                            Text("\(index + 1)").font(Typo.mono(12, .caption))
                            if hasAdvice { Text(T("me.photo.advice")).font(Typo.text(11, .bold, .caption2)) }
                        }
                        .foregroundStyle(Palette.onMarker)
                        .padding(.horizontal, 4).padding(.vertical, 1)
                        .background(Palette.marker, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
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
                    VStack(spacing: 4) {
                        Image(systemName: "plus").font(.system(size: 22, weight: .regular))
                        Text(T("me.photo.add")).font(Typo.text(11, .medium, .caption2))
                    }
                    .foregroundStyle(Palette.ink)
                    .frame(minWidth: 0, maxWidth: .infinity, minHeight: 90)
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.ink, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
                    .contentShape(Rectangle())
                }
                .accessibilityLabel(T("me.photo.add"))
            }
        }
    }

    private var nameLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(draft.firstName.isEmpty ? T("me.noName") : draft.firstName + (draft.age().map { ", \($0)" } ?? ""))
                .font(Typo.text(20, .bold, .title3)).foregroundStyle(Palette.ink)
            Text("· \(Cities.city(draft.cityID).name)").font(Typo.text(15, .regular, .body)).foregroundStyle(Palette.sub)
            Spacer(minLength: 4)
            Button(T("me.edit")) { showEdit = true }
                .font(Typo.text(14, .medium, .subheadline)).foregroundStyle(Palette.accent)
        }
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

    private var sentences: some View {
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

    private var adviceBox: some View {
        let left = Quota.adviceLeft(used: dating.adviceUses, now: .now, plus: plus)
        let first = draft.advice.first { $0.kind != "ok" }
        return HStack(alignment: .top, spacing: 10) {
            Rectangle().fill(Palette.marker).frame(width: 4)
            VStack(alignment: .leading, spacing: 6) {
                if let first, let index = draft.photoFiles.firstIndex(of: first.photoFile) {
                    (Text(T("advice.box.title", index + 1)).bold() + Text(" " + first.advice + " " + first.because))
                        .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(T("advice.box.intro")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button(left.map { T("advice.box.action.left", $0) } ?? T("advice.box.action")) { startAdvice(left: left) }
                    .font(Typo.text(14, .bold, .subheadline)).foregroundStyle(Palette.accent)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var verifyBox: some View {
        let v = draft.verification
        return HStack(alignment: .center, spacing: 10) {
            if let v, v.isValid(at: .now) {
                VerifiedMark(date: v.checkedAt, demo: v.isDemo)
                Text(T("me.verified.until", v.validUntil.numericDay)).font(Typo.small).foregroundStyle(Palette.sub)
                Spacer()
                Button(T("me.verify.again")) { startVerify() }
                    .font(Typo.text(14, .medium, .subheadline)).foregroundStyle(Palette.sub)
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    Text(v?.confirmed == false ? T("me.verify.not") : T("me.verify.intro"))
                        .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("me.verify.action")) { startVerify() }.buttonStyle(.blockOutline)
                }
            }
        }
        .padding(.vertical, 6)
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
            row(T("settings.language"), symbol: "character.bubble",
                value: language.isEmpty ? T("settings.language.system") : AppLang.nativeName(language))
        }
        .buttonStyle(.plain)
    }

    private func row(_ title: String, symbol: String, value: String? = nil) -> some View {
        VStack(spacing: 0) {
            Hair()
            HStack(spacing: 10) {
                Image(systemName: symbol).font(.system(size: 15)).frame(width: 22).accessibilityHidden(true)
                Text(title).font(Typo.text(16, .regular, .body))
                Spacer()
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
