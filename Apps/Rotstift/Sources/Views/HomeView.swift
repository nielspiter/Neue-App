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
                        lastWork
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

    // MARK: Letzte Arbeit

    /// Große Zahl der letzten fest bewerteten Arbeit (Rotstift-D20, Maßstab Cal AI): Note oder Prozent groß im Handkreis,
    /// darunter der Unterschied zur vorigen Arbeit im selben Fach.
    @ViewBuilder
    private var lastWork: some View {
        if let last = corrections.first(where: \.isSettled) {
            NavigationLink { CorrectionDetailView(correction: last) } label: {
                LastWorkCard(correction: last, trend: HomeView.trend(of: last, in: corrections))
            }
            .buttonStyle(.plain)
        }
    }

    /// Unterschied in Prozentpunkten zur vorigen fest bewerteten Arbeit im selben Fach für dasselbe Kind; ohne vorige nil.
    static func trend(of correction: Correction, in corrections: [Correction]) -> Double? {
        guard correction.countsForProgress else { return nil }
        let previous = corrections
            .filter { $0.countsForProgress && $0.subject == correction.subject && $0.learner == correction.learner
                && $0.createdAt < correction.createdAt }
            .max { $0.createdAt < $1.createdAt }
        guard let previous else { return nil }
        return correction.percent - previous.percent
    }

    // MARK: Zu tun

    /// „Lesung in Aufgabe 3 prüfen“; ohne lesbare Nummer die Stelle in der Reihenfolge des Blatts.
    static func openTitle(_ analysis: CorrectionAnalysis, _ index: Int) -> String {
        let number = analysis.tasks[index].number
        return T("home.open.task", number.isEmpty ? String(index + 1) : number)
    }

    /// Offene Lesung und Lernziel als Zeilen einer weißen Liste; ohne beides der nächste Schritt der Nachbereitung.
    @ViewBuilder
    private var todo: some View {
        let open = corrections.first { !$0.isSettled }
        let openIndex = open?.analysis?.tasksToCheck.first
        let goal = Insights.goals(corrections).first
        let next = (open == nil && goal == nil) ? FollowUp.nextUp(corrections) : nil
        if openIndex != nil || goal != nil || next != nil {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(T("home.todo"))
                VStack(spacing: 0) {
                    if let open, let analysis = open.analysis, let openIndex {
                        NavigationLink { CorrectionDetailView(correction: open) } label: {
                            HomeRow(leading: .symbol("questionmark", open: true),
                                    title: HomeView.openTitle(analysis, openIndex),
                                    subtitle: "\(open.subject.title) · \(open.topic)", warning: false)
                        }
                        .buttonStyle(.plain)
                    }
                    if let goal {
                        if openIndex != nil { HomeDivider() }
                        NavigationLink {
                            MistakeCollectionView(corrections: corrections.filter { $0.learner == goal.learner },
                                                  initialSubject: goal.subject)
                        } label: {
                            HomeRow(leading: .symbol("target", open: false),
                                    title: T("home.todo.goal", goal.text),
                                    subtitle: goal.works == 1 ? T("goal.works.one") : T("goal.works", goal.works), warning: false)
                        }
                        .buttonStyle(.plain)
                    }
                    if let next, let step = FollowUp.nextStep(next) {
                        NavigationLink { CorrectionDetailView(correction: next) } label: {
                            HomeRow(leading: .symbol(step.symbol, open: false), title: T("next.\(step.key)"),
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
                        // Ergebnis als Ring statt grauem Mini-Foto (Rotstift-D4): Zeilen ohne Lesen des Titels unterscheidbar.
                        // Offen zeigt der Handkreis selbst ein „?“; kein zweiter Punkt am Titel (Rotstift-D15).
                        HomeRow(leading: .score(correction),
                                title: correction.topic.isEmpty ? correction.subject.title : correction.topic,
                                subtitle: "\(correction.subject.title) · \(correction.createdAt.shortDay)",
                                warning: false)
                    }
                    .buttonStyle(.plain)
                }
            }
            .homeList()
        }
    }
}

/// Was links in einer Zeile auf „Heute“ steht: das Ergebnis eingekreist (Rotstift-D8) oder ein Zeichen im Kreis.
enum HomeRowLeading {
    case score(Correction)
    case symbol(String, open: Bool)
}

