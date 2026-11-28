import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis eines Check-ins: Fotos als Streifen, Spanne groß, dann Muskelgruppen, Fokus und Speichern.
struct CheckInResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]

    let images: [UIImage]
    let analysis: PhysiqueAnalysis
    let isDemo: Bool
    let onDone: () -> Void
    let onRetake: () -> Void
    var canReanalyze = false
    var reanalyze: ([String: String]) -> Void = { _ in }

    @State private var saveWeight = false
    @State private var weight: Double = 75
    @State private var saved = false
    @State private var celebrate = false
    @State private var showCorrection = false
    @AppStorage(CheckInReminder.storageKey) private var remindNext = false
    /// Die Frage nach der Erinnerung nur zeigen, solange sie noch aus ist (beim ersten Speichern anbieten).
    @State private var offerReminder = !CheckInReminder.isOn

    private var plan: BodyPlan? { planStore.plan }
    private var hideNumbers: Bool { plan?.hideBodyFat ?? false }
    private var previous: CheckIn? { checkIns.first }
    private var needsCare: Bool {
        analysis.wellbeingFlag || (plan?.needsCare(bodyFat: analysis.bodyFat) ?? false)
    }

    var body: some View {
        ZStack {
            if analysis.isUsable {
                content
            } else {
                unusable
            }
            if celebrate { ConfettiView() }
        }
        .screenBackground()
        .sheet(isPresented: $showCorrection) {
            CorrectionSheet(
                title: T("correct.title"),
                fields: [
                    CorrectionField(label: T("correct.hidden"), placeholder: T("correct.hidden.ph")),
                    CorrectionField(label: T("correct.training"), placeholder: T("correct.training.ph"))
                ]
            ) { changes in
                reanalyze(changes)
            }
        }
        .onAppear {
            if let last = previous?.weightKg, last > 0 { weight = last } else { weight = plan?.weightKg ?? 75 }
        }
    }

    // MARK: Unbrauchbares Foto

    private var unusable: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(uiImage: images[0]).resizable().scaledToFill()
                .frame(width: 150, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            Text(issueTitle).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(issueBody).font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            if !analysis.note.isEmpty {
                Text(analysis.note).font(theme.font(.footnote)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
            Text(T("result.notCounted")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            if analysis.issue != "looks_underage" {
                Button(T("result.retake"), action: onRetake).buttonStyle(.primary)
            }
            Button(T("common.close"), action: onDone).buttonStyle(.secondary)
        }
        .padding(28)
    }

    private var issueTitle: String {
        switch analysis.issue {
        case "no_person": return T("issue.no_person")
        case "several_people": return T("issue.several_people")
        case "looks_underage": return T("issue.looks_underage")
        case "too_dark": return T("issue.too_dark")
        case "clothing_hides_body": return T("issue.clothing")
        default: return T("issue.pose")
        }
    }

    private var issueBody: String {
        analysis.issue == "looks_underage" ? T("issue.looks_underage.d") : T("issue.generic.d")
    }

    // MARK: Ergebnis

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                photoStrip
                if needsCare {
                    CareCard(text: T("care.result"))
                }
                hero
                if !analysis.changeVsPrevious.isEmpty, previous != nil {
                    changeCard
                }
                if !analysis.strengths.isEmpty {
                    SectionHeader(T("result.strengths"))
                    FlowLayout(spacing: 8) {
                        ForEach(analysis.strengths, id: \.self) { Chip($0, systemImage: "star.fill") }
                    }
                }
                regionsCard
                if canReanalyze, !saved {
                    Button {
                        showCorrection = true
                    } label: {
                        Label(T("correct.open"), systemImage: "text.badge.plus")
                    }
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.accent)
                }
                if !analysis.focus.isEmpty {
                    SectionHeader(needsCare ? T("result.focus.care") : T("result.focus"))
                    ForEach(Array(analysis.focus.prefix(3).enumerated()), id: \.offset) { index, focus in
                        FocusCard(focus: focus, index: index + 1)
                    }
                }
                if !analysis.posture.isEmpty {
                    Card {
                        Label {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(T("result.posture")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                                Text(analysis.posture).font(theme.font(.subheadline))
                            }
                        } icon: {
                            Image(systemName: "figure.stand.line.dotted.figure.stand").foregroundStyle(theme.accent)
                        }
                    }
                }
                weightCard
                reminderCard
                if isDemo { DemoPill() }
                Text(T("result.estimate")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                MedicalDisclaimer()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var photoStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: images.count == 1 ? 170 : 120, height: images.count == 1 ? 226 : 160)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(alignment: .bottomLeading) {
                            Text(photoLabel(index))
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(.black.opacity(0.4), in: Capsule())
                                .padding(8)
                        }
                }
            }
            .padding(.vertical, 4)
        }
        .overlay(alignment: .topTrailing) {
            Button(action: onDone) {
                Image(systemName: "xmark")
                    .font(.body.weight(.bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 38, height: 38)
                    .background(.thinMaterial, in: Circle())
            }
            .accessibilityLabel(T("common.close"))
        }
        .padding(.top, 8)
    }

    private func photoLabel(_ index: Int) -> String {
        switch index {
        case 0: return T("photo.front")
        case 1: return T("photo.side")
        default: return T("photo.back")
        }
    }

    @ViewBuilder
    private var hero: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                if hideNumbers {
                    // Ohne Körperfett-Zahl: Stärken in Worten statt einer Note für den Körper.
                    Text(T("result.strengths.title")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                    let top = analysis.visibleRegions.filter { RegionLevel(score: $0.score) == .ahead }.map { BodyRegion.title(for: $0.region) }
                    Text(top.isEmpty ? T("result.strengths.none") : top.joined(separator: " · "))
                        .font(theme.heading(.title2))
                        .foregroundStyle(theme.gradient)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(T("result.bodyFat")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        CountUp(analysis.bodyFat.low, font: .system(size: 60, weight: .heavy, design: theme.fontDesign))
                        Text("–").font(.system(size: 44, weight: .heavy, design: theme.fontDesign))
                        CountUp(analysis.bodyFat.high, font: .system(size: 60, weight: .heavy, design: theme.fontDesign))
                        Text("%").font(theme.font(.title2, weight: .bold)).foregroundStyle(.secondary)
                    }
                    .foregroundStyle(theme.gradient)
                    BodyFatScale(range: analysis.bodyFat)
                }
                confidence
                if !analysis.summary.isEmpty {
                    Text(analysis.summary).font(theme.font(.body))
                }
            }
        }
    }

    private var confidence: some View {
        VStack(alignment: .leading, spacing: 6) {
            ConfidenceBadge(Confidence(analysis.confidence), reason: analysis.note.isEmpty ? nil : analysis.note, style: .meter)
            SourceNote(.estimated)
        }
    }

    private var changeCard: some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "arrow.left.and.right.righttriangle.left.righttriangle.right.fill")
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 36, height: 36)
                    .background(theme.gradient, in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("result.change")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                    Text(analysis.changeVsPrevious).font(theme.font(.subheadline))
                }
            }
        }
    }

    private var regionsCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("result.regions")).font(theme.heading(.headline))
                ForEach(analysis.visibleRegions) { rating in
                    RegionBar(region: rating.region, score: rating.score,
                              previous: previous?.score(for: rating.region), comment: rating.comment)
                }
                Text(T("result.regions.d")).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    /// Erinnerung an den nächsten Termin im eigenen Rhythmus (Soll P4, Messlatte B3.2).
    @ViewBuilder
    private var reminderCard: some View {
        if offerReminder, let plan {
            Card {
                VStack(alignment: .leading, spacing: 6) {
                    Toggle(isOn: $remindNext) {
                        Text(T("result.remind", CheckInReminder.date(plan: plan, last: .now).formatted(.dateTime.weekday(.wide).day().month(.wide))))
                            .font(theme.font(.subheadline, weight: .semibold))
                    }
                    Text(T("result.remind.d", plan.rhythmWeeks)).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var weightCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Toggle(T("result.weight.toggle"), isOn: $saveWeight)
                    .font(theme.font(.subheadline, weight: .semibold))
                if saveWeight {
                    Stepper(value: $weight, in: 40...200, step: 0.1) {
                        Text("\(weight.oneDecimal) kg").font(theme.font(.title3, weight: .bold)).monospacedDigit()
                    }
                }
            }
        }
    }

    private var actions: some View {
        VStack(spacing: 10) {
            Button {
                save()
            } label: {
                Label(saved ? T("result.saved") : T("result.save"), systemImage: saved ? "checkmark" : "square.and.arrow.down.fill")
            }
            .buttonStyle(.primary)
            .disabled(saved)
            if !saved {
                Button(T("result.discard"), action: onDone)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func save() {
        let hadOne = !checkIns.isEmpty
        let main = ImagePrep.resized(images[0], maxSide: 1280).jpegData(compressionQuality: 0.75)
        let extras = images.dropFirst().compactMap { ImagePrep.thumbnailJPEG($0) }
        context.insert(CheckIn(photo: main, extraPhotos: Array(extras), analysis: analysis, weightKg: saveWeight ? (weight * 10).rounded() / 10 : 0))
        if saveWeight, var plan = planStore.plan {
            plan.weightKg = (weight * 10).rounded() / 10
            planStore.plan = plan
        }
        try? context.save()
        Haptics.success()
        withAnimation(.spring) { saved = true }
        if hadOne {
            celebrate = true
            core.notePositiveMoment()
        }
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        Task {
            // Nächster Termin ab heute; fragt beim ersten Mal nach der Erlaubnis für Mitteilungen.
            if !(await CheckInReminder.reschedule(plan: planStore.plan, last: .now)) { remindNext = false }
        }
        Task {
            try? await Task.sleep(nanoseconds: celebrate ? 2_000_000_000 : 900_000_000)
            onDone()
        }
    }
}
