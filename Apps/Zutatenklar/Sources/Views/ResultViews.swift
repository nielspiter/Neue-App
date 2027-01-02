import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Nach dem Foto: legt die Prüfung im Verlauf an und zeigt das Ergebnis.
struct ScanResultScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let image: UIImage
    let reading: LabelReading
    let isDemo: Bool
    /// Angefangene Prüfung, deren Rest gerade fotografiert wurde.
    var continuing: Check? = nil
    let onRetake: () -> Void
    /// Rest der Liste zu dieser Prüfung fotografieren.
    let onRest: (Check) -> Void
    let onDone: () -> Void

    @State private var check: Check?
    /// Schon angelegt, das Foto wird noch durchsucht.
    @State private var isSaved = false
    /// Dasselbe Produkt wurde schon einmal geprüft (am Namen erkannt).
    @State private var previous: Check?
    @State private var saveFailed = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    var body: some View {
        NavigationStack {
            Group {
                if !reading.isUsable, LookVariant.shown(lookRaw) == .bold {
                    NoIngredientListView(image: image, tip: reading.photoTip, isRest: continuing != nil, onRetake: onRetake)
                        .shotScreen("keine-liste-neu", layer: .cover)
                } else if !reading.isUsable {
                    EmptyStateView(systemImage: "text.magnifyingglass", title: T("result.none.title"),
                                   message: reading.photoTip.isEmpty ? T("result.none.body") : reading.photoTip,
                                   actionTitle: T("result.none.retake"), action: onRetake)
                        .shotScreen("keine-liste", layer: .cover)
                } else if let check {
                    CheckResultContent(check: check, isDemo: isDemo, onNext: onRetake, onRest: isDemo ? nil : { onRest(check) }, previous: previous)
                } else {
                    ProgressView()
                }
            }
            .background(ZKStyle.page.ignoresSafeArea())
            .toolbar {
                ZKBarItem(placement: .topBarLeading) {
                    Button(action: onDone) { ZKRoundLabel(symbol: "xmark") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("common.close"))
                }
            }
            .toolbarBackground(ZKStyle.page, for: .navigationBar)
        }
        .onAppear(perform: save)
        .alert(T("save.failed"), isPresented: $saveFailed) {
            Button(T("common.done"), role: .cancel) {}
        } message: {
            Text(T("save.failed.d"))
        }
    }

    private func persist() {
        do { try context.save() } catch { saveFailed = true }
    }

    private func save() {
        guard check == nil, !isSaved, reading.isUsable else { return }
        isSaved = true
        // Beispiel statt Auswertung: nur zeigen. Es ist nicht das Produkt der Person und gehört nicht in den Verlauf.
        if isDemo {
            check = Check(reading: reading, photo: nil)
            return
        }
        if let continuing {
            // Der Rest gehört zur angefangenen Prüfung: anhängen statt eine zweite anzulegen.
            continuing.reading = (continuing.reading ?? LabelReading.empty).appending(reading)
            if continuing.productName.isEmpty { continuing.productName = reading.product.name }
            if continuing.brand.isEmpty { continuing.brand = reading.product.brand }
            persist()
            check = continuing
            return
        }
        let new = Check(reading: reading, photo: ImagePrep.thumbnailJPEG(image) ?? image.jpegData(compressionQuality: 0.6))
        previous = Self.earlier(than: new, in: context)
        // Schon einmal zugeordnet: Die Art desselben Produkts gilt weiter und lässt sich ändern.
        new.kindRaw = previous?.kindRaw
        // Das große Foto braucht nur die neue Gestaltung; im App Store wird es darum nicht gespeichert.
        if LookVariant.isTestBuild { new.labelPhoto = ImagePrep.uploadJPEG(image, fine: true) }
        context.insert(new)
        persist()
        show(new)
        Achievements.evaluate(context: context, badges: badges)
        core.notePositiveMoment()
        ScanSpeech.say(ScanSpeech.result(new, profile: DietProfile.load()))
    }

    /// Neue Gestaltung: erst die Zutaten im Foto suchen, damit die Seite nicht umspringt. Länger als 2,5 Sekunden wartet niemand.
    private func show(_ new: Check) {
        guard LookVariant.shown(lookRaw) == .bold, let data = new.labelPhoto else {
            check = new
            return
        }
        Task { @MainActor in
            let words = await LabelReader.read(data)
            guard !new.isGone else { return }
            new.labelWords = words
            persist()
            if check == nil { check = new }
        }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            if check == nil, !new.isGone { check = new }
        }
    }

    /// Schon geprüft? Gleicher Name (und Marke, wenn gelesen), ohne Groß-/Kleinschreibung und Akzente.
    static func earlier(than new: Check, in context: ModelContext) -> Check? {
        let name = Lexicon.fold(new.productName)
        guard !name.isEmpty else { return nil }
        let brand = Lexicon.fold(new.brand)
        let all = (try? context.fetch(FetchDescriptor<Check>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
        return all.first { old in
            old !== new && Lexicon.fold(old.productName) == name && (brand.isEmpty || old.brand.isEmpty || Lexicon.fold(old.brand) == brand)
        }
    }

    /// Angaben aus einer früheren Prüfung (z. B. Antwort des Herstellers), die zu Zutaten der neuen Liste gehören und dort
    /// noch fehlen. Sie werden nie still übernommen, denn Rezepturen ändern sich.
    static func reusable(from old: Check?, for check: Check) -> [String: Override] {
        guard let old, let reading = check.reading else { return [:] }
        let keys = Set(reading.ingredients.map(Rules.key))
        let own = check.overrides
        return old.overrides.filter { keys.contains($0.key) && own[$0.key] == nil }
    }
}

/// Aus dem Verlauf oder vom Start geöffnet.
struct CheckDetailView: View {
    let check: Check
    var onScan: (() -> Void)?
    var onRest: ((Check) -> Void)?
    /// Gleich die Antwort des Herstellers zu dieser Zutat eintragen (`IngredientResult.index`).
    var answering: Int?

    var body: some View {
        CheckResultContent(check: check, isDemo: false, onNext: onScan, onRest: onRest.map { action in { action(check) } }, answering: answering)
            .background(ZKStyle.page.ignoresSafeArea())
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(ZKStyle.page, for: .navigationBar)
    }
}

/// Das Ergebnis: oben das Urteil als großes Wort im Strich, je auffälliger Zutat eine kurze Zeile, darunter die gelesene Zutatenliste, in der
/// Auffälliges angestrichen ist. Tippen auf eine Zutat klappt ihre Erklärung auf.
struct CheckResultContent: View {
    @Environment(\.modelContext) private var context
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Environment(\.photographSeal) private var photographSeal
    @Bindable var check: Check
    let isDemo: Bool
    /// Nächstes Produkt fotografieren.
    let onNext: (() -> Void)?
    /// Rest der Liste fotografieren.
    let onRest: (() -> Void)?
    var previous: Check? = nil
    var answering: Int? = nil

    @State private var selected: Int?
    /// Neue Gestaltung: In der Textliste ist unabhängig von den Zeilen oben etwas aufgeklappt.
    @State private var listSelected: Int?
    /// Neue Gestaltung: das eigene Foto und seine Wörter.
    @State private var labelImage: UIImage?
    @State private var labelWords: [LabelWord] = []
    /// Neue Gestaltung: die ganze Liste als Text; `nil` = noch nicht angetippt.
    @State private var showsList: Bool?
    /// Neue Gestaltung mit Foto: zählt, wie oft „Ganzer Text“ angetippt wurde, damit die Seite jedes Mal dorthin rollt.
    @State private var listJumps = 0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var editing: IngredientResult?
    @State private var questioning: IngredientResult?
    /// Erst wenn das offene Blatt zu ist, darf das nächste aufgehen.
    @State private var editAfterClosing: IngredientResult?
    @State private var correctAfterClosing = false
    @State private var editText = false
    @State private var asking = false
    @State private var reporting = false
    @State private var showRaw = false
    /// Neue Gestaltung: Art, Text berichtigen, ganzer Text, Fehler melden und Stand der Tabelle sind aufgeklappt.
    @State private var showsDetails = false
    @State private var lexiconEntry: LexiconEntry?
    @State private var showProfile = false
    @State private var saveFailed = false
    /// Zutaten, deren eigene Angabe nach einer Berichtigung nicht mehr gilt.
    @State private var lostOverrides: [String] = []
    @State private var card: Image?
    @State private var answered = false

    /// Schon einmal eine Zutat aufgeklappt: Der Hinweis zum Tippen entfällt dann.
    nonisolated static let tapKey = "zutatenklar.tapSeen"
    @AppStorage(CheckResultContent.tapKey) private var tapSeen = false

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }
    private var reading: LabelReading { check.reading ?? LabelReading.empty }
    private var big: Bool { typeSize.isAccessibilitySize }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        let reading = self.reading
        let profile = self.profile
        let results = Rules.results(for: reading, overrides: check.overrides, profile: profile)
        let products = profile.diets.map { Rules.product($0, results: results, reading: reading) }
        let status = Rules.status(reading, overrides: check.overrides, profile: profile)
        let scene = labelScene(results, status: status)
        let strips = scene == nil ? labelStrips(results) : [:]
        page(reading: reading, profile: profile, results: results, products: products, status: status, strips: strips, scene: scene)
        .task(id: lookRaw) { await loadLabelPhoto() }
        // Bild zum Teilen neu zeichnen, wenn sich Profil, eigene Angaben oder der gelesene Text ändern.
        .task(id: cardKey) { card = ShareCard.render(check, profile: profile, theme: theme) }
        .task {
            // „Antwort eintragen“ auf Start: gleich das Blatt zu dieser Zutat, sobald die Seite steht.
            guard let answering, !answered else { return }
            answered = true
            try? await Task.sleep(nanoseconds: 600_000_000)
            editing = results.first { $0.index == answering }
        }
        .shotScreen(shotName(isPhoto: scene != nil || !strips.isEmpty), layer: .cover)
        .onAppear {
            showStoredLabelPhoto()
            // Nur für Bildschirmfotos (`-shotExpand YES`): die erste auffällige Zutat aufgeklappt.
            if UserDefaults.standard.bool(forKey: "shotExpand") { selected = results.first { $0.worst != .fits }?.index }
            // `-shotAsk YES`: die fertigen Fragen an den Hersteller.
            if UserDefaults.standard.bool(forKey: "shotAsk") { asking = true }
        }
        .sheet(item: $questioning, onDismiss: openPending) { item in
            AskIngredientSheet(result: item, reading: reading, onKnowMore: { editAfterClosing = item })
        }
        .sheet(item: $editing) { item in
            OverrideSheet(result: item, current: check.overrides[Rules.key(item.ingredient)]) { override in
                apply(override, to: item)
            }
        }
        .sheet(isPresented: $editText) {
            EditTextSheet(reading: reading, name: check.productName, brand: check.brand) { updated, name, brand in
                selected = nil
                listSelected = nil
                let carried = OverrideCarry.apply(check.overrides, from: reading, to: updated)
                if carried.overrides != check.overrides { check.overrides = carried.overrides }
                lostOverrides = carried.lost
                check.reading = updated
                check.productName = name
                check.brand = brand
                persist()
            }
        }
        .sheet(isPresented: $asking) {
            AskMakerSheet(check: check, results: results)
        }
        .sheet(isPresented: $reporting, onDismiss: openPending) {
            ReportSheet(check: check, results: results, onCorrect: { correctAfterClosing = true })
        }
        .sheet(item: $lexiconEntry) { entry in
            NavigationStack {
                LexiconDetailView(entry: entry)
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { lexiconEntry = nil } } }
            }
        }
        .sheet(isPresented: $showProfile) {
            // Das Profil in einem eigenen Blatt: wirkt sofort auf dieses Ergebnis, ohne den Ablauf zu verlassen.
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button(T("common.close")) { showProfile = false }
                        .frame(minWidth: 44, minHeight: 44)
                        .padding(.horizontal, 12)
                }
                ProfileScreen()
            }
            .background(ZKStyle.paper.ignoresSafeArea())
        }
        .alert(T("save.failed"), isPresented: $saveFailed) {
            Button(T("common.done"), role: .cancel) {}
        } message: {
            Text(T("save.failed.d"))
        }
        .alert(T("edit.lost"), isPresented: showsLost) {
            Button(T("common.done"), role: .cancel) {}
        } message: {
            Text(T("edit.lost.d", lostOverrides.joined(separator: ", ")))
        }
    }

    /// Nur, wo auch „Rest fotografieren“ geht (nicht am Beispiel).
    private func sealAction(_ reading: LabelReading) -> (() -> Void)? {
        guard onRest != nil, !isDemo, RestPhoto.offersSeal(reading), let photographSeal else { return nil }
        return { photographSeal(check) }
    }

    /// Die Seite ohne Blätter und Hinweisfenster. Getrennt vom Rest, damit der Übersetzer keine überlange Kette prüfen muss.
    private func page(reading: LabelReading, profile: DietProfile, results: [IngredientResult], products: [ProductResult], status: CheckStatus,
                      strips: [Int: LabelStrip], scene: LabelScene?) -> some View {
        let answer = answerItem(results, status: status)
        var onAnswer: (() -> Void)?
        if let answer { onAnswer = { editing = answer } }
        let canAsk: Bool = !isDemo && !MakerQuestion.uniqueQuestions(results).isEmpty
        // Neue Gestaltung: Ist „Hersteller fragen“ der Hauptknopf, steht die Kamera oben im Menü.
        let isCameraOnTop: Bool = isBold && status == .unclear && canAsk && onNext != nil
        let bar = ResultBar(status: status, canAsk: canAsk,
                            onAsk: { asking = true }, onNext: isCameraOnTop ? nil : onNext, onRest: reading.readable == .full ? nil : onRest,
                            onSeal: sealAction(reading), onAnswer: onAnswer,
                            answerTitle: isBold ? T("bold.answer") : T("shelf.waiting.enter"))
        return Group {
            if isBold, let scene, let labelImage {
                photoPage(reading: reading, profile: profile, results: results, products: products, status: status, scene: scene, image: labelImage)
            } else if isBold {
                boldPage(reading: reading, profile: profile, results: results, products: products, status: status, strips: strips, bar: bar)
            } else {
                listPage(reading: reading, profile: profile, results: results, products: products, status: status, bar: bar)
            }
        }
        .tint(ZKStyle.ink)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !big {
                VStack(spacing: 0) {
                    bar.padding(.bottom, scene == nil ? 8 : 0)
                    if scene != nil { fullTextButton(results.count) }
                }
                .padding(.horizontal, ZKStyle.margin).padding(.top, 10).background { ZKStyle.page.padding(.bottom, -40) }.fadesAbove()
            }
        }
        .toolbar {
            ZKBarItem(placement: .topBarTrailing) {
                if isBold {
                    moreMenu(onNext: isCameraOnTop ? onNext : nil)
                } else {
                    HStack(spacing: 8) {
                        shareMenu
                        if !isDemo { keepButton }
                    }
                }
            }
        }
    }

    /// Bisherige Seite.
    private func listPage(reading: LabelReading, profile: DietProfile, results: [IngredientResult], products: [ProductResult],
                          status: CheckStatus, bar: ResultBar) -> some View {
        GeometryReader { geo in
            ScrollView {
                // „Hersteller fragen“ unter der Liste steht nie halb über den festen Knöpfen, sondern beginnt dann erst darunter.
                WholeBlocks(viewport: big ? .infinity : max(geo.size.height - Self.listTop - Self.foldGap, 0)) {
                    listHead(reading: reading, profile: profile, results: results, products: products, status: status, bar: bar)
                    if check.waitsForAnswer { askedNote(results, status: status).padding(.top, 20) }
                    VStack(alignment: .leading, spacing: 0) {
                        remarks(reading: reading, products: products).padding(.top, 20)
                        if status != .conflicts, !isDemo { KindRow(check: check, onChange: persist).padding(.top, 16) }
                        footer(reading: reading).padding(.top, 24)
                    }
                    .layoutValue(key: WholeBlocks.Free.self, value: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, ZKStyle.margin)
                .padding(.top, Self.listTop)
                .padding(.bottom, 28)
            }
        }
    }

    private static let listTop: CGFloat = 12
    /// Luft zwischen dem letzten ganzen Block und den festen Knöpfen.
    private static let foldGap: CGFloat = 8
    /// Darunter (iPhone SE) rückt die neue Seite enger zusammen.
    private static let tightViewport: CGFloat = 560

    /// Urteil und Zutatenliste.
    private func listHead(reading: LabelReading, profile: DietProfile, results: [IngredientResult], products: [ProductResult],
                          status: CheckStatus, bar: ResultBar) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if isDemo { demoNote.padding(.bottom, 16) }
            ResultVerdict(check: check, reading: reading, results: results, products: products, status: status, profile: profile,
                          showsTapHint: !tapSeen && !big, onConfirm: confirmComplete,
                          onAdd: { change(reading.adding($0)) }, onIgnore: { change(reading.ignoring($0)) },
                          onRestore: { change(reading.restoring($0)) })
            // Größte Schrift: Die Knöpfe laufen mit, statt den halben Bildschirm zu verdecken.
            if big {
                bar.padding(.top, 20)
                if !tapSeen, results.contains(where: { $0.worst != .fits }) {
                    Text(T("result.tap")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
                }
            }
            if let previous { previousLine(previous).padding(.top, 14) }
            // Bei „passt nicht“ gleich unter dem Urteil: Art wählen und Ersatz aus dem eigenen Verlauf.
            if status == .conflicts, !isDemo {
                KindRow(check: check, onChange: persist).padding(.top, 14)
                SubstituteList(check: check, profile: profile)
            }
            MarkedText(words: MarkedWord.split(results), fades: reading.readable != .full,
                       selected: selected, onTap: toggle) { index in
                if let item = results.first(where: { $0.index == index }) { explanation(item, profile: profile) }
            }
            .padding(.top, 16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Neue Gestaltung

    /// Urteil, je auffälliger Zutat ihre Zeile von der Packung mit dem Grund, Schutzhinweis, darunter die ganze Liste als Text.
    private func boldPage(reading: LabelReading, profile: DietProfile, results: [IngredientResult], products: [ProductResult],
                          status: CheckStatus, strips: [Int: LabelStrip], bar: ResultBar) -> some View {
        GeometryReader { geo in
            let isTight: Bool = geo.size.height < Self.tightViewport
            let inset: CGFloat = isTight ? 10 : 20
            let viewport: CGFloat = big ? .infinity : max(geo.size.height - inset - Self.foldGap, 0)
            ScrollViewReader { scroller in
                ScrollView {
                    ResultStack(viewport: viewport, isBoxFirst: big) {
                        boldHead(reading: reading, profile: profile, results: results, status: status, isTight: isTight)
                        if big {
                            boldSubhead(reading: reading, profile: profile, status: status, isTight: isTight)
                            bar.padding(.top, 16)
                        }
                        boldCauses(reading: reading, profile: profile, results: results, products: products, status: status, strips: strips,
                                   isTight: isTight)
                        // Größte Schrift: Oben steht nur „Nicht für Allergien“, sonst rückten die Zutaten zu weit weg.
                        AllergyBox(reading: reading, isTight: isTight, isShort: !big, hasVerdictNote: !big)
                            .padding(.top, isTight ? 12 : 20).resultRole(.box)
                        boldRest(reading: reading, profile: profile, results: results, products: products, status: status)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, ZKStyle.margin)
                    .padding(.top, inset)
                    .padding(.bottom, 28)
                }
                .onChange(of: showsDetails) { _, isOpen in
                    if isOpen { roll(scroller, to: Self.detailsID) }
                }
            }
        }
        .resultCard()
        .resultBand()
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    // MARK: Neue Gestaltung mit dem eigenen Foto

    /// Das Foto groß oben, jede auffällige Zutat darin angestrichen; darunter die Karte, die für sich rollt. So bleibt die Stelle im Foto
    /// sichtbar, während man ihre Erklärung liest.
    private func photoPage(reading: LabelReading, profile: DietProfile, results: [IngredientResult], products: [ProductResult],
                           status: CheckStatus, scene: LabelScene, image: UIImage) -> some View {
        let causes = ResultWording.causeItems(results, namesDiets: profile.diets.count > 1)
        let isNoteFirst: Bool = PhotoRoom.showsNoteFirst(causes: causes.count, hasTraces: !reading.mayContain.isEmpty, isWaiting: check.waitsForAnswer)
        let verdicts: [Int: Verdict] = Dictionary(results.map { ($0.index, $0.worst) }, uniquingKeysWith: { first, _ in first })
        let names: String = causes.map(\.item.displayName).joined(separator: ", ")
        return GeometryReader { outer in
            PhotoCardLayout(bar: outer.safeAreaInsets.top) {
                LabelHero(image: image, scene: scene, verdicts: verdicts, selected: selected, bar: outer.safeAreaInsets.top, names: names)
                photoCard(reading: reading, profile: profile, results: results, products: products, status: status, causes: causes,
                          isNoteFirst: isNoteFirst)
                    .resultCard()
                photoCopy(reading: reading, profile: profile, results: results, products: products, status: status, causes: causes)
                if isNoteFirst {
                    verdictNote(isContinued: true).padding(.horizontal, ZKStyle.margin).hidden().accessibilityHidden(true)
                }
            }
            .ignoresSafeArea(.container, edges: .top)
        }
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    private static let photoInset: CGFloat = 16

    /// Unsichtbar und immer zugeklappt: was im ersten Bild ganz stehen muss. Bei vielen Zutaten zählen die ersten drei.
    private func photoCopy(reading: LabelReading, profile: DietProfile, results: [IngredientResult], products: [ProductResult],
                           status: CheckStatus, causes: [ResultWording.CauseItem]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            photoHead(reading: reading, profile: profile, results: results, status: status)
            ForEach(causes.prefix(3)) { entry in
                photoRow(entry.item, profile: profile, results: results, status: status, count: causes.count, isOpen: false)
            }
            photoExtras(reading: reading, results: results, products: products, status: status)
            photoAllergy(reading)
        }
        .padding(.horizontal, ZKStyle.margin)
        .padding(.top, Self.photoInset)
        .padding(.bottom, Self.foldGap + ResultStack.fade + 2)
        .hidden()
        .accessibilityHidden(true)
    }

    private func photoCard(reading: LabelReading, profile: DietProfile, results: [IngredientResult], products: [ProductResult],
                           status: CheckStatus, causes: [ResultWording.CauseItem], isNoteFirst: Bool) -> some View {
        GeometryReader { geo in
            ScrollViewReader { scroller in
                ScrollView {
                    ResultStack(viewport: max(geo.size.height - Self.photoInset - Self.foldGap, 0)) {
                        photoHead(reading: reading, profile: profile, results: results, status: status)
                        ForEach(causes) { entry in
                            photoRow(entry.item, profile: profile, results: results, status: status, count: causes.count,
                                     isOpen: selected == entry.id)
                                .id(Self.rowID(entry.id))
                            if selected == entry.id {
                                explanation(entry.item, profile: profile).padding(.bottom, 12).resultRole(.detail)
                            }
                        }
                        photoExtras(reading: reading, results: results, products: products, status: status)
                        photoAllergy(reading).resultRole(.box)
                        boldRest(reading: reading, profile: profile, results: results, products: products, status: status, isPhoto: true,
                                 isNoteFirst: isNoteFirst)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, ZKStyle.margin)
                    .padding(.top, Self.photoInset)
                    .padding(.bottom, 28)
                }
                .scrollIndicatorsFlash(onAppear: true)
                .onChange(of: selected) { _, index in
                    if let index { roll(scroller, to: Self.rowID(index)) }
                }
                .onChange(of: listJumps) { _, _ in roll(scroller, to: Self.listID) }
                .onChange(of: showsDetails) { _, isOpen in
                    if isOpen { roll(scroller, to: Self.detailsID) }
                }
            }
        }
    }

    private static let listID = "full-list"
    private static let detailsID = "details"
    private static func rowID(_ index: Int) -> String { "cause-\(index)" }

    /// Erst im nächsten Durchgang: Dann steht das Aufgeklappte schon da.
    private func roll(_ scroller: ScrollViewProxy, to id: String) {
        DispatchQueue.main.async {
            withAnimation(.easeOut(duration: 0.25)) { scroller.scrollTo(id, anchor: .top) }
        }
    }

    private func photoHead(reading: LabelReading, profile: DietProfile, results: [IngredientResult], status: CheckStatus) -> some View {
        let text: String = BoldWording.headline(results, reading: reading, status: status)
        let size: CGFloat = BoldHeadline.size(text, wanted: 31, width: ZKStyle.contentWidth)
        return VStack(alignment: .leading, spacing: 3) {
            Text(text).font(.system(size: size, weight: .semibold)).tracking(-0.6).foregroundStyle(ZKStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(T("result.hero.for", profile.summary) + ": " + status.word + ". " + text)
                .accessibilityAddTraits(.isHeader)
            ProductLine(check: check, profile: profile, isQuiet: true)
        }
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func photoRow(_ item: IngredientResult, profile: DietProfile, results: [IngredientResult], status: CheckStatus, count: Int,
                          isOpen: Bool) -> some View {
        let namesVerdict: Bool = BoldWording.namesVerdict(results, status: status)
        let reason = BoldWording.reason(item, diets: profile.diets, namesVerdict: namesVerdict, namesDiets: profile.diets.count > 1)
        let spoken: String = [item.displayName, item.worst.word, reason.full].joined(separator: ", ")
        return PhotoCauseRow(item: item, reason: reason, spoken: spoken, isFull: count <= 2, isOpen: isOpen, action: { toggle(item.index) })
    }

    /// Was zum Urteil gehört und an keiner Zeile hängt, auch „Fleisch und Milch zusammen“ neben einer Zutat, die schon für sich nicht passt.
    private func photoExtras(reading: LabelReading, results: [IngredientResult], products: [ProductResult], status: CheckStatus) -> some View {
        let notes: [String] = ExtraNotes.of(reading: reading, results: results, products: products, status: status)
        let isEmpty: Bool = notes.isEmpty && products.count <= 1 && reading.takenBack.isEmpty && Rules.missing(in: reading).isEmpty
        return VStack(alignment: .leading, spacing: 0) {
            ExtraNotes(notes: notes)
            VerdictExtras(reading: reading, products: products, status: status, onAdd: { change(reading.adding($0)) },
                          onIgnore: { change(reading.ignoring($0)) }, onRestore: { change(reading.restoring($0)) })
        }
        .padding(.bottom, isEmpty ? 0 : 12)
    }

    private func photoAllergy(_ reading: LabelReading) -> some View {
        VStack(spacing: 4) {
            ZKRule()
            AllergyBox(reading: reading, isShort: true)
        }
    }

    /// - Parameter isContinued: schließt ohne zweites Warnzeichen an „Nicht für Allergien“ an.
    private func verdictNote(isContinued: Bool) -> some View {
        NoticeBox(isTight: isContinued, showsSymbol: !isContinued) { Text(T("bold.noverdict")).font(ZKStyle.text(15)) }
    }

    /// Öffnet die ganze Liste in der Karte und rollt dorthin.
    private func fullTextButton(_ count: Int) -> some View {
        Button {
            showsList = true
            listJumps += 1
        } label: {
            Text(BoldWording.fullText(count)).font(ZKStyle.text(16, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                .lineLimit(1).minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("result.fulltext")
    }

    /// Größte Schrift: Der Kopf ist nur das Urteil, damit der Schutzhinweis gleich darunter noch im ersten Bild beginnt.
    private func boldHead(reading: LabelReading, profile: DietProfile, results: [IngredientResult], status: CheckStatus,
                          isTight: Bool) -> some View {
        let text: String = BoldWording.headline(results, reading: reading, status: status)
        return VStack(alignment: .leading, spacing: 0) {
            if isDemo { demoNote.padding(.bottom, 12) }
            BoldHeadline(text: text, verdict: status.tone, isTight: isTight)
                .accessibilityLabel(T("result.hero.for", profile.summary) + ": " + status.word + ". " + text)
                .accessibilityAddTraits(.isHeader)
            if !big { boldSubhead(reading: reading, profile: profile, status: status, isTight: isTight) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func boldSubhead(reading: LabelReading, profile: DietProfile, status: CheckStatus, isTight: Bool) -> some View {
        let isOpen: Bool = status == .incomplete && reading.readable != .full
        let isJoined: Bool = reading.joined == true
        return VStack(alignment: .leading, spacing: 0) {
            ProductLine(check: check, profile: profile).padding(.top, isTight ? 4 : 8)
            if isOpen {
                VStack(alignment: .leading, spacing: 6) {
                    Text(isJoined ? T("result.joined.d") : T("result.missing.d")).font(ZKStyle.text(17))
                    if isJoined { Text(T("result.joined.why")).font(ZKStyle.sideText(15)) }
                    Text(RestPhoto.hint(reading)).font(ZKStyle.sideText(15))
                }
                .foregroundStyle(ZKStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            }
            if isOpen, isJoined {
                Button(T("result.joined.yes"), action: confirmComplete).buttonStyle(ZKBlockButtonStyle()).padding(.top, 14)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func boldCauses(reading: LabelReading, profile: DietProfile, results: [IngredientResult], products: [ProductResult],
                            status: CheckStatus, strips: [Int: LabelStrip], isTight: Bool) -> some View {
        let causes = ResultWording.causeItems(results, namesDiets: profile.diets.count > 1)
        let namesVerdict: Bool = BoldWording.namesVerdict(results, status: status)
        let isMixOnly: Bool = status == .conflicts && !results.contains { $0.worst == .conflicts }
        let canAsk: Bool = !isDemo && !MakerQuestion.uniqueQuestions(results).isEmpty
        if status != .incomplete, causes.isEmpty || isMixOnly {
            boldSentence(ResultWording.reason(results: results, products: products, status: status), results: results, status: status)
        }
        ForEach(causes) { entry in
            CauseStrip(image: labelImage, strip: strips[entry.id], words: BoldWording.words(entry.item),
                       item: entry.item,
                       title: BoldWording.title(entry.item, namesVerdict: namesVerdict, namesDiets: profile.diets.count > 1),
                       why: BoldWording.why(entry.item, diets: profile.diets), isOpen: selected == entry.id, isTight: isTight,
                       isLead: causes.count == 1, action: { toggle(entry.id) })
                .padding(.top, isTight ? 14 : 24)
            if selected == entry.id {
                explanation(entry.item, profile: profile).padding(.top, 8).resultRole(.detail)
            }
        }
        if let advice = BoldWording.advice(status: status, causes: causes.count, canAsk: canAsk, isWaiting: check.waitsForAnswer) {
            Text(advice).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.ink).fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 2).padding(.top, 8)
        }
        VerdictExtras(reading: reading, products: products, status: status, onAdd: { change(reading.adding($0)) },
                      onIgnore: { change(reading.ignoring($0)) }, onRestore: { change(reading.restoring($0)) })
    }

    /// Ohne einzelne Zutat steht hier der Satz zum Urteil. „Nichts Fragliches“ heißt immer dazu: Das ersetzt kein Siegel.
    private func boldSentence(_ reason: String, results: [IngredientResult], status: CheckStatus) -> some View {
        let isHint: Bool = status == .fits && !Rules.hints(results).isEmpty
        return VStack(alignment: .leading, spacing: 8) {
            if isHint { Text(T("result.fits.d")) }
            Text(reason)
        }
        .font(ZKStyle.text(17))
        .foregroundStyle(ZKStyle.ink)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 14)
    }

    /// Alles unter dem Schutzhinweis.
    @ViewBuilder
    private func boldRest(reading: LabelReading, profile: DietProfile, results: [IngredientResult], products: [ProductResult],
                          status: CheckStatus, isPhoto: Bool = false, isNoteFirst: Bool = false) -> some View {
        let notes = ExtraNotes.of(reading: reading, results: results, products: products, status: status)
        // Ohne auffällige Zeilen oben ist die Liste selbst der Inhalt und steht gleich offen da.
        let isListOpen: Bool = showsList ?? (status == .fits || status == .incomplete)
        let hint: String? = status == .fits ? nil : BoldWording.hint(results)
        Group {
            if isNoteFirst { verdictNote(isContinued: true) }
            // Mit Foto stehen sie schon beim Urteil.
            if !isPhoto, !notes.isEmpty { ExtraNotes(notes: notes) }
            if check.waitsForAnswer { askedNote(results, status: status, isCompact: true).padding(.top, 8) }
            // Mit Foto öffnet der feste Knopf die Liste; was strittig und nicht angestrichen ist, steht trotzdem da.
            if isPhoto, !isListOpen, let hint {
                Text(hint).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
            }
            if let previous { previousLine(previous).padding(.top, 14) }
            if status == .conflicts, !isDemo {
                KindMenuRow(check: check, findsSwap: true, onChange: persist).padding(.top, 14)
                SubstituteList(check: check, profile: profile)
            }
        }
        Group {
            if !isPhoto || isListOpen {
                TextListRow(count: results.count, hint: hint, isOpen: isListOpen, title: isPhoto ? BoldWording.fullText(results.count) : nil,
                            action: { withAnimation(.easeOut(duration: 0.2)) { showsList = !isListOpen } })
                    .padding(.top, 10)
                    .id(Self.listID)
            }
            if isListOpen {
                MarkedText(words: MarkedWord.split(results), fades: reading.readable != .full, selected: listSelected,
                           onTap: toggleInList) { index in
                    if let item = results.first(where: { $0.index == index }) { explanation(item, profile: profile) }
                }
                .padding(.top, 4)
                .resultRole(.free)
            }
            // Sonst steht der Satz schon im Hinweis oben.
            if (isPhoto && !isNoteFirst) || (!isPhoto && big) { verdictNote(isContinued: false).padding(.top, 14) }
            if isPhoto || !big, let traces = TraceLine.full(reading) {
                Text(traces).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
            }
        }
        remarks(reading: reading, products: products).padding(.top, 14)
        boldDetails(reading: reading, hasKind: status != .conflicts && !isDemo)
    }

    /// Eine ruhige Zeile für alles, was man selten braucht. Kein Schutzhinweis steht hier drin.
    @ViewBuilder
    private func boldDetails(reading: LabelReading, hasKind: Bool) -> some View {
        VStack(spacing: 0) {
            ZKRule()
            ZKArrowRow(title: T("result.details"), symbol: showsDetails ? "chevron.up" : "chevron.down") { showsDetails.toggle() }
                .accessibilityHint([T("result.edit"), T("result.raw"), T("report.button")].joined(separator: ", "))
                .accessibilityIdentifier("result.details")
            if !showsDetails { ZKRule() }
        }
        .padding(.top, 8)
        .id(Self.detailsID)
        if showsDetails {
            if hasKind { KindMenuRow(check: check, findsSwap: false, onChange: persist) }
            boldFooter(reading: reading)
        }
    }

    /// Jede Zeile ist ein eigener Block: Passt sie nicht mehr ganz über die Knöpfe, beginnt sie erst darunter.
    @ViewBuilder
    private func boldFooter(reading: LabelReading) -> some View {
        VStack(spacing: 0) {
            ZKRule()
            ZKArrowRow(title: T("result.edit")) { editText = true }
            ZKRule()
        }
        if !reading.rawText.isEmpty {
            VStack(spacing: 0) {
                ZKArrowRow(title: showRaw ? T("result.raw.hide") : T("result.raw"), symbol: showRaw ? "chevron.up" : "chevron.down") {
                    showRaw.toggle()
                }
                if !showRaw { ZKRule() }
            }
            if showRaw {
                VStack(alignment: .leading, spacing: 14) {
                    Text(reading.rawText).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink).textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                    ZKRule()
                }
                .resultRole(.free)
            }
        }
        VStack(spacing: 0) {
            ZKArrowRow(title: T("report.button")) { reporting = true }
            ZKRule()
        }
        Text("\(reading.readableTitle). \(T("result.local")). \(T("result.source", Lexicon.shared.version, Lexicon.shared.validUntil ?? "–"))")
            .font(ZKStyle.text(15))
            .foregroundStyle(ZKStyle.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 10)
    }

    private func explanation(_ item: IngredientResult, profile: DietProfile) -> IngredientDetail {
        IngredientDetail(result: item, diets: profile.diets, checked: check.date, onKnowMore: { editing = item },
                         onLexicon: lexiconAction(for: item), onAsk: isDemo ? nil : { questioning = item })
    }

    /// Schon gefragt: Dann ist „Antwort eintragen“ der nächste Schritt, nicht noch einmal fragen.
    private func answerItem(_ results: [IngredientResult], status: CheckStatus) -> IngredientResult? {
        guard check.waitsForAnswer, status == .unclear, !isDemo, !MakerQuestion.uniqueQuestions(results).isEmpty else { return nil }
        return HomeSpot.bigItem(results, only: .unclear)
    }

    private func askedNote(_ results: [IngredientResult], status: CheckStatus, isCompact: Bool = false) -> AskedNote {
        let isInBar = answerItem(results, status: status) != nil
        return AskedNote(check: check, results: results, onAnswer: { editing = $0 }, onAsk: isInBar ? { asking = true } : nil,
                         isCompact: isCompact)
    }

    // MARK: Ausschnitte aus dem Foto

    /// Das große Foto nur bei einem fertigen Urteil, und nur, wenn jede auffällige Zutat darauf gefunden ist und lesbar bleibt.
    private func labelScene(_ results: [IngredientResult], status: CheckStatus) -> LabelScene? {
        guard isBold, !big, !isDemo, let labelImage, LabelScene.isAllowed(results, reading: reading, status: status) else { return nil }
        guard let scene = LabelScene.make(results, words: labelWords, image: labelImage.size, name: check.productName) else { return nil }
        return scene.isReadable(in: LabelHero.leastArea(width: UIScreen.main.bounds.width)) ? scene : nil
    }

    private func labelStrips(_ results: [IngredientResult]) -> [Int: LabelStrip] {
        // Größte Schrift: Das Foto wächst nicht mit, der gesetzte Text schon.
        guard isBold, !big, !isDemo, let labelImage else { return [:] }
        let isSmall: Bool = UIScreen.main.bounds.height < 700
        return LabelStrip.all(results, words: labelWords, image: labelImage.size, width: ZKStyle.contentWidth, word: isSmall ? 32 : 40)
    }

    /// Schon gesuchte Wörter gelten vom ersten Bild an.
    private func showStoredLabelPhoto() {
        guard isBold, labelImage == nil, !isDemo else { return }
        guard let words = check.labelWords, let data = check.labelPhoto, let image = UIImage(data: data) else { return }
        labelWords = words
        labelImage = image
    }

    private func loadLabelPhoto() async {
        guard isBold, !isDemo, let data = check.labelPhoto else { return }
        if check.labelWords == nil {
            let words = await LabelReader.read(data)
            guard !Task.isCancelled else { return }
            check.labelWords = words
            persist()
        }
        showStoredLabelPhoto()
    }

    private func toggleInList(_ index: Int) {
        withAnimation(.easeOut(duration: 0.2)) { listSelected = listSelected == index ? nil : index }
    }

    private func shotName(isPhoto: Bool) -> String {
        if isDemo { return "nach-dem-foto" }
        let page = (selected == nil ? "ergebnis-" : "aufgeklappt-") + (isPhoto ? "foto-" : "")
        return page + ShotScreen.product(check.productName)
    }

    private var showsLost: Binding<Bool> {
        Binding(get: { !lostOverrides.isEmpty && !editText }, set: { if !$0 { lostOverrides = [] } })
    }

    /// Ohne Verbindung zur Auswertung: Das Beispiel ist oben als Beispiel benannt.
    private var demoNote: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("demo.title")).font(ZKStyle.text(17, weight: .semibold))
            Text(T("demo.d")).font(ZKStyle.text(15))
        }
        .foregroundStyle(ZKStyle.ink)
        .fixedSize(horizontal: false, vertical: true)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ZKStyle.soft, in: RoundedRectangle(cornerRadius: ZKStyle.smallCorner, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    // MARK: Handlungen

    private func toggle(_ index: Int) {
        tapSeen = true
        withAnimation(.easeOut(duration: 0.2)) { selected = selected == index ? nil : index }
    }

    private func persist() {
        do { try context.save() } catch { saveFailed = true }
    }

    private func openPending() {
        if let item = editAfterClosing {
            editAfterClosing = nil
            editing = item
        } else if correctAfterClosing {
            correctAfterClosing = false
            editText = true
        }
    }

    private func apply(_ override: Override?, to item: IngredientResult) {
        var all = check.overrides
        all[Rules.key(item.ingredient)] = override
        check.overrides = all
        // Die Erinnerung bleibt, bis zu jeder gestellten Frage eine Angabe da ist.
        let results = Rules.results(for: reading, overrides: [:], profile: profile)
        if override != nil, check.askedMakerAt != nil, MakerQuestion.allAnswered(results, overrides: all) {
            check.makerAnswered = true
            AnswerReminder.cancel(for: check)
        }
        persist()
        Achievements.evaluate(context: context, badges: badges)
    }

    private func confirmComplete() {
        change(reading.confirmedComplete)
    }

    private func change(_ updated: LabelReading) {
        selected = nil
        listSelected = nil
        check.reading = updated
        persist()
    }

    private func lexiconAction(for item: IngredientResult) -> (() -> Void)? {
        guard let entry = item.entry else { return nil }
        return { lexiconEntry = entry }
    }

    // MARK: Kopfzeile

    private var cardKey: String {
        "\(dietsRaw)|\(strictRaw)|\(check.displayName)|\(check.overridesData?.hashValue ?? 0)|\(check.readingData?.hashValue ?? 0)"
    }

    private var shareMenu: some View {
        Menu {
            shareLinks
        } label: {
            ZKRoundLabel(symbol: "square.and.arrow.up")
        }
        .accessibilityLabel(T("result.share"))
    }

    @ViewBuilder private var shareLinks: some View {
        if let card {
            ShareLink(item: card, preview: SharePreview(check.displayName, image: card)) {
                Label(T("share.card"), systemImage: "photo")
            }
        }
        ShareLink(item: ShelfExport.single(check, profile: profile), subject: Text(check.displayName)) {
            Label(T("share.text"), systemImage: "text.alignleft")
        }
    }

    /// Neue Gestaltung: Teilen, Merken und das nächste Foto in einem Knopf.
    private func moreMenu(onNext: (() -> Void)?) -> some View {
        Menu {
            if let onNext {
                Button(action: onNext) { Label(T("result.nextProduct"), systemImage: "camera") }
            }
            shareLinks
            if !isDemo {
                Button(action: toggleKeep) {
                    Label(check.onShelf ? T("shelf.unkeep") : T("shelf.keep"), systemImage: check.onShelf ? "star.fill" : "star")
                }
            }
        } label: {
            ZKRoundLabel(symbol: "ellipsis")
        }
        .accessibilityLabel(T("result.more"))
    }

    private func toggleKeep() {
        Haptics.tick()
        check.onShelf.toggle()
        persist()
        Achievements.evaluate(context: context, badges: badges)
    }

    private var keepButton: some View {
        Button(action: toggleKeep) {
            ZKRoundLabel(symbol: check.onShelf ? "star.fill" : "star")
        }
        .buttonStyle(.plain)
        .accessibilityLabel(check.onShelf ? T("shelf.unkeep") : T("shelf.keep"))
    }

    // MARK: Hinweise

    private func previousLine(_ previous: Check) -> some View {
        let old = Rules.status(previous, profile: profile)
        let reusable = ScanResultScreen.reusable(from: previous, for: check)
        return VStack(alignment: .leading, spacing: 2) {
            Text(T("result.previous", previous.date.fullDay, old.word)).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink)
            if !reusable.isEmpty {
                Text(T("result.reuse")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).padding(.top, 4)
                Button(T("result.reuse.button")) {
                    check.overrides = check.overrides.merging(reusable) { own, _ in own }
                    persist()
                }
                .buttonStyle(ZKLinkButtonStyle())
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Hinweise zum Ergebnis, offen unter der Liste. Strittiges ohne Folge für das Urteil trägt in der Liste sein graues Feld; der Satz
    /// dazu steht in der Erklärung der Zutat, bei „nichts Fragliches“ schon oben.
    @ViewBuilder
    private func remarks(reading: LabelReading, products: [ProductResult]) -> some View {
        let impact = SettingsImpact.shouldShowBehindSwitch(reading: reading, overrides: check.overrides, profile: profile)
        VStack(alignment: .leading, spacing: 14) {
            ForEach(reading.seals, id: \.self) { SealRow(seal: $0) }
            if products.contains(where: { $0.diet == .kosher }) { Text(T("note.kosher")) }
            if impact {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("topic.applied.line"))
                    Button(T("topic.applied.line.open")) { showProfile = true }.buttonStyle(ZKLinkButtonStyle())
                }
            }
        }
        .font(ZKStyle.text(15))
        .foregroundStyle(ZKStyle.ink)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func footer(reading: LabelReading) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ZKRule()
            ZKArrowRow(title: T("result.edit")) { editText = true }
            ZKRule()
            if !reading.rawText.isEmpty {
                ZKArrowRow(title: showRaw ? T("result.raw.hide") : T("result.raw"), symbol: showRaw ? "chevron.up" : "chevron.down") {
                    showRaw.toggle()
                }
                if showRaw {
                    Text(reading.rawText).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink).textSelection(.enabled)
                        .padding(.bottom, 14)
                }
                ZKRule()
            }
            ZKArrowRow(title: T("report.button")) { reporting = true }
            ZKRule()
            // Der Satz „kein religiöses Urteil“ steht auf jedem Ergebnis, in voller Tinte.
            Text(T("result.disclaimer")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink).padding(.top, 20)
            Text("\(reading.readableTitle). \(T("result.local")). \(T("result.source", Lexicon.shared.version, Lexicon.shared.validUntil ?? "–"))")
                .font(ZKStyle.text(15))
                .foregroundStyle(ZKStyle.ink)
                .padding(.top, 10)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Knöpfe am Ergebnis: der nächste sinnvolle Schritt je Zustand. Fotografieren ist immer Mandarine, Fragen schwarz.
struct ResultBar: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let status: CheckStatus
    let canAsk: Bool
    let onAsk: () -> Void
    let onNext: (() -> Void)?
    let onRest: (() -> Void)?
    var onSeal: (() -> Void)? = nil
    /// Der Hersteller ist schon gefragt: „Antwort eintragen“ statt „Hersteller fragen“.
    var onAnswer: (() -> Void)? = nil
    var answerTitle: String = T("shelf.waiting.enter")

    var body: some View {
        if status == .incomplete, let onRest {
            VStack(spacing: 4) {
                wide(photo(T("result.missing.button"), onRest))
                if let onSeal {
                    Button(T("result.seal.button"), action: onSeal)
                        .buttonStyle(ZKLinkButtonStyle())
                        .frame(minHeight: 44)
                }
            }
        } else if status == .unclear, canAsk {
            if let onNext, typeSize.isAccessibilitySize {
                // Größte Schrift: untereinander, damit die Kamera ihr Wort behält.
                VStack(spacing: 10) {
                    ask
                    photo(T("result.nextProduct"), onNext)
                }
            } else if let onNext {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) {
                        ask
                        photo(T("result.next.short"), onNext, wide: false)
                    }
                    HStack(spacing: 10) {
                        ask
                        roundCamera(onNext)
                    }
                    VStack(spacing: 10) {
                        ask
                        photo(T("result.nextProduct"), onNext)
                    }
                }
            } else {
                ask
            }
        } else if let onNext {
            wide(photo(T("result.nextProduct"), onNext))
        } else if canAsk {
            ask
        }
    }

    /// Breiter Knopf, daneben rund „Hersteller fragen“, wenn es etwas zu fragen gibt.
    private func wide(_ main: some View) -> some View {
        HStack(spacing: 10) {
            main
            if canAsk {
                Button(action: onAsk) { ZKRoundLabel(symbol: "envelope", size: 56) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("ask.button"))
            }
        }
    }

    private func roundCamera(_ action: @escaping () -> Void) -> some View {
        Button(action: action) { ZKRoundLabel(symbol: "camera", size: 56, fill: ZKStyle.accent, tint: ZKStyle.onMark) }
            .buttonStyle(.plain)
            .accessibilityLabel(T("result.nextProduct"))
    }

    private var ask: some View {
        let title: String = onAnswer == nil ? T("ask.button") : answerTitle
        return Button(action: onAnswer ?? onAsk) { Text(title).lineLimit(typeSize.isAccessibilitySize ? nil : 1).minimumScaleFactor(0.8) }
            .buttonStyle(ZKBlockButtonStyle())
    }

    private func photo(_ title: String, _ action: @escaping () -> Void, wide: Bool = true) -> some View {
        Button(action: action) {
            if typeSize.isAccessibilitySize {
                // Zweizeiliger Text: `Label` setzt das Zeichen an die erste Zeile, hier steht es mittig zum ganzen Text.
                HStack(alignment: .center, spacing: 12) {
                    Image(systemName: "camera").accessibilityHidden(true)
                    Text(title)
                }
            } else {
                Label(title, systemImage: "camera").labelStyle(.titleAndIcon).lineLimit(1)
            }
        }
        .buttonStyle(ZKBlockButtonStyle(kind: .camera, wide: wide))
    }
}

/// Das Urteil: großes Wort im Strich seiner Farbe, rechts klein das Produktfoto mit dem Zeichen, darunter kurz, woran es liegt, dann das Produkt. Fehlt das Ende der Liste,
/// steht das zuerst da.
struct ResultVerdict: View {
    let check: Check
    let reading: LabelReading
    let results: [IngredientResult]
    let products: [ProductResult]
    let status: CheckStatus
    let profile: DietProfile
    let showsTapHint: Bool
    let onConfirm: () -> Void
    /// Nur im Volltext gefundene Zutaten übernehmen oder als „keine Zutat“ abhaken.
    let onAdd: ([ReadIngredient]) -> Void
    let onIgnore: ([ReadIngredient]) -> Void
    /// Eine zurückgenommene Zutat steht doch auf der Packung.
    let onRestore: (String) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Sehr große Schrift: „Nicht für Allergien“ steht direkt unter dem Urteil, vor den Gründen. Weiter unten wäre es im ersten Bild
    /// nicht zu sehen. Sonst steht es unter den Gründen, noch vor der Liste.
    static func putsAllergyFirst(_ size: DynamicTypeSize) -> Bool { size.isAccessibilitySize }

    private var isAllergyFirst: Bool { Self.putsAllergyFirst(typeSize) }

    @ViewBuilder private var allergyFirst: some View {
        if isAllergyFirst {
            Text(T("result.allergy")).font(ZKStyle.text(15, weight: .semibold)).foregroundStyle(ZKStyle.ink).padding(.top, 8)
        }
    }

    var body: some View {
        let traces: String? = TraceLine.full(reading)
        VStack(alignment: .leading, spacing: 0) {
            if status == .incomplete {
                incomplete
            } else {
                verdictRow
                allergyFirst
                causes.padding(.top, 12)
                hintLine
                ProductLine(check: check, profile: profile).padding(.top, 8)
            }
            VerdictExtras(reading: reading, products: products, status: status, onAdd: onAdd, onIgnore: onIgnore, onRestore: onRestore)
            // Beides gehört zum Urteil: was als Spur darin sein kann, und wofür das Ergebnis nicht gedacht ist.
            if traces != nil || !isAllergyFirst {
                VStack(alignment: .leading, spacing: 6) {
                    if let traces { Text(traces) }
                    if !isAllergyFirst { Text(T("result.allergy")) }
                }
                .font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink).padding(.top, 12)
            }
            ExtraNotes(notes: extraNotes)
            if showsTapHint, !check.waitsForAnswer, results.contains(where: { $0.worst != .fits }) {
                Text(T("result.tap")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).padding(.top, 8)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Urteil und Foto

    /// Das Foto steht neben dem Wort und macht die Seite nicht höher. Wird es eng, werden erst das Foto und dann das Wort kleiner.
    @ViewBuilder private var verdictRow: some View {
        if check.photo == nil {
            headline(showsSymbol: true)
        } else {
            ViewThatFits(in: .horizontal) {
                headlineWithPhoto(size: 56, scale: 1)
                headlineWithPhoto(size: 44, scale: 1)
                headlineWithPhoto(size: 44, scale: 0.8)
                headline(showsSymbol: true)
            }
        }
    }

    private func headlineWithPhoto(size: CGFloat, scale: CGFloat) -> some View {
        HStack(alignment: .top, spacing: 8) {
            headline(showsSymbol: false, scale: scale)
            Spacer(minLength: 0)
            photo(size)
        }
    }

    private func headline(showsSymbol: Bool, scale: CGFloat = 1) -> some View {
        VerdictHeadline(verdict: status.tone, text: status.headline, showsSymbol: showsSymbol, scale: scale)
            .accessibilityLabel(T("result.hero.for", profile.summary) + ": " + status.word)
            .accessibilityAddTraits(.isHeader)
    }

    /// Das eigene Foto wie im Verlauf, mit dem Zeichen des Zustands an der Ecke.
    private func photo(_ size: CGFloat) -> some View {
        ProductThumb(data: check.photo, size: size)
            .overlay(alignment: .bottomTrailing) {
                VerdictGlyph(verdict: status.tone, size: 20, symbol: status.symbol, grows: false)
                    .padding(2)
                    .background(ZKStyle.page, in: Circle())
                    .offset(x: 6, y: 4)
            }
    }

    // MARK: Woran es liegt

    /// Je auffälliger Zutat eine kurze Zeile. Gibt es keine (nichts Fragliches, nur die Mischung passt nicht), steht der Satz da.
    @ViewBuilder private var causes: some View {
        // Bei mehreren Prüfprofilen sagt jede Zeile, welches anschlägt.
        let all = ResultWording.causes(results, namesDiets: profile.diets.count > 1)
        let shown = Array(all.prefix(ResultWording.causeLimit))
        let mixOnly = status == .conflicts && !results.contains { $0.worst == .conflicts }
        let sentence = ResultWording.reason(results: results, products: products, status: status)
        VStack(alignment: .leading, spacing: 4) {
            if all.isEmpty || mixOnly {
                Text(sentence)
            }
            if !all.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(shown, id: \.self) { cause in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            VerdictGlyph(verdict: cause.verdict, size: 16)
                            Text(cause.text)
                        }
                    }
                    if all.count > shown.count { Text(T("mark.more", all.count - shown.count)) }
                }
                // Vorgelesen wird die Stufe mit, sie steht sonst nur im Zeichen.
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spokenCauses(shown, hidden: all.count - shown.count))
            }
        }
        .font(ZKStyle.text(17))
        .foregroundStyle(ZKStyle.ink)
    }

    /// Strittig, aber bei der eigenen Auslegung ohne Folge (Aroma): In der Liste steht „strittig“ dahinter, also wird es auch hier genannt.
    /// Bei „nichts Fragliches“ steht der Satz schon in den Gründen.
    @ViewBuilder private var hintLine: some View {
        let hints = Rules.hints(results)
        if status != .fits, !hints.isEmpty {
            Text(T("result.fits.hints", ResultWording.names(hints)))
                .font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink).padding(.top, 8)
        }
    }

    private func spokenCauses(_ shown: [ResultWording.Cause], hidden: Int) -> String {
        var parts = shown.map { "\($0.text), \($0.verdict.word)" }
        if hidden > 0 { parts.append(T("mark.more", hidden)) }
        return parts.joined(separator: ". ")
    }

    @ViewBuilder private var incomplete: some View {
        // Ein zweites Foto ist schon angehängt: Ob die Liste jetzt ganz da ist, sieht nur, wer die Packung in der Hand hat.
        let joined = reading.joined == true
        let open = reading.readable != .full
        let title = Text(!open ? T("result.gap.title") : joined ? T("result.joined.title") : T("result.missing.title"))
            .font(ZKStyle.head(34)).foregroundStyle(ZKStyle.ink)
        if check.photo == nil {
            title.accessibilityAddTraits(.isHeader)
        } else {
            // Passt der Titel nicht in eine Zeile neben das Foto, bleibt ihm die ganze Breite.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    title.lineLimit(1).fixedSize().accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 0)
                    photo(44)
                }
                title.accessibilityAddTraits(.isHeader)
            }
        }
        allergyFirst
        ProductLine(check: check, profile: profile).padding(.top, 10)
        if open {
            VStack(alignment: .leading, spacing: 6) {
                Text(joined ? T("result.joined.d") : T("result.missing.d")).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.ink)
                if joined { Text(T("result.joined.why")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute) }
                Text(RestPhoto.hint(reading)).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
            }
            .padding(.top, 8)
        }
        if open, joined {
            Button(T("result.joined.yes"), action: onConfirm).buttonStyle(ZKBlockButtonStyle()).padding(.top, 14)
        }
    }

    /// Gründe auf Produktebene, die noch nicht im Satz stehen (Liste unvollständig, Tabelle abgelaufen, Fleisch und Milch).
    private var extraNotes: [String] { ExtraNotes.of(reading: reading, results: results, products: products, status: status) }
}

/// Was zum Urteil gehört und nicht an einer Zeile hängt: vergessene Zutaten, Zurückgenommenes, das Urteil je Prüfprofil.
struct VerdictExtras: View {
    let reading: LabelReading
    let products: [ProductResult]
    let status: CheckStatus
    let onAdd: ([ReadIngredient]) -> Void
    let onIgnore: ([ReadIngredient]) -> Void
    let onRestore: (String) -> Void

    var body: some View {
        let missing = Rules.missing(in: reading)
        VStack(alignment: .leading, spacing: 0) {
            if !missing.isEmpty { gap(missing) }
            if let line = TraceLine.takenBack(reading) { takenBack(line) }
            if products.count > 1 { perDiet.padding(.top, 14) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Eine Zutat steht im gelesenen Text, aber nicht in der Aufzählung.
    private func gap(_ missing: [ReadIngredient]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if status != .incomplete || reading.readable != .full {
                Text(T("result.gap.title")).font(ZKStyle.text(17, weight: .semibold)).accessibilityAddTraits(.isHeader)
            }
            Text(T("result.gap.d", Rules.missingNames(missing))).font(ZKStyle.text(17))
            Button(T("result.gap.add")) { onAdd(missing) }.buttonStyle(ZKBlockButtonStyle(kind: .soft, wide: false, height: 44))
            // Jede Warnung wird für sich zurückgenommen, nie alle auf einmal.
            ForEach(missing, id: \.printed) { item in
                Button(T("result.gap.ignore", item.printed)) { onIgnore([item]) }.buttonStyle(ZKLinkButtonStyle()).multilineTextAlignment(.leading)
            }
        }
        .foregroundStyle(ZKStyle.ink)
        .padding(.top, 14)
    }

    /// Von der Person zurückgenommen: Das Urteil beruht auf ihrer Angabe, darum steht es dabei und lässt sich umkehren.
    private func takenBack(_ line: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(line).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink)
            ForEach(reading.takenBack, id: \.self) { name in
                Button(T("result.takenback.undo", name)) { onRestore(name) }.buttonStyle(ZKLinkButtonStyle()).multilineTextAlignment(.leading)
            }
        }
        .padding(.top, 12)
    }

    private var perDiet: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(products, id: \.diet) { product in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(product.diet.title).font(ZKStyle.text(17, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                    Spacer(minLength: 8)
                    if product.incomplete && product.verdict != .conflicts {
                        StatusMark(status: .incomplete)
                    } else {
                        VerdictMark(verdict: product.verdict)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

/// Weitere Hinweise zum Urteil, jeder nur einmal.
struct ExtraNotes: View {
    let notes: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(notes, id: \.self) { note in
                Text(note).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            }
        }
    }

    static func of(reading: LabelReading, results: [IngredientResult], products: [ProductResult], status: CheckStatus) -> [String] {
        var seen = Set<String>()
        let shown = ResultWording.reason(results: results, products: products, status: status)
        // Der Abgleich mit dem Volltext hat oben einen eigenen Absatz mit Knöpfen.
        let gap = T("note.missing", Rules.missingNames(Rules.missing(in: reading)))
        return products.flatMap(\.notes).filter { note in
            if note == shown || note == gap || (status == .incomplete && note == T("note.partial")) { return false }
            return seen.insert(note).inserted
        }
    }
}

/// Art des Produkts: beim ersten Mal eine Zeile zum Antippen, danach klein mit Menü zum Ändern.
struct KindRow: View {
    @Bindable var check: Check
    let onChange: () -> Void

    var body: some View {
        if let kind = check.kind {
            Menu {
                ForEach(ProductKind.allCases) { option in
                    Button(option.title) { choose(option) }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(T("kind.now", kind.title))
                    Image(systemName: "chevron.down").font(.system(size: 12, weight: .semibold)).accessibilityHidden(true)
                }
                .font(ZKStyle.text(15, weight: .semibold))
                .foregroundStyle(ZKStyle.ink)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("kind.ask")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(ProductKind.allCases) { option in
                            Button(option.title) { choose(option) }
                                .buttonStyle(ZKBlockButtonStyle(kind: .soft, wide: false, height: 44))
                        }
                    }
                }
            }
        }
    }

    private func choose(_ option: ProductKind) {
        Haptics.tick()
        check.kind = option
        onChange()
    }
}

/// „Ersatz aus deinem Regal“: erscheint nur, wenn es wirklich etwas Passendes gibt.
struct SubstituteList: View {
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    let check: Check
    let profile: DietProfile

    var body: some View {
        let found = Substitutes.find(for: check, in: checks, profile: profile)
        if !found.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(T("sub.title")).padding(.bottom, 4)
                Text(T("sub.note")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(found) { old in
                    NavigationLink {
                        CheckDetailView(check: old).clearsShell()
                    } label: {
                        CheckLine(check: old, profile: profile)
                    }
                    .buttonStyle(.plain)
                    ZKRule()
                }
            }
            .padding(.top, 14)
        }
    }
}

/// Unter der Liste: wann der Hersteller gefragt wurde, und der Knopf für seine Antwort.
struct AskedNote: View {
    let check: Check
    let results: [IngredientResult]
    let onAnswer: (IngredientResult) -> Void
    /// Gesetzt, wenn „Antwort eintragen“ schon als Hauptknopf unten steht: Dann führt hier der Weg zurück zu den Fragen.
    var onAsk: (() -> Void)? = nil
    /// Neue Gestaltung: ruhige Zeile, Datum und Weg zurück nebeneinander, wenn beides passt.
    var isCompact = false

    var body: some View {
        if isCompact, let onAsk, let date = check.askedMakerAt {
            // „Hersteller fragen“ neben „Gestern gefragt“ klänge, als wäre noch nichts geschehen.
            let again: String = T("ask.again")
            let asked = Text(HomeWording.asked(date)).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    asked.lineLimit(1).fixedSize()
                    Spacer(minLength: 0)
                    askButton(onAsk, title: again).lineLimit(1).fixedSize()
                }
                VStack(alignment: .leading, spacing: 0) {
                    asked.fixedSize(horizontal: false, vertical: true)
                    askButton(onAsk, title: again)
                }
            }
        } else {
            full
        }
    }

    private func askButton(_ action: @escaping () -> Void, title: String = T("ask.button")) -> some View {
        Button(title, action: action).buttonStyle(ZKLinkButtonStyle())
    }

    private var full: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let date = check.askedMakerAt {
                Text(HomeWording.asked(date)).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let onAsk {
                askButton(onAsk)
            } else if let item = HomeSpot.bigItem(results, only: .unclear) {
                Button(isCompact ? T("bold.answer") : T("shelf.waiting.enter")) { onAnswer(item) }
                    .buttonStyle(ZKBlockButtonStyle(kind: .soft, wide: false, height: 44))
            }
        }
    }
}

