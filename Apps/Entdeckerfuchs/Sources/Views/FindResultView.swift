import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis: erst groß, was der Fuchs erkannt hat (und wie sicher), dann Schutzsatz, Erklärung zum Vorlesen,
/// "Wusstest du?", Mini-Quiz und als nächster Schritt die Entdecker-Aufgabe. Unten: ins Album kleben.
struct FindResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @State private var reader = ReadAloud()

    let image: UIImage
    let analysis: FindAnalysis
    let profile: FamilyProfile
    let keepPhoto: Bool
    let isDemo: Bool
    let onAgain: () -> Void
    /// Mit dem Hinweis der Familie neu auswerten (zählt nicht als neue Entdeckung).
    var onReask: ((String) -> Void)? = nil
    let onDone: (_ saved: Bool) -> Void

    /// Antwort auf "Schau mal genau hin" (nil = noch nicht beantwortet).
    @State private var lookAnswer: Bool?
    @State private var quizPicks: [Int: Int] = [:]
    @State private var saved = false
    @State private var showWrong = false
    @State private var correctedName = ""

    private var safety: SafetyLevel { analysis.effectiveSafety }
    /// Wenn das Kind "nein" sagt, nimmt der Fuchs die zweite Vermutung.
    private var shownName: String {
        if !correctedName.isEmpty { return correctedName }
        if lookAnswer == false, !analysis.alternative.isEmpty { return analysis.alternative }
        return analysis.displayName
    }

    var body: some View {
        if !analysis.isUsable {
            RefusalView(
                title: analysis.subjectKind == "person" ? T("person.title") : analysis.subjectKind == "unsuitable" ? T("unsuitable.title") : T("unclear.title"),
                message: analysis.refusal.isEmpty ? T("unclear.body") : analysis.refusal,
                retake: onAgain, close: { onDone(false) }
            )
        } else {
            content
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                if let note = SafetyRules.note(for: safety, aiNote: analysis.safetyNote) {
                    safetyCard(note)
                }
                if analysis.certainty != .sure, !analysis.lookCloser.isEmpty, correctedName.isEmpty {
                    lookCloserCard
                }
                explanationCard
                if let features = analysis.features, !features.isEmpty {
                    FeatureChips(features: features)
                }
                if !analysis.funFact.isEmpty { funFactCard }
                if !analysis.followUps.isEmpty {
                    FollowUpBlock(followUps: analysis.followUps, reader: reader, bigText: profile.ageBand == .small)
                }
                if !analysis.quiz.isEmpty { quizCard }
                if !analysis.mission.isEmpty { missionCard }
                Text(T("result.ai"))
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                Button { showWrong = true } label: {
                    Label(T("result.wrong"), systemImage: "hand.thumbsdown")
                }
                .font(theme.font(.subheadline))
                .foregroundStyle(.secondary)
                Color.clear.frame(height: 110)
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
        .screenBackground()
        .overlay(alignment: .bottom) { bottomBar }
        .onAppear {
            if profile.autoRead { reader.speak(readParts) }
        }
        .onDisappear { reader.stop() }
        .alert(T("result.wrong.title"), isPresented: $showWrong) {
            TextField(T("result.wrong.placeholder"), text: $correctedName)
            Button(T("common.ok")) {}
            if let onReask {
                Button(T("result.wrong.reask")) {
                    let hint = correctedName
                    correctedName = ""
                    if !hint.trimmingCharacters(in: .whitespaces).isEmpty { onReask(hint) }
                }
            }
            Button(T("common.cancel"), role: .cancel) { correctedName = "" }
        } message: {
            Text(T("result.wrong.message"))
        }
    }

    private var readParts: [String] {
        var parts = [T("result.read.intro", shownName)]
        if let note = SafetyRules.note(for: safety, aiNote: analysis.safetyNote) { parts.append(note) }
        parts += analysis.explanation
        return parts
    }

    // MARK: Teile

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack(alignment: .bottomTrailing) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 118, height: 118)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(theme.accent, lineWidth: 4))
                StickerView(category: analysis.kind, size: 40).offset(x: 6, y: 6)
            }
            VStack(alignment: .leading, spacing: 6) {
                if isDemo { DemoPill() }
                Text(T(analysis.certainty == .sure ? "result.sure" : analysis.certainty == .fairlySure ? "result.fairly" : "result.guess"))
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(shownName)
                    .font(theme.heading(.largeTitle))
                    .minimumScaleFactor(0.6)
                    .lineLimit(3)
                    .accessibilityAddTraits(.isHeader)
                Label(analysis.certainty.title, systemImage: analysis.certainty.symbol)
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(theme.accentSecondary)
            }
            Spacer(minLength: 0)
        }
    }

    private func safetyCard(_ note: String) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 4) {
                Text(safety.title).font(theme.font(.headline, weight: .heavy))
                Text(note).font(theme.font(.body))
            }
        } icon: {
            Image(systemName: safety.symbol).font(.title2)
        }
        .foregroundStyle(Color(hex: 0x7A3300))
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(hex: 0xFFE2B8), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var lookCloserCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(T("result.look"), systemImage: "magnifyingglass")
                .font(theme.heading(.headline))
            Text(analysis.lookCloser).font(theme.font(.title3, weight: .semibold))
            HStack(spacing: 12) {
                answerButton(T("common.yes"), value: true)
                answerButton(T("common.no"), value: false)
            }
            if let answer = lookAnswer {
                Text(answer ? T("result.look.yes") : (analysis.alternative.isEmpty ? T("result.look.noAlt") : T("result.look.no", analysis.alternative)))
                    .font(theme.font(.body))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .cardSurface()
    }

    private func answerButton(_ title: String, value: Bool) -> some View {
        Button {
            Haptics.tap()
            withAnimation { lookAnswer = value }
        } label: {
            Text(title)
                .font(theme.font(.title3, weight: .bold))
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(lookAnswer == value ? theme.accent : theme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                .foregroundStyle(lookAnswer == value ? .white : theme.accent)
        }
        .buttonStyle(.plain)
    }

    private var explanationCard: some View {
        HStack(alignment: .top, spacing: 12) {
            FoxView(size: 54)
            FoxBubble {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(analysis.explanation.enumerated()), id: \.offset) { _, sentence in
                        Text(sentence).font(theme.font(profile.ageBand == .small ? .title3 : .body))
                    }
                    Button { reader.toggle(readParts) } label: {
                        Label(reader.isSpeaking ? T("read.stop") : T("read.start"),
                              systemImage: reader.isSpeaking ? "stop.circle.fill" : "speaker.wave.2.circle.fill")
                            .font(theme.font(.headline, weight: .bold))
                    }
                    .tint(theme.accent)
                }
            }
        }
    }

    private var funFactCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(T("result.fact"), systemImage: "lightbulb.max.fill")
                .font(theme.heading(.headline))
                .foregroundStyle(theme.accentSecondary)
            Text(analysis.funFact).font(theme.font(.body))
            Button { reader.speak([analysis.funFact]) } label: {
                Label(T("read.start"), systemImage: "speaker.wave.2.fill").font(theme.font(.subheadline, weight: .semibold))
            }
            .tint(theme.accentSecondary)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    private var quizCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(T("result.quiz"), systemImage: "questionmark.bubble.fill").font(theme.heading(.title3))
            ForEach(Array(analysis.quiz.enumerated()), id: \.offset) { index, q in
                QuizBlock(question: q.question, options: q.options, correct: q.correct, pick: Binding(
                    get: { quizPicks[index] },
                    set: { quizPicks[index] = $0 }
                ), onRead: { reader.speak([q.question] + q.options) })
            }
        }
        .padding(18)
        .cardSurface()
    }

    private var missionCard: some View {
        HStack(spacing: 14) {
            Image(systemName: "flag.checkered")
                .font(.title)
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(theme.gradient, in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 4) {
                Text(T("result.mission")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                Text(analysis.mission).font(theme.font(.headline, weight: .bold))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    private var bottomBar: some View {
        VStack(spacing: 8) {
            Button {
                save()
            } label: {
                Label(saved ? T("result.saved") : T("result.save"), systemImage: saved ? "checkmark.seal.fill" : "book.closed.fill")
            }
            .buttonStyle(.primary)
            .disabled(saved)
            HStack {
                Button(T("result.again"), action: onAgain)
                Spacer()
                Button(T("result.done")) { onDone(saved) }
            }
            .font(theme.font(.body, weight: .semibold))
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(.bar)
    }

    // MARK: Speichern

    private func save() {
        var final = analysis
        final = Self.finalized(final, correctedName: correctedName, lookAnswer: lookAnswer)
        // Gleiches Ding = gleicher Album-Eintrag: vorhandenen Fund mit gleichem Namen auffrischen.
        let name = final.name
        let existing = (try? context.fetch(FetchDescriptor<Find>(predicate: #Predicate { $0.name == name }))) ?? []
        let photo = keepPhoto ? ImagePrep.thumbnailJPEG(image) : nil
        let find: Find
        if let first = existing.first {
            find = first
            find.date = .now
            find.merge(certainty: final.certainty)
            if photo != nil { find.photo = photo }
        } else {
            find = Find(analysis: final, photo: photo)
            context.insert(find)
        }
        let answered = quizPicks.count
        let right = quizPicks.filter { analysis.quiz.indices.contains($0.key) && analysis.quiz[$0.key].correct == $0.value }.count
        find.quizAsked += answered
        find.quizCorrect += right
        try? context.save()
        Haptics.success()
        withAnimation { saved = true }
        Achievements.evaluate(context: context, badges: badges)
    }

    /// Was gespeichert wird (Nr. 37): Ein von Eltern oder Kind eingetragener Name gilt als bestätigt („sicher“).
    /// „Nein“ beim Nachschauen nimmt die zweite Vermutung der KI, und die bleibt eine Vermutung.
    static func finalized(_ analysis: FindAnalysis, correctedName: String, lookAnswer: Bool?) -> FindAnalysis {
        var final = analysis
        let corrected = correctedName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !corrected.isEmpty {
            final.name = corrected
            final.displayName = corrected
            final.confidence = Certainty.sure.rawValue
        } else if lookAnswer == false, !analysis.alternative.isEmpty {
            final.displayName = analysis.alternative
            final.name = stripArticle(analysis.alternative)
            final.confidence = Certainty.guess.rawValue
        }
        return final
    }

    /// "ein Marienkäfer" → "Marienkäfer" (für den Album-Namen der zweiten Vermutung).
    static func stripArticle(_ text: String) -> String {
        let articles = ["ein ", "eine ", "einen ", "a ", "an ", "the ", "der ", "die ", "das "]
        let lower = text.lowercased()
        for a in articles where lower.hasPrefix(a) {
            return String(text.dropFirst(a.count))
        }
        return text
    }
}

/// Eine Quizfrage mit großen Antwort-Knöpfen. Falsch ist nicht schlimm: Die richtige Antwort wird gezeigt.
struct QuizBlock: View {
    @Environment(\.theme) private var theme
    let question: String
    let options: [String]
    let correct: Int
    @Binding var pick: Int?
    let onRead: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !question.isEmpty {
                HStack(alignment: .top) {
                    Text(question).font(theme.font(.headline, weight: .semibold))
                    Spacer()
                    Button(action: onRead) { Image(systemName: "speaker.wave.2.fill") }
                        .accessibilityLabel(T("read.start"))
                        .tint(theme.accent)
                }
            }
            ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                Button {
                    guard pick == nil else { return }
                    index == correct ? Haptics.success() : Haptics.tap()
                    withAnimation { pick = index }
                } label: {
                    HStack {
                        Text(option).font(theme.font(.body, weight: .semibold))
                        Spacer()
                        if pick != nil, index == correct {
                            Image(systemName: "star.fill").foregroundStyle(.yellow)
                        } else if pick == index {
                            Image(systemName: "arrow.uturn.left.circle").foregroundStyle(.secondary)
                        }
                    }
                    .padding(12)
                    .background(background(for: index), in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
            if let pick {
                Text(pick == correct ? T("quiz.right") : T("quiz.notQuite", options[correct]))
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func background(for index: Int) -> Color {
        guard let pick else { return theme.accent.opacity(0.08) }
        if index == correct { return Color.green.opacity(0.22) }
        if index == pick { return Color.gray.opacity(0.18) }
        return theme.accent.opacity(0.05)
    }
}
