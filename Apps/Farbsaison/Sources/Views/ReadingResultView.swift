import SwiftUI
import SwiftData
import PhotoCore
import UserNotifications

/// Ergebnis des Selfies: das eigene Gesicht einmal groß, der Stoff links in einer passenden, rechts in einer unpassenden Farbe und verschiebbar, darunter Name, Begründung und Stand.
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
    /// Das Selfie zeigt jemand anderen: nur ansehen, nichts speichern.
    let isForOther: Bool
    let canReanalyse: Bool
    let onReanalyse: () -> Void
    let onRetake: () -> Void
    /// Schließen, optional mit Reiter, der danach offen sein soll.
    let onDone: (SeasonTab?) -> Void

    @State private var entry: SelfieLog.Entry?
    /// „Das bin nicht ich“ angetippt: Der Eintrag ist wieder weg.
    @State private var isRemoved = false
    /// Selfie im Arbeitsspeicher vor diesem.
    @State private var earlierSelfie: Data?
    /// Stand des Schalters beim Öffnen.
    @State private var wasKept = false
    @State private var isFinished = false
    /// Das Ergebnis selbst ließ sich nicht sichern, oder nur eine Änderung daran.
    @State private var resultUnsaved = false
    @State private var saveFailed = false
    /// Dasselbe Foto mit denselben Angaben wurde schon einmal ausgewertet: gleiches Ergebnis wie damals.
    @State private var stored: ColorAnalysis?
    @State private var keepPhoto = false
    /// Die eigenen Angaben, die mit diesem Selfie ausgewertet wurden.
    @State private var sent = SelfHints()
    @State private var showCorrection = false
    @State private var face: FaceSpot?
    @State private var shown: NamedColor?
    /// Der Schieber wird gerade gezogen.
    @State private var isSliding = false
    @AppStorage(FavoriteColors.key) private var favorites = ""

    private var result: ColorAnalysis { stored ?? analysis }
    private var reading: TypeReading? { entry?.reading }
    /// Die ganze Seite zeigt den Typ dieses Selfies: Name, Farben, Begründung, Merkmale und Nachbar gehören zusammen.
    private var type: SeasonType { result.type ?? .softSummer }
    /// Der Eintrag mit dem gültigen Typ; er kann vom Typ dieses Selfies abweichen.
    private var valid: TypeReading? { reading.map { ColorInsights.validEntry($0, in: readings) } }
    /// Dein Typ, wenn dieses Selfie einen anderen zeigt.
    private var keptType: SeasonType? {
        guard let valid, valid.type != type else { return nil }
        return valid.type
    }
    private var isSame: Bool { stored != nil && !isRemoved }
    /// Zählt nicht zum eigenen Typ.
    private var isDetached: Bool { isForOther || isRemoved }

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
            CloseButton(tint: Color(hex: 0x16161A), disc: .white) { finish(nil) }.padding(.top, 8).padding(.trailing, 14)
        }
        .onAppear {
            // Für jemand anderen und im Beispiel geht nichts Eigenes mit.
            if !isForOther && !isDemo { sent = SelfHints(answers: OnboardingStore.load()) }
            save()
        }
        .task {
            guard result.isUsable, let portrait else { return }
            let found = await FaceFinder.find(in: portrait)
            withAnimation(.easeInOut(duration: 0.25)) { face = found }
        }
        .fullScreenCover(item: $shown) { ColorShowView(colors: type.railOrder, start: $0) }
        .saveFailedAlert($saveFailed)
        // Ohne Sichern zählt das Selfie nicht zum eigenen Typ; die Seite zeigt es dann wie ein herausgenommenes.
        .saveFailedAlert($resultUnsaved, retry: { afterClosing { save(again: true) } }, onClose: { isRemoved = true })
        .sheet(isPresented: $showCorrection) {
            HintCorrectionSheet {
                settle()
                onReanalyse()
            }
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

    // MARK: Schließen

    /// Erst jetzt wirkt das Selfie nach außen: Tücher-Foto, Abzeichen, Erinnerung. Vorher lässt es sich folgenlos herausnehmen.
    /// `false`: Der Schalter für das Tücher-Foto ließ sich nicht sichern und steht wieder wie vorher.
    @discardableResult
    private func settle() -> Bool {
        guard !isFinished else { return true }
        guard let reading else {
            isFinished = true
            return true
        }
        if keepPhoto != wasKept,
           !SelfieLog.keep(keepPhoto, wasKept: wasKept, photo: photoData, on: reading, readings: readings, context: context) {
            keepPhoto = wasKept
            return false
        }
        isFinished = true
        let all = (try? context.fetch(FetchDescriptor<TypeReading>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
        if let current = all.first?.type, ColorInsights.confirmations(all, for: current) >= 2 { ConfirmReminder.cancel() }
        Achievements.evaluate(readings: all, badges: badges)
        return true
    }

    private func finish(_ next: SeasonTab?) {
        guard settle() else {
            saveFailed = true
            return
        }
        onDone(next)
    }

    /// „Das bin nicht ich“: alles wie vor diesem Selfie.
    private func removeFromMine() {
        guard let entry else { return }
        let all = readings, keptBefore = keepPhoto
        self.entry = nil
        isRemoved = true
        keepPhoto = false
        guard SelfieLog.remove(entry, selfie: photoData, readings: all, context: context) else {
            self.entry = entry
            isRemoved = false
            keepPhoto = keptBefore
            saveFailed = true
            return
        }
        // Ein schon bekanntes Foto kann selbst das „frühere“ sein: dann lieber keines als das falsche.
        SelfieMemory.shared.restore(entry.isNew ? earlierSelfie : nil)
        Haptics.tick()
    }

    private var photoData: Data? { ImageTools.upright(image, maxSide: 1400).jpegData(compressionQuality: 0.85) }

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
                if !sent.listed.isEmpty { TextBlock(title: T("reading.used"), text: sent.listed.joined(separator: "\n")) }
                if let other = result.runnerUpType { neighbour(other) }
                if !isDetached { mine }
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
        .scrollDisabled(isSliding)
        .clockGuard()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar(showsLine: false) { Button(isDetached ? T("common.close") : T("reading.done")) { finish(isDetached ? nil : .palette) }.buttonStyle(InkButtonStyle()) }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }

    private var reason: String { SeasonType.localized(result.why.isEmpty ? type.short : result.why) }
    /// Oben steht nur der erste Satz, ungekürzt; der ganze Text folgt dann unter „Was dafür spricht“.
    private var lead: String { ColorInsights.firstSentence(reason) }

    private var needsOneMoreDay: Bool { !isDetached && keptType == nil && ColorInsights.needsOneMoreDay(readings) }

    private func top(size: CGSize) -> some View {
        // Bei sehr großer Schrift stehen Bild, Name und Begründung über dem Knopf (100 Punkte), alles Weitere beginnt darunter.
        let isLarge = typeSize.isAccessibilitySize
        let firstPage = size.height - (isLarge ? 100 : 76)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                stage(CGSize(width: size.width, height: stageHeight(size))).edgeToEdge()
                if let keptType {
                    // Zuerst, was gilt. Alles darunter gehört zu diesem Selfie.
                    Text(T("differs.lead", keptType.title)).bodyText(weight: .medium)
                        .fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .padding(.top, 16)
                }
                Text(type.title)
                    // Eine Zeile, damit darunter Begründung und Stand ganz stehen; lange Namen werden kleiner.
                    .heroText(44)
                    .lineLimit(isLarge ? 2 : 1)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, keptType == nil ? 20 : 4)
                if isLarge { Text(lead).bodyText().dynamicTypeSize(...DynamicTypeSize.accessibility2).padding(.top, 14) }
            }
            .frame(minHeight: isLarge ? firstPage : 0, alignment: .top)
            // Ohne eingerichtete Auswertung muss das Beispiel sofort als Beispiel erkennbar sein.
            if isDemo && !ScreenshotSupport.isShot { Text(T("reading.demo")).bodyText(weight: .medium).padding(.top, 14) }
            if !isLarge { Text(lead).bodyText().padding(.top, 14) }
            Text(type.facePair.text).bodyText().padding(.top, 12)
            if let keptType {
                switching(from: keptType).padding(.top, 8)
            } else if !isDetached {
                status.padding(.top, 8)
            }
        }
        // Im ersten Bild endet alles vor dem Knopf; die zwölf Farben beginnen darunter, statt angeschnitten hervorzuschauen.
        .frame(minHeight: isLarge ? 0 : firstPage, alignment: .top)
    }

    /// Fehlt nur noch ein Tag, steht der ganze Satz dazu weiter unten.
    private var status: some View {
        Text(needsOneMoreDay ? ColorInsights.shortStatus(readings) : ColorInsights.status(readings)).bodyText(Ink.quiet)
    }

    /// Dieses Selfie zeigt einen anderen Typ: wechseln oder beide am eigenen Gesicht vergleichen. Nie von selbst.
    private func switching(from kept: SeasonType) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let majority = ColorInsights.majority(readings), majority.type == type {
                Text(majority.text).bodyText().padding(.bottom, 4)
            }
            Button(T("reading.take.new", type.title)) { choose(type) }.linkText()
            Button(T("neighbour.compare")) { finish(.drape) }.linkText()
        }
    }

    private func choose(_ new: SeasonType) {
        guard let valid else { return }
        valid.choose(new)
        guard context.keep() else {
            saveFailed = true
            return
        }
        Haptics.tick()
    }

    // MARK: Ein Gesicht mit passender und unpassender Farbe

    /// Bei sehr großer Schrift kürzer, damit Name und Begründung noch über den Knopf passen.
    private func stageHeight(_ size: CGSize) -> CGFloat {
        // Weicht das Selfie ab, brauchen ein Satz und zwei Knöpfe mehr Platz.
        let isShort = keptType != nil
        if typeSize.isAccessibilitySize { return min(isShort ? 250 : 330, max(isShort ? 180 : 230, size.height * (isShort ? 0.3 : 0.42))) }
        return min(400, max(isShort ? 170 : 240, size.height - (isShort ? 470 : 340)))
    }

    /// Das eben gemachte Selfie; gespeichert wird es dadurch nicht. Nur im Bildschirmfoto das Beispielbild.
    private var portrait: UIImage? { isDemo && ScreenshotSupport.isShot ? nil : image }

    private func stage(_ size: CGSize) -> some View {
        let pair = type.facePair
        return FaceSlider(photo: portrait, face: face,
                          left: FaceSlider.Side(color: pair.own, word: T("items.fit")),
                          right: FaceSlider.Side(color: pair.avoid, word: T("pair.avoid")),
                          size: size, label: portrait == nil ? T("common.example") : T("reading.selfie"), isSliding: $isSliding)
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
        if isDetached {
            TextBlock(title: T("other.seen"), text: isRemoved ? T("other.removed.sub") : T("other.seen.sub"))
        } else if isSame {
            TextBlock(title: T("reading.same"), text: T("reading.same.sub"))
        } else if let kept = keptType {
            TextBlock(title: T("reading.differs", type.title), text: T("reading.differs.sub", kept.title))
        } else if let previous = entry?.previous {
            if previous != type {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("reading.now", type.title)).bodyText(weight: .medium)
                    Button(T("reading.keep.old", previous.title)) { choose(previous) }.linkText()
                }
            } else if ColorInsights.confirmations(readings, for: type) < 2 {
                // Ab zwei Tagen steht der Stand schon oben.
                TextBlock(title: T("reading.sameday"), text: T("reading.sameday.sub"))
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
            if canReanalyse && !isSame && !isDetached {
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
            Note(title: T("reading.metal"), text: type.metal)
        ]
        return all.filter { !$0.text.isEmpty }.map { Note(title: $0.title, text: SeasonType.localized($0.text)) }
    }

    private func neighbour(_ other: SeasonType) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("reading.neighbour", other.title)).sectionText()
            Text(T("line.certainty", (Certainty(rawValue: result.runnerUpConfidence) ?? .low).title)).quietText()
            if !result.runnerUpDifference.isEmpty { Text(SeasonType.localized(result.runnerUpDifference)).bodyText(Ink.quiet) }
            // Nur wenn die Anprobe wirklich diese beiden Typen zeigt.
            if !isDetached, keptType == nil, ColorInsights.companion(readings)?.type == other {
                Button(T("neighbour.compare")) { finish(.drape) }.linkText()
            }
        }
    }

    /// Was nur für das eigene Selfie gilt: Foto behalten oder den Eintrag wieder herausnehmen.
    private var mine: some View {
        VStack(alignment: .leading, spacing: 18) {
            keepPhotoToggle
            VStack(alignment: .leading, spacing: 0) {
                Button(T("other.remove"), action: removeFromMine).linkText()
                Text(T("other.remove.sub")).quietText(14)
            }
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
    }

    // MARK: Speichern (nur das Ergebnis; das Foto nur auf Wunsch)

    private func save(again: Bool = false) {
        // Ein Beispiel ist nie das eigene Ergebnis; gespeichert wird es nur für Bildschirmfotos.
        guard entry == nil, !isDetached, !isDemo || ScreenshotSupport.isShot else { return }
        if !again {
            earlierSelfie = SelfieMemory.shared.data
            if analysis.isUsable && !isDemo { SelfieMemory.shared.remember(image) }
        }
        let hash = ColorInsights.fingerprint(image, hints: SelfHints(answers: OnboardingStore.load()).promptValue)
        guard let new = SelfieLog.record(analysis, photoHash: hash, imageHash: ColorInsights.fingerprint(image),
                                         readings: readings, context: context) else {
            // Ein brauchbares Selfie ohne Eintrag: Das Sichern ist gescheitert.
            resultUnsaved = analysis.isUsable && analysis.type != nil
            return
        }
        entry = new
        stored = new.stored
        wasKept = new.reading.photo != nil
        keepPhoto = wasKept
        if new.stored == nil { Haptics.success() }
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
