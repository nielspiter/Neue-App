import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis eines Checks: das Foto, dann groß, wie dringend es ist, dann was zu sehen ist und was jetzt zu tun ist.
struct CheckResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let images: [UIImage]
    let analysis: PetCheckAnalysis
    let session: CheckSession
    let pet: Pet?
    let previous: HealthCheck?
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true` = danach die Akte zeigen.
    let onDone: (Bool) -> Void

    @State private var saved: HealthCheck?

    private var species: Species { pet?.species ?? Species(raw: analysis.speciesSeen) }
    private var floor: Urgency {
        Triage.floor(session: session, species: species, ageGroup: pet?.ageGroup ?? .adult)
    }
    private var level: Urgency { Triage.finalUrgency(analysis: analysis, floor: floor) }
    private var area: BodyArea { session.area == .other ? BodyArea(raw: analysis.areaSeen) : session.area }
    private var isPoor: Bool { analysis.photoQuality == "poor" }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognized }
            }
            .background(Palette.page.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(false) }
                }
            }
        }
        // Ein unklares Foto landet nur auf Wunsch in der Akte, sonst sofort, damit nichts verloren geht.
        .onAppear { if !isPoor { save() } }
    }

    private var notRecognized: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("result.none.title")).font(AppFont.title).foregroundStyle(Palette.ink)
                Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note).font(AppFont.body).foregroundStyle(Palette.ink)
                // Die eigenen Angaben gelten auch ohne brauchbares Foto.
                if floor >= .today {
                    DotLine(level: floor, text: floor.title)
                    EmergencyActions()
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
        .bottomAction { Button(T("result.retake"), action: onRetake).buttonStyle(.primary) }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                photo
                VStack(alignment: .leading, spacing: 26) {
                    verdict
                    if level == .emergency { EmergencyActions() }
                    if isPoor { poorPhoto }
                    seen
                    todo
                    if !analysis.warningSigns.isEmpty {
                        TextSection(title: T("result.warning"), tint: Palette.alarm) { Sentences(items: analysis.warningSigns) }
                    }
                    if let previous { CompareView(previous: previous, image: images[0], level: level) }
                    BodyScale(score: analysis.bodyCondition.valid(for: species), summary: analysis.bodyCondition.summary)
                    if !analysis.possibleCauses.isEmpty { CausesView(causes: analysis.possibleCauses) }
                    if !analysis.vetQuestions.isEmpty { forTheVet }
                    if let saved { FollowUpLine(check: saved) }
                    small
                }
                .padding(.horizontal, 24)
            }
            .padding(.bottom, 24)
        }
        .bottomAction {
            if isPoor {
                Button(T("result.retake"), action: onRetake).buttonStyle(.primary)
                Button(T("result.poor.keep")) {
                    save()
                    onDone(true)
                }
                .buttonStyle(QuietButtonStyle())
            } else {
                Button(T("result.done")) { onDone(true) }.buttonStyle(.primary)
            }
        }
    }

    // MARK: Teile

    private var photo: some View {
        Color.clear
            .frame(height: 260)
            .overlay { Image(uiImage: images[0]).resizable().scaledToFill() }
            .clipped()
            .accessibilityHidden(true)
    }

    private var verdict: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                Text(caption).font(AppFont.small).foregroundStyle(Palette.muted)
                DotLine(level: level, text: level.title, font: AppFont.title)
                    .accessibilityAddTraits(.isHeader)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            }
            UrgencyScale(level: level)
            if !analysis.urgencyReason.isEmpty, !Triage.raisedByAnswers(analysis: analysis, floor: floor) {
                Text(analysis.urgencyReason).font(AppFont.body).foregroundStyle(Palette.ink)
            }
            if Triage.raisedByAnswers(analysis: analysis, floor: floor) {
                Text(T("result.raised")).font(AppFont.body).foregroundStyle(Palette.ink)
            }
            Text(certainty).font(AppFont.small).foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var caption: String {
        let place = Spots.name(area: area, side: session.side, point: session.spot, species: species)
        return pet.map { "\($0.displayName) · \(place)" } ?? place
    }

    /// Wie sicher die Einschätzung ist, als Satz.
    private var certainty: String {
        let key: String
        switch analysis.confidenceLevel {
        case .high: key = "sure.high"
        case .medium: key = "sure.medium"
        default: key = "sure.low"
        }
        let reason = analysis.confidenceReason ?? ""
        return reason.isEmpty ? T(key) : T(key) + " " + reason
    }

    private var poorPhoto: some View {
        TextSection(title: T("result.poor.title")) {
            Text(analysis.note.isEmpty ? T("result.poor.body") : analysis.note).font(AppFont.body).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("result.poor.free")).font(AppFont.small).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var seen: some View {
        TextSection(title: T("result.seen")) {
            Sentences(items: [analysis.headline.sentence] + analysis.observations)
        }
    }

    private var todo: some View {
        TextSection(title: level == .watch ? T("result.care") : T("result.now")) {
            Sentences(items: [level.advice] + analysis.untilVet)
        }
    }

    private var forTheVet: some View {
        TextSection(title: T("result.vet")) {
            Sentences(items: analysis.vetQuestions)
            ShareLink(item: shareText) { Text(T("result.share")) }
                .buttonStyle(QuietButtonStyle())
        }
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 10) {
            Hairline().padding(.bottom, 6)
            if !isPoor, !analysis.note.isEmpty || analysis.photoQuality != "good" {
                Text(analysis.note.isEmpty ? T("result.photoLimited") : analysis.note)
                    .font(AppFont.rounded(.footnote)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VetDisclaimer()
            if isDemo {
                Text(T("result.demo")).font(AppFont.rounded(.footnote, .semibold)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            SourceLink(title: T("result.reportError"), url: AppRecipe.supportURL)
        }
    }

    private var shareText: String {
        var lines = [T("share.title", pet?.displayName ?? T("pet.yours"),
                       Spots.name(area: area, side: session.side, point: session.spot, species: species), Dates.medium(.now))]
        lines.append(level.title)
        lines.append(analysis.headline)
        lines += analysis.observations.map { "– " + $0 }
        let answers = Triage.answersText(since: session.since, general: session.general, flags: session.flags.sorted().joined(separator: ","))
        if !answers.isEmpty { lines.append(answers) }
        lines.append("")
        lines.append(T("result.vet") + ":")
        lines += analysis.vetQuestions.map { "– " + $0 }
        lines.append("")
        lines.append(T("report.footer"))
        return lines.joined(separator: "\n")
    }

    // MARK: Speichern

    private func save() {
        guard saved == nil, analysis.isUsable else { return }
        let check = HealthCheck(pet: pet, area: area, urgency: level, analysis: analysis, photo: ImagePrep.thumbnailJPEG(images[0]))
        check.place(session)
        check.sinceRaw = session.since
        check.generalRaw = session.general
        check.flagsRaw = session.flags.sorted().joined(separator: ",")
        context.insert(check)
        if let original = session.followUpOf {
            let query = FetchDescriptor<HealthCheck>(predicate: #Predicate { $0.id == original })
            if let earlier = (try? context.fetch(query))?.first {
                earlier.followUpDone = true
                if Triage.supersedes(earlier: earlier.urgency, vetVisited: earlier.vetVisited) { earlier.superseded = true }
                if level < .today { core.notePositiveMoment() }
            }
        }
        try? context.save()
        saved = check
        if !ScreenshotSupport.isRunning { CareReminders.refresh(context) }
        Achievements.evaluate(context: context, badges: badges)
    }
}

extension String {
    /// Überschrift als Satz: endet mit einem Punkt.
    var sentence: String {
        let text = trimmingCharacters(in: .whitespacesAndNewlines)
        guard let last = text.last, !".!?…".contains(last) else { return text }
        return text + "."
    }
}

/// Vorher und jetzt nebeneinander, darunter ein Satz.
struct CompareView: View {
    let previous: HealthCheck
    let image: UIImage
    let level: Urgency

    var body: some View {
        TextSection(title: T("result.compare")) {
            HStack(alignment: .top, spacing: 12) {
                column(Dates.ago(previous.date), level: previous.urgency) {
                    if let data = previous.photo, let before = UIImage(data: data) {
                        Image(uiImage: before).resizable().scaledToFill()
                    } else {
                        Palette.field
                    }
                }
                column(T("date.today"), level: level) { Image(uiImage: image).resizable().scaledToFill() }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Text(Self.trend(from: previous.urgency, to: level)).font(AppFont.body).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func column<Photo: View>(_ title: String, level: Urgency, @ViewBuilder photo: () -> Photo) -> some View {
        let picture = photo()
        return VStack(alignment: .leading, spacing: 6) {
            Color.clear.frame(height: 130).overlay { picture }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
            // „Gestern“, „Heute“: steht allein als Bildunterschrift.
            Text(title.prefix(1).uppercased() + title.dropFirst()).font(AppFont.small).foregroundStyle(Palette.muted)
            DotLine(level: level, text: level.short, font: AppFont.rounded(.subheadline, .semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    static func trend(from before: Urgency, to now: Urgency) -> String {
        if now < before { return T("result.trend.better") }
        if now > before { return T("result.trend.worse") }
        return T("result.trend.same")
    }
}

/// Mögliche Ursachen als Text; nie eine Diagnose.
struct CausesView: View {
    let causes: [PossibleCause]

    var body: some View {
        TextSection(title: T("result.causes")) {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(causes.enumerated()), id: \.offset) { _, cause in
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(cause.name) · \(Self.likelihood(cause.likelihood))").font(AppFont.strong).foregroundStyle(Palette.ink)
                        Text(cause.explanation).font(AppFont.small).foregroundStyle(Palette.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
            }
            Text(T("result.causes.note")).font(AppFont.rounded(.footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Unbekannte Werte heißen „möglich“, nie ein roher Schlüssel.
    static func likelihood(_ raw: String) -> String {
        T("likelihood.\(["likely", "possible", "less_likely"].contains(raw) ? raw : "possible")")
    }
}

/// Körperzustand als Linie mit neun Strichen, 4 und 5 markiert. Zeigt nichts, wenn kein Wert da ist.
struct BodyScale: View {
    let score: Int
    var summary = ""

    var body: some View {
        if score > 0 {
            TextSection(title: T("result.body")) {
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach(1...9, id: \.self) { value in
                        VStack(spacing: 6) {
                            Circle().fill(value == score ? Palette.ink : Color.clear).frame(width: 14, height: 14)
                            Capsule()
                                .fill((4...5).contains(value) ? Urgency.watch.color : Palette.line)
                                .frame(width: (4...5).contains(value) ? 6 : 3, height: 22)
                            Text(verbatim: "\(value)")
                                .font(AppFont.rounded(.footnote, value == score ? .bold : .regular)).monospacedDigit()
                                .foregroundStyle(value == score ? Palette.ink : Palette.muted)
                                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("report.body", score))
                Text(BodyScore.label(score)).font(AppFont.strong).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(summary.isEmpty ? T("result.body.caption") : summary + " " + T("result.body.caption"))
                    .font(AppFont.small).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

enum BodyScore {
    static func label(_ score: Int) -> String {
        switch score {
        case ..<1: return ""
        case 1...3: return T("body.thin")
        case 4...5: return T("body.ideal")
        case 6...7: return T("body.over")
        default: return T("body.obese")
        }
    }
}

/// „Kontrollfoto am Freitag“ mit Erinnerung. Um Erlaubnis gefragt wird erst beim Antippen.
struct FollowUpLine: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Bindable var check: HealthCheck
    @State private var refused = false

    var body: some View {
        if let date = check.followUpDate, !check.followUpDone, !check.superseded {
            TextSection(title: T("plan.follow", Dates.weekday(date))) {
                Text(T("plan.follow.d")).font(AppFont.body).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if Dates.days(from: .now, to: date) > 0 {
                    if check.wantsReminder {
                        Text(T("plan.reminder.on")).font(AppFont.strong).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("plan.reminder.off")) { set(false) }.buttonStyle(QuietButtonStyle())
                    } else if refused {
                        Text(T("rem.denied")).font(AppFont.small).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("rem.settings")) {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                        .buttonStyle(QuietButtonStyle())
                    } else {
                        Button(T("plan.reminder.ask")) {
                            Task { @MainActor in
                                if await Reminders.requestPermission() { set(true) } else { refused = true }
                            }
                        }
                        .buttonStyle(QuietButtonStyle())
                    }
                }
            }
        }
    }

    private func set(_ on: Bool) {
        check.wantsReminder = on
        try? context.save()
        CareReminders.refresh(context)
    }
}
