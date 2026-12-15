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
                        // Wiederkehr: zuerst die Fotoaktion, dann die offene Stelle, dann der nächste Schritt.
                        Button(action: onScan) { Label(T("home.scan"), systemImage: "camera.fill") }
                            .buttonStyle(.primary)
                        openCheck
                        if let goal = Insights.goals(corrections).first {
                            LearningGoalCard(goal: goal) {
                                NavigationLink {
                                    MistakeCollectionView(corrections: corrections.filter { $0.learner == goal.learner },
                                                          initialSubject: goal.subject)
                                } label: {
                                    Label(T("goal.practice"), systemImage: "pencil.and.list.clipboard")
                                        .font(.system(.body, weight: .semibold))
                                        .frame(maxWidth: .infinity, minHeight: 36)
                                }
                                // Nur „Neue Arbeit fotografieren“ ist auf „Heute“ gefüllt; alles andere leiser.
                                .buttonStyle(.bordered)
                                .tint(theme.accent)
                                .controlSize(.large)
                            }
                        }
                        nextUp
                        recent
                        tiles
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

    // MARK: Offene Stelle (unsicher gelesen)

    @ViewBuilder
    private var openCheck: some View {
        if let correction = corrections.first(where: { !$0.isSettled }),
           let analysis = correction.analysis, let index = analysis.tasksToCheck.first {
            NavigationLink { CorrectionDetailView(correction: correction) } label: {
                HStack(spacing: 14) {
                    Image(systemName: "questionmark.circle.fill").font(.title2).foregroundStyle(Color(hex: 0xB86E00))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(T("home.open.task", analysis.tasks[index].number)).font(.system(.headline))
                            .multilineTextAlignment(.leading)
                        Text("\(correction.subject.title) · \(correction.topic)")
                            .font(.system(.subheadline)).foregroundStyle(Color.subtleText).lineLimit(2)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(Color.subtleText)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous).fill(Color(hex: 0xB86E00).opacity(0.08)))
                .overlay(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous).strokeBorder(Color(hex: 0xB86E00).opacity(0.5), lineWidth: 1.2))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Als Nächstes

    @ViewBuilder
    private var nextUp: some View {
        if let correction = FollowUp.nextUp(corrections), let step = FollowUp.nextStep(correction) {
            NavigationLink { CorrectionDetailView(correction: correction) } label: {
                HStack(spacing: 14) {
                    SheetThumb(data: correction.photo, subject: correction.subject, width: 50)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("next.label")).font(.system(.caption, weight: .bold)).foregroundStyle(theme.accent)
                            .textCase(.uppercase)
                        Text(T("next.\(step.key)")).font(theme.heading(.headline)).multilineTextAlignment(.leading)
                        Text("\(correction.subject.title) · \(correction.topic)")
                            .font(.system(.subheadline)).foregroundStyle(Color.subtleText).lineLimit(2)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(Color.subtleText)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                        .fill(theme.accent.opacity(0.07))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                        .strokeBorder(theme.accent.opacity(0.45), lineWidth: 1.2)
                )
            }
            .buttonStyle(.plain)
        } else {
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("next.allDone"), systemImage: "checkmark.seal.fill")
                        .font(theme.heading(.headline)).foregroundStyle(Color(hex: 0x2E8B57))
                    Text(T("next.allDone.body")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                }
            }
        }
    }

    // MARK: Zuletzt korrigiert (wie Blätter auf dem Schreibtisch)

    private var recent: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                SectionHeader(T("home.recent"))
                Button(T("home.all"), action: onShowAll)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .tint(theme.accent)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(corrections.prefix(6)) { correction in
                        NavigationLink { CorrectionDetailView(correction: correction) } label: {
                            PaperCard(correction: correction)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 2)
            }
        }
    }

    private var tiles: some View {
        HStack(spacing: 10) {
            StatTile(value: "\(openPractice)", label: T("home.tile.practice"), systemImage: "pencil.and.list.clipboard")
            StatTile(value: "\(corrections.filter { $0.createdAt > Date.now.addingTimeInterval(-7 * 86_400) }.count)",
                     label: T("home.tile.week"), systemImage: "calendar")
            StatTile(value: averageRecent.percentText, label: T("home.tile.average"), systemImage: "percent")
        }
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
