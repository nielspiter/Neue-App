import SwiftUI
import SwiftData
import PhotoCore

/// Quiz aus dem eigenen Album: läuft ganz ohne Internet. Kein Zeitdruck, keine Strafe für falsche Antworten.
struct QuizView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Find.date, order: .reverse) private var finds: [Find]
    @State private var reader = ReadAloud()
    @State private var round = 0
    @State private var items: [AlbumQuizItem] = []
    @State private var index = 0
    @State private var pick: Int?
    @State private var stars = 0
    let onDiscover: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if finds.count < 2 {
                        EmptyStateView(systemImage: "questionmark.bubble.fill", title: T("quiz.empty.title"),
                                       message: T("quiz.empty.body"), actionTitle: T("home.discover"), action: onDiscover)
                            .padding(.top, 30)
                    } else if index >= items.count, !items.isEmpty {
                        finished
                    } else if index < items.count {
                        question(items[index])
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle(T("tab.quiz"))
            .onAppear { if items.isEmpty { start() } }
            .onChange(of: finds.count) { _, _ in if items.isEmpty { start() } }
            .onDisappear { reader.stop() }
        }
    }

    private func start() {
        // Nur Funde, die nicht bloß vermutet sind: Eine Vermutung wird nie als richtige Quiz-Antwort abgefragt (Nr. 37).
        let source = finds.filter(\.isQuizzable).compactMap { find -> (name: String, quiz: [QuizQuestion])? in
            (find.name, find.analysis?.quiz ?? [])
        }
        let seed = UInt64(bitPattern: Int64(DailyAllowance.dayStamp().hashValue)) &+ UInt64(round)
        items = AlbumQuiz.build(from: source, count: 5, seed: seed)
        index = 0
        pick = nil
        stars = 0
    }

    private func question(_ item: AlbumQuizItem) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            ProgressView(value: Double(index), total: Double(max(items.count, 1)))
                .tint(theme.accent)
            if let find = finds.first(where: { $0.name == item.findName }), item.id.hasPrefix("p") {
                HStack { Spacer(); FindThumb(find: find, size: 140); Spacer() }
            }
            HStack(alignment: .top) {
                Text(item.question).font(theme.heading(.title2))
                Spacer()
                Button { reader.speak([item.question] + item.options) } label: {
                    Image(systemName: "speaker.wave.2.circle.fill").font(.largeTitle)
                }
                .accessibilityLabel(T("read.start"))
                .tint(theme.accent)
            }
            QuizBlock(question: "", options: item.options, correct: item.correct, pick: Binding(
                get: { pick },
                set: { value in
                    pick = value
                    if value == item.correct { stars += 1 }
                    record(item: item, right: value == item.correct)
                }
            ), onRead: { reader.speak(item.options) })
            if pick != nil {
                Button(T("quiz.next")) {
                    withAnimation {
                        pick = nil
                        index += 1
                    }
                }
                .buttonStyle(.primary)
            }
        }
    }

    private var finished: some View {
        VStack(spacing: 18) {
            FoxView(size: 130)
            Text(T("quiz.done", stars, items.count)).font(theme.heading(.title)).multilineTextAlignment(.center)
            HStack(spacing: 6) {
                ForEach(0..<items.count, id: \.self) { i in
                    Image(systemName: i < stars ? "star.fill" : "star").foregroundStyle(.yellow).font(.title)
                }
            }
            Text(T("quiz.done.body")).font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Button(T("quiz.again")) {
                round += 1
                start()
            }
            .buttonStyle(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 20)
    }

    private func record(item: AlbumQuizItem, right: Bool) {
        guard let find = finds.first(where: { $0.name == item.findName }) else { return }
        find.quizAsked += 1
        if right { find.quizCorrect += 1 }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}
