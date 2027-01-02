import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis direkt nach dem Foto: Urteil, Risiko, die eine Frage, dann Zutaten, Koffein, speichern.
struct FoodResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(DayClock.self) private var day
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var caffeine: [CaffeineEntry]

    let images: [UIImage]
    let analysis: FoodCheckAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: (_ saved: Bool) -> Void
    /// Dieselben Fotos mit Berichtigungen neu auswerten (kostet keine Gratis-Prüfung); `nil` = nicht mehr möglich.
    var reanalyze: (([String: String]) -> Void)?
    /// Schon berichtigt: Zutaten gelten als bestätigt.
    var corrected = false
    /// Das Ergebnis ist auf dem Bildschirm.
    var onShown: () -> Void = {}

    @State private var addCaffeine = true
    @State private var answers: SafetyRules.Answers = [:]
    @State private var confirmed = false
    @State private var showCorrection = false
    @State private var saveFailed = false
    /// Ein schneller zweiter Tipp legt die Prüfung und das Koffein sonst doppelt ab.
    @State private var isSaved = false
    @State private var looksUp = false
    @State private var showsSources = false
    /// Höhe der festen Leiste unten.
    @State private var barHeight: CGFloat = 0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    /// Beim Foto vom Gericht erst die erkannten Zutaten bestätigen, dann das Urteil (Vorbild PregnancyPlate).
    /// Im Beispiel-Modus für Bildschirmfotos ein echtes, gemeinfreies Foto statt des Platzhalters.
    private var shownPhoto: UIImage? {
        (ScreenshotSupport.isActive && isDemo ? ScreenshotSupport.photo(ScreenshotSupport.resultPhoto(isWide: isBold)) : nil) ?? images.first
    }

    private var needsConfirmation: Bool {
        guard analysis.isUsable, analysis.photoKind == "dish", !corrected, !confirmed else { return false }
        return !(ScreenshotSupport.isActive && !UserDefaults.standard.bool(forKey: "shotConfirm"))
    }

    private var caffeineToday: Int { Caffeine.total(caffeine, on: day.now) }
    private var verdict: Verdict { SafetyRules.finalVerdict(analysis, caffeineToday: caffeineToday, answers: answers) }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var showsResult: Bool { analysis.isUsable && !needsConfirmation }
    /// Neue Gestaltung: ein Foto ohne Urteil führt mit drei Schritten weiter. Mittel und Kosmetik behalten ihre eigene Seite.
    private var showsHelp: Bool {
        isBold && !analysis.isUsable && !analysis.isRemedy
    }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    /// Nichts zu bedenken: Die Zutaten stehen einen Tipp tiefer.
    private var isCalm: Bool { ResultCalm.isCalm(analysis, verdict: verdict, answers: answers) }
    /// Die Tasten oben liegen auf dem Foto.
    private var isOnPhoto: Bool { showsResult && !isLarge && shownPhoto != nil }
    private var isOpen: Bool { verdict != .avoid && SafetyRules.openQuestion(analysis, answers: answers) != nil }
    /// Neue Gestaltung: Solange die Frage offen ist, gehört das ganze Bild ihr. „Ohne Antwort speichern“ steht weiter unten, Schließen oben.
    private var hidesBar: Bool { isBold && showsResult && isOpen }
    /// Neue Gestaltung: Der kurze Hinweis liegt fest am unteren Rand und ist so auf jedem iPhone im ersten Bild zu sehen.
    private var showsNotice: Bool { isBold && showsResult && !isLarge }
    private var showsBar: Bool { !isLarge && (!hidesBar || showsNotice) }

    var body: some View {
        GeometryReader { proxy in
            let top: CGFloat = proxy.safeAreaInsets.top
            let air: CGFloat = isBold ? PlateSize.air(top) : 0
            let inset: CGFloat = top + 52 + air
            let isSmall: Bool = PlateSize.isSmall(proxy.size.height)
            let plate: CGFloat = PlateSize.plate(proxy.size.height)
            let page: CGFloat = proxy.size.height + top
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if showsResult {
                        CheckDetailContent(analysis: analysis, verdict: verdict, photo: shownPhoto, answers: $answers,
                                           topInset: inset, clock: top, isSmall: isSmall,
                                           photoRange: PlateSize.photo(page: page, width: proxy.size.width, clock: top, isCalm: isCalm),
                                           viewport: showsBar ? page - barHeight - Self.edge : page,
                                           next: showsBar ? page - barHeight : page + proxy.safeAreaInsets.bottom,
                                           isDemo: isDemo, tail: tail, onCorrect: correct)
                        if tail.isEmpty { more.padding(.horizontal, Pass.side).padding(.top, 24) }
                    } else if showsHelp {
                        UnreadableHelp(photo: shownPhoto, note: analysis.note, isFood: analysis.isFood,
                                       topInset: inset, plate: isSmall ? min(plate, 116) : plate, isSmall: isSmall)
                    } else {
                        Group { if needsConfirmation { confirmCard } else { unusable } }
                            .padding(.horizontal, Pass.side)
                            .padding(.top, top + 60)
                    }
                    // In den größten Schriften rollt der Knopf mit, statt den Text zu verdecken.
                    if isLarge, !hidesBar { actions.padding(.top, 20) }
                }
                .padding(.bottom, 20)
            }
            // Passt nicht alles ins erste Bild, zeigt der Rollbalken kurz, dass es weitergeht.
            .scrollIndicators(isBold ? .automatic : .hidden)
            .scrollIndicatorsFlash(onAppear: isBold)
            .clearTop()
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .topTrailing) {
                Group { if isBold { boldButtons } else { topButtons } }
                    .padding(.horizontal, Pass.side).padding(.top, 2 + air)
            }
            .safeAreaInset(edge: .bottom) {
                if showsBar {
                    bar.background(Pass.background).overlay(alignment: .top) { softEdge }
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { barHeight = $0 }
                }
            }
        }
        .background(Pass.background.ignoresSafeArea())
        .onAppear(perform: onShown)
        .saveAlert($saveFailed)
        .sheet(isPresented: $looksUp) {
            NavigationStack {
                LexiconView(onScan: {
                    looksUp = false
                    onRetake()
                })
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { looksUp = false } }
                }
            }
        }
        .sheet(isPresented: $showCorrection) {
            CorrectionSheet(title: T("correct.title"), fields: correctionFields) { changes in
                reanalyze?(changes)
            }
        }
    }

    /// Höhe des weichen Übergangs; im ersten Bild endet der Text darüber.
    private static let edge: CGFloat = 16

    /// Weicher Übergang über dem Knopf: Beim Rollen wird keine Zeile hart durchgeschnitten.
    private var softEdge: some View {
        LinearGradient(colors: [Pass.background.opacity(0), Pass.background], startPoint: .top, endPoint: .bottom)
            .frame(height: Self.edge)
            .offset(y: -Self.edge)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var bar: some View {
        VStack(spacing: 0) {
            if showsNotice {
                EstimateNotice(analysis: analysis, verdict: verdict)
                    .padding(.horizontal, Pass.side)
                    .padding(.top, 6)
                    .padding(.bottom, hidesBar ? 8 : 0)
            }
            if !hidesBar { actions }
        }
    }

    private var topButtons: some View {
        HStack(spacing: 8) {
            if isDemo { DemoPill() }
            if showsResult {
                ShareLink(item: ShareSummary.text(analysis, verdict: verdict, answers: answers, namesCondition: false)) { PassRound(symbol: "square.and.arrow.up") }
                    .accessibilityLabel(T("share.button"))
            }
            Button { onDone(false) } label: { PassRound(symbol: "xmark") }
                .accessibilityLabel(T("common.close"))
        }
        .buttonStyle(.plain)
        // Das Beispiel-Schild wüchse sonst über das Urteil.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    /// Neue Gestaltung: Schließen links, Teilen rechts. „Beispiel“ steht dort beim Namen des Gerichts.
    private var boldButtons: some View {
        HStack(spacing: 8) {
            Button { onDone(false) } label: { PassRound(symbol: "xmark", isOnPhoto: isOnPhoto) }
                .accessibilityLabel(T("common.close"))
            Spacer(minLength: 0)
            if isDemo, !showsResult { DemoPill() }
            if showsResult {
                ShareLink(item: ShareSummary.text(analysis, verdict: verdict, answers: answers, namesCondition: true)) {
                    PassRound(symbol: "square.and.arrow.up", isOnPhoto: isOnPhoto)
                }
                .accessibilityLabel(T("share.button"))
            }
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private var more: some View {
        VStack(alignment: .leading, spacing: 18) {
            if analysis.caffeineMg > 0 { caffeineCard }
            if hidesBar, canSave { Button(T("result.save.open"), action: save).buttonStyle(PassOutlineStyle()) }
            VStack(alignment: .leading, spacing: 0) {
                Button(T("result.correct"), action: correct).buttonStyle(ResultLinkStyle(isRow: isBold))
                Button(T("result.another")) { onRetake() }.buttonStyle(ResultLinkStyle(isRow: isBold))
                if verdict >= .avoid, let support = core.config.legal.support {
                    Link(T("result.report"), destination: support).buttonStyle(ResultLinkStyle(isRow: isBold))
                }
            }
            BauchSourceNote()
        }
    }

    /// Neue Gestaltung: derselbe Inhalt in einzelnen Blöcken. Im ersten Bild endet die Seite so immer mit einem ganzen Block.
    /// Der Schutz steht fest am unteren Rand, „Stimmt etwas nicht?“ bei den Zutaten. Hier die Wege weiter, zuletzt die Quellen einen Tipp tiefer (bei jeder Zutat stehen sie ohnehin;
    /// ohne Bedenken stehen sie mit den Zutaten in „Zutaten und Quellen“).
    private var tail: [AnyView] {
        guard isBold, !isLarge else { return [] }
        var blocks: [AnyView] = []
        if analysis.caffeineMg > 0 { blocks.append(AnyView(caffeineCard.padding(.top, 24))) }
        if hidesBar, canSave {
            blocks.append(AnyView(Button(T("result.save.open"), action: save).buttonStyle(PassOutlineStyle()).padding(.top, 20)))
        }
        blocks.append(AnyView(Button(T("result.another")) { onRetake() }.buttonStyle(ResultLinkStyle(isRow: isBold)).padding(.top, isCalm ? 0 : 12)))
        if verdict >= .avoid, let support = core.config.legal.support {
            blocks.append(AnyView(Link(T("result.report"), destination: support).buttonStyle(ResultLinkStyle(isRow: isBold))))
        }
        if !isCalm { blocks.append(AnyView(sources)) }
        return blocks
    }

    @ViewBuilder
    private var sources: some View {
        if showsSources {
            Text(FittingCondition.allSources(analysis)).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        } else {
            Button(T("week.source.show")) { showsSources = true }.buttonStyle(ResultLinkStyle(isRow: isBold, symbol: "chevron.down"))
        }
    }

    private var correctionFields: [CorrectionField] {
        var fields = [CorrectionField(label: T("correct.dish"), value: analysis.dishName),
                      CorrectionField(label: T("correct.ingredients"), placeholder: T("correct.ingredients.hint"),
                                      value: analysis.items.map(\.name).joined(separator: ", "))]
        if analysis.photoKind == "label" || analysis.photoKind == "packaged" {
            fields.append(CorrectionField(label: T("correct.label"), value: analysis.labelText))
        }
        return fields
    }

    /// Berichtigen: dasselbe Foto mit den Angaben neu auswerten, sonst neues Foto.
    private func correct() {
        if reanalyze != nil { showCorrection = true } else { onRetake() }
    }

    private var confirmCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let photo = shownPhoto { PlatePhoto(image: photo, size: 180).frame(maxWidth: .infinity) }
            VStack(alignment: .leading, spacing: 4) {
                Text(T("confirm.title")).font(Pass.head(30, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                Text(T("confirm.sub", analysis.dishName)).font(Pass.body(16)).foregroundStyle(Pass.mute)
            }
            PassGroup {
                ForEach(Array(analysis.items.enumerated()), id: \.offset) { index, item in
                    if index > 0 { PassRule() }
                    Text(item.name).font(Pass.body(17)).foregroundStyle(Pass.ink)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                }
            }
            Text(T("confirm.why")).font(Pass.caption).foregroundStyle(Pass.mute)
        }
    }

    private var caffeineCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("result.caffeine.title")).font(Pass.head(17, relativeTo: .headline)).foregroundStyle(Pass.ink)
            Text(T("result.caffeine.body", analysis.caffeineMg, caffeineToday, Caffeine.dailyLimit))
                .font(Pass.body(16)).foregroundStyle(Pass.mute)
            CaffeineBar(today: caffeineToday, adding: addCaffeine ? analysis.caffeineMg : 0)
            if canSave { Toggle(T("result.caffeine.add"), isOn: $addCaffeine).font(Pass.body(16)).tint(Pass.toggle) }
        }
    }

    @ViewBuilder
    private var unusable: some View {
        if analysis.isRemedy { RemedyNote(isPage: true) } else { unreadable }
    }

    private var unreadable: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("result.unusable.title")).font(Pass.head(30, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
            Text(analysis.note.isEmpty ? T("result.unusable.body") : analysis.note).font(Pass.body(17)).foregroundStyle(Pass.ink)
            Text(T("result.unusable.free")).font(Pass.caption).foregroundStyle(Pass.mute)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Ein Beispiel ist keine Prüfung: Es kommt nicht in den Verlauf und zählt kein Koffein.
    static func canSave(isDemo: Bool, isScreenshot: Bool = ScreenshotSupport.isActive) -> Bool { !isDemo || isScreenshot }
    private var canSave: Bool { Self.canSave(isDemo: isDemo) }

    private var actions: some View {
        VStack(spacing: 0) {
            if needsConfirmation {
                Button(T("confirm.yes")) { withAnimation { confirmed = true } }.buttonStyle(PassButtonStyle())
                Button(T("confirm.change")) { correct() }.buttonStyle(PassLinkStyle())
            } else if analysis.isUsable {
                if isOpen, canSave {
                    // Solange die Frage offen ist, ist die Antwort wichtiger als das Speichern.
                    Button(T("result.save.open"), action: save).buttonStyle(PassLinkStyle())
                } else {
                    Button(canSave ? T("result.save") : T("common.close")) { canSave ? save() : onDone(false) }.buttonStyle(PassButtonStyle())
                }
            } else {
                if showsHelp {
                    Text(T("result.unusable.free")).font(Pass.caption).foregroundStyle(Pass.mute)
                        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 8)
                }
                Button(T("result.retake")) { onRetake() }.buttonStyle(PassButtonStyle())
                if showsHelp { Button(T("home.lexicon.button")) { looksUp = true }.buttonStyle(PassLinkStyle()) }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Pass.side)
        .padding(.top, 10)
        .padding(.bottom, 6)
    }

    private func save() {
        guard canSave, !isSaved else { return }
        let week = Pregnancy.currentWeek() ?? 0
        let check = FoodCheck(analysis: analysis, verdict: verdict, week: week,
                              photo: images.first.flatMap { ImagePrep.thumbnailJPEG($0) })
        check.answers = answers
        context.insert(check)
        if analysis.caffeineMg > 0, addCaffeine {
            context.insert(CaffeineEntry(mg: analysis.caffeineMg, kind: "photo"))
        }
        // Geht es nicht, bleibt das Ergebnis stehen und lässt sich noch einmal speichern.
        guard context.keep(tells: false) else { saveFailed = true; return }
        isSaved = true
        Achievements.evaluate(context: context, badges: badges)
        if verdict == .ok { core.notePositiveMoment() }
        Haptics.success()
        onDone(true)
    }
}

/// Inhalt einer Prüfung (auch im Verlauf): Urteil, Risiko, die eine Frage; dann Hinweise und jede Zutat.
struct CheckDetailContent: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let analysis: FoodCheckAnalysis
    let verdict: Verdict
    let photo: UIImage?
    /// Antworten auf die Entscheidungsfragen; im Verlauf nur lesend (`.constant`).
    @Binding var answers: SafetyRules.Answers
    var editable = true
    /// Platz über der Überschrift: Der Bauch reicht bis an den oberen Rand.
    var topInset: CGFloat = 16
    /// Nur neue Gestaltung: Höhe der Statusleiste, unter der das Foto durchläuft.
    var clock: CGFloat = 0
    /// Nur neue Gestaltung: kleine iPhones bekommen kleinere Abstände, damit Frage, Antworten und Rat im ersten Bild stehen.
    var isSmall = false
    /// Nur neue Gestaltung: wie hoch das Foto sichtbar sein darf; der Text darunter entscheidet (`PhotoBlocks`).
    var photoRange: ClosedRange<CGFloat> = 220...220
    /// Unterkante des ersten Bildes; was dort nicht mehr ganz hinpasst, beginnt darunter.
    var viewport: CGFloat = .infinity
    /// Siehe `PhotoBlocks`.
    var next: CGFloat = 0
    var isDemo = false
    /// Nur neue Gestaltung: was nach den Zutaten kommt, als einzelne Blöcke.
    var tail: [AnyView] = []
    /// Nur neue Gestaltung: „Stimmt etwas nicht?“ bei den Zutaten; im Verlauf `nil`.
    var onCorrect: (() -> Void)?
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// „4 Zutaten passen“ ist eine Zeile in der Liste; antippen zeigt sie einzeln.
    @State private var showsFitting = false
    /// „Zutaten und Quellen“ ist offen.
    @State private var showsItems = false
    /// Die offene Frage, die die Nutzerin nicht beantworten kann: Dann heißt es „nicht essen, nachfragen“.
    @State private var unknownKey: String?

    /// Reihenfolge einmal ohne Antworten festlegen, damit Zeilen beim Antworten nicht springen.
    private var items: [FoodItem] { SafetyRules.sortedItems(analysis) }
    private var isMenu: Bool { analysis.photoKind == "menu" }
    private var open: FoodQuestion? {
        verdict == .avoid ? nil : SafetyRules.openQuestion(analysis, answers: answers)
    }
    private var fitting: [FoodItem] { items.filter { SafetyRules.itemVerdict($0, answers: answers) == .ok } }
    /// Passt und ist nichts zu fragen: diese Zeilen lassen sich zusammenfassen. Beantwortete Fragen bleiben sichtbar und änderbar.
    private var settled: [FoodItem] { fitting.filter { SafetyRules.questions($0).isEmpty } }
    private var pending: [FoodItem] {
        items.filter { item in
            SafetyRules.itemVerdict(item, answers: answers) != .ok || !SafetyRules.questions(item).isEmpty
        }
    }
    private var foldsSettled: Bool { !pending.isEmpty && settled.count > 1 }
    /// Worum es in der Überschrift geht: die offene Frage, sonst die strengste Zutat.
    private var focus: FoodItem? {
        if let open { return open.item }
        guard verdict > .ok else { return nil }
        return items.filter { SafetyRules.itemVerdict($0, answers: answers) > .ok }
            .max { SafetyRules.itemVerdict($0, answers: answers) < SafetyRules.itemVerdict($1, answers: answers) }
    }

    var body: some View {
        if isBold, !typeSize.isAccessibilitySize { wideBody } else { stackedBody }
    }

    /// Neue Gestaltung in gewöhnlichen Schriften. Darin gibt es nur drei Stufen: das Urteil, die Frage oder den Satz, was zu tun ist (`lead`),
    /// und alles Übrige in einer Größe (`plain`), Schutzhinweise eingeschlossen.
    private var isWide: Bool { isBold && !typeSize.isAccessibilitySize }
    private var plainSize: CGFloat { isSmall ? 16 : 17 }
    private var lead: Font { Pass.head(isSmall ? 20 : 22, relativeTo: .title2) }
    private func plain(bold: Bool = false) -> Font { Pass.body(plainSize, bold: bold) }
    /// Text in den Zeilen der Zutaten.
    private func rowFont(bold: Bool = false) -> Font { isWide ? plain(bold: bold) : Pass.body(15, bold: bold, relativeTo: .subheadline) }

    private var estimate: some View {
        Text(estimateNote)
            .font(Pass.body(14, relativeTo: .footnote))
            .foregroundStyle(isBold ? Pass.ink : Pass.mute)
    }

    /// Was der Dienst zu diesem Foto anmerkt und ob er es nur unsicher erkannt hat: gehört zu diesem Teller, nicht in den allgemeinen Hinweis.
    private var photoNote: String {
        let unsure: String = analysis.shownConfidence == "low" ? T("confidence.low") + "." : ""
        return [unsure, analysis.note].filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// Neue Gestaltung: Foto, Urteil, Frage, Rat und der Anfang der Zutaten im ersten Bild. Ist nichts zu bedenken, stehen die Zutaten einen Tipp tiefer.
    private var wideBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            PhotoBlocks(photo: photo == nil ? 0...0 : photoRange, overlap: PlateSize.overlap, viewport: viewport, next: next) {
                photoTop
                wideHeader.firstLook()
                // Eigene Blöcke: Der Satz, was zu tun ist, rutscht nie wegen der Hinweise darunter aus dem ersten Bild.
                Group { wideNotes }
                if isCalm { calmRows } else { openItems }
                // „Lieber nicht“: „Blüten nur essen, wenn …“ gleich unter „nicht essen“ klänge, als ginge es doch. Darum bei den Zutaten.
                if hasChecks, verdict == .avoid { wideBlock(20) { checks } }
                // Je Abschnitt, damit ohne Abschnitte keine Lücke bleibt.
                Group { furtherSections }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Pass.side)
                    .padding(.top, 20)
                ForEach(Array(tail.enumerated()), id: \.offset) { index, block in
                    // Koffein wird ab Werk mitgezählt: Das soll auch ohne Rollen zu sehen sein.
                    block.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, Pass.side)
                        .firstLook(isCalm && index == 0 && analysis.caffeineMg > 0)
                }
            }
        }
    }

    /// Immer genau ein Kind von `PhotoBlocks`, auch ohne Foto.
    @ViewBuilder
    private var photoTop: some View {
        if let photo {
            PhotoHeader(photo: photo, clock: clock, name: analysis.dishName, note: isDemo ? T("paywall.example") : "")
        } else {
            Color.clear
        }
    }

    @ViewBuilder
    private var wideNotes: some View {
        if hasAdviceBelow { wideBlock(isSmall ? 10 : 16) { wideAdvice }.firstLook() }
        if hasChecks, verdict == .caution || verdict == .unclear { wideBlock(isSmall ? 12 : 20) { checks }.firstLook() }
        if !photoNote.isEmpty {
            wideBlock(isSmall ? 10 : 16) { Text(photoNote).font(plain()).foregroundStyle(Pass.ink).fixedSize(horizontal: false, vertical: true) }
                .firstLook()
        }
    }

    @ViewBuilder
    private var openItems: some View {
        // Überschrift und erste Zutat gehören zusammen: Unten steht nie eine Überschrift allein.
        wideBlock(isSmall ? 16 : 24) { itemStart }.firstLook()
        Group { itemRest }.padding(.horizontal, Pass.side)
    }

    private var isCalm: Bool { ResultCalm.isCalm(analysis, verdict: verdict, answers: answers) }

    /// Nichts zu bedenken: zwei ruhige Zeilen. Was selbst zu prüfen ist, steht offen darüber.
    @ViewBuilder
    private var calmRows: some View {
        wideBlock(isSmall ? 12 : 18) { itemsRow }.firstLook()
        if let onCorrect {
            wideBlock(0) {
                Button(T("result.correct.short"), action: onCorrect).buttonStyle(ResultLinkStyle(isRow: true, isBold: true))
                    .accessibilityLabel(T("result.correct"))
                    .accessibilityIdentifier("result.correct")
            }
            .firstLook()
        }
    }

    private var itemsRow: some View {
        Button(T("result.items.sources")) { showsItems = true }
            .buttonStyle(ResultLinkStyle(isRow: true, isBold: true))
            // VoiceOver liest die Namen gleich mit vor.
            .accessibilityValue(items.map(\.name).joined(separator: ", "))
            .accessibilityIdentifier("result.ingredients")
            .sheet(isPresented: $showsItems) {
                IngredientsSheet {
                    itemList
                    Text(FittingCondition.allSources(analysis)).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
    }

    private func wideBlock<Block: View>(_ gap: CGFloat, @ViewBuilder _ block: () -> Block) -> some View {
        VStack(alignment: .leading, spacing: 8) { block() }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Pass.side)
            .padding(.top, gap)
    }

    private var stackedBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            if typeSize.isAccessibilitySize { largeHeader } else { header }
            VStack(alignment: .leading, spacing: 20) {
                advice
                if isBold { PassRule() }
                estimate
                // Neue Gestaltung in sehr großer Schrift: erst der Rat, dann das Bild.
                if isBold { PlatePhoto(image: photo, size: 150) }
                itemList
                furtherSections
            }
            .padding(.horizontal, Pass.side)
            .padding(.top, 16)
        }
    }

    @ViewBuilder
    private var furtherSections: some View {
        // Unbekannt ist nur ein Wort auf dem Etikett: Dann gibt es keine Zeile, neben der der Hinweis stehen kann.
        if verdict == .caution, selfCheckName == nil, !analysis.unknownOnLabel.isEmpty, SafetyRules.openQuestion(analysis, answers: answers) == nil { selfCheck }
        if !analysis.labelText.isEmpty { labelText }
        if !analysis.makeItSafe.isEmpty { lines(T("result.safe.title"), analysis.makeItSafe) }
        if !analysis.goodForYou.isEmpty, verdict != .avoid {
            lines(T("result.good.title"), goodLines)
        }
    }

    /// Der bessere Weg zur strengsten Zutat. Neue Gestaltung: Steht er wörtlich schon im Grund darüber, kommt er nicht ein zweites Mal.
    private var safer: String {
        let text: String = focus?.saferOption ?? ""
        if isBold, !isMenu, open == nil, !text.isEmpty, reason.contains(text) { return "" }
        return text
    }

    /// Neue Gestaltung: Grund und Rat dieser Zutat stehen oben, in der Liste genügen Name, Risiko und Quelle. Nicht bei Speisekarten.
    private func isToldAbove(_ item: FoodItem) -> Bool { isBold && !isMenu && focus?.name == item.name }
    /// Der Satz, was jetzt zu tun ist. Nach „Weiß ich nicht“ steht er schon oben bei der Frage.
    private var todo: String? {
        if editable, doesNotKnow { return nil }
        let key: String? = ResultHeadline.todo(analysis, verdict: verdict, answers: answers, doesNotKnow: doesNotKnow)
        // Neue Gestaltung: Die Frage steht direkt darüber, „Beantworte die Frage“ entfällt.
        return isBold && key == "todo.answer" ? "todo.answer.short" : key
    }

    private var hasTodo: Bool { todo != nil || !safer.isEmpty }
    /// Neue Gestaltung: Ist keine Frage offen, steht der Satz, was zu tun ist, groß gleich unter dem Risiko; darunter bleibt nur der Weg dorthin.
    /// Bei „Passt“ folgt er auf den Grund.
    private var leadTodo: String? { isWide && open == nil && verdict != .ok ? todo : nil }
    /// „Lieber nicht“ sagt oben alles selbst (`avoidWords`).
    private var hasAdviceBelow: Bool { !tellsAvoid && hasMoreAdvice }
    private var hasMoreAdvice: Bool { !safer.isEmpty || (todo != nil && leadTodo == nil) }
    private var saferText: String { isMenu ? T("result.menu.ask", safer) : safer }

    /// „Weißt du es nicht, iss es nicht.“ und der Weg dorthin als ein Absatz.
    private var wideAdvice: some View {
        let key: String? = leadTodo == nil ? todo : nil
        let rule: String = key.map { (name: String) -> String in T(name) } ?? ""
        let gap: String = rule.isEmpty || safer.isEmpty ? "" : " "
        let words: Text = Text(verbatim: rule + gap).fontWeight(.semibold) + Text(verbatim: safer.isEmpty ? "" : saferText).fontWeight(isSaferBold ? .semibold : .regular)
        return words.font(plain()).foregroundStyle(Pass.ink).fixedSize(horizontal: false, vertical: true)
    }

    /// Neue Gestaltung, „Passt, wenn …“: Die Schritte zum Selbstprüfen stehen direkt unter dem Urteil, das an ihnen hängt.
    private var checksFirst: Bool { isBold && verdict == .ok }
    private var hasChecks: Bool { !checkLines.isEmpty || raisesWash }
    /// Neue Gestaltung: „Passt“ hat immer mindestens einen Schritt zum Selbstprüfen, denn ob etwas durchgegart ist, zeigt kein Foto.
    private var asksDone: Bool { isBold && verdict == .ok && analysis.checkYourself.isEmpty }
    private var checkLines: [String] { asksDone ? [T("result.check.done")] : analysis.checkYourself }
    /// Neue Gestaltung: Fett ist nur der eine Satz, was jetzt zu tun ist. Steht er schon bei der Frage oder darüber, bleibt der Weg dorthin normal.
    private var isSaferBold: Bool { !isBold || (todo == nil && !(editable && doesNotKnow)) }

    /// Neue Gestaltung: Der Titel sagt schon „wenn ganz durchgegart“. Darunter steht nur noch, wie man es herausfindet und dass sonst nichts
    /// auffällt: eine Aussage statt Prüfhinweis und „nichts gefunden“ nebeneinander.
    private var tellsCooked: Bool {
        isBold && verdict == .ok && ResultHeadline.titleKey(analysis, verdict: verdict, answers: answers) == "verdict.ok.cooked"
    }

    private var cookedCheck: some View {
        let words: String = T("result.cooked.look") + " " + reason
        return VStack(alignment: .leading, spacing: 4) {
            Text(words)
            if raisesWash { Text(T("result.wash")) }
        }
        .font(isWide ? plain() : Pass.body(16)).foregroundStyle(Pass.ink)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Was jetzt zu tun ist: der bessere Weg zur strengsten Zutat, dann was das Foto nicht zeigen kann.
    @ViewBuilder
    private var advice: some View {
        if hasTodo || (hasChecks && !checksFirst) {
            VStack(alignment: .leading, spacing: 12) {
                whatToDo
                if !checksFirst { checks }
            }
        }
    }

    @ViewBuilder
    private var whatToDo: some View {
        if let todo {
            Text(T(todo)).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        if !safer.isEmpty {
            Text(isMenu ? T("result.menu.ask", safer) : safer).font(Pass.body(16, bold: isSaferBold)).foregroundStyle(Pass.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var checks: some View {
        if isBold {
            boldChecks
        } else if !analysis.checkYourself.isEmpty {
            if !safer.isEmpty { PassRule() }
            lines(T("result.check.title"), analysis.checkYourself)
        }
    }

    /// Neue Gestaltung: kurze Liste, jeder Schritt mit eigenem Zeichen.
    private var boldChecks: some View {
        VStack(alignment: .leading, spacing: isSmall ? 4 : 8) {
            if !checkLines.isEmpty {
                Text(T("result.check.title")).font(isWide ? plain(bold: true) : Pass.body(16, bold: true)).foregroundStyle(Pass.ink)
                    .accessibilityAddTraits(.isHeader)
                ForEach(Array(checkLines.enumerated()), id: \.offset) { _, line in
                    checkRow(line, symbol: checksFirst ? Pass.checkSymbol : "eye", color: checksFirst ? Pass.check : Pass.ink)
                }
            }
            if raisesWash { checkRow(T("result.wash"), symbol: "drop") }
        }
    }

    @ViewBuilder
    private func checkRow(_ text: String, symbol: String, color: Color = Pass.ink) -> some View {
        let sign = Image(systemName: symbol).foregroundStyle(color).accessibilityHidden(true)
        let words = Text(text).font(isWide ? plain() : Pass.body(16)).foregroundStyle(Pass.ink).fixedSize(horizontal: false, vertical: true)
        if isWide {
            HStack(alignment: .firstTextBaseline, spacing: 9) {
                sign.font(Pass.body(18)).frame(minWidth: 24)
                words
            }
        } else {
            // In den größten Schriften steht das Zeichen darüber: Daneben bräche ein langes Wort mitten im Wort um.
            VStack(alignment: .leading, spacing: 4) {
                sign.font(Pass.capped(18, upTo: .accessibilityLarge))
                words
            }
        }
    }

    /// Im Verlauf lässt sich nichts mehr beantworten: Eine offene Frage gilt dort wie „Weiß ich nicht“.
    private var doesNotKnow: Bool { open.map { !editable || $0.key == unknownKey } ?? false }

    /// Texte einzeln zusammengesetzt: Verschachtelt in der Ansicht braucht der Übersetzer dafür zu lange.
    private var goodLines: [String] {
        analysis.goodForYou.map { entry -> String in
            let name: String = NutrientStyle.name(entry.nutrient)
            return "\(name): \(entry.note)"
        }
    }

    private var estimateNote: String {
        // Nur in den größten Schriften und im bisherigen Aufbau; sonst steht der Hinweis fest am unteren Rand (`EstimateNotice`).
        let confidence: String = T("confidence.\(analysis.shownConfidence)")
        // „Passt“ sagt in der neuen Gestaltung hier, dass ein Foto nicht alles zeigt.
        let limit: String = isBold && verdict == .ok ? T("result.note.limit") + " " : ""
        let doubt: String = T("result.estimate.note")
        let base: String = "\(limit)\(doubt) \(confidence)."
        return analysis.note.isEmpty ? base : "\(base) \(analysis.note)"
    }

    // MARK: Kopf

    /// Neue Gestaltung: die weiße Fläche unter dem Foto mit Urteil, Frage und Antworten über die ganze Breite. Bei jeder Stufe gleich.
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    private var wideHeader: some View {
        VStack(alignment: .leading, spacing: 0) {
            if photo == nil {
                DishName(name: analysis.dishName, note: isDemo ? T("paywall.example") : "")
                    .padding(.horizontal, Pass.side)
                    .padding(.top, topInset)
            }
            VStack(alignment: .leading, spacing: isSmall ? 8 : 12) {
                VStack(alignment: .leading, spacing: isSmall ? 2 : 4) {
                    BigVerdict(text: headlineText, sizes: verdictSizes, color: headlineColor)
                    riskLine
                }
                explanation
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Pass.side)
            .padding(.top, photo == nil ? PlateSize.gap : (isSmall ? 14 : 20))
        }
        .background(alignment: .top) { if photo != nil { sheetEdge } }
    }

    /// Nur die runden Ecken: Darunter hat die Seite dieselbe Farbe.
    private var sheetEdge: some View {
        UnevenRoundedRectangle(topLeadingRadius: PlateSize.overlap, topTrailingRadius: PlateSize.overlap, style: .continuous)
            .fill(Pass.background)
            .accessibilityHidden(true)
    }

    /// „Passt, wenn …“ ist länger und steht ruhiger da als die Warnungen.
    private var verdictSizes: [CGFloat] { verdict == .ok ? [isSmall ? 28 : 32] : [isSmall ? 38 : 44, 36] }
    /// Ein „Passt“ mit Bedingung ist nicht grün, sondern hat die Farbe für „selbst prüfen“.
    private var headlineColor: Color { verdict == .ok ? Pass.check : verdict.color }
    private var headlineText: String {
        let key: String = isBold ? ResultHeadline.titleKey(analysis, verdict: verdict, answers: answers)
            : ResultHeadline.key(analysis, verdict: verdict, answers: answers)
        return T(key)
    }
    private var dishLine: String { isDemo ? "\(analysis.dishName) · \(coreText("demo.pill"))" : analysis.dishName }

    private var questionFont: Font {
        // In den größten Schriften so groß wie die Überschrift: Die Frage ist dann die Hauptsache der Seite.
        if typeSize.isAccessibilitySize { return Pass.head(26, relativeTo: .title2) }
        return isBold ? lead : Pass.body(17)
    }

    private var headline: some View {
        VStack(alignment: .leading, spacing: 4) {
            PassCaption(dishLine).lineLimit(isDemo && isBold ? nil : 2)
            Text(headlineText)
                .font(Pass.head(36, relativeTo: .largeTitle))
                .foregroundStyle(isBold ? headlineColor : Pass.ink)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
    }

    /// Gelb nur, weil etwas nicht in der geprüften Liste steht.
    private var isUnlisted: Bool { ResultHeadline.key(analysis, verdict: verdict, answers: answers) == "act.ask" }

    private var riskTitle: String {
        if isUnlisted { return T("ask.risk") }
        return focus.flatMap { RiskName.text($0.risk) } ?? (analysis.containsAlcohol ? T("risk.alcohol") : verdict.title)
    }

    /// Neue Gestaltung, „Lieber nicht“: Urteil, Grund, was jetzt zu tun ist, jedes einmal. Speisekarten haben je Gericht ihren eigenen Satz.
    private var tellsAvoid: Bool { isWide && verdict == .avoid && !isMenu }
    private var avoidWords: AvoidWords { AvoidWords.make(reason: reason, safer: focus?.saferOption ?? "", risk: riskTitle) }

    private var avoidExplanation: some View {
        let words: AvoidWords = avoidWords
        let rule: Text = Text(verbatim: T("todo.avoid")).font(lead)
        return VStack(alignment: .leading, spacing: isSmall ? 8 : 12) {
            HStack(alignment: .firstTextBaseline, spacing: 9) {
                // Nennt der Grund das Risiko, entfällt die Zeile darüber, und ihr Zeichen steht hier.
                if words.namesRisk {
                    Image(systemName: verdict.symbol).font(Pass.body(20)).foregroundStyle(verdict.color).accessibilityHidden(true)
                }
                named(words.reason).font(plain()).foregroundStyle(Pass.ink)
            }
            VStack(alignment: .leading, spacing: 2) {
                rule.foregroundStyle(Pass.ink)
                if !words.safer.isEmpty { Text(words.safer).font(plain()).foregroundStyle(Pass.ink) }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Neue Gestaltung: Vor dem Grund steht, um welche Zutat es geht. Sagt der Grund etwas über die Liste statt über eine Zutat, bleibt er allein.
    private func named(_ why: String) -> Text {
        let isAboutList: Bool = [T("result.cut"), T("result.incomplete"), SafetyRules.unknownLabelReason(analysis) ?? ""].contains(why)
        let names: String = isBold && !isAboutList ? ResultCalm.affected(analysis, verdict: verdict, answers: answers, reason: why) : ""
        guard !names.isEmpty, !why.isEmpty else { return Text(verbatim: names + why) }
        return Text(verbatim: names + ": ").fontWeight(.semibold) + Text(verbatim: why)
    }

    /// Das Zeichen des Urteils und daneben in derselben Farbe das Risiko beim Namen, direkt unter der Überschrift.
    @ViewBuilder
    private var riskLine: some View {
        if verdict != .ok, !(tellsAvoid && avoidWords.namesRisk) {
            let name: String = riskTitle
            HStack(alignment: .firstTextBaseline, spacing: 9) {
                Image(systemName: verdict.symbol).font(Pass.body(20)).accessibilityHidden(true)
                Text(name).font(Pass.capped(17, bold: true, upTo: .accessibilityExtraLarge)).fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(verdict.color)
            .accessibilityElement(children: .combine)
        }
    }

    @ViewBuilder
    private var explanation: some View {
        if let open {
            Text(ResultHeadline.line(name: open.item.name, question: open.text))
                .font(questionFont).foregroundStyle(Pass.ink)
                .fixedSize(horizontal: false, vertical: true)
            if editable {
                if isWide, !doesNotKnow { answerRow(open) } else { mainAnswers(open) }
                if doesNotKnow {
                    Text(T("todo.ask")).font(isWide ? plain(bold: true) : Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } else if !isWide {
                    if isBold { unsureButton(open).buttonStyle(PassOutlineStyle()) } else { unsureButton(open).buttonStyle(PassLinkStyle()) }
                }
            }
        } else if tellsAvoid {
            avoidExplanation
        } else if tellsCooked {
            cookedCheck
        } else {
            if checksFirst { checks }
            if let leadTodo {
                Text(T(leadTodo)).font(lead).foregroundStyle(Pass.ink).fixedSize(horizontal: false, vertical: true)
            }
            HStack(alignment: .firstTextBaseline, spacing: 9) {
                if verdict == .ok, !isBold {
                    Image(systemName: verdict.symbol).font(Pass.body(20)).foregroundStyle(verdict.color).accessibilityHidden(true)
                }
                // Der Befund steht ohne Haken und leiser unter der Anweisung, an der das Urteil hängt.
                named(reason).font(isWide ? plain() : Pass.body(verdict == .ok && !isBold ? 15 : 16)).foregroundStyle(checksFirst ? Pass.mute : Pass.ink).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func unsureButton(_ question: FoodQuestion) -> some View {
        Button(T("answer.unsure")) {
            Haptics.tick()
            unknownKey = question.key
        }
    }

    /// Unten im Kopf liegt der Teller: im Bauch, wenn alles passt, sonst außen an der Rundung. Dieselbe Sprache wie auf „Essen“.
    private let plateRow: CGFloat = 186

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                headline
                riskLine
                explanation
            }
            .padding(.leading, 172).padding(.trailing, Pass.side)
            .padding(.top, topInset)
            PlatePhoto(image: photo, size: verdict == .ok ? 156 : 170, ring: 4)
                .padding(.leading, 24).padding(.trailing, 16)
                .frame(maxWidth: .infinity, alignment: verdict == .ok ? .leading : .trailing)
                .frame(height: plateRow)
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            GeometryReader { box in
                // Die Rundung ist so hoch wie die Tellerreihe, sonst ragt der Bauch hinter die Antwortknöpfe.
                BellyLine(girth: 0.53, apexY: box.size.height - plateRow / 2 - 4, unit: (plateRow / 2 + 4) * 0.03, unitX: 4.12)
                    .fill(Pass.belly)
            }
            .clipped()
            .accessibilityHidden(true)
        }
    }

    private var largeHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            headline
            riskLine
            explanation
            if !isBold { PlatePhoto(image: photo, size: 150) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Pass.side)
        .padding(.top, topInset)
    }

    private var reason: String {
        if verdict == .ok, isBold { return okReason }
        if verdict == .ok { return answers.isEmpty ? T("result.ok.sub") : T("result.ok.answered") }
        if verdict == .caution, analysis.isListCut, open == nil { return T("result.cut") }
        // Nichts Einzelnes mehr offen, aber die Liste war nicht ganz zu lesen: das sagen, statt den alten Grund zu wiederholen.
        if verdict == .caution, analysis.isListIncomplete, ResultHeadline.yellowItem(analysis, answers: answers) == nil { return T("result.incomplete") }
        if isUnlisted, ResultHeadline.yellowItem(analysis, answers: answers) == nil, let label = SafetyRules.unknownLabelReason(analysis) { return label }
        let why = SafetyRules.reason(analysis, verdict: verdict, answers: answers)
        return analysis.containsAlcohol ? "\(T("result.alcohol")). \(why)" : why
    }

    /// Neue Gestaltung: nur der Befund. Was ein Foto nicht zeigt, steht gleich darüber als eigener Schritt und im Hinweis.
    private var okReason: String { T(answers.isEmpty ? "result.ok.found" : "result.ok.found.answered") }

    // MARK: Antworten

    /// Die eine Frage, die das Urteil entscheidet: zwei gefüllte Knöpfe.
    private func mainAnswers(_ question: FoodQuestion) -> some View {
        // Auch in der größten Schrift nebeneinander: So stehen Frage und Antworten zusammen im ersten Bild.
        HStack(spacing: 9) {
            Button(T("answer.yes")) { set(question.key, true) }
            Button(T("answer.no")) { set(question.key, false) }
        }
        .buttonStyle(PassButtonStyle(height: isBold && isSmall ? 48 : 52))
        .padding(.top, 4)
    }

    /// Neue Gestaltung: drei gleich aussehende Antworten auf eine Frage in einer Zeile; gefüllt wirkten „Ja“ und „Nein“ wie schon gewählt. Passen sie nicht ganz nebeneinander, steht „Weiß ich nicht“ darunter.
    private func answerRow(_ question: FoodQuestion) -> some View {
        let height: CGFloat = isSmall ? 48 : 52
        let size: CGFloat = TextMass.scaled(17, .headline)
        let word: CGFloat = max(TextMass.width(T("answer.yes"), size), TextMass.width(T("answer.no"), size))
        let short: CGFloat = ceil(word * 1.06) + 36
        let unsure: CGFloat = ceil(TextMass.width(T("answer.unsure"), TextMass.scaled(16)) * 1.06) + 28
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 9) {
                Button(T("answer.yes")) { set(question.key, true) }.buttonStyle(PassOutlineStyle(height: height)).frame(minWidth: short)
                Button(T("answer.no")) { set(question.key, false) }.buttonStyle(PassOutlineStyle(height: height)).frame(minWidth: short)
                unsureButton(question).buttonStyle(PassOutlineStyle(height: height)).frame(width: unsure)
            }
            .padding(.top, 4)
            VStack(spacing: 9) {
                HStack(spacing: 9) {
                    Button(T("answer.yes")) { set(question.key, true) }
                    Button(T("answer.no")) { set(question.key, false) }
                }
                .padding(.top, 4)
                unsureButton(question)
            }
            .buttonStyle(PassOutlineStyle(height: height))
        }
    }

    private func answerButtons(_ question: FoodQuestion) -> some View {
        HStack(spacing: 10) {
            answerButton(T("answer.yes"), selected: answers[question.key] == true) { set(question.key, true) }
            answerButton(T("answer.no"), selected: answers[question.key] == false) { set(question.key, false) }
        }
    }

    private func answerButton(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Pass.body(16, bold: true))
                .foregroundStyle(selected ? Pass.onButton : Pass.ink)
                .padding(.horizontal, 12)
                .frame(minWidth: 84, minHeight: 44)
                .background(selected ? Pass.button : Pass.field, in: PassPill())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func set(_ key: String, _ value: Bool) {
        Haptics.tick()
        withAnimation(.snappy) {
            if answers[key] == value { answers[key] = nil } else { answers[key] = value }
        }
    }

    // MARK: Zutaten

    private var itemList: some View {
        VStack(alignment: .leading, spacing: 8) {
            title(T(isMenu ? "result.menu.title" : "result.items.title"))
            PassGroup {
                if foldsSettled {
                    rows(pending)
                    PassRule()
                    settledToggle
                    if showsFitting {
                        PassRule()
                        rows(settled)
                    }
                } else {
                    rows(items)
                }
                if !raisesWash { washHint }
            }
        }
    }

    /// Neue Gestaltung: die Liste in zwei Teilen, damit Überschrift und erste Zutat als Ganzes sichtbar sind oder als Ganzes darunter beginnen.
    private var itemStart: some View {
        VStack(alignment: .leading, spacing: 8) {
            itemTitle
            PassGroup { rows(Array(listed.prefix(1))) }
        }
    }

    /// Die Überschrift und rechts der Weg, die Erkennung zu berichtigen: So ist er auch auf kleinen iPhones ohne Rollen zu sehen.
    @ViewBuilder
    private var itemTitle: some View {
        let words: String = T(isMenu ? "result.menu.title" : "result.items.title")
        if let onCorrect {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    title(words).lineLimit(1).fixedSize()
                    Spacer(minLength: 0)
                    correctLink(onCorrect).fixedSize()
                }
                VStack(alignment: .leading, spacing: 6) {
                    title(words)
                    correctLink(onCorrect)
                }
            }
        } else {
            title(words)
        }
    }

    private func correctLink(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(T("result.correct.short")).font(plain()).underline().foregroundStyle(Pass.ink)
                // Tippfläche 44 Punkte hoch, ohne dass die Zeile wächst.
                .contentShape(Rectangle().inset(by: -13))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("result.correct"))
        .accessibilityIdentifier("result.correct")
    }

    /// Jede Zeile ist ein eigener Block von `WholeBlocks`: Keine wird vom Knopf durchgeschnitten.
    @ViewBuilder
    private var itemRest: some View {
        ruledRows(Array(listed.dropFirst()))
        if foldsSettled {
            VStack(spacing: 0) {
                PassRule()
                settledToggle
            }
            if showsFitting { ruledRows(settled) }
        }
        if !raisesWash { washHint }
    }

    private func ruledRows(_ list: [FoodItem]) -> some View {
        ForEach(Array(list.enumerated()), id: \.offset) { _, item in
            VStack(alignment: .leading, spacing: 0) {
                PassRule()
                itemRow(item).padding(.vertical, 14)
            }
        }
    }

    /// Zeilen, die ohne Aufklappen zu sehen sind.
    private var listed: [FoodItem] { foldsSettled ? pending : items }

    private func rows(_ list: [FoodItem]) -> some View {
        ForEach(Array(list.enumerated()), id: \.offset) { index, item in
            if index > 0 { PassRule() }
            itemRow(item).padding(.vertical, 14)
        }
    }

    /// Eine Zeile sagt, wie viel passt; die Zutaten stehen einen Tipp tiefer.
    private var settledToggle: some View {
        // Auf einer Speisekarte sind es Gerichte, keine Zutaten.
        let title: String = isMenu ? "\(Verdict.ok.title): \(settled.count)" : T("result.fit", settled.count)
        let names: String = settled.map(\.name).joined(separator: ", ")
        return Button {
            Haptics.tick()
            showsFitting.toggle()
        } label: {
            HStack(alignment: .center, spacing: 12) {
                VerdictDot(verdict: .ok, size: 18, needsCheck: settled.contains { needsCheck($0) }).accessibilityHidden(true)
                Text(title).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Image(systemName: showsFitting ? "chevron.up" : "chevron.down").font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Pass.mute).accessibilityHidden(true)
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // VoiceOver liest die Namen gleich mit vor.
        .accessibilityValue(showsFitting ? "" : names)
    }

    private var needsWash: Bool { fitting.contains { Produce.isEatenRaw($0.name) } }
    /// Neue Gestaltung: „Rohes gut waschen“ steht schon beim Rat. Bei „Lieber nicht“ bleibt es bei den Zutaten, sonst klänge es, als helfe Waschen.
    private var raisesWash: Bool { isBold && verdict != .avoid && needsWash }

    /// Der Hinweis zum Waschen bleibt immer sichtbar, auch wenn die Zutaten eingeklappt sind.
    @ViewBuilder
    private var washHint: some View {
        if needsWash, isWide {
            // Eine eigene Zeile wie die Zutaten, mit Zeichen: gilt für alles Rohe auf dem Teller.
            VStack(alignment: .leading, spacing: 0) {
                PassRule()
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Image(systemName: "drop").font(.system(size: 18, weight: .semibold)).foregroundStyle(Pass.ink)
                        .frame(width: 22).accessibilityHidden(true)
                    Text(T("result.wash")).font(rowFont()).foregroundStyle(Pass.ink).fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 14)
            }
        } else if needsWash {
            Text(T("result.wash")).font(rowFont()).foregroundStyle(Pass.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 34).padding(.bottom, 12)
        }
    }

    /// Neue Gestaltung: Hängt das „Passt“ einer Zutat an etwas, das noch zu prüfen ist, hat sie dasselbe Zeichen wie der Titel, keinen grünen Haken.
    private func needsCheck(_ item: FoodItem) -> Bool {
        guard isBold, SafetyRules.itemVerdict(item, answers: answers) == .ok else { return false }
        return verdict == .ok || FittingCondition.isNamed(in: SafetyRules.reason(item, level: .ok, answers: answers))
    }

    /// Ein einziges Gericht, und sein Grund sagt nur noch einmal „ganz durchgegart“: Das steht schon im Titel. Jeder weitere Hinweis bleibt.
    private func isCookedOnly(_ why: String) -> Bool { tellsCooked && analysis.items.count == 1 && FittingCondition.isOnlyCooked(why) }

    /// Quelle einer Zutat. Der Vermerk zur nächsten Prüfung der Tabelle steht in der neuen Gestaltung nur bei den ganzen Quellen und hinter „Mehr“.
    private func sourceLine(_ entry: LexiconEntry?, isUnlisted: Bool) -> String {
        guard let entry else { return T(isUnlisted ? "ask.risk" : "result.from.ai") }
        return isBold ? T("result.source", entry.sourceShort) : T("result.from.table", entry.sourceText)
    }

    private func itemRow(_ item: FoodItem) -> some View {
        let level = SafetyRules.itemVerdict(item, answers: answers)
        // Die oberste offene Frage steht schon im Kopf.
        let questions = SafetyRules.shownQuestions(item, answers: answers).filter { $0.key != open?.key }
        let table = SafetyRules.fromTable(item)
        let why = SafetyRules.reason(item, level: level, answers: answers)
        let isUnlisted = level == .caution && SafetyRules.isOnlyUnlisted(item, answers: answers)
        return HStack(alignment: .top, spacing: 12) {
            VerdictDot(verdict: level, size: 18, needsCheck: needsCheck(item))
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name).font(isWide ? plain(bold: true) : Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
                if isUnlisted {
                    Text(T("ask.title")).font(rowFont()).foregroundStyle(level.color)
                } else if level != .ok, !(tellsAvoid && isToldAbove(item)), let risk = RiskName.text(item.risk) {
                    Text(risk).font(rowFont()).foregroundStyle(level.color)
                }
                if !why.isEmpty, !(isToldAbove(item) && open == nil && reason.contains(why)), !isCookedOnly(why) { Text(why).font(rowFont()).foregroundStyle(Pass.ink) }
                if isUnlisted, item.name == selfCheckName { selfCheck }
                if !item.saferOption.isEmpty, !isToldAbove(item) {
                    Text(isMenu ? T("result.menu.ask", item.saferOption) : item.saferOption)
                        .font(rowFont()).foregroundStyle(Pass.mute)
                }
                ForEach(questions, id: \.key) { question in questionRow(question) }
                Text(sourceLine(table, isUnlisted: isUnlisted)).font(isWide ? rowFont() : Pass.caption).foregroundStyle(Pass.mute)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var selfCheckName: String? { SafetyRules.selfCheckItem(analysis, answers: answers)?.name }

    /// Bei „Nicht sicher“ immer dieselbe kurze Liste zum Selbstprüfen; antippen zeigt die Erklärungen der Tabelle.
    private var selfCheck: some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(SafetyRules.selfCheck) { entry in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.name).font(rowFont(bold: true)).foregroundStyle(Pass.ink)
                        Text(entry.detail).font(rowFont()).foregroundStyle(Pass.ink)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 6)
        } label: {
            Text(T("ask.check")).font(rowFont(bold: true)).foregroundStyle(Pass.ink)
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
        }
        .tint(Pass.ink)
    }

    @ViewBuilder
    private func questionRow(_ question: FoodQuestion) -> some View {
        Text(question.text).font(rowFont(bold: true)).foregroundStyle(Pass.ink).padding(.top, 4)
        if editable {
            answerButtons(question)
        } else if let answer = answers[question.key] {
            Text(answer ? T("answer.was.yes") : T("answer.was.no")).font(isWide ? rowFont() : Pass.caption).foregroundStyle(Pass.mute)
        }
    }

    // MARK: Weitere Abschnitte

    private func title(_ text: String) -> some View {
        Text(text).font(isWide ? plain(bold: true) : Pass.head(17, relativeTo: .headline)).foregroundStyle(Pass.ink).accessibilityAddTraits(.isHeader)
    }

    private func lines(_ heading: String, _ lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            title(heading)
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                Text(line).font(isWide ? plain() : Pass.body(16)).foregroundStyle(Pass.ink).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var labelText: some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 6) {
                Text(analysis.labelText).font(rowFont()).textSelection(.enabled)
                Text(T("result.label.hint")).font(Pass.caption).foregroundStyle(Pass.mute)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 8)
        } label: {
            title(T("result.label.title"))
        }
        .tint(Pass.ink)
    }
}
