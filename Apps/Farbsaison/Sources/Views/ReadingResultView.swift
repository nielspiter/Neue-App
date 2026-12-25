import SwiftUI
import SwiftData
import PhotoCore
import UserNotifications

/// Ergebnis des Selfies: das eigene Gesicht mit vier Farben des Typs als Tuch, darunter Name, Begründung und Stand.
/// Ein Knopf führt zur Palette. Wer scrollt, findet alle zwölf Farben, Merkmale, Nachbartyp, Berichtigen und Datenschutz.
struct ReadingResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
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
    @State private var face: FaceSpot?
    @State private var shown: NamedColor?
    @AppStorage(FavoriteColors.key) private var favorites = ""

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
        .overlay(alignment: .topTrailing) {
            CloseButton(tint: Color(hex: 0x16161A), disc: .white) { onDone(nil) }.padding(.top, 8).padding(.trailing, 14)
        }
        .onAppear(perform: save)
        .task {
            guard result.isUsable, let portrait else { return }
            let found = await FaceFinder.find(in: portrait)
            withAnimation(.easeInOut(duration: 0.25)) { face = found }
        }
        .fullScreenCover(item: $shown) { ColorShowView(colors: type.railOrder, start: $0) }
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
        GeometryReader { proxy in page(size: proxy.size) }
    }

    private func page(size: CGSize) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Ink.gap) {
                top(size: size)
                allColors
                stability
                if needsOneMoreDay { Text(T("reading.next.sure")).bodyText() }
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
            .padding(.bottom, Ink.gap)
        }
        .clockGuard()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar(showsLine: false) { Button(T("reading.done")) { onDone(.palette) }.buttonStyle(InkButtonStyle()) }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }

    private var reason: String { SeasonType.localized(result.why.isEmpty ? type.short : result.why) }
    /// Oben steht nur der erste Satz, ungekürzt; der ganze Text folgt dann unter „Was dafür spricht“.
    private var lead: String { ColorInsights.firstSentence(reason) }

    private var needsOneMoreDay: Bool { ColorInsights.needsOneMoreDay(readings) }

    private func top(size: CGSize) -> some View {
        // Bei sehr großer Schrift stehen Bild und Name allein über dem Knopf (100 Punkte), der Text beginnt darunter.
        let isLarge = typeSize.isAccessibilitySize
        let firstPage = size.height - (isLarge ? 100 : 76)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                stage(CGSize(width: size.width, height: stageHeight(size))).edgeToEdge()
                Text(type.title)
                    // Eine Zeile, damit darunter Begründung und Stand ganz stehen; lange Namen werden kleiner.
                    .heroText(44)
                    .lineLimit(isLarge ? 2 : 1)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 20)
            }
            .frame(minHeight: isLarge ? firstPage : 0, alignment: .top)
            // Ohne eingerichtete Auswertung muss das Beispiel sofort als Beispiel erkennbar sein.
            if isDemo && !ScreenshotSupport.isShot { Text(T("reading.demo")).bodyText(weight: .medium).padding(.top, 14) }
            Text(lead).bodyText().padding(.top, 14)
            status.padding(.top, 8)
        }
        // Im ersten Bild endet alles vor dem Knopf; die zwölf Farben beginnen darunter, statt angeschnitten hervorzuschauen.
        .frame(minHeight: isLarge ? 0 : firstPage, alignment: .top)
    }

    /// Fehlt nur noch ein Tag, steht der ganze Satz dazu weiter unten.
    private var status: some View {
        Text(needsOneMoreDay ? ColorInsights.shortStatus(readings) : ColorInsights.status(readings)).bodyText(Ink.quiet)
    }

    // MARK: Gesicht mit vier Farben

    /// Bei sehr großer Schrift so hoch, dass der Name in zwei Zeilen noch über den Knopf passt.
    private func stageHeight(_ size: CGSize) -> CGFloat {
        typeSize.isAccessibilitySize ? max(180, size.height - 310) : min(440, max(240, size.height - 320))
    }

    /// Das eben gemachte Selfie; gespeichert wird es dadurch nicht. Nur im Bildschirmfoto das Beispielporträt, solange keines da ist
    /// die Zeichnung mit dem Wort „Beispiel“.
    private var portrait: UIImage? { isDemo && ScreenshotSupport.isShot ? ScreenshotSupport.portrait : image }

    private func stage(_ size: CGSize) -> some View {
        let colors = type.leadColors
        let names = colors.map(\.name).joined(separator: ", ")
        return DrapeStage(photo: portrait, face: face, size: size, color: type.signature, panels: colors.map(\.hex),
                          label: "\(portrait == nil ? T("common.example") : T("reading.selfie")). \(names)")
            .clipShape(SwatchShape())
            .overlay(alignment: .bottomLeading) {
                // Bei sehr großer Schrift stehen die Namen lesbar in der Liste darunter.
                if !typeSize.isAccessibilitySize { panelNames(colors, width: size.width) }
            }
            .overlay(alignment: .topLeading) {
                if portrait == nil {
                    Text(T("common.example"))
                        .font(Face.fixed(13, .medium))
                        .foregroundStyle(Color(hex: 0x5B6070))
                        .padding(.leading, Ink.margin)
                        .padding(.top, 18)
                        .accessibilityHidden(true)
                }
            }
    }

    private func panelNames(_ colors: [NamedColor], width: CGFloat) -> some View {
        let panel = width / CGFloat(max(colors.count, 1))
        return HStack(alignment: .bottom, spacing: 0) {
            ForEach(colors) { color in
                StripName(text: color.name, size: 15, color: color.hex, width: panel)
                    .frame(width: panel, alignment: .leading)
            }
        }
        .accessibilityHidden(true)
    }

    private var allColors: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("plan.step.2")).sectionText()
            if typeSize.isAccessibilitySize {
                BandList(colors: type.railOrder, favorites: favorites) { shown = $0 }
            } else {
                StripRail(colors: type.railOrder, height: 270) { shown = $0 }.id(type).edgeToEdge()
            }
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
                // Ab zwei Tagen steht der Stand schon oben.
                if count < 2 {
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
            if lead != reason { Text(reason).bodyText() }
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
        if analysis.isUsable && !isDemo { SelfieMemory.shared.remember(image) }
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
