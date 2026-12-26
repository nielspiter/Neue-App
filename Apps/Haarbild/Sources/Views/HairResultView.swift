import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis eines Haar-Checks: die Naht zwischen dem letzten und dem neuen Foto, das Urteil, ein Satz, drei Bereiche.
/// Muster, Kopfhaut und Pflege stehen darunter.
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

    @Environment(\.dynamicTypeSize) private var typeSize
    /// Bereich im großen Bild; ohne Auswahl der, den das Urteil nennt.
    @State private var picked: HairZone?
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

    /// Im Beispiel-Modus kommt vom Kern nur ein Bild: dann die Beispielbilder aller Bereiche zeigen, passend zur Auswertung.
    private var shownImages: [UIImage] {
        guard isDemo, images.count == 1 else { return images }
        return HairZone.allCases.map { DemoArt.hair(zone: $0, step: 2, steady: !ScreenshotSupport.thinner) }
    }

    var body: some View {
        Group {
            if analysis.isUsable { content } else { unusable }
        }
        .background(Ink.page.ignoresSafeArea())
        .statusBarHidden()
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
            .padding(.horizontal, Ink.margin)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let first = shownImages.first {
                        Color.clear.frame(width: 150, height: 200)
                            .overlay { Image(uiImage: first).resizable().scaledToFill() }
                            .clipped()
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
                .padding(.horizontal, Ink.margin)
            }
            if analysis.issue != "looks_underage" {
                Button(T("result.retake"), action: onRetake).buttonStyle(InkButton())
                    .padding(.horizontal, Ink.margin).padding(.vertical, 12)
            } else {
                Button(T("common.close"), action: onDone).buttonStyle(InkButton())
                    .padding(.horizontal, Ink.margin).padding(.vertical, 12)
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

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    private func newImage(_ zone: HairZone) -> UIImage? {
        shownImages.indices.contains(zone.photoIndex) ? shownImages[zone.photoIndex] : nil
    }

    /// Großes Bild: die Wahl, sonst der veränderte Bereich, sonst der aus dem Fragebogen, sonst der Ansatz.
    private func shownZone(_ story: HairMath.Story) -> HairZone {
        if let picked { return picked }
        let wishes = [story.change.zone, planStore.plan?.focusZone].compactMap { $0 }
        return wishes.first { newImage($0) != nil } ?? .hairline
    }

    private var content: some View {
        let story = self.story
        let zone = shownZone(story)
        return GeometryReader { geo in
            let top = geo.safeAreaInsets.top
            let total = geo.size.height + top + geo.safeAreaInsets.bottom
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        PageStack(fold: isLarge ? nil : geo.size.height + top - Self.actionsHeight) {
                            picture(story, zone: zone, top: top)
                                .frame(height: min(352, total * (isLarge ? 0.38 : 0.415)))
                            if isDemo { ExampleNote() }
                            VStack(alignment: .leading, spacing: 0) {
                                answer(story)
                                if analysis.hasZones {
                                    ZoneTiles(tiles: tiles(story), selection: Binding(get: { zone }, set: { picked = $0 }))
                                        .padding(.top, 18)
                                    if explainsTiles(story) { MediumNote().padding(.top, 10) }
                                }
                                if isLarge { moreActions.padding(.top, 16) }
                            }
                            .padding(.horizontal, Ink.margin)
                            .padding(.top, isDemo ? 8 : 18)
                            more { withAnimation { proxy.scrollTo("details", anchor: .top) } }
                            Text(T("result.short")).font(.footnote).foregroundStyle(Ink.muted)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, Ink.margin)
                                .padding(.top, 12)
                            details(story)
                                .padding(.horizontal, Ink.margin)
                                .padding(.top, 32)
                                .padding(.bottom, 28)
                                .id("details")
                        }
                    }
                    .ignoresSafeArea(edges: .top)
                }
                // Auch in größter Schrift fest unten, damit der Knopf nie angeschnitten ist.
                actions
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    .padding(.horizontal, Ink.margin)
                    .padding(.top, 10)
                    .background(Ink.page.ignoresSafeArea(edges: .bottom))
                    .softEdge()
            }
            .overlay(alignment: .topTrailing) {
                CloseButton(onPhoto: true) { if saved { onDone() } else { confirmsDiscard = true } }
                    .padding(.trailing, Ink.margin)
                    .padding(.top, 2)
            }
        }
    }

    /// Platz der festen Knöpfe unten: Abstand 10, Knopf 54, Reihe 44, Fugen 8.
    private static let actionsHeight: CGFloat = 116

    private func more(_ action: @escaping () -> Void) -> some View {
        VStack(spacing: 0) {
            Button(action: action) { LinkRow(title: T("result.more"), symbol: "chevron.down") }
                .buttonStyle(.plain)
                .accessibilityIdentifier("result.more")
            Hairline()
        }
        .padding(.horizontal, Ink.margin)
        .padding(.top, 12)
    }

    private func picture(_ story: HairMath.Story, zone: HairZone, top: CGFloat) -> some View {
        ZoneCompare(zone: zone, before: story.previousCheck?.zoneImage(zone), after: newImage(zone),
                    joined: story.isComparable, labelTop: top + 13, marks: marksChange(story, zone), plays: true) {
            PhotoLabel(text: story.previousDate?.dayMonth ?? "")
        } trailing: {
            PhotoLabel(text: T("tab.today"))
        }
    }

    /// Die Stelle wird nur markiert, wenn sich dort etwas verändert hat und genug Zeit dazwischen liegt.
    private func marksChange(_ story: HairMath.Story, _ zone: HairZone) -> Bool {
        guard let before = story.previousDate, !HairMath.isTooSoon(last: before, now: resultDate) else { return false }
        return story.change.hasChanged(zone)
    }

    /// Steht „Dichte: mittel“ schon unter den drei Bereichen, folgt gleich dort, was das heißt.
    private func explainsTiles(_ story: HairMath.Story) -> Bool {
        tiles(story).contains { $0.step == .medium }
    }

    /// Urteil, ein Satz und was ärztlich angesehen gehört. Danach die Antwort auf eine Nachfrage.
    @ViewBuilder private func answer(_ story: HairMath.Story) -> some View {
        Text(analysis.hasZones ? story.change.title : T("result.closeUp")).headline(29)
        if let sentence = sentence(story) {
            Text(sentence).font(.body).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
        }
        if analysis.seeDoctor {
            DoctorNote(text: analysis.doctorReason.isEmpty ? T("doctor.generic") : analysis.doctorReason)
                .padding(.top, 20)
        }
        if let answer = analysis.answer, !answer.isEmpty { answerBlock(answer).padding(.top, 20) }
    }

    private func sentence(_ story: HairMath.Story) -> String? {
        guard analysis.hasZones else { return nil }
        guard let before = story.previousDate else { return T("result.first") }
        switch story.verdict {
        // Nach wenigen Tagen (Gegenprobe) sagt ein Unterschied mehr über die Aufnahme als über das Haar.
        case .thinner where HairMath.isTooSoon(last: before, now: resultDate): return T("result.soon")
        case .denser where HairMath.isTooSoon(last: before, now: resultDate): return T("result.soon")
        case .thinner: return T("result.thinner", before.dayMonth)
        case .denser: return T("result.denser", before.dayMonth)
        case .notComparable: return analysis.comparableNote.isEmpty ? T("result.compare.d") : analysis.comparableNote
        case .first, .unchanged: return HairWords.apart(before, resultDate)
        }
    }

    private func tiles(_ story: HairMath.Story) -> [ZoneTile] {
        HairZone.allCases.map { zone in
            let image = newImage(zone)
            let change = HairWords.change(old: story.previous[zone], new: story.levels[zone], trend: story.change.trends[zone])
            // Oben steht nur die Veränderung, die Dichte weiter unten. Gibt es keinen Vergleich, ist die Dichte die Antwort.
            let level: String? = change == nil ? story.levels[zone]?.label ?? T("zone.notVisible") : nil
            return ZoneTile(zone: zone, before: image == nil ? nil : story.previousCheck?.zoneImage(zone), after: image,
                            joined: story.isComparable,
                            change: image == nil ? nil : change,
                            step: image == nil || change != nil ? nil : story.levels[zone],
                            level: image == nil ? T("result.missing") : level)
        }
    }

    /// Dichte je Bereich mit Skala; hat sich die Stufe geändert, steht die frühere darunter.
    private func density(_ story: HairMath.Story) -> some View {
        let showsNote = story.levels.values.contains(.medium) && !explainsTiles(story)
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("result.density")).sectionTitle().padding(.bottom, showsNote ? 6 : 12)
            if showsNote { MediumNote().padding(.bottom, 12) }
            ForEach(HairZone.allCases.filter { story.levels[$0] != nil }) { zone in
                Hairline()
                VStack(alignment: .leading, spacing: 3) {
                    LevelRow(title: zone.title, level: story.levels[zone])
                    if let old = story.previous[zone], old != story.levels[zone], story.change.trends[zone] != nil {
                        Text(T("zone.before", old.title)).font(.subheadline).foregroundStyle(Ink.muted)
                    }
                }
                .padding(.vertical, 14)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func details(_ story: HairMath.Story) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            texts(story).padding(.bottom, 28)
            if analysis.hasZones { density(story).padding(.bottom, 28) }
            Findings(analysis: analysis)
            if !analysis.carePlan.isEmpty { care.padding(.top, 32) }
            Text(T("disclaimer")).font(.footnote).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 24)
        }
    }

    private func texts(_ story: HairMath.Story) -> some View {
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
                .tint(Ink.toggle)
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
        if analysis.hasZones { lines.append(story.change.title + ". " + HairWords.summary(story.levels)) }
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
        VStack(spacing: 2) {
            Button(saved ? T("result.saved") : T("result.save"), action: save)
                .buttonStyle(InkButton())
                .disabled(saved)
                .accessibilityIdentifier("result.save")
            if !isLarge { moreActions }
        }
        .padding(.bottom, 6)
    }

    /// Nachfragen und Teilen: nebeneinander unter dem Knopf, in größter Schrift untereinander auf der Seite.
    private var moreActions: some View {
        let row = isLarge ? AnyLayout(VStackLayout(spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        return row {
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
        .disabled(saved)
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
