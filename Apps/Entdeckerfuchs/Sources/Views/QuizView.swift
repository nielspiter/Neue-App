import SwiftUI
import SwiftData
import PhotoCore

/// Quiz aus dem eigenen Bau: läuft ganz ohne Internet. Kein Zeitdruck, keine Strafe für falsche Antworten.
/// Farbfragen und Vorlesen machen es auch für Kinder spielbar, die noch nicht lesen.
struct QuizView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Find.date, order: .reverse) private var finds: [Find]
    @State private var reader = ReadAloud()
    @State private var round = 0
    @State private var items: [AlbumQuizItem] = []
    @State private var index = 0
    /// Funde dieser Runde, in der Reihenfolge von `AlbumQuizItem.findIndex` (zwei Funde dürfen gleich heißen).
    @State private var roundFinds: [PersistentIdentifier] = []
    @State private var pick: Int?
    @State private var stars = 0
    @ScaledMetric(relativeTo: .title) private var questionSize: CGFloat = 28
    private let profile = FamilyProfile(answers: OnboardingStore.load())
    let onDiscover: () -> Void
    let onParents: () -> Void

    var body: some View {
        Group {
            if items.isEmpty {
                MessagePage(title: T("quiz.empty.title"), message: T("quiz.empty.body"), mood: .calm, top: { PageHeader(onParents: onParents) }, extra: { EmptyView() }, buttons: {
                    Button(action: onDiscover) { PhotoLabel(text: T("home.go")) }.buttonStyle(FoxButtonStyle())
                })
            } else if index < items.count {
                question(items[index])
            } else {
                finished
            }
        }
        .onAppear { if items.isEmpty { start() } }
        .onChange(of: finds.count) { _, _ in if items.isEmpty { start() } }
        .onDisappear { reader.stop() }
    }

    private func start() {
        // Quiz erst ab zwei Funden, sonst käme dieselbe Frage immer wieder.
        guard finds.count >= 2 else {
            items = []
            return
        }
        let source = finds.map { find -> QuizSource in
            let analysis = find.analysis
            return QuizSource(name: find.name, quiz: analysis?.quiz ?? [], hasPicture: find.photo != nil, traits: find.traits,
                              language: analysis?.textLanguage ?? AppLang.effective, category: find.category,
                              group: analysis?.group, isGuess: find.isGuess)
        }
        roundFinds = finds.map(\.persistentModelID)
        // Jeden Tag und jede Runde eine andere, aber feste Reihenfolge.
        let day = Calendar.current.ordinality(of: .day, in: .era, for: .now) ?? 0
        items = AlbumQuiz.build(from: source, count: 5, seed: UInt64(day * 100 + round + 1),
                                favorites: Set(profile.interests.map(\.category)))
        index = 0
        pick = nil
        stars = 0
        readQuestion()
    }

    private func subject(of item: AlbumQuizItem) -> Find? {
        guard roundFinds.indices.contains(item.findIndex) else { return nil }
        return finds.first { $0.persistentModelID == roundFinds[item.findIndex] }
    }

    private func parts(_ item: AlbumQuizItem) -> [ReadAloud.Part] {
        ([item.question] + item.options).map { .init($0, language: item.language) }
    }

    private func readQuestion() {
        guard profile.autoRead, items.indices.contains(index) else { return }
        reader.speak(parts(items[index]))
    }

    private func question(_ item: AlbumQuizItem) -> some View {
        let find = subject(of: item)
        return GeometryReader { proxy in
            // Auf kleinen iPhones wird die Kammer niedriger, damit alle drei Antworten zu sehen sind.
            let room = min(262, max(140, proxy.size.height - 526))
            VStack(spacing: 0) {
                BurrowPage(header: { head }, content: {
                    VStack(spacing: 16) {
                        chamber(find, height: room)
                        VStack(alignment: .leading, spacing: 12) {
                            ask(item)
                            AnswerArea(options: item.options, correct: item.correct, language: item.language, pick: pick,
                                       prize: find.map { StickerCache.image(for: $0) }, onHold: { option in
                                reader.speak([.init(item.options[option], language: item.language)])
                            }) { choice in
                                answer(item, choice: choice)
                            }
                            if pick == nil {
                                Text(T("quiz.hold"))
                                    .font(.fox(.footnote, .semibold))
                                    .foregroundStyle(Color.foxInk)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(maxWidth: .infinity)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .padding(.horizontal, 8)
                    }
                    .padding(.top, -10)
                })
                if pick != nil { resultBar(item) }
            }
        }
        .topBar(.burrowSky)
    }

    private var head: some View {
        VStack(spacing: 0) {
            PageHeader(title: T("tab.quiz"), onParents: onParents)
            steps
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 22)
                .padding(.vertical, 6)
        }
    }

    /// Der Fund steht auf dem Boden der Kammer, daneben sitzt der Fuchs und rätselt mit. Nach der richtigen Antwort springt er vor Freude.
    private func chamber(_ find: Find?, height: CGFloat) -> some View {
        let right = pick != nil && items.indices.contains(index) && pick == items[index].correct
        let pose: FoxView.Pose = right ? .leap : .back
        let fox = height * (right ? 0.52 : 0.4)
        // Die Pfoten liegen etwas über dem unteren Rand der Zeichnung.
        let sink = pose.foot * fox / pose.box.width
        return VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: 0) {
                if let find {
                    FindSticker(find: find, size: height * 0.66, standing: true)
                        .frame(maxWidth: .infinity)
                } else {
                    Spacer(minLength: 0)
                }
                FoxView(pose: pose, width: fox, look: CGPoint(x: 1, y: -0.4), mirrored: right)
                    .padding(.bottom, -sink)
            }
            DenFloor()
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
        .frame(maxHeight: .infinity, alignment: .bottom)
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .chamber(seed: 5)
    }

    private func ask(_ item: AlbumQuizItem) -> some View {
        let text = Text(item.question)
            .font(.system(size: questionSize, weight: .heavy, design: .rounded))
            .foregroundStyle(Color.foxInk)
            .accessibilityAddTraits(.isHeader)
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                text.lineLimit(1)
                Spacer(minLength: 0)
                ReadCapsule(reader: reader, parts: parts(item), onEarth: true).fixedSize()
            }
            VStack(alignment: .leading, spacing: 10) {
                text.fixedSize(horizontal: false, vertical: true)
                ReadCapsule(reader: reader, parts: parts(item), onEarth: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Erst nach der Antwort: ob sie stimmt und der Knopf zur nächsten Frage.
    private func resultBar(_ item: AlbumQuizItem) -> some View {
        EarthFooter(spacing: 8) {
            Text(feedback(item) ?? " ")
                .font(.fox(.headline, .bold))
                .foregroundStyle(Color.foxInk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button(T(index + 1 < items.count ? "quiz.next" : "quiz.finish"), action: next)
                .buttonStyle(FoxButtonStyle(height: 60))
        }
        .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
    }

    /// Kleine Punkte: wie viele Fragen noch kommen.
    private var steps: some View {
        HStack(spacing: 8) {
            ForEach(items.indices, id: \.self) { step in
                Circle()
                    .fill(step <= index ? Color.foxOrange : Color.stone)
                    .frame(width: 10, height: 10)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("quiz.step", index + 1, items.count))
    }

    private func feedback(_ item: AlbumQuizItem) -> String? {
        pick.map { $0 == item.correct ? T("quiz.right") : T("quiz.notQuite", item.options[item.correct]) }
    }

    private func answer(_ item: AlbumQuizItem, choice: Int) {
        let right = choice == item.correct
        withAnimation { pick = choice }
        if right { stars += 1 }
        QuizLog.record(right: right)
        if let find = subject(of: item) {
            find.quizAsked += 1
            if right { find.quizCorrect += 1 }
            try? context.save()
        }
        Achievements.evaluate(context: context, badges: badges)
        if profile.autoRead {
            let answerPart = ReadAloud.Part(item.options[item.correct], language: item.language)
            reader.speak(right ? [answerPart, .init(T("quiz.right"))] : [.init(T("quiz.notQuite", "")), answerPart])
        } else {
            reader.speak([.init(item.options[choice], language: item.language)])
        }
    }

    private func next() {
        withAnimation {
            pick = nil
            index += 1
        }
        if index < items.count { readQuestion() } else { reader.stop() }
    }

    private var finished: some View {
        DenPage(title: T("quiz.done", stars, items.count), pose: .leap, top: { PageHeader(onParents: onParents) }, extra: {
            HStack(spacing: 8) {
                ForEach(items.indices, id: \.self) { step in
                    Image(systemName: "star.fill")
                        .font(.fox(.title, .bold))
                        .foregroundStyle(step < stars ? Color.foxOrange : Color.foxLine)
                }
            }
            .accessibilityHidden(true)
        }, buttons: {
            Button(T("quiz.again")) {
                round += 1
                start()
            }
            .buttonStyle(FoxButtonStyle())
        })
    }
}

/// Antworten: drei Farbfelder nebeneinander, wenn alle Antworten Farben sind, sonst kleine Kammern untereinander, durch Gänge verbunden.
/// Nach der Antwort liegt der Fund in der richtigen Kammer.
/// Falsch ist nicht schlimm: Die richtige Antwort bekommt den Haken.
struct AnswerArea: View {
    let options: [String]
    let correct: Int
    let language: String
    let pick: Int?
    /// In einer hellen Kammer brauchen die Knöpfe eine eigene Farbe.
    var inRoom = false
    /// Der Fund, um den es geht.
    var prize: UIImage?
    /// Antwort länger gedrückt: nur vorlesen, nicht wählen.
    var onHold: ((Int) -> Void)?
    /// Eine Antwort wurde gerade vorgelesen: Das Loslassen danach wählt sie nicht.
    @State private var held = false
    /// Wer das hier bekommt, liest die angetippte Antwort auch vor. Alle Antworten liest „Vorlesen“ neben der Frage.
    let onPick: (Int) -> Void

    var body: some View {
        if let colors = KidColor.all(options, language: language) {
            HStack(alignment: .top, spacing: 12) {
                ForEach(options.indices, id: \.self) { index in
                    button(index) { swatch(colors[index], title: options[index], index: index) }
                }
            }
            .frame(maxWidth: .infinity)
        } else {
            VStack(spacing: inRoom ? 12 : Self.gap) {
                ForEach(options.indices, id: \.self) { index in
                    button(index) { wide(options[index], index: index) }
                }
            }
        }
    }

    private static let gap: CGFloat = 18

    private func button(_ index: Int, @ViewBuilder label: () -> some View) -> some View {
        Button {
            guard pick == nil, !held else { return }
            if index == correct { Haptics.success() } else { Haptics.tap() }
            onPick(index)
        } label: {
            label()
        }
        .buttonStyle(HoldButtonStyle(held: $held) { onHold?(index) })
        .accessibilityLabel(options[index])
        .accessibilityAddTraits(pick != nil && index == correct ? [.isSelected] : [])
    }

    private func swatch(_ color: KidColor, title: String, index: Int) -> some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(color.color)
                .overlay {
                    if color == .white || color == .black {
                        RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Color.foxLine, lineWidth: 2)
                    }
                }
                .overlay {
                    if let mark = mark(index) {
                        Image(systemName: mark)
                            .font(.system(size: 40, weight: .heavy))
                            .foregroundStyle(color.needsDarkMark ? Color.black.opacity(0.75) : Color.white)
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: 104)
            Text(title)
                .font(.fox(.headline, .bold))
                .foregroundStyle(Color.foxInk)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .opacity(isFaded(index) ? 0.35 : 1)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }

    private func wide(_ title: String, index: Int) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.fox(.title2, .heavy))
                .multilineTextAlignment(.center)
                // Ein einzelnes Wort bricht nie um, es wird kleiner.
                .lineLimit(title.contains(" ") ? nil : 1)
                .minimumScaleFactor(0.5)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
            if pick != nil, index == correct, let prize { StickerImage(image: prize, size: 42, alignment: .bottom, grounded: true).transition(.scale) }
            if let mark = mark(index) { Image(systemName: mark).font(.fox(.title3, .heavy)) }
        }
        .foregroundStyle(Color.foxInk)
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 68)
        .opacity(isFaded(index) ? 0.45 : 1)
        .background {
            if inRoom {
                RoundedRectangle(cornerRadius: 34, style: .continuous).fill(Color.foxSky).opacity(isFaded(index) ? 0.45 : 1)
            } else {
                ChamberBackground(seed: 5 + index)
            }
        }
        .contentShape(Rectangle())
    }

    private func mark(_ index: Int) -> String? {
        guard let pick else { return nil }
        if index == correct { return "checkmark" }
        return index == pick ? "arrow.uturn.backward" : nil
    }

    private func isFaded(_ index: Int) -> Bool { pick != nil && index != correct }
}

/// Kurz tippen wählt, länger drücken ruft `onHold`. Rollt das Kind die Seite, endet der Druck von selbst.
private struct HoldButtonStyle: ButtonStyle {
    @Binding var held: Bool
    let onHold: () -> Void

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.75 : 1)
            .task(id: configuration.isPressed) { await follow(configuration.isPressed) }
    }

    @MainActor
    private func follow(_ pressed: Bool) async {
        // Auch nach dem Loslassen kurz warten: Der Knopf meldet den Tipp erst danach.
        try? await Task.sleep(nanoseconds: pressed ? 450_000_000 : 300_000_000)
        guard !Task.isCancelled else { return }
        if pressed {
            held = true
            Haptics.tick()
            onHold()
        } else if held {
            held = false
        }
    }
}
