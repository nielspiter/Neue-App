import SwiftUI
import SwiftData
import PhotoCore

/// Ein Fund im Album: großer Sticker, Schutzsatz, Erklärung, „Wusstest du?“, Merkmale, Fragen, Rätsel, Aufgabe.
/// Direkt nach dem Einkleben (`isNew`) ist das die nächste Seite, später öffnet man sie aus dem Album.
struct FindDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @State private var reader = ReadAloud()
    @State private var picks: [Int: Int] = [:]
    @State private var stuck = false
    @State private var showDeleteGate = false
    let find: Find
    var isNew = false
    var onDone: (() -> Void)?
    var onAgain: (() -> Void)?

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                stage
                VStack(alignment: .leading, spacing: 28) {
                    head
                    if let analysis = find.analysis { details(analysis) }
                    if !isNew {
                        Button(T("detail.delete")) { showDeleteGate = true }.buttonStyle(QuietButtonStyle())
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity)
                .background(Color.foxPaper)
            }
        }
        .scrollIndicators(.hidden)
        .topBar(find.category.sky)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if isNew { newButtons }
        }
        .background {
            // Oben Himmel, falls die Seite über den Anfang hinaus gezogen wird, sonst Papier.
            VStack(spacing: 0) {
                find.category.sky.frame(height: 240)
                Color.foxPaper
            }
            .ignoresSafeArea()
        }
        .toolbarBackground(find.category.sky, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.55).delay(isNew ? 0.15 : 0)) { stuck = true }
        }
        .onDisappear { reader.stop() }
        .fullScreenCover(isPresented: $showDeleteGate) {
            ParentGated(reason: T("gate.reason.delete"), onCancel: { showDeleteGate = false }) {
                DeleteFindView(name: find.name, onDelete: {
                    showDeleteGate = false
                    remove()
                }, onCancel: { showDeleteGate = false })
            }
        }
    }

    /// Der Sticker in der Landschaft seines Themas.
    private var stage: some View {
        StickerStage(theme: find.category, height: isNew ? 290 : 270) {
            FindSticker(find: find, size: 210)
                .scaleEffect(stuck || !isNew ? 1 : 1.5)
                .opacity(stuck || !isNew ? 1 : 0)
        }
    }

    private var head: some View {
        VStack(spacing: 6) {
            Text(find.name)
                .font(.fox(.largeTitle, .heavy))
                .foregroundStyle(Color.foxInk)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
            Text(isNew ? T("result.saved") : subtitle)
                .font(.fox(.subheadline, .semibold))
                .foregroundStyle(Color.foxQuiet)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }

    private var subtitle: String {
        let day = find.date.shown(.abbreviated)
        return find.timesFound > 1 ? T("detail.times", find.timesFound, day) : day
    }

    @ViewBuilder private func details(_ analysis: FindAnalysis) -> some View {
        let language = analysis.textLanguage
        if let note = analysis.safetyText { WarningBand(level: analysis.effectiveSafety, text: note) }
        if !analysis.explanation.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                Text(analysis.explanation.joined(separator: " "))
                    .font(.fox(.title3, .medium))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                ReadButton(reader: reader, parts: readParts(analysis))
            }
            .foregroundStyle(Color.foxInk)
        }
        if !analysis.funFact.isEmpty {
            section(T("result.fact"), read: [.init(analysis.funFact, language: language)]) {
                Text(analysis.funFact).font(.fox(.title3)).fixedSize(horizontal: false, vertical: true)
            }
        }
        if let features = analysis.features, !features.isEmpty {
            section(T("features.title"), read: features.map { .init($0, language: language) }) {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(features, id: \.self) { feature in
                        Label(feature, systemImage: "checkmark").font(.fox(.title3))
                    }
                }
            }
        }
        if !analysis.followUps.isEmpty {
            section(T("followup.title")) { FollowUpBlock(followUps: analysis.followUps, language: language, reader: reader) }
        }
        if !analysis.quiz.isEmpty {
            section(T("result.quiz")) {
                VStack(alignment: .leading, spacing: 28) {
                    ForEach(Array(analysis.quiz.enumerated()), id: \.offset) { index, item in
                        riddle(item, index: index, language: language)
                    }
                }
            }
        }
        if !analysis.mission.isEmpty {
            section(T("result.mission"), read: [.init(analysis.mission, language: language)]) {
                Text(analysis.mission).font(.fox(.title3)).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func readParts(_ analysis: FindAnalysis) -> [ReadAloud.Part] {
        let texts = [analysis.name] + analysis.explanation
        var parts = texts.map { ReadAloud.Part($0, language: analysis.textLanguage) }
        if let note = analysis.safetyText { parts.append(ReadAloud.Part(note)) }
        return parts
    }

    /// Überschrift, auf Wunsch mit Lautsprecher, darunter der Inhalt. Bewusst ohne Kasten.
    private func section(_ title: String, read: [ReadAloud.Part] = [], @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title).font(.fox(.title2, .heavy)).accessibilityAddTraits(.isHeader)
                Spacer()
                if !read.isEmpty { SpeakerButton { reader.toggle(read) } }
            }
            content()
        }
        .foregroundStyle(Color.foxInk)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func riddle(_ item: QuizQuestion, index: Int, language: String) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                Text(item.question).font(.fox(.title3, .bold)).fixedSize(horizontal: false, vertical: true)
                Spacer()
                SpeakerButton { reader.toggle(([item.question] + item.options).map { .init($0, language: language) }) }
            }
            AnswerArea(options: item.options, correct: item.correct, language: language, pick: picks[index]) { choice in
                picks[index] = choice
                let right = choice == item.correct
                find.quizAsked += 1
                if right { find.quizCorrect += 1 }
                QuizLog.record(right: right)
                try? context.save()
                Achievements.evaluate(context: context, badges: badges)
            }
            if let pick = picks[index] {
                Text(pick == item.correct ? T("quiz.right") : T("quiz.notQuite", item.options[item.correct]))
                    .font(.fox(.headline, .bold))
                    .foregroundStyle(Color.foxQuiet)
            }
        }
    }

    private var newButtons: some View {
        HStack(spacing: 12) {
            Button(T("result.again")) { onAgain?() }.buttonStyle(SkyButtonStyle(height: 60))
            Button(T("result.done")) { onDone?() }.buttonStyle(FoxButtonStyle(height: 60))
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 10)
        .background(Color.foxPaper.ignoresSafeArea())
    }

    private func remove() {
        reader.stop()
        let doomed = find
        Task { @MainActor in
            // Erst schließt sich die Sperre, dann geht es zurück ins Album, und erst dann wird gelöscht:
            // So greift keine offene Ansicht mehr auf den Fund zu.
            try? await Task.sleep(nanoseconds: 500_000_000)
            dismiss()
            try? await Task.sleep(nanoseconds: 600_000_000)
            context.delete(doomed)
            try? context.save()
        }
    }
}