/// Was unter dem Urteil steht: kurze Zeilen je Zutat oder ein Satz. Reine Rechenlogik, getestet.
enum ResultWording {
    /// Eine Zeile „Gelatine: Tierart fehlt“ mit der Stufe der Zutat.
    struct Cause: Hashable {
        let verdict: Verdict
        let text: String
    }

    /// Mehr Zeilen stehen nicht oben; der Rest wird gezählt und ist in der Liste angestrichen.
    static let causeLimit = 3

    /// Alle Zutaten, die das Urteil beeinflussen, je eine Zeile, was nicht passt zuerst. Strittiges ohne Folge fehlt hier.
    /// Mit `namesDiets` steht hinter jeder Zeile, bei welchem Prüfprofil die Zutat so eingestuft ist („· Halal, Vegan“).
    static func causes(_ results: [IngredientResult], namesDiets: Bool = false) -> [Cause] {
        causeItems(results, namesDiets: namesDiets).map(\.cause)
    }

    /// Eine Zeile mit der Zutat, zu der sie gehört.
    struct CauseItem: Identifiable {
        let cause: Cause
        let item: IngredientResult
        var id: Int { item.index }
    }

    static func causeItems(_ results: [IngredientResult], namesDiets: Bool = false) -> [CauseItem] {
        let conflicts = results.filter { $0.worst == .conflicts }
        let unclear = results.filter { $0.worst == .unclear }
        var seen = Set<Cause>()
        var list: [CauseItem] = []
        for item in conflicts + unclear {
            var text = T("mark.pair", causeName(item), brief(item))
            if namesDiets { text += " · " + dietNames(item) }
            let cause = Cause(verdict: item.worst, text: text)
            if seen.insert(cause).inserted { list.append(CauseItem(cause: cause, item: item)) }
        }
        return list
    }

