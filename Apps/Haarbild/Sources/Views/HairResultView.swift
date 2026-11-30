import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis eines Haar-Checks: Kopfkarte mit Dichte je Zone, Stufe als Schätzung, Kopfhaut, Pflegeplan, Speichern.
struct HairResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \HairCheck.date, order: .reverse) private var checks: [HairCheck]

    let images: [UIImage]
    let analysis: HairAnalysis
    let isDemo: Bool
    /// Nachfragen oder ergänzen: dieselben Fotos mit der Frage neu auswerten (kostet keine Gratis-Auswertung).
    var canAsk: Bool = false
    var onAsk: ([String: String]) -> Void = { _ in }
    let onDone: () -> Void
    let onRetake: () -> Void

    @State private var adoptCare = true
    @State private var saved = false
    @State private var celebrate = false
    @State private var showAsk = false
    /// Nach dem Speichern steht dieser Check selbst in `checks`; für die Stufen-Rechnung nicht doppelt zählen.
    @State private var savedCheck: HairCheck?
    /// Zeitpunkt dieses Ergebnisses (fest, damit sich die Rechnung beim Neuzeichnen nicht verschiebt).
    @State private var resultDate = Date()

    /// Die eine Quelle für das Stufen-Wort je Zone (Messlatte Nr. 37): gleich wie Fahrplan, Liste und Arzt-Blatt.
    private var held: [HairZone: DensityLevel] {
        HairMath.heldLevels(new: analysis, date: resultDate, history: checks.filter { $0 !== savedCheck })
    }

    private var previousHeld: [HairZone: DensityLevel] {
        guard let previous else { return [:] }
        return HairMath.heldLevels(of: previous, in: checks.filter { $0 !== savedCheck })
    }

    /// Weicht die rohe Schätzung dieses Fotos von der gehaltenen Stufe ab, als Zusatz statt als neues Wort.
    private func rawHint(_ zone: HairZone) -> String? {
        guard let density = analysis.density(zone), let shown = held[zone] else { return nil }
        let raw = DensityLevel(density)
        if raw > shown { return T("level.raw.denser") }
        if raw < shown { return T("level.raw.thinner") }
        return nil
    }

    private var previous: HairCheck? { checks.latestReliable }

    /// Im Beispiel-Modus kommt vom Kern nur eine Farbfläche: dann die gezeichneten Zonen-Ansichten zeigen, passend zur Auswertung.
    private var shownImages: [UIImage] {
        guard isDemo, images.count == 1 else { return images }
        return HairZone.allCases.map { DemoArt.hair(zone: $0, density: analysis.density($0) ?? 6, seed: 3) }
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
        .onAppear {
            // Bildschirmfoto „Nachfragen“ (`-showAsk YES`), nur im Beispiel-Modus.
            if isDemo, UserDefaults.standard.bool(forKey: "showAsk") { showAsk = true }
        }
        .sheet(isPresented: $showAsk) {
            CorrectionSheet(title: T("ask.title"), fields: [
                CorrectionField(label: T("ask.question"), placeholder: T("ask.question.p")),
                CorrectionField(label: T("ask.fact"), placeholder: T("ask.fact.p"))
            ]) { additions in
                onAsk(additions)
            }
        }
    }

    // MARK: Unbrauchbares Foto

    private var unusable: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(uiImage: shownImages[0]).resizable().scaledToFill()
                .frame(width: 150, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            Text(issueTitle).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.issue == "looks_underage" ? T("issue.looks_underage.d") : T("issue.generic.d"))
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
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
        case "several_people": return T("issue.several_people")
        case "looks_underage": return T("issue.looks_underage")
        case "too_dark": return T("issue.too_dark")
        case "blurry": return T("issue.blurry")
        case "covered": return T("issue.covered")
        default: return T("issue.no_hair")
        }
    }

    // MARK: Ergebnis

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                topBar
                if analysis.seeDoctor {
                    DoctorCard(text: analysis.doctorReason.isEmpty ? T("doctor.generic") : analysis.doctorReason)
                }
                if let answer = analysis.answer, !answer.isEmpty {
                    answerCard(answer)
                }
                hero
                if analysis.weakComparison, previous != nil {
                    comparisonWarning
                }
                photoStrip
                if !analysis.changeVsPrevious.isEmpty, previous != nil {
                    changeCard
                }
                if analysis.hasZones {
                    stageCard
                    zonesCard
                }
                observations
                if !analysis.carePlan.isEmpty {
                    careCard
                }
                if isDemo { DemoPill() }
                Text(T("result.estimate")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                MedicalDisclaimer(text: T("disclaimer"))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var topBar: some View {
        HStack {
            Text(T("result.title")).font(theme.heading(.title2))
            Spacer()
            Button(action: onDone) {
                Image(systemName: "xmark")
                    .font(.body.weight(.bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 38, height: 38)
                    .background(.thinMaterial, in: Circle())
            }
            .accessibilityLabel(T("common.close"))
        }
        .padding(.top, 12)
    }

    /// Wichtigste Aussage zuerst: Urteil zum letzten Mal in Worten (oder Startbild mit Muster), daneben die Kopfkarte.
    private var verdict: HairMath.Verdict { HairMath.verdict(from: previous?.analysis, to: analysis) }

    private var hero: some View {
        Card(padding: 20) {
            VStack(spacing: 14) {
                HStack(alignment: .center, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(previous == nil ? T("result.hero.first") : T("result.vs", previous!.date.shortDay))
                            .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                        VerdictText(verdict: verdict)
                            .font(.system(.title, design: theme.fontDesign).weight(.semibold))
                            .foregroundStyle(verdict == .notComparable ? AnyShapeStyle(Color.orange) : AnyShapeStyle(theme.gradient))
                            .fixedSize(horizontal: false, vertical: true)
                        if analysis.hasStage {
                            Text(T("result.hero.stage", analysis.hairScale.title, analysis.stageText))
                                .font(theme.font(.subheadline))
                        }
                        confidence
                    }
                    Spacer(minLength: 0)
                    // Kopf-Figur nur, wenn sich die Zonen unterscheiden; dreimal dieselbe Stufe sagt nichts.
                    if zonesDiffer {
                        ScalpMap(density: { held[$0]?.representative })
                            .frame(width: 118)
                    }
                }
                if verdict == .unchanged {
                    Text(T("result.unchanged.note")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                if !analysis.summary.isEmpty {
                    Text(analysis.summary).font(theme.font(.body)).frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private var zonesDiffer: Bool {
        Set(held.values).count > 1
    }

    private var confidence: some View {
        let (text, icon, tint): (String, String, Color) = {
            switch analysis.confidence {
            case "high": return (T("conf.high"), "checkmark.shield.fill", .green)
            case "low": return (T("conf.low"), "questionmark.circle.fill", .orange)
            default: return (T("conf.medium"), "shield.lefthalf.filled", .blue)
            }
        }()
        return InfoPill(text, systemImage: icon, tint: tint)
    }

    private var photoStrip: some View {
        HStack(alignment: .top, spacing: 10) {
            ForEach(Array(shownImages.prefix(3).enumerated()), id: \.offset) { index, image in
                VStack(spacing: 6) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 140)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    Text(HairZone.allCases[index].title).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    // Begründung der KI direkt unter dem eigenen Foto.
                    if let level = held[HairZone.allCases[index]] {
                        Text(level.title).font(theme.font(.caption, weight: .semibold))
                    }
                    if let hint = rawHint(HairZone.allCases[index]) {
                        Text(hint).font(.caption2).foregroundStyle(.secondary)
                            .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                    }
                    if let comment = analysis.zones.first(where: { $0.zone == HairZone.allCases[index].rawValue })?.comment, !comment.isEmpty {
                        Text(comment).font(.caption2).foregroundStyle(.secondary)
                            .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .top)
            }
            ForEach(min(shownImages.count, 3)..<3, id: \.self) { index in
                VStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
                        .foregroundStyle(Color.secondary.opacity(0.4))
                        .frame(height: 140)
                        .overlay {
                            Text(T("result.missing")).font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center).padding(6)
                        }
                    Text(HairZone.allCases[index].title).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                }
            }
        }
    }

    /// Ehrlich sagen, wenn die Fotos nicht gut zum letzten Check passen.
    private var comparisonWarning: some View {
        Card {
            Label {
                VStack(alignment: .leading, spacing: 4) {
                    Text(analysis.comparable == "no" ? T("result.compare.no") : T("result.compare.partly"))
                        .font(theme.font(.subheadline, weight: .semibold))
                    Text(analysis.comparableNote.isEmpty ? T("result.compare.d") : analysis.comparableNote)
                        .font(theme.font(.caption))
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
            }
        }
    }

    private var changeCard: some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "square.2.layers.3d")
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

    private var stageCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(T("result.stage")).font(theme.heading(.headline))
                    Spacer()
                    Text(analysis.hairScale.title).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                }
                if analysis.hasStage {
                    StageScale(scale: analysis.hairScale, low: analysis.stageLow, high: analysis.stageHigh)
                    Text(T("result.stage.value", analysis.stageText)).font(theme.font(.subheadline, weight: .semibold))
                    Text(analysis.hairScale.describe(analysis.stageLow)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                } else {
                    Text(T("scale.none.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                if !analysis.pattern.isEmpty {
                    Text(analysis.pattern).font(theme.font(.subheadline))
                }
                Text(T("result.stage.foot")).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var zonesCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("result.zones")).font(theme.heading(.headline))
                ForEach(HairZone.allCases) { zone in
                    ZoneDots(zone: zone, value: held[zone]?.representative, previous: previousHeld[zone]?.representative,
                             comment: nil,
                             notComparable: analysis.comparable == "no")
                }
                Text(T("result.zones.d")).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var observations: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("result.about")).font(theme.heading(.headline))
                if !analysis.hairType.isEmpty {
                    KeyValueRow(T("result.hairType"), value: analysis.hairType, systemImage: "scribble")
                }
                KeyValueRow(T("result.scalp"), value: scalpTitle, systemImage: "circle.hexagongrid")
                if let condition = analysis.hairCondition, !condition.isEmpty {
                    KeyValueRow(T("result.condition"), value: condition, systemImage: "wand.and.rays")
                }
                if !analysis.scalpNote.isEmpty {
                    Text(analysis.scalpNote).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var scalpTitle: String {
        switch analysis.scalp {
        case "healthy": return T("scalp.healthy")
        case "dry": return T("scalp.dry")
        case "oily": return T("scalp.oily")
        case "flaky": return T("scalp.flaky")
        case "irritated": return T("scalp.irritated")
        default: return T("scalp.not_visible")
        }
    }

    private func answerCard(_ text: String) -> some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "text.bubble.fill")
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 36, height: 36)
                    .background(theme.gradient, in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("ask.answer")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                    Text(text).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// Kurzer Text zum Teilen (Nachricht an Friseur oder Hautarzt); Fotos bleiben dabei auf dem iPhone.
    private var shareText: String {
        var lines = ["Haarbild · \(Date.now.shortDay)"]
        if !analysis.summary.isEmpty { lines.append(analysis.summary) }
        if analysis.hasStage { lines.append(T("result.hero.stage", analysis.hairScale.title, analysis.stageText) + " (" + conf(analysis.confidence) + ")") }
        if previous != nil, analysis.weakComparison {
            lines.append(analysis.comparable == "no" ? T("result.compare.no") : T("result.compare.partly"))
        }
        lines.append(T("result.scalp") + ": " + scalpTitle)
        if let condition = analysis.hairCondition, !condition.isEmpty { lines.append(condition) }
        if let answer = analysis.answer, !answer.isEmpty { lines.append(answer) }
        for step in analysis.carePlan.prefix(5) { lines.append("• " + step.title + ": " + step.detail) }
        lines.append(T("disclaimer"))
        return lines.joined(separator: "\n")
    }

    private var careCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("result.care")).font(theme.heading(.headline))
                ForEach(Array(analysis.carePlan.prefix(5).enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(index + 1)")
                            .font(.system(.subheadline, design: theme.fontDesign).weight(.bold))
                            .foregroundStyle(theme.onAccent)
                            .frame(width: 28, height: 28)
                            .background(theme.gradient, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(step.title).font(theme.font(.subheadline, weight: .semibold))
                            Text(step.detail).font(theme.font(.caption)).foregroundStyle(.secondary)
                            if !step.reason.isEmpty {
                                Text(step.reason).font(theme.font(.caption).italic()).foregroundStyle(.secondary)
                            }
                            Text(frequencyText(step.frequency)).font(.caption2.weight(.semibold)).foregroundStyle(theme.accent)
                        }
                    }
                }
                Toggle(T("result.adopt"), isOn: $adoptCare)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .tint(theme.accent)
            }
        }
    }

    private func frequencyText(_ frequency: String) -> String {
        switch frequency {
        case "daily": return T("freq.daily")
        case "weekly": return T("freq.weekly")
        default: return T("freq.per_wash")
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
                HStack(spacing: 18) {
                    if canAsk, !isDemo {
                        Button { showAsk = true } label: {
                            Label(T("ask.button"), systemImage: "text.bubble")
                        }
                    }
                    ShareLink(item: shareText) {
                        Label(T("result.share"), systemImage: "square.and.arrow.up")
                    }
                    Button(T("result.discard"), action: onDone)
                        .foregroundStyle(.secondary)
                }
                .font(.subheadline)
                .tint(theme.accent)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func save() {
        let hadOne = !checks.isEmpty
        let main = ImagePrep.resized(images[0], maxSide: 1280).jpegData(compressionQuality: 0.75)
        // Alle Zonen in guter Größe: sie werden später übereinander verglichen.
        let extras = images.dropFirst().prefix(2).compactMap { ImagePrep.resized($0, maxSide: 1024).jpegData(compressionQuality: 0.7) }
        let check = HairCheck(date: resultDate, photo: main, extraPhotos: Array(extras), analysis: analysis)
        savedCheck = check
        context.insert(check)
        if adoptCare, !analysis.carePlan.isEmpty, var plan = planStore.plan {
            plan.adopt(analysis.carePlan)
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
        // Erinnerung an den nächsten Check im gewählten Takt (Standard an; im Profil abschaltbar).
        let defaults = UserDefaults.standard
        let wantsReminder = defaults.object(forKey: "haarbild.reminders.check") == nil || defaults.bool(forKey: "haarbild.reminders.check")
        if wantsReminder, let plan = planStore.plan {
            Task {
                guard await Reminders.requestPermission() else {
                    defaults.set(false, forKey: "haarbild.reminders.check")
                    return
                }
                defaults.set(true, forKey: "haarbild.reminders.check")
                Reminders.cancel(["haarbild.check"])
                await Reminders.scheduleOnce(id: "haarbild.check", afterDays: plan.rhythmWeeks * 7, hour: 10, title: "Haarbild", body: T("rem.check"))
            }
        }
        Task {
            try? await Task.sleep(nanoseconds: celebrate ? 2_000_000_000 : 900_000_000)
            onDone()
        }
    }
}
