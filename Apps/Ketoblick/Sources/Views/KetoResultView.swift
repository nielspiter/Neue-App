import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Die Mahlzeit liegt im Maßstab in der Dose des Tages. Ragt sie hinaus, folgt der eine Schritt,
/// mit dem sie passt. Ist noch etwas offen (Etikett, Menge, Soße), steht dort „Noch unklar“ mit der einen Frage, die es klärt.
/// Alle Einzelheiten stehen beim Weiterrollen. Gerechnet wird in `KetoCheck`.
struct KetoResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let image: UIImage
    let isDemo: Bool
    /// Mahlzeit wurde mit Worten beschrieben, nicht fotografiert: kein Foto zeigen oder speichern.
    let isDescribed: Bool
    let onDone: () -> Void
    /// Neues Foto; bei einer beschriebenen Mahlzeit zurück zum Satz.
    let onRetake: () -> Void
    let onManual: () -> Void
    /// Dasselbe Foto mit Angaben des Nutzers neu auswerten (`nil` = nicht mehr möglich).
    let onCorrect: (([String: String]) -> Void)?
    let onShown: () -> Void

    @State private var check: KetoCheck
    /// Einträge von heute beim Öffnen. Nach dem Speichern läge die neue Mahlzeit sonst doppelt in der Dose.
    @State private var today: [KetoMeal]
    @State private var showCorrection = false
    @State private var grams = ""
    @State private var name: String
    @State private var saved = false
    @State private var saveFailed = false
    @State private var askDiscard = false
    @State private var loaded = false
    /// Sichtbare Höhe ohne Tastatur (neue Gestaltung).
    @State private var viewport: CGFloat = 0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    /// - Parameters:
    ///   - analysis: schon nachgerechnet (`KetoAnalysis.checked`).
    ///   - limit: Tagesgrenze; `nil` = Tagebuch ohne Grenze und ohne Urteil.
    init(image: UIImage, analysis: KetoAnalysis, eaten: [KetoMeal], limit: Double?, allowsLess: Bool, isDemo: Bool, isDescribed: Bool,
         onDone: @escaping () -> Void, onRetake: @escaping () -> Void, onManual: @escaping () -> Void,
         onCorrect: (([String: String]) -> Void)?, onShown: @escaping () -> Void = {}) {
        self.image = image
        self.isDemo = isDemo
        self.isDescribed = isDescribed
        self.onDone = onDone
        self.onRetake = onRetake
        self.onManual = onManual
        self.onCorrect = onCorrect
        self.onShown = onShown
        _check = State(initialValue: KetoCheck(analysis, eaten: eaten, limit: limit, allowsLess: allowsLess))
        _today = State(initialValue: eaten)
        _name = State(initialValue: analysis.mealName)
    }

    private static let extras: [Double?] = [0, 5, 10, 20]

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    // MARK: Rechnung

    private var analysis: KetoAnalysis { check.analysis }
    private var total: KetoMacros { check.total }
    private var range: (low: Double, high: Double) { check.range }
    private var applied: Set<Int> { check.applied }
    private var isChanged: Bool { !check.applied.isEmpty || !check.excluded.isEmpty || check.portion != 1 }
    private var remaining: Double { (check.limit ?? 0) - check.before - total.netCarbs }
    /// Alles geklärt: Erst dann nennt die Seite, was danach noch frei ist.
    private var isSettled: Bool { check.openPoint == nil && check.limit != nil }
    /// Ohne Grenze ist die Dose nur ein Maßstab und nie voll.
    private var boxBudget: Double { check.limit ?? BoxScale.open(check.before + total.netCarbs) }

    /// Nur Tausche, deren Bestandteil im Ergebnis vorkommt (sonst ließe sich nichts umrechnen). Ohne Grenze keine.
    private var usableSwaps: [IndexedSwap] {
        guard check.limit != nil else { return [] }
        return analysis.swaps.indices
            .filter { analysis.itemIndex(for: analysis.swaps[$0]) != nil }
            .map { IndexedSwap(id: $0, swap: analysis.swaps[$0]) }
    }

    // MARK: Aufbau

    var body: some View {
        Group {
            if analysis.isUnreadable, !isDescribed, LookVariant.shown(lookRaw) == .bold {
                LabelAgainPage(image: image, onDone: onDone, onRetake: onRetake, onManual: onManual)
            } else if analysis.isUnreadable {
                noResult(title: T("result.unreadable.title"), text: T("result.unreadable.body"))
            } else if analysis.isEmpty {
                noResult(title: T("result.empty.title"), text: T("result.empty.body"))
            } else if analysis.isContradictory {
                noResult(title: T("result.check"), text: conflictTexts + "\n\n" + T("result.unreadable.body"))
            } else if analysis.isFood {
                content
            } else {
                noResult(title: T("result.notFood.title"), text: analysis.note.isEmpty ? T("result.notFood.body") : analysis.note)
            }
        }
        .pageGround()
        .onAppear(perform: load)
        // Das getauschte Gericht bekommt seinen eigenen Namen, solange der Nutzer keinen eingegeben hat.
        .onChange(of: check.applied) { old, new in
            if name == dishName(old) { name = dishName(new) }
        }
        .onChange(of: check.openPoint, initial: true) { _, _ in fillGrams() }
        .saveFailedAlert($saveFailed)
        .confirmationDialog(T("result.discard.title"), isPresented: $askDiscard, titleVisibility: .visible) {
            Button(T("result.discard.yes"), role: .destructive, action: onDone)
            Button(T("draft.keep"), role: .cancel) {}
        }
        .sheet(isPresented: $showCorrection) { correction }
    }

    private func load() {
        onShown()
        guard !loaded else { return }
        loaded = true
        guard ScreenshotSupport.showsSwap else { return }
        // Bildschirmfoto „passt“: Tausch übernommen und Nachfrage beantwortet.
        check.extra = 0
        if case .swap(let index) = check.advice { check.applied.insert(index) }
    }

    /// Die geratene Menge steht schon im Feld; wer sie bestätigt, tippt nur einmal.
    private func fillGrams() {
        if case .grams(let index) = check.openPoint { grams = GramText.text(analysis.items[index].grams.rounded()) }
    }

    private func newNames(_ swaps: Set<Int>) -> String {
        swaps.sorted().filter { analysis.swaps.indices.contains($0) }.map { analysis.swaps[$0].newName }.joined(separator: ", ")
    }

    /// „Falafel-Bowl, mit Halloumi“. Besteht die Mahlzeit nur aus einem Teil, ersetzt der Tausch sie ganz: „Grünkohlsalat mit Ei“.
    private func dishName(_ swaps: Set<Int>) -> String {
        if analysis.items.count == 1, let index = swaps.min(), analysis.swaps.indices.contains(index) { return analysis.swaps[index].swapTo }
        return swaps.isEmpty ? analysis.mealName : T("result.swapped", analysis.mealName, newNames(swaps))
    }

    private var correction: some View {
        CorrectionSheet(
            title: T("correct.title"),
            fields: [
                CorrectionField(label: T("correct.what"), placeholder: analysis.mealName),
                CorrectionField(label: T("correct.amount"), placeholder: T("correct.amount.placeholder")),
                CorrectionField(label: T("correct.sauce"), placeholder: T("correct.sauce.placeholder"))
            ]
        ) { changes in
            showCorrection = false
            if !changes.isEmpty { onCorrect?(changes) }
        }
    }

    /// Neue Gestaltung, alles Wichtige geklärt: Die Dose ist etwas niedriger, damit die Fragen darunter ganz zu sehen sind.
    private var isCompact: Bool { isBold && !isLarge && !isPending && check.verdict != .open }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    @ViewBuilder
    private var content: some View {
        if isBold, !isLarge { boldContent } else { classicContent }
    }

    /// Wie bisher, nur steht keine Frage halb abgeschnitten über den festen Knöpfen: Was nicht ganz passt, beginnt erst darunter.
    private var boldContent: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Die letzten Punkte über den Knöpfen laufen weich aus; dort soll keine Frage enden.
                    WholeBlocks(viewport: max((viewport > 0 ? viewport : geo.size.height) - 14, 1)) {
                        VStack(alignment: .leading, spacing: 0) {
                            header
                            box.padding(.top, 20)
                            answer
                            if planStore.showsDoseWarning { DoseWarning().padding(.top, 20) }
                        }
                        .padding(.top, 8)
                        if !isPending, !isBlocked {
                            if asksSauce { sauceQuestion.padding(.top, 28).disabled(saved) }
                            portionQuestion.padding(.top, asksSauce ? 24 : 28).disabled(saved)
                        }
                    }
                    details.padding(.top, 32)
                }
                .padding(.horizontal, Metric.margin)
                .padding(.bottom, 24)
            }
            // Mit Tastatur oder nach dem Speichern soll nichts springen.
            .onChange(of: geo.size.height, initial: true) { _, height in
                if !saved { viewport = max(viewport, height) }
            }
        }
        .bottomActions(isFixed: true) { actions }
    }

    private var classicContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                box.padding(.top, isLarge ? 14 : 20)
                if isLarge { largeAnswer } else { answer }
                if planStore.showsDoseWarning { DoseWarning().padding(.top, 20) }
                if !isPending, !isBlocked { questions.padding(.top, 28) }
                details.padding(.top, 32)
            }
            .padding(.horizontal, Metric.margin)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .bottomActions(isFixed: !isLarge) { actions }
    }

    /// Noch offen, und zwar nicht nur die Soße: Erst diese Frage, dann alles andere.
    private var isBlocked: Bool { check.openPoint != nil && check.openPoint != .hidden }

    @ViewBuilder
    private var answer: some View {
        underBox.padding(.top, isPending ? 6 : 14)
        if check.verdict == .open {
            openQuestion.padding(.top, 14)
        } else if check.isOver {
            VStack(alignment: .leading, spacing: 4) {
                if let fixTitle { SectionTitle(fixTitle) }
                fixNote
            }
            .padding(.top, 14)
        }
    }

    /// Größte Schrift: Der eine Schritt und sein Knopf stehen direkt unter der Dose, die Zeilen dazu danach.
    @ViewBuilder
    private var largeAnswer: some View {
        if check.verdict == .open {
            openQuestion.padding(.top, 12)
        } else if check.isOver, let fixTitle {
            SectionTitle(fixTitle)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.top, 12)
        }
        actions.padding(.top, 16)
        if check.isOver, check.verdict != .open { fixNote.padding(.top, 20) }
        underBox.padding(.top, 20)
    }

    // MARK: Die eine offene Frage

    @ViewBuilder
    private var openQuestion: some View {
        if let point = check.openPoint {
            question(text(for: point)) {
                switch point {
                case .hidden: sauceBar
                case .grams: gramsField
                default: EmptyView()
                }
            }
            .disabled(saved)
        }
    }

    /// Beide Werte, wie sie auf dem Etikett stehen: in Europa je 100 g, in den USA je Portion.
    private func conflictText(_ index: Int) -> String {
        let item = analysis.items[index]
        guard let values = item.labelValues(kind: analysis.kind) else { return T("open.label", item.name) }
        let grams = analysis.kind == .available ? 100 : item.grams
        let factor = grams / max(item.grams, 1)
        return T("open.conflict", item.name, grams.whole, (values.carbs * factor).fine, values.partsText(factor: factor))
    }

    private var conflictTexts: String {
        analysis.items.indices.filter { analysis.items[$0].label == "conflict" }.map(conflictText).joined(separator: "\n\n")
    }

    private func text(for point: KetoCheck.OpenPoint) -> String {
        switch point {
        case .nothing: return T("open.nothing")
        case .conflict(let index): return conflictText(index)
        case .label(let index): return T("open.label", analysis.items[index].name)
        case .number(let index):
            let item = analysis.items[index]
            let carbs = item.labelCarbs ?? item.netCarbs
            if analysis.kind == .available { return T("open.number", (carbs / max(item.grams, 1) * 100).fine) }
            return T("open.number.us", carbs.fine, item.grams.whole)
        case .dish: return T("open.dish", analysis.mealName, total.netCarbs.whole)
        case .grams(let index): return T("open.grams", analysis.items[index].name)
        case .hidden: return analysis.hiddenQuestion
        }
    }

    private var gramsField: some View {
        HStack(spacing: 8) {
            TextField(T("correct.amount"), text: $grams)
                .keyboardType(.decimalPad)
                .font(.title3.monospacedDigit())
            Text("g").font(.title3)
        }
        .foregroundStyle(Tone.text)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Tone.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var sauceBar: some View {
        ChoiceBar(options: Self.extras, selection: Binding(get: { check.extra }, set: { new in change { check.extra = new } })) { value in
            (value ?? 0) == 0 ? T("result.hidden.none") : T("result.swap.plus", (value ?? 0).whole)
        }
    }

    /// Knöpfe zur offenen Frage.
    @ViewBuilder
    private func openActions(_ point: KetoCheck.OpenPoint) -> some View {
        switch point {
        case .nothing:
            retakeButton
            manualButton
        case .label(let index), .conflict(let index):
            Button(T("open.label.retake"), action: onRetake).buttonStyle(MainButtonStyle())
            Button(T("open.label.without", analysis.items[index].name)) { change { check.excluded.insert(index) } }.buttonStyle(SoftButtonStyle())
        case .number(let index):
            Button(T("open.yes")) { change { check.confirmedNumbers.insert(index) } }.buttonStyle(MainButtonStyle())
            pair {
                retakeButton
                if check.canLog { asIsButton } else { manualButton }
            }
        case .dish:
            Button(T("open.yes")) { change { check.confirmedDish = true } }.buttonStyle(MainButtonStyle())
            pair {
                if onCorrect != nil { correctButton } else { retakeButton }
                asIsButton
            }
        case .grams(let index):
            Button(T("open.grams.do")) {
                guard let value = GramText.parse(grams), value > 0 else { return }
                change { check.analysis = analysis.with(grams: value, at: index) }
            }
            .buttonStyle(MainButtonStyle())
            .disabled((GramText.parse(grams) ?? 0) <= 0)
            pair {
                retakeButton
                asIsButton
            }
        case .hidden:
            pair {
                if onCorrect != nil { correctButton } else { retakeButton }
                asIsButton
            }
        }
    }

    private var manualButton: some View {
        Button(T("manual.title"), action: onManual).buttonStyle(SoftButtonStyle())
    }

    private var asIsButton: some View {
        Button(T("result.asIs"), action: save).buttonStyle(SoftButtonStyle())
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                PageTitle(title)
                if let subtitle { Text(subtitle).font(.body).foregroundStyle(Tone.mute) }
            }
            .fixedSize(horizontal: false, vertical: true)
            Button {
                // Ein ungesichertes Ergebnis ginge samt Auswertung verloren: erst nachfragen.
                if !saved && !isDemo && check.canLog { askDiscard = true } else { onDone() }
            } label: { RoundGlyph(systemImage: "xmark") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
        }
    }

    private var title: String {
        switch check.verdict {
        case .open: return check.canLog ? T("result.open") : T("result.check")
        case .fits: return isChanged ? T("result.yes") : T("result.yes.first")
        case .likely: return T("result.yes.maybe")
        // Mit Schutz-Hinweis neutral, ohne „zu viel“.
        case .tight: return check.allowsLess ? T("result.tight") : T("box.over")
        case .over: return check.allowsLess ? T("result.no") : T("box.over.far")
        case .diary: return T("result.diary")
        }
    }

    private var subtitle: String? {
        switch check.verdict {
        case .open: return check.limit == nil ? T("result.open.sub.diary") : T("result.open.sub")
        case .fits: return check.certainty == "label" ? T("result.netCarbs.label") : T("result.yes.sure")
        case .likely, .tight: return T("result.day.range", check.dayLow.whole, check.dayHigh.whole, (check.limit ?? 0).whole)
        case .diary: return T("unit.net", rangeText)
        case .over: return nil
        }
    }

    // MARK: Dose

    private var tiles: [BoxTile] {
        let photo: UIImage? = applied.isEmpty ? (isDescribed ? nil : image) : swapPhoto
        let new = BoxTile(id: "new", name: name, net: total.netCarbs, image: photo, hasCaption: true)
        return today.tiles + [new]
    }

    private var isWholeSwap: Bool { check.isWholeSwap }

    /// Foto des getauschten Gerichts: nur im mitgelieferten Beispiel. Sonst zeigt das Fach den Namen.
    private var swapPhoto: UIImage? {
        guard isDemo, isWholeSwap, applied.count == 1, let index = applied.first, analysis.swaps.indices.contains(index),
              let photo = analysis.swaps[index].samplePhoto else { return nil }
        return MealPhotos.sample(photo)
    }

    private var box: some View {
        LunchBox(tiles: tiles, budget: boxBudget, style: BoxStyle(rim: 10, radius: 38, tileRadius: 16)) { tile, size in
            if tile.id == "new" { caption(size, onPhoto: tile.image != nil) }
        } free: { size in
            if isSettled, size.width >= 60 { if restLeads { leadLabel(size) } else { freeLabel } }
        }
        // „Bewegung reduzieren“: überblenden statt schrumpfen.
        .id(reduceMotion ? total.netCarbs : 0)
        .transition(.opacity)
        .frame(height: isLarge ? 180 : isCompact ? (SmallPhone.isCurrent ? 200 : 270) : 306)
        // Beschriftung auf dem Bild bleibt klein; dieselben Werte stehen bei großer Schrift darunter.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .padding(.bottom, 6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .overlay(alignment: .topTrailing) {
            if showsPhotoButton { photoButton.padding(.top, 15).padding(.trailing, 13) }
        }
    }

    /// „Korrigieren“ gehört zum Foto. Nur solange der Tausch offen ist und das neue Fach breit genug ist; sonst steht es unten.
    private var showsPhotoButton: Bool {
        isPending && !isLarge && !saved && total.netCarbs / max(check.before + total.netCarbs, 1) >= 0.45
    }

    private var photoButton: some View {
        Button {
            if onCorrect != nil { showCorrection = true } else { onRetake() }
        } label: {
            Label(onCorrect != nil ? T("result.correct") : retakeTitle, systemImage: onCorrect != nil || isDescribed ? "pencil" : "camera")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .frame(height: 32)
                .background(Color(hex: 0x0F060E, opacity: 0.66), in: Capsule())
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private var spoken: String {
        var parts = [name, check.hasNoTotal ? T("result.check") : T("result.range.a11y", range.low.whole, range.high.whole)]
        if let limit = check.limit { parts.append(T("box.a11y", (check.before + total.netCarbs).whole, limit.whole)) }
        // In der neuen Gestaltung steht „Danach noch frei“ nur in der Dose.
        if isCompact, isSettled { parts.append(T("result.left.after") + ": " + T("unit.g.approx", max(remaining, 0).whole)) }
        return parts.joined(separator: ", ")
    }

    /// Neue Gestaltung: Passt die Mahlzeit, ist der Rest des Tages die Hauptzahl wie auf „Heute“, die Menge der Mahlzeit steht klein und benannt im Fach.
    private var restLeads: Bool { isBold && !isLarge && isSettled && !check.isOver && RestLead.applies(rest: remaining, limit: check.limit ?? 0) }

    private func leadLabel(_ size: CGSize) -> some View {
        let big: CGFloat = RestLead.size(in: size)
        return VStack(spacing: -big * 0.04) {
            HStack(alignment: .firstTextBaseline, spacing: big * 0.06) {
                Text("≈").font(.system(size: big * 0.42, weight: .medium))
                Text(max(remaining, 0).whole)
                    .font(.system(size: big, weight: .light))
                    .tracking(-big * 0.03)
                    .monospacedDigit()
                Text("g").font(.system(size: big * 0.42, weight: .medium))
            }
            Text(T("box.free.word")).font(.system(size: max(big * 0.27, 17), weight: .semibold))
        }
        .foregroundStyle(Tone.ink)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .padding(.horizontal, 6)
    }

    private var freeLabel: some View {
        VStack(spacing: 1) {
            Text(T("unit.g.approx", max(remaining, 0).whole)).font(.title3.weight(.semibold))
            Text(T("box.free.word")).font(.subheadline.weight(.semibold))
        }
        .foregroundStyle(Tone.ink)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }

    /// Ohne einen einzigen Wert steht „?“, nie „0“.
    private var rangeText: String { check.hasNoTotal ? "?" : range.low == range.high ? range.low.whole : "\(range.low.whole)–\(range.high.whole)" }

    @ViewBuilder
    private func caption(_ size: CGSize, onPhoto: Bool) -> some View {
        if restLeads {
            if size.width >= 60, size.height >= 70 { smallCaption(size, onPhoto: onPhoto) }
        } else if size.width >= 80, size.height >= 90 {
            let isWide = size.width >= 210
            TileCaption(padding: isWide ? 16 : 12, onPhoto: onPhoto) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(rangeText)
                        .font(.system(size: isWide ? 68 : 44))
                        .tracking(isWide ? -1.5 : -0.8)
                        .monospacedDigit()
                    Text("g").font(.title3.weight(.semibold))
                }
                .lineLimit(1)
                if isWide, applied.isEmpty {
                    Text(check.certainty == "label" ? T("result.on.label", name) : T("result.on.estimate", name)).font(.body).lineLimit(1)
                }
            }
            .minimumScaleFactor(0.4)
        }
    }

    /// „Mahlzeit“, darunter klein ihre Menge.
    private func smallCaption(_ size: CGSize, onPhoto: Bool) -> some View {
        TileCaption(padding: size.width >= 210 ? 16 : 10, onPhoto: onPhoto) {
            Text(T("result.on.meal")).font(.footnote.weight(.medium))
            Text(T("unit.g", rangeText)).font(.headline).monospacedDigit()
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    /// „statt Spaghetti“ als Zeile unter dem Namen; das Foto im Beispiel ist als Beispielfoto benannt.
    private var swapLine: String? {
        guard let index = applied.min(), analysis.swaps.indices.contains(index) else { return nil }
        let line = applied.count == 1 ? T("result.insteadOf", analysis.swaps[index].oldName) : T("result.instead.many", applied.count)
        return swapPhoto == nil ? line : T("result.samplePhoto", line)
    }

    // MARK: Unter der Dose

    /// Nach einem Tausch, bei zu schmalem Fach oder großer Schrift: Name und Spanne als Zeile.
    private var needsLine: Bool { isLarge || !applied.isEmpty || total.netCarbs / max(boxBudget, check.before + total.netCarbs, 1) < 0.28 }

    private var underBox: some View {
        VStack(alignment: .leading, spacing: 0) {
            if needsLine {
                ValueRow(name, detail: swapLine) { Text(T("unit.g", rangeText)).font(.body.monospacedDigit()) }
            }
            if let limit = check.limit, check.isOver {
                let free = limit - check.before
                ValueRow(free >= 0 ? T("result.left.before") : T("result.over.before")) {
                    Text(today.containsEstimate ? T("unit.g.approx", abs(free).whole) : T("unit.g", abs(free).whole))
                        .font(.body.monospacedDigit())
                }
            } else if let limit = check.limit, isSettled, needsLine && !isCompact || remaining / max(limit, 1) < 0.21 {
                ValueRow(T("result.left.after")) { Text(T("unit.g.approx", max(remaining, 0).whole)).font(.body.monospacedDigit()) }
            }
        }
        .foregroundStyle(Tone.text)
    }

    // MARK: Der eine nächste Schritt (rechnet das Gerät)

    /// Es passt nicht, und ein Schritt steht zur Wahl.
    private var isPending: Bool { check.fix != nil }

    /// Nur behaupten „passt es“, wenn danach nichts offen ist und es auch am oberen Ende der Schätzung passt, sonst „wahrscheinlich“.
    /// Ohne Schritt kein Titel: Dass es zu viel ist, steht schon oben.
    private var fixTitle: String? {
        guard let fix = check.fix else { return nil }
        let sure = check.doing(fix).verdict == .fits
        switch check.advice {
        case .swap(let index):
            let swap = analysis.swaps[index]
            return T(sure ? "step.swap" : "step.swap.maybe", swap.newName, swap.oldName)
        case .leaveOut(let index): return T(sure ? "step.leaveOut" : "step.leaveOut.maybe", check.items[index].name)
        default: return T(sure ? "step.half" : "step.half.maybe")
        }
    }

    private var fixDetail: String {
        guard let fix = check.fix else { return T("step.over.d") }
        let less = T("step.less", max(total.netCarbs - check.doing(fix).total.netCarbs, 0).whole)
        if case .swap(let index) = check.advice, !analysis.swaps[index].reason.isEmpty { return less + " " + analysis.swaps[index].reason }
        return less
    }

    private var fixNote: some View {
        Text(fixDetail).font(.body).foregroundStyle(Tone.mute).fixedSize(horizontal: false, vertical: true)
    }

    private var fixButton: String {
        switch check.advice {
        case .swap: return T("step.swap.do")
        case .leaveOut: return T("step.leaveOut.do")
        default: return T("step.half.do")
        }
    }

    private func change(_ action: @escaping () -> Void) {
        let before = check.verdict
        withAnimation(.easeInOut(duration: reduceMotion ? 0.25 : 0.45)) { action() }
        let isGood = check.verdict == .fits || check.verdict == .likely
        if isGood, before != .fits, before != .likely { Haptics.success() } else { Haptics.tick() }
    }

    // MARK: Knöpfe

    @ViewBuilder
    private var actions: some View {
        VStack(spacing: 10) {
            if saved {
                Button {} label: { Label(T("result.saved"), systemImage: "checkmark") }
                    .buttonStyle(MainButtonStyle())
                    .disabled(true)
            } else if check.verdict == .open, let point = check.openPoint {
                openActions(point)
            } else if let fix = check.fix {
                Button(fixButton) { change { check = check.doing(fix) } }
                .buttonStyle(MainButtonStyle())
                if showsPhotoButton {
                    asIsButton
                } else {
                    pair {
                        if onCorrect != nil { correctButton } else { retakeButton }
                        asIsButton
                    }
                }
            } else {
                Button(check.isOver ? T("result.asIs") : T("result.save"), action: save).buttonStyle(MainButtonStyle())
                if !applied.isEmpty {
                    Button(T("result.undo")) { change { check.applied = [] } }.buttonStyle(TextButtonStyle())
                } else {
                    pair {
                        if onCorrect != nil { correctButton }
                        retakeButton
                    }
                }
            }
        }
    }

    /// Zwei gleich breite Knöpfe, bei großer Schrift untereinander.
    @ViewBuilder
    private func pair<Buttons: View>(@ViewBuilder _ buttons: () -> Buttons) -> some View {
        if isLarge { VStack(spacing: 10) { buttons() } } else { HStack(spacing: 10) { buttons() } }
    }

    private var correctButton: some View {
        Button(T("result.correct")) { showCorrection = true }.buttonStyle(SoftButtonStyle())
    }

    /// Eine beschriebene Mahlzeit bekommt nie ein neues Foto, sondern einen neuen Satz.
    private var retakeTitle: String { isDescribed ? T("describe.again") : T("result.retake") }

    private var retakeButton: some View {
        Button(retakeTitle, action: onRetake).buttonStyle(SoftButtonStyle())
    }

    // MARK: Fragen: Soße und Portion

    private var questions: some View {
        VStack(alignment: .leading, spacing: 24) {
            if asksSauce { sauceQuestion }
            portionQuestion
        }
        .disabled(saved)
    }

    private var asksSauce: Bool { !check.isAllRead && !(check.verdict == .open && check.openPoint == .hidden) }

    private var sauceQuestion: some View {
        question(check.asksHidden ? analysis.hiddenQuestion : T("result.hidden.ask")) { sauceBar }
    }

    private var portionQuestion: some View {
        question(T("result.portion")) {
            ChoiceBar(options: KetoCheck.portions, selection: Binding(get: { check.portion }, set: { new in change { check.portion = new } })) { value in
                value == 0.5 ? T("portion.half") : value == 1.5 ? T("portion.oneHalf") : value == 2 ? T("portion.double") : T("portion.normal")
            }
        }
    }

    private func question<Choice: View>(_ text: String, @ViewBuilder choice: () -> Choice) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(text).font(.body).foregroundStyle(Tone.text).fixedSize(horizontal: false, vertical: true)
            choice()
        }
    }

    // MARK: Einzelheiten

    private var details: some View {
        VStack(alignment: .leading, spacing: 28) {
            if showsSwapList { swapList }
            if !analysis.hiddenCarbs.isEmpty, !isWholeSwap { hiddenList }
            if !check.items.isEmpty { itemList }
            // Solange der Tausch offen ist, stehen Soße und Portion hier; danach direkt unter der Dose.
            if isPending { questions }
            nutrients
            nameField
            origin
            if !applied.isEmpty || check.fix != nil { moreButtons }
            MedicalDisclaimer(text: T("disclaimer"))
        }
        .disabled(saved)
    }

    /// Der einzige Tausch steht schon oben und unten als Knopf: dann keine zweite Liste.
    private var showsSwapList: Bool {
        guard usableSwaps.count == 1 else { return !usableSwaps.isEmpty }
        if case .swap = check.advice { return false }
        return check.isOver || applied.isEmpty
    }

    private var swapList: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("result.swaps"))
            Text(T("result.swaps.hint")).font(.footnote).foregroundStyle(Tone.mute).padding(.bottom, 4)
            ForEach(usableSwaps) { entry in
                if entry.id != usableSwaps.first?.id { Hairline() }
                swapRow(entry)
            }
        }
    }

    private func swapRow(_ entry: IndexedSwap) -> some View {
        let isOn = applied.contains(entry.id)
        let original = analysis.itemIndex(for: entry.swap).map { analysis.items[$0].netCarbs * check.portion } ?? 0
        let saving = max(original - entry.swap.newNetCarbs * check.portion, 0)
        return Button {
            change { if isOn { check.applied.remove(entry.id) } else { check.applied.insert(entry.id) } }
        } label: {
            HStack(spacing: 12) {
                CheckMark(isOn: isOn)
                ValueRow(T("result.instead", entry.swap.swapTo, entry.swap.item), detail: entry.swap.reason.isEmpty ? nil : entry.swap.reason) {
                    Text(T("result.swap.saving", saving.whole)).font(.subheadline.monospacedDigit()).foregroundStyle(Tone.text)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityValue(isOn ? T("result.swap.on") : T("result.swap.off"))
    }

    private var hiddenList: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionTitle(T("result.hidden"))
            ForEach(analysis.hiddenCarbs, id: \.self) { hint in
                Text(hint).font(.body).foregroundStyle(Tone.text).fixedSize(horizontal: false, vertical: true)
            }
            Text(T("result.hidden.extra")).font(.footnote).foregroundStyle(Tone.mute)
        }
    }

    private var itemList: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("result.items"))
            Text(T("result.items.hint")).font(.footnote).foregroundStyle(Tone.mute).padding(.bottom, 4)
            ForEach(Array(check.items.enumerated()), id: \.offset) { index, item in
                if index > 0 { Hairline() }
                itemRow(index, item)
            }
            if check.items.contains(where: { $0.label == "read" && ($0.labelValues(kind: analysis.kind)?.otherSugarAlcohols ?? 0) > 0 }) {
                Text(T("result.polyol.d")).font(.footnote).foregroundStyle(Tone.mute).padding(.top, 6)
            }
        }
    }

    private func itemRow(_ index: Int, _ item: KetoItem) -> some View {
        let isOut = check.excluded.contains(index)
        return Button {
            change { if isOut { check.excluded.remove(index) } else { check.excluded.insert(index) } }
        } label: {
            HStack(spacing: 12) {
                CheckMark(isOn: !isOut)
                ValueRow(item.name, detail: itemDetail(item)) {
                    Text(amount(item))
                        .font(.body.monospacedDigit())
                        .foregroundStyle(Tone.text)
                }
            }
            .opacity(isOut ? 0.5 : 1)
        }
        .buttonStyle(.plain)
        .accessibilityValue(isOut ? T("result.item.out") : T("result.item.in"))
    }

    private func amount(_ item: KetoItem) -> String {
        switch item.label {
        case "unreadable": return T("result.item.unreadable")
        case "conflict": return T("result.item.check")
        case "read": return T("unit.g", item.netCarbs.fine)
        default: return T("unit.g.approx", item.netCarbs.whole)
        }
    }

    private func itemDetail(_ item: KetoItem) -> String {
        var lines = [T("result.item.detail", item.grams.whole, item.fiber.whole)]
        if item.mainCarbSource { lines.insert(T("result.mainSource"), at: 0) }
        if !item.basis.isEmpty { lines.append(T("result.item.basis", item.basis)) }
        // Der Rechenweg, sobald vom gedruckten Wert etwas abgezogen wird.
        if item.label == "read", let values = item.labelValues(kind: analysis.kind), values.isReduced { lines.append(values.steps(name: item.sugarAlcoholName)) }
        return lines.joined(separator: "\n")
    }

    private var nutrients: some View {
        VStack(spacing: 0) {
            value(T("macro.protein"), T("unit.g", total.protein.whole))
            Hairline()
            value(T("macro.fat"), T("unit.g", total.fat.whole))
            Hairline()
            value(T("macro.fiber"), T("unit.g", total.fiber.whole))
            // Bei Hinweis auf eine Essstörung keine Kalorien.
            if planStore.plan?.showsCalories ?? true {
                Hairline()
                value(T("macro.kcal"), total.kcal.whole)
            }
            if let limit = check.limit {
                Hairline()
                value(T("result.day"), check.hasNoTotal ? "?" : T("result.day.range", check.dayLow.whole, check.dayHigh.whole, limit.whole))
            }
        }
    }

    private func value(_ title: String, _ text: String) -> some View {
        ValueRow(title) { Text(text).font(.body.monospacedDigit()).foregroundStyle(Tone.text).multilineTextAlignment(.trailing) }
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("result.name")).font(.body).foregroundStyle(Tone.text)
            TextField(T("result.name"), text: $name, axis: .vertical)
                .font(.body)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Tone.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    /// Herkunft und Sicherheit der Werte und der Hinweis der KI zur Unsicherheit.
    private var origin: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(confidenceText).font(.body.weight(.semibold)).foregroundStyle(Tone.text)
            Text(originText)
            if !analysis.note.isEmpty { Text(analysis.note) }
            if isDemo { DemoPill() }
        }
        .font(.footnote)
        .foregroundStyle(Tone.mute)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var confidenceText: String {
        switch check.certainty {
        case "label": return T("result.source.label")
        case "high": return T("result.conf.high")
        case "low": return T("result.conf.low")
        default: return T("result.conf.medium")
        }
    }

    private var originText: String {
        let readsSome = analysis.items.contains { $0.label == "read" }
        // Im Tagebuch gibt es kein „passt“.
        let fits = check.limit == nil ? "" : " " + T("result.source.fits")
        if !readsSome { return (isDescribed ? T("result.source.described.d") : T("result.source.estimate.d")) + fits }
        guard analysis.fromLabel else { return T("result.source.mixed.d") + fits }
        return analysis.kind == .total ? T("result.source.label.us") : T("result.source.label.eu")
    }

    /// Korrigieren und neues Foto bleiben auch nach einem Tausch erreichbar.
    private var moreButtons: some View {
        pair {
            if onCorrect != nil { correctButton }
            retakeButton
        }
    }

    // MARK: Nichts erkannt oder nicht lesbar: zählt nicht, nichts einzutragen

    private func noResult(title: String, text: String) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Spacer()
                    Button(action: onDone) { RoundGlyph(systemImage: "xmark") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("common.close"))
                }
                if !isDescribed {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: isLarge ? 160 : 280)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .accessibilityHidden(true)
                }
                PageTitle(title)
                Text(text).foregroundStyle(Tone.text)
                Text(T("result.notFood.free")).foregroundStyle(Tone.mute)
                if isLarge { noResultActions }
            }
            .font(.body)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Metric.margin)
            .padding(.vertical, 8)
        }
        .bottomActions(isFixed: !isLarge) { noResultActions }
    }

    private var noResultActions: some View {
        VStack(spacing: 10) {
            Button(retakeTitle, action: onRetake).buttonStyle(MainButtonStyle())
            Button(T("manual.title"), action: onManual).buttonStyle(SoftButtonStyle())
        }
    }

    // MARK: Speichern

    private func save() {
        guard !saved, check.canLog else { return }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let meal = KetoMeal(
            name: trimmed.isEmpty ? analysis.mealName : trimmed,
            macros: total,
            confidence: check.certainty,
            swapsUsed: applied.count,
            carbsSaved: check.carbsSaved,
            photo: swapPhoto.flatMap { ImagePrep.thumbnailJPEG($0) } ?? (isDescribed ? nil : ImagePrep.thumbnailJPEG(image)),
            photoIsOutdated: !applied.isEmpty && swapPhoto == nil,
            photoShowsSwap: swapPhoto != nil,
            items: check.eatenItems
        )
        let isGood = check.verdict == .fits || check.verdict == .likely
        context.insert(meal)
        guard context.commit() else {
            saveFailed = true
            return
        }
        Haptics.success()
        withAnimation { saved = true }
        if isGood, planStore.showsRewards { core.notePositiveMoment() }
        Achievements.evaluate(context: context, badges: badges, planStore: planStore)
        Task {
            try? await Task.sleep(nanoseconds: 900_000_000)
            onDone()
        }
    }
}

/// Haken in der Akzentfarbe oder leerer Ring.
struct CheckMark: View {
    let isOn: Bool

    var body: some View {
        Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
            .font(.title3)
            .foregroundStyle(isOn ? Tone.ink : Tone.ring)
            .accessibilityHidden(true)
    }
}

struct IndexedSwap: Identifiable {
    let id: Int
    let swap: KetoSwap
}

/// Wann und wie groß der Rest des Tages am Ergebnis als Hauptzahl in der Dose steht.
enum RestLead {
    /// Darunter ist die Leere zu schmal; dann steht „Danach noch frei“ unter der Dose.
    static func applies(rest: Double, limit: Double) -> Bool { limit > 0 && rest / limit >= 0.21 }

    /// Ziffernhöhe: an der schmalen Leere ausgerichtet, nie größer als auf „Heute“ in schmaler Dose üblich.
    static func size(in room: CGSize) -> CGFloat { min(max(room.width * 0.44, 28), room.height * 0.42, 84) }
}