    /// Die Prüfprofile, die bei dieser Zutat zur gezeigten Stufe führen, in fester Reihenfolge.
    static func dietNames(_ item: IngredientResult) -> String {
        let hit: [Diet] = Diet.allCases.filter { item.perDiet[$0]?.verdict == item.worst }
        return hit.map(\.title).joined(separator: ", ")
    }

    /// Bei feststehender Herkunft reicht der Name vor der Klammer („Salami: Schwein“); sonst bleibt er ganz, damit nichts fehlt.
    private static func causeName(_ item: IngredientResult) -> String {
        let name = item.ingredient.name
        guard item.worst == .conflicts, !item.guessed, !offending(item).isEmpty else { return name }
        guard let bracket = name.range(of: " ("), bracket.lowerBound > name.startIndex else { return name }
        return String(name[..<bracket.lowerBound])
    }

    /// Der Grund in wenigen Wörtern. Nur Anzeige: Die Einstufung steht schon fest.
    static func brief(_ item: IngredientResult) -> String {
        if item.guessed {
            // Eine Vermutung der KI heißt immer so.
            let source = item.ingredient.source
            return source == .unknown ? T("brief.origin") : "\(source.title), \(T("basis.ai.short"))"
        }
        if item.disputed { return item.worst == .conflicts ? T("brief.disputed.avoid") : T("brief.disputed") }
        if item.knownOrigins.isEmpty {
            guard let entry = item.entry, onlyAnimal(entry.origins) else { return T("brief.origin") }
            // Vegan und Gelatine: Es ist sicher tierisch, die offene Tierart ist nicht der Grund.
            let excluded = item.perDiet.contains { $0.value.verdict == .conflicts && entry.rule($0.key) == .no }
            return excluded ? Source.animalUnspecified.title : T("brief.animal")
        }
        if item.worst == .conflicts {
            let titles = offending(item).map(\.title)
            return titles.isEmpty ? item.worst.word : titles.joined(separator: ", ")
        }
        if item.entry?.id == "cheese", item.ownSource == nil { return T("brief.rennet") }
        return item.knownOrigins.allSatisfy(\.isMeat) ? T("brief.slaughter") : T("brief.clear")
    }

