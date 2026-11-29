import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis des Selfies: erst groß der Typ mit Sicherheitsstufe, dann ob er bestätigt ist, der Nachbartyp mit dem
/// Merkmal, das den Unterschied macht, die Begründung je Merkmal und die Tücher-Probe. Ein klarer nächster Schritt.
struct ReadingResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]

    let image: UIImage
    let analysis: ColorAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen, optional mit Reiter, der danach offen sein soll.
    let onDone: (String?) -> Void

    @State private var reading: TypeReading?
    /// Typ vor diesem Selfie (für das Festschreiben).
    @State private var previousType: SeasonType?
    /// Dasselbe Foto wurde schon einmal ausgewertet: gleiches Ergebnis wie damals.
    @State private var sameAsBefore = false
    @State private var stored: ColorAnalysis?
    @State private var keepPhoto = false
    @State private var revealed = false
    @State private var showCorrection = false

    /// Das gültige Ergebnis: bei bekanntem Foto das gespeicherte, sonst das neue.
    private var result: ColorAnalysis { stored ?? analysis }
    private var type: SeasonType { reading?.type ?? result.type ?? .softSummer }
    private var confirmations: Int { ColorInsights.confirmations(readings, for: type) }
    /// Gleicher Zustand wie Typ-Seite, Farbpass und Export (Messlatte Nr. 37).
    private var certainty: Certainty {
        ColorInsights.currentCertainty(readings) ?? ColorInsights.certainty(ai: result.confidence, confirmations: confirmations)
    }

    var body: some View {
        NavigationStack {
            Group {
                if result.isUsable {
                    content
                } else if result.faceFound && result.isPoorLight {
                    EmptyStateView(systemImage: "sun.haze", title: T("reading.poor.title"),
                                   message: [T("reading.poor.body"), result.lightingIssue].filter { !$0.isEmpty }.joined(separator: "\n"),
                                   actionTitle: T("reading.retake"), action: onRetake)
                } else {
                    EmptyStateView(systemImage: "face.dashed", title: T("reading.none.title"),
                                   message: result.tip.isEmpty ? T("reading.none.body") : result.tip,
                                   actionTitle: T("reading.retake"), action: onRetake)
                }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { onDone(nil) } }
            }
        }
        .onAppear(perform: save)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                reveal
                if sameAsBefore { sameCard }
                stability
                if result.lighting == "ok" { lightingNote }
                if let other = result.runnerUpType { neighbour(other) }
                reasons
                DrapeView(image: image, type: type, neighbour: result.runnerUpType)
                keepPhotoToggle
                nextStepCard
                Label(T("honest.note"), systemImage: "info.circle")
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                if isDemo { DemoPill() }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button { onDone("type") } label: { Label(T("reading.done"), systemImage: "paintpalette.fill") }
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.bar)
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.2)) { revealed = true }
        }
    }

    // MARK: Großer Moment

    private var reveal: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AngularGradient(gradient: Gradient(colors: type.palette.map { Color(hex: $0) } + [Color(hex: type.palette[0])]), center: .center))
                    .frame(width: 190, height: 190)
                    .rotationEffect(.degrees(revealed ? 0 : -120))
                    .scaleEffect(revealed ? 1 : 0.6)
                Image(uiImage: image)
                    .resizable().scaledToFill()
                    .frame(width: 140, height: 140)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.cardBackground, lineWidth: 4))
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
            VStack(spacing: 6) {
                Text(T("reading.kicker", type.season.title)).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(theme.accent)
                Text(type.title).font(theme.heading(.largeTitle)).multilineTextAlignment(.center)
                Text(type.short).font(theme.font(.subheadline)).foregroundStyle(.secondary).multilineTextAlignment(.center)
                HStack(spacing: 8) {
                    InfoPill(T("certainty.label", certainty.title), systemImage: "scope", tint: theme.accent)
                    InfoPill(T("label.ai"), systemImage: "sparkles", tint: .secondary)
                }
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
            .opacity(revealed ? 1 : 0)
            .offset(y: revealed ? 0 : 16)
            if !result.why.isEmpty {
                Text(result.why).font(theme.font(.body)).frame(maxWidth: .infinity, alignment: .leading)
            }
            Label(keepPhoto ? T("privacy.kept") : T("privacy.selfie"), systemImage: "lock.fill")
                .font(theme.font(.caption))
                .foregroundStyle(.secondary)
        }
    }

    private var sameCard: some View {
        Card {
            Label(T("reading.same"), systemImage: "equal.circle.fill")
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(theme.accent)
        }
    }

    // MARK: Typ festschreiben

    @ViewBuilder
    private var stability: some View {
        if let previousType, let detected = result.type, !sameAsBefore {
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    if detected == previousType {
                        Label(T("reading.confirmed", confirmations), systemImage: "checkmark.seal.fill")
                            .font(theme.font(.subheadline, weight: .semibold))
                            .foregroundStyle(theme.accent)
                        Text(T("reading.confirmed.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    } else {
                        Label(T("reading.differs", detected.title, previousType.title), systemImage: "lock.fill")
                            .font(theme.font(.subheadline, weight: .semibold))
                        Text(T("reading.differs.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        let usingNew = reading?.chosenRaw.isEmpty ?? false
                        Button(usingNew ? T("reading.keep.old", previousType.title) : T("reading.take.new", detected.title)) {
                            guard let reading else { return }
                            reading.chosenRaw = usingNew ? previousType.rawValue : ""
                            try? context.save()
                            Haptics.tick()
                        }
                        .font(theme.font(.footnote, weight: .semibold))
                    }
                }
            }
        } else if previousType == nil, !sameAsBefore {
            Card {
                VStack(alignment: .leading, spacing: 4) {
                    Label(T("reading.first"), systemImage: "1.circle.fill")
                        .font(theme.font(.subheadline, weight: .semibold))
                    Text(T("reading.first.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var lightingNote: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("reading.light.ok"))
                if !result.lightingIssue.isEmpty { Text(result.lightingIssue).foregroundStyle(.secondary) }
            }
        } icon: {
            Image(systemName: "sun.haze.fill").foregroundStyle(.orange)
        }
        .font(theme.font(.footnote))
    }

    // MARK: Nachbartyp

    private func neighbour(_ other: SeasonType) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    HStack(spacing: -6) {
                        ForEach(Array(other.palette.prefix(3).enumerated()), id: \.offset) { _, color in
                            Circle().fill(Color(hex: color)).frame(width: 24, height: 24)
                                .overlay(Circle().stroke(Color.cardBackground, lineWidth: 2))
                        }
                    }
                    .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("reading.neighbour", other.title)).font(theme.font(.subheadline, weight: .semibold))
                        Text(T("certainty.label", (Certainty(rawValue: result.runnerUpConfidence) ?? .low).title))
                            .font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }
                if !result.runnerUpDifference.isEmpty {
                    Text(result.runnerUpDifference).font(theme.font(.subheadline))
                }
                Text(T("reading.neighbour.drape")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
    }

    // MARK: Begründung je Merkmal

    private var reasons: some View {
        Card {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(T("reading.traits")).font(theme.font(.headline, weight: .semibold))
                    Spacer()
                    InfoPill(T("label.ai"), systemImage: "sparkles", tint: .secondary)
                }
                TraitScale(title: T("trait.undertone"), left: T("trait.cool"), right: T("trait.warm"),
                           position: ColorInsights.scale(result.undertone), value: T("undertone.\(result.undertone)"))
                if !result.skin.isEmpty { feature(T("reading.skin"), result.skin, "hand.raised.fill") }
                TraitScale(title: T("trait.contrast"), left: T("trait.low"), right: T("trait.high"),
                           position: ColorInsights.scale(result.contrast), value: T("contrast.\(result.contrast)"))
                if !result.contrastNote.isEmpty { feature(T("trait.contrast"), result.contrastNote, "circle.lefthalf.filled") }
                TraitScale(title: T("trait.depth"), left: T("trait.light"), right: T("trait.deep"),
                           position: ColorInsights.scale(result.depth), value: T("depth.\(result.depth)"))
                TraitScale(title: T("trait.chroma"), left: T("trait.soft"), right: T("trait.bright"),
                           position: ColorInsights.scale(result.chroma), value: T("chroma.\(result.chroma)"))
                if !result.eyes.isEmpty { feature(T("reading.eyes"), result.eyes, "eye.fill") }
                if !result.hair.isEmpty { feature(T("reading.hair"), result.hair, "scissors") }
                feature(T("reading.metal"), T("metal.\(result.metal)"), "sparkle")
                Button { showCorrection = true } label: {
                    Label(T("correct.button"), systemImage: "pencil")
                }
                .font(theme.font(.subheadline, weight: .semibold))
            }
        }
        .sheet(isPresented: $showCorrection) {
            HintCorrectionSheet {
                showCorrection = false
                onRetake()
            }
        }
    }

    private func feature(_ title: String, _ text: String, _ symbol: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol).foregroundStyle(theme.accent).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                Text(text).font(theme.font(.subheadline))
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var keepPhotoToggle: some View {
        Toggle(isOn: $keepPhoto) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("reading.keepPhoto")).font(theme.font(.subheadline, weight: .semibold))
                Text(T("reading.keepPhoto.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
        .tint(theme.accent)
        .padding(16)
        .cardSurface()
        .onChange(of: keepPhoto) { _, keep in
            reading?.photo = keep ? ImagePrep.resized(image, maxSide: 1200).jpegData(compressionQuality: 0.8) : nil
            try? context.save()
        }
    }

    private var nextStepCard: some View {
        let step = ColorInsights.nextStep(confirmations: confirmations, hasPhoto: keepPhoto)
        return Card {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("next.label")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary).textCase(.uppercase)
                Text(step.title).font(theme.font(.headline, weight: .semibold))
                Text(step.detail).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                if step == .confirm {
                    Button(T("next.remind")) { Task { await ConfirmReminder.schedule() } }
                        .font(theme.font(.subheadline, weight: .semibold))
                }
            }
        }
    }

    // MARK: Speichern (nur das Ergebnis; das Foto nur auf Wunsch)

    private func save() {
        guard reading == nil, stored == nil else { return }
        let hash = ColorInsights.fingerprint(image, hints: SelfHints(answers: OnboardingStore.load()).promptValue)
        if let known = ColorInsights.sameImage(hash, in: readings), let old = known.analysis {
            // Gleiches Foto, gleiches Ergebnis (Messlatte A9): nichts neu speichern.
            stored = old
            reading = known
            sameAsBefore = true
            return
        }
        guard analysis.isUsable, let detected = analysis.type else { return }
        let previous = readings.first?.type
        previousType = previous
        let new = TypeReading(analysis: analysis, photoHash: hash)
        if let locked = ColorInsights.lockedChoice(previous: previous, detected: detected) {
            new.chosenRaw = locked.rawValue
        }
        context.insert(new)
        try? context.save()
        reading = new
        Haptics.success()
        core.notePositiveMoment()
        Achievements.evaluate(context: context, badges: badges)
    }
}

/// Erinnerung an das Bestätigungs-Selfie (morgen, bei Tageslicht).
enum ConfirmReminder {
    static let id = "farbsaison.confirm"

    static func schedule() async {
        guard await Reminders.requestPermission() else { return }
        await Reminders.scheduleOnce(id: id, afterDays: 1, hour: 11, title: T("reminder.title"), body: T("reminder.body"))
    }
}