/// Letzte Frage vor dem Löschen eines Fundes (hinter der Elternsperre).
private struct DeleteFindView: View {
    let name: String
    let onDelete: () -> Void
    let onCancel: () -> Void

    var body: some View {
        MessagePage(title: T("detail.delete.title", name), message: T("detail.delete.body"), top: { EmptyView() }, extra: { EmptyView() }, buttons: {
            Button(T("detail.delete.confirm"), action: onDelete).buttonStyle(FoxButtonStyle())
            Button(T("common.cancel"), action: onCancel).buttonStyle(QuietButtonStyle(onScene: true))
        })
    }
}

struct SpeakerButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.foxAccentText)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("read.start"))
    }
}

/// Fragen eines neugierigen Kindes. Die Antworten kamen schon mit dem Ergebnis, darum öffnen sie sofort, auch ohne Internet,
/// und kosten keine Entdeckung.
struct FollowUpBlock: View {
    let followUps: [FollowUp]
    let language: String
    let reader: ReadAloud
    @State private var open: Set<Int> = []

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(followUps.enumerated()), id: \.offset) { index, item in
                if index > 0 { Divider() }
                Button {
                    withAnimation(.snappy) {
                        if open.contains(index) {
                            open.remove(index)
                            reader.stop()
                        } else {
                            open.insert(index)
                            reader.speak([item.question, item.answer].map { .init($0, language: language) })
                        }
                    }
                } label: {
                    HStack(spacing: 12) {
                        Text(item.question)
                            .font(.fox(.title3, .semibold))
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemName: open.contains(index) ? "chevron.up" : "chevron.down")
                            .font(.fox(.headline, .bold))
                            .foregroundStyle(Color.foxAccentText)
                    }
                    .frame(minHeight: 56)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("followup.hint"))
                if open.contains(index) {
                    Text(item.answer)
                        .font(.fox(.title3))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 14)
                        .transition(.opacity)
                }
            }
        }
        .foregroundStyle(Color.foxInk)
    }
}
