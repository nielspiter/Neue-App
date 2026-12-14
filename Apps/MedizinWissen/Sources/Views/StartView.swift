import SwiftUI
import SwiftData
import PhotoCore

/// Start „Lernen“: große Zahl fälliger Karten mit Minuten-Plan, Stapel-Kante (Höhe = fällige Karten)
/// und Prüfungs-Lineal (Markenzeichen, entwuerfe/bewertung.md Start 2).
struct StartView: View {
    let onScan: () -> Void
    @Query(sort: \StudyCard.due) private var cards: [StudyCard]
    @Query(sort: \Deck.created, order: .reverse) private var decks: [Deck]
    @State private var session: LearnSession?

    private var due: [StudyCard] { Repetition.dueCards(cards) }
    private var exam: Date? { StudyPlan.exam() }
    private var goal: Int { StudyPlan.dailyMinutes() }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(Date.now.local(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.muted)
                    if cards.isEmpty {
                        empty
                    } else {
                        todayField
                        if let exam { ExamRuler(exam: exam) }
                        deckList
                    }
                    Text(T("disclaimer.short"))
                        .font(.footnote)
                        .foregroundStyle(Palette.muted)
                }
                .padding(20)
                .padding(.bottom, 80)
            }
            .bogenHintergrund()
            .navigationTitle(T("start.title"))
        }
        .fullScreenCover(item: $session) { session in
            LearnView(cards: session.cards, onClose: { self.session = nil })
        }
    }

    private var todayField: some View {
        HStack(alignment: .bottom, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("start.due"))
                    .font(.headline)
                    .foregroundStyle(Palette.ink)
                Text("\(due.count)")
                    .font(.system(size: 72, weight: .bold, design: .monospaced))
                    .foregroundStyle(Palette.blue)
                    .accessibilityLabel(T("start.due.a11y", due.count))
                Text(due.isEmpty ? T("start.done") : T("start.minutes", Repetition.minutes(for: due), goal))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                if !due.isEmpty {
                    Button(T("start.learn")) {
                        session = LearnSession(cards: Repetition.dueCards(cards, limit: max(10, goal * 3)))
                    }
                    .buttonStyle(.primary)
                    .padding(.top, 8)
                }
            }
            Spacer(minLength: 0)
            StackEdge(count: due.count)
        }
        .bogenFeld(padding: 18)
    }

    private var deckList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("start.decks")).font(.headline).foregroundStyle(Palette.ink)
            ForEach(decks.prefix(4)) { deck in
                let deckDue = Repetition.dueCards(deck.cards)
                Button {
                    session = LearnSession(cards: deckDue.isEmpty ? deck.cards.shuffled() : deckDue)
                } label: {
                    HStack(spacing: 12) {
                        Kaestchen(state: deckDue.isEmpty ? .crossed : .empty, size: 20)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(deck.title).font(.body.weight(.semibold)).foregroundStyle(Palette.ink).lineLimit(2)
                            Text(Subjects.title(deck.subject)).font(.caption).foregroundStyle(Palette.muted)
                        }
                        Spacer()
                        Text("\(deckDue.count)").font(Palette.number(.body)).foregroundStyle(deckDue.isEmpty ? Palette.muted : Palette.blue)
                    }
                    .bogenFeld(padding: 12)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("start.deck.a11y", deck.title, deckDue.count))
            }
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                ForEach(0..<5, id: \.self) { i in Kaestchen(state: i == 0 ? .crossed : .empty, size: 26) }
            }
            Text(T("start.empty.title")).font(.title2.weight(.heavy)).foregroundStyle(Palette.ink)
            Text(T("start.empty.body")).foregroundStyle(Palette.muted)
            Button(T("start.empty.button"), action: onScan).buttonStyle(.primary)
        }
        .bogenFeld(padding: 18)
    }
}

struct LearnSession: Identifiable {
    let id = UUID()
    let cards: [StudyCard]
}

/// Stapel-Kante: so viele Karten-Kanten übereinander, wie fällig sind (höchstens 12 gezeichnet).
struct StackEdge: View {
    let count: Int

    var body: some View {
        VStack(spacing: 3) {
            ForEach(0..<min(max(count, 1), 12), id: \.self) { i in
                Rectangle()
                    .fill(count == 0 ? Palette.line : (i == 0 ? Palette.blue : Palette.card))
                    .overlay(Rectangle().stroke(count == 0 ? Palette.line : Palette.blue, lineWidth: 1))
                    .frame(width: 64 - CGFloat(i % 2) * 4, height: 6)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Prüfungs-Lineal: Striche je Tag bis zur Prüfung (höchstens 60), heute markiert.
struct ExamRuler: View {
    let exam: Date

    private var left: Int { Repetition.daysLeft(until: exam) ?? 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(T("start.exam")).font(.headline).foregroundStyle(Palette.ink)
                Spacer()
                Text(left >= 0 ? T("start.exam.days", left) : T("start.exam.past"))
                    .font(Palette.number(.body))
                    .foregroundStyle(left <= 7 ? Palette.red : Palette.blue)
            }
            GeometryReader { geo in
                let ticks = min(max(left, 1), 60)
                let step = geo.size.width / CGFloat(ticks)
                Path { path in
                    for i in 0...ticks {
                        let x = CGFloat(i) * step
                        let long = i == 0 || i == ticks || i % 7 == 0
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: long ? 18 : 9))
                    }
                }
                .stroke(Palette.line, lineWidth: 1)
                Rectangle().fill(Palette.blue).frame(width: 3, height: 22)
            }
            .frame(height: 22)
            .accessibilityHidden(true)
            Text(exam.local(date: .long, time: .omitted)).font(.caption).foregroundStyle(Palette.muted)
        }
        .bogenFeld()
    }
}
