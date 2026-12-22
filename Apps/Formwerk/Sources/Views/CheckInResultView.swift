import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis eines Check-ins: Foto mit Körperlinie, Spanne groß, dann Muskelgruppen, Schwerpunkte und Speichern.
struct CheckInResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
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

    @State private var outline: BodyOutline?
    @State private var outlineReady = false
    @State private var saveWeight = false
    @State private var weight: Double = 75
    @State private var isSaving = false
    @State private var saved = false
    @State private var saveFailed = false
    @State private var showCorrection = false
    @AppStorage(CheckInReminder.storageKey) private var remindNext = false
    /// Die Frage nach der Erinnerung nur zeigen, solange sie noch aus ist (beim ersten Speichern anbieten).
    @State private var offerReminder = !CheckInReminder.isOn

    private var plan: BodyPlan? { planStore.plan }
    private var hideNumbers: Bool { plan?.hideBodyFat ?? false }
    /// Letzter Check-in mit Auswertung: Nur damit lässt sich eine Stufe vergleichen.
    private var previous: CheckIn? { checkIns.first { $0.analysisData != nil } }
    private var needsCare: Bool {
        analysis.wellbeingFlag || (plan?.needsCare(bodyFat: analysis.bodyFat) ?? false)
    }

    var body: some View {
        Group {
            if analysis.isUsable { content } else { unusable }
        }
        .background(Ink.ground.ignoresSafeArea())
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
        .alert(T("save.failed"), isPresented: $saveFailed) { Button(T("common.ok")) {} }
        .task {
            if let last = checkIns.first(where: { $0.weightKg > 0 })?.weightKg { weight = last } else { weight = plan?.weightKg ?? 75 }
            outline = ScreenshotSupport.opensAnalysis ? ScreenshotSupport.liveOutline : await OutlineVision.outline(from: images[0])
            outlineReady = true
        }
    }

    // MARK: Unbrauchbares Foto

    private var unusable: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Image(uiImage: images[0]).resizable().scaledToFill()
                    .frame(width: 150, height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .accessibilityHidden(true)
                Text(issueTitle).font(.wide(.title2)).foregroundStyle(Ink.text)
                Text(analysis.issue == "looks_underage" ? T("issue.looks_underage.d") : T("issue.generic.d"))
                    .font(.body).foregroundStyle(Ink.sub)
                if !analysis.note.isEmpty {
                    Text(analysis.note).font(.subheadline).foregroundStyle(Ink.sub)
                }
                Text(T("result.notCounted")).font(.footnote).foregroundStyle(Ink.sub)
                if analysis.issue != "looks_underage" {
                    Button(T("result.retake"), action: onRetake).buttonStyle(.formMain).padding(.top, 8)
                }
                Button(T("common.close"), action: onDone).buttonStyle(.formQuiet)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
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

    // MARK: Ergebnis

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                hero
                if needsCare { CareNote(text: T("care.result")) }
                if !analysis.summary.isEmpty {
                    Text(analysis.summary).font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                }
                regions
                focusBlock
                if !analysis.posture.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        FormHeading(T("result.posture"))
                        Text(analysis.posture).font(.subheadline).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
                    }
                }
                options
                footnotes
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var header: some View {
        HStack {
            Text(T("result.title")).font(.wide(.title2)).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            Button(action: onDone) {
                Image(systemName: "xmark").font(.body.weight(.semibold)).foregroundStyle(Ink.text).frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("common.close"))
        }
        .padding(.top, 8)
    }

    @ViewBuilder
    private var hero: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 16) {
                photo
                figures
            }
        } else {
            HStack(alignment: .top, spacing: 18) {
                photo
                figures
            }
        }
    }

    private var photo: some View {
        VStack(alignment: .leading, spacing: 8) {
            PhotoWithContour(image: images[0], outline: outline).frame(width: 160, height: 213)
            if images.count > 1 {
                HStack(spacing: 8) {
                    ForEach(images.indices.dropFirst(), id: \.self) { index in
                        Image(uiImage: images[index]).resizable().scaledToFill()
                            .frame(width: 76, height: 100)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .accessibilityLabel(index == 1 ? T("photo.side") : T("photo.back"))
                    }
                }
            }
            if outlineReady, outline == nil {
                Text(T("result.noLine")).font(.caption).foregroundStyle(Ink.sub).frame(width: 160, alignment: .leading)
            }
        }
    }

    private var figures: some View {
        VStack(alignment: .leading, spacing: 12) {
            if hideNumbers {
                // Ohne Körperfett-Zahl: Stärken in Worten statt einer Note für den Körper.
                Text(T("result.strengths.title")).font(.subheadline).foregroundStyle(Ink.sub)
                Text(strongest.isEmpty ? T("result.strengths.none") : strongest)
                    .font(.wide(.title3)).foregroundStyle(Ink.text)
            } else {
                Text(T("result.bodyFat")).font(.subheadline).foregroundStyle(Ink.sub)
                BigFigure(analysis.bodyFat.text, size: 40)
                BodyFatScale(range: analysis.bodyFat)
                Text(confidenceText).font(.subheadline.weight(.semibold)).foregroundStyle(Ink.text)
                Text(T("result.why")).font(.footnote).foregroundStyle(Ink.sub)
                if let change {
                    Text(change).font(.footnote).foregroundStyle(Ink.sub)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var strongest: String {
        analysis.visibleRegions.filter { RegionLevel(score: $0.score) == .ahead }.map { BodyRegion.title(for: $0.region) }.joined(separator: ", ")
    }

    private var confidenceText: String {
        switch analysis.confidence {
        case "high": return T("confidence.high")
        case "medium": return T("confidence.medium")
        default: return T("confidence.low")
        }
    }

    private var change: String? {
        guard let previous, previous.bfHigh > 0 else { return nil }
        return T("result.since", previous.date.shortDay, BodyFatChange.text(before: previous.bodyFat, after: analysis.bodyFat))
    }

    private var regions: some View {
        FormSurface {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("result.regions")).font(.wide(.title3)).foregroundStyle(Ink.text).padding(.bottom, 6)
                ForEach(analysis.visibleRegions) { rating in
                    Hairline()
                    RegionLine(region: rating.region, score: rating.score,
                               previous: previous?.score(for: rating.region), comment: rating.comment)
                }
                Text(T("result.regions.d")).font(.footnote).foregroundStyle(Ink.sub).padding(.top, 8)
                if canReanalyze, !saved {
                    Button(T("correct.open")) { showCorrection = true }.buttonStyle(.formText)
                }
            }
        }
    }

    @ViewBuilder
    private var focusBlock: some View {
        if !analysis.focus.isEmpty {
            FormHeading(needsCare ? T("result.focus.care") : T("result.focus"))
            ForEach(analysis.focus.prefix(3)) { FocusLine(focus: $0) }
        }
    }

    /// Gewicht dazu und Erinnerung an den nächsten Termin im eigenen Rhythmus.
    private var options: some View {
        VStack(alignment: .leading, spacing: 12) {
            Hairline()
            Toggle(T("result.weight.toggle"), isOn: $saveWeight)
            if saveWeight {
                Stepper(value: $weight, in: 40...200, step: 0.1) {
                    Text("\(weight.oneDecimal) kg").font(.wide(.title3)).monospacedDigit()
                }
            }
            if offerReminder, let plan {
                Toggle(T("result.remind", CheckInReminder.date(plan: plan, last: .now).weekdayDay), isOn: $remindNext)
            }
        }
        .foregroundStyle(Ink.text)
        .tint(theme.accent)
    }

    private var footnotes: some View {
        VStack(alignment: .leading, spacing: 8) {
            if isDemo { Text(T("result.demo")).font(.footnote.weight(.semibold)).foregroundStyle(Ink.text) }
            Text(T("result.estimate")).font(.footnote).foregroundStyle(Ink.sub)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var actions: some View {
        VStack(spacing: 0) {
            Hairline()
            VStack(spacing: 2) {
                Button(saved ? T("result.saved") : T("result.save")) { Task { await save() } }
                    .buttonStyle(.formMain)
                    .disabled(saved || isSaving)
                if !saved {
                    Button(T("result.discard"), action: onDone).buttonStyle(.formQuiet)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
        }
        .background(Ink.ground)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func save() async {
        guard !isSaving, !saved else { return }
        isSaving = true
        defer { isSaving = false }
        let hadOne = previous != nil
        let line: BodyOutline?
        if outlineReady { line = outline } else { line = await OutlineVision.outline(from: images[0]) }
        let kilos = saveWeight ? (weight * 10).rounded() / 10 : 0
        do {
            try CheckInStore.add(images: images, outline: line, analysis: analysis, weightKg: kilos, in: context)
        } catch {
            saveFailed = true
            return
        }
        if kilos > 0 { planStore.plan?.weightKg = kilos }
        Haptics.success()
        withAnimation { saved = true }
        if hadOne { core.notePositiveMoment() }
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        // Nächster Termin ab heute; fragt nur nach der Erlaubnis, wenn der Nutzer die Erinnerung eingeschaltet hat.
        if !(await CheckInReminder.reschedule(plan: planStore.plan, last: .now)) { remindNext = false }
        try? await Task.sleep(nanoseconds: 700_000_000)
        onDone()
    }
}