    /// Feststehende Herkünfte, die bei einer der Ernährungsweisen nicht passen, in fester Reihenfolge.
    private static func offending(_ item: IngredientResult) -> [Source] {
        let diets = item.perDiet.filter { $0.value.verdict == .conflicts }.map(\.key)
        let known = Source.allCases.filter { item.knownOrigins.contains($0) }
        return known.filter { source in
            diets.contains { Rules.sourceRule(source, $0) == .no }
        }
    }

    private static func onlyAnimal(_ origins: [Source]) -> Bool {
        let animals: Set<Source> = [.pork, .beef, .poultry, .otherMeat, .animalUnspecified, .fish, .shellfish, .insect]
        return !origins.isEmpty && origins.allSatisfy(animals.contains)
    }

    static func reason(results: [IngredientResult], products: [ProductResult], status: CheckStatus) -> String {
        switch status {
        case .conflicts:
            let bad = results.filter { $0.worst == .conflicts }
            // Jede Zutat für sich ist in Ordnung, nur die Mischung nicht (Fleisch und Milch).
            if bad.isEmpty { return products.flatMap(\.notes).last ?? T("status.conflicts") }
            return ([T("result.contains", names(bad))] + openSentences(results)).joined(separator: " ")
        case .unclear:
            let sentences = openSentences(results)
            return sentences.isEmpty ? (products.flatMap(\.notes).first ?? T("product.unclear")) : sentences.joined(separator: " ")
        case .incomplete: return T("result.missing.d")
        case .fits:
            let hints = Rules.hints(results)
            return hints.isEmpty ? T("result.fits.d") : T("result.fits.hints", names(hints))
        }
    }

