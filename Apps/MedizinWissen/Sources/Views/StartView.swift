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
                VStack(alignment: .leading, spacing: 28) {
                    Text(Date.now.local(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.muted)
                    if cards.isEmpty {
                        empty
                    } else {
                        todayField
                        LearnPulse(cards: cards, exam: exam)
                        if let focus = Repetition.focusSubject(cards) {
                            focusField(focus.subject, focus.cards)
                        }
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
        .task {
            // Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -shotLearn YES`): Lernrunde sofort öffnen.
            guard UserDefaults.standard.bool(forKey: "shotLearn") else { return }
            try? await Task.sleep(for: .seconds(1))
            if session == nil, !cards.isEmpty { session = LearnSession(cards: Array(cards.prefix(5))) }
        }
    }

    private var todayField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("start.due")).font(.subheadline.weight(.medium)).foregroundStyle(Palette.muted)
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text("\(due.count)")
                    .font(.system(size: 72, weight: .light, design: .rounded).monospacedDigit())
                    .foregroundStyle(Palette.ink)
                    .accessibilityLabel(T("start.due.a11y", due.count))
                Text(due.isEmpty ? T("start.done") : T("start.minutes", Repetition.minutes(for: due), goal))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
            }
            if !due.isEmpty {
                Button(T("start.learn")) {
                    session = LearnSession(cards: Repetition.dueCards(cards, limit: max(10, goal * 3)))
                }
                .buttonStyle(.ink)
                .padding(.top, 10)
            }
        }
        .bogenFeld(padding: 18)
    }

    /// „Gezielt üben“ (Astra-Runde 1): das Fach mit den meisten zuletzt falschen Karten.
    private func focusField(_ subject: String, _ weak: [StudyCard]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("start.focus")).font(.headline).foregroundStyle(Palette.ink)
            HStack(spacing: 10) {
                ErrorTrail(answers: Repetition.errorTrail(cards, subject: subject), size: 14)
                Text(T("start.focus.body", Subjects.title(subject), weak.count))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
            }
            Button {
                session = LearnSession(cards: Array(weak.prefix(max(10, goal * 3))))
            } label: {
                Label(T("start.focus.button"), systemImage: "arrow.right")
                    .labelStyle(TrailingIconLabel())
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.accentText)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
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
                        Text(String(Subjects.title(deck.subject).prefix(2)))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Palette.muted)
                            .frame(width: 36, height: 36)
                            .background(Palette.paper, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(deck.title).font(.body.weight(.semibold)).foregroundStyle(Palette.ink).lineLimit(2)
                            Text(Subjects.title(deck.subject)).font(.caption).foregroundStyle(Palette.muted)
                        }
                        Spacer()
                        Text("\(deckDue.count)")
                            .font(.footnote.weight(.semibold).monospacedDigit())
                            .foregroundStyle(deckDue.isEmpty ? Palette.muted : Palette.accentText)
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(deckDue.isEmpty ? Palette.line : Palette.blueSoft, in: Capsule())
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
            Text(T("start.empty.title")).font(.title2.weight(.semibold)).foregroundStyle(Palette.ink)
            Text(T("start.empty.body")).foregroundStyle(Palette.muted)
            Button(T("start.empty.button"), action: onScan).buttonStyle(.ink)
        }
        .bogenFeld(padding: 18)
    }
}

struct LearnSession: Identifiable {
    let id = UUID()
    let cards: [StudyCard]
}

/// Lernpuls (Markenzeichen, Blindtest v2.1): eine Herzschlag-Linie der letzten 7 Tage – je Tag ein Ausschlag, so hoch wie die
/// an diesem Tag gelernten Karten –, danach gestrichelt bis zur Prüfungsfahne.
struct LearnPulse: View {
    let cards: [StudyCard]
    let exam: Date?
    private var left: Int? { exam.flatMap { Repetition.daysLeft(until: $0) } }
    private var perDay: [Int] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        return (0..<7).reversed().map { back in
            let day = cal.date(byAdding: .day, value: -back, to: today)!
            return cards.filter { $0.lastSeen.map { cal.isDate($0, inSameDayAs: day) } ?? false }.count
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("start.pulse")).font(.headline).foregroundStyle(Palette.ink)
                Spacer()
                if let left {
                    Text(left >= 0 ? T("start.exam.in", left) : T("start.exam.past"))
                        .font(.subheadline)
                        .foregroundStyle(left <= 7 && left >= 0 ? Palette.red : Palette.muted)
                }
            }
            Canvas { context, size in
                let counts = perDay
                let peak = CGFloat(max(counts.max() ?? 1, 1))
                let hasExam = left != nil
                let pulseWidth = hasExam ? size.width * 0.6 : size.width
                let base = size.height * 0.7
                let step = pulseWidth / 7
                var line = Path()
                line.move(to: CGPoint(x: 0, y: base))
                for (i, n) in counts.enumerated() {
                    let x = CGFloat(i) * step + step * 0.3
                    line.addLine(to: CGPoint(x: x, y: base))
                    if n > 0 {
                        let h = 8 + (base - 6) * CGFloat(n) / peak
                        line.addLine(to: CGPoint(x: x + 4, y: base - h))
                        line.addLine(to: CGPoint(x: x + 8, y: base + 8))
                        line.addLine(to: CGPoint(x: x + 12, y: base))
                    }
                }
                line.addLine(to: CGPoint(x: pulseWidth, y: base))
                context.stroke(line, with: .color(Palette.blue), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                context.fill(Path(ellipseIn: CGRect(x: pulseWidth - 5, y: base - 5, width: 10, height: 10)), with: .color(Palette.blue))
                if hasExam {
                    var rest = Path()
                    rest.move(to: CGPoint(x: pulseWidth + 8, y: base))
                    rest.addLine(to: CGPoint(x: size.width - 14, y: base))
                    context.stroke(rest, with: .color(Palette.muted.opacity(0.4)), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 5]))
                    var flag = Path()
                    let fx = size.width - 8
                    flag.move(to: CGPoint(x: fx, y: base + 8)); flag.addLine(to: CGPoint(x: fx, y: base - 26))
                    flag.addLine(to: CGPoint(x: fx + 8, y: base - 26)); flag.addLine(to: CGPoint(x: fx + 5, y: base - 21))
                    flag.addLine(to: CGPoint(x: fx + 8, y: base - 16)); flag.addLine(to: CGPoint(x: fx, y: base - 16))
                    context.stroke(flag, with: .color(Palette.ink), style: StrokeStyle(lineWidth: 1.6, lineJoin: .round))
                }
            }
            .frame(height: 64)
            .accessibilityElement()
            .accessibilityLabel(T("start.pulse.a11y", perDay.reduce(0, +)))
            HStack {
                Text(T("start.pulse.week")); Spacer(); Text(T("start.pulse.today"))
                if let exam { Spacer(); Text(exam.local(date: .abbreviated, time: .omitted)) }
            }
            .font(.caption)
            .foregroundStyle(Palette.muted)
        }
        .bogenFeld()
    }
}

/// Text mit Pfeil rechts (schmaler Textlink statt zweitem großen Knopf).
struct TrailingIconLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) { configuration.title; configuration.icon }
    }
}
