import SwiftUI
import SwiftData
import PhotoCore

/// Start „Lernen“: große Zahl fälliger Karten mit Minuten-Plan, darunter der Lernpuls bis zur Prüfung.
struct StartView: View {
    let onScan: () -> Void
    @Query(sort: \StudyCard.due) private var cards: [StudyCard]
    @Query(sort: \Deck.created, order: .reverse) private var decks: [Deck]
    @Query(sort: \Review.date, order: .reverse) private var reviews: [Review]
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(StudyPlan.examKey) private var examTime = 0.0
    @AppStorage(StudyPlan.minutesKey) private var storedMinutes = 20
    @State private var session: LearnSession?
    /// Läuft mit, damit „fällig“ auch nach Mitternacht und nach den 10 Minuten einer schwierigen Karte stimmt.
    @State private var now = Date.now
    private let clock = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    private var due: [StudyCard] { Repetition.dueCards(cards, now: now) }
    private var exam: Date? { examTime > 0 ? Date(timeIntervalSince1970: examTime) : nil }
    private var goal: Int { storedMinutes > 0 ? storedMinutes : 20 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    Text(now.local(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.muted)
                    if cards.isEmpty {
                        empty
                    } else {
                        todayField
                        LearnPulse(reviews: reviews, exam: exam, now: now)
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
        .onReceive(clock) { now = $0 }
        .onChange(of: scenePhase) { _, phase in if phase == .active { now = .now } }
        .onChange(of: session?.id) { _, _ in now = .now }
        .task {
            // Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -shotLearn YES`): Lernrunde sofort öffnen.
            guard UserDefaults.standard.bool(forKey: "shotLearn") else { return }
            try? await Task.sleep(for: .seconds(1))
            if session == nil, !cards.isEmpty { session = LearnSession(cards: shotCards) }
        }
    }

    /// Für das Foto der Fallfrage (`-shotQuestion YES`) steht sie vorn.
    private var shotCards: [StudyCard] {
        let wantsQuestion = UserDefaults.standard.bool(forKey: "shotQuestion")
        return Array((cards.filter { $0.isQuestion == wantsQuestion } + cards.filter { $0.isQuestion != wantsQuestion }).prefix(5))
    }

    private var doneToday: Int { Repetition.answersPerDay(reviews, days: 1, now: now).first ?? 0 }

    private var todayField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("start.due")).font(.subheadline.weight(.medium)).foregroundStyle(Palette.muted)
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) { todayNumber; todayText }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 12) { todayNumber; todayText }
            }
            if doneToday > 0 {
                Text(TN("start.today", doneToday)).font(.subheadline).foregroundStyle(Palette.accentText)
            }
            if !due.isEmpty {
                Button(T("start.learn")) {
                    session = LearnSession(cards: Repetition.session(due, minutes: goal))
                }
                .buttonStyle(.ink)
                .padding(.top, 10)
            }
        }
        .bogenFeld(padding: 18)
    }

    private var todayNumber: some View {
        Text("\(due.count)")
            .font(.system(size: 72, weight: .light, design: .rounded).monospacedDigit())
            .foregroundStyle(Palette.ink)
            .accessibilityLabel(TN("start.due.a11y", due.count))
    }

    private var todayText: some View {
        VStack(alignment: .leading, spacing: 2) {
            if due.isEmpty {
                Text(T("start.done"))
                if let next = Repetition.nextUp(cards, now: now) {
                    Text(T("start.next", nextName(next.date), TN("decks.count", next.count)))
                }
            } else {
                Text(T("start.minutes", Repetition.minutes(for: due), goal))
            }
        }
        .font(.subheadline)
        .foregroundStyle(Palette.muted)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Heute mit Uhrzeit, sonst Wochentag und Datum.
    private func nextName(_ date: Date) -> String {
        Calendar.current.isDate(date, inSameDayAs: now)
            ? date.local(date: .omitted, time: .shortened)
            : date.local(.dateTime.weekday(.wide).day().month(.abbreviated))
    }

    /// „Gezielt üben“ (Astra-Runde 1): das Fach mit den meisten zuletzt falschen Karten.
    private func focusField(_ subject: String, _ weak: [StudyCard]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("start.focus")).font(.headline).foregroundStyle(Palette.ink)
            VStack(alignment: .leading, spacing: 8) {
                ErrorTrail(answers: Repetition.errorTrail(reviews, subject: subject), size: 14)
                Text(T("start.focus.body", Subjects.title(subject), weak.count))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
            }
            Button {
                session = LearnSession(cards: Repetition.session(weak, minutes: goal))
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
                let deckDue = Repetition.dueCards(deck.cards, now: now)
                Button {
                    session = LearnSession(cards: deckDue.isEmpty ? Repetition.session(deck.cards.shuffled(), minutes: goal) : deckDue)
                } label: {
                    HStack(spacing: 12) {
                        SpineMark(share: Repetition.securePercent(deck.cards))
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
                .disabled(deck.cards.isEmpty)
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
            SampleButton()
        }
        .bogenFeld(padding: 18)
    }
}

/// Beispielstapel laden: ausprobieren ohne Foto und ohne Zustimmung zur Auswertung.
struct SampleButton: View {
    @Environment(\.modelContext) private var context

    var body: some View {
        Button {
            guard let deck = SampleDeck.makeDeck() else { return }
            context.insert(deck)
            try? context.save()
            Haptics.success()
        } label: {
            Text(T("start.sample"))
                .font(.body.weight(.semibold))
                .foregroundStyle(Palette.accentText)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Kleiner Buchrücken: Füllstand = sicher gewusst (wie im Regal unter „Skripte“).
struct SpineMark: View {
    let share: Int

    var body: some View {
        ZStack(alignment: .bottom) {
            Palette.paper
            Palette.blue.frame(height: 40 * CGFloat(min(max(share, 0), 100)) / 100)
        }
        .frame(width: 12, height: 40)
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Palette.muted.opacity(0.4), lineWidth: 1))
        .accessibilityHidden(true)
    }
}

struct LearnSession: Identifiable {
    let id = UUID()
    let cards: [StudyCard]
}

/// Lernpuls (Markenzeichen, Blindtest v2.1): eine Herzschlag-Linie der letzten 7 Tage – je Tag ein Ausschlag, so hoch wie die
/// an diesem Tag gegebenen Antworten –, danach gestrichelt bis zur Prüfungsfahne.
struct LearnPulse: View {
    let reviews: [Review]
    let exam: Date?
    let now: Date
    private var left: Int? { exam.flatMap { Repetition.daysLeft(until: $0, now: now) } }
    /// Eine vergangene Prüfung zeigt keine Strecke mehr nach vorn.
    private var showsExam: Bool { (left ?? -1) >= 0 }
    private var perDay: [Int] { Repetition.answersPerDay(reviews, now: now) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            PairRow {
                Text(T("start.pulse")).font(.headline).foregroundStyle(Palette.ink)
            } trailing: {
                if let left {
                    Text(left > 0 ? TN("start.exam.in", left) : (left == 0 ? T("start.exam.today") : T("start.exam.past")))
                        .font(.subheadline)
                        .foregroundStyle(left <= 7 && left >= 0 ? Palette.redText : Palette.muted)
                }
            }
            Canvas { context, size in
                let counts = perDay
                let peak = CGFloat(max(counts.max() ?? 1, 1))
                let hasExam = showsExam
                // Platz für den runden Punkt am Ende, sonst wird er abgeschnitten.
                let pulseWidth = hasExam ? size.width * 2 / 3 : size.width - 6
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
            // Drei gleich breite Spalten: „heute“ endet genau unter dem Punkt bei zwei Dritteln.
            HStack(spacing: 0) {
                Text(T("start.pulse.week")).frame(maxWidth: .infinity, alignment: .leading)
                Text(T("start.pulse.today")).frame(maxWidth: .infinity, alignment: .trailing)
                if showsExam, let exam {
                    Text(exam.local(.dateTime.day().month(.abbreviated))).frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
            .font(.caption)
            .foregroundStyle(Palette.muted)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            Text(perDay.allSatisfy { $0 == 0 } ? T("start.pulse.empty") : TN("start.pulse.sum", perDay.reduce(0, +)))
                .font(.footnote)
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