    /// Was fraglich ist, nach Grund: Herkunft steht nirgends, Auslegungen gehen auseinander (und die eigene lässt es offen),
    /// sonstiges. Bei einer Vermutung der KI liegt es nicht an der Auslegung, darum steht sie bei „Zu klären“.
    private static func openSentences(_ results: [IngredientResult]) -> [String] {
        let unclear = results.filter { $0.worst == .unclear }
        let origin = unclear.filter(\.originOpen)
        let disputed = unclear.filter { $0.disputed && !$0.guessed }
        let other = unclear.filter { !$0.originOpen && (!$0.disputed || $0.guessed) }
        var sentences: [String] = []
        if !origin.isEmpty { sentences.append(T("result.origin", names(origin))) }
        if !disputed.isEmpty { sentences.append(T("result.disputed", names(disputed))) }
        if !other.isEmpty { sentences.append(T("result.open", names(other))) }
        return sentences
    }

    /// Höchstens drei Namen, dann „und weitere“.
    static func names(_ items: [IngredientResult], limit: Int = 3) -> String {
        var seen = Set<String>()
        let all = items.map(\.displayName).filter { seen.insert($0).inserted }
        let first = all.prefix(limit).joined(separator: ", ")
        return all.count > limit ? "\(first) \(T("names.more"))" : first
    }
}

