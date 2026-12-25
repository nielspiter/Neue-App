import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis eines Haar-Checks: Urteil, Haarfeld mit der Veränderung, ein Satz dazu, dann Einzelheiten und Pflege.
struct HairResultView: View {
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
    @State private var saveFailed = false
    @State private var confirmsDiscard = false
    @State private var showAsk = false
    /// Nach dem Speichern steht dieser Check selbst in `checks`; er darf sich nicht mit sich selbst vergleichen.
    @State private var savedCheck: HairCheck?
    /// Zeitpunkt dieses Ergebnisses (fest, damit sich die Rechnung beim Neuzeichnen nicht verschiebt).
    @State private var resultDate = Date()

    private var history: [HairCheck] { checks.filter { $0 !== savedCheck } }

    private var story: HairMath.Story {
        HairMath.story(new: analysis, date: resultDate, history: history)
    }

    /// Im Beispiel-Modus kommt vom Kern nur ein Bild: dann die gezeichneten Zonen-Ansichten zeigen, passend zur Auswertung.
    private var shownImages: [UIImage] {
        guard isDemo, images.count == 1 else { return images }
        return HairZone.allCases.map { DemoArt.hair(zone: $0, earlier: false) }
    }

    var body: some View {
        Group {
            if analysis.isUsable { content } else { unusable }
        }
        .inkPage()
        .onAppear {
            // Bildschirmfoto „Nachfragen“ (`-showAsk YES`), nur im Beispiel-Modus.
            if isDemo, UserDefaults.standard.bool(forKey: "showAsk") { showAsk = true }
        }
        .sheet(isPresented: $showAsk) { AskSheet(onAsk: onAsk) }
        .confirmationDialog(T("result.discard.title"), isPresented: $confirmsDiscard, titleVisibility: .visible) {
            Button(T("result.discard"), role: .destructive, action: onDone)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("result.discard.body"))
        }
        .alert(T("result.saveFailed"), isPresented: $saveFailed) {
            Button(T("common.ok"), role: .cancel) {}
        }
    }

    // MARK: Unbrauchbares Foto

    private var unusable: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                CloseButton(action: onDone)
            }
            .padding(.horizontal, 10)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let first = shownImages.first {
                        Color.clear.frame(width: 150, height: 200)
                            .overlay { Image(uiImage: first).resizable().scaledToFill() }
                            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                            .accessibilityHidden(true)
                    }
                    Text(issueTitle).headline().padding(.top, 12)
                    Text(analysis.issue == "looks_underage" ? T("issue.looks_underage.d") : T("issue.generic.d"))
                        .font(.body).foregroundStyle(Ink.text)
                    if !analysis.note.isEmpty { Text(analysis.note).font(.body).foregroundStyle(Ink.text) }
                    Text(T("result.notCounted")).font(.subheadline).foregroundStyle(Ink.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
            }
            if analysis.issue != "looks_underage" {
                Button(T("result.retake"), action: onRetake).buttonStyle(InkButton())
                    .padding(.horizontal, 24).padding(.vertical, 12)
            } else {
                Button(T("common.close"), action: onDone).buttonStyle(InkButton())
                    .padding(.horizontal, 24).padding(.vertical, 12)
            }
        }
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
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head
                    if let answer = analysis.answer, !answer.isEmpty { answerBlock(answer).padding(.top, 24) }
                    if analysis.hasZones {
                        LiveHaarfeld(levels: story.levels, previous: story.previous).padding(.top, 26)
                        ZoneLevels(levels: story.levels).padding(.top, 12)
                        ChangeKey(story: story).padding(.top, 12)
                    }
                    if analysis.seeDoctor {
                        DoctorNote(text: analysis.doctorReason.isEmpty ? T("doctor.generic") : analysis.doctorReason)
                            .padding(.top, 24)
                    }
                    texts.padding(.top, 22)
                    photos.padding(.top, 28)
                    Findings(analysis: analysis).padding(.top, 28)
                    if !analysis.carePlan.isEmpty { care.padding(.top, 32) }
                    Text((isDemo ? T("result.demo") + " " : "") + T("disclaimer")).font(.footnote).foregroundStyle(Ink.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 24)
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
            actions
        }
    }

    private var head: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 6) {
                Text(story.previousDate.map { T("result.vs", $0.dayMonth) } ?? resultDate.dayMonth)
                    .font(.subheadline).foregroundStyle(Ink.muted)
                Text(analysis.hasZones ? story.verdict.title : T("result.closeUp")).headline()
            }
            Spacer(minLength: 0)
            CloseButton { if saved { onDone() } else { confirmsDiscard = true } }
                .padding(.trailing, -14)
        }
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !analysis.summary.isEmpty { Text(analysis.summary).font(.body).foregroundStyle(Ink.text) }
            if story.verdict == .unchanged, analysis.hasZones {
                Text(T("result.unchanged.note")).font(.subheadline).foregroundStyle(Ink.muted)
            }
            // Ehrlich sagen, wenn die Fotos nicht gut zum letzten Check passen.
            if analysis.weakComparison, story.previousDate != nil {
                Text(analysis.comparable == "no" ? T("result.compare.no") : T("result.compare.partly"))
                    .font(.body.weight(.medium)).foregroundStyle(Ink.text)
                Text(analysis.comparableNote.isEmpty ? T("result.compare.d") : analysis.comparableNote)
                    .font(.subheadline).foregroundStyle(Ink.muted)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func answerBlock(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("ask.answer")).sectionTitle()
            Text(text).font(.body).foregroundStyle(Ink.text)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private var photos: some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(HairZone.allCases) { zone in
                VStack(alignment: .leading, spacing: 4) {
                    Color.clear
                        .aspectRatio(3.0 / 4.0, contentMode: .fit)
                        .overlay {
                            if shownImages.indices.contains(zone.photoIndex) {
                                Image(uiImage: shownImages[zone.photoIndex]).resizable().scaledToFill()
                            } else {
                                Ink.soft
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    Text(zone.title).font(.footnote.weight(.semibold)).foregroundStyle(Ink.text)
                        .lineLimit(1).minimumScaleFactor(0.6)
                    if !shownImages.indices.contains(zone.photoIndex) {
                        Text(T("result.missing")).font(.footnote).foregroundStyle(Ink.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var care: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("result.care")).sectionTitle().padding(.bottom, 12)
            ForEach(Array(analysis.carePlan.prefix(5).enumerated()), id: \.offset) { _, step in
                Hairline()
                VStack(alignment: .leading, spacing: 4) {
                    Text(step.title).font(.body.weight(.medium)).foregroundStyle(Ink.text)
                    Text(step.detail + (step.reason.isEmpty ? "" : " " + step.reason)).font(.subheadline).foregroundStyle(Ink.muted)
                    Text(frequencyText(step.frequency)).font(.subheadline).foregroundStyle(Ink.text)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 14)
                .accessibilityElement(children: .combine)
            }
            Hairline()
            Toggle(T("result.adopt"), isOn: $adoptCare)
                .font(.body).foregroundStyle(Ink.text)
                .tint(Ink.muted)
                .padding(.vertical, 12)
                .disabled(saved)
        }
    }

    private func frequencyText(_ frequency: String) -> String {
        switch frequency {
        case "daily": return T("freq.daily")
        case "weekly": return T("freq.weekly")
        default: return T("freq.per_wash")
        }
    }

    /// Kurzer Text zum Teilen (Nachricht an Friseur oder Hautarzt); Fotos bleiben dabei auf dem iPhone.
    private var shareText: String {
        var lines = ["Haarbild, \(resultDate.fullDay)"]
        if analysis.hasZones { lines.append(story.verdict.title + ". " + HaarfeldText.summary(story.levels)) }
        if !analysis.summary.isEmpty { lines.append(analysis.summary) }
        if analysis.hasStage { lines.append(T("result.stage.value", analysis.hairScale.title, analysis.stageText)) }
        if story.previousDate != nil, analysis.weakComparison {
            lines.append(analysis.comparable == "no" ? T("result.compare.no") : T("result.compare.partly"))
        }
        lines.append(T("result.scalp") + ": " + scalpTitle(analysis.scalp))
        if let condition = analysis.hairCondition, !condition.isEmpty { lines.append(condition) }
        if let answer = analysis.answer, !answer.isEmpty { lines.append(answer) }
        for step in analysis.carePlan.prefix(5) { lines.append("• " + step.title + ": " + step.detail) }
        lines.append(T("disclaimer"))
        return lines.joined(separator: "\n")
    }

    private var actions: some View {
        VStack(spacing: 4) {
            Hairline()
            Button(saved ? T("result.saved") : T("result.save"), action: save)
                .buttonStyle(InkButton())
                .disabled(saved)
                .padding(.top, 12)
                .padding(.horizontal, 24)
                .accessibilityIdentifier("result.save")
            HStack(spacing: 12) {
                if canAsk, !isDemo || ScreenshotSupport.isShot {
                    Button(T("ask.button")) { showAsk = true }
                        .buttonStyle(InkTextButton()).frame(maxWidth: .infinity)
                        .accessibilityIdentifier("result.ask")
                }
                ShareLink(item: shareText) { Text(T("result.share")).frame(maxWidth: .infinity, minHeight: 44) }
                    .font(.body.weight(.medium))
                    .foregroundStyle(Ink.text)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, 24)
            .disabled(saved)
        }
        .padding(.bottom, 6)
        .background(Ink.page.ignoresSafeArea(edges: .bottom))
    }

    private func save() {
        guard !saved, let first = images.first else { return }
        // Beispiel-Modus (nur Entwicklung): die gezeigten Bilder speichern, damit der Vergleich etwas zeigt.
        let source = isDemo ? shownImages : images
        let main = ImagePrep.resized(source.first ?? first, maxSide: 1280).jpegData(compressionQuality: 0.75)
        // Alle Zonen in guter Größe: sie werden später übereinander verglichen.
        let extras = source.dropFirst().prefix(2).compactMap { ImagePrep.resized($0, maxSide: 1280).jpegData(compressionQuality: 0.75) }
        let check = HairCheck(date: resultDate, photo: main, extraPhotos: Array(extras), analysis: analysis)
        let hadOne = !checks.isEmpty
        savedCheck = check
        context.insert(check)
        do {
            try context.save()
        } catch {
            // Kein Platz oder ein anderer Fehler: nicht „Gespeichert“ behaupten, das Ergebnis bleibt offen.
            context.delete(check)
            savedCheck = nil
            Haptics.warning()
            saveFailed = true
            return
        }
        if adoptCare, !analysis.carePlan.isEmpty, var plan = planStore.plan {
            plan.adopt(analysis.carePlan)
            planStore.plan = plan
        }
        saved = true
        Haptics.success()
        if hadOne { core.notePositiveMoment() }
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        let plan = planStore.plan
        Task {
            // Erinnerung an den nächsten Check im gewählten Takt (Standard an, unter „Ich“ abschaltbar).
            if CheckReminder.isEnabled, await Reminders.requestPermission() {
                await CheckReminder.refresh(plan: plan, lastCheck: check.date)
            }
        }
        Task {
            try? await Task.sleep(nanoseconds: 1_100_000_000)
            onDone()
        }
    }
}
