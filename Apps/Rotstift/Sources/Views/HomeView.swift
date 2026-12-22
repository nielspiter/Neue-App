import SwiftUI
import SwiftData
import PhotoCore

/// Start: Was ist heute dran, was wurde zuletzt korrigiert, wie viele Übungen sind offen.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @Query(sort: \Correction.createdAt, order: .reverse) private var corrections: [Correction]
    let onScan: () -> Void
    let onShowAll: () -> Void

    private var averageRecent: Double {
        let recent = corrections.filter(\.isSettled).prefix(5)
        guard !recent.isEmpty else { return 0 }
        return recent.map(\.percent).reduce(0, +) / Double(recent.count)
    }

    private var openPractice: Int { corrections.reduce(0) { $0 + $1.practiceOpen } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if corrections.isEmpty {
                        firstTime
                    } else {
                        // Wiederkehr (Rotstift-D2): nur der Hauptknopf, darunter „Zu tun“ und „Zuletzt korrigiert“ als ruhige Listen.
                        Button(action: onScan) {
                            Label(T("home.scan"), systemImage: "camera.fill").frame(minHeight: 56)
                        }
                        .buttonStyle(.primary)
                        todo
                        recent
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle("Margino")
            // Die Fotoaktion steht oben im Inhalt; ein schwebender Knopf würde sie nur verdoppeln.
            .hidesShellScanButton()
            .toolbar {
                if !core.purchases.hasAccess {
                    ToolbarItem(placement: .topBarTrailing) {
                        // Beschriftet statt nur ein Zeichen: wie viele Korrekturen noch gratis sind.
                        Text(T("home.free", core.gate.freeScansLeft))
                            .font(.system(.footnote, weight: .semibold))
                            .foregroundStyle(theme.accent)
                            .fixedSize()
                    }
                }
            }
        }
    }

    // MARK: Noch nichts korrigiert

    private var firstTime: some View {
        VStack(alignment: .leading, spacing: 16) {
            Card(padding: 22) {
                VStack(alignment: .leading, spacing: 14) {
                    Text(T("home.first.title")).font(theme.heading(.title2))
                    Text(T("home.first.body")).font(theme.font(.body)).foregroundStyle(Color.subtleText)
                    Button(action: onScan) { Label(T("scan.button"), systemImage: "camera.fill") }
                        .buttonStyle(.primary)
                }
            }
            exampleCheck
            SectionHeader(T("home.how"))
            ForEach(1...3, id: \.self) { index in
                HStack(alignment: .top, spacing: 14) {
                    Text("\(index)")
                        .font(.system(.title3, design: .default).weight(.semibold))
                        .foregroundStyle(theme.accent)
                        .frame(width: 30)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("home.how.\(index)")).font(theme.font(.headline, weight: .semibold))
                        Text(T("home.how.\(index).d")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                    }
                }
            }
            Label(T("home.privacy"), systemImage: "lock.fill")
                .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                .padding(.top, 4)
        }
    }

    /// Erstnutzung (Astra 1-a): vor dem ersten Foto an einer Beispielaufgabe zeigen, was Eltern bekommen – Zeichen in der Randspalte.
    private var exampleCheck: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(T("home.example.title"))
            Card(padding: 14) {
                VStack(alignment: .leading, spacing: 0) {
                    exampleRow(.correct, "3/4 + 1/8 = 7/8", nil)
                    Divider()
                    exampleRow(.wrong, "5/6 − 1/4 = 4/2", T("home.example.right", "7/12"))
                    Divider()
                    exampleRow(.partly, "2 · 3/8 = 6/8", T("home.example.half"))
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func exampleRow(_ verdict: Verdict, _ task: String, _ note: String?) -> some View {
        HStack(spacing: 12) {
            VerdictMark(verdict: verdict)
                .frame(width: 40)
                .overlay(alignment: .trailing) { Rectangle().fill(Color.primary.opacity(0.7)).frame(width: 1.5) }
            VStack(alignment: .leading, spacing: 2) {
                Text(task).font(.system(.body)).monospacedDigit()
                if let note {
                    Text(note).font(.system(.caption)).foregroundStyle(Color.subtleText)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 8)
    }

    // MARK: Zu tun

    /// Offene Lesung und Lernziel als Zeilen einer weißen Liste; ohne beides der nächste Schritt der Nachbereitung.
    @ViewBuilder
    private var todo: some View {
        let open = corrections.first { !$0.isSettled }
        let openIndex = open?.analysis?.tasksToCheck.first
        let goal = Insights.goals(corrections).first
        let next = (open == nil && goal == nil) ? FollowUp.nextUp(corrections) : nil
        if open != nil || goal != nil || next != nil {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(T("home.todo"))
                VStack(spacing: 0) {
                    if let open, let analysis = open.analysis, let openIndex {
                        NavigationLink { CorrectionDetailView(correction: open) } label: {
                            HomeRow(thumb: open.photo, subject: open.subject,
                                    title: T("home.open.task", analysis.tasks[openIndex].number),
                                    subtitle: "\(open.subject.title) · \(open.topic)", warning: true)
                        }
                        .buttonStyle(.plain)
                    }
                    if let goal {
                        if open != nil { HomeDivider() }
                        NavigationLink {
                            MistakeCollectionView(corrections: corrections.filter { $0.learner == goal.learner },
                                                  initialSubject: goal.subject)
                        } label: {
                            HomeRow(thumb: corrections.first { $0.subject == goal.subject && $0.learner == goal.learner }?.photo,
                                    subject: goal.subject,
                                    title: T("home.todo.goal", goal.text),
                                    subtitle: goal.works == 1 ? T("goal.works.one") : T("goal.works", goal.works), warning: false)
                        }
                        .buttonStyle(.plain)
                    }
                    if let next, let step = FollowUp.nextStep(next) {
                        NavigationLink { CorrectionDetailView(correction: next) } label: {
                            HomeRow(thumb: next.photo, subject: next.subject, title: T("next.\(step.key)"),
                                    subtitle: "\(next.subject.title) · \(next.topic)", warning: false)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .homeList()
            }
        }
    }

    // MARK: Zuletzt korrigiert

    private var recent: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                SectionHeader(T("home.recent"))
                Button(T("home.all"), action: onShowAll)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .tint(theme.accent)
            }
            VStack(spacing: 0) {
                ForEach(Array(corrections.prefix(3).enumerated()), id: \.element.id) { index, correction in
                    if index > 0 { HomeDivider() }
                    NavigationLink { CorrectionDetailView(correction: correction) } label: {
                        HomeRow(thumb: correction.photo, subject: correction.subject,
                                title: correction.topic.isEmpty ? correction.subject.title : correction.topic,
                                subtitle: "\(correction.subject.title) · \(correction.createdAt.shortDay)",
                                warning: !correction.isSettled, trailing: recentTrailing(correction))
                    }
                    .buttonStyle(.plain)
                }
            }
            .homeList()
        }
    }

    /// Rechts in der Zeile: Note, sonst Punkte, sonst „offen“.
    private func recentTrailing(_ correction: Correction) -> String {
        if let grade = correction.grade { return grade.short }
        return correction.isSettled ? correction.percent.percentText : T("state.open")
    }
}

/// Zeile der Listen auf „Heute“: kleines Blatt 40 pt, Titel, Unterzeile; Warnung nur als Punkt.
struct HomeRow: View {
    @Environment(\.theme) private var theme
    let thumb: Data?
    let subject: Subject
    let title: String
    let subtitle: String
    let warning: Bool
    var trailing: String? = nil

    var body: some View {
        HStack(spacing: 12) {
            SheetThumb(data: thumb, subject: subject, width: 40)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    if warning {
                        Circle().fill(Color.verdictOpen).frame(width: 8, height: 8).accessibilityHidden(true)
                    }
                    Text(title).font(theme.font(.subheadline, weight: .semibold))
                        .multilineTextAlignment(.leading).lineLimit(2)
                }
                Text(subtitle).font(.system(.caption)).foregroundStyle(Color.subtleText).lineLimit(1)
            }
            Spacer(minLength: 8)
            if let trailing {
                Text(trailing).font(.system(.subheadline, weight: .semibold)).monospacedDigit()
            }
            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Trennlinie #E6E8EB zwischen den Zeilen (im dunklen Modus eine leise helle Linie).
struct HomeDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 1, alpha: 0.12)
                                  : UIColor(red: 0xE6 / 255, green: 0xE8 / 255, blue: 0xEB / 255, alpha: 1) }))
            .frame(height: 1)
            .padding(.leading, 66)
    }
}

