import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis: Foto, Name, Schutzsatz, zwei Sätze vom Fuchs zum Vorlesen. Mehr nicht. Rätsel, Fragen und „Wusstest du?“
/// kommen, sobald der Sticker im Album klebt.
struct FindResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @State private var reader = ReadAloud()

    let image: UIImage
    let analysis: FindAnalysis
    let profile: FamilyProfile
    let keepPhoto: Bool
    let isDemo: Bool
    let onAgain: () -> Void
    /// Mit dem Hinweis der Familie neu auswerten (zählt nicht als neue Entdeckung). `nil` = schon zweimal gefragt.
    var onReask: ((String) -> Void)? = nil
    let onDone: (_ saved: Bool) -> Void

    /// Antwort auf „Schau mal genau hin“ bei einer unsicheren Vermutung (nil = noch nicht beantwortet).
    @State private var lookAnswer: Bool?
    @State private var showWrong = false
    @State private var sticker: StickerMaker.Result?
    @State private var saving = false
    @State private var savedFind: Find?
    /// Das Foto ist weggeblättert: Dann liegt hinter der Uhr Papier statt Bild.
    @State private var photoGone = false
    @ScaledMetric(relativeTo: .largeTitle) private var nameSize: CGFloat = 36
    @ScaledMetric(relativeTo: .title3) private var textSize: CGFloat = 20

    /// Bei einer unsicheren Vermutung fragt der Fuchs zuerst nach einem Merkmal.
    private var asksFirst: Bool { analysis.certainty == .guess && !analysis.lookCloser.isEmpty && lookAnswer != true }

    var body: some View {
        if !analysis.isUsable {
            RefusalView(
                title: refusalTitle,
                message: analysis.refusal.isEmpty ? T("unclear.body") : analysis.refusal,
                mainTitle: T("refusal.again"), main: onAgain,
                secondTitle: T("common.close"), second: { onDone(false) }
            )
        } else if let savedFind {
            FindDetailView(find: savedFind, isNew: true, onDone: { onDone(true) }, onAgain: onAgain)
        } else {
            result
        }
    }

    private var refusalTitle: String {
        switch analysis.subjectKind {
        case "person": return T("person.title")
        case "unsuitable": return T("unsuitable.title")
        default: return T("unclear.title")
        }
    }

    private var result: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                photo
                VStack(alignment: .leading, spacing: 20) {
                    title
                    if let line = analysis.safetyLine { WarningBand(level: analysis.effectiveSafety, text: line) }
                    if asksFirst { question } else { explanation }
                    VStack(spacing: 0) {
                        Button(T("result.wrong")) { showWrong = true }.buttonStyle(QuietButtonStyle())
                        Text(T("result.ai"))
                            .font(.fox(.footnote))
                            .foregroundStyle(Color.foxQuiet)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 24)
            }
            .padding(.bottom, 16)
        }
        .scrollIndicators(.hidden)
        .ignoresSafeArea(edges: .top)
        .topBar(photoGone ? .foxPaper : .clear)
        .overlay(alignment: .topTrailing) {
            CloseButton(onPhoto: true) { onDone(false) }.padding(.trailing, 16).padding(.top, 8)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(action: save) { Text(T("result.save")) }
                .buttonStyle(FoxButtonStyle())
                .disabled(saving)
                .padding(.horizontal, 24)
                .padding(.vertical, 10)
                .background(Color.foxPaper.ignoresSafeArea())
        }
        .foxBackground()
        .onAppear {
            ShotArgs.markResult()
            if profile.autoRead { reader.speak(readParts) }
        }
        .onDisappear { reader.stop() }
        .task {
            if keepPhoto, sticker == nil { sticker = await StickerMaker.make(from: image) }
            if ShotArgs.flag("shotStick") { save() }
        }
        .sheet(isPresented: $showWrong) {
            WrongNameSheet(analysis: analysis, canReask: onReask != nil, onReask: { hint in
                reader.stop()
                onReask?(hint)
            }, onRename: { name in rename(to: name) })
        }
    }

    private var readParts: [ReadAloud.Part] {
        let language = analysis.textLanguage
        var parts = [ReadAloud.Part(analysis.name, language: language)]
        if let line = analysis.safetyLine { parts.append(.init(line + ".")) }
        if asksFirst {
            parts.append(.init(analysis.lookCloser, language: language))
        } else {
            parts += analysis.explanation.prefix(2).map { .init($0, language: language) }
        }
        return parts
    }

    // MARK: Teile

    private var photo: some View {
        Color.foxSky
            .frame(height: 350)
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .clipped()
            .overlay(alignment: .bottom) { HillEdge().fill(Color.foxPaper).frame(height: 40) }
            .overlay(alignment: .bottomTrailing) { FoxView(size: 104).padding(.trailing, 16).offset(y: 10) }
            .background {
                GeometryReader { place in
                    Color.clear.onChange(of: place.frame(in: .global).maxY < 90) { _, gone in photoGone = gone }
                }
            }
            .accessibilityElement()
            .accessibilityLabel(analysis.name)
            .accessibilityAddTraits(.isImage)
    }

    private var title: some View {
        VStack(alignment: .leading, spacing: 4) {
            if isDemo { DemoPill() }
            name
            certainty
        }
    }

    /// In einer Zeile, nie getrennt; nur bei den sehr großen Schriften darf der Name umbrechen.
    private var name: some View {
        Text(analysis.name)
            .font(.system(size: nameSize, weight: .heavy, design: .rounded))
            .foregroundStyle(Color.foxInk)
            .lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
            .minimumScaleFactor(typeSize.isAccessibilitySize ? 0.5 : 0.6)
            .accessibilityAddTraits(.isHeader)
    }

    private var certainty: some View {
        HStack(spacing: 5) {
            ForEach(1...3, id: \.self) { step in
                Image(systemName: "pawprint.fill")
                    .foregroundStyle(step <= analysis.certainty.paws ? Color.foxAccentText : Color.foxLine)
            }
            Text(analysis.certainty.title)
                .foregroundStyle(Color.foxQuiet)
                .padding(.leading, 4)
        }
        .font(.fox(.headline, .bold))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(analysis.certainty.title)
    }

    private var explanation: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !analysis.explanation.isEmpty {
                Text(analysis.explanation.prefix(2).joined(separator: " "))
                    .font(.system(size: textSize, weight: .medium, design: .rounded))
                    .lineSpacing(3)
                    .foregroundStyle(Color.foxInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ReadButton(reader: reader, parts: readParts)
        }
    }

    private var question: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(lookAnswer == false ? secondGuess : analysis.lookCloser)
                .font(.system(size: textSize, weight: .bold, design: .rounded))
                .foregroundStyle(Color.foxInk)
                .fixedSize(horizontal: false, vertical: true)
            if lookAnswer == nil {
                HStack(spacing: 12) {
                    Button(T("common.yes")) { answer(true) }.buttonStyle(SkyButtonStyle(height: 64))
                    Button(T("common.no")) { answer(false) }.buttonStyle(SkyButtonStyle(height: 64))
                }
            } else if let onReask, !analysis.alternative.isEmpty {
                Button(T("result.look.again")) {
                    reader.stop()
                    onReask(analysis.alternative)
                }
                .buttonStyle(SkyButtonStyle(height: 64))
            }
        }
    }

    private var secondGuess: String {
        analysis.alternative.isEmpty ? T("result.look.noAlt") : T("result.look.no", analysis.alternative)
    }

    private func answer(_ yes: Bool) {
        Haptics.tap()
        withAnimation { lookAnswer = yes }
        if profile.autoRead {
            if yes { reader.speak(readParts) } else { reader.speak([.init(secondGuess)]) }
        }
    }

    // MARK: Speichern

    private func save() { store(analysis) }

    /// Nur der Name ist neu: Texte zum alten Namen fallen weg (siehe `FindAnalysis.renamed`).
    private func rename(to name: String) { store(analysis.renamed(to: name)) }

    private func store(_ final: FindAnalysis) {
        guard !saving else { return }
        saving = true
        reader.stop()
        Task { @MainActor in
            var picture: UIImage?
            if keepPhoto {
                if let ready = sticker { picture = ready.image } else { picture = await StickerMaker.make(from: image).image }
            }
            let find = Self.stick(final, picture: picture?.pngData(), context: context)
            Achievements.evaluate(context: context, badges: badges)
            Haptics.success()
            saving = false
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { savedFind = find }
        }
    }

    /// Gleiches Ding = gleicher Album-Eintrag: Er zählt mit, wie oft es gefunden wurde, und behält den ersten Tag.
    @MainActor
    static func stick(_ analysis: FindAnalysis, picture: Data?, context: ModelContext, now: Date = .now) -> Find {
        let name = analysis.name
        let known = (try? context.fetch(FetchDescriptor<Find>(predicate: #Predicate<Find> { $0.name == name }))) ?? []
        let find: Find
        if let first = known.first {
            find = first
            find.timesFound += 1
            find.date = now
            // Ein nur umbenannter Fund hat keine Texte: vorhandene nicht überschreiben.
            if !analysis.explanation.isEmpty { find.update(from: analysis) }
            if let picture { find.photo = picture }
        } else {
            find = Find(analysis: analysis, photo: picture)
            find.date = now
            find.firstDate = now
            context.insert(find)
        }
        // Wird das Ding später wiedergefunden, bekommt es ein neues Datum. Die geschaffte Aufgabe von heute bleibt gemerkt.
        if Mission.ofTheDay(now).isMet(by: find) { MissionLog.record(now: now) }
        try? context.save()
        return find
    }

    /// "ein Marienkäfer" → "Marienkäfer" (für den Namen der zweiten Vermutung), in allen acht Sprachen.
    static func stripArticle(_ text: String) -> String {
        let articles = ["einen ", "eine ", "ein ", "der ", "die ", "das ", "an ", "a ", "the ", "une ", "un ", "les ", "le ", "la ",
                        "una ", "uno ", "unos ", "unas ", "el ", "los ", "las ", "il ", "lo ", "gli ", "i ", "um ", "uma ", "o ", "os ", "as ",
                        "een ", "het ", "de ", "l'", "l’", "un'", "un’"]
        let lower = text.lowercased()
        for article in articles where lower.hasPrefix(article) {
            return String(text.dropFirst(article.count))
        }
        return text
    }
}

/// „Das stimmt nicht“: Merkmal prüfen, richtigen Namen nennen, neu fragen oder nur den Namen ändern.
struct WrongNameSheet: View {
    @Environment(\.dismiss) private var dismiss
    let analysis: FindAnalysis
    let canReask: Bool
    let onReask: (String) -> Void
    let onRename: (String) -> Void
    @State private var name = ""
    @State private var showGate = false
    @State private var approved = false

    /// Die eigene zweite Vermutung des Fuchses darf jedes Kind antippen. Einen selbst getippten Text schickt nur ein Erwachsener ab.
    static func needsGrownUp(_ name: String, alternative: String) -> Bool {
        alternative.isEmpty || name.caseInsensitiveCompare(FindResultView.stripArticle(alternative)) != .orderedSame
    }

    private var clean: String { String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40)) }
    /// Nur Namen, die auch der Fuchs sagen dürfte.
    private var isAllowed: Bool {
        !clean.isEmpty && !ContentGuard.contains(clean, any: ContentGuard.blockedList(for: AppLang.effective))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    Text(T("result.wrong.title"))
                        .font(.fox(.title, .heavy))
                        .foregroundStyle(Color.foxInk)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    CloseButton { dismiss() }
                }
                if !analysis.lookCloser.isEmpty {
                    Text(analysis.lookCloser).font(.fox(.body)).foregroundStyle(Color.foxQuiet)
                }
                if !analysis.alternative.isEmpty {
                    Button(T("result.maybe", analysis.alternative)) { name = FindResultView.stripArticle(analysis.alternative) }
                        .buttonStyle(SkyButtonStyle())
                }
                TextField(T("result.wrong.placeholder"), text: $name)
                    .font(.fox(.title3, .semibold))
                    .padding(.horizontal, 16)
                    .frame(minHeight: 56)
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.foxLine, lineWidth: 1.5))
                if canReask {
                    Button(T("result.wrong.reask")) { ask() }
                        .buttonStyle(FoxButtonStyle(height: 56))
                        .disabled(!isAllowed)
                    Button(T("result.wrong.rename")) { finish(onRename) }
                        .buttonStyle(QuietButtonStyle())
                        .disabled(!isAllowed)
                } else {
                    Button(T("result.wrong.rename")) { finish(onRename) }
                        .buttonStyle(FoxButtonStyle(height: 56))
                        .disabled(!isAllowed)
                }
                Text(T(canReask ? "result.wrong.note" : "result.wrong.noteNoReask"))
                    .font(.fox(.footnote))
                    .foregroundStyle(Color.foxQuiet)
            }
            .padding(24)
        }
        .foxBackground()
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .fullScreenCover(isPresented: $showGate, onDismiss: {
            if approved { finish(onReask) }
        }) {
            ParentGateView(reason: T("gate.reason.name"), onPass: {
                approved = true
                showGate = false
            }, onCancel: { showGate = false })
        }
    }

    private func ask() {
        if Self.needsGrownUp(clean, alternative: analysis.alternative) { showGate = true } else { finish(onReask) }
    }

    private func finish(_ action: (String) -> Void) {
        let text = clean
        dismiss()
        action(text)
    }
}

/// Eine Zeile Schutz, immer gleich gestaltet.
struct WarningBand: View {
    let level: SafetyLevel
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: level.symbol).font(.fox(.headline, .bold))
            Text(text).font(.fox(.headline, .bold)).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Color.foxWarnText)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.foxWarnFill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

struct ReadButton: View {
    let reader: ReadAloud
    let parts: [ReadAloud.Part]

    var body: some View {
        Button { reader.toggle(parts) } label: {
            Label(reader.isSpeaking ? T("read.stop") : T("read.start"), systemImage: reader.isSpeaking ? "stop.fill" : "speaker.wave.2.fill")
        }
        .buttonStyle(SkyButtonStyle())
    }
}
