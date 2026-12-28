import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis-Karte nach dem Foto: Bild oben, eine Zahl mit „ca.“ und Circa-Hinweis (Entscheidung Niels 2.12.2026:
/// eine Zahl mit Circa-Hinweis; früher eine Spanne), die eine Rückfrage, änderbare Posten, Ergänzen und neu auswerten,
/// Tipp für mehr. Die Spanne wird weiter gerechnet und gespeichert, aber nicht gezeigt.
struct MealResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    /// GP-0371 (D8): für die Kerbe des Sollbereichs am kleinen Teller neben der Zahl.
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]

    let scan: ScanResult<MealAnalysis>

    /// Buchungs-Entwurf (V1): Mittel-Knopf = heute, Platz nach der Uhrzeit; aus „Eintragen“ oder einem Platz mit
    /// dessen Tag und Platz. Ein anderer Tag wird nur im Kopf gewählt, nie still gesetzt.
    @State private var draft: BookingDraft
    /// „Teller aufwerten“ erst nach der Wahl im Menü „…“ (Zugaben sind kein Muss).
    @State private var showBoost = ScreenshotSupport.showsBoost
    @State private var conflict: BookingConflict?
    /// K13: Mediathek-Foto, Zeitpunkt unbekannt: erst fragen, dann buchen oder zum Teller legen.
    @State private var askWhen: LibraryPhotoNext?
    @State private var choosesWhen = false
    @State private var adjustSum: SheetDay?
    /// Gebuchte Einträge (für „Heute ansehen“).
    @State private var savedIDs: [UUID] = []
    /// Neue Oberfläche: das eben eingetragene Gericht gleich merken (Lesezeichen, Branchenstandard).
    @Query private var favorites: [FavoriteMeal]

    init(scan: ScanResult<MealAnalysis>) {
        self.scan = scan
        _draft = State(initialValue: Z2EntryDay.photoDraft(day: PhotoTarget.day, slotID: PhotoTarget.slotID,
                                                             captured: PhotoTarget.captured,
                                                             fromLibrary: LibraryPhoto.asks(scan.images)))
        // GP-0206 (Belegfoto 4 „Ergebnis korrigieren“): Nur im Fotolauf mit `-shotCorrect YES` (Kern-Schalter) gleich das
        // Korrektur-Blatt „Mahlzeit ergänzen“ (neu auswerten) öffnen. Ohne das Startargument immer zu.
        _showCorrection = State(initialValue: Z2BelegShots.opensCorrection(scan.opensCorrectionForShot))
    }

    private var image: UIImage { scan.image }
    /// Bildschirmfotos `-shotEstimate plate|protein` (17a, 17b) zeigen ein Beispiel; sonst die Antwort der KI.
    private var analysis: MealAnalysis { EstimateShots.sample ?? scan.output }

    @State private var portion: Double = ScreenshotSupport.portion ?? 1
    /// „Gegessen statt serviert“ (G-17): Alles (vorausgewählt), etwa die Hälfte oder Menge ändern (Portionsregler).
    @State private var eaten: EatenShare = ScreenshotSupport.eatenShare ?? .all
    /// Zählt jedes „Menge ändern“, damit die Ansicht auch beim zweiten Tippen zum Portionsregler rollt.
    @State private var portionFocus = 0
    /// GP-0339: Vorschau „Eigener Ergebnis-Kopf“ (nur Stufe 2).
    @AppStorage(Z2PreviewFlags.resultHeadKey) private var previewResultHead = false
    private var ownHead: Bool { previewResultHead && Z2PhotoContrast.isStage2 }
    /// GP-0374: ab Werk in Stufe 2 das Foto über die ganze Breite und darüber ein Blatt mit Name, Zahl und Tagesteller.
    /// Erklärungen (Woran gemessen, Quelle) erst auf Tipp auf „Nährwerte, Öl, Zutaten“.
    private var usesSheet: Bool { Z2PhotoContrast.isStage2 && !ownHead && !saved }
    private var leadingHead: Bool { ownHead }
    /// GP-0383: „Nährwerte, Öl, Zutaten“ ist aufgeklappt.
    @State private var showsExplanation = false
    /// Zählt jedes „Menge und Zutaten“ (größte Schrift), damit die Seite zur Menge rollt.
    @State private var amountFocus = 0
    /// Die Seite ist aus der Ruhelage gerollt.
    @State private var isScrolled = false
    /// GP-0382: gemessene Höhen, damit unter dem festen Knopf keine angeschnittene Karte hervorschaut (`foldGap`).
    @State private var pageBottom: CGFloat = 0
    @State private var barHeight: CGFloat = 0
    @State private var headHeight: CGFloat = 0
    @State private var figureHeight: CGFloat = 0
    @ScaledMetric(relativeTo: .largeTitle) private var bigKcal: CGFloat = 64
    /// Das Foto ist hochgerollt: die runden Knöpfe bekommen einen deckenden Grund.
    @State private var photoGone = false
    /// GP-0376: „8 Zutaten prüfen“ öffnet die Seite „Stimmen die Mengen?“ (`Z2ItemsPage`).
    @State private var showsItems = false
    /// Auf jener Seite „Zutat ergänzen“ gewählt: das Blatt öffnet sich, sobald sie zu ist.
    @State private var addsAfterItems = false
    /// GP-0385: Das Foto steht frei; der Teller liegt darunter auf dem Blatt. Mit zugeklappter Ölfrage bleibt alles bis zum
    /// Circa-Hinweis über dem Auslauf.
    static let photoHeight: CGFloat = 232
    /// In größter Schrift kein Fotostreifen: Das Foto liegt dort als Stück auf dem Teller (vorher ein Balken mit harter Kante).
    private var shownPhotoHeight: CGFloat { typeSize.isAccessibilitySize ? 0 : Self.photoHeight }
    /// Abstand über dem Namen auf dem Blatt.
    static let sheetTop: CGFloat = 24
    /// Weicher Auslauf über dem festen Knopf.
    static let footFade: CGFloat = 24
    private var fadeHeight: CGFloat { typeSize.isAccessibilitySize ? 48 : Self.footFade }
    /// Der Tagesteller steht auf dem Blatt rechts neben Name und Zahl, frei von Foto und Knöpfen; in größter Schrift darüber.
    static let plateSide: CGFloat = 160
    /// GP-0386: Das neue Stück liegt deutlich größer über dem Teller; darunter bleibt Platz für seinen Überstand.
    static let pulledScale: CGFloat = 1.3
    static let pullDistance: CGFloat = 9
    static let plateOverhang: CGFloat = 12
    static let largeTypePlateSide: CGFloat = 112
    /// GP-0386: Erst die Menge, dann das Öl. Die Ölfrage liegt in der Zeile „Nährwerte, Öl, Zutaten“ und klappt auf, sobald die
    /// Menge gewählt ist.
    @State private var showsFatChoices = false
    /// Testprotokoll Tiefensensor: dieses Ergebnis ist schon festgehalten (Kennung des Motivs).
    @State private var testLogged = false
    @State private var testMotifID: UUID?
    @State private var name: String = ""
    /// Bildschirmfotos: `-shotFat little` zeigt die Fettfrage schon beantwortet (Urteil Aufgaben-1, Aufgabe b).
    @State private var fat: HiddenFat? = ScreenshotSupport.fatShot
    /// Die eine Rückfrage je Teller (Portion oder Fett): offen, beantwortet oder übersprungen.
    @State private var questionState: QuestionState = ScreenshotSupport.fatShot != nil ? .answered
        : (ScreenshotSupport.fatUnknownShot ? .skipped : .open)
    @State private var portionAnswer: PortionAnswer?
    /// Antwort auf die Frage nach der Teller- oder Schüsselgröße (Rezept-Fassung 6).
    @State private var plateAnswer: PlateSizeAnswer?
    @State private var excluded: Set<Int> = []
    /// Paket P1 Nr. 2: geänderte Grammzahl je Zutat (Index → Gramm je ganzer Portion, `ItemGrams`).
    @State private var gramEdits: [Int: Double] = [:]
    @State private var gramTarget: Int = -1
    @State private var gramText = ""
    @State private var showsGramEditor = false
    @State private var saved = false
    /// Gewählte Zugaben („Teller aufwerten“), werden beim Speichern als eigene Einträge angelegt.
    @State private var boosts: Set<String> = []
    @State private var celebrate = false
    @State private var showCorrection = false
    /// GP-0225: Zeitpunkt, zu dem das Ergebnis vorlag (Stand der Schätzung).
    @State private var analyzedAt = Date()
    @State private var shareImage: Image?
    /// Nach der ersten gespeicherten Mahlzeit einmal fragen, ob GainPlate erinnern soll (Urteil Runde 1, Punkt 7).
    @State private var askReminder = ScreenshotSupport.asksReminder
    @AppStorage("gain.reminders.asked") private var remindersAsked = false
    @AppStorage("gain.reminders.meals") private var mealReminders = false
    /// „Das esse ich nicht“ aus dem Profil: nie als Zugabe vorschlagen (G-A19).
    @AppStorage(FoodExclusion.storageKey) private var exclusionsRaw = ""
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    /// Platz, in den gebucht wurde („Eingetragen in Mittag“).
    @State private var savedSlotName: String = ""
    /// Beleg: „Heute · Mittag“ und der gebuchte Wert, festgehalten beim Buchen.
    @State private var savedTargetText: String = ""
    @State private var savedKcalText: String = ""
    /// GP-0345: erste Mahlzeit überhaupt gebucht (Beleg bleibt länger stehen, mit einem ruhigen Satz).
    @State private var firstMealBooked = false

    /// Zentrale Schutzprüfung (V3, `photoResult`): zahlenarm und Schutzfall ohne Energiewerte; Name, Teile und Menge bleiben.
    private var showsNumbers: Bool {
        let state = GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
        return ProtectionGate.showsNumbers(.photoResult, state)
    }

    private var confidence: Confidence { Confidence(analysis.confidence) }
    /// Welche eine Frage dieser Teller bekommt (oder keine).
    private var question: PlateQuestion { PlateQuestion.pick(for: analysis, includingSmallPortions: true) }
    /// Angezeigte Stufe, passend zur Breite der Spanne: ohne Antwort auf die Frage „niedrig“ statt „mittel“.
    private var shownConfidence: Confidence { span.shown }

    /// Posten, die der Nutzer nicht abgewählt hat.
    private var includedItems: [MealItem] {
        ItemGrams.apply(gramEdits, to: analysis.items).enumerated().filter { !excluded.contains($0.offset) }.map(\.element)
    }

    /// Gezählte Menge je fotografierter Menge: Portion mal gegessener Anteil.
    private var amount: Double { portion * eaten.factor }

    /// Summe der gewählten Posten mal Portion, plus Öl/Butter laut Antwort, mal gegessener Anteil (G-17).
    private var scaled: Nutrients {
        let base: Nutrients
        if analysis.items.isEmpty {
            base = analysis.total
        } else {
            base = includedItems.reduce(into: Nutrients.zero) { sum, item in
                sum.kcal += item.kcal; sum.protein += item.protein; sum.carbs += item.carbs; sum.fat += item.fat
            }
        }
        let extra = fat ?? HiddenFat.none
        let served = Nutrients(
            kcal: base.kcal * portion + extra.extraKcal,
            protein: base.protein * portion,
            carbs: base.carbs * portion,
            fat: base.fat * portion + extra.extraFat
        )
        return EatenShare.scale(served, by: eaten.factor)
    }

    private var span: PlateSpan {
        MealEstimate.plateSpan(kcal: scaled.kcal, protein: scaled.protein, confidence: confidence,
                               mixedDish: analysis.mixedDish, question: question, state: questionState,
                               proteinConfidence: MealEstimate.proteinConfidence(of: analysis))
    }

    private var range: (low: Double, high: Double) { (span.low, span.high) }

    private var proteinRange: (low: Double, high: Double) { (span.proteinLow, span.proteinHigh) }

    /// Frage noch offen: Spanne blasser zeigen, bis die Antwort (oder „Weiß ich nicht“) kommt.
    private var questionOpen: Bool { question != .none && questionState == .open }

    var body: some View {
        ZStack {
            content
            if celebrate { ConfettiView() }
        }
        .surfaceScreenBackground()
        .environment(draft)
        .onAppear {
            // Ziel aus „Eintragen“ ist übernommen; der nächste Mittel-Knopf startet wieder bei heute.
            _ = PhotoTarget.take()
            name = analysis.mealName
            // GP-0272: aus einer Karte geöffnet zählt die Aufnahmezeit als „Stand“, nicht das Öffnen.
            if let started = Z2CardBook.takeResumedStart() { analyzedAt = started }
            // Ein Ergebnis ist da: kein Rettungsweg beim Schließen (G-16).
            ScanRescue.shared.draft.resultShown()
            // Nur Bildschirmfotos (`-shotBook YES`): wie ein Tipp auf „Ins Tagebuch eintragen“, echte Buchung.
            if ScreenshotSupport.booksResult {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { save() }
            } else if Z2CardBook.takeBookingRequest() {
                // GP-0266: „Ins Tagebuch eintragen“ auf der Karte; die Werte standen dort schon. Dieselbe Buchung wie der Knopf hier.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { save() }
            }
        }
        .onChange(of: analysis) { _, new in
            ScanRescue.shared.draft.resultShown()
            // Nach „Ergänzen und neu auswerten“: neue Posten, Auswahl und Rückfrage zurücksetzen (die Frage kann eine andere sein).
            name = new.mealName
            excluded = []
            gramEdits = [:]
            questionState = .open
            showsFatChoices = false
            fat = nil
            if portionAnswer != nil || plateAnswer != nil { portion = 1 }
            portionAnswer = nil
            plateAnswer = nil
        }
        .sheet(isPresented: $showCorrection) {
            CorrectionSheet(
                title: T("correct.title"),
                fields: [
                    CorrectionField(label: T("correct.meal"), value: analysis.mealName),
                    CorrectionField(label: T("correct.items"), placeholder: T("correct.items.ph"),
                                    value: analysis.items.map { "\($0.name) \($0.grams.whole) g" }.joined(separator: ", "))
                ]
            ) { changes in
                scan.reanalyze(changes)
            }
        }
        .fullScreenCover(isPresented: $showsItems, onDismiss: {
            guard addsAfterItems else { return }
            addsAfterItems = false
            showCorrection = true
        }) {
            Z2ItemsPage(image: image, items: analysis.items, amount: amount, showsNumbers: showsNumbers,
                        edits: gramEdits, excluded: excluded,
                        onAdd: scan.canReanalyze ? { addsAfterItems = true; showsItems = false } : nil,
                        onApply: { edits, out in
                            withAnimation(.snappy) {
                                gramEdits = edits
                                excluded = out
                            }
                        })
        }
        .sheet(item: $adjustSum) { target in
            DaySummarySheet(day: target.day)
        }
        .libraryPhotoQuestion($askWhen, target: whenText, onKeep: { next in
            draft.asksWhen = false
            // Erst wenn die Frage zu ist: Der Konfliktfall kann gleich die nächste Rückfrage zeigen.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                switch next {
                case .book: save()
                case .plate: addToPlate()
                }
            }
        }, onChoose: { choosesWhen = true })
        .sheet(isPresented: $choosesWhen, onDismiss: {
            draft.asksWhen = false
            draft.showsTime = true
        }) {
            BookingTargetSheet(draft: draft)
        }
        .bookingConflictDialog($conflict, onBook: { resolution in
            book(resolution: resolution)
        }, onAdjustSum: { day in
            adjustSum = SheetDay(day: day)
        })
    }

    private var content: some View {
        ScrollViewReader { proxy in
        ZStack(alignment: .top) {
        pageMeter
        ScrollView {
            if usesSheet {
                sheetPage
            } else {
            // Reihenfolge (Urteil Aufgaben-1, Abschnitt 6): Status und Ziel, was erkannt wurde, die eine Zahl mit „ca.“,
            // Menge, Fett, dann die eine Aktion unten. Das Foto ist klein, damit Menge und Fettfrage ohne Rollen sichtbar sind.
            VStack(spacing: GPSpace.outer) {
                topBar
                compactHeader
                if saved {
                    // Nach der Buchung ein kurzer Beleg statt des verblassten Formulars (Gegenlesen Aufgaben-2, 4).
                    receiptCard
                    MedicalDisclaimer()
                } else {
                    draftBody
                }
            }
            .padding(.horizontal, GPSpace.outer)
            .padding(.bottom, Z2PhotoContrast.bottomPadding(base: GPSpace.section, stage2: Z2PhotoContrast.isStage2))
            // Paket P7 (Nr. 37): Ergebnis im Foto-Ablauf des Kerns auf dem iPad als lesbare Spalte (eigene Ansicht der App).
            .gpReadableWidth()
            }
        }
        .coordinateSpace(name: Z2SheetTop.space)
        .ignoresSafeArea(edges: usesSheet && !typeSize.isAccessibilitySize ? .top : [])
        // Bedienungshilfen-Größen: eine deckende Kopfleiste, unter der alles durchrollt; nichts steht je unter der Uhrzeit.
        .safeAreaInset(edge: .top, spacing: 0) {
            if usesSheet, typeSize.isAccessibilitySize { solidBar.z2OnHeight { barHeight = $0 } }
        }
        if usesSheet, !typeSize.isAccessibilitySize { floatingBar }
        }
        .safeAreaInset(edge: .bottom) { actions }
        .onChange(of: portionFocus) { _, _ in
            withAnimation(.snappy) { proxy.scrollTo("portion", anchor: .center) }
        }
        .onChange(of: amountFocus) { _, _ in
            withAnimation(.snappy) { proxy.scrollTo(Self.amountID, anchor: .top) }
        }
        // GP-0209: nur im Fotolauf (`-shotScrollTo`), damit Belegfoto 3 das ganze Ergebnis bis zum Ende zeigt.
        .onAppear {
            guard let target = Z2ResultScrollShot.target() else { return }
            // Die Zutaten haben ihre eigene Seite.
            if usesSheet, target == Z2ResultScrollShot.itemsID {
                showsItems = true
                return
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { proxy.scrollTo(target, anchor: .top) }
        }
        }
    }

    // MARK: GP-0374 Blatt über dem Foto

    /// Misst, wo der feste Fuß beginnt: von der Oberkante des Bildschirms, in größter Schrift ab der Uhrzeit.
    private var pageMeter: some View {
        let isLarge: Bool = typeSize.isAccessibilitySize
        return GeometryReader { geo in
            let bottom: CGFloat = geo.size.height + (isLarge ? 0 : geo.safeAreaInsets.top)
            Color.clear
                .onAppear { pageBottom = bottom }
                .onChange(of: bottom) { _, new in pageBottom = new }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// GP-0382: Fehlt dem ersten Bild nur wenig bis zum festen Fuß, rückt das Folgende ganz darunter, statt angeschnitten
    /// durchzuschimmern. `room` = Platz bis zum Fuß, `used` = was davon belegt ist. Auf dem iPad ist genug Platz: kein Abstand.
    static func foldGap(room: CGFloat, used: CGFloat, limit: CGFloat = 260) -> CGFloat {
        let free: CGFloat = room - used
        return used > 0 && free > 0 && free <= limit ? free : 0
    }

    /// Platz auf dem Blatt bis zum Fuß.
    private var sheetRoom: CGFloat {
        pageBottom - (typeSize.isAccessibilitySize ? barHeight : 0) - shownPhotoHeight - Self.sheetTop
    }

    private var sheetPage: some View {
        VStack(spacing: 0) {
            if !typeSize.isAccessibilitySize { sheetPhoto }
            sheetBody
                .padding(.horizontal, 20)
                .padding(.top, Self.sheetTop)
                // Die letzte Zeile bleibt über dem Auslauf lesbar.
                .padding(.bottom, GPSpace.section + fadeHeight)
                .gpReadableWidth()
                .frame(maxWidth: .infinity)
                .background(SurfaceStyle.current.background.color,
                            in: UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous))
                .background(GeometryReader { geo in
                    Color.clear.preference(key: Z2SheetTop.self, value: geo.frame(in: .named(Z2SheetTop.space)).minY)
                })
                .padding(.top, typeSize.isAccessibilitySize ? 0 : -44)
        }
        .onPreferenceChange(Z2SheetTop.self) { top in
            let gone: Bool = top < 130
            if gone != photoGone { photoGone = gone }
            let moved: Bool = top < shownPhotoHeight - 24
            if moved != isScrolled { isScrolled = moved }
        }
    }

    private var sheetPhoto: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .frame(maxWidth: .infinity)
            .frame(height: shownPhotoHeight + 44)
            .clipped()
            // Uhrzeit und Akku bleiben auf jedem Foto lesbar.
            .overlay(alignment: .top) {
                LinearGradient(stops: [.init(color: SurfaceStyle.current.background.color.opacity(0.92), location: 0),
                                       .init(color: SurfaceStyle.current.background.color.opacity(0.8), location: 0.6),
                                       .init(color: SurfaceStyle.current.background.color.opacity(0), location: 1)],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: 76)
            }
            // Ein hohes Foto ragt unsichtbar über den Rahmen und finge sonst Tipps auf „Schließen“ ab.
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// Schließen und „…“ bleiben oben stehen.
    private var floatingBar: some View {
        topBar
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
            .background {
                if photoGone {
                    SurfaceStyle.current.background.color
                        .ignoresSafeArea(edges: .top)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(SurfaceStyle.current.cardBorder.color).frame(height: 1)
                        }
                }
            }
    }

    /// Dieselben zwei Knöpfe auf deckendem Grund (Bedienungshilfen-Größen).
    private var solidBar: some View {
        topBar
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
            .background { SurfaceStyle.current.background.color.ignoresSafeArea(edges: .top) }
    }

    /// GP-0383: Name, Teller, Zahl, Restbedarf, Menge, die offene Frage; Nährwerte, Zutaten und Genauigkeit liegen in der einen
    /// aufklappbaren Zeile. Alles Weitere beginnt unter dem festen Knopf.
    private var sheetBody: some View {
        let isLarge: Bool = typeSize.isAccessibilitySize
        let spacing: CGFloat = isLarge ? 24 : 18
        return VStack(alignment: .leading, spacing: spacing) {
            sheetHead(spacing: spacing)
                .z2OnHeight { headHeight = $0 }
                .padding(.bottom, isLarge ? 0 : Self.foldGap(room: sheetRoom, used: headHeight))
            VStack(alignment: .leading, spacing: 14) { resultDetails }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func sheetHead(spacing: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: spacing) {
            sheetTitle
            // GP-0377: Die Menge ist direkt wählbar; eine kleine Schätzung bekommt dazu „Kleiner Teller“.
            if analysis.isFood {
                VStack(alignment: .leading, spacing: 12) {
                    eatenRow
                    // Der Regler erst nach „Andere“.
                    if eaten == .custom { portionCard.id("portion") }
                }
                .id(Self.amountID)
            }
            // Portion und Tellergröße stehen offen da und bleiben nach der Antwort an ihrer Stelle; das Öl steht unter den Nährwerten.
            if question != .none, question != .fat { questionCard }
            detailsBlock
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private static let amountID = "gp383.amount"

    private var sheetTitle: some View {
        let isLarge: Bool = typeSize.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 8) {
                if isLarge {
                    sheetPlate
                    nameField
                    sheetFigure
                } else {
                    HStack(alignment: .center, spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            nameField
                            sheetFigure
                        }
                        sheetPlate.padding(.bottom, sheetPlateDay == nil ? 0 : Self.plateOverhang)
                    }
                }
                sheetAfter
            }
            .z2OnHeight { figureHeight = $0 }
            .padding(.bottom, isLarge && showsNumbers ? Self.foldGap(room: sheetRoom, used: figureHeight) : 0)
            BookingDayOffer()
        }
    }

    private var nameField: some View {
        TextField(T("result.name"), text: $name, axis: .vertical)
            .font(.title2.weight(.semibold))
            .foregroundColor(SurfaceStyle.current.primaryText.color)
            .lineLimit(1...3)
            // Der Name lässt der Zahl und dem Satz darunter den Platz im ersten Bild.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    // MARK: GP-0386 Nährwerte, Öl, Zutaten

    /// Eine Zeile mit den Nährwerten darunter; aufgeklappt Öl, Zutaten, Spanne, Rechenweg und Quelle. Der Circa-Hinweis steht
    /// immer da (Entscheidung Niels 2.12.2026), zugeklappt kurz, offen in ganzer Länge.
    private var detailsBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            detailsRow
            if question == .fat, fatIsOpen || showsExplanation { fatCard }
            if showsExplanation {
                itemsLink
                if showsNumbers,
                   let rangeLine = Z2PhotoRange.line(low: range.low, high: range.high, enabled: Z2PhotoRange.isOn(), showsOrigin: false) {
                    Text(rangeLine)
                        .font(.callout)
                        .foregroundColor(SurfaceStyle.current.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                VStack(alignment: .leading, spacing: 8) { explanation }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „8 Zutaten erkannt“, wo keine Zahlen stehen; sonst nehmen die Nährwerte diesen Platz ein.
    private var detailsSummary: String {
        guard !analysis.items.isEmpty else { return "" }
        switch analysis.items.count - excluded.count {
        case ..<1: return T("gp376.items.none")
        case 1: return T("gp376.items.count.one")
        default: return T("gp376.items.count", analysis.items.count - excluded.count)
        }
    }

    private var detailsTitleKey: String {
        if question == .fat { return showsNumbers ? "gp386.details.oil" : "gp386.details.oil.plain" }
        return showsNumbers ? "gp383.details.title" : "gp383.details.plain"
    }

    private var detailsRow: some View {
        let style: SurfaceStyle = SurfaceStyle.current
        let summary: String = detailsSummary
        return Button {
            Haptics.tick()
            withAnimation(.snappy) {
                showsExplanation.toggle()
                // Zuklappen räumt auch die Ölfrage weg; eine gegebene Antwort bleibt sichtbar.
                if !showsExplanation { showsFatChoices = false }
            }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(T(detailsTitleKey))
                        .font(GPText.section.font)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: showsExplanation ? "chevron.up" : "chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(style.secondaryText.color)
                        .accessibilityHidden(true)
                }
                if showsNumbers { macroChips }
                if !showsExplanation {
                    if !showsNumbers, !summary.isEmpty {
                        Text(summary)
                            .font(.subheadline)
                            .foregroundColor(style.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if showsNumbers {
                        Text(T(ApproxDisplay.isSmallShown(scaled.kcal) ? "gp382.accuracy.small" : "gp382.accuracy.short"))
                            .font(.footnote)
                            .foregroundColor(hintColor)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(showsExplanation ? .isSelected : [])
    }

    // MARK: GP-0383 Hinweis in größter Schrift

    /// In größter Schrift füllen Name, Zahl und Satz das erste Bild; über dem festen Knopf steht dann, was darunter kommt.
    private var showsBelowHint: Bool {
        usesSheet && typeSize.isAccessibilitySize && showsNumbers && analysis.isFood && !askReminder
    }

    /// Nach dem ersten Rollen nur noch unsichtbar: So behält der Fuß seine Höhe, und nichts springt.
    private var belowHint: some View {
        Button {
            Haptics.tick()
            amountFocus += 1
        } label: {
            Label(T("gp383.below"), systemImage: "chevron.down")
                .font(.body.weight(.semibold))
                .foregroundColor(SurfaceStyle.current.accentTint.color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Ohne Zahlen (Schutzfall, zahlenarm) kein Teller.
    private var sheetPlateDay: Z2PlateDay? { showsNumbers ? resultPlate : nil }

    /// Der Tag mit dieser Mahlzeit als kräftigem, herausgezogenem Stück.
    @ViewBuilder private var sheetPlate: some View {
        if let plate = sheetPlateDay {
            Z2PlateRing(plate: plate, side: typeSize.isAccessibilitySize ? Self.largeTypePlateSide : Self.plateSide,
                        photos: platePhotos, highlighted: Self.newMealID, showsGoal: true, pulled: Self.newMealID,
                        pullDistance: Self.pullDistance, pulledScale: Self.pulledScale)
                // In großer Schrift steht der Name darunter: Das herausgezogene Stück hält Abstand.
                .padding(.bottom, typeSize.isAccessibilitySize ? Self.pullDistance : 0)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Die Kalorien als einzige große Zahl; die Spanne steht in der aufklappbaren Zeile. Ohne Zahlen (Schutzfall, zahlenarm) nichts.
    @ViewBuilder private var sheetFigure: some View {
        if showsNumbers {
            figureText.lineLimit(1).minimumScaleFactor(0.45)
                .contentTransition(.numericText())
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(ResultWording.mainLine(eaten: eaten, portion: portion, kcal: scaled.kcal))
                .accessibilityValue([afterLine, showsVeryRough ? T("one.rough") : nil].compactMap { $0 }.joined(separator: " "))
                .accessibilityHint(resultHint)
        }
    }

    /// Unter Name, Zahl und Teller über die ganze Breite: was die Zahl für den Tag heißt.
    @ViewBuilder private var sheetAfter: some View {
        if showsNumbers {
            VStack(alignment: .leading, spacing: 4) {
                // GP-0381: Was die Zahl für den Tag heißt, steht direkt unter ihr und vor allem Kleinen.
                if let after = afterLine {
                    Text(after)
                        .font(typeSize.isAccessibilitySize ? Font.body : Font.subheadline.weight(.medium))
                        // Größte Schrift: so groß, dass der ganze Satz über dem festen Knopf steht.
                        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                        .foregroundColor(SurfaceStyle.current.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if showsVeryRough {
                    Label(T("one.rough"), systemImage: "exclamationmark.circle")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(hintColor)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // Steht schon im Vorlesetext der Zahl.
            .accessibilityHidden(true)
            if smallShown && eaten != .custom { amountYourselfButton }
        }
    }

    /// „ca. 620 kcal“ in einer Zeile: die Zahl groß, das „ca.“ und die Einheit klein, nie allein umgebrochen.
    private var figureText: Text {
        let parts = Z2FigureParts.split(resultKcalText)
        let style: SurfaceStyle = SurfaceStyle.current
        let size: CGFloat = min(bigKcal, 96)
        let lead: Text = Text(verbatim: parts.lead).font(.system(size: size * 0.4)).foregroundColor(style.secondaryText.color)
        let number: Text = Text(verbatim: parts.number).font(.system(size: size, weight: .light)).tracking(-2)
            .foregroundColor(style.primaryText.color)
        let unit: Text = Text(verbatim: "\u{00A0}" + parts.unit).font(.body).foregroundColor(style.secondaryText.color)
        return lead + number + unit
    }

    /// „Tofu, Soße und Öl, Brokkoli und 5 mehr“: die Zutaten mit den meisten Kalorien zuerst, „1 mehr“ gibt es nicht.
    static func found(_ names: [String], first: Int = 3) -> String {
        // „Tofu, gebraten“ heißt hier nur „Tofu“, sonst liest sich die Zubereitung wie eine eigene Zutat.
        let short: [String] = names.map { $0.split(separator: ",").first.map(String.init) ?? $0 }
        guard short.count > first + 1 else { return short.joined(separator: ", ") }
        return T("gp375.found.more", short.prefix(first).joined(separator: ", "), short.count - first)
    }

    private var countedNames: [String] {
        let order: [Int] = Z2ItemAmounts.order(analysis.items).filter { !excluded.contains($0) }
        return order.map { analysis.items[$0].name }
    }

    /// „8 Zutaten prüfen“ unter den Namen der Zutaten öffnet die Seite mit allen Mengen.
    static func itemsText(_ count: Int) -> String {
        switch count {
        case ..<1: return T("gp376.items.none")
        case 1: return T("gp377.items.check.one")
        default: return T("gp377.items.check", count)
        }
    }

    @ViewBuilder private var itemsLink: some View {
        if !analysis.items.isEmpty {
            Button {
                Haptics.tick()
                showsItems = true
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    if !countedNames.isEmpty {
                        Text(Self.found(countedNames))
                            .font(.callout)
                            .foregroundColor(SurfaceStyle.current.primaryText.color)
                    }
                    itemsLinkText
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Self.itemsText(analysis.items.count - excluded.count))
            .accessibilityValue(countedNames.joined(separator: ", "))
        }
    }

    private var itemsLinkText: some View {
        let words: Text = Text(Self.itemsText(analysis.items.count - excluded.count))
        let arrow: Text = Text(Image(systemName: "chevron.right")).font(.footnote)
        return (words + Text(verbatim: "\u{00A0}") + arrow)
            .font(.callout.weight(.semibold))
            .foregroundColor(SurfaceStyle.current.accentTint.color)
    }

    /// „geschätzt, nicht gewogen“, Grund der Unsicherheit und Quelle mit Stand.
    @ViewBuilder private var explanation: some View {
        Text(resultHint)
            .font(.footnote)
            .foregroundColor(hintColor)
            .fixedSize(horizontal: false, vertical: true)
        if let reason = confidenceReason {
            Text(reason)
                .font(.footnote)
                .foregroundColor(hintColor)
                .fixedSize(horizontal: false, vertical: true)
        }
        if question == .fat {
            Text(analysis.hiddenFat == "likely" ? T("fat.hint.likely") : T("fat.hint"))
                .font(.footnote)
                .foregroundColor(hintColor)
                .fixedSize(horizontal: false, vertical: true)
        }
        SourceNote(.estimated, source: Z2ResultSource.source(), asOf: analyzedAt)
    }

    /// Fotos der Stücke auf dem Teller; das neue Stück trägt das eben gemachte Foto.
    private var platePhotos: [UUID: UIImage] {
        var out: [UUID: UIImage] = [Self.newMealID: image]
        for meal in meals.on(draft.day) {
            if let photo = Z2PlateImages.mini(id: meal.id, load: { meal.photo }) { out[meal.id] = photo }
        }
        return out
    }

    /// „Danach fehlen noch 1.090 kcal bis zum Zielbereich.“; nur mit Zahlen und Zielbereich.
    private var afterLine: String? {
        guard showsNumbers, analysis.isFood, Z2TargetRange.isOn(),
              let target = Z2TargetRange.current(plan: planStore.plan, latest: Z2TargetRange.weighing(weights.first),
                                                 protection: false) else { return nil }
        let before: Double = meals.on(draft.day).filter { !savedIDs.contains($0.id) }.totals.kcal
        let total: Double = Z2OneCount.shownKcal(before + MealEstimate.rounded(scaled.kcal), hasEstimates: true)
        switch Z2TargetRange.position(eaten: total, in: target) {
        case .below: return Z2Units.sentence("gp374.result.after", Z2Balance.energy(target.low - total))
        case .inside: return T("gp374.result.after.inside")
        case .above: return Z2Units.sentence("gp374.result.after.over", Z2Balance.energy(total - target.high))
        }
    }

    /// Der Entwurf vor der Buchung: Ziel, die eine Zahl für den gewählten Anteil, Menge, Fettfrage, Posten.
    @ViewBuilder
    private var draftBody: some View {
                BookingHeader()
                VStack(spacing: 10) {
                    // Eine Zahl mit „ca.“ statt einer Spanne, ohne Stufe hoch/mittel/niedrig (Entscheidung Niels
                    // 2.12.2026: eine Zahl mit Circa-Hinweis). Die Spanne bleibt intern gespeichert. Zahlenarm und im
                    // Schutzfall ohne Energiewerte (V3).
                    if showsNumbers {
                        approxNumbers
                            // Bis zur Antwort blasser: die Zahl ist noch grob, solange die Frage offen ist (Prüfer-Bedingung).
                            .opacity(Z2PhotoContrast.figureOpacity(questionOpen: questionOpen, stage2: Z2PhotoContrast.isStage2))
                    }
                    if questionOpen {
                        Label(T("q.open.hint"), systemImage: "arrow.down.circle")
                            .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    // Menge vor der Fettfrage, beides vor der einen Aktion (nicht hinter der festen Leiste).
                    if analysis.isFood { eatenRow }
                    // Die eine Frage steht direkt darunter: Bei „niedrig“ zuerst die Frage, nicht eine geratene Zahl.
                    questionCard
                    // Grund der Unsicherheit (ohne Stufe), damit man ihn auf dem Foto nachprüfen kann.
                    if let reason = confidenceReason {
                        Text(reason)
                            .font(GPText.caption.font)
                            .foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    // Der Regler erst nach „Menge ändern“: bei „Hälfte“ stünde sonst „Portion 1 ×“ daneben.
                    if eaten == .custom { portionCard.id("portion") }
                    // GP-0225 (A13): Quelle (KI-Dienst) und Stand (Zeitpunkt der Auswertung) bei „geschätzt“.
                    SourceNote(.estimated, source: Z2ResultSource.source(), asOf: analyzedAt)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                if showsNumbers { macroChips }
                resultDetails
    }

    /// Alles unter der Hauptzahl, in beiden Anordnungen gleich.
    @ViewBuilder
    private var resultDetails: some View {
                // DA-Z2-0016: Gesundheitswert je Mahlzeit (nur Stufe 2; nie im Schutzfall, nie zahlenarm).
                if analysis.isFood,
                   Z2MealScore.isAvailable(.photoResult, gate: GateState(status: CareStatus.current(plan: planStore.plan),
                                                                         fewNumbersChosen: fewNumbers)),
                   let result = Z2MealScore.score(Z2MealScore.input(scaled)) {
                    if ownHead {
                        // GP-0339: Gesundheitswert als Satzzeile statt eigener Karte.
                        Z2MealScoreLine(result: result)
                    } else {
                        Z2MealScoreCard(result: result)
                    }
                }
                // Bei Essstörung kein „iss mehr“: weder Zunehm-Tipp noch „Teller aufwerten“ (G-14).
                if !analysis.gainTip.isEmpty && NewSurfaceWording.allowsEatMoreNudges(plan: planStore.plan, newSurface: NewSurface.isOn) { tipCard }
                if showBoost && analysis.isFood && NewSurfaceWording.allowsEatMoreNudges(plan: planStore.plan, newSurface: NewSurface.isOn) { boostCard }
                // Mit dem Blatt stehen die Zutaten auf ihrer eigenen Seite (`Z2ItemsPage`).
                if !usesSheet { itemsCard.id(Z2ResultScrollShot.itemsID) }
                // Rückmeldung (Entscheidung 2.12.2026): ein Tipp, bleibt auf dem iPhone.
                if analysis.isFood && !scan.isDemo {
                    EstimateFeedbackRow(kcalShown: scaled.kcal, question: question.rawValue)
                }
                // Bildschirmfotos (`-shotScan`) zeigen die App wie im echten Gebrauch; sonst ehrlich als Beispiel markiert.
                if scan.isDemo && !UserDefaults.standard.bool(forKey: "shotScan") { DemoPill() }
                MedicalDisclaimer().id(Z2ResultScrollShot.endID)
    }

    /// Buchungsbeleg: Platz, Anteil und Wert (mit „ca.“, Messlatte 38a), Herkunft „Foto-Schätzung, eingetragen“.
    /// Änderungen nur über „Eintrag berichtigen“ (öffnet den Eintrag im Tagebuch), keine aktiven Entwurfsregler mehr.
    private var receiptCard: some View {
        SurfaceOrCard(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Label(savedSlotName.isEmpty ? T("astra1.result.logged") : T("astra2.res.receipt.title", savedSlotName),
                      systemImage: "checkmark.circle.fill")
                    .font(GPText.section.font)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                LabeledContent(T("astra2.res.receipt.slot"), value: savedTargetText)
                LabeledContent(T("astra2.res.receipt.share"), value: ResultWording.shareText(eaten: eaten, portion: portion))
                if showsNumbers {
                    LabeledContent(T("astra2.res.receipt.value"), value: savedKcalText)
                        .monospacedDigit()
                }
                Text(ResultWording.bookedOrigin)
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                // Im Schutzfall kein Satz, der zum nächsten Eintrag anstößt (wie bei Erinnerungen, G-A18).
                if firstMealBooked, Protection.offersReminders(plan: planStore.plan) {
                    Text(T("gp345.first.meal"))
                        .font(GPText.body.font)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if NewSurface.isOn, savedIDs.count == 1, let id = savedIDs.first,
                   let meal = meals.first(where: { $0.id == id }) {
                    let isSaved: Bool = Favorites.isFavorite(meal, in: favorites)
                    Button {
                        Favorites.toggle(meal, favorites: favorites, in: context)
                    } label: {
                        Label(isSaved ? T(Stage2Wording.key("ns.detail.unsave")) : T(Stage2Wording.key("ns.detail.save")),
                              systemImage: isSaved ? "bookmark.fill" : "bookmark")
                            .frame(minHeight: 44)
                    }
                    .font(GPText.section.font)
                    .foregroundStyle(.primary)
                }
                if let id = savedIDs.first {
                    Button {
                        DiaryFocus.shared.open(entry: id, day: draft.day)
                        scan.close()
                    } label: {
                        Label(T("astra2.res.receipt.fix"), systemImage: "pencil")
                            .frame(minHeight: 44)
                    }
                    .font(GPText.section.font)
                    .foregroundStyle(.primary)
                }
            }
            .font(GPText.body.font)
        }
    }

    private var confidenceReason: String? {
        var parts: [String] = []
        if !analysis.confidenceReason.isEmpty { parts.append(analysis.confidenceReason) }
        if analysis.mixedDish { parts.append(T("result.mixed")) }
        // Woran die KI die Größe gemessen hat (Gabel, Hand, Tellerrand), damit man es auf dem Foto nachprüfen kann.
        if let anchor = analysis.sizeAnchor?.trimmingCharacters(in: .whitespacesAndNewlines), !anchor.isEmpty {
            parts.append(T("result.anchor", anchor))
        }
        if !analysis.note.isEmpty, analysis.note != analysis.confidenceReason { parts.append(analysis.note) }
        // Übersprungen: sagen, warum die Spanne breiter ist.
        if questionState == .skipped {
            switch question {
            case .fat: parts.append(T("q.skipped.fat"))
            case .plate: parts.append(T("est6.q.skipped.plate"))
            case .portion, .none: parts.append(T("q.skipped.portion"))
            }
        }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }

    /// Oben: Schließen und „…“ (Teilen, zum Teller, berichtigen, Teller aufwerten).
    private var topBar: some View {
        HStack {
            Button(action: scan.close) {
                Z2RoundIcon(symbol: "xmark")
            }
            .accessibilityLabel(T("common.close"))
            Spacer(minLength: 8)
            if usesSheet {
                BookingHeader(isCapsule: true)
                    // Zwischen den beiden Knöpfen bleibt sonst kein Platz für das ganze Wort.
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                Spacer(minLength: 8)
            }
            moreMenu
        }
        .padding(.top, 8)
    }

    /// Status und erkannter Teller: „Foto-Entwurf · noch nicht eingetragen“, nach der Buchung „Eingetragen in Mittag“.
    /// Das kleine Foto hilft beim Wiedererkennen, ohne die Mengenwahl vom Bildschirm zu schieben.
    private var compactHeader: some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 64 : 84
        return HStack(alignment: .center, spacing: 14) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: side, height: side)
                .clipShape(RoundedRectangle(cornerRadius: GPRadius.control, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                statusLabel
                if saved {
                    Text(name.isEmpty ? analysis.mealName : name)
                        .font(GPText.title.font)
                        .lineLimit(3)
                } else {
                    TextField(T("result.name"), text: $name, axis: .vertical)
                        .font(GPText.title.font)
                        .lineLimit(1...3)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Die sichtbare Grenze zwischen Entwurf und Tagebuch steht im Wortlaut, nicht nur in der Farbe.
    private var statusLabel: some View {
        let text: String = saved ? savedStatusText : T("astra1.result.draft")
        let symbol: String = saved ? "checkmark.circle.fill" : "square.dashed"
        return Label(text, systemImage: symbol)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(saved ? AnyShapeStyle(.primary) : AnyShapeStyle(Color.surfaceSecondary))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
    }

    /// „Eingetragen in Mittag · ca. 360 kcal“; zahlenarm, im Schutzfall und in Stufe 2 ohne Zahl (der Beleg hat sie).
    private var savedStatusText: String {
        if savedSlotName.isEmpty { return T("astra1.result.logged") }
        let key: String = ResultWording.savedStatusKey(showsNumbers: showsNumbers, stage2: Z2PhotoContrast.isStage2)
        return key == "astra1.result.loggedInKcal" ? T(key, savedSlotName, resultKcalText) : T(key, savedSlotName)
    }

    /// Die eine Frage des Tellers, oder nichts.
    @ViewBuilder
    private var questionCard: some View {
        switch question {
        case .portion: portionQuestionCard
        case .plate: plateQuestionCard
        case .fat: fatCard
        case .none: EmptyView()
        }
    }

    /// Eine Zeile „Reis: ca. 1 Tasse gekocht (≈ 180 g)“; ohne Alltagsmenge nur die Gramm.
    private func assumedLine(_ item: MealItem) -> String {
        let measure = (item.household ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return measure.isEmpty
            ? T("q.portion.line.grams", item.name, item.grams.whole)
            : T("q.portion.line", item.name, measure, item.grams.whole)
    }

    /// „So viel haben wir angenommen“ und „Wie groß war die Portion?“: klein, mittel (wie angenommen), groß, weiß nicht.
    /// Nur Alltagswissen als Antwort, nie Gramm oder kcal (Prüfer-Bedingung). Die Antwort setzt den Portionsregler.
    private var portionQuestionCard: some View {
        SurfaceOrCard(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                if !includedItems.isEmpty {
                    Text(T("q.portion.assumed")).font(GPText.section.font)
                    ForEach(Array(includedItems.enumerated()), id: \.offset) { _, item in
                        Text(assumedLine(item))
                            .font(GPText.body.font)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                HStack(spacing: 8) {
                    Image(systemName: "fork.knife").foregroundStyle(Color.surfaceSecondary)
                    Text(T("q.portion.title")).font(GPText.section.font)
                }
                Z2XxlStack(spacing: 8) {
                    ForEach(PortionAnswer.allCases) { option in
                        let on = questionState == .answered && portionAnswer == option
                        Button {
                            Haptics.tick()
                            withAnimation(.snappy) {
                                portionAnswer = option
                                portion = option.scale
                                questionState = .answered
                            }
                        } label: {
                            VStack(spacing: 2) {
                                Text(option.title).font(GPText.section.font)
                                    .lineLimit(1).minimumScaleFactor(0.7)
                                Text(option.subtitle)
                                    .font(GPText.caption.font)
                                    .lineLimit(1).minimumScaleFactor(0.7)
                                    .opacity(0.8)
                            }
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .gpChoice(on)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
                unknownButton
            }
        }
    }

    /// „Weiß ich nicht“ und darunter, sobald gewählt, die gerechnete Annahme in Worten.
    private var unknownButton: some View {
        VStack(alignment: .leading, spacing: 4) {
            unknownToggle
            if questionState == .skipped, let text = ResultWording.assumption(for: question) {
                Text(text)
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    /// „Weiß ich nicht“: überspringt die Frage; dann gilt die breitere Spanne „niedrig“ mit Grund.
    private var unknownToggle: some View {
        let on = questionState == .skipped
        return Button { skipQuestion() } label: {
            Label(T("fat.unknown"), systemImage: on ? "checkmark.circle.fill" : "circle")
                .font(GPText.body.font)
                .foregroundStyle(on ? AnyShapeStyle(.primary) : AnyShapeStyle(Color.surfaceSecondary))
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func skipQuestion() {
        Haptics.tick()
        withAnimation(.snappy) {
            if question == .fat { fat = nil }
            if question == .portion, portionAnswer != nil { portion = 1; portionAnswer = nil }
            if question == .plate, plateAnswer != nil { portion = 1; plateAnswer = nil }
            questionState = .skipped
        }
    }

    /// „Wie groß war der Teller oder die Schüssel?“ (Rezept-Fassung 6): wenn die Größe auf dem Foto nicht zu sehen ist.
    /// Antwort nur aus Alltagswissen (klein, normal, groß), nie Gramm oder kcal. Sie setzt den Portionsregler.
    private var plateQuestionCard: some View {
        SurfaceOrCard(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "circle.circle").foregroundStyle(Color.surfaceSecondary)
                    Text(T("est6.plate.title")).font(GPText.section.font)
                }
                Text(T("est6.plate.hint"))
                    .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Z2XxlStack(spacing: 8) {
                    ForEach(PlateSizeAnswer.allCases) { option in
                        plateOptionButton(option)
                    }
                }
                unknownButton
            }
        }
    }

    private func plateOptionButton(_ option: PlateSizeAnswer) -> some View {
        let on: Bool = questionState == .answered && plateAnswer == option
        return Button {
            Haptics.tick()
            withAnimation(.snappy) {
                plateAnswer = option
                portion = option.scale
                questionState = .answered
            }
        } label: {
            VStack(spacing: 2) {
                Text(option.title).font(GPText.section.font)
                    .lineLimit(1).minimumScaleFactor(0.7)
                Text(option.subtitle)
                    .font(GPText.caption.font)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .opacity(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: 48)
            .gpChoice(on)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Angezeigte Zahl des Ergebnisses: „ca. 650 kcal“, gerundet nach `ApproxDisplay`.
    var resultKcalText: String { ApproxDisplay.kcalText(scaled.kcal) }

    /// Sehr grobe Schätzung (Stufe „niedrig“): ein Wort neben der Zahl statt einer Stufe; steht die Frage noch offen,
    /// übernimmt sie diese Aufgabe. Unter 300 angezeigten kcal immer (Absicherung K), dazu ein Tipp „Menge selbst eingeben“, keine Pflichtfrage.
    private var showsVeryRough: Bool {
        ApproxDisplay.showsVeryRough(shown: span.shown, kcal: scaled.kcal, questionOpen: questionOpen)
    }

    private var smallShown: Bool { analysis.isFood && ApproxDisplay.isSmallShown(scaled.kcal) }

    private var resultHint: String { ApproxDisplay.photoHint(kcal: scaled.kcal) }

    /// Eine Zahl je Wert mit „ca.“ und darunter die ruhige Circa-Zeile (geschätzt, nicht gewogen, ein Viertel bis
    /// ein Drittel). Keine Spanne, keine Stufe.
    /// D119: auf der neuen Oberfläche dunkleres Grau (Kontrast über 4,5:1), sonst das System-Grau.
    private var hintColor: Color {
        if Z2PhotoContrast.isStage2 { return Z2PhotoContrast.hintColor(SurfaceStyle.current).color }
        return NewSurface.isOn ? SurfaceStyle.current.secondaryText.color : Color.secondary
    }

    /// GP-0031 (D203): in Stufe 2 Kopfzeile, Zahl und Erklärtext mit den geprüften Farben (mind. 4,5:1), sonst wie bisher.
    private var headerColor: Color {
        Z2PhotoContrast.isStage2 ? Z2PhotoContrast.headerColor(SurfaceStyle.current).color : hintColor
    }

    private var figureColor: Color {
        Z2PhotoContrast.isStage2 ? Z2PhotoContrast.figureColor(SurfaceStyle.current).color : Color.primary
    }

    private var approxNumbers: some View {
        VStack(alignment: leadingHead ? .leading : .center, spacing: 6) {
            approxFigure
            // Stufe 2 (GP-0022, D197): Spanne und Herkunft aus den vorhandenen Werten; ohne Schalter nichts.
            if let rangeLine = Z2PhotoRange.line(low: range.low, high: range.high, enabled: Z2PhotoRange.isOn()),
               ownHead, let band = Z2ResultHead.band(kcal: scaled.kcal, low: range.low, high: range.high) {
                // GP-0339: Spanne als Band mit Marke beim Wert, Satz darunter.
                Z2KcalBandLine(band: band, caption: rangeLine, centered: !leadingHead)
            } else if let rangeLine = Z2PhotoRange.line(low: range.low, high: range.high, enabled: Z2PhotoRange.isOn()) {
                Text(rangeLine)
                    .font(GPText.caption.font)
                    .foregroundStyle(hintColor)
                    .multilineTextAlignment(leadingHead ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Eigener Knopf außerhalb der zusammengefassten Zahl, damit VoiceOver ihn erreicht.
            if smallShown && eaten != .custom { amountYourselfButton }
        }
    }

    /// Kennung des neuen Stücks.
    private static let newMealID = UUID()

    /// GP-0371 (D8): der Teller des gewählten Tags mit dieser Mahlzeit als kräftigem Stück. Nur
    /// für Essen und mit Tagesziel; bei Bedienungshilfen-Größen gehört die Breite der Zahl.
    private var resultPlate: Z2PlateDay? {
        guard analysis.isFood, usesSheet || !typeSize.isAccessibilitySize, let plan = planStore.plan else { return nil }
        // Nach dem Eintragen steht die Mahlzeit schon im Tag: nicht doppelt zählen.
        let before: [Meal] = meals.on(draft.day).filter { !savedIDs.contains($0.id) }.sorted { $0.date < $1.date }
        var portions: [Z2PlateDay.Portion] = before.map { meal in
            Z2PlateDay.Portion(id: meal.id, name: meal.name, kcal: meal.kcal, protein: meal.protein)
        }
        portions.append(Z2PlateDay.Portion(id: Self.newMealID, name: name, kcal: scaled.kcal, protein: scaled.protein))
        let range: Z2TargetRange.Range? = Z2TargetRange.isOn()
            ? Z2TargetRange.current(plan: plan, latest: Z2TargetRange.weighing(weights.first), protection: false) : nil
        return Z2PlateDay.make(portions: portions, shownEaten: before.totals.kcal + scaled.kcal,
                               goal: plan.kcalTarget(on: draft.day), low: range?.low, high: range?.high)
    }

    private var approxFigure: some View {
        VStack(alignment: leadingHead ? .leading : .center, spacing: 6) {
            // Hauptzeile bezogen auf den gewählten Anteil (Gegenlesen Aufgaben-2, 4): „Für deine gewählte Hälfte:“.
            Text(ResultWording.prefix(eaten: eaten, portion: portion) + ":")
                .font(GPText.section.font)
                .foregroundStyle(headerColor)
                .multilineTextAlignment(leadingHead ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
            // Die eine große Kennzahl des Bildschirms (Leitfaden: Kennzahl 32 halbfett, wächst mit der Schrift).
            Text(resultKcalText)
                .textRole(.figure)
                .foregroundStyle(figureColor)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .contentTransition(.numericText())
            if showsVeryRough {
                Label(T("one.rough"), systemImage: "exclamationmark.circle")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(hintColor)
            }
            Text(resultHint)
                .font(GPText.caption.font)
                .foregroundStyle(hintColor)
                .multilineTextAlignment(leadingHead ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: leadingHead ? .leading : .center)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ResultWording.mainLine(eaten: eaten, portion: portion, kcal: scaled.kcal))
        .accessibilityValue(showsVeryRough ? T("one.rough") : "")
        .accessibilityHint(resultHint)
    }

    /// „Menge selbst eingeben“ bei kleinen Zahlen: ein Tipp öffnet den Mengenregler (wie „Menge ändern“).
    private var amountYourselfButton: some View {
        Button {
            Haptics.tick()
            withAnimation(.snappy) { eaten = .custom }
            portionFocus += 1
        } label: {
            Label(T("one.rough.amount"), systemImage: "slider.horizontal.3")
                .font(GPText.caption.font.weight(.semibold))
        }
        .buttonStyle(.borderless)
        .frame(maxWidth: .infinity, alignment: leadingHead ? .leading : .center)
    }

    private var fatChoices: [Z2ChoiceRow.Item] {
        var items: [Z2ChoiceRow.Item] = HiddenFat.allCases.map { (option: HiddenFat) -> Z2ChoiceRow.Item in
            let isOn: Bool = questionState == .answered && fat == option
            return Z2ChoiceRow.Item(id: option.rawValue, title: option.title, isOn: isOn, action: { answerFat(option) })
        }
        items.append(Z2ChoiceRow.Item(id: "unknown", title: T("gp375.fat.unknown"), isOn: questionState == .skipped,
                                      action: { skipQuestion() }))
        return items
    }

    private func answerFat(_ option: HiddenFat) {
        Haptics.tick()
        withAnimation(.snappy) {
            fat = option
            questionState = .answered
        }
    }

    /// Die Antworten zum Öl stehen offen da, sobald die Menge gewählt ist, und immer mit einer Antwort.
    private var fatIsOpen: Bool { showsFatChoices || questionState != .open }

    /// „War mehr Öl drin, als man sieht?“: das größte Loch jeder Foto-Schätzung (Messlatte B1.1). Nichts ist vorausgewählt.
    private var fatCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("fat.question"))
                .font(.headline)
                .foregroundColor(SurfaceStyle.current.primaryText.color)
                .accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
            Z2ChoiceRow(items: fatChoices)
            // „Weiß nicht“ rechnet nichts dazu; die Spanne bleibt dann „niedrig“ (breiter).
            if questionState == .skipped, let text = ResultWording.assumption(for: question) {
                Text(text)
                    .font(.footnote)
                    .foregroundColor(hintColor)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var macroChips: some View {
        // GP-0319 (D27): in Stufe 2 die Nährwerte wie im Kopf der Mahlzeit-Ansicht (neue Oberfläche).
        if ownHead {
            // GP-0339: ein geteilter Balken statt drei Spalten.
            Z2MacroSplitBar(protein: scaled.protein, carbs: scaled.carbs, fat: scaled.fat, isEstimate: true)
                .surfaceCard()
        } else if Z2PhotoContrast.isStage2 {
            Z2ResultMacros(protein: scaled.protein, carbs: scaled.carbs, fat: scaled.fat)
        } else {
            legacyMacroChips
        }
    }

    private var legacyMacroChips: some View {
        HStack(spacing: GPSpace.tight) {
            // Eiweiß in der Nährwertzeile statt als zweite große Zahl (Gegenlesen Aufgaben-2, 4); alle mit „ca.“.
            // Feste Nährwert-Farben als Punkt (GPNutrient), Wert neutral.
            GPMacroTile(nutrient: .protein, value: ApproxDisplay.tileGramsText(scaled.protein))
            GPMacroTile(nutrient: .carbs, value: ApproxDisplay.tileGramsText(scaled.carbs))
            GPMacroTile(nutrient: .fat, value: ApproxDisplay.tileGramsText(scaled.fat))
        }
    }

    /// Portion als Vielfaches der fotografierten Menge („1½ ×“) statt Prozent, mit Rastpunkten bei ½, 1, 1½ und 2
    /// (Urteil Astra 2, Punkt 4). Eine geänderte Menge bleibt eine Schätzung: Gespeichert wird sie wie jede Foto-Schätzung.
    private var portionCard: some View {
        SurfaceOrCard(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(T("result.portion")).font(GPText.section.font)
                    Spacer()
                    Text(PortionScale.label(portion))
                        .font(GPText.section.font.monospacedDigit())
                        .foregroundStyle(.primary)
                }
                Slider(value: $portion, in: PortionScale.range, step: PortionScale.step, onEditingChanged: { editing in
                    // Beim Loslassen in der Nähe eines Rastpunkts genau darauf einrasten.
                    if !editing { portion = PortionScale.snapped(portion) }
                    Haptics.tick()
                })
                .tint(Color.primary)
                .accessibilityLabel(T("result.portion"))
                .accessibilityValue(T("result.portion.of", PortionScale.label(portion)))
                HStack(spacing: 8) {
                    ForEach(PortionScale.detents, id: \.self) { detent in
                        let on = abs(portion - detent) < 0.01
                        Button {
                            Haptics.tick()
                            withAnimation(.snappy) { portion = detent }
                        } label: {
                            Text(PortionScale.label(detent))
                                .font(GPText.section.font.monospacedDigit())
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .gpChoice(on)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("result.portion.of", PortionScale.label(detent)))
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
                Text(T("result.portion.of", PortionScale.label(portion)))
                    .font(GPText.body.font)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("result.portion.hint")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if abs(portion - 1) >= 0.01 {
                    Button {
                        Haptics.tick()
                        withAnimation(.snappy) { portion = 1 }
                    } label: {
                        Label(T("result.portion.reset"), systemImage: "arrow.uturn.backward")
                            .frame(minHeight: 44)
                    }
                    .font(GPText.section.font)
                    .foregroundStyle(.primary)
                }
            }
        }
    }

    private var tipCard: some View {
        SurfaceOrCard(padding: GPSpace.outer) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "lightbulb")
                    .foregroundStyle(Color.surfaceSecondary)
                    .frame(width: 36, height: 36)
                    .background(Color(uiColor: .tertiarySystemFill), in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("result.tip")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    Text(analysis.gainTip).font(GPText.body.font)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var boostOptions: [PlateBoost] {
        PlateBoost.suggestions(for: [analysis.mealName] + analysis.items.map(\.name),
                               excluding: FoodExclusion.decode(exclusionsRaw))
    }

    /// Feste Zugaben zum Teller, mit einem Tipp dazu; die Schätzung des Fotos bleibt unverändert.
    private var boostCard: some View {
        SurfaceOrCard(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("boost.title"), systemImage: "plus.circle")
                    .font(GPText.section.font)
                    .foregroundStyle(.primary)
                ForEach(boostOptions) { boost in
                    let on = boosts.contains(boost.id)
                    Button {
                        if on { boosts.remove(boost.id) } else { boosts.insert(boost.id) }
                        Haptics.tick()
                    } label: {
                        HStack {
                            Image(systemName: on ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(on ? AnyShapeStyle(.primary) : AnyShapeStyle(Color.surfaceSecondary))
                            Text(boost.name).foregroundStyle(.primary)
                            Spacer()
                            Text("+\(boost.kcal.whole) kcal").font(GPText.body.font.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
                Text(T("boost.note")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Erkannte Posten: abwählen, was nicht gegessen wurde; Rest ergänzen und neu auswerten lassen.
    private var itemsCard: some View {
        SurfaceOrCard(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Z2TwoPart {
                    Text(T("result.items")).font(GPText.section.font)
                        .fixedSize(horizontal: false, vertical: true)
                } trailing: {
                    Text(T("result.items.hint")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                }
                ForEach(Array(analysis.items.enumerated()), id: \.offset) { index, original in
                    let on = !excluded.contains(index)
                    let item: MealItem = gramEdits[index].map { ItemGrams.scaled(original, toGrams: $0) } ?? original
                    // Bedienungshilfen-Größen: Name, Gramm und kcal untereinander, jedes über die ganze Breite.
                    // Name, Gramm und kcal auf einer Linie; die kcal-Spalte ist gleich breit, damit die Felder untereinander stehen.
                    Z2XxlStack(alignment: .firstTextBaseline, spacing: 10) {
                        Button {
                            Haptics.tick()
                            if on { excluded.insert(index) } else { excluded.remove(index) }
                        } label: {
                            HStack(alignment: .firstTextBaseline, spacing: 10) {
                                Image(systemName: on ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(on ? Color.primary : Color.secondary)
                                Text(item.name).font(GPText.body.font)
                                    .strikethrough(!on)
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? .isSelected : [])
                        // Paket P1 Nr. 2: Gramm je Zutat direkt ändern; Werte rechnen anteilig mit.
                        if stage2Amounts {
                            // GP-0045 (D215): Stufe 2 mit Gramm-Feld direkt in der Zeile.
                            Z2GramField(shownGrams: item.grams * amount, itemName: item.name,
                                        enabled: on && original.grams > 0) { typed in
                                commitShownGrams(typed, at: index)
                            }
                        } else {
                        Button {
                            gramTarget = index
                            gramText = String(Int((item.grams * amount).rounded()))
                            showsGramEditor = true
                        } label: {
                            HStack(spacing: 4) {
                                Text("\((item.grams * amount).whole) g")
                                Image(systemName: "pencil").font(.caption2)
                            }
                            .font(GPText.caption.font.monospacedDigit())
                            .foregroundStyle(gramEdits[index] != nil ? Color.primary : Color.secondary)
                            .frame(minHeight: 32)
                        }
                        .buttonStyle(.borderless)
                        .disabled(!on || original.grams <= 0)
                        .accessibilityLabel(T("p1.grams.a11y", item.name, (item.grams * amount).whole))
                        }
                        if showsNumbers {
                            Text(ApproxDisplay.itemKcalText(item.kcal * amount))
                                .font(GPText.body.font.monospacedDigit())
                                .foregroundStyle(on ? .primary : .secondary)
                                .frame(minWidth: typeSize.isAccessibilitySize ? nil : 76, alignment: .trailing)
                        }
                    }
                    // Bei Bedienungshilfen-Größen genügt das Gramm-Feld; drei weitere Knöpfe je Zutat machten die Liste endlos.
                    if stage2Amounts, !typeSize.isAccessibilitySize {
                        Z2NudgeRow(itemName: item.name,
                                   selected: Z2ItemAmounts.selection(original: original.grams, edit: gramEdits[index]),
                                   enabled: on && original.grams > 0) { pick in
                            Haptics.tick()
                            withAnimation(.snappy) {
                                gramEdits[index] = Z2ItemAmounts.edit(original: original.grams, step: pick)
                            }
                        }
                    }
                    Divider()
                }
                if stage2Amounts {
                    Z2ItemSumRow(sum: Z2ItemAmounts.total(items: analysis.items, edits: gramEdits, excluded: excluded, amount: amount),
                                 showsNumbers: showsNumbers)
                }
                if scan.canReanalyze {
                    Button {
                        showCorrection = true
                    } label: {
                        Label(T("correct.open"), systemImage: "pencil.and.list.clipboard")
                    }
                    .font(GPText.section.font)
                    .foregroundStyle(.primary)
                }
            }
        }
        .alert(T("p1.grams.title"), isPresented: $showsGramEditor) {
            TextField(T("p1.grams.placeholder"), text: $gramText)
                .keyboardType(.decimalPad)
            Button(T("p1.grams.save")) { saveGrams() }
            if gramEdits[gramTarget] != nil {
                Button(T("p1.grams.reset"), role: .destructive) { gramEdits[gramTarget] = nil }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("p1.grams.message"))
        }
    }

    /// Paket P1 Nr. 2: eingegebene Gramm (für die gezeigte Menge) auf die ganze Portion zurückrechnen; 0 g wählt ab.
    private func saveGrams() {
        guard analysis.items.indices.contains(gramTarget), let shown = ItemGrams.parse(gramText) else { return }
        Haptics.tick()
        applyShownGrams(shown, at: gramTarget)
    }

    private func applyShownGrams(_ shown: Double, at index: Int) {
        if shown <= 0 {
            excluded.insert(index)
            return
        }
        guard let base = ItemGrams.baseGrams(shown: shown, amount: amount) else { return }
        let original: MealItem = analysis.items[index]
        if abs(base - original.grams) < 0.5 {
            gramEdits[index] = nil
        } else {
            gramEdits[index] = base
        }
    }

    /// GP-0045 (D215): Stufe 2 und neue Oberfläche, Mengen-Blatt mit Gramm-Feld, Schnellwahl und Summe.
    private var stage2Amounts: Bool { Z2ItemAmounts.isStage2() }

    /// Eingabe aus dem Gramm-Feld: Änderung nur, wenn sie sich vom Gezeigten unterscheidet; 0 g wählt ab.
    private func commitShownGrams(_ typed: Double?, at index: Int) {
        guard let typed, analysis.items.indices.contains(index) else { return }
        let original: MealItem = analysis.items[index]
        let current: Double = (gramEdits[index] ?? original.grams) * amount
        guard abs(typed - current) >= 0.5 else { return }
        Haptics.tick()
        applyShownGrams(typed, at: index)
    }

    /// Vorschau einer Erinnerung als Mitteilungs-Kachel (eigene Gestaltung, eigener Text).
    private var reminderPreview: some View { ReminderPreviewCard() }

    private var actions: some View {
        VStack(spacing: 10) {
            if showsBelowHint {
                belowHint
                    .opacity(isScrolled ? 0 : 1)
                    .allowsHitTesting(!isScrolled)
                    .accessibilityHidden(isScrolled)
            }
            if askReminder {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("rem.ask"), systemImage: "bell.badge")
                        .font(GPText.section.font)
                        .fixedSize(horizontal: false, vertical: true)
                    // D48 (Leitbild Nr. 25): so sieht eine Erinnerung aus, bevor das iPhone fragt.
                    if NewSurface.isOn { reminderPreview }
                    HStack(spacing: 10) {
                        Button(T("rem.ask.no")) {
                            remindersAsked = true
                            scan.close()
                        }
                        .surfaceSecondaryButton()
                        Button(T("rem.ask.yes")) {
                            remindersAsked = true
                            Task {
                                mealReminders = await MealReminders.set(true, plan: planStore.plan)
                                scan.close()
                            }
                        }
                        .surfacePrimaryButton()
                    }
                }
            } else {
            if saved {
                // Nach der Buchung: „Im Tagebuch ansehen“ und „Fertig“; berichtigt wird über den Beleg.
                HStack(spacing: 10) {
                    Button(T("book4.result.showDay")) {
                        DiaryFocus.shared.show(day: draft.day, highlight: savedIDs)
                        TabRouter.shared.requestedTab = TabRouter.diaryTab
                        scan.close()
                    }
                    .surfaceSecondaryButton()
                    Button(T("result.done"), action: scan.close).surfacePrimaryButton()
                }
            } else {
                // Genau eine Aktion bucht. Menge und Fettantwort ändern nur den Entwurf (Urteil Aufgaben-1, Abschnitt 6).
                Button {
                    save()
                } label: {
                    Text(T("book4.log"))
                }
                .surfacePrimaryButton()
            }
            }
        }
        // Bündig mit dem Blatt darüber.
        .padding(.horizontal, usesSheet ? 20 : GPSpace.outer)
        .padding(.vertical, GPSpace.row)
        // Fester Fuß wächst bei großer Schrift nur begrenzt mit, damit er den Inhalt nicht verdeckt.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        // Paket P7 (Nr. 37): Knöpfe in derselben lesbaren Spalte wie das Ergebnis, die Leiste selbst über die ganze Breite.
        .gpReadableWidth()
        .background(alignment: .top) {
            SurfaceStyle.current.background.color
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .top) {
                    if usesSheet {
                        // GP-0381: In größter Schrift höher, sonst ragt eine halbe Zeile über dem Knopf hervor.
                        Z2FootFade(height: fadeHeight).offset(y: -fadeHeight)
                    } else {
                        Rectangle().fill(SurfaceStyle.current.cardBorder.color).frame(height: 1)
                    }
                }
        }
        .task(id: "\(portion)-\(eaten.rawValue)-\(fat?.rawValue ?? "")-\(excluded.count)-\(gramEdits.values.reduce(0, +))-\(String(describing: questionState))") { renderShare() }
        .onAppear(perform: recordTestLog)
    }

    /// Testprotokoll Tiefensensor (nur Test-Fassung mit „Testmodus Tiefe“): einmal je Ergebnis, nie für Beispiele oder
    /// Bildschirmfotos. Die übrigen Schätzungen des Motivs laufen im Hintergrund.
    private func recordTestLog() {
        let reading = DepthTestLog.takeReading()
        guard !testLogged, DepthTestLog.isRecording(), !scan.isDemo, EstimateShots.sample == nil,
              analysis.isFood else { return }
        testLogged = true
        testMotifID = DepthTestLog.record(shown: analysis, image: image, depthText: reading?.sent, core: core)
    }

    /// Antwort auf die eine Rückfrage fürs Testprotokoll (an der gezeigten Schätzung).
    private func recordTestAnswer() {
        guard let id = testMotifID else { return }
        let answer: String
        switch questionState {
        case .answered:
            switch question {
            case .fat: answer = fat?.rawValue ?? ""
            case .portion: answer = portionAnswer?.rawValue ?? ""
            case .plate: answer = plateAnswer?.rawValue ?? ""
            case .none: answer = ""
            }
        case .skipped: answer = "skipped"
        case .open: answer = ""
        }
        DepthTestLog.update(id) { motif in
            if let index = motif.runs.firstIndex(where: \.shown) { motif.runs[index].answer = answer }
        }
    }

    /// „Gegessen statt serviert“ (G-17) direkt über „Eintragen“: Alles ist vorausgewählt (kein zusätzlicher Tipp nötig),
    /// „Etwa die Hälfte“ halbiert Kalorien, Eiweiß und Spanne, „Menge ändern“ rollt zum Portionsregler.
    /// Kleine Schätzung (unter etwa 350 kcal für den ganzen Teller): dieselbe Zeile hervorgehoben als „Weniger als
    /// gedacht?“ mit „Kleiner Teller“ dazu. Jede Mengenänderung bleibt ein Tipp, die KI wird nicht neu gefragt.
    private var eatenRow: some View {
        let small: Bool = isSmallEstimate
        let title: String = small ? T("rob.small.title") : T("astra1.result.eatenTitle")
        let titleFont: Font = small || usesSheet ? GPText.section.font : GPText.caption.font
        let fill: Color = small ? Color.cardBackground : Color.clear
        return VStack(alignment: .leading, spacing: Z2PhotoContrast.chipRowSpacing(stage2: Z2PhotoContrast.isStage2)) {
            Text(title).font(titleFont)
                .foregroundStyle(small || usesSheet ? AnyShapeStyle(SurfaceStyle.current.primaryText.color) : AnyShapeStyle(Color.surfaceSecondary))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            if small {
                Text(T("rob.small.hint"))
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if usesSheet { eatenSegments } else { eatenChips }
            if small && SmallPortionRow.offersSmallPlate(question: question) {
                smallPlateButton
            }
        }
        .padding(small ? GPSpace.row : 0)
        .background(fill, in: RoundedRectangle(cornerRadius: GPRadius.card, style: .continuous))
    }

    /// Ganzer servierter Teller laut Foto (Portion 1 ×, alles gegessen, ohne Fett-Antwort): Bezug für „klein“.
    private var servedBaseKcal: Double {
        if analysis.items.isEmpty { return analysis.total.kcal }
        return analysis.items.reduce(0.0) { sum, item in sum + item.kcal }
    }

    private var isSmallEstimate: Bool {
        SmallPortionRow.isSmall(servedKcal: servedBaseKcal, isFood: analysis.isFood)
    }

    /// „Kleiner Teller (¾ ×)“: setzt die Portion wie die Antwort „Klein“ auf die Tellerfrage; noch ein Tipp nimmt es zurück.
    private var smallPlateButton: some View {
        let on: Bool = SmallPortionRow.isSmallPlate(portion)
        let label: String = T("rob.small.plate", PortionScale.label(SmallPortionRow.smallPlatePortion))
        return Button {
            Haptics.tick()
            withAnimation(.snappy) { portion = SmallPortionRow.toggledPortion(portion) }
        } label: {
            Label(label, systemImage: on ? "checkmark.circle.fill" : "circle.circle")
                .font(GPText.section.font)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: 44)
                .gpChoice(on)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Alles, ¾, ½ oder eine andere Menge, je ein Tipp; bei Bedienungshilfen-Größen als Zeilen mit ganzen Wörtern.
    private var eatenChips: some View {
        Z2ChoiceRow(items: EatenShare.allCases.map { share in
            Z2ChoiceRow.Item(id: share.rawValue, title: typeSize.isAccessibilitySize ? share.spoken : share.short, spoken: share.spoken,
                             isOn: eaten == share) {
                Haptics.tick()
                chooseEaten(share)
            }
        })
    }

    private func chooseEaten(_ share: EatenShare) {
        withAnimation(.snappy) {
            eaten = share
            showsFatChoices = true
        }
        if share == .custom { portionFocus += 1 }
    }

    /// Auf dem Blatt ein Umschalter statt vier Kapseln: so sieht die Menge anders aus als die Frage darunter.
    private var eatenSegments: some View {
        let large: Bool = typeSize.isAccessibilitySize
        return Z2Segments(items: EatenShare.allCases.map { share in
            .init(value: share, title: large ? share.spoken : share.short, spoken: share.spoken)
        }, selection: eaten) { share in
            Haptics.tick()
            chooseEaten(share)
        }
    }

    private func renderShare() {
        let card = ShareCardView(image: image, title: name.isEmpty ? analysis.mealName : name,
                                 kcalText: ApproxDisplay.kcalNumber(scaled.kcal),
                                 proteinText: ApproxDisplay.gramsText(scaled.protein), theme: theme)
        if let uiImage = ShareImage.render(card) {
            shareImage = Image(uiImage: uiImage)
        }
    }

    /// „…“ oben rechts: „Zum Teller“, „Etwas stimmt nicht?“, Teilen und „Teller aufwerten“ (nur ohne
    /// Essstörungs-Schutz, G-14). Unten bleibt nur die eine Aktion, die bucht.
    private var moreMenu: some View {
        Menu {
            if analysis.isFood && !saved {
                // Zum Teller: sammeln statt buchen; das Blatt „Eintragen“ öffnet sich mit dem Teller.
                Button {
                    addToPlate()
                } label: {
                    Label(T("book4.result.toPlate"), systemImage: "square.stack.3d.up")
                }
                if scan.canReanalyze {
                    Button {
                        showCorrection = true
                    } label: {
                        Label(T("book4.result.wrong"), systemImage: "questionmark.bubble")
                    }
                }
            }
            if let shareImage {
                ShareLink(item: shareImage, preview: SharePreview(name, image: shareImage)) {
                    Label(T("result.share"), systemImage: "square.and.arrow.up")
                }
            }
            if analysis.isFood && !saved && NewSurfaceWording.allowsEatMoreNudges(plan: planStore.plan, newSurface: NewSurface.isOn) {
                Button {
                    withAnimation(.snappy) { showBoost = true }
                } label: {
                    Label(T("boost.title"), systemImage: "plus.circle")
                }
            }
        } label: {
            Z2RoundIcon(symbol: "ellipsis")
        }
        .accessibilityLabel(T("book4.result.more"))
    }

    /// Die Mahlzeit aus dem Foto (mit Anteil von serviert) und die gewählten Zugaben, noch nicht gespeichert.
    private func makeMeals() -> [Meal] {
        let total = scaled
        let kcal = MealEstimate.rounded(total.kcal)
        let share = eaten.factor
        var items = includedItems.map { item in
            MealItem(name: item.name, grams: item.grams * amount, kcal: item.kcal * amount,
                     protein: item.protein * amount, carbs: item.carbs * amount, fat: item.fat * amount)
        }
        if let fat, fat != .none {
            items.append(MealItem(name: T("fat.item"), grams: fat.tablespoons * 10 * share, kcal: fat.extraKcal * share,
                                  protein: 0, carbs: 0, fat: fat.extraFat * share))
        }
        let meal = Meal(
            name: name.isEmpty ? analysis.mealName : name,
            kcal: kcal, protein: total.protein, carbs: total.carbs, fat: total.fat,
            confidence: shownConfidence.rawValue,
            photo: ImagePrep.thumbnailJPEG(image),
            items: items,
            origin: .photo, kcalLow: range.low, kcalHigh: range.high,
            proteinLow: proteinRange.low, proteinHigh: proteinRange.high
        )
        // Anteil von serviert (V1, G-25): „Etwa die Hälfte“ = 0,5.
        meal.servedShare = share
        // Eigene Eiweiß-Stufe wie im Ergebnis (Tagebuch-Einzelansicht zeigt sie).
        meal.proteinConfidence = span.proteinShown.rawValue
        // Zugaben als eigene Einträge aus der festen Liste: genaue Zahlen, die Spanne des Fotos bleibt, wie sie ist.
        var list: [Meal] = [meal]
        for boost in boostOptions where boosts.contains(boost.id) {
            list.append(Meal(name: boost.name, kcal: boost.kcal, protein: boost.protein, origin: .list))
        }
        return list
    }

    /// „Ins Tagebuch eintragen“: Konfliktfall am Zieltag zuerst klären (V2), sonst gleich buchen.
    private func save() {
        guard !saved else { return }
        if draft.asksWhen {
            askWhen = .book
            return
        }
        let kind = DayConflict.check(dayMeals: meals.on(draft.day))
        if kind != .none {
            conflict = BookingConflict(kind: kind, day: draft.day)
            return
        }
        book(resolution: .none)
    }

    /// Vorgeschlagener Zeitpunkt: „Heute · Mittagessen, 12:40“.
    private var whenText: String {
        T("astra2.res.receipt.target", BookingDraft.dayText(draft.day),
          MealSlots.title(forID: draft.slotID, in: MealSlots.load())) + ", " + draft.time.formatted(date: .omitted, time: .shortened)
    }

    private func book(resolution: Booking.Resolution) {
        // Genau eine Buchung je Entwurf (G-24): Doppeltipp, Wiederholung und spätes Ergebnis buchen nie ein zweites Mal.
        guard !saved, BookingGuard.shared.claimDraft(ScanRescue.shared.draft.bookingKey) else { return }
        recordTestAnswer()
        let beforeLow = meals.on(draft.day).kcalSpan.low
        let isFirstMeal = meals.isEmpty
        let list = makeMeals()
        let extraKcal = list.dropFirst().reduce(0.0) { $0 + $1.kcal }
        // Teller mit Zugaben = eine Gruppe: „Rückgängig“ nimmt alles zurück.
        let booked = Booking.commit(list, day: draft.day, slotID: draft.slotID, date: draft.date,
                                    asPlate: list.count > 1, resolution: resolution, context: context)
        savedIDs = booked.map(\.id)
        savedSlotName = MealSlots.title(forID: draft.slotID, in: MealSlots.load())
        savedTargetText = T("astra2.res.receipt.target", BookingDraft.dayText(draft.day), savedSlotName)
        savedKcalText = ResultWording.receiptValue(kcal: scaled.kcal)
        // Kein Rettungsweg mehr nach dem Speichern (kein Doppeleintrag, G-16).
        ScanRescue.shared.draft.mealSaved()
        if !UndoBar.isActive() { Haptics.success() }  // GP-0085 (D255): Stufe 2 meldet das Speichern über Z2Haptics
        firstMealBooked = isFirstMeal
        withAnimation(.spring) { saved = true }

        // Feiern nur, wenn auch das untere Ende der Spannen das Ziel erreicht (gleiche Regel wie im Tagebuch).
        if let target = planStore.plan?.kcalTarget(on: draft.day), Protection.allowsGoalCelebration(plan: planStore.plan),
           beforeLow < target, beforeLow + range.low + extraKcal >= target {
            celebrate = true
        }
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        // In einem Schutzfall fragt GainPlate nicht von sich aus nach Erinnerungen (G-A18).
        if isFirstMeal && !remindersAsked && Protection.offersReminders(plan: planStore.plan) {
            withAnimation(.snappy) { askReminder = true }
            return
        }
        // Nur Bildschirmfotos (`-holdBars YES`): den Zustand „Eingetragen in …“ stehen lassen.
        if ScreenshotSupport.holdsBars { return }
        // Kurz stehen lassen, damit der Wechsel zu „Eingetragen in …“ zu sehen ist; die erste Mahlzeit länger (GP-0345).
        if isFirstMeal, Protection.offersReminders(plan: planStore.plan) {
            UIAccessibility.post(notification: .announcement, argument: T("gp345.first.meal"))
        }
        Task {
            try? await Task.sleep(nanoseconds: Z2FirstMeal.closeDelayNanoseconds(firstMeal: isFirstMeal, celebrate: celebrate))
            scan.close()
        }
    }

    /// „Zum Teller“: Ergebnis auf den gemeinsamen Teller legen (bucht nicht) und das Blatt „Eintragen“ mit dem
    /// offenen Teller zeigen. Der Entwurf gilt als verbraucht, damit kein Rettungsweg eine zweite Buchung macht.
    private func addToPlate() {
        if !saved && draft.asksWhen {
            askWhen = .plate
            return
        }
        guard !saved, BookingGuard.shared.claimDraft(ScanRescue.shared.draft.bookingKey) else { return }
        let plate = PlateDraft.shared
        for meal in makeMeals() {
            plate.add(meal, day: draft.day, slotID: draft.slotID)
        }
        plate.openRequested = true
        ScanRescue.shared.draft.mealSaved()
        Haptics.tick()
        scan.close()
    }
}

/// Teilen-Karte im Hochformat für Instagram und TikTok.
struct ShareCardView: View {
    let image: UIImage
    let title: String
    /// Eine Zahl mit „ca.“ wie im Ergebnis: auch geteilt wird eine Schätzung nicht zur festen Zahl (Messlatte Nr. 37).
    let kcalText: String
    /// Eiweiß ebenso mit „ca.“ („ca. 40 g“).
    let proteinText: String
    let theme: Theme

    var body: some View {
        VStack(spacing: 14) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 300, height: 300)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            Text(title)
                .font(.system(.title3, design: theme.fontDesign, weight: .bold))
                .multilineTextAlignment(.center)
                .lineLimit(2)
            HStack(spacing: 18) {
                VStack {
                    Text(kcalText).font(.system(size: 34, weight: .heavy, design: theme.fontDesign))
                        .minimumScaleFactor(0.6).lineLimit(1)
                    Text(T("share.kcalEstimated")).font(GPText.caption.font)
                }
                VStack {
                    Text(proteinText).font(.system(size: 34, weight: .heavy, design: theme.fontDesign))
                        .minimumScaleFactor(0.6).lineLimit(1)
                    Text(T("share.proteinEstimated")).font(GPText.caption.font)
                }
            }
            Text(AppName.display).font(.system(.footnote, design: theme.fontDesign, weight: .bold)).opacity(0.8)
        }
        .foregroundStyle(.white)
        .padding(24)
        .frame(width: 360, height: 640)
        .background(theme.accent)
        .environment(\.colorScheme, .light)
    }
}