/// Zeile der Listen auf „Heute“: Ring 40 pt, Titel, Unterzeile; Warnung nur als Punkt.
/// Ab den Bedienungshilfe-Schriftgrößen steht alles untereinander über die volle Breite (Rotstift-D2), ohne Ring.
struct HomeRow: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    let leading: HomeRowLeading
    let title: String
    let subtitle: String
    let warning: Bool
    var trailing: String? = nil

    var body: some View {
        Group {
            if typeSize >= .accessibility1 {
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        titleLine(limit: nil)
                        Text(subtitle.keepingSlashTogether).font(.system(.caption)).foregroundStyle(Color.subtleText)
                            .fixedSize(horizontal: false, vertical: true)
                        if let trailing {
                            Text(trailing).font(.system(.subheadline, weight: .semibold)).monospacedDigit()
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    chevron
                }
            } else {
                HStack(spacing: 12) {
                    leadingView
                    VStack(alignment: .leading, spacing: 2) {
                        titleLine(limit: 2)
                        Text(subtitle.keepingSlashTogether).font(.system(.caption)).foregroundStyle(Color.subtleText).lineLimit(1)
                    }
                    Spacer(minLength: 8)
                    if let trailing {
                        Text(trailing).font(.system(.subheadline, weight: .semibold)).monospacedDigit()
                    }
                    chevron
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func titleLine(limit: Int?) -> some View {
        HStack(spacing: 6) {
            if warning {
                Circle().fill(Color.verdictOpen).frame(width: 8, height: 8).accessibilityHidden(true)
            }
            // „Plus/Minus“ bleibt zusammen (Rotstift-D22).
            Text(title.keepingSlashTogether).font(theme.font(.subheadline, weight: .semibold))
                .multilineTextAlignment(.leading).lineLimit(limit)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder private var leadingView: some View {
        switch leading {
        case .score(let correction):
            ScoreRing(correction: correction)
        case .symbol(let name, let open):
            Image(systemName: name)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(open ? Color.verdictOpen : Color.primary)
                .frame(width: 40, height: 40)
                .overlay(Circle().strokeBorder(Color.hairline, lineWidth: 1.5))
                .accessibilityHidden(true)
        }
    }

    private var chevron: some View {
        Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
    }
}

/// Ergebnis einer Arbeit als eingekreiste Zahl (Markenzeichen „Rotstift-Note“, Rotstift-D8): Note oder Prozent,
/// handgezogen in Koralle umkreist wie vom Lehrer (statt Prozentring); noch offen (unsicher gelesen): „?“ in Koralle
/// im selben Handkreis – das einzige Offen-Zeichen der Zeile (Rotstift-D15).
/// Ab 80 pt (Karte „Letzte Arbeit“, Rotstift-D20) groß und leicht: 48 pt, gerundet.
/// Name bleibt `ScoreRing`, damit alle Aufrufer gleich bleiben.
struct ScoreRing: View {
    let correction: Correction
    var size: CGFloat = 40

    private var large: Bool { size >= 80 }

    var body: some View {
        ZStack {
            HandCircle(variant: Int(correction.createdAt.timeIntervalSinceReferenceDate.rounded()) % 3)
                .stroke(AppRecipe.coral, style: StrokeStyle(lineWidth: large ? 2.5 : 2, lineCap: .round, lineJoin: .round))
                .rotationEffect(.degrees(-6))
                .padding(large ? 2 : 1)
            if correction.isSettled && !correction.countsForProgress {
                // Aufsatz oder freier Text: Hinweise statt Note, also auch kein Prozentwert im Kreis.
                Image(systemName: "text.quote")
                    .font(.system(size: large ? 30 : 15, weight: .medium))
                    .foregroundStyle(Color.primary)
            } else if correction.isSettled {
                Text(label)
                    .font(.system(size: large ? 48 : 16, weight: large ? .light : .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .padding(large ? 8 : 6)
            } else {
                Text(verbatim: "?")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.verdictOpen)
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var label: String {
        if let grade = correction.grade { return grade.short }
        return correction.percent.percentText
    }

    private var accessibilityText: String {
        guard correction.isSettled else { return T("state.open") }
        guard correction.countsForProgress else { return T("row.hints") }
        if let grade = correction.grade { return grade.spoken }
        return correction.percent.percentText
    }
}

/// Karte „Letzte Arbeit“ auf „Heute“ (Rotstift-D20): Note groß im Handkreis, Thema, Datum und Punkte, Trend.
struct LastWorkCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    let correction: Correction
    /// Prozentpunkte gegenüber der vorigen Arbeit im selben Fach; nil ohne vorige.
    let trend: Double?

    var body: some View {
        let layout = typeSize >= .accessibility1
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 16))
        layout {
            ScoreRing(correction: correction, size: 88)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("home.last")).font(.system(.caption, weight: .semibold)).foregroundStyle(Color.subtleText)
                Text((correction.topic.isEmpty ? correction.subject.title : correction.topic).keepingSlashTogether)
                    .font(theme.font(.headline, weight: .semibold))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(correction.metaLine)
                    .font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
                if let trend, abs(trend.rounded()) >= 1 {
                    let amount = abs(trend.rounded()).points
                    // Trend 15 pt (Textstil „subheadline“, wächst mit der Schrift).
                    Label(trend > 0 ? T("progress.trend.up", amount) : T("progress.trend.down", amount),
                          systemImage: trend > 0 ? "arrow.up.right" : "arrow.down.right")
                        .font(.system(.subheadline, weight: .semibold))
                        .foregroundStyle(trend > 0 ? Color.verdictRight : Color.coralText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .homeList()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Trennlinie #E6E8EB zwischen den Zeilen (im dunklen Modus eine leise helle Linie).
struct HomeDivider: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Rectangle()
            .fill(Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 1, alpha: 0.12)
                                  : UIColor(red: 0xE6 / 255, green: 0xE8 / 255, blue: 0xEB / 255, alpha: 1) }))
            .frame(height: 1)
            .padding(.leading, typeSize >= .accessibility1 ? 14 : 66)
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
                        .foregroundStyle(correction.isSettled ? Color.secondary : Color.coralText)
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
    /// Zeichen für „Zu tun“ auf „Heute“.
    var symbol: String {
        switch self {
        case .discuss: return "bubble.left.and.bubble.right"
        case .understand: return "lightbulb"
        case .practice: return "pencil"
        case .repeatLater: return "arrow.clockwise"
        }
    }

    var key: String {
        switch self {
        case .discuss: return "discuss"
        case .understand: return "understand"
        case .practice: return "practice"
        case .repeatLater: return "repeat"
        }
    }
}