extension LabelReading {
    static let empty = LabelReading(isIngredientList: false, readable: .unreadable,
                                    product: ProductInfo(name: "", brand: "", labelLanguage: ""),
                                    rawText: "", ingredients: [], seals: [], mayContain: [], photoTip: "")
}

/// Erklärung zu einer Zutat, direkt unter ihrer Zeile in der Liste: Stufe, Grund, woher die Einstufung kommt, und die Wege weiter.
struct IngredientDetail: View {
    let result: IngredientResult
    let diets: [Diet]
    /// Tag der Prüfung, für die Jahresangabe der Quelle.
    var checked = Date()
    let onKnowMore: () -> Void
    let onLexicon: (() -> Void)?
    var onAsk: (() -> Void)? = nil

    struct ReasonLine: Hashable {
        let text: String
        let basis: String
    }

    /// Gründe je Ernährungsweise, gleiche nur einmal, der strengste zuerst.
    static func reasons(_ result: IngredientResult, diets: [Diet], checked: Date = Date()) -> [ReasonLine] {
        var seen = Set<String>()
        let verdicts = diets.compactMap { result.perDiet[$0] }.sorted { $0.verdict > $1.verdict }
        return verdicts.compactMap { v in
            guard seen.insert(v.reason).inserted else { return nil }
            let mark = Citation.mark(v, originKnown: !result.knownOrigins.isEmpty)
            let source = Citation.source(v.basis, hasNumber: !(result.entry?.e ?? "").isEmpty, checked: checked)
            return ReasonLine(text: v.reason, basis: "\(mark) · \(source)")
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if diets.count > 1 {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(diets) { diet in
                        if let v = result.perDiet[diet] { DietMark(diet: diet, verdict: v.verdict) }
                    }
                }
                .padding(.bottom, 10)
            }
            // Strittig, aber ohne Folge für das Urteil: Das steht erst hier, nach dem Antippen.
            if result.isHint {
                Text(T("result.hints", result.displayName)).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.ink).padding(.bottom, 8)
            }
            ForEach(Self.reasons(result, diets: diets, checked: checked), id: \.self) { line in
                VStack(alignment: .leading, spacing: 6) {
                    Text(line.text).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.ink)
                    Text(line.basis).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                }
                .padding(.bottom, 6)
            }
            if !result.ingredient.note.isEmpty {
                Text(result.ingredient.note).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).padding(.bottom, 4)
            }
            if result.overridden {
                Text(T("result.overridden")).font(ZKStyle.text(15, weight: .semibold)).foregroundStyle(ZKStyle.ink)
            }
            FlowLayout(spacing: 20) {
                Button(T("result.knowmore"), action: onKnowMore).buttonStyle(ZKLinkButtonStyle())
                if let onLexicon { Button(T("result.lexicon"), action: onLexicon).buttonStyle(ZKLinkButtonStyle()) }
                if let onAsk { Button(T("result.ask"), action: onAsk).buttonStyle(ZKLinkButtonStyle()) }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ZKStyle.soft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .contain)
    }
}