extension View {
    /// Weiße Liste mit feinem Rand, ohne Füllfarbe oder Schatten.
    func homeList() -> some View {
        background(Color(uiColor: .systemBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 1, alpha: 0.12)
                                              : UIColor(red: 0xE6 / 255, green: 0xE8 / 255, blue: 0xEB / 255, alpha: 1) }), lineWidth: 1))
    }
}

/// Ein korrigiertes Blatt: Fach, Thema, Datum und die Note als kleiner Stempel.
struct PaperCard: View {
    @Environment(\.theme) private var theme
    let correction: Correction

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Image(systemName: correction.subject.symbol)
                    .font(.headline).foregroundStyle(theme.accentSecondary)
                Spacer()
                if let grade = correction.grade {
                    GradeStamp(grade: grade, size: 52)
                } else {
                    Text(correction.isSettled ? correction.percent.percentText : T("state.open"))
                        .font(.system(.subheadline, weight: .semibold)).monospacedDigit()
                        .foregroundStyle(correction.isSettled ? Color.secondary : Color(hex: 0xB86E00))
                }
            }
            Spacer(minLength: 0)
            Text(correction.subject.title).font(.system(.caption, weight: .semibold)).foregroundStyle(Color.subtleText)
            Text(correction.topic).font(theme.font(.subheadline, weight: .semibold)).lineLimit(2)
                .multilineTextAlignment(.leading)
            HStack(spacing: 4) {
                Text(correction.createdAt.shortDay)
                if correction.practiceOpen > 0 {
                    Text("·")
                    Text(T("paper.open", correction.practiceOpen))
                }
            }
            .font(.system(.caption)).foregroundStyle(Color.subtleText)
        }
        .padding(14)
        .frame(width: 156, height: 178, alignment: .topLeading)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }
}

extension FollowUpStep {
    var key: String {
        switch self {
        case .discuss: return "discuss"
        case .understand: return "understand"
        case .practice: return "practice"
        case .repeatLater: return "repeat"
        }
    }
}
