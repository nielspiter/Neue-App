import SwiftUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`) für die zwei schlechten Nachrichten: keine Antwort und abgelehnt. Beide sagen zuerst, dass es
// weitergeht, und zeigen den Weg. Alle anderen Stände behalten den bisherigen Aufbau.

/// Keine Antwort auf den ersten Brief: was war, was heute zu tun ist, was danach noch bleibt.
struct OverduePath: Equatable {
    let party: String
    let sent: Date
    let end: Date
    /// „Schlichtung, falls nötig“
    let nextTitle: String
    let nextText: String

    /// Nur wenn die Erinnerung wirklich der nächste Schritt ist und der Anspruch nicht schon verfallen sein kann.
    init?(_ c: CaseFile, now: Date = .now) {
        guard c.stage == .waitingFirst, CaseFlow.overdueStep(c, now: now) == .remind,
              let sent = c.sentAt, let end = c.activeDeadline, !Self.isLimitOver(c, now: now) else { return nil }
        party = c.counterparty
        self.sent = sent
        self.end = end
        nextTitle = T("path.ifNeeded", T(c.isGerman ? "case.tl.body" : "case.tl.body.abroad"))
        if !c.isGerman {
            nextText = T("case.step.abroad")
        } else if let from = c.conciliationFrom, !CaseFlow.canConciliate(c, now: now) {
            nextText = T("case.step.conciliationFrom", from.longDay)
        } else {
            nextText = T("case.step.rejected")
        }
    }

    static func isLimitOver(_ c: CaseFile, now: Date) -> Bool {
        guard let limit = c.limit() else { return false }
        return Deadlines.daysLeft(until: limit.date, now: now) < 0
    }

    /// „Lufthansa hat nicht geantwortet“
    var headline: String {
        let first: String = T("lead.overdue", party).replacingOccurrences(of: "**", with: "")
        return first + " " + T("lead.overdue.word")
    }
}

/// Abgelehnt, und die Schlichtung (im Ausland die zuständige Stelle) steht noch offen.
enum RejectedPath {
    static func link(_ c: CaseFile, now: Date = .now) -> CaseAction? {
        guard c.kind != .proceeding, c.stage == .rejected, c.conciliationAt == nil, !c.hasNoClaim,
              !OverduePath.isLimitOver(c, now: now) else { return nil }
        // Ein überholter Brief geht vor: Dann ist der Hauptschritt ein anderer.
        guard let main = CaseFlow.main(c, now: now), main == .conciliationLink || main == .conciliationAbroad else { return nil }
        return main
    }

    static var steps: [String] { [T("rejected.s1"), T("rejected.s2"), T("rejected.s3")] }
}

/// Kleines iPhone (SE): kleinere Überschrift und Zahl, niedrigeres Band.
enum PathSize {
    @MainActor static var isTight: Bool { UIScreen.main.bounds.height < 700 }
}

/// Überschrift, darunter die Forderung.
private struct PathHeadline: View {
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(Typo.text(PathSize.isTight ? 28 : 34, .semibold, .largeTitle)).tracking(-0.7)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("leadSentence")
            Text(text).font(Typo.text(17))
        }
        .foregroundStyle(Palette.ink)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// „Fristen“, die Frist ist um: ein Band nach unten. Dunkel, was war, der Strich ist heute, hell, was noch offensteht.
@MainActor
struct OverdueLead: View {
    let file: CaseFile
    let path: OverduePath
    let choices: [AnswerRow.Choice]
    let onOpen: () -> Void
    let onRemind: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }
    private var gap: CGFloat { PathSize.isTight ? 10 : 20 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PathHeadline(title: path.headline, text: T("lead.claim", file.claimAmount.moneyInSentence))
            if !big { CaseLink(file: file, open: onOpen) }
            VStack(alignment: .leading, spacing: 0) {
                past
                now
                next
            }
            .padding(.top, big ? 20 : PathSize.isTight ? 2 : 14)
            AnswerQuestion(party: path.party, isLate: true, choices: choices)
                .padding(.top, PathSize.isTight ? 12 : 24)
            if big { CaseLink(file: file, open: onOpen).padding(.top, 12) }
        }
    }

    private var past: some View {
        station(.start) {
            VStack(alignment: .leading, spacing: 2) {
                title(T("band.sent", path.sent.dayMonth))
                note(T("band.over", path.end.dayMonthLong))
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var now: some View {
        station(.today) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("band.today")).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                Text(T("turn.a11y.you")).font(Typo.lead(.semibold)).foregroundStyle(Palette.ink)
                Text(T("path.remind.after", path.party, Deadlines.secondDays)).font(Typo.text(17)).foregroundStyle(Palette.ink)
                    .padding(.bottom, 10)
                MainButton(title: T("deadlines.remind"), action: onRemind)
                    .accessibilityIdentifier("leadStep")
            }
        }
    }

    private var next: some View {
        station(.end) {
            VStack(alignment: .leading, spacing: 2) {
                title(path.nextTitle)
                note(path.nextText)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func title(_ text: String) -> some View {
        Text(text).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
    }

    /// Eine Station mit ihrem Stück Band am linken Rand; die Stücke schließen ohne Fuge aneinander.
    private func station<Content: View>(_ part: RailPart, @ViewBuilder _ content: () -> Content) -> some View {
        content()
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, big ? 30 : 48)
            .padding(.bottom, part == .end ? 8 : gap)
            .background(alignment: .topLeading) { RailBand(part: part, width: big ? 14 : 28).accessibilityHidden(true) }
    }
}

enum RailPart { case start, today, end }

/// Ein Stück des Bandes, so hoch wie seine Station.
private struct RailBand: View {
    let part: RailPart
    let width: CGFloat

    /// So weit reicht der dunkle Teil in die heutige Station: bis neben das Wort „Heute“.
    private static let done: CGFloat = 10

    var body: some View {
        ZStack(alignment: .topLeading) {
            switch part {
            case .start:
                UnevenRoundedRectangle(topLeadingRadius: 8, topTrailingRadius: 8).fill(Palette.accent).frame(width: width)
            case .today:
                Rectangle().fill(BandTone.open.color).frame(width: width)
                Rectangle().fill(Palette.accent).frame(width: width, height: Self.done)
                Capsule().fill(Palette.ink).frame(width: width + 12, height: 3).offset(x: -6, y: Self.done - 1.5)
            case .end:
                RailTip(shaft: width).fill(BandTone.open.color).frame(width: width + 16).offset(x: -8)
            }
        }
        .frame(maxHeight: .infinity, alignment: .topLeading)
    }
}

/// Letztes Stück: Schaft, der in eine Pfeilspitze nach unten ausläuft.
struct RailTip: Shape {
    let shaft: CGFloat

    func path(in rect: CGRect) -> Path {
        let half: CGFloat = min(shaft, rect.width) / 2
        let neck: CGFloat = max(rect.maxY - rect.width * 0.68, rect.minY)
        return Path { path in
            path.addLines([
                CGPoint(x: rect.midX - half, y: rect.minY), CGPoint(x: rect.midX + half, y: rect.minY), CGPoint(x: rect.midX + half, y: neck),
                CGPoint(x: rect.maxX, y: neck), CGPoint(x: rect.midX, y: rect.maxY), CGPoint(x: rect.minX, y: neck),
                CGPoint(x: rect.midX - half, y: neck)
            ])
            path.closeSubpath()
        }
    }
}

/// Akte, abgelehnt: Das Band läuft von der Absage weg und kommt als Weg zur Schlichtung zurück. Darunter, was zu tun ist.
@MainActor
struct RejectedLead: View {
    let file: CaseFile
    /// Seite der Schlichtungsstelle oder die Übersicht der EU.
    let link: CaseAction
    let perform: (CaseAction) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big: Bool = typeSize.isAccessibilitySize
        let isTight: Bool = PathSize.isTight
        VStack(alignment: .leading, spacing: 0) {
            PathHeadline(title: T("case.step.notLost"), text: T("turn.a11y.you") + " " + T("lead.claim", file.claimAmount.moneyInSentence))
            if file.kind == .flight, file.persons > 1 {
                Text(T("case.amount.persons", file.persons, file.amountHigh.money())).font(Typo.text(15, .regular, .subheadline))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            band(big: big, isTight: isTight).padding(.top, isTight ? 14 : 24)
            Text(T(file.isGerman ? "case.step.rejected" : "case.step.abroad")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, isTight ? 12 : 18)
            VStack(alignment: .leading, spacing: 8) {
                let steps = RejectedPath.steps
                ForEach(steps.indices, id: \.self) { StepRow(number: $0 + 1, text: steps[$0]) }
            }
            .padding(.top, 14)
            MainButton(title: RegistrationFields.actionTitle(link)) { perform(link) }
                .accessibilityIdentifier("main.\(link.rawValue)")
                .padding(.top, 18)
            TextLink(title: RegistrationFields.actionTitle(.conciliation)) { perform(.conciliation) }
                .accessibilityIdentifier("action.conciliation")
                .padding(.top, 8)
            AnswerRow(choices: [AnswerRow.Choice(title: T("deadlines.paid"), id: "action.paid") { perform(.paid) }])
                .padding(.top, 10)
        }
    }

    private func band(big: Bool, isTight: Bool) -> some View {
        let day: String = file.rejectedAt.map { T("rejected.on", $0.dayMonth) } ?? T("case.rejected")
        let goal: String = T(file.isGerman ? "case.tl.body" : "case.tl.body.abroad")
        return VStack(alignment: .leading, spacing: 8) {
            // Bei größter Schrift hat der hintere Schenkel keinen Platz für Worte; dann steht der Tag darüber.
            if big { Text(day).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true) }
            BandView(metrics: big ? .low : isTight ? .step : .deadline, look: .open, backText: big ? "" : day, frontText: goal)
                .padding(.horizontal, -BandMetrics.edge)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day + ". " + goal)
        .accessibilityIdentifier("rejectedBand")
    }
}
