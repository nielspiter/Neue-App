import SwiftUI
import SwiftData
import PhotoCore
import UserNotifications

/// Ergebnis des Selfies: der eigene Fächer schlägt auf, darunter Name, Stand, Begründung und die Farben zum Meiden.
/// Ein Knopf führt zur Palette. Wer scrollt, findet Merkmale, Nachbartyp, Berichtigen und Datenschutz.
struct ReadingResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]

    let image: UIImage
    let analysis: ColorAnalysis
    let isDemo: Bool
    let canReanalyse: Bool
    let onReanalyse: () -> Void
    let onRetake: () -> Void
    /// Schließen, optional mit Reiter, der danach offen sein soll.
    let onDone: (SeasonTab?) -> Void

    @State private var reading: TypeReading?
    /// Typ vor diesem Selfie (für das Festschreiben).
    @State private var previousType: SeasonType?
    /// Dasselbe Foto mit denselben Angaben wurde schon einmal ausgewertet: gleiches Ergebnis wie damals.
    @State private var stored: ColorAnalysis?
    @State private var keepPhoto = false
    @State private var showCorrection = false

    private var result: ColorAnalysis { stored ?? analysis }
    private var type: SeasonType { reading?.type ?? result.type ?? .softSummer }
    private var isSame: Bool { stored != nil }

    var body: some View {
        Group {
            if result.isUsable {
                content
            } else if result.faceFound && result.isPoorLight {
                problem(title: T("reading.poor.title"), text: T("reading.poor.body"), detail: result.lightingIssue)
            } else {
                problem(title: T("reading.none.title"), text: T("reading.none.body"), detail: result.tip)
            }
        }
        .inkGround()
        .overlay(alignment: .topTrailing) { CloseButton { onDone(nil) } }
        .onAppear(perform: save)
        .sheet(isPresented: $showCorrection) {
            HintCorrectionSheet(onReanalyse: onReanalyse)
        }
    }

    /// Foto war nicht brauchbar: sagen warum und noch einmal.
    private func problem(title: String, text: String, detail: String) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(title).heroText(34).padding(.top, 72)
                Text(text).bodyText()
                if !detail.isEmpty { Text(detail).bodyText(Ink.quiet) }
                Text(T("reading.notcounted")).bodyText(Ink.quiet)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Ink.margin)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar { Button(T("reading.retake"), action: onRetake).buttonStyle(InkButtonStyle()) }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Ink.gap) {
                top
                stability
                if result.lighting == "ok" {
                    TextBlock(title: T("lighting.ok"), text: [T("reading.light.ok"), result.lightingIssue].filter { !$0.isEmpty }.joined(separator: " "))
                }
                traits
                if let other = result.runnerUpType { neighbour(other) }
                keepPhotoToggle
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("honest.note")).quietText(13)
                    Text(T("privacy.selfie")).quietText(13)
                    Link(destination: core.config.legal.privacy) { Text(T("privacy.link")).quietText(13).underline() }
                        .frame(minHeight: 44)
                    if isDemo && ScreenshotSupport.isShot { Text(T("reading.demo")).quietText(13) }
                }
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 8)
            .padding(.bottom, Ink.gap)
        }
        .clockGuard()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar { Button(T("reading.done")) { onDone(.palette) }.buttonStyle(InkButtonStyle()) }
        }
    }

    private var top: some View {
        VStack(alignment: .leading, spacing: 12) {
            InteractiveFan(colors: type.palette, topInset: 48).id(type)
            Text(type.title).heroText(44)
            // Ohne eingerichtete Auswertung muss das Beispiel sofort als Beispiel erkennbar sein.
            if isDemo && !ScreenshotSupport.isShot { Text(T("reading.demo")).bodyText(weight: .medium) }
            Text(SeasonType.localized(result.why.isEmpty ? type.short : result.why)).bodyText()
            StatusLine(readings: readings)
            AvoidStrips(colors: type.avoid, height: 52).padding(.top, 8)
                .accessibilityElement(children: .contain)
                .accessibilityLabel(T("palette.avoid"))
        }
    }

    // MARK: Bestätigt, abweichend oder erstes Selfie

    @ViewBuilder
    private var stability: some View {
        if isSame {
            TextBlock(title: T("reading.same"), text: T("reading.same.sub"))
        } else if let previousType, let detected = result.type {
            if detected == previousType {
                let count = ColorInsights.confirmations(readings, for: type)
                if count >= 2 {
                    TextBlock(title: T("reading.confirmed", count), text: T("reading.confirmed.sub"))
                } else {
                    TextBlock(title: T("reading.sameday"), text: T("reading.sameday.sub"))
                }
            } else {
                let usingNew = reading?.chosenRaw.isEmpty ?? false
                VStack(alignment: .leading, spacing: 4) {
                    TextBlock(title: T("reading.differs", detected.title), text: T("reading.differs.sub", previousType.title))
                    Button(usingNew ? T("reading.keep.old", previousType.title) : T("reading.take.new", detected.title)) {
                        guard let reading else { return }
                        reading.chosenRaw = usingNew ? previousType.rawValue : ""
                        try? context.save()
                        Haptics.tick()
                    }
                    .linkText()
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 4) {
                TextBlock(title: T("reading.first"), text: T("reading.first.sub"))
                ReminderRow()
            }
        }
    }

    // MARK: Merkmale

    private var traits: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("reading.traits")).sectionText()
                Text(T("reading.traits.sub")).quietText()
            }
            TraitScale(title: T("trait.undertone"), left: T("trait.cool"), right: T("trait.warm"),
                       position: ColorInsights.scale(result.undertone), value: T("undertone.\(result.undertone)"))
            TraitScale(title: T("trait.contrast"), left: T("trait.low"), right: T("trait.high"),
                       position: ColorInsights.scale(result.contrast), value: T("contrast.\(result.contrast)"))
            TraitScale(title: T("trait.depth"), left: T("trait.light"), right: T("trait.deep"),
                       position: ColorInsights.scale(result.depth), value: T("depth.\(result.depth)"))
            TraitScale(title: T("trait.chroma"), left: T("trait.soft"), right: T("trait.bright"),
                       position: ColorInsights.scale(result.chroma), value: T("chroma.\(result.chroma)"))
            ForEach(notes) { TextBlock(title: $0.title, text: $0.text) }
            if canReanalyse && !isSame {
                Button(T("correct.button")) { showCorrection = true }.linkText()
            }
        }
    }

    private struct Note: Identifiable {
        let title: String
        let text: String
        var id: String { title }
    }

    private var notes: [Note] {
        let all = [
            Note(title: T("reading.skin"), text: result.skin),
            Note(title: T("reading.eyes"), text: result.eyes),
            Note(title: T("reading.hair"), text: result.hair),
            Note(title: T("reading.contrast"), text: result.contrastNote),
            Note(title: T("reading.metal"), text: T("metal.\(result.metal)"))
        ]
        return all.filter { !$0.text.isEmpty }.map { Note(title: $0.title, text: SeasonType.localized($0.text)) }
    }

    private func neighbour(_ other: SeasonType) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("reading.neighbour", other.title)).sectionText()
            Text(T("line.certainty", (Certainty(rawValue: result.runnerUpConfidence) ?? .low).title)).quietText()
            if !result.runnerUpDifference.isEmpty { Text(SeasonType.localized(result.runnerUpDifference)).bodyText(Ink.quiet) }
            Button(T("neighbour.compare")) { onDone(.drape) }.linkText()
        }
    }

    private var keepPhotoToggle: some View {
        Toggle(isOn: $keepPhoto) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("reading.keepPhoto")).bodyText(weight: .medium)
                Text(T("reading.keepPhoto.sub")).quietText(14)
            }
        }
        .tint(Ink.quiet)
        .onChange(of: keepPhoto) { _, keep in
            guard let reading else { return }
            if keep {
                readings.forEach { $0.photo = nil }
                reading.photo = ImageTools.upright(image, maxSide: 1400).jpegData(compressionQuality: 0.85)
            } else {
                reading.photo = nil
            }
            try? context.save()
        }
    }

    // MARK: Speichern (nur das Ergebnis; das Foto nur auf Wunsch)

    private func save() {
        guard reading == nil, stored == nil else { return }
        let picture = ColorInsights.fingerprint(image)
        let hash = ColorInsights.fingerprint(image, hints: SelfHints(answers: OnboardingStore.load()).promptValue)
        if let known = ColorInsights.sameImage(hash, in: readings), let old = known.analysis {
            // Gleiches Foto, gleiche Angaben, gleiches Ergebnis: nichts neu speichern.
            stored = old
            reading = known
            keepPhoto = known.photo != nil
            return
        }
        guard analysis.isUsable, let detected = analysis.type else { return }
        if let known = ColorInsights.samePicture(picture, in: readings) {
            // Dasselbe Foto mit berichtigten Angaben: ersetzt den alten Eintrag und zählt nicht doppelt.
            let previous = readings.first { $0 !== known && $0.date < known.date }?.type
            known.replace(with: analysis, photoHash: hash, previous: previous)
            previousType = previous
            reading = known
            keepPhoto = known.photo != nil
        } else {
            let previous = readings.first?.type
            previousType = previous
            let new = TypeReading(analysis: analysis, photoHash: hash, imageHash: picture)
            if let locked = ColorInsights.lockedChoice(previous: previous, detected: detected) {
                new.chosenRaw = locked.rawValue
            }
            context.insert(new)
            reading = new
        }
        try? context.save()
        Haptics.success()
        let all = (try? context.fetch(FetchDescriptor<TypeReading>())) ?? []
        if ColorInsights.confirmations(all, for: type) >= 2 { ConfirmReminder.cancel() }
        Achievements.evaluate(context: context, badges: badges)
    }
}

/// Erinnerung an das Bestätigungs-Selfie (morgen um 11 Uhr, bei Tageslicht).
enum ConfirmReminder {
    static let id = "farbsaison.confirm"

    enum State: Equatable {
        case none
        case planned(Date)
        case denied
    }

    static func schedule() async -> State {
        guard await Reminders.requestPermission() else { return .denied }
        await Reminders.scheduleOnce(id: id, afterDays: 1, hour: 11, title: T("reminder.title"), body: T("reminder.body"))
        return await current()
    }

    /// Fragt iOS, ob die Mitteilung wirklich vorgemerkt ist und noch erlaubt.
    static func current() async -> State {
        guard await Reminders.isAuthorized() else { return .none }
        let pending = await UNUserNotificationCenter.current().pendingNotificationRequests()
        guard let request = pending.first(where: { $0.identifier == id }),
              let date = (request.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() else { return .none }
        return .planned(date)
    }

    static func cancel() { Reminders.cancel([id]) }

    /// Nach einem Sprachwechsel: dieselbe Zeit, neuer Text.
    static func updateLanguage() async {
        guard case .planned(let date) = await current() else { return }
        await Reminders.scheduleOnce(id: id, at: date, title: T("reminder.title"), body: T("reminder.body"))
    }
}
