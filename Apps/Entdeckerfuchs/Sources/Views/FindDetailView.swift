import SwiftUI
import SwiftData
import PhotoCore

/// Ein Fund im Bau: groß in seiner Kammer, darunter Schutzsatz, Erklärung, „Wusstest du?“, Merkmale, Fragen, Rätsel, Aufgabe.
/// Direkt nach dem Heimtragen (`isNew`) fällt er durch den Gang herein, später öffnet man die Seite aus dem Bau.
struct FindDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(BadgeStore.self) private var badges
    @State private var reader = ReadAloud()
    @State private var picks: [Int: Int] = [:]
    @State private var stuck = false
    @State private var showDeleteGate = false
    @State private var showWrong = false
    @State private var saveFailed = false
    /// Ein zweiter Tipp auf „Löschen“ träfe einen schon gelöschten Fund.
    @State private var isRemoving = false
    let find: Find
    var isNew = false
    var onDone: (() -> Void)?
    var onAgain: (() -> Void)?

    /// Frisch heimgetragen etwas kleiner: So stehen „Vorlesen“ und die ersten Sätze ganz über den zwei Knöpfen.
    private var stickerSize: CGFloat { isNew ? 140 : 190 }

    /// Alles über der Kammer mit dem Namen: Kopfzeile 8, Wiese 44, Kammer mit Fund (Ränder 50 und Boden), Abstand 20.
    private func fold(in height: CGFloat) -> CGFloat? {
        guard isNew else { return nil }
        let above = 122 + stickerSize + DenFloor.height
        return height - above - FoldStack.fade
    }

    var body: some View {
        GeometryReader { area in
            page(fold: fold(in: area.size.height))
        }
        .topBar(.burrowSky)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if isNew { newButtons }
        }
        .toolbarBackground(Color.burrowSky, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear {
            guard isNew, !stuck else { return }
            if reduceMotion {
                withAnimation(.easeInOut(duration: 0.3)) { stuck = true }
            } else {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.62).delay(0.15)) { stuck = true }
                // Spürbar, wenn er unten ankommt.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { Haptics.tap() }
            }
        }
        .onDisappear { reader.stop() }
        .saveAlert($saveFailed)
        .sheet(isPresented: $showWrong) {
            if let analysis = find.analysis {
                WrongNameSheet(analysis: analysis, canReask: false, renameNote: "result.wrong.noteDen", onRename: { name in
                    reader.stop()
                    find.rename(to: name)
                    if !context.keep(tells: false) { saveFailed = true }
                })
            }
        }
        .fullScreenCover(isPresented: $showDeleteGate) {
            ParentGated(reason: T("gate.reason.delete"), onCancel: { showDeleteGate = false }) {
                DeleteFindView(name: find.shownName, onDelete: {
                    showDeleteGate = false
                    remove()
                }, onCancel: { showDeleteGate = false })
            }
        }
    }

    private func page(fold: CGFloat?) -> some View {
        BurrowPage(header: { Color.clear.frame(height: 8) }, content: {
            VStack(spacing: 20) {
                stage
                // Frisch heimgetragen endet die Kammer über den Knöpfen, der Rest liegt in der nächsten darunter.
                FoldRooms(seed: 8, fold: fold, spacing: isNew ? 20 : 28, top: isNew ? 30 : 36) {
                    head
                    if let analysis = find.analysis {
                        details(analysis)
                        honesty
                    }
                    if !isNew {
                        Button(T("detail.delete")) { showDeleteGate = true }.buttonStyle(QuietButtonStyle())
                    }
                }
            }
        })
    }

    /// Der Fund in seiner Kammer, durch den Gang mit der Wiese verbunden.
    private var stage: some View {
        let landed = stuck || !isNew
        return FindSticker(find: find, size: stickerSize, standing: true)
            .scaleEffect(landed || reduceMotion ? 1 : 0.4)
            .offset(y: landed || reduceMotion ? 0 : -210)
            .opacity(landed ? 1 : 0)
            .frame(maxWidth: .infinity)
            .background(alignment: .bottomLeading) {
                DenDrawing(parts: DenArt.parts(for: find.category), width: 58)
            }
            .padding(.bottom, DenFloor.height)
            .background(alignment: .bottom) { DenFloor() }
            .padding(.horizontal, 22)
            .padding(.top, 26)
            .padding(.bottom, 24)
            .chamber(seed: 4)
            .tunnelUp(seed: 4, width: 50, fromChamber: false)
            .zIndex(1)
    }

    private var head: some View {
        VStack(spacing: 6) {
            Text(find.shownName)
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

    /// Wie auf der Ergebnis-Seite: wie sicher der Name ist, der KI-Hinweis und „Das stimmt nicht“.
    private var honesty: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(find.certaintyText)
                .font(.fox(.footnote, .semibold))
                .foregroundStyle(Color.foxQuiet)
                .fixedSize(horizontal: false, vertical: true)
            Button { showWrong = true } label: {
                Text(T("result.wrong"))
                    .font(.fox(.footnote, .bold))
                    .underline()
                    .foregroundStyle(Color.foxQuiet)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var subtitle: String {
        let day = find.date.shown(.abbreviated)
        return find.timesFound > 1 ? T("detail.times", find.timesFound, day) : day
    }

    @ViewBuilder private func details(_ analysis: FindAnalysis) -> some View {
        let language = analysis.textLanguage
        if let note = analysis.safetyText { SafetyLine(level: analysis.effectiveSafety, text: note) }
        if isNew, !analysis.explanation.isEmpty {
            // Frisch gefunden: Vorlesen zuerst, dann Satz für Satz.
            ReadCapsule(reader: reader, parts: readParts(analysis))
            ForEach(analysis.explanation, id: \.self) { sentence in
                Text(sentence)
                    .font(.fox(.title3, .medium))
                    .foregroundStyle(Color.foxInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else if !analysis.explanation.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                Text(analysis.explanation.joined(separator: " "))
                    .font(.fox(.title3, .medium))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                ReadCapsule(reader: reader, parts: readParts(analysis))
            }
            .foregroundStyle(Color.foxInk)
        } else {
            // Ohne Erklärung (nur umbenannt oder unbekannt): Name und Schutzsatz gibt es trotzdem zum Hören.
            ReadCapsule(reader: reader, parts: readParts(analysis))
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
        if !analysis.quiz.isEmpty, !find.isGuess {
            section(T("result.quiz")) {
                VStack(alignment: .leading, spacing: 28) {
                    ForEach(Array(analysis.quiz.enumerated()), id: \.offset) { index, item in
                        riddle(item, index: index, language: language)
                    }
                }
            }
        }
        // Die Aufgabe kommt aus der festen Liste der App, nie von der KI.
        let task = FindTask.pick(for: analysis)
        section(T("result.mission"), read: task.spoken.map { .init($0) }) {
            VStack(alignment: .leading, spacing: 6) {
                Text(task.title).font(.fox(.title3)).fixedSize(horizontal: false, vertical: true)
                Text(T("task.adult")).font(.fox(.footnote, .semibold)).foregroundStyle(Color.foxQuiet)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func readParts(_ analysis: FindAnalysis) -> [ReadAloud.Part] {
        // Der Schutzsatz kommt gleich nach dem Namen: Wer nicht zu Ende hört, hat ihn trotzdem gehört.
        var parts = find.isGuess ? [ReadAloud.Part(find.shownName)] : [ReadAloud.Part(analysis.name, language: analysis.textLanguage)]
        if let note = analysis.safetyText { parts.append(ReadAloud.Part(note)) }
        return parts + analysis.explanation.map { ReadAloud.Part($0, language: analysis.textLanguage) }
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
            AnswerArea(options: item.options, correct: item.correct, language: language, pick: picks[index], inRoom: true, onHold: { option in
                reader.speak([.init(item.options[option], language: language)])
            }) { choice in
                picks[index] = choice
                reader.speak([.init(item.options[choice], language: language)])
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
        EarthFooter {
            HStack(spacing: 12) {
                Button(T("result.again")) { onAgain?() }.buttonStyle(SkyButtonStyle(height: 60, onEarth: true))
                Button(T("result.done")) { onDone?() }.buttonStyle(FoxButtonStyle(height: 60))
            }
        }
    }

    private func remove() {
        guard !isRemoving else { return }
        isRemoving = true
        reader.stop()
        let doomed = find
        Task { @MainActor in
            // Erst schließt sich die Sperre, dann geht es zurück in den Bau, und erst dann wird gelöscht:
            // So greift keine offene Ansicht mehr auf den Fund zu.
            try? await Task.sleep(nanoseconds: 500_000_000)
            dismiss()
            try? await Task.sleep(nanoseconds: 600_000_000)
            context.delete(doomed)
            context.keep()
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
            // Behalten ist der auffällige Knopf, Löschen nie.
            Button(T("common.cancel"), action: onCancel).buttonStyle(FoxButtonStyle())
            Button(T("detail.delete.confirm"), role: .destructive, action: onDelete).buttonStyle(SkyButtonStyle(onEarth: true))
        })
    }
}

struct SpeakerButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "speaker.wave.2")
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
