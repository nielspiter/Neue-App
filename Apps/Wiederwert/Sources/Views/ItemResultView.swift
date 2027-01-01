import SwiftUI
import SwiftData
import SafariServices
import PhotoCore

/// Ergebnis nach dem Foto: zuerst das Inserat, wie es eingestellt wird, dann die eine offene Frage, dann der Preis.
struct ItemResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    let image: UIImage
    /// Freigestelltes Foto aus dem Fotostudio (Vorlage Vendly). Es ersetzt das Original nie (W-A9): Das Original bleibt
    /// gespeichert, das freigestellte Bild kommt nur dazu und geht nur in die Übergabe, wenn der Verkäufer es wählt.
    @State private var studioImage: UIImage?
    @State private var useStudio = false
    @State private var showStudio = false
    private var listingImage: UIImage { useStudio ? (studioImage ?? image) : image }
    /// Kennung für die Zwischenablage, solange das Teil noch nicht abgelegt ist (W-12).
    @State private var handoverID = UUID()
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let analysis: ResaleAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    /// Noch erlaubte Neubewertungen mit geänderten Angaben (Kern: `ScanResult.reanalyze`).
    var canReanalyze: Bool = false
    var onCorrect: ([String: String]) -> Void = { _ in }
    /// Kennung der Aufnahme aus dem Kern (`ScanResult.captureID`): bleibt bei einer Neubewertung derselben Fotos gleich.
    var captureID: UUID? = nil
    /// Alle Fotos der Aufnahme (`ScanResult.images`), das erste ist das Hauptfoto. Nur für die Fotoleiste der nahen
    /// Fassung (WW-0003); leer = nur `image`.
    var photos: [UIImage] = []
    /// Schließen; `true`, wenn das Teil gespeichert wurde.
    let onDone: (Bool) -> Void
    /// WW-0234: „Ablegen und nächstes Teil“ (nach dem Ablegen bzw. Übergeben); `nil` = wie `onRetake` (Kamera). In „Alle der
    /// Reihe nach auswerten“ führt es zur nächsten Sache. Neues Foto derselben Sache bleibt `onRetake`.
    var onPutAway: (() -> Void)? = nil

    @State private var strategy = AppRecipe.defaultStrategy(answers: OnboardingStore.load())
    @State private var savedItem: ClosetItem?
    /// WW-0144: Zeitpunkt der Auswertung, solange das Teil noch nicht im Stapel liegt.
    @State private var openedAt = Date()
    /// WW-0145 (A18): Erfahrung steuert die Tipps (offen und Grundlagen bei wenig Erfahrung); ohne Antwort beim ersten Teil offen (FM3).
    @State private var experience = SellerExperience.from(OnboardingStore.load())
    @State private var tipsOpen = SellerExperience.tipsOpen(SellerExperience.from(OnboardingStore.load()))
    /// WW-0158: Ausfüll-Liste beim ersten Ergebnis (nicht bei „regelmäßig“ und „Profi“).
    @State private var showFillList = FillList.showsAtResult(experience: SellerExperience.from(OnboardingStore.load()),
                                                             alreadyShown: UserDefaults.standard.bool(forKey: FillList.shownKey))
    @State private var showPlan = false
    @State private var showCorrection = false
    /// Schließen vor dem Ablegen: nachfragen, statt eine schon gezählte Bewertung stillschweigend zu verwerfen.
    @State private var confirmClose = false
    /// Stand vor dem Ablegen: Den stellt „Rückgängig“ wieder her (Leitfaden Frage 5).
    @State private var beforeHandover: HandoverSnapshot?
    /// Gerade rückgängig gemacht: Eine Zeile sagt, was geschehen ist.
    @State private var undone = false
    /// Beim Verlassen der App im Stapel gesichert (Leitfaden Frage 8): Eine Zeile sagt das.
    @State private var autoSaved = false
    /// „Noch einmal so ein Teil“ (Leitfaden Frage 10): Vorlage, deren Plattform und Versand hier vorbelegt wurden.
    @State private var template: RepeatTemplate?
    @State private var templateChecked = false
    /// Grobe Preis-Orientierung zeigen (abschaltbar: dann nur das geprüfte Inserat, Übergabe ohne Preis).
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @AppStorage(Selling.lastPlatformKey) private var lastPlatform = ""
    @State private var confirmed: Set<String> = []
    @State private var platform: ListingPlatform = .vinted
    @State private var handedOver = false
    /// Für welches Teil und welche Plattform zuletzt geteilt oder kopiert wurde (`Selling.clipboardOwner`). Nach einem
    /// Plattformwechsel ist die Zwischenablage geleert: Dann spricht die Karte nicht mehr vom „kopierten Text“.
    @State private var sharedOwner: String?
    /// WW-0076: Titel und Text der letzten Übergabe. Beim Tipp auf „… öffnen“ werden sie neu kopiert (Frist von 10 Minuten
    /// beginnt neu), damit der Hinweis „Dort den kopierten Text einfügen“ nie einen abgelaufenen Text meint.
    @State private var sharedText: String?
    /// Das Foto ließ sich nicht in Fotos sichern: Die Plattform wurde nicht geöffnet, die Karte sagt das.
    @State private var photoMissing = false
    /// WW-0059 (nur mit `NewSurface.isOn`): ruhiger Hinweis nach abgebrochenem Teilen, fehlender Plattform-App oder verweigertem Fotozugriff.
    @State private var shareNotice: QuietNotice?
    /// WW-0059: Stand von `handedOver` vor dem Teilen; nach Abbruch gilt er wieder.
    @State private var handedOverBefore = false
    /// Rechnung, Porto-Quelle und die anderen Plattformen aufgeklappt; für Belegbilder mit `-shotCalcOpen YES` von Anfang an.
    @State private var showCalculation = UserDefaults.standard.bool(forKey: "shotCalcOpen")
    /// Nach der Übergabe die App verlassen (z. B. zu Vinted): bei der Rückkehr fragen, ob das Inserat online ist.
    @State private var leftAfterHandover = false
    @State private var askOnline = false
    /// WW-0007 (nur mit `NewSurface.isOn`): „Zurück zum Inserat“ von der Seite nach der Übergabe; das nächste Übergeben zeigt sie wieder.
    @State private var afterShareBack = false
    /// WW-0006: Vorschau wie für Käufer vor dem Teilen (nur mit `NewSurface.isOn`).
    @State private var preview: ListingPreview?
    @State private var previewShare = false
    /// WW-0070 (nur mit `NewSurface.isOn`): einmalige Einrichtung (Börsen, PLZ, Versand, VB) beim dritten Weitergeben (WW-0163).
    @State private var showBoerseSetup = false
    /// WW-0070: Einrichtung abgeschlossen; nach dem Schließen des Blatts geht das Weitergeben weiter.
    @State private var boerseSetupFinished = false
    /// Offene Unterseiten; WW-0007: „Nächstes offenes Teil“ von der Seite nach der Übergabe.
    @State private var steps = ItemSteps()
    @Environment(\.scenePhase) private var scenePhase
    @State private var edits: [String: String] = [:]
    @State private var shareItems: [Any]?
    /// Die eine bewusste Preiswahl (Astra 4, E5). `nil` = noch nicht gewählt: kein Einzelpreis, kein „Dir bleiben“.
    @State private var decision: PriceDecision?
    @State private var ownPriceText = ""
    /// eBay-Seite „verkaufte Artikel“ in der App (SFSafariViewController); beim Schließen Preisfeld öffnen.
    @State private var soldURL: URL?
    @State private var lastSearch: String?
    @FocusState private var priceFocused: Bool
    /// WW-0046 (nur mit `NewSurface.isOn`): Der Preis-Schritt wurde gesehen (Knopf hat hingeführt oder Preisfeld war im Fokus).
    @State private var priceSeen = false
    /// WW-0046: Zähler, der das Ergebnis zum Preis-Schritt scrollen lässt (der feste Knopf liegt außerhalb des Scroll-Bereichs).
    @State private var scrollToPriceTick = 0
    /// WW-0079: Der Knopf „Inserat weitergeben“ führt zur Karte „Bei den Börsen einstellen“.
    @State private var scrollToBoersenTick = 0
    /// WW-0179: direkt geöffnete Einstell-Hilfe einer Börse (genau eine gewählt oder zuletzt benutzt).
    @State private var directBoerse: Boerse.ID?
    /// WW-0186: VoiceOver-Fokus auf die Börsen-Karte nach „Andere Börse wählen“.
    @State private var boersenFocusTick = 0
    /// WW-0079: Der Preis wurde beim Öffnen vorgewählt (nicht vom Verkäufer); bis zur ersten eigenen Wahl steht das dabei.
    @State private var pricePreselected = false
    /// Vom Verkäufer getippte Größe: geht lokal in alle Entwürfe, ohne neue Auswertung (Astra 4, E6).
    @State private var typedSize = ""
    @State private var sizeText = ""
    @State private var sizeSkipped = false
    @FocusState private var sizeFocused: Bool
    @State private var showReliability = false
    /// Paketgröße und „Versand inklusive“ für dieses Teil (wird mit dem Teil gespeichert).
    @State private var shipping = ShippingSelection()
    @Query private var allItems: [ClosetItem]
    /// Nahe Fassung (WW-0003): in der Fotoleiste angetipptes Foto, groß gezeigt.
    @State private var enlargedPhoto: Int?
    /// Nahe Fassung (WW-0004): vom Verkäufer gewählte Zustandsstufe; `nil` = die der Auswertung.
    @State private var conditionGrade: String?

    /// Schalter der nahen Fassung (WW-0002). Aus: bisherige Ansicht unverändert.
    private var newSurface: Bool { NewSurface.isOn }

    /// WW-0277 (Video 10.12., C12): bisheriger Weg auf dieser Seite („Inserat weitergeben“ unten, „Dein Inserat“ mit
    /// Ändern/Kopieren, Karte „Bei den Börsen einstellen“). Ab Werk der neuen Oberfläche im Archiv (`resultHandover`);
    /// App Store (neue Oberfläche aus) unverändert.
    private var showsOldPath: Bool { !Video12Archive.hides(.resultHandover) }

    /// Auswertung mit der vom Verkäufer ergänzten Größe: Grundlage für Entwürfe, Angaben, Suche und das abgelegte Teil.
    /// Mit Auswahlzeilen (WW-0004) auch mit der gewählten Zustandsstufe; ohne Wahl unverändert.
    private var current: ResaleAnalysis { FactPick.withCondition(PriceStep.withSize(analysis, size: typedSize), grade: conditionGrade) }

    /// Wem ein hier kopierter Text gehört: diesem Teil und der gewählten Plattform (W-12, wie im Stapel).
    private var clipboardOwner: String { Selling.clipboardOwner(itemID: savedItem?.id ?? handoverID, platform: platform) }

    /// W-13: Pflichtangaben der gewählten Plattform, die im Inserat fehlen. Sie werden benannt, nicht erfunden.
    private var gaps: [PlatformGap] {
        Selling.platformGaps(platform: platform, hasPrice: listingPrice != nil || PriceKind.coversPrice(listingKind, on: platform),
                             needsSize: Selling.needsSize(current),
                             hasSize: Selling.backing(current, confirmed: confirmed).size)
    }

    var body: some View {
        NavigationStack(path: $steps.path) {
            Group {
                if analysis.isUsable {
                    if showsShowcase, !showsAfterSharePage {
                        content.toolbar(.hidden, for: .navigationBar)
                    } else if showsAfterSharePage {
                        afterSharePage
                    } else {
                        content
                    }
                } else {
                    notRecognised
                }
            }
            .pageGround()
            // Unter „Schließen“ darf kein Inhalt durchschimmern (Gegenprüfung Runde 7).
            .toolbarBackground(.visible, for: .navigationBar)
            .solidTopEdge()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Group {
                        Button(T("common.close")) {
                            if ResultClose.shouldAsk(usable: analysis.isUsable, isDemo: isDemo, saved: savedItem != nil,
                                                     storable: Selling.mayStore(current)) {
                                confirmClose = true
                            } else {
                                onDone(savedItem != nil)
                            }
                        }
                        // WW-0184 (Bedienhilfen-Prüfung): Leisten-Knöpfe wachsen nicht mit der Schrift; bei großer Schrift zeigt
                        // langes Drücken den Text vergrößert (Apples Weg für Leisten).
                        .accessibilityShowsLargeContentViewer()
                    }
                    .barInk()
                }
                ToolbarItem(placement: .keyboard) {
                    Button(T("common.done")) {
                        priceFocused = false
                        sizeFocused = false
                    }
                }
                if ResultHead.showsTopPutAway(surfaceOn: NewSurface.isOn, usable: analysis.isUsable, handedOver: handedOver) {
                    // WW-0047: „Im Stapel ablegen und nächstes Teil“ auch oben, ohne bis ans Ende zu scrollen.
                    ToolbarItem(placement: .topBarTrailing) {
                        Group {
                            Button {
                                saveOnly()
                                if NewFlow.isOn { Announce.sayAfterTransition(T("result.putAway.done")) }  // WW-0254
                                (onPutAway ?? onRetake)()
                            } label: {
                                Label(T(ResultHead.putAwayShortKey), systemImage: "tray.and.arrow.down")
                                    .wordedSymbol()
                            }
                            .accessibilityLabel(T(ResultHead.putAwayA11yKey))
                        }
                        .barInk()
                    }
                }
                if analysis.isUsable {
                    ToolbarItem(placement: .topBarTrailing) {
                        Group {
                            if ResultHead.sharesCardInMenu(surfaceOn: NewSurface.isOn, usable: analysis.isUsable) {
                                // WW-0047: „Als Karte teilen“ im Mehr-Menü, damit es nicht wie der Hauptknopf wirkt.
                                Menu {
                                    Button { shareCard() } label: {
                                        Label(T("sharecard.button"), systemImage: "rectangle.portrait.on.rectangle.portrait")
                                    }
                                } label: {
                                    Label(T(ResultHead.moreKey), systemImage: "ellipsis.circle")
                                        .wordedSymbol()
                                }
                                .accessibilityLabel(T(ResultHead.moreA11yKey))
                            } else {
                                Button { shareCard() } label: {
                                    Label(T("sharecard.button"), systemImage: "rectangle.portrait.on.rectangle.portrait")
                                }
                            }
                        }
                        .barInk()
                    }
                }
            }
            .itemSteps()
            .navigationDestination(item: $directBoerse) { id in
                if let savedItem {
                    BoerseAssistantView(boerse: Boerse.find(id), item: savedItem, confirmed: confirmed, edits: edits,
                                        editsOwner: savedItem.id,
                                        extraPhotos: BoerseResultCard.extraPhotos(from: photos, surfaceOn: NewSurface.isOn),
                                        onOtherBoerse: {
                                            // Zurück zum Ergebnis und zur Karte mit allen gewählten Börsen.
                                            directBoerse = nil
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { scrollToBoersenTick += 1 }
                                            // WW-0186: danach steht VoiceOver auf der Überschrift der Karte, nicht irgendwo oben.
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { boersenFocusTick += 1 }
                                            // WW-0182: Rückweg auch für VoiceOver benennen.
                                            Announce.sayAfterTransition(T("boerse.assist.otherSaid"))
                                        })
                }
            }
            .navigationDestination(isPresented: $showPlan) {
                if let savedItem { SellPlanView(item: savedItem) }
            }
            .confirmationDialog(T("result.close.title"), isPresented: $confirmClose, titleVisibility: .visible) {
                Button(T("result.close.keep")) {
                    saveOnly()
                    onDone(savedItem != nil)
                }
                Button(T("result.close.discard"), role: .destructive) {
                    CutoutPicture.discard(handoverID)
                    onDone(false)
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("result.close.body"))
            }
            .sheet(isPresented: $showCorrection) {
                CorrectionSheet(title: T("correct.title"), fields: correctionFields) { changes in
                    onCorrect(changes)
                }
            }
        }
        .environment(steps)
    }

    /// Neu auswerten mit dem, was der Verkäufer hier selbst gewählt oder bestätigt hat (Zustand, Größe, Text vom Etikett). Neben dem
    /// Korrektur-Blatt der einzige Weg dorthin; gesendet wird dieselbe Angabe wie dort (`user_correction`).
    private func sendConfirmed(_ extra: [String: String] = [:]) {
        Haptics.tap()
        onCorrect(Revaluation.additions(size: typedSize, grade: conditionGrade, original: analysis.condition.grade).merging(extra) { _, new in new })
    }

    private var canRevalue: Bool {
        Revaluation.isOffered(canReanalyze: canReanalyze, isSaved: savedItem != nil, autoSaved: autoSaved)
    }
    private var revalue: (() -> Void)? { canRevalue ? { sendConfirmed() } : nil }
    /// Der gezeigte Preis gilt noch für eine andere Zustandsstufe.
    private var showsRevalueNote: Bool {
        showPrice && Revaluation.hint(current) != nil && Revaluation.concerns(decision, preselected: pricePreselected)
    }

    @ViewBuilder
    private var labelScanRow: some View {
        if canRevalue, LabelText.isAsked(analysis, confirmed: confirmed) {
            LabelScanRow(isMissing: LabelText.isMissing(analysis)) { sendConfirmed(LabelText.additions($0)) }
        }
    }

    private func shareCard() {
        // Passt die Spanne nicht mehr zum gewählten Zustand, steht sie nicht auf einer Karte, die ohne Hinweis weitergegeben wird.
        if let card = ShareCard.render(image: listingImage, analysis: current, showPrice: showPrice && Revaluation.hint(current) == nil, theme: theme, confirmed: confirmed) {
            // WW-0059: Auch das Teilen der Karte meldet Abbruch ehrlich; es ändert nichts am Stand „übergeben“.
            handedOverBefore = handedOver
            shareItems = [card]
        }
    }

    /// WW-0007: Die eigene Seite nach der Übergabe gibt es nur mit eingeschaltetem Schalter; sonst bleibt alles wie bisher.
    private var showsAfterSharePage: Bool {
        AfterShare.showsOwnPage(surfaceOn: NewSurface.isOn, handedOver: handedOver, usable: analysis.isUsable, backToListing: afterShareBack)
    }

    private var afterSharePage: some View {
        let next = Selling.nextOpen(allItems, after: savedItem, showPrice: showPrice)
        return AfterSharePage(
            image: listingImage,
            platformName: platform.name,
            stage: savedItem?.stage,
            hasNextOpen: next != nil,
            canUndo: savedItem.map { ResultUndo.allowed(stage: $0.stage) } ?? false,
            // „Online“ setzt nur dieser Tipp des Nutzers, nie etwas von selbst.
            onOnline: { if let savedItem { markOnline(savedItem, on: platform, context: context) } },  // WW-0178
            onNextOpen: { if let next { steps.open(.item(next)) } },
            onKeepScanning: { (onPutAway ?? onRetake)() },
            onUndo: { undoHandover() },
            onBack: { afterShareBack = true },
            // WW-0048: ohne diese Werte bleiben Plattform-Knopf, Lücken- und Mängel-Hinweis der Seite unsichtbar.
            platform: platform,
            gaps: gaps,
            flawsText: Selling.flawsText(current),
            hasExtraPhoto: photos.count > 1,
            recopy: { recopyShared() }
        )
        // WW-0026: Das Teilen-Menü hängt an der Seite, die nach der Übergabe sichtbar ist. Am Inhalt allein ginge es mit
        // dem Wechsel auf diese Seite verloren (`handOver()` setzt Teilen-Inhalt und Seitenwechsel im selben Schritt).
        .sheet(isPresented: Binding(get: { shareItems != nil }, set: { if !$0 { shareItems = nil } })) {
            if let shareItems {
                ShareSheet(items: shareItems) { completed in shareClosed(completed: completed) }
                    .presentationDetents([.medium, .large]).solidSheet()
            }
        }
    }

    private var notRecognised: some View {
        // WW-0103: In der neuen Oberfläche scrollt die Seite, damit „Neues Foto“ bei größter Schrift erreichbar bleibt.
        GeometryReader { proxy in
            notRecognisedStack
                .frame(maxWidth: .infinity, minHeight: newSurface ? proxy.size.height : nil)
                .scrollsOnSurface(newSurface)
        }
    }

    private var notRecognisedStack: some View {
        let side: CGFloat = LargeType.stacks(dynamicTypeSize, surfaceOn: newSurface) ? 96 : 152
        return VStack(spacing: 16) {
            Spacer()
            Image(uiImage: image).resizable().scaledToFill()
                .accessibilityHidden(true)
                .frame(width: side, height: side * ItemPhoto.aspect)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            Text(T("result.none.title")).font(theme.heading(.largeTitle)).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(Color.quietText).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                .multilineTextAlignment(.center)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).planPrimaryButton()
        }
        .padding(24)
    }

    private var content: some View {
        ScrollViewReader { reader in
        Group {
        if showsShowcase {
            showcaseDraft
        } else {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if newSurface {
                    // WW-0003: Inserat-Formular, Reihenfolge aus `ResultForm.sections` (Test `ResultFormTests`).
                    ForEach(formSections, id: \.self) { section in
                        formSection(section)
                        // WW-0277 (Video 10.12., C8–C10): unter den Fotos die Börsen aus dem Profil mit Häkchen und „Angebot
                        // erstellen“ (legt das Teil ab, dann je angehakter Börse ein Inserat); darunter die Inserate je Börse.
                        // Der bisherige Weg („Inserat weitergeben“, Ändern/Kopieren, Börsen-Karte) liegt im Archiv (`resultHandover`).
                        if section == .photos, Video12Offer.isOn {
                            OfferCreateCard(item: savedItem, onNeedItem: { () -> ClosetItem? in
                                saveOnly()
                                return savedItem
                            }, onNext: onPutAway)
                            if let savedItem { OfferListSection(items: [savedItem]) }
                        }
                        // WW-0074: direkt nach dem Inserat die Karte „Bei den Börsen einstellen“, sobald das Teil gespeichert ist.
                        if section == .listing, showsOldPath, let savedItem,
                           BoerseResultCard.shows(surfaceOn: NewSurface.isOn, usable: analysis.isUsable, saved: true, stage: savedItem.stage) {
                            BoerseAssistantCard(item: savedItem, confirmed: confirmed, edits: edits, editsOwner: savedItem.id,
                                                extraPhotos: BoerseResultCard.extraPhotos(from: photos, surfaceOn: NewSurface.isOn),
                                                focusTick: boersenFocusTick)
                                .id("boersen")
                        }
                    }
                } else {
                    // Astra 4, E4: Foto und Name → Plattformreiter → Titel und erste Zeilen → offene Pflichtfrage → Preis → Rest.
                    header
                    statusNotes
                    Card(padding: 16) {
                        ListingDraftSection(
                            analysis: current,
                            price: listingPrice,
                            confirmed: confirmed,
                            platform: $platform,
                            edits: $edits,
                            selection: shipping,
                            priceKind: listingKind,
                            onCopied: {
                                // Die Karte hat gerade den Text dieses Teils kopiert: ablegen, dann merken, wem er gehört.
                                markCopied()
                                HandoverClipboard.noteCopied(owner: clipboardOwner)
                                sharedOwner = clipboardOwner
                            }
                        )
                    }
                    .id("listing")
                    if sizeQuestionOpen { sizeQuestion.id("question") }
                    if showPrice { priceStep.id("price") }
                    Card(padding: 16) {
                        FactsCheckSection(
                            analysis: current,
                            canCorrect: canReanalyze,
                            confirmed: $confirmed,
                            onChange: { showCorrection = true },
                            missingTitle: missingTitle
                        )
                    }
                    .id("facts")
                    if !shippingInPriceStep {
                        Card(padding: 16) {
                            ShippingSection(selection: $shipping, suggestion: parcelSuggestion, platform: platform)
                        }
                    }
                    moreSections
                }
                // WW-0137: Ankerpunkt für das Belegfoto „ganzes Ergebnis bis zum Ende“ (`-shotScrollTo end`).
                Color.clear.frame(height: 1).id("resultEnd").accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            // Genug Luft, damit die letzte Karte ganz über der festen Leiste stehen kann (Design-Prüfung Punkt 2).
            .padding(.bottom, 24)
        }
        }
        }
        .onAppear {
            let defaults = UserDefaults.standard
            // Nur für Belegbilder (`-shotOwnPrice 30`): eigener Preis gesetzt, damit „Dir bleiben“ zu sehen ist.
            let shotPrice = defaults.double(forKey: "shotOwnPrice")
            if shotPrice > 0, decision == nil { setDecision(PriceDecision(askingPrice: shotPrice, origin: .own)) }
            // Nur für Belegbilder (`-shotOrientation YES`): Altbestand mit ungeprüft übernommener Orientierung.
            // Der Preis-Schritt bleibt offen (Nr. 37) und zeigt dieselbe Wahl, ohne zweites Fenster.
            if defaults.bool(forKey: "shotOrientation"), decision == nil, let mid = Selling.orientationPrice(analysis) {
                decision = PriceDecision(askingPrice: mid, origin: .orientation)
            }
            // Nur für Belegbilder (`-shotNoPrice YES`): bewusst ohne Preis gewählt.
            if defaults.bool(forKey: "shotNoPrice"), decision == nil { setDecision(PriceStep.withoutPrice()) }
            // Nur für Belegbilder (`-shotSize M`): Größe vom Verkäufer ergänzt.
            if let shotSize = defaults.string(forKey: "shotSize"), typedSize.isEmpty { typedSize = shotSize }
            // Nur für Belegbilder (`-shotSoldReturn YES`): Zustand nach der Rückkehr von eBay (letzte Suche, Preisfeld offen).
            if defaults.bool(forKey: "shotSoldReturn") {
                lastSearch = Selling.soldSearchQuery(current, confirmed: confirmed)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { priceFocused = true }
            }
            // Nur für Belegbilder (`-shotParcel medium`, `-shotShipIncluded YES`): Paketgröße gewählt, Porto in der Rechnung.
            if let shotParcel = defaults.string(forKey: "shotParcel").flatMap(ParcelSize.init(rawValue:)), shipping.size == .unset {
                shipping = ShippingSelection(size: shotParcel, included: defaults.bool(forKey: "shotShipIncluded"))
            }
            // Nur für Belegbilder (`-shotScrollTo listing | price | facts`): direkt zu einer Karte.
            // `-shotHandoverAsk YES` hieß früher „Rückfrage vor der Übergabe“; das Fenster gibt es nicht mehr,
            // der Schalter zeigt jetzt den offenen Preis-Schritt mit den vier Möglichkeiten.
            // Belegfoto Nr. 4 der Messlatte (`-shotCorrect YES`, Kern `ScanResult.opensCorrectionForShot`): Korrektur-Blatt offen.
            if defaults.bool(forKey: "shotCorrect"), canReanalyze { showCorrection = true }
            // „Schaufenster“: Preis, Angaben und Hinweise sind eigene Seiten.
            if showsShowcase {
                let pages: [String: DraftRoute] = ["price": .price, "facts": .facts, "end": .notes, "shipping": .shipping, "text": .text]
                let page = defaults.bool(forKey: "shotHandoverAsk") ? .price : pages[defaults.string(forKey: "shotScrollTo") ?? ""]
                if let page { DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { route = page } }
            }
            var target = defaults.string(forKey: "shotScrollTo")
            if defaults.bool(forKey: "shotHandoverAsk") { target = "price" }
            switch target {
            case "listing":
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo("listing", anchor: .top) }
            case "price":
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo("price", anchor: .top) }
            case "facts":
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo("facts", anchor: .top) }
            case "end":
                // WW-0137: Belegfoto Nr. 3 der Messlatte, Ende des Ergebnisses.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo("resultEnd", anchor: .bottom) }
            case "listingEnd":
                // Alter Name: Ende des Preis-Schritts genau über der festen Leiste.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo(showPrice ? "price" : "facts", anchor: .bottom) }
            default:
                break
            }
            // Nur für die Bildfolgen echter Aufgaben (`-taskShot a-shared | b-shared`): Stand direkt nach dem Teilen,
            // das Teilen-Menü des iPhones ist schon wieder zu.
            // Nur für Belegbilder der nahen Fassung (`-shotPreview YES`): Blatt „So sieht dein Inserat aus“ öffnet von selbst.
            // Wartet kurz, bis das Teil abgelegt ist (`savedItem`); ohne `-newSurface YES` öffnet `handOverOrPreview` nichts, sondern teilt.
            if defaults.bool(forKey: "shotPreview"), newSurface {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    if !handedOver, preview == nil { handOverOrPreview() }
                }
            }
            // Nur für Belegbilder der nahen Fassung (`-shotBoerseSetup YES`): WW-0070, Einrichtung der Börsen öffnet von selbst.
            if defaults.bool(forKey: "shotBoerseSetup"), newSurface {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { showBoerseSetup = true }
            }
            if TaskShots.showsShared, !handedOver {
                handOver()
                shareItems = nil
                badges.justUnlocked = nil
            }
        }
        // WW-0046: Der feste Knopf hat zum Preis-Schritt geführt; war das Preisfeld im Fokus, gilt er als gesehen.
        .onChange(of: scrollToPriceTick) { _, _ in
            WWMotion.change(.default) { reader.scrollTo("price", anchor: .top) }
        }
        .onChange(of: scrollToBoersenTick) { _, _ in
            WWMotion.change(.default) { reader.scrollTo("boersen", anchor: .top) }
        }
        .onChange(of: priceFocused) { _, focused in
            if focused, NewSurface.isOn { priceSeen = true }
        }
        }
        .safeAreaInset(edge: .bottom) {
            // Beim Tippen von Preis oder Größe verdeckt der feste Knopf nichts (Urteil 3, Punkt 7).
            // WW-0277: Ab Werk ohne festen Knopf (bisheriger Weg im Archiv); nach einer Übergabe bleibt „Nächstes Teil“.
            if !priceFocused && !sizeFocused && (handedOver || showsOldPath) {
            VStack(spacing: 8) {
                if handedOver {
                    // Übergeben: sofort das nächste Teil (Stapel).
                    Button {
                        (onPutAway ?? onRetake)()
                    } label: {
                        Label(T("result.next.only"), systemImage: "camera.fill")
                    }
                    .modifier(ResultPrimaryButton(newSurface: newSurface))
                } else {
                    // Ein Knopf: bestätigt alle sicheren Angaben, die darüber genannt sind (mit Mangel), und nennt, was folgt.
                    // W-13: Davor steht, was der gewählten Plattform im Inserat noch fehlt.
                    if !dynamicTypeSize.isAccessibilitySize { handoverNotes(compact: true) }
                    // WW-0118: Der Tipp bestätigt den nur vorgewählten Preis; das steht mit Betrag direkt über dem Knopf
                    // (auch bei größter Schrift).
                    if let line = ResultPreselect.confirmLine(preselected: pricePreselected, surfaceOn: newSurface, decision: decision,
                                                              currency: current.price.normalized.currency) {
                        Text(line).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    // WW-0046: Nach dem Hinführen sagt eine ruhige Zeile, dass der nächste Tipp ohne Preis teilt.
                    if newSurface, priceSeen, listingPrice == nil, decision == nil, showPrice {
                        Text(T("result.cta.noPrice.hint")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .multilineTextAlignment(.center)
                    }
                    Button {
                        handOverOrPreview()
                    } label: {
                        Label(PriceStep.handoverTitle(hasPrice: listingPrice != nil || listingKind == .giveaway, needsConfirm: !requiredConfirmed,
                                                     surfaceOn: newSurface),
                              systemImage: newSurface ? "arrow.right.circle.fill" : "square.and.arrow.up")
                            .lineLimit(newSurface && dynamicTypeSize.isAccessibilitySize ? nil : 2).minimumScaleFactor(0.8).multilineTextAlignment(.center)
                    }
                    .modifier(ResultPrimaryButton(newSurface: newSurface))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            // Deckend mit feiner Trennlinie: kein Text scheint durch die Leiste (Design-Prüfung Punkt 2).
            // WW-0105: in der neuen Oberfläche im Seitengrund, ohne weiße Naht.
            .background(ToneContrast.barBackground(surfaceOn: newSurface).ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { Divider() }
            }
        }
        .onAppear {
            platform = Selling.preselectedPlatform(lastUsed: lastPlatform, recommended: analysis.bestMarket)
            // Nur für Belegbilder (`-shotPlatform kleinanzeigen`): Plattform zeigen, ohne die zuletzt genutzte zu überschreiben.
            if let shot = UserDefaults.standard.string(forKey: "shotPlatform").flatMap(ListingPlatform.init(rawValue:)) { platform = shot }
            // Leitfaden Frage 10: Plattform, Versand und Tempo des Vorbilds vorbelegen (einmal, alles bleibt änderbar).
            if !templateChecked {
                templateChecked = true
                experience = SellerExperience.effective(experience, isFirstItem: allItems.isEmpty)
                tipsOpen = SellerExperience.tipsOpen(experience)
                if let wanted = RepeatStore.pending, analysis.isUsable {
                    platform = wanted.platform
                    shipping = wanted.shipping(current: shipping)
                    strategy = wanted.strategy
                    template = wanted
                }
                dropStaleAutoSave()
                // WW-0079: Paketgröße und Preis vorauswählen (nur neue Oberfläche, nur wenn noch nichts gewählt ist).
                shipping = ResultPreselect.parcel(current: shipping, suggestion: parcelSuggestion, surfaceOn: newSurface)
                let preselected = ResultPreselect.price(decision: decision, analysis: current, showPrice: showPrice, surfaceOn: newSurface,
                                                       preference: PricePreference.load())
                if preselected != decision {
                    decision = preselected
                    pricePreselected = true
                }
            }
            // W-12: Liegt noch ein Text des vorigen Teils in der Zwischenablage, wird sie geleert.
            HandoverClipboard.enter(owner: clipboardOwner)
        }
        .onChange(of: platform) { _, new in
            if UserDefaults.standard.string(forKey: "shotPlatform") == nil { lastPlatform = new.rawValue }
            // W-12: Andere Plattform heißt anderer Text. Ein offener Teilen-Inhalt und ein kopierter Text der alten Plattform gelten nicht mehr.
            shareItems = nil
            photoMissing = false
            HandoverClipboard.enter(owner: clipboardOwner)
        }
        .onChange(of: shipping) { _, _ in applyShipping() }
        // Hakt der Verkäufer nach dem Ablegen noch eine Angabe an oder ab, gilt das auch am gespeicherten Teil.
        .onChange(of: confirmed) { _, new in
            guard let savedItem, savedItem.confirmedFacts != new else { return }
            savedItem.confirmedFacts = new
            context.keep()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background, handedOver { leftAfterHandover = true }
            // Leitfaden Frage 8: Verlässt der Verkäufer die App mit einem brauchbaren, noch nicht abgelegten Ergebnis,
            // wird es im Stapel gesichert (Stand „Angaben prüfen“). So geht es nicht verloren, wenn das iPhone die App beendet.
            if phase == .background,
               ResultClose.shouldKeepOnBackground(usable: analysis.isUsable, isDemo: isDemo, saved: savedItem != nil,
                                                  storable: Selling.mayStore(current), undone: undone) {
                saveOnly()
                if let savedItem {
                    autoSaved = true
                    ResultDrafts.noteAutoSaved(capture: captureID, item: savedItem.id)
                }
            }
            if phase == .active, leftAfterHandover, let savedItem, savedItem.stage < .listed {
                leftAfterHandover = false
                askOnline = true
            }
        }
        .sheet(isPresented: Binding(get: { soldURL != nil }, set: { if !$0 { soldURL = nil } }), onDismiss: {
            // Zurück von eBay: Preisfeld mit Tastatur öffnen (Urteil 3, Punkt 5), sofern der Preis noch offen ist.
            if PriceStep.isOpen(decision) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { priceFocused = true }
            }
        }) {
            if let soldURL { SafariView(url: soldURL).ignoresSafeArea() }
        }
        .confirmationDialog(T("online.title"), isPresented: $askOnline, titleVisibility: .visible) {
            Button(T("online.yes")) { if let savedItem { markOnline(savedItem, on: platform, context: context) } }  // WW-0178
            Button(T("online.no"), role: .cancel) {}
        }
        .sheet(isPresented: Binding(get: { preview != nil }, set: { if !$0 { preview = nil } }), onDismiss: {
            // Teilen erst nach dem Schließen des Blatts, sonst kollidieren die zwei Blätter.
            if previewShare { previewShare = false; handOver() }
        }) {
            if let shown = preview {
                ListingPreviewSheet(preview: shown, onShare: { previewShare = true; preview = nil }, onBack: { preview = nil })
                    .presentationDetents([.large]).solidSheet()
            }
        }
        .sheet(isPresented: $showBoerseSetup, onDismiss: {
            // WW-0070: Erst nach dem Schließen weiter, sonst kollidieren die zwei Blätter. Abbrechen teilt nicht.
            guard boerseSetupFinished else { return }
            boerseSetupFinished = false
            // WW-0134: Die gerade gewählte Preis-Vorliebe gilt sofort für den noch vorgewählten Preis. Ändert er sich dadurch,
            // geht es nicht still weiter: Der Verkäufer sieht den neuen Preis mit dem Satz darüber und tippt selbst erneut.
            let updated = ResultPreselect.reapplied(decision, preselected: pricePreselected, analysis: current, showPrice: showPrice,
                                                    surfaceOn: newSurface, preference: PricePreference.load())
            if updated != decision {
                decision = updated
                applyDecision()
                scrollToPriceTick += 1
            } else {
                handOverOrPreview()
            }
        }) {
            NavigationStack {
                BoerseSetupView(onFinish: { boerseSetupFinished = true; showBoerseSetup = false },
                                onCancel: { showBoerseSetup = false })
            }
            .presentationDetents([.large]).solidSheet()
        }
        // Mit eigener Seite nach der Übergabe (nur neue Oberfläche) zeigt diese das Teilen-Menü; alte Oberfläche wie bisher.
        .sheet(isPresented: Binding(get: { shareItems != nil && !showsAfterSharePage }, set: { if !$0 { shareItems = nil } })) {
            if let shareItems {
                ShareSheet(items: shareItems) { completed in shareClosed(completed: completed) }
                    .presentationDetents([.medium, .large]).solidSheet()
            }
        }
    }

    // MARK: Design „Schaufenster“ (Inhaber-Wahl B, 23.12.2026)

    @State private var route: DraftRoute?
    @State private var deselected: Set<BoardCell> = []
    /// Weitere Börsen, die der Nutzer hier antippt („Auch einstellen bei“); anfangs keine.
    @State private var also: Set<Boerse.ID> = []
    @State private var publishing: PublishRun?
    @State private var completing: MissingRun?
    /// Hauptfoto als Datei für die Anzeige (einmal gerechnet, neu bei „Freigestellt“).
    @State private var showcaseData: Data?
    @State private var showcaseExtras: [Data] = []
    @AppStorage(BoerseSetup.chosenKey) private var chosenRaw = ""
    @AppStorage(Video12Offer.checkedKey) private var checkedRaw = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Was beim Öffnen von „Ändern“ im Text stand: Nur Abweichungen davon gehen in die Inserate.
    @State private var editOriginals: [String: String] = [:]

    /// Neue Seite ab Werk; holt der Inhaber den bisherigen Weg aus dem Archiv (`resultHandover`), erscheint das alte Formular.
    private var showsShowcase: Bool { newSurface && !showsOldPath }

    /// Betrag in der Ecke mit seinem Wort: Vorschlag, Preisart oder „– €“ mit „Preis festlegen“; bewusst ohne Preis oder ohne
    /// Preisanzeige bleibt nur das Wort bzw. nichts.
    private var showcaseCorner: DraftPrice? {
        let currency = current.price.normalized.currency
        guard let price = listingPrice else {
            guard showPrice else { return nil }
            if decision?.kind == .giveaway { return DraftPrice(amount: Money.format(0, currency: currency), note: T("price.kind.giveaway")) }
            return .open(currency: currency)
        }
        let online = savedItem.map(Video12Offer.isOnlineSomewhere) ?? false
        return .of(Money.exact(price, currency: currency), suggested: pricePreselected, kind: listingKind, online: online)
    }

    private var showcaseDraft: some View {
        Group {
            if usesBold { boldDraft } else { classicDraft }
        }
        .task(id: useStudio) {
            let image = listingImage
            let data = await Task.detached { image.jpegData(compressionQuality: 0.9) }.value
            if usesBold, isDemo, let data { FreeSamples.placeDemo(handoverID, source: data) }
            showcaseData = data
            guard showcaseExtras.isEmpty, photos.count > 1 else { return }
            let more = Array(photos.dropFirst())
            showcaseExtras = await Task.detached { more.compactMap { $0.jpegData(compressionQuality: 0.85) } }.value
        }
        .sheet(item: $publishing) { run in
            if let savedItem { OfferPublishSheet(queue: run.cells, items: [savedItem]) }
        }
        .sheet(item: $completing, onDismiss: adoptSavedItem) { run in
            if let savedItem { MissingSheet(items: [savedItem], run: run) }
        }
        .sheet(isPresented: $showStudio) {
            PhotoStudioView(image: image) { cleaned in
                // W-A9: Das Original bleibt, das freigestellte Bild kommt dazu.
                studioImage = cleaned
                useStudio = true
                applyStudio()
            }
        }
    }

    private var classicDraft: some View {
        let cells = savedItem.map { Video12Offer.cells(items: [$0]) } ?? []
        let asks = cells.isEmpty ? DraftAsk.list(createQuestions, analysis: current, confirmed: confirmed) : []
        // Dieselbe Zählung wie auf Start und in den Inseraten: vor dem Anlegen die Fragen, danach, was den Inseraten fehlt.
        let left = cells.isEmpty ? createQuestions.map(\.field) : openMissing
        var rows = [DraftRow.facts(told: !asks.isEmpty || !openMissing.isEmpty, confirmed: requiredConfirmed, published: false)]
        if !asks.contains(where: { $0.field == .shipping || $0.field == .parcelSize }) {
            rows.append(DraftRow(route: .shipping, title: T("boerse.field.shipping"), value: shipping.size == .unset ? "" : shipping.size.title, open: false))
        }
        rows.append(DraftRow(route: .notes, title: T("show.row.notes"), value: "", open: false))
        return DraftPage(
            photo: showcaseData, photos: [showcaseData].compactMap { $0 } + showcaseExtras,
            title: Selling.safeTitle(current, confirmed: confirmed), subtitle: DraftText.subtitle(current, confirmed: confirmed),
            price: showcaseCorner, shape: ItemShape.of(current),
            missing: sizeSkipped || !cells.isEmpty ? nil : MissingField.of(current, facts: confirmed, dimensions: savedItem.flatMap(ItemDimensions.line(of:))),
            rows: rows, closes: true,
            onClose: { closeDraft() },
            onRetake: onRetake,
            asks: asks, onAsk: { createOffers(createMarkets, first: $0) },
            onSize: { takeSize($0) },
            onWorks: { confirmed = ItemFunction.set($0, in: confirmed) }, route: $route,
            menu: { showcaseMenu },
            head: {
                MissingNamesLine(fields: left, part: MissingFlow.categoryPart(current, confirmed: confirmed), quiet: cells.isEmpty)
                if showsRevalueNote { RevalueNote(analysis: current, onRevalue: revalue).padding(.top, 6) }
            },
            markets: { showcaseMarkets(cells) },
            notes: { showcaseNotes(cells) },
            destination: { showcaseSubpage($0) },
            bottom: { showcaseButton })
    }

    private func closeDraft() {
        if ResultClose.shouldAsk(usable: analysis.isUsable, isDemo: isDemo, saved: savedItem != nil, storable: Selling.mayStore(current)) {
            confirmClose = true
        } else {
            onDone(savedItem != nil)
        }
    }

    private func takeSize(_ size: String?) {
        if let size {
            sizeText = size
            applySize()
        } else {
            // Bewusst ohne Größe: Das gilt auch für „Fehlendes ergänzen“, dort wird nicht noch einmal gefragt.
            sizeSkipped = true
            confirmed.insert(FactPick.noneID(.size))
            savedItem?.confirmedFacts = confirmed
        }
    }

    // MARK: Neue Gestaltung zum Testen (`LookVariant.bold`)

    private var usesBold: Bool { LookVariant.shown(lookRaw) == .bold }

    /// Nur vorgeschlagen oder noch gar nichts gewählt.
    private var priceOpen: Bool { showPrice && (pricePreselected || PriceStep.isOpen(decision)) }
    /// Der Preis, der ins Inserat kommt: nie ein bloßer Vorschlag.
    private var confirmedPrice: Double? { priceOpen ? nil : listingPrice }

    private var boldDraft: some View {
        let cells = savedItem.map { Video12Offer.cells(items: [$0]) } ?? []
        // Alles übergeben und keine weitere Börse angehakt: Dann zeigt die Seite den Stand.
        let shares = cells.isEmpty || !openOffers.isEmpty || !createMarkets.isEmpty
        let asks = DraftAsk.list(shares ? boldQuestions : [], analysis: current, confirmed: confirmed)
        let missing = sizeSkipped && Selling.needsSize(current) ? nil
            : MissingField.of(current, facts: confirmed, dimensions: savedItem.flatMap(ItemDimensions.line(of:)))
        let currency = current.price.normalized.currency
        let suggestion = (pricePreselected ? listingPrice : nil) ?? Selling.orientationPrice(current)
        // „Alle der Reihe nach“ legt ab und geht weiter; geteilt wird dort später.
        let batch = onPutAway != nil && openOffers.isEmpty
        let pictures: [Data] = [showcaseData].compactMap { $0 } + showcaseExtras
        let suggested: String? = suggestion.map { Money.exact($0, currency: currency) }
        return BoldDraftPage(
            picture: { size, onWeakness in
                CutoutPicture(id: handoverID, photo: showcaseData, shape: ItemShape.of(current), box: size, onWeakness: onWeakness)
            },
            photos: pictures, title: Selling.safeTitle(current, confirmed: confirmed),
            focus: shares ? boldFocus(missing: missing, asks: asks) : .state(boldState),
            analysis: current, confirmed: confirmed, price: boldPrice, suggestion: suggested,
            missing: missing, asks: asks, rows: boldRows(asks),
            closes: true, onClose: { closeDraft() }, onRetake: onRetake,
            onAsk: { ask($0) }, onSize: { takeSize($0) },
            onWorks: { answer(ItemFunction.set($0, in: confirmed)) },
            onGrade: { grade in
                pickGrade(grade)
                answer(confirmed.union([FactPick.Field.condition.rawValue]))
            },
            onBrand: { answer(confirmed.union([$0 ? FactPick.Field.brand.rawValue : FactPick.noneID(.brand)])) },
            onPrice: { takesSuggestion in
                if takesSuggestion, let suggestion {
                    setDecision(PriceDecision(askingPrice: suggestion, origin: .chosen, kind: decision?.kind))
                } else {
                    setDecision(PriceStep.withoutPrice())
                }
            },
            share: shares && !batch ? boldShare(asks) : nil, route: $route,
            menu: { showcaseMenu },
            head: { if showsRevalueNote { RevalueNote(analysis: current, onRevalue: revalue).padding(.top, 6) } },
            markets: { showcaseMarkets(cells) },
            notes: AnyView(showcaseNotes(cells)),
            destination: { showcaseSubpage($0) },
            bottom: { showcaseButton })
        .onChange(of: edits) { old, new in editOriginals = DraftEdits.originals(editOriginals, old: old, new: new) }
    }

    private func answer(_ facts: Set<String>) {
        confirmed = facts
        guard let savedItem else { return }
        savedItem.confirmedFacts = facts
        context.keep()
    }

    private func boldFocus(missing: MissingField?, asks: [DraftAsk]) -> DraftFocus {
        BoldDraftRule.focus(missing: missing, sizes: SizeChoice.sizes(for: current, confirmed: confirmed),
                            conditionUnsure: BoldDraftRule.conditionUnsure(current, confirmed: confirmed),
                            brand: BoldDraftRule.unsureBrand(current, confirmed: confirmed), priceOpen: priceOpen, asks: asks)
    }

    private var boldState: String {
        guard let savedItem, !Video12Offer.isOnlineSomewhere(savedItem) else { return T("stack.filter.online") }
        return T("show.state.started")
    }

    private var boldPrice: DraftPrice? {
        if showPrice, !priceOpen, listingPrice == nil {
            return DraftPrice(amount: T(decision?.kind == .giveaway ? "price.kind.giveaway" : "show.price.none"), note: nil)
        }
        return showcaseCorner
    }

    private func boldRows(_ asks: [DraftAsk]) -> [DraftRow] {
        var rows: [DraftRow] = []
        if !asks.contains(where: { $0.field == .shipping || $0.field == .parcelSize }) {
            rows.append(DraftRow(route: .shipping, title: T("boerse.field.shipping"), value: shipping.size == .unset ? "" : shipping.size.title, open: false))
        }
        rows.append(DraftRow(route: .notes, title: T("show.row.notes"), value: "", open: false))
        return rows
    }

    /// Was den Inseraten fehlt, die der Knopf teilt. Ein nur vorgeschlagener Preis zählt als fehlend.
    private var boldQuestions: [MissingQuestion] {
        let fresh = MissingFlow.questionsBefore(current, confirmed: confirmed, shipping: shipping, decision: priceOpen ? nil : decision,
                                                boersen: createMarkets, showPrice: showPrice)
        let open: [MissingQuestion] = savedItem.map { MissingFlow.questions(openOffers, items: [$0], showPrice: showPrice) } ?? []
        return open + fresh.filter { question in !open.contains { $0.field == question.field } }
    }

    private func boldShare(_ asks: [DraftAsk]) -> BoldShare {
        let giveaway = showPrice && decision?.kind == .giveaway
        let priced = confirmedPrice != nil
        let known = requiredConfirmed
        let sizeOpen = Selling.needsSize(current) && !Selling.backing(current, confirmed: confirmed).size
        return BoldShare(title: PriceStep.handoverTitle(hasPrice: priced || giveaway, needsConfirm: !known),
                         enabled: !createMarkets.isEmpty || !openOffers.isEmpty,
                         confirms: known ? nil : Selling.bulkSummary(current),
                         gaps: BoldDraftRule.gaps(asks: asks, sizeOpen: sizeOpen, priceOpen: showPrice && !priced && !giveaway),
                         action: { shareBold() })
    }

    /// Bestätigt die sicheren Angaben, legt das Teil ab und teilt an die gewählten Börsen. Ein nur vorgeschlagener Preis bleibt draußen, wie
    /// der Knopf sagt.
    private func shareBold() {
        let markets = createMarkets
        guard !markets.isEmpty || !openOffers.isEmpty else { return }
        confirmed = Selling.bulkConfirm(current, alreadyConfirmed: confirmed)
        if priceOpen {
            pricePreselected = false
            decision = PriceStep.withoutPrice()
        }
        saveOnly()
        guard let savedItem else { return }
        savedItem.confirmedFacts = confirmed
        applyDecision()
        applyShipping()
        if !markets.isEmpty { Video12Offer.create(on: savedItem, boersen: markets, now: .now) }
        keepEdits()
        also = []
        context.keep()
        publishOffers()
    }

    /// Eine Frage aus der Liste gleich beantworten.
    private func ask(_ field: BoerseField) {
        if field == .price { return route = .price }
        if createMarkets.isEmpty { completing = MissingRun(cells: openOffers, first: field) } else { createOffers(createMarkets, first: field) }
    }

    /// Eigene Änderungen an Titel und Beschreibung in die Inserate des abgelegten Teils schreiben.
    private func keepEdits() {
        guard usesBold, let savedItem else { return }
        let changed = DraftEdits.changed(edits, originals: editOriginals)
        guard !changed.isEmpty else { return }
        DraftEdits.keep(changed, in: savedItem, showPrice: showPrice)
        context.keep()
    }

    private var boldText: some View {
        let giveaway = decision?.kind == .giveaway
        return DraftTextPage(
            analysis: current, confirmed: confirmed, price: confirmedPrice, priceKind: confirmedPrice != nil || giveaway ? listingKind : nil,
            shipping: shipping, titleOverride: nil, dimensions: savedItem.flatMap(ItemDimensions.line(of:)), platform: $platform, edits: $edits,
            onConfirm: { answer(Selling.bulkConfirm(current, alreadyConfirmed: confirmed)) },
            onCopied: {
                // Wie bisher: ablegen, dann merken, wem der kopierte Text gehört.
                markCopied()
                HandoverClipboard.noteCopied(owner: clipboardOwner)
                sharedOwner = clipboardOwner
            })
        .onDisappear { keepEdits() }
    }

    /// Erst die Wahl der Börsen; gibt es Inserate, ihre Zeilen und darunter, wo es noch hin kann.
    @ViewBuilder
    private func showcaseMarkets(_ cells: [BoardCell]) -> some View {
        if cells.isEmpty {
            MarketsRow(markets: newMarkets, isOn: { checkedMarkets.contains($0) }) { id in
                checkedRaw = Video12Offer.raw(Video12Offer.toggled(checkedMarkets, id))
            }
        } else if let savedItem {
            OfferRows(item: savedItem, showPrice: showPrice, deselected: $deselected, lastLine: true, isStrong: usesBold,
                      onOnline: { markListed(savedItem, on: $0, context: context) }, onNotOnline: { markNotOnline(savedItem, on: $0, context: context) },
                      onResume: { publishing = PublishRun(cells: [$0]) })
                .padding(.top, 11)
            if offerAction != .complete { alsoMarkets.padding(.top, 16).padding(.bottom, 12) }
        }
    }

    @ViewBuilder
    private var alsoMarkets: some View {
        if !newMarkets.isEmpty {
            MarketChips(title: T("show.also"), markets: newMarkets, isOn: { also.contains($0) }) { id in
                if also.contains(id) { also.remove(id) } else { also.insert(id) }
            }
        }
    }

    private var checkedMarkets: [Boerse.ID] {
        let _ = chosenRaw
        return Video12Offer.checked(chosen: BoerseSetup.load().chosen, stored: checkedRaw)
    }
    /// Gewählte Börsen, für die es noch kein Inserat gibt.
    private var newMarkets: [Boerse.ID] {
        let have = Set(savedItem.map { Video12Offer.cells(items: [$0]).map(\.boerse) } ?? [])
        return BoerseSetup.load().chosen.filter { !have.contains($0) }
    }

    /// Wo jetzt ein Inserat entstehen soll: beim ersten Mal die gemerkte Wahl, danach nur, was der Nutzer hier antippt.
    private var createMarkets: [Boerse.ID] {
        let first = savedItem.map { Video12Offer.cells(items: [$0]).isEmpty } ?? true
        return newMarkets.filter { first ? checkedMarkets.contains($0) : also.contains($0) }
    }

    /// Unter den Zeilen: Warnungen und Stand, nur wenn es etwas zu sagen gibt.
    private func showcaseNotes(_ cells: [BoardCell]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            statusNotes
            labelScanRow
            if analysis.needsAuthenticityCheck || Selling.isOftenFaked(brand: analysis.item.brand, title: analysis.item.title) { FakeChecklist() }
            if analysis.closeUp == true {
                Button(action: onRetake) {
                    ShowcaseRow(title: T("result.closeUp.title"), value: T("show.photo.retake"), open: true)
                }
                .buttonStyle(.plain)
            }
            if !cells.isEmpty, offerAction == .complete { alsoMarkets }
            if dynamicTypeSize.isAccessibilitySize, !usesBold { AnywayButton(action: offerAction) { publishOffers() } }
            if showFillList { fillListCard }
            if isDemo { DemoPill() }
        }
    }

    /// Ein Hauptknopf: erst „Inserat erstellen“ (legt das Teil ab), dann „Veröffentlichen“, dann das nächste Teil.
    @ViewBuilder
    private var showcaseButton: some View {
        let create = createMarkets
        let waiting = savedItem.map { Video12Offer.publishOrder(Video12Offer.resumable($0)) } ?? []
        if !create.isEmpty || savedItem == nil {
            CreateButton(missing: createQuestions.count, next: onPutAway != nil) { createOffers(create) }.disabled(create.isEmpty)
        } else if !openOffers.isEmpty {
            OfferButtons(action: offerAction, onComplete: { completing = MissingRun(cells: openOffers) }, onPublish: { publishOffers() })
        } else {
            if !waiting.isEmpty { ResumeButton(cells: waiting) { publishing = PublishRun(cells: waiting) } }
            Button { (onPutAway ?? onRetake)() } label: { ButtonText(T("result.next.only")) }
                .buttonStyle(MainOrQuietButtonStyle(main: waiting.isEmpty))
        }
    }

    /// Nach „Fehlendes ergänzen“ gelten hier dieselben Angaben wie am abgelegten Teil.
    private func adoptSavedItem() {
        guard let savedItem, let stored = savedItem.analysis else { return }
        confirmed = savedItem.confirmedFacts
        shipping = savedItem.shippingSelection
        if stored.item.size != current.item.size { typedSize = stored.item.size }
        if stored.condition.grade != current.condition.grade { conditionGrade = stored.condition.grade }
        guard let own = Selling.stackPrice(of: savedItem)?.price else { return }
        pricePreselected = false
        decision = PriceDecision(askingPrice: own, origin: savedItem.origin, kind: savedItem.priceKind)
    }

    /// Angehakte, noch offene Inserate und was der Hauptknopf mit ihnen tut.
    private var openOffers: [BoardCell] { savedItem.map { Video12Offer.openCells($0, deselected: deselected) } ?? [] }
    private var offerAction: OfferAction { OfferAction.of(openOffers, items: [savedItem].compactMap { $0 }, showPrice: showPrice) }
    private func publishOffers() { publishing = PublishRun(cells: Video12Offer.publishOrder(openOffers)) }

    /// Verschiedene Angaben, die den Inseraten fehlen, und welche es nach dem Erstellen wären (der Vorschlag zählt dann als Preis).
    private var openMissing: [BoerseField] {
        savedItem.map { MissingFlow.questions(openOffers, items: [$0], showPrice: showPrice).map(\.field) } ?? []
    }
    private var createQuestions: [MissingQuestion] {
        MissingFlow.questionsBefore(current, confirmed: confirmed, shipping: shipping, decision: usesBold && priceOpen ? nil : decision,
                                    boersen: createMarkets, showPrice: showPrice)
    }

    /// `first`: die Frage, die der Nutzer in der Liste angetippt hat.
    private func createOffers(_ boersen: [Boerse.ID], first: BoerseField? = nil) {
        guard !boersen.isEmpty else { return }
        // Der Vorschlag stand mit diesem Wort in der Ecke: Mit dem Tipp ist er der eigene Preis und kommt ins Inserat.
        // Neue Gestaltung: nur mit einem eigenen Tipp auf den Vorschlag.
        if !usesBold, pricePreselected, listingPrice != nil, let decision { setDecision(decision) }
        saveOnly()
        guard let savedItem else { return }
        let cells = Video12Offer.create(on: savedItem, boersen: boersen, now: .now)
        also = []
        context.keep()
        Announce.say(T("ww277.offer.created", cells.count))
        // „Alle der Reihe nach auswerten“: gleich zur nächsten Sache.
        if first == nil, let onPutAway { return onPutAway() }
        // Fehlt noch etwas, gleich zur ersten Frage, ohne Zwischenhalt.
        if MissingFlow.count(cells, items: [savedItem], showPrice: showPrice) > 0 { completing = MissingRun(cells: cells, first: first) }
    }

    @ViewBuilder
    private var showcaseMenu: some View {
        Button {
            saveOnly()
            (onPutAway ?? onRetake)()
        } label: { Label(T("result.next"), systemImage: "tray.and.arrow.down") }
        Button { showStudio = true } label: { Label(T("result.studio"), systemImage: "wand.and.stars") }
        if studioImage != nil {
            Picker(T("photo.choice"), selection: Binding(get: { useStudio }, set: { useStudio = $0; applyStudio() })) {
                Text(T("photo.choice.original")).tag(false)
                Text(T("photo.choice.studio")).tag(true)
            }
        }
        Button { onRetake() } label: { Label(T("result.none.retake"), systemImage: "camera") }
        Button { shareCard() } label: { Label(T("sharecard.button"), systemImage: "rectangle.portrait.on.rectangle.portrait") }
        if canReanalyze { Button { showCorrection = true } label: { Label(T("check.change"), systemImage: "pencil") } }
    }

    @ViewBuilder
    private func showcaseSubpage(_ page: DraftRoute) -> some View {
        switch page {
        case .price: showcasePrice
        case .facts:
            DraftSubpage(title: T("show.row.facts")) {
                if ItemShape.of(current) == .furniture {
                    Text(T("show.dims.title")).font(.title3.weight(.semibold)).accessibilityAddTraits(.isHeader)
                    if let savedItem {
                        DimensionsCard(item: savedItem)
                    } else {
                        // Maße hängen am gespeicherten Teil: erst ablegen, dann eintragen.
                        Button { saveOnly() } label: { Text(T("show.dims.add")) }.buttonStyle(SurfaceSecondaryButtonStyle())
                    }
                }
                FactsCheckSection(analysis: current, canCorrect: canReanalyze, confirmed: $confirmed, onChange: { showCorrection = true },
                                  missingTitle: missingTitle, pickCondition: { grade in pickGrade(grade) }, platform: platform)
            }
        case .shipping:
            DraftSubpage(title: T("boerse.field.shipping")) {
                Card { ShippingSection(selection: $shipping, suggestion: parcelSuggestion, platform: platform) }
            }
        case .photos: EmptyView()
        case .text: boldText
        case .notes:
            DraftSubpage(title: T("show.row.notes")) {
                VStack(alignment: .leading, spacing: 0) {
                    if !shownTips.isEmpty {
                        Balanced { Text(T("result.tips")).font(.title.weight(.semibold)).fixedSize(horizontal: false, vertical: true) }
                            .accessibilityAddTraits(.isHeader)
                            .padding(.top, 8)
                        NumberedLines(lines: shownTips, digits: 34, spacing: 16).padding(.top, 14)
                    }
                    if !analysis.note.isEmpty { Text(analysis.note).font(.body).fixedSize(horizontal: false, vertical: true).padding(.top, 20) }
                    RowLine().padding(.top, 32)
                    Text(T("result.disclaimer")).font(.footnote).foregroundStyle(Color.quietText).fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 16)
                }
            }
        }
    }

    private var showcasePrice: some View {
        let range = current.price.normalized
        let own = Selling.ownComparables(for: current, in: allItems)
        let suggestion = Selling.orientationPrice(current)
        return PricePage(
            input: PricePageInput(photo: showcaseData, shape: ItemShape.of(current), currency: range.currency, low: range.low, high: range.high,
                                  value: listingPrice ?? suggestion ?? 0, kind: decision?.kind, suggestion: suggestion, lastSale: own.first,
                                  soldSearch: Selling.soldSearchQuery(current, confirmed: confirmed),
                                  details: DraftText.priceDetails(current, date: savedItem?.createdAt ?? openedAt, ownSales: own.count),
                                  keep: { DraftText.keep($0, platform: platform, selection: shipping, currency: range.currency) },
                                  graded: current),
            onTake: { value, origin, kind in setDecision(PriceDecision(askingPrice: value, origin: origin, kind: kind)) },
            onNoPrice: { setDecision(PriceStep.withoutPrice()) },
            onGiveaway: { setDecision(PriceStep.giveaway()) }, onRevalue: revalue)
    }

    /// Kurze Zeilen zum Stand über dem Inserat: Vorlage übernommen, übergeben, rückgängig, gesichert.
    @ViewBuilder
    private var statusNotes: some View {
        if let template {
            Label(template.note, systemImage: "plus.square.on.square")
                .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
        }
        if handedOver { openPlatformCard }
        if NewSurface.isOn, let shareNotice { shareNoticeCard(shareNotice) }
        // WW-0026 (Leitfaden Frage 5), nur neue Oberfläche: Der Knopf legt das Teil schon vor der Vorschau ab. Wer von
        // dort zurückgeht, sieht hier, dass es im Stapel liegt, und kann es mit „Rückgängig“ wieder herausnehmen.
        if newSurface, let savedItem, ResultForm.showsSavedNote(saved: true, handedOver: handedOver, autoSaved: autoSaved) {
            savedNote(savedItem)
        }
        if undone { undoneNote }
        if autoSaved, !handedOver { autoSavedNote }
    }

    /// WW-0059: ruhiger Hinweis; „Einstellungen öffnen“ führt in die iPhone-Einstellungen, sonst schließt der Knopf ihn.
    private func shareNoticeCard(_ notice: QuietNotice) -> some View {
        QuietNoticeCard(notice: notice, surfaced: true) { action in
            if action == .openSettings { ShareFailure.openSettings() } else { shareNotice = nil }
        }
    }

    /// Alles unter Angaben, Preis und Versand, in beiden Fassungen gleich.
    @ViewBuilder
    private var moreSections: some View {
        labelScanRow
        if analysis.needsAuthenticityCheck || Selling.isOftenFaked(brand: analysis.item.brand, title: analysis.item.title) {
            FakeChecklist()
        }
        // Mangel- oder Stoff-Nahaufnahme ohne Gesamtbild: Übersichtsfoto statt Ablehnung (Astra-Urteil 2, Nr. 4).
        if analysis.closeUp == true {
            Button(action: onRetake) {
                HStack(spacing: 12) {
                    Image(systemName: "viewfinder").font(.title3).foregroundStyle(.orange).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("result.closeUp.title")).font(theme.font(.body, weight: .semibold))
                        Text(T("result.closeUp.body")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "camera.fill").font(.footnote.weight(.bold)).foregroundStyle(theme.accent).accessibilityHidden(true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        if showPrice { reliabilitySection }
        // WW-0079 (Video 04:51): Tipps in der neuen Oberfläche nur als leise, zugeklappte Zeile statt großer Karte.
        if newSurface, !shownTips.isEmpty {
            quietTips
        } else if !newSurface, !analysis.tips.isEmpty {
            TipsCard(tips: analysis.tips)
        }
        if !analysis.note.isEmpty {
            Label(analysis.note, systemImage: "info.circle")
                .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
        }
        if isDemo { DemoPill() }
        Text(T("result.disclaimer")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
            .fixedSize(horizontal: false, vertical: true)
        // Bei sehr großer Schrift stehen die Hinweise zum Knopf hier ungekürzt, damit die feste Leiste klein bleibt (W-A17).
        if !handedOver, showsOldPath, dynamicTypeSize.isAccessibilitySize { handoverNotes(compact: false) }
        // Urteil 3, Punkt 7: nur ein fester Knopf unten; „Im Stapel ablegen und nächstes Teil“ steht am Ende der Seite.
        if !handedOver {
            Button {
                saveOnly()
                if NewFlow.isOn { Announce.sayAfterTransition(T("result.putAway.done")) }  // WW-0254
                (onPutAway ?? onRetake)()
            } label: {
                Label(T("result.next"), systemImage: "camera")
                    .font(theme.font(.body, weight: .semibold))
                    .frame(maxWidth: .infinity, minHeight: 32)
            }
            .buttonStyle(.bordered)
            .tint(theme.link)
        }
    }

    // MARK: Nahe Fassung (WW-0003): Inserat-Formular

    private var formSections: [ResultForm.Section] {
        ResultForm.sections(showPrice: showPrice, sizeQuestionOpen: sizeQuestionOpen, shippingInPriceStep: shippingInPriceStep)
    }

    /// Ein Abschnitt des Formulars. Die Bausteine sind dieselben wie in der bisherigen Fassung, nur neu gereiht.
    @ViewBuilder
    private func formSection(_ section: ResultForm.Section) -> some View {
        switch section {
        case .photos:
            VStack(alignment: .leading, spacing: 8) {
                if ResultHead.showsHeading(surfaceOn: NewSurface.isOn) {
                    // WW-0060 (Leitfaden Frage 15): Rolle „betont“ (17 halbfett) statt 15 halbfett.
                    Text(T(ResultHead.headingKey))
                        .textRole(.bodyStrong)
                        .foregroundStyle(SurfaceStyle.current.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                }
                photoStrip
                if let tag = ResultHead.priceTag(surfaceOn: NewSurface.isOn, ownFonts: SurfaceStyle.current.ownFonts,
                                                 showPrice: showPrice, usable: current.isUsable,
                                                 listingPrice: listingPrice, estimate: current.price) {
                    priceTagView(tag)
                }
            }
        case .status:
            statusNotes
        case .listing:
            // WW-0277 (C12): „Dein Inserat“ mit Ändern/Kopieren je Feld im Archiv (`resultHandover`).
            if showsOldPath {
            Card(padding: 16) {
                ListingDraftSection(
                    analysis: current,
                    price: listingPrice,
                    confirmed: confirmed,
                    platform: $platform,
                    edits: $edits,
                    selection: shipping,
                    priceKind: listingKind,
                    showsCategory: true,
                    onCopied: {
                        // Wie in der bisherigen Fassung: ablegen, dann merken, wem der kopierte Text gehört.
                        markCopied()
                        HandoverClipboard.noteCopied(owner: clipboardOwner)
                        sharedOwner = clipboardOwner
                    }
                )
            }
            .id("listing")
            }
        case .sizeQuestion:
            sizeQuestion.id("question")
        case .facts:
            // WW-0158: Ausfüll-Liste einmal beim ersten Ergebnis (früher eine Seite im Fragebogen).
            if showFillList { fillListCard }
            Card(padding: 16) {
                FactsCheckSection(
                    analysis: current,
                    canCorrect: canReanalyze,
                    confirmed: $confirmed,
                    onChange: { showCorrection = true },
                    missingTitle: missingTitle,
                    pickCondition: { grade in pickGrade(grade) },
                    platform: platform
                )
            }
            .id("facts")
        case .price:
            priceStep.id("price")
        case .shipping:
            Card(padding: 16) {
                ShippingSection(selection: $shipping, suggestion: parcelSuggestion, platform: platform)
            }
        case .more:
            moreSections
        }
    }

    /// WW-0004: Zustandsstufe gewählt. Ist das Teil schon abgelegt, gilt sie auch dort (wie die ergänzte Größe).
    private func pickGrade(_ grade: String) {
        conditionGrade = grade
        if let savedItem {
            savedItem.analysisData = try? JSONEncoder().encode(FactPick.withCondition(PriceStep.withSize(analysis, size: typedSize), grade: grade))
            context.keep()
        }
    }

    /// Fotos der Leiste: das Foto für die Übergabe (ggf. freigestellt), danach Etikett und Mängel.
    private var stripPhotos: [UIImage] {
        ResultForm.stripPhotos(main: listingImage, all: photos)
    }

    /// Hängeetikett mit dem Preis (nur Grundstil „Preisauszeichner“): Lochung links, leicht schräg, Zahl in DM Mono.
    private func priceTagView(_ tag: ResultHead.PriceTag) -> some View {
        let style = SurfaceStyle.current
        let price = Money.format(tag.price, currency: tag.currency)
        let low = Money.format(tag.low, currency: tag.currency)
        let high = Money.format(tag.high, currency: tag.currency)
        return HStack {
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: price)
                    .font(WWFont.figure(32, relativeTo: .largeTitle))
                    .foregroundStyle(style.accentText.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                if !tag.chosen {
                    Text(T("result.tag.suggested"))
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(style.secondaryText.color)
                } else if let kind = listingKind, kind != .giveaway {
                    Text(kind.label)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(style.secondaryText.color)
                }
                Text(T("result.tag.range", low, high))
                    .font(.footnote)
                    .foregroundStyle(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 12)
            .padding(.trailing, 14)
            .padding(.leading, 28)
            .background(style.card.color)
            .overlay(RoundedRectangle(cornerRadius: style.thumbnailRadius, style: .continuous)
                .strokeBorder(style.lineColor.color, lineWidth: style.lineWidth))
            .overlay(alignment: .leading) {
                Circle()
                    .strokeBorder(style.lineColor.color, lineWidth: style.lineWidth)
                    .background(Circle().fill(style.background.color))
                    .frame(width: 10, height: 10)
                    .padding(.leading, 10)
            }
            .rotationEffect(.degrees(-2))
            .frame(maxWidth: 260, alignment: .leading)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("result.tag.a11y", price, low, high))
    }

    /// Fotoleiste oben im Formular: alle Fotos der Aufnahme nebeneinander, Antippen vergrößert. Darunter wie bisher
    /// „Freistellen“ und die Wahl des Fotos für die Übergabe.
    private var photoStrip: some View {
        let style = SurfaceStyle.current
        let shots = stripPhotos
        let labels = ResultForm.photoLabels(count: shots.count)
        let shape = RoundedRectangle(cornerRadius: style.thumbnailRadius, style: .continuous)
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            // Die Ware groß (Bilder 22.12.): Ein einzelnes Foto füllt die Breite, statt klein neben leerer Fläche zu stehen.
            if shots.count == 1, let shot = shots.first {
                Button {
                    Haptics.tick()
                    enlargedPhoto = 0
                } label: {
                    Color.clear
                        .frame(maxWidth: .infinity).frame(height: 320)
                        // Oben beginnen: Kragen und Etikett gehören ins Bild.
                        .overlay(alignment: .top) { Image(uiImage: shot).resizable().scaledToFill() }
                        .clipShape(shape)
                        .contentShape(shape)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("form.photos.title"))
                .accessibilityHint(T("form.photo.enlarge"))
            } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: style.spacing.s) {
                    ForEach(Array(shots.enumerated()), id: \.offset) { index, shot in
                        Button {
                            Haptics.tick()
                            enlargedPhoto = index
                        } label: {
                            VStack(alignment: .leading, spacing: style.spacing.xs) {
                                Image(uiImage: shot)
                                    .resizable().scaledToFill()
                                    // Leitfaden Frage 19: derselbe Ausschnitt wie in Liste, Fahrplan und Stapel-Karte.
                                    .frame(width: StackDrop.photoWidth, height: StackDrop.photoWidth * ItemPhoto.aspect)
                                    .clipShape(shape)
                                    .overlay(shape.strokeBorder(style.cardBorder.color, lineWidth: 1))
                                if index < labels.count {
                                    Text(labels[index])
                                        .font(theme.font(.footnote))
                                        .foregroundStyle(style.secondaryText.color)
                                        .lineLimit(1)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(index < labels.count ? labels[index] : T("form.photos.title"))
                        .accessibilityHint(T("form.photo.enlarge"))
                    }
                }
                .padding(.vertical, style.spacing.xs)
            }
            .modifier(PhotoCrate(on: style.ownFonts, count: shots.count, limit: ItemPhotos.maxPhotos))
            }
            LargeTypeRow(spacing: style.spacing.s) {  // WW-0154: bei größter Schrift untereinander, nichts läuft hinaus
                Button {
                    showStudio = true
                } label: {
                    Label(T("result.studio"), systemImage: "wand.and.stars")
                        .font(theme.font(.footnote))
                        .largeTypeLineLimit(1)
                        .frame(minHeight: PremiumMetrics.tapTarget)
                }
                .buttonStyle(.bordered)
                .tint(style.accent.color)
                .accessibilityLabel(T("result.studio.a11y"))
                if studioImage != nil {
                    Picker(T("photo.choice"), selection: $useStudio) {
                        Text(T("photo.choice.original")).tag(false)
                        Text(T("photo.choice.studio")).tag(true)
                    }
                    .pickerStyle(.menu)
                    .font(theme.font(.footnote))
                    .tint(style.accent.color)
                    .onChange(of: useStudio) { _, _ in applyStudio() }
                }
            }
        }
        .padding(.top, style.spacing.s)
        .sheet(isPresented: $showStudio) {
            PhotoStudioView(image: image) { cleaned in
                // W-A9 wie in der bisherigen Fassung: Das Original bleibt, das freigestellte Bild kommt dazu.
                studioImage = cleaned
                useStudio = true
                applyStudio()
            }
        }
        .sheet(isPresented: Binding(get: { enlargedPhoto != nil }, set: { if !$0 { enlargedPhoto = nil } })) {
            enlargedPhotoSheet(shots: shots, labels: labels)
        }
    }

    /// Ein Foto der Leiste groß, mit „Schließen“.
    private func enlargedPhotoSheet(shots: [UIImage], labels: [String]) -> some View {
        let index = min(max(enlargedPhoto ?? 0, 0), max(shots.count - 1, 0))
        return NavigationStack {
            Group {
                if shots.indices.contains(index) {
                    Image(uiImage: shots[index])
                        .resizable().scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(SurfaceStyle.current.spacing.m)
                        .accessibilityLabel(index < labels.count ? labels[index] : T("form.photos.title"))
                }
            }
            .navigationTitle(index < labels.count ? labels[index] : T("form.photos.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Group {
                        Button { enlargedPhoto = nil } label: { BarCloseLabel(T("common.close")) }
                    }
                    .barInk()
                }
            }
        }
    }

    private var requiredConfirmed: Bool {
        Selling.requiredFacts(current).allSatisfy { confirmed.contains($0.id) }
    }

    /// „Du bestätigst: …“ über dem festen Knopf: alle sicheren Angaben, der Zustand mit seinen Mängeln, dazu der gewählte Preis.
    private var handoverSummary: String {
        let facts = PriceStep.confirmSummary(current)
        guard let price = listingPrice else { return facts }
        return T("result.handover.summary.price", facts, Money.format(price, currency: current.price.normalized.currency))
    }

    /// „Marke fehlt“ als Zeile in der Angaben-Karte. Die fehlende Größe hat ihre eigene Frage direkt unter dem Inserat.
    private var missingTitle: String? {
        guard canReanalyze, analysis.item.brand.isEmpty else { return nil }
        return T("result.labelHint.brand")
    }

    private var parcelSuggestion: ParcelSize {
        Selling.suggestedParcel(for: current, profile: Selling.shipping)
    }

    /// Hinweise direkt vor dem Übergabe-Knopf: was der Plattform noch fehlt (W-13) und was der Tipp bestätigt.
    /// `compact`: in der festen Leiste auf wenige Zeilen begrenzt; bei sehr großer Schrift stehen sie ungekürzt im Inhalt.
    @ViewBuilder
    private func handoverNotes(compact: Bool) -> some View {
        if !gaps.isEmpty {
            // In der festen Leiste die kurze Fassung, damit sie niedrig bleibt; ungekürzt derselbe Satz wie im Stapel.
            Text(T(compact ? "result.gap.short" : "stackitem.gap.before", platform.name, Selling.gapText(gaps)))
                .font(theme.font(.footnote)).foregroundStyle(Color.openText)
                .lineLimit(compact ? 2 : nil).minimumScaleFactor(compact ? 0.85 : 1)
                .multilineTextAlignment(compact ? .center : .leading)
                .fixedSize(horizontal: false, vertical: !compact)
        }
        if !requiredConfirmed {
            Text(T("result.handover.summary", handoverSummary))
                .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                .lineLimit(compact ? 3 : nil)
                .multilineTextAlignment(compact ? .center : .leading)
                .fixedSize(horizontal: false, vertical: !compact)
        }
    }

    /// Nach der Übergabe: zur Plattform wechseln, falls das Teilen-Menü nicht alles übernimmt. Der Knopf sagt, was folgt (W-A18).
    private var openPlatformCard: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                // Lehre aus GainPlate: Jede Aktion bestätigt mit dem konkreten Ergebnis und nennt den nächsten Schritt.
                // Signatur-Moment (Leitfaden Frage 23): Das Foto wandert als kleine Karte auf den Stapel.
                HStack(alignment: .center, spacing: 12) {
                    StackDropMark(image: listingImage)
                    VStack(alignment: .leading, spacing: 0) {
                        Label(T("result.handedOver.done"), systemImage: "checkmark.circle")
                            .font(theme.font(.body, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        // Leitfaden Frage 5: genau dieses Teil wieder aus dem Stapel nehmen.
                        if let savedItem, ResultUndo.allowed(stage: savedItem.stage) {
                            TextButton(T("result.undo"), systemImage: "arrow.uturn.backward", strong: false) { undoHandover() }
                                .accessibilityHint(T("result.undo.hint"))
                        }
                    }
                    Spacer(minLength: 0)
                }
                // Nach einem Plattformwechsel ist der kopierte Text der alten Plattform weg (W-12): Das steht hier,
                // mit dem Weg, den Text für die neue Plattform zu bekommen.
                let textCopied = AfterShare.textStillCopied(copiedFor: sharedOwner, current: clipboardOwner)
                if !textCopied {
                    Text(T("result.open.hint.switched", platform.name))
                        .font(theme.font(.footnote)).foregroundStyle(Color.openText)
                        .fixedSize(horizontal: false, vertical: true)
                    TextButton(T("result.handover", platform.name), systemImage: "square.and.arrow.up") { handOver() }
                }
                TextButton(T("result.open.platform", platform.name), systemImage: "arrow.up.forward.app") {
                    Task {
                        // Die Plattform öffnet sich nur, wenn das Foto wirklich gesichert ist; sonst sagt die Karte, dass es fehlt.
                        let saved = await Handover.saveToPhotos([listingImage])
                        switch AfterShare.afterSave(saved: saved) {
                        case .openPlatform:
                            photoMissing = false
                            await openSellPage()
                        case .reportMissing:
                            Haptics.warning()
                            // WW-0059: Verweigerter Fotozugriff bekommt den Hinweis mit dem Weg in die Einstellungen.
                            if let denied = ShareFailure.afterSaveFailed() {
                                shareNotice = denied.notice(platformName: platform.name)
                            } else {
                                Announce.say(T("result.photo.missing", platform.name))  // WW-0153
                            }
                            photoMissing = true
                        }
                    }
                }
                if photoMissing {
                    Text(T("result.photo.missing", platform.name))
                        .font(theme.font(.footnote)).foregroundStyle(Color.openText)
                        .fixedSize(horizontal: false, vertical: true)
                    TextButton(T("result.open.withoutPhoto", platform.name), systemImage: "arrow.up.forward.app") {
                        Task { await openSellPage() }
                    }
                } else {
                    Text(T(AfterShare.hintKey(textCopied: textCopied), platform.name)).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // W-13: In Wiederwert fertig, aber der Plattform fehlt noch eine Pflichtangabe. Online ist damit nichts.
                if !gaps.isEmpty {
                    Text(T("stackitem.atPlatform.body", platform.name, Selling.gapText(gaps)))
                        .font(theme.font(.footnote)).foregroundStyle(Color.openText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // W-A8: Der Mangel steht im Text; das Foto davon lädt der Verkäufer bei der Plattform selbst hoch.
                let flaws = Selling.flawsText(current)
                if !flaws.isEmpty {
                    Text(T("handover.flawPhoto", flaws, platform.name))
                        .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// Ins Inserat kommt nur ein Preis, den der Verkäufer bewusst gewählt hat. Vor der Wahl und „ohne Preis“: keiner.
    private var listingPrice: Double? {
        PriceStep.listingPrice(decision, showPrice: showPrice)
    }

    /// WW-0005: Preisart im Inserat; nur mit Schalter, sonst `nil` (Text wie bisher).
    private var listingKind: PriceKind? {
        PriceStep.listingKind(decision, showPrice: showPrice, enabled: newSurface)
    }

    /// Mit gewähltem Preis steht der Versand direkt bei „Dir bleiben“; sonst als eigene Karte weiter unten.
    private var shippingInPriceStep: Bool {
        showPrice && listingPrice != nil
    }

    /// WW-0103: Eingabefeld und Knopf nebeneinander, bei größter Schrift (neue Oberfläche) untereinander.
    private var fieldRowLayout: AnyLayout {
        LargeType.stacks(dynamicTypeSize, surfaceOn: newSurface)
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
    }

    /// WW-0103: In der neuen Oberfläche sind die Knöpfe neben Feldern so groß wie jedes Tippziel.
    private var fieldButtonHeight: CGFloat { newSurface ? PremiumMetrics.tapTarget : 32 }

    private func setDecision(_ value: PriceDecision) {
        Haptics.tick()
        pricePreselected = false
        decision = value
        priceFocused = false
        applyDecision()
    }

    /// Preiswahl am gespeicherten Teil merken (Betrag und Herkunft; „ohne Preis“ = 0 und „none“).
    private func applyDecision() {
        guard let savedItem, let decision else { return }
        // WW-0102: Ein nur vorgewählter Preis bleibt am Teil ungeprüft, bis der Verkäufer selbst etwas tut.
        PriceStep.apply(ResultPreselect.stored(decision, preselected: pricePreselected), to: savedItem)
        context.keep()
    }

    /// Versand-Angaben am gespeicherten Teil merken.
    private func applyShipping() {
        guard let savedItem, savedItem.shippingSelection != shipping else { return }
        savedItem.shippingSelection = shipping
        context.keep()
    }

    /// Freigestelltes Bild und die Wahl am gespeicherten Teil merken. Das Originalfoto wird dabei nie überschrieben (W-A9).
    private func applyStudio() {
        guard let savedItem else { return }
        savedItem.studioPhoto = studioImage.flatMap { ImagePrep.thumbnailJPEG($0) }
        savedItem.useStudioPhoto = useStudio && studioImage != nil
        context.keep()
    }

    /// Getippte Größe übernehmen: lokal, ohne neue Auswertung. Ein schon abgelegtes Teil bekommt sie mit.
    private func applySize() {
        let value = sizeText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        Haptics.tick()
        typedSize = value
        sizeFocused = false
        if let savedItem {
            // Die gewählte Zustandsstufe bleibt dabei erhalten.
            savedItem.analysisData = try? JSONEncoder().encode(FactPick.withCondition(PriceStep.withSize(analysis, size: value), grade: conditionGrade))
            context.keep()
        }
    }

    /// WW-0006: Mit neuer Oberfläche erst die Vorschau (gebaut aus `Selling.handoverPayload`, wie die Übergabe), sonst wie bisher direkt teilen.
    private func handOverOrPreview() {
        // WW-0046: Ohne Preis zuerst zum Preis-Schritt; der nächste Tipp teilt wie bisher.
        if PriceStep.leadsToPriceFirst(surfaceOn: NewSurface.isOn, showPrice: showPrice, decision: decision,
                                       listingPrice: listingPrice, seen: priceSeen) {
            priceSeen = true
            scrollToPriceTick += 1
            return
        }
        // WW-0070/0163: Beim dritten Weitergeben einmal die Börsen einrichten; vorher und danach geht es von selbst weiter.
        if BoerseSetup.needsSetup(item: savedItem?.id, surfaceOn: newSurface) {  // WW-0173
            showBoerseSetup = true
            return
        }
        // WW-0102: Weitergeben ist der eigene Schritt; ab hier gilt der vorgewählte Preis als bewusst gewählt.
        pricePreselected = false
        // Bei ausgeschaltetem Schalter nichts vorbereiten: das Verhalten bleibt wie bisher.
        // Die Vorschau braucht das abgelegte Teil; beim ersten Tipp ist es noch nicht abgelegt (Fehler 6.12.: die Vorschau
        // erschien nie, der Knopf teilte sofort). Ablegen ist ohnehin der erste Schritt von `handOver()`.
        if newSurface { saveOnly() }
        // WW-0166/0170: je Teil einmal zählen, und zwar mit der Kennung des abgelegten Teils. Vor dem Ablegen gäbe es nur
        // eine Wegwerf-Kennung, und derselbe Teil zählte beim nächsten Tipp ein zweites Mal (Bewertung 23:38 Nr. 2).
        if newSurface, let id = savedItem?.id { BoerseSetup.noteHandover(item: id) }
        // WW-0079 (Nachtrag 17:05): Mit gewählten Börsen sichtbar weiter zum Assistenten dieser Börsen.
        if ResultPreselect.target(surfaceOn: newSurface, chosen: BoerseSetup.load().chosen, usable: analysis.isUsable) == .boersen,
           savedItem != nil {
            applyDecision()
            applyShipping()
            // WW-0179: Ist klar, welche Börse gemeint ist, öffnet ihre Einstell-Hilfe direkt (ein Tipp statt zwei).
            if let saved = savedItem,
               let id = BoerseDirect.target(chosen: BoerseSetup.load().chosen, last: BoerseDirect.last(),
                                            alreadyOn: { saved.isAlreadyOn($0) }, surfaceOn: newSurface) {
                directBoerse = id
                Announce.sayAfterTransition(BoerseDirect.announcement(Boerse.find(id).name))
                return
            }
            scrollToBoersenTick += 1
            return
        }
        let payload = newSurface ? previewPayload() : nil
        guard ListingPreview.opens(surfaceOn: newSurface, hasPayload: payload != nil), let payload else { handOver(); return }
        let price = listingPrice.map { Money.format($0, currency: current.price.normalized.currency) }
        let fee = ListingPreview.feeNote(decision: decision, platform: platform, selection: shipping,
                                         currency: current.price.normalized.currency, showPrice: showPrice)
        let more = ResultForm.sharePhotos(main: listingImage, all: photos, surfaceOn: newSurface).dropFirst()
            .compactMap { $0.jpegData(compressionQuality: 0.85) }
        preview = ListingPreview(payload: payload, priceText: price, feeNote: fee, morePhotos: more)
    }

    /// Inhalt der Übergabe, wie `handOver()` ihn gleich bildet: gewählter Preis und Versand am Teil, sichere Angaben bestätigt.
    private func previewPayload() -> HandoverPayload? {
        guard let savedItem else { return nil }
        applyDecision()
        applyShipping()
        return Selling.handoverPayload(for: savedItem, platform: platform, showPrice: showPrice,
                                       confirmed: Selling.bulkConfirm(current, alreadyConfirmed: confirmed),
                                       edits: edits, editsOwner: savedItem.id, shipping: Selling.shipping)
    }

    /// Fester Knopf: zählt als Bestätigung aller sicheren Angaben (der Knopf und die Zeile darüber nennen sie) und öffnet das Teilen-Menü.
    private func handOver() {
        Haptics.success()
        // Stand vor dem ersten Ablegen merken: „Rückgängig“ stellt ihn wieder her.
        if !handedOver { beforeHandover = HandoverSnapshot(decision: decision, confirmed: confirmed) }
        handedOverBefore = handedOver
        shareNotice = nil
        undone = false
        // Ohne gewählten Preis sagt der Knopf „Inserat ohne Preis teilen“: Das ist dann die bewusste Wahl (Herkunft „none“),
        // das Teil hängt nicht in „zu prüfen“. Ein zweites Fenster gibt es nicht.
        // WW-0005: „Zu verschenken“ bleibt dabei erhalten (ohne Schalter gibt es die Wahl nicht, alles wie bisher).
        decision = PriceStep.handoverDecision(decision, listingPrice: listingPrice)
        confirmed = Selling.bulkConfirm(current, alreadyConfirmed: confirmed)
        lastPlatform = platform.rawValue
        markCopied()
        if let savedItem {
            savedItem.marketplace = platform.rawValue
            // Was der Verkäufer bestätigt hat, gilt auch für Stapel, Fahrplan und Tabelle.
            savedItem.confirmedFacts = confirmed
            context.keep()
            applyDecision()
        }
        // W-14: Ohne abgelegtes Teil (unbrauchbare Auswertung) gibt es keine Übergabe.
        guard let stored = savedItem else { return }
        // Bewusst abgelegt: keine bloße Sicherung mehr.
        ResultDrafts.forget(item: stored.id)
        autoSaved = false
        var text = Selling.applying(edits, to: Selling.listing(current, for: platform, price: listingPrice, shipping: Selling.shipping, confirmed: confirmed,
            parcelLine: Selling.parcelListingLine(Selling.shippingPlan(shipping, platform: platform), choice: Selling.shipping),
            priceKind: listingKind,
            categoryLine: newSurface ? PlatformCategory.listingLine(current, confirmed: confirmed, platform: platform) : nil,
            dimensionsLine: newSurface ? savedItem.flatMap(ItemDimensions.line(of:)) : nil), platform: platform)
        text.text = Selling.ensuringFlaws(in: text.text, analysis: current, confirmed: confirmed)
        // W-12: Teilen-Inhalt und Zwischenablage jedes Mal neu aus diesem Teil, mit Vermerk, wem der Text gehört.
        shareItems = ListingHandover.items(title: text.title, text: text.text, photos: ResultForm.sharePhotos(main: listingImage, all: photos, surfaceOn: newSurface),
                                           owner: clipboardOwner)
        sharedOwner = clipboardOwner
        sharedText = ListingHandover.clipboardText(title: text.title, text: text.text)
        photoMissing = false
        afterShareBack = false
        handedOver = true
    }

    /// WW-0059: Das Teilen-Menü ist zu. Nur mit neuer Oberfläche: Abbruch heißt „nichts übergeben“, mit ruhigem Hinweis.
    /// Der Stand des Teils (`stage`) ändert das Teilen nie; ihn setzt allein „Ja, ist online“.
    private func shareClosed(completed: Bool) {
        let outcome = ShareFailure.afterShare(completed: completed, wasHandedOver: handedOverBefore)
        guard let failure = outcome.failure else { return }
        handedOver = outcome.handedOver
        shareItems = nil
        shareNotice = failure.notice(platformName: platform.name)
    }

    /// WW-0076: Liegt der Text dieses Teils und dieser Plattform noch als „kopiert“ vor, wird er beim Öffnen neu kopiert.
    private func recopyShared() {
        guard AfterShare.textStillCopied(copiedFor: sharedOwner, current: clipboardOwner), let sharedText else { return }
        HandoverClipboard.copy(sharedText, owner: clipboardOwner)
    }

    /// WW-0059: Plattform öffnen; fehlt die App, öffnet die Webseite und ein Hinweis sagt das (nur neue Oberfläche).
    private func openSellPage() async {
        recopyShared()
        if NewSurface.isOn {
            let opened = await PlatformOpening.openOnDevice(platform)
            shareNotice = opened.failure()?.notice(platformName: platform.name)
        } else {
            await UIApplication.shared.open(platform.sellURL)
        }
    }

    /// Leitfaden Frage 5: „Rückgängig“ nimmt genau dieses Teil wieder aus dem Stapel und stellt die Ansicht auf den Stand
    /// vor dem Ablegen. Die Auswertung selbst bleibt gezählt (Gratis-Teil und faire Grenze); das sagt die Zeile danach.
    private func undoHandover() {
        guard let item = savedItem, ResultUndo.allowed(stage: item.stage) else { return }
        Haptics.tick()
        ResultDrafts.forget(item: item.id)
        savedItem = nil
        CutoutStore.shared.forget(item.id)
        context.delete(item)
        context.keep()
        handedOver = false
        leftAfterHandover = false
        askOnline = false
        shareItems = nil
        sharedOwner = nil
        sharedText = nil
        photoMissing = false
        autoSaved = false
        if let snapshot = beforeHandover {
            decision = snapshot.decision
            confirmed = snapshot.confirmed
        }
        beforeHandover = nil
        undone = true
        // WW-0153 (A19): Der Knopf mit dem Fokus verschwindet; die Zeile darunter wird angesagt.
        Announce.say(isDemo ? T("result.undo.done") : T("result.undo.done") + " " + T("result.undo.counted"))
        // W-12: Der eben kopierte Text gehörte zum entfernten Teil.
        HandoverClipboard.enter(owner: clipboardOwner)
    }

    private var undoneNote: some View {
        Label(isDemo ? T("result.undo.done") : T("result.undo.done") + " " + T("result.undo.counted"), systemImage: "arrow.uturn.backward")
            .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// WW-0026: „Im Stapel abgelegt. Noch nicht online.“ mit „Rückgängig“, solange das Teil noch nicht online ist.
    private func savedNote(_ item: ClosetItem) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Label(T("result.handedOver.done"), systemImage: "square.stack.3d.up")
                .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
            if ResultUndo.allowed(stage: item.stage) {
                TextButton(T("result.undo"), systemImage: "arrow.uturn.backward", strong: false) { undoHandover() }
                    .accessibilityHint(T("result.undo.hint"))
            }
        }
    }

    private var autoSavedNote: some View {
        Label(T("result.autosaved"), systemImage: "square.stack.3d.up")
            .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Dieselbe Aufnahme wurde nach einer Sicherung neu bewertet: Das neue Ergebnis ersetzt die Sicherung, solange der
    /// Verkäufer an ihr noch nichts getan hat. So entsteht kein zweites Teil.
    private func dropStaleAutoSave() {
        guard savedItem == nil, let id = ResultDrafts.autoSavedItem(for: captureID) else { return }
        ResultDrafts.forget(item: id)
        let all = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
        guard let stale = all.first(where: { $0.id == id }),
              ResultDrafts.replaceable(stage: stale.stage, listingReadyAt: stale.listingReadyAt) else { return }
        CutoutStore.shared.forget(stale.id)
        context.delete(stale)
        context.keep()
    }

    private var header: some View {
        // Bei sehr großer Schrift untereinander: Neben dem Foto bliebe für den Namen kaum Platz (W-A17).
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        return layout {
            VStack(spacing: 8) {
                Image(uiImage: listingImage)
                    .resizable().scaledToFill()
                    // Leitfaden Frage 19: derselbe Ausschnitt wie in Liste, Fahrplan und Stapel-Karte, hier groß.
                    .frame(width: StackDrop.photoWidth, height: StackDrop.photoWidth * ItemPhoto.aspect)
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                    .accessibilityLabel(T(useStudio && studioImage != nil ? "photo.choice.studio" : "photo.choice.original"))
                // Als Knopf erkennbar und mit einem Wort, das sagt, was passiert (Design-Prüfung Punkt 15).
                Button {
                    showStudio = true
                } label: {
                    Label(T("result.studio"), systemImage: "wand.and.stars")
                        .font(theme.font(.footnote))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        // Leitfaden: Tippfläche mindestens 44 hoch (mit dem Rand der Taste).
                        .frame(minHeight: 32)
                }
                .buttonStyle(.bordered)
                .tint(theme.link)
                .accessibilityLabel(T("result.studio.a11y"))
                if studioImage != nil {
                    // Wählbar: Original oder freigestelltes Bild für die Übergabe.
                    Picker(T("photo.choice"), selection: $useStudio) {
                        Text(T("photo.choice.original")).tag(false)
                        Text(T("photo.choice.studio")).tag(true)
                    }
                    .pickerStyle(.menu)
                    .font(theme.font(.footnote))
                    .tint(theme.link)
                    .onChange(of: useStudio) { _, _ in applyStudio() }
                }
            }
            .sheet(isPresented: $showStudio) {
                PhotoStudioView(image: image) { cleaned in
                    // W-A9: Das Original bleibt. Das freigestellte Bild kommt dazu und ist für die Übergabe vorgewählt,
                    // weil der Verkäufer es gerade erstellt hat; er kann jederzeit zurück zum Original.
                    studioImage = cleaned
                    useStudio = true
                    applyStudio()
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                if !analysis.item.brand.isEmpty {
                    HStack(spacing: 8) {
                        // Leitfaden Abschnitt 7: keine Großbuchstaben als Schmuck, Akzentfarbe nur für die Hauptaktion.
                        Text(analysis.item.brand)
                            .font(theme.font(.body, weight: .semibold))
                            .foregroundStyle(Color.quietText)
                        if analysis.brandConfidence == "low" {
                            Image(systemName: "questionmark.circle").font(.caption).foregroundStyle(Color.quietText)
                                .accessibilityLabel(T("result.brandUnsure"))
                        }
                    }
                }
                // Belegregel: Der Name nennt nur Belegtes oder vom Verkäufer Bestätigtes („Lederschuhe“ → „Schuhe“).
                Text(Selling.safeTitle(current, confirmed: confirmed))
                    .font(theme.font(.body, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                FlowLayout(spacing: 8) {
                    ForEach(facts, id: \.self) { Chip($0) }
                }
            }
        }
        .padding(.top, 8)
    }

    private var facts: [String] {
        [current.item.size.isEmpty ? "" : T("result.size", current.item.size), analysis.item.color, analysis.item.material]
            .filter { !$0.isEmpty }
    }

    // MARK: Eine Rückfrage: Größe

    private var sizeQuestionOpen: Bool {
        !handedOver && !sizeSkipped && PriceStep.needsSizeQuestion(current)
    }

    /// Fehlende Größe direkt unter dem Inserat (Astra 4, E6): eintippen oder bewusst ohne weiter. Keine neue Auswertung.
    /// „Etikett fotografieren“ gibt es hier nicht: Das löst eine neue Auswertung aus und steht darum nur bei unsicherer Marke (`LabelScanRow`).
    private var sizeQuestion: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("result.labelHint.size"), systemImage: "ruler")
                    .font(theme.font(.body, weight: .semibold))
                Text(T("check.missing.hint")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                // WW-0103: Feld und Knopf bei größter Schrift untereinander.
                fieldRowLayout {
                    TextField("M, 38, W32/L34", text: $sizeText)
                        .font(theme.font(.body, weight: .semibold))
                        .autocorrectionDisabled()
                        .focused($sizeFocused)
                        .submitLabel(.done)
                        .onSubmit(applySize)
                        .padding(.horizontal, 12).padding(.vertical, 12)
                        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .accessibilityLabel(T("check.size"))
                    Button(action: applySize) {
                        Text(T("size.question.add")).frame(minHeight: fieldButtonHeight)
                    }
                        .buttonStyle(.bordered)
                        .tint(theme.link)
                        .disabled(sizeText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                TextButton(T("size.question.skip")) {
                    Haptics.tick()
                    sizeFocused = false
                    sizeSkipped = true
                }
            }
        }
    }

    // MARK: Preis-Schritt

    /// Preis mit einer bewussten Wahl (Astra 4, E5), direkt unter dem Inserat und ohne zweites Fenster.
    /// Vor der Wahl steht nur die grobe Spanne als graue Hilfszeile; kein Einzelpreis, kein „Dir bleiben“, keine Summe.
    private var priceStep: some View {
        let currency = current.price.normalized.currency
        return Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                if showsRevalueNote { RevalueNote(analysis: current, onRevalue: revalue) }
                if let decision, !PriceStep.isOpen(decision) {
                    chosenPrice(decision, currency: currency)
                } else {
                    openPrice(currency: currency)
                }
            }
        }
    }

    /// Die vier Möglichkeiten, alle gleich leise: keine davon ist ein zweiter kräftiger Knopf neben dem festen Knopf unten.
    @ViewBuilder
    private func openPrice(currency: String) -> some View {
        // Altbestand mit ungeprüft übernommener Orientierung: bleibt als offen markiert (Nr. 37), gleiche Wahl.
        let legacy = decision != nil
        let own = Selling.ownComparables(for: current, in: allItems)
        Label(T(legacy ? "price.step.open" : "price.step.title"), systemImage: legacy ? "exclamationmark.circle" : "tag")
            .font(theme.font(.body, weight: .semibold))
            .foregroundStyle(legacy ? Color.openText : Color.primary)
        // WW-0270 (Vorschau „Empfehlung zeigen“): die Spanne als Empfehlung benannt; ab Werk die Hilfszeile wie bisher.
        Text(PriceStep.helperLine(current, recommend: PriceRecommendation.isOn)).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
            .fixedSize(horizontal: false, vertical: true)
        if newSurface {
            // WW-0144 (A13): Quelle und Stand sichtbar; geschätzt und belegt getrennt.
            Label(PriceStep.sourceLine(date: savedItem?.createdAt ?? openedAt, ownSales: own.count,
                                       fromTable: current.priceSource == "table"), systemImage: "info.circle")
                .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
        }
        if let choice = PriceStep.chooseOrientation(current) {
            Button {
                setDecision(choice)
            } label: {
                choiceLabel(T("price.step.useMid", Money.format(choice.askingPrice, currency: currency)))
            }
            .buttonStyle(.bordered)
            .tint(theme.link)
        }
        fieldRowLayout {
            TextField(T("result.ownPrice.placeholder"), text: $ownPriceText)
                .keyboardType(.decimalPad)
                .font(theme.font(.body, weight: .semibold))
                .focused($priceFocused)
                .padding(.horizontal, 12).padding(.vertical, 12)
                .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            Button {
                if let choice = PriceStep.ownPrice(ownPriceText) { setDecision(choice) }
            } label: {
                Text(T("result.ownPrice.take")).frame(minHeight: fieldButtonHeight)
            }
            .buttonStyle(.bordered)
            .tint(theme.link)
            .disabled(PriceStep.ownPrice(ownPriceText) == nil)
        }
        if newSurface {
            // WW-0005: „Zu verschenken“ als eigene bewusste Wahl, ohne Betrag (passt zum Urteil „spenden“).
            // WW-0079 (Video 04:25): direkt beim Preis, gleich unter dem Preisfeld.
            Button {
                setDecision(PriceStep.giveaway())
            } label: {
                quietChoice(T("price.kind.giveaway.choose"), systemImage: "gift")
            }
            .buttonStyle(.plain)
        }
        if let last = own.first, let choice = PriceStep.lastSale(last) {
            Button {
                setDecision(choice)
            } label: {
                choiceLabel(T("result.ownPrice.useLastSale", Money.format(last, currency: currency)))
            }
            .buttonStyle(.bordered)
            .tint(theme.link)
        }
        if let url = Marketplaces.ebay.searchURL(for: Selling.soldSearchQuery(current, confirmed: confirmed)) {
            Button {
                lastSearch = Selling.soldSearchQuery(current, confirmed: confirmed)
                soldURL = url
            } label: {
                quietChoice(T("price.step.sold"), systemImage: "arrow.up.forward.square")
            }
            .buttonStyle(.plain)
        }
        if let lastSearch {
            Text(T("result.soldProof.query", lastSearch)).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
        }
        Button {
            setDecision(PriceStep.withoutPrice())
        } label: {
            // WW-0079 (Video 04:25): „Ohne Preis weiter“ war unverständlich; neue Oberfläche sagt, was passiert.
            quietChoice(T(newSurface ? "price.step.none.new" : "price.step.none"), systemImage: "arrow.right")
        }
        .buttonStyle(.plain)
        if !own.isEmpty {
            Text(T("result.own", own.map { Money.format($0, currency: currency) }.joined(separator: ", ")))
                .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func choiceLabel(_ title: String) -> some View {
        Text(title)
            .font(theme.font(.body, weight: .semibold))
            .largeTypeLineLimit(2).multilineTextAlignment(.center)  // WW-0154
            .frame(maxWidth: .infinity, minHeight: 32)
    }

    /// Ruhige Zeile für die Möglichkeiten, die keinen Preis setzen („Verkäufe ansehen“, „Ohne Preis weiter“):
    /// Text in Akzentfarbe ohne gefüllte Fläche, volle Breite und mindestens 44 hoch als Tippfläche.
    private func quietChoice(_ title: String, systemImage: String) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(theme.font(.body, weight: .semibold))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Image(systemName: systemImage).font(.footnote.weight(.semibold))
                .accessibilityHidden(true)
        }
        .foregroundStyle(theme.accent)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }

    /// Nach der Wahl: der eigene Preis mit Herkunft, „Dir bleiben“ für alle Plattformen mit demselben Preis und der Versand.
    /// Bei „ohne Preis“ nur die Wahl selbst, kein Betrag und kein Erlös.
    @ViewBuilder
    private func chosenPrice(_ decision: PriceDecision, currency: String) -> some View {
        LargeTypeRow(alignment: .firstTextBaseline) {  // WW-0154
            VStack(alignment: .leading, spacing: 4) {
                Text(pricePreselected && newSurface ? T(ResultPreselect.labelKey(PricePreference.load())) : decision.origin.label)
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                if decision.hasPrice {
                    Text(Money.format(decision.askingPrice, currency: currency))
                        .textRole(.figure)
                        // Leitfaden Stufe B: ein gewöhnlicher Wert steht nie in Akzentfarbe.
                        .foregroundStyle(.primary).monospacedDigit()
                        .largeTypeLineLimit(1, minimumScale: 0.7)  // WW-0154
                    // WW-0147 (A7): keine scheingenaue Zahl allein: Spanne und Sicherheitsstufe gleich darunter.
                    if newSurface, let line = PriceStep.rangeLine(current, origin: decision.origin, preselected: pricePreselected) {
                        Text(line).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                        // WW-0156 (A13): Quelle und Stand auch beim vorgewählten oder übernommenen Preis.
                        Text(PriceStep.sourceLine(date: savedItem?.createdAt ?? openedAt,
                                                  ownSales: Selling.ownComparables(for: current, in: allItems).count,
                                                  fromTable: current.priceSource == "table"))
                            .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    // WW-0270 (Vorschau „Empfehlung zeigen“): Empfehlung zum Vergleich neben dem eigenen Preis; sie ändert ihn nie.
                    // Prüfung: Steht die Spanne schon darüber (neue Oberfläche, `rangeLine`), nicht doppelt.
                    if PriceRecommendation.isOn,
                       !(newSurface && PriceStep.rangeLine(current, origin: decision.origin, preselected: pricePreselected) != nil),
                       let recommended = PriceRecommendation.text(current) {
                        Text(recommended).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    Text(T(decision.kind == .giveaway ? "price.kind.giveaway.set" : "price.step.none.set")).font(theme.font(.body, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            TextButton(T("result.ownPrice.change")) {
                ownPriceText = decision.hasPrice ? decision.askingPrice.formatted(.number.precision(.fractionLength(0...2))) : ""
                self.decision = nil
                pricePreselected = false
            }
        }
        if decision.hasPrice {
            if newSurface {
                PriceKindRow(selection: decision.kind) { kind in
                    setDecision(PriceStep.withKind(decision, kind))
                }
            }
            // W-A2: Einstellpreis und Spielraum zum Handeln, nur aus dem eigenen Preis gerechnet.
            if let haggle = Selling.haggleText(ownPrice: decision.askingPrice, currency: currency) {
                Text(haggle).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Ruhe (Lücken-Bericht 3.12.): sichtbar bleibt eine Zeile „Dir bleiben“ für die gewählte Plattform und die Paketgröße.
            // Rechnung, Porto mit Quelle und die anderen Plattformen stehen eine Ebene tiefer, mit angekündigtem Inhalt.
            if let keep = PriceStep.keepLine(decision, platform: platform, selection: shipping, currency: currency) {
                Text(platform.name + ": " + keep.text)
                    .font(theme.font(.body, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            ShippingSection(selection: $shipping, suggestion: parcelSuggestion, platform: platform, showsNotes: false)
            DisclosureGroup(isExpanded: $showCalculation) {
                VStack(alignment: .leading, spacing: 8) {
                    KeepLinesView(decision: decision, platform: platform, selection: shipping, currency: currency)
                    ShippingNotes(selection: shipping, platform: platform)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 8)
            } label: {
                Text(T("result.calc.more")).font(theme.font(.footnote)).frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
                    .multilineTextAlignment(.leading)
            }
            .tint(theme.link)
            .quietDisclosure()
        }
    }

    /// „Wie verlässlich ist das?“: Die beiden Testergebnisse stehen nur hier, mit Stand, dazu Begründung und Herkunft der Spanne.
    private var reliabilitySection: some View {
        DisclosureGroup(isExpanded: $showReliability) {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("result.reliable.body")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                ReasonRow(T("reason.price"), because: Selling.priceReason(of: analysis), systemImage: "text.magnifyingglass")
                Text(Selling.priceSourceNote(of: analysis)).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 8)
        } label: {
            // WW-0079 (Video 04:51): in der neuen Oberfläche leise (Rolle „Zusatz“, graue Schrift) statt in Akzentfarbe.
            if newSurface {
                Text(T("result.reliable.title")).textRole(.note).foregroundStyle(Color.quietText)
                    .frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
            } else {
                Text(T("result.reliable.title")).font(theme.font(.footnote)).frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
            }
        }
        .tint(newSurface ? Color.quietText : theme.accent)
        .quietDisclosure()
    }

    /// WW-0158: Ausfüll-Liste als leise Karte; einmal gesehen, kommt sie nicht wieder.
    private var fillListCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(T("q.fills.title"), systemImage: "checklist").textRole(.bodyStrong)
                .accessibilityAddTraits(.isHeader)
            ForEach(FillList.bullets, id: \.self) { line in
                Text(line).textRole(.note).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            TextButton(T("quiet.ok"), strong: false) {
                WWMotion.change { showFillList = false }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .onAppear { UserDefaults.standard.set(true, forKey: FillList.shownKey) }
    }

    /// WW-0145: Tipps zum Teil und, je nach Erfahrung, Grundlagen.
    private var shownTips: [String] { SellerExperience.tips(analysis.tips, experience: experience) }

    /// WW-0079: Tipps zugeklappt in einer leisen Zeile (gleiche Inhalte wie `TipsCard`).
    private var quietTips: some View {
        DisclosureGroup(isExpanded: $tipsOpen) {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(shownTips, id: \.self) { tip in
                    Text("• " + tip).textRole(.note).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 8)
        } label: {
            Text(T("result.tips")).textRole(.note).foregroundStyle(Color.quietText)
                .frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
        }
        .tint(Color.quietText)
        .quietDisclosure()
    }

    /// Was der Nutzer am Ergebnis ändern kann (Soll P3, P6).
    private var correctionFields: [CorrectionField] {
        [
            CorrectionField(label: T("check.kind"), placeholder: T("correct.kind.ph"), value: analysis.item.category),
            CorrectionField(label: T("correct.brand"), placeholder: T("correct.brand.ph"), value: analysis.item.brand),
            CorrectionField(label: T("correct.size"), placeholder: "M, 38, W32/L34", value: current.item.size),
            CorrectionField(label: T("correct.material"), placeholder: T("correct.material.ph"), value: analysis.item.material),
            CorrectionField(label: T("correct.condition"), placeholder: T("correct.condition.ph"), value: analysis.condition.title)
        ]
    }

    /// Inserat kopiert: Teil ablegen und festhalten, wann das geprüfte Inserat fertig war (nur auf dem iPhone).
    private func markCopied() {
        saveOnly()
        if let savedItem, savedItem.listingReadyAt == nil {
            savedItem.listingReadyAt = .now
            context.keep()
        }
    }

    /// Speichert das Teil, ohne den Fahrplan zu öffnen.
    private func saveOnly() {
        Haptics.tap()
        guard savedItem == nil else { return }
        // W-A9: Gespeichert wird immer das Original; das freigestellte Bild nur zusätzlich (Logik in `ResultSave`).
        guard let item = ResultSave.store(
            existing: savedItem, analysis: current, photo: ImagePrep.thumbnailJPEG(image), strategy: strategy,
            studioPhoto: studioImage.flatMap { ImagePrep.thumbnailJPEG($0) }, useStudio: useStudio,
            confirmed: confirmed, scanPhotos: NewSurface.isOn ? ItemPhotos.stored(from: [image] + Array(photos.dropFirst())) : [],
            in: context
        ) else { return }
        savedItem = item
        undone = false
        applyDecision()
        applyShipping()
        keepEdits()
        let all = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
        Achievements.evaluate(items: all, badges: badges)
    }
}

/// Teilen-Karte: Foto, Name und (wenn eingeschaltet) die geschätzte Spanne, im Stil der App (Vorlage Bidstitch, eigenes Aussehen).
struct ShareCard: View {
    let image: UIImage
    let analysis: ResaleAnalysis
    let showPrice: Bool
    let theme: Theme
    /// Vom Verkäufer einzeln bestätigte Angaben; nur damit steht eine unsichere Marke oder ein Material auf der Karte.
    var confirmed: Set<String> = []

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 320, height: 380).clipped()
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            // Die Karte wird geteilt: Marke und Name folgen der Belegregel.
            let brand = Selling.safeBrand(analysis, confirmed: confirmed)
            if !brand.isEmpty {
                // Leitfaden Abschnitt 7: keine Großbuchstaben als Schmuck, Akzentfarbe nicht an gewöhnlichen Angaben.
                Text(brand).font(.subheadline.weight(.semibold)).foregroundStyle(.black.opacity(0.6))
            }
            Text(Selling.safeTitle(analysis, confirmed: confirmed)).font(.title2.weight(.bold)).foregroundStyle(.black).lineLimit(2)
            // W-A8: Der Mangel bleibt auch auf der Karte, die geteilt wird.
            let flaws = Selling.flawsText(analysis)
            if !flaws.isEmpty {
                Text(T("listing.f.flaws", flaws)).font(.subheadline).foregroundStyle(.black.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if showPrice {
                let price = analysis.price.normalized
                Text(T("sharecard.price", EstimateRange.text(low: price.low, high: price.high) { Money.format($0, currency: price.currency) }))
                    .font(.headline).foregroundStyle(.black.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text("Wiederwert").font(.footnote.weight(.semibold)).foregroundStyle(theme.accent)
        }
        .padding(24)
        .frame(width: 368)
        .background(Color.white)
    }

    @MainActor
    static func render(image: UIImage, analysis: ResaleAnalysis, showPrice: Bool, theme: Theme, confirmed: Set<String> = []) -> UIImage? {
        let renderer = ImageRenderer(content: ShareCard(image: image, analysis: analysis, showPrice: showPrice, theme: theme, confirmed: confirmed))
        renderer.scale = 3
        return renderer.uiImage
    }
}

/// Prüfliste statt Echtheits-Urteil bei oft gefälschten Marken (Vorlage Underpriced/Vendly, ohne Zertifikat).
struct FakeChecklist: View {
    @Environment(\.theme) private var theme
    @State private var open = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(T("result.fakes"), systemImage: "exclamationmark.shield.fill")
                .font(theme.font(.footnote))
                .foregroundStyle(Color.openText)
                .fixedSize(horizontal: false, vertical: true)
            DisclosureGroup(isExpanded: $open) {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(1...5, id: \.self) { index in
                        Label(T("fakes.check.\(index)"), systemImage: "checkmark.circle")
                            .font(theme.font(.footnote))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(T("fakes.check.note")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 8)
            } label: {
                Text(T("fakes.check.title")).font(theme.font(.footnote)).frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
            }
            .tint(theme.link)
            .quietDisclosure()
        }
        .padding(12)
        .background(Color.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
    }
}

/// Zustand mit fünf Punkten und den sichtbaren Mängeln.
struct ConditionCard: View {
    @Environment(\.theme) private var theme
    let condition: Condition

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(T("result.condition")).font(theme.font(.body, weight: .semibold)).foregroundStyle(Color.quietText)
                    Spacer()
                    HStack(spacing: 4) {
                        ForEach(1...5, id: \.self) { index in
                            Circle()
                                .fill(index <= condition.stars ? theme.accent : Color.secondary.opacity(0.2))
                                .frame(width: 9, height: 9)
                        }
                    }
                    .accessibilityHidden(true)
                }
                Text(condition.title).font(theme.font(.body, weight: .semibold))
                if !condition.summary.isEmpty {
                    Text(condition.summary).font(theme.font(.body)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(condition.flaws, id: \.self) { flaw in
                    Label(flaw, systemImage: "exclamationmark.triangle.fill")
                        .font(theme.font(.body))
                        .foregroundStyle(Color.openText)
                }
            }
        }
    }
}

struct TipsCard: View {
    @Environment(\.theme) private var theme
    let tips: [String]

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("result.tips"), systemImage: "lightbulb.fill")
                    .font(theme.font(.body, weight: .semibold))
                    .foregroundStyle(theme.accent)
                ForEach(tips, id: \.self) { tip in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "plus.circle.fill").foregroundStyle(theme.accent).font(.subheadline).accessibilityHidden(true)
                        Text(tip).font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }
}

/// Urteil "Lohnt sich das Einstellen?" ganz oben (Soll V3).
struct VerdictCard: View {
    @Environment(\.theme) private var theme
    let verdict: SellVerdict

    private var tint: Color {
        switch verdict {
        // Grobe Einschätzung (Nr. 37): keine grüne „sicher“-Farbe über einer unsicheren Zahl.
        case .worthIt: return theme.accent
        case .bundle: return .openText
        case .donate: return .pink
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: verdict.systemImage)
                .font(.title3.weight(.bold))
                .foregroundStyle(tint)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("verdict.question")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                Text(verdict.title).font(theme.font(.body, weight: .semibold))
                Text(verdict.detail).font(theme.font(.body)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint.opacity(0.1), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// eBay-Seite in der App (Urteil 3, Punkt 5): der Nutzer verlässt Wiederwert nicht und landet danach im Preisfeld.
struct SafariView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController { SFSafariViewController(url: url) }
    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}

/// Wann „Schließen“ nachfragt: nur bei einer brauchbaren, echten, noch nicht abgelegten Bewertung.
enum ResultClose {
    static func shouldAsk(usable: Bool, isDemo: Bool, saved: Bool, storable: Bool) -> Bool {
        usable && !isDemo && !saved && storable
    }

    /// Wann ein Ergebnis beim Wechsel in den Hintergrund im Stapel gesichert wird (Leitfaden Frage 8): unter derselben
    /// Bedingung, unter der „Schließen“ nachfragt. Hat der Verkäufer das Ablegen gerade bewusst rückgängig gemacht,
    /// legt die App es nicht von selbst wieder ab.
    static func shouldKeepOnBackground(usable: Bool, isDemo: Bool, saved: Bool, storable: Bool, undone: Bool) -> Bool {
        shouldAsk(usable: usable, isDemo: isDemo, saved: saved, storable: storable) && !undone
    }
}

/// Fester Knopf unten: in der nahen Fassung (WW-0003) im Stil `SurfacePrimaryButtonStyle`, sonst wie bisher.
private struct ResultPrimaryButton: ViewModifier {
    let newSurface: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if newSurface {
            content.buttonStyle(SurfacePrimaryButtonStyle())
        } else {
            content.planPrimaryButton()
        }
    }
}

/// Fotokiste (Design-Abstimmung 14.12.2026, Platz 1 „Fotokiste und Börsen-Liste“): die Fotoleiste in einem umrandeten
/// Behälter, oben rechts auf dem Rand der Zähler „4 / 10 Fotos“ in der Zahlenschrift. Nur im Grundstil mit eigenen Schriften.
struct PhotoCrate: ViewModifier {
    let on: Bool
    let count: Int
    let limit: Int

    @ViewBuilder
    func body(content: Content) -> some View {
        if on {
            let style = SurfaceStyle.current
            content
                .padding(10)
                .overlay(RoundedRectangle(cornerRadius: style.thumbnailRadius, style: .continuous)
                    .strokeBorder(style.lineColor.color, lineWidth: style.lineWidth))
                .overlay(alignment: .topTrailing) {
                    Text(T("result.crate.count", count, limit))
                        .font(WWFont.figure(13, relativeTo: .footnote))
                        .foregroundStyle(style.primaryText.color)
                        .padding(.horizontal, 6)
                        .background(style.background.color)
                        .offset(x: -12, y: -9)
                }
                .padding(.top, 6)
        } else {
            content
        }
    }
}