/// Ergebnis als Bild zum Teilen: Produkt, Zustand je Ernährungsweise, Prüfdatum und Tabellenstand.
/// Nie ein Siegel, nie „halal“ als Urteil; der Hinweis steht immer mit auf der Karte.
struct ShareCard: View {
    let check: Check
    let profile: DietProfile
    let theme: Theme

    @MainActor static func render(_ check: Check, profile: DietProfile, theme: Theme) -> Image? {
        let renderer = ImageRenderer(content: ShareCard(check: check, profile: profile, theme: theme).environment(\.theme, theme))
        renderer.scale = 3
        return renderer.uiImage.map { Image(uiImage: $0) }
    }

    var body: some View {
        let reading = check.reading
        let results = reading.map { Rules.results(for: $0, overrides: check.overrides, profile: profile) } ?? []
        let status = Rules.status(check, profile: profile)
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                ProductThumb(data: check.photo, size: 64)
                VStack(alignment: .leading, spacing: 6) {
                    Text(check.displayName).font(ZKStyle.text(18, weight: .semibold)).foregroundStyle(ZKStyle.ink).lineLimit(2)
                    StatusMark(status: status)
                }
                Spacer(minLength: 0)
            }
            if let reading {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(profile.diets) { diet in
                        let product = Rules.product(diet, results: results, reading: reading)
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(diet.title).font(ZKStyle.text(15, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                            Text(product.headline).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                        }
                    }
                }
            }
            let allFlagged = results.filter { $0.worst != .fits }.sorted { $0.worst > $1.worst }
            let flagged = allFlagged.prefix(5)
            if !flagged.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(flagged)) { item in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            VerdictGlyph(verdict: item.worst, size: 14)
                            Text(item.listLabel).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.ink)
                        }
                    }
                    if allFlagged.count > flagged.count {
                        Text(T("names.more")).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ZKStyle.paper, in: RoundedRectangle(cornerRadius: ZKStyle.smallCorner, style: .continuous))
            }
            TracesText(reading: reading, size: 14)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("share.card.meta", check.date.fullDay, Lexicon.shared.version))
                    .font(ZKStyle.text(12, weight: .semibold)).foregroundStyle(ZKStyle.mute)
                Text(T("shelf.export.foot")).font(ZKStyle.text(11)).foregroundStyle(ZKStyle.mute)
                Text(T("result.allergy")).font(ZKStyle.text(11)).foregroundStyle(ZKStyle.mute)
            }
        }
        .padding(20)
        .background(ZKStyle.card, in: RoundedRectangle(cornerRadius: ZKStyle.corner, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: ZKStyle.corner, style: .continuous).strokeBorder(ZKStyle.line, lineWidth: 1))
        .padding(16)
        .frame(width: 392, alignment: .leading)
        .background(ZKStyle.paper)
        .environment(\.colorScheme, .light)
    }
}
