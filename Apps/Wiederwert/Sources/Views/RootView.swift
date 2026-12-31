import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "home"
    @State private var showScan = false
    @State private var showBargain = false
    /// Faire Obergrenze erreicht (`FairCap`): ruhiger Satz statt Kamera.
    /// WW-0237: EIN Blatt-Zustand für „Grenze erreicht“ und „Fotos sortieren“ (vorher zwei Blätter, die sich gegenseitig
    /// verloren gehen konnten). Die Grenze hat Vorrang: Solange sie gezeigt wird, öffnet die Liste nicht.
    @State private var rootSheet: RootSheet?
    /// WW-0237: „Neues Foto“ an der Grenze: Sobald die Kamera zu ist, zeigt das Blatt die Grenze (statt der Liste).
    @State private var pendingCap: AnalysisStart?
    /// WW-0253: In der Kamera „Aus der Mediathek wählen“ getippt: nach dem Schließen „Fotos sortieren“ öffnen.
    @State private var pendingLibrary = false
    private var capReached: AnalysisStart? {
        get { if case .cap(let start)? = rootSheet { return start }; return nil }
        nonmutating set {
            if let newValue { rootSheet = .cap(newValue) } else if case .cap? = rootSheet { rootSheet = nil }
        }
    }
    /// WW-0019 (nahe Fassung): letzte fehlgeschlagene Auswertung als ruhiger Hinweis auf dem Stapel.
    @State private var failureNotice: QuietNotice?
    /// WW-0111: Fotostapel (Warteschlange der sortierten Artikel) und die Fotos für die nächste Auswertung.
    @State private var photoStack: [PhotoStack.Entry] = []
    private var showPhotoStack: Bool {
        get { if case .photoStack? = rootSheet { return true }; return false }
        nonmutating set {
            if newValue {
                if capReached == nil { rootSheet = .photoStack }
            } else if case .photoStack? = rootSheet {
                rootSheet = nil
            }
        }
    }
    @State private var scanPreset: [UIImage] = []
    /// WW-0117: Eintrag des Fotostapels, der gerade ausgewertet wird; verlässt die Warteschlange erst mit brauchbarem Ergebnis.
    @State private var activePhotoEntry: UUID?
    /// WW-0226: „Alle der Reihe nach auswerten“ (nur im neuen Ablauf): Stand der Folge und der zuletzt gestartete Artikel.
    @State private var photoSequence: PhotoSequence?
    @State private var sequenceEntry: UUID?
    /// WW-0237: Satz zum Ende der Folge (in der Liste gezeigt und angesagt).
    @State private var sequenceEnd: PhotoSequence.End?
    /// WW-0128: erst nach dem Laden speichern (sonst würde eine leere Liste die gespeicherte überschreiben).
    @State private var photoStackLoaded = false
    /// WW-0165: Hinweis im Blatt „Fotos sortieren“ (z. B. Fotos eines Artikels nicht lesbar).
    /// WW-0170: Artikel, dessen Fotos sich nicht lesen ließen (der Hinweis gilt nur, solange er in der Liste steht).
    @State private var photoStackUnreadable: UUID?
    @Environment(\.scenePhase) private var scenePhase
    /// WW-0141: Kennung des zuletzt gesicherten (oder geladenen) Stands; gleiche Liste wird nicht noch einmal geschrieben.
    @State private var photoStackSaved: [String] = []
    /// WW-0192: erhöht nach „Sicherung einlesen“; Stapel und Einnahmen stellen damit nur ihre Abfrage neu (kein Neuaufbau).
    @State private var stackGeneration = 0
    /// „Selbst ausfüllen“: Fotos der gescheiterten Auswertung und das eben angelegte Teil, das die Startseite öffnet.
    @State private var failedPhotos: [UIImage] = []
    @State private var openRequest: UUID?
    /// Auf der Fehlerseite „Selbst ausfüllen“ getippt: Das Blatt kommt, sobald die Kamera zu ist.
    @State private var pendingManual = false
    /// Gratis-Teile verbraucht: Die Bezahlseite kommt, sobald die Kamera zu ist; nach dem Kauf geht es dort weiter, wo der Nutzer hinwollte.
    @State private var pendingPay = false
    @State private var payingFor: PaidWay?
    /// Die Bezahlseite der App kommt vor der Kamera (der Kern zeigte sonst in der Kamera seine).
    private var paysFirst: Bool { !core.gate.canScan }

    /// WW-0245: Vorschau-Schalter wirken sofort.
    private let previewWatch = PreviewWatch()

    /// WW-0277 (Video 10.12., D15): Reiter „Einnahmen“ nur ohne neue Oberfläche oder aus dem Archiv zurückgeholt.
    private var showsEarningsTab: Bool { !Video12Archive.hides(.earningsTab) }
    /// Inhaber 14.12.2026: Reiter „Angebot prüfen“ in der neuen Oberfläche im Archiv; der Code bleibt.
    private var showsBargainTab: Bool { !Video12Archive.hides(.bargainTab) }

    /// In Stufen geteilt: als ein einziger Ausdruck braucht der Übersetzer zu lange.
    var body: some View {
        let _ = previewWatch.signature
        withStorage
            .reviewPrompt(core: core, isBusy: showScan || showBargain)
            .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
                guard wants else { return }
                core.wantsImmediateScan = false
                // Bildschirmfoto der Angebots-Prüfung (`-shotBargain YES`).
                if UserDefaults.standard.bool(forKey: "shotBargain") { showBargain = true } else { openScan() }
            }
    }

    private var shell: some View {
        AppShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.stack"), systemImage: "square.stack.3d.up.fill") {
                    StackView(onScan: { openScan() }, failureNotice: failureNotice, onFailureNotice: { action in
                        failureNotice = nil
                        if action == .scan { openScan() }
                    }, onManual: { openManual() }, openRequest: $openRequest, onPhotoStack: NewSurface.isOn ? { showPhotoStack = true } : nil, reloadToken: stackGeneration,
                              pendingPhotos: photoStack.count,
                              // WW-0263 (N2, nur Vorschau „Einnahmen neu“): Kachel „Verkauft“ öffnet die Einnahmen.
                              // WW-0277: nur, solange es den Reiter gibt (Archiv `earningsTab`).
                              onEarnings: PreviewFlag.earnings.isOn && showsEarningsTab ? { tab = "earnings" } : nil)
                },
                ShellTab(id: "bargain", title: T("tab.bargain"), systemImage: "magnifyingglass") {
                    BargainView(onCheck: { openScan(bargain: true) })
                },
                ShellTab(id: "earnings", title: T("tab.earnings"), systemImage: "banknote") {
                    EarningsView(onScan: { openScan() }, reloadToken: stackGeneration)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            // WW-0277 (Video 10.12., D15): Reiter „Einnahmen“ in der neuen Oberfläche im Archiv; der Code bleibt.
            ].filter { ($0.id != "earnings" || showsEarningsTab) && ($0.id != "bargain" || showsBargainTab) },
            selection: $tab,
            // WW-0049: Mit der neuen Oberfläche heißt der Mittelknopf „Fotografieren“ (alte Oberfläche unverändert).
            scanLabel: NewSurface.isOn ? T("scan.button.new") : T("scan.button"),
            scanTitle: NewSurface.isOn ? T("scan.button.new") : T("scan.button"),
            onScan: { openScan() }
        )
        .tellsWhenNotSaved()
        .badgeCelebration(store: badges)
        .onAppear {
            // WW-0193: entfernte Abend-Runde zurücknehmen (geplante Erinnerung).
            RetiredSettings.apply()
            if let start = ScreenshotSupport.startTab, start != "earnings" || showsEarningsTab,
               start != "bargain" || showsBargainTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            // Bildfolgen echter Aufgaben (`-taskShot`): Der Bestand ist beim Start geleert und eben neu angelegt; jetzt die Szene.
            TaskShots.apply(context: context)
            if FairCap.shotReached { capReached = .dayCapReached }
            // Nur für Belegbilder (`-shotManual empty | filled`).
            if TaskShots.manual != nil {
                if TaskShots.manual == "filled" { failedPhotos = TaskShots.manualPhotos() }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { rootSheet = .manual }
            }
        }
        // Testwoche oder Abo: für die faire Obergrenze (`FairCap`), nur aus StoreKit auf diesem iPhone.
        .task(id: core.purchases.hasAccess) { await WiederwertTrial.refresh() }
    }

    private var withCameras: some View {
        shell
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<ResaleAnalysis, ItemResultView>(
                config: withFailurePage(withLibraryEntry(AppRecipe.scanConfig(answers: OnboardingStore.load())), manual: true),
                // WW-0111: Fotos eines sortierten Artikels aus dem Fotostapel statt der Kamera (sonst leer wie bisher).
                presetImages: scanPreset,
                // W-14: Als Gratis-Teil zählt nur ein brauchbares, echtes Ergebnis. Bei Netz-, Guthaben- oder Dienstfehlern
                // zeigt der Kern die Fehlerseite mit „Noch einmal“ und zählt nichts; diese Stelle wird dann nie erreicht.
                // Faire Obergrenze: Dieselbe Stelle zählt jede gelungene Auswertung für dieses iPhone (`FairCap.noteResult`).
                // Der Kern ruft sie auch nach einer Neubewertung mit Ergänzungen auf (zählt dann kein Gratis-Teil).
                countsAsScan: { output in
                    // WW-0019: Ein gelungenes Ergebnis ersetzt den Hinweis zum früheren Fehlversuch.
                    DispatchQueue.main.async {
                        failureNotice = nil
                        // WW-0117: Erst ein brauchbares Ergebnis nimmt den Artikel aus dem Fotostapel.
                        photoStack = PhotoStack.afterResult(photoStack, active: activePhotoEntry, usable: output.isUsable)
                        if output.isUsable { activePhotoEntry = nil }
                    }
                    return FairCap.noteResult(output, isDemo: core.analysis.isDemo, inTrial: WiederwertTrial.isInTrial)
                },
                rejection: { ScanFailure.rejection($0, noItemBody: T("result.none.body")) },
                onFailure: failureHandler,
                // WW-0019: zusätzlich zu „Noch einmal“ ein ruhiger Ausweg zurück zum Stapel.
                fallback: stackFallback,
                onClose: { showScan = false }
            ) { scan in
                ItemResultView(
                    image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                    // Neues Foto derselben Sache: Kamera (auch in der Folge).
                    onRetake: { retake(scan.retake, close: scan.close) },
                    // An der Grenze keine Neubewertung mehr (sie ist eine weitere Auswertung).
                    canReanalyze: scan.canReanalyze && FairCap.start(core) == .allowed,
                    onCorrect: scan.reanalyze,
                    captureID: scan.captureID,
                    photos: scan.images,
                    onDone: { saved in
                        if saved { tab = "home" }
                        scan.close()
                    },
                    // WW-0234: In „Alle der Reihe nach auswerten“ führt „Ablegen und nächstes Teil“ zur nächsten Sache der
                    // Liste (Ablauf schließen), nicht zur leeren Kamera. Neues Foto derselben Sache bleibt die Kamera.
                    onPutAway: sequenceEntry != nil ? { scan.close() } : nil
                )
            }
            .tellsWhenNotSaved()
            .shotFrame()
        }
        .fullScreenCover(isPresented: $showBargain) {
            ScanFlowView<ResaleAnalysis, BargainResultView>(
                config: withFailurePage(AppRecipe.scanConfig(answers: OnboardingStore.load(), checkingOffer: true), manual: false),
                countsAsScan: { FairCap.noteResult($0, isDemo: core.analysis.isDemo, inTrial: WiederwertTrial.isInTrial) },
                rejection: { ScanFailure.rejection($0, noItemBody: T("bargain.none.body")) },
                onClose: { showBargain = false }
            ) { scan in
                BargainResultView(
                    image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                    onRetake: { retake(scan.retake, close: scan.close) },
                    onDone: { scan.close() }
                )
            }
            .shotFrame()
        }
    }

    private var withSheets: some View {
        withCameras
        // „Noch einmal so ein Teil“ gilt für eine Runde: Mit dem Schließen der Kamera endet die Vorlage.
        .onChange(of: showScan) { _, open in
            if !open { RepeatStore.pending = nil }
            // WW-0111: Nach der Auswertung eines Artikels aus dem Fotostapel geht es mit den übrigen weiter.
            if !open, !scanPreset.isEmpty {
                scanPreset = []
                // WW-0226: In der Folge zählt ein Artikel als erledigt, wenn er die Liste verlassen hat (brauchbares
                // Ergebnis). Sonst (Abbruch, Fehler) endet die Folge; der Rest bleibt in der Liste.
                let finished = sequenceEntry.map { id in !photoStack.contains { $0.id == id } } ?? false
                let before = photoSequence
                // WW-0237: An der Grenze endet die Folge hier, auch wenn diese Sache fertig wurde.
                photoSequence = pendingCap != nil ? nil
                    : PhotoSequence.after(photoSequence, finished: finished, remaining: photoStack.count)
                let endedNow = PhotoSequence.end(before: before, after: photoSequence, finished: finished,
                                                 remaining: photoStack.count) != nil
                if let end = PhotoSequence.end(before: before, after: photoSequence, finished: finished,
                                               remaining: photoStack.count) {
                    // WW-0254: Hielt die Folge an, weil nichts Freies mehr da ist, den echten Grund nennen.
                    let reason: PhotoSequence.End = {
                        if case .stopped(let remaining) = end, !core.gate.canScan { return .freeUsed(remaining: remaining) }
                        return end
                    }()
                    if sequenceEnd == nil { sequenceEnd = reason }
                    Announce.sayAfterTransition(sequenceEnd?.text ?? reason.text)
                }
                sequenceEntry = nil
                // WW-0117: Ohne brauchbares Ergebnis (Fehler, Abbruch) bleibt der Artikel an seiner Stelle.
                activePhotoEntry = nil
                // WW-0254: Auch bei leerer Liste öffnen, wenn die Folge mit einem Satz endete (sonst sah man „Fertig“ nicht).
                if pendingCap == nil, !pendingPay, !photoStack.isEmpty || endedNow {
                    // „Selbst ausfüllen“ geht vor; die Fotoliste bleibt und kommt beim nächsten Mal.
                    if !pendingManual { DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { showPhotoStack = true } }
                }
            }
            if !open { showPendingCap() }
            if !open, pendingManual {
                pendingManual = false
                // Das Blatt braucht die geschlossene Kamera (wie `showPendingCap`).
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { rootSheet = .manual }
            }
            if !open, pendingLibrary {
                pendingLibrary = false
                // Das Blatt braucht die geschlossene Kamera (wie `showPendingCap`).
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { showPhotoStack = true }
            }
        }
        .onChange(of: showBargain) { _, open in if !open { showPendingCap() } }
        .onChange(of: core.isPaywallPresented) { _, open in
            guard !open, let wanted = payingFor else { return }
            payingFor = nil
            guard let next = wanted.resumed(canScan: core.gate.canScan, entries: photoStack) else {
                // Ohne Kauf geschlossen: Auch „Noch einmal so ein Teil“ ist damit vorbei, sonst gälte die Vorlage fürs nächste fremde Teil.
                RepeatStore.pending = nil
                return
            }
            // Die Kamera braucht die geschlossene Bezahlseite.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                switch next {
                case .scan: openScan()
                case .bargain: openScan(bargain: true)
                case .entry(let id, let all):
                    guard let entry = photoStack.first(where: { $0.id == id }) else { return openScan() }
                    if all { startSequence() } else { startEntry(entry) }
                }
            }
        }
        .onChange(of: showPhotoStack) { _, open in if !open { photoStackUnreadable = nil } }  // WW-0166
        .sheet(item: $rootSheet) { sheet in
            switch sheet {
            case .cap(let start):
                CapReachedSheet(start: start, onStack: {
                    capReached = nil
                    tab = "home"
                })
            case .photoStack:
            PhotoStackSheet(entries: $photoStack, unreadable: photoStackUnreadable,
                            sequence: photoSequence,
                            sequenceEnd: sequenceEnd,
                            sequenceLeft: core.purchases.hasAccess
                                ? FairCap.left(inTrial: WiederwertTrial.isInTrial, usage: AnalysisQuota.standard.usage())
                                : core.gate.freeScansLeft + core.gate.paidScansLeft,  // WW-0254: auch ohne Abo vorher sagen
                            // WW-0277 (Video 10.12., C10): mehrere Teile der Reihe nach auch in der Werks-Ansicht (neue
                            // Oberfläche), damit je Teil × Börse ein Inserat entsteht; jede Auswertung über den Kern.
                            onAnalyzeAll: NewFlow.isOn || Video12Offer.isOn ? { startSequence() } : nil,
                            onSequenceNext: { if let next = photoStack.first { startEntry(next) } else { photoSequence = nil } },
                            onSequenceStop: { photoSequence = nil },
                            onSequenceEndSeen: {
                                sequenceEnd = nil
                                if photoStack.isEmpty { showPhotoStack = false }  // WW-0254: leere Liste mit „Fertig“ schließen
                            },
                            onAnalyze: { entry in startEntry(entry) })
            case .manual:
                ManualItemView(photos: failedPhotos) { item in
                    failureNotice = nil
                    failedPhotos = []
                    tab = "home"
                    // Erst wenn das Blatt zu ist, sonst geht der Wechsel zum Teil verloren.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { openRequest = item.id }
                }
            }
        }
    }

    private var withStorage: some View {
        withSheets
        // WW-0117: Warteschlange bleibt nach Beenden der App erhalten (nur auf diesem iPhone).
        // WW-0128: Laden und Speichern im Hintergrund, Speichern entprellt (nie Stocken beim Bearbeiten der Liste).
        .task {
            guard NewSurface.isOn else { return }
            let loaded = await PhotoStackStore.loadInBackground()
            // WW-0141: Was vor Ende des Ladens schon dazukam, geht nicht verloren (und überschreibt die gespeicherte Liste nicht).
            photoStack = PhotoStack.mergedAfterLoad(stored: loaded, current: photoStack)
            photoStackSaved = PhotoStackStore.signature(loaded)
            photoStackLoaded = true
        }
        // Kennung ohne Fotoinhalt, damit nicht bei jedem Zeichnen ganze Fotos verglichen werden.
        .task(id: PhotoStackStore.signature(photoStack) + ["\(SaveState.shared.queueAttempt)"]) {
            let signature = PhotoStackStore.signature(photoStack)
            guard photoStackLoaded, signature != photoStackSaved else { return }
            try? await Task.sleep(nanoseconds: PhotoStackStore.saveDelay)
            guard !Task.isCancelled else { return }
            let saved = await PhotoStackStore.saveInBackground(photoStack, ticket: PhotoStackStore.ticket())
            guard !Task.isCancelled else { return }
            SaveState.shared.note(queueFailed: !saved)
            if saved { photoStackSaved = signature }
        }
        // WW-0141: Beim Verlassen der App sofort sichern (die Wartezeit fürs Entprellen könnte sonst abgeschnitten werden).
        // WW-0170: Ansage, die beim Wechsel in eine andere App entstand (z. B. „App fehlt“), erst nach der Rückkehr sprechen.
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active, let text = ReturnSpeech.take() else { return }
            Announce.sayAfterTransition(text)
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .background, photoStackLoaded else { return }
            let signature = PhotoStackStore.signature(photoStack)
            guard signature != photoStackSaved else { return }
            // WW-0150: im Hintergrund schreiben, mit Schonfrist von iOS; neuere Nummer gewinnt gegen ältere Aufträge.
            let entries = photoStack
            let ticket = PhotoStackStore.ticket()
            let before = photoStackSaved
            photoStackSaved = signature
            // WW-0156: Läuft die Schonfrist ab, wird sie sauber beendet (sonst beendet iOS die App).
            var grace = UIBackgroundTaskIdentifier.invalid
            grace = UIApplication.shared.beginBackgroundTask(withName: "photoStack") {
                if grace != .invalid { UIApplication.shared.endBackgroundTask(grace); grace = .invalid }
            }
            Task { @MainActor in
                let saved = await PhotoStackStore.saveInBackground(entries, ticket: ticket)
                SaveState.shared.note(queueFailed: !saved)
                // Nicht gesichert: gilt weiter als offen, sonst versuchte es niemand mehr.
                if !saved { photoStackSaved = before }
                if grace != .invalid { UIApplication.shared.endBackgroundTask(grace); grace = .invalid }
            }
        }
        // WW-0150: „Alle Daten löschen“ leert auch die offene Liste (sonst schriebe die nächste Änderung sie zurück).
        .onReceive(NotificationCenter.default.publisher(for: StackReload.notification)) { _ in
            stackGeneration += 1
        }
        .onReceive(NotificationCenter.default.publisher(for: PhotoStackStore.clearedNotification)) { _ in
            photoStack = []
            photoStackSaved = []
            activePhotoEntry = nil
            SaveState.shared.note(queueFailed: false)
        }
    }

    /// WW-0019 (nahe Fassung): merkt sich eine technisch gescheiterte Auswertung für den Hinweis auf dem Stapel.
    private var failureHandler: ((PhotoCore.ScanFailure) -> Void)? {
        guard NewSurface.isOn else { return nil }
        return { info in
            if case .analysis(let error) = info.reason {
                failureNotice = QuietNotice.failure(error)
                failedPhotos = info.images
            }
            // A19: Was los ist, sagt die eigene Fehlerseite selbst an, genau wie sichtbar (`ScanFailedPage`).
        }
    }

    /// Auswertung eines Artikels aus „Fotos sortieren“ starten (über den normalen Ablauf des Kerns).
    private func startEntry(_ entry: PhotoStack.Entry) {
        let images = PhotoStack.scanImages(entry)
        // WW-0165: Fotos nicht lesbar: Blatt bleibt offen, ein Satz sagt warum (statt stillem Schließen).
        guard !images.isEmpty else {
            photoStackUnreadable = entry.id
            photoSequence = nil
            if let text = PhotoStack.unreadableNotice(entry.id, in: photoStack) { Announce.say(text) }
            return
        }
        photoStackUnreadable = nil
        showPhotoStack = false
        // Zwei Blätter gleichzeitig gehen verloren: erst schließen, dann den Ablauf öffnen.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // P4: Nach dem Kauf geht es mit genau diesen Fotos weiter, eine Folge mit dem Rest der Liste.
            let way = PaidWay.entry(entry.id, all: photoSequence != nil && entry.id == photoStack.first?.id)
            // An der fairen Grenze bleibt der Artikel in der Warteschlange; `openScan` zeigt den ruhigen Satz.
            // WW-0226: Tagesgrenze oder Kaufhinweis beenden die Folge sauber.
            if FairCap.start(core) == .allowed, !paysFirst {
                activePhotoEntry = entry.id
                // Nur die nächste Sache der Folge zählt als Folge-Schritt (ein einzelnes „Auswerten“ dazwischen nicht).
                sequenceEntry = photoSequence != nil && entry.id == photoStack.first?.id ? entry.id : nil
                scanPreset = images
            } else {
                if photoSequence != nil, !paysFirst { sequenceEnd = .capReached(remaining: photoStack.count) }
                photoSequence = nil
            }
            openScan(way: way)
        }
    }

    /// WW-0226: Folge über alle Artikel der Liste starten (nach der Rückfrage „12 Fotos – 12 Auswertungen“ im Blatt).
    private func startSequence() {
        guard let first = photoStack.first else { return }
        photoSequence = PhotoSequence(done: 0, total: photoStack.count)
        sequenceEnd = nil
        startEntry(first)
    }

    /// WW-0019: Ausweg auf der Fehlerseite des Kerns: mit denselben Fotos von Hand weiter. Zurück zum Start führt „Schließen“.
    private var stackFallback: ScanFallback? {
        guard NewSurface.isOn else { return nil }
        return ScanFallback(title: T("manual.title")) { fillManually($0) }
    }

    private func fillManually(_ info: PhotoCore.ScanFailure) {
        failedPhotos = info.images
        pendingManual = true
        showScan = false
        tab = "home"
    }

    /// D4: gescheiterte Auswertung in der Gestaltung von Etikami (nur neue Oberfläche; sonst die Seiten des Kerns).
    private func withFailurePage(_ base: ScanFlowConfig, manual: Bool) -> ScanFlowConfig {
        guard NewSurface.isOn else { return base }
        var config = base
        config.failurePage = { page in
            AnyView(ScanFailedPage(page: page, onManual: manual ? { fillManually(page.failure) } : nil))
        }
        return config
    }

    /// „Selbst ausfüllen“ vom Start aus; nach einer gescheiterten Auswertung mit deren Fotos.
    private func openManual() {
        if failureNotice == nil { failedPhotos = [] }
        rootSheet = .manual
    }

    /// Jeder Weg zur Kamera: zuerst die faire Obergrenze (`FairCap`), danach der Ablauf des Kerns wie bisher
    /// (Zustimmung, Gratis-Teile, Bezahlseite).
    private func openScan(bargain: Bool = false, way: PaidWay? = nil) {
        let start: AnalysisStart = FairCap.start(core)
        guard start == .allowed else {
            RepeatStore.pending = nil
            scanPreset = []
            capReached = start
            return
        }
        guard !paysFirst else {
            scanPreset = []
            payingFor = way ?? (bargain ? .bargain : .scan)
            core.isPaywallPresented = true
            return
        }
        if bargain { showBargain = true } else { showScan = true }
    }

    /// „Neues Foto“ aus einem offenen Ergebnis: an der Grenze statt der Kamera erst den Ablauf schließen, dann den ruhigen
    /// Satz zeigen (zwei Blätter gleichzeitig gehen verloren, darum kurz warten).
    private func retake(_ retake: @escaping () -> Void, close: @escaping () -> Void) {
        let start: AnalysisStart = FairCap.start(core)
        guard start != .allowed else {
            guard !paysFirst else {
                pendingPay = true
                payingFor = showBargain ? .bargain : .scan
                close()
                return
            }
            retake()
            return
        }
        // WW-0237: In der Folge endet sie mit „Grenze erreicht“ (beim letzten Teil mit „Fertig“). Gezeigt wird die
        // Grenze erst, wenn die Kamera zu ist, und die Liste öffnet dann nicht (ein Blatt-Zustand, `showPendingCap`).
        if photoSequence != nil, !scanPreset.isEmpty, !photoStack.isEmpty { sequenceEnd = .capReached(remaining: photoStack.count) }
        pendingCap = start
        close()
    }

    /// WW-0253 (erste fünf Minuten): Im neuen Ablauf führt die Kamera mit einem Tipp zu „Fotos sortieren“ (vorher: Kamera
    /// schließen, dann „Aus der Mediathek wählen“). Nicht, wenn die Kamera schon Fotos einer Sache auswertet.
    private func withLibraryEntry(_ base: ScanFlowConfig) -> ScanFlowConfig {
        guard NewFlow.isOn, scanPreset.isEmpty else { return base }
        var config = base
        config.alternateEntries.append(AlternateEntry(title: T("camera.sortSeveral"), systemImage: "photo.stack") {
            pendingLibrary = true
            showScan = false
        })
        return config
    }

    /// WW-0237: Nach dem Schließen der Kamera die vorgemerkte Grenze zeigen (das Blatt braucht die geschlossene Kamera).
    private func showPendingCap() {
        if pendingPay {
            pendingPay = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { core.isPaywallPresented = true }
            return
        }
        guard let start = pendingCap else { return }
        pendingCap = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { capReached = start }
    }
}

/// Wohin es nach der Bezahlseite weitergeht: dorthin, wo der Nutzer hinwollte (P4).
enum PaidWay: Equatable {
    case scan, bargain
    /// Ein Artikel aus „Fotos sortieren“; `all`: der erste von „Alle der Reihe nach auswerten“.
    case entry(UUID, all: Bool)

    /// `nil`: ohne Kauf geschlossen. Steht der Artikel nicht mehr in der Liste, bleibt die Kamera.
    func resumed(canScan: Bool, entries: [PhotoStack.Entry]) -> PaidWay? {
        guard canScan else { return nil }
        if case .entry(let id, let all) = self {
            guard entries.contains(where: { $0.id == id }) else { return .scan }
            // „Alle“ beginnt immer vorn; steht der Artikel dort nicht mehr, nur ihn allein.
            return .entry(id, all: all && entries.first?.id == id)
        }
        return self
    }
}

/// Faire Obergrenze erreicht: Ergebnis und nächster Schritt, ruhig, ohne Zähler und ohne Kaufhinweis.
/// Stapel, Fahrplan, Teilen und Export bleiben nutzbar.
struct CapReachedSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    let start: AnalysisStart
    let onStack: () -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Image(systemName: "checkmark.circle")
                    .font(.largeTitle)
                    .foregroundStyle(Color.quietText)
                    .accessibilityHidden(true)
                if NewSurface.isOn, let notice = QuietNotice.capReached(start, inTrial: WiederwertTrial.isInTrial) {
                    // Paket WW-0042: ruhiger Hinweis mit Zeitpunkt und Weg zum Stapel.
                    // WW-0135: angesagt erst, wenn das Blatt steht (sonst geht die Ansage beim Erscheinen unter).
                    QuietNoticeCard(notice: notice, announces: false, onAction: { _ in onStack() })
                        .onAppear { Announce.sayAfterTransition(Announce.noticeText(notice)) }
                } else {
                    Text(T("cap.title"))
                        .font(theme.heading(.largeTitle))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(FairCap.reachedText(start))
                        .font(theme.font(.body))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("cap.stillWorks"))
                        .font(theme.font(.footnote))
                        .foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(action: onStack) {
                        Label(T("cap.toStack"), systemImage: "square.stack.3d.up.fill")
                    }
                    .planPrimaryButton()
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            // WW-0103: scrollt in der neuen Oberfläche, damit bei größter Schrift nichts abgeschnitten wird.
            .scrollsOnSurface()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Group {
                        Button { dismiss() } label: { BarCloseLabel(T("common.close")) }
                    }
                    .barInk()
                }
            }
        }
        .presentationDetents([.medium, .large]).solidSheet()
    }
}

/// W-14: Was die App zeigt, wenn eine Auswertung ankam, aber kein brauchbares Ergebnis enthält. Dann gibt es keine
/// Ergebnisseite, also keinen Entwurf, kein „Ablegen“ und kein gezähltes Gratis-Teil; der Hinweis sagt das.
enum ScanFailure {
    static func rejection(_ output: ResaleAnalysis, noItemBody: String) -> ScanRejection? {
        switch Selling.scanVerdict(output) {
        case .usable: return nil
        case .notSellable: return ScanRejection(title: T("result.none.title"), tip: output.note.isEmpty ? noItemBody : output.note)
        case .incomplete: return ScanRejection(title: T("scan.incomplete.title"), tip: T("scan.incomplete.body"))
        }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab items`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<ClosetItem>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoItem", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(ResaleAnalysis.self, from: data) else { return }
        // Passend zu den freien Beispielfotos sample-1 … sample-5 (Resources/Samples/LIZENZEN.md), ohne Markennamen.
        // Belegregel (Astra 4, E2): Bei keinem Beispiel ist ein Material belegt, also nennt auch kein Name eins.
        // Die Ledersohle der Schuhe ist als Fundstelle belegt, nicht das Obermaterial: „Schnürschuhe“, nicht „Lederschuhe“.
        let samples: [(String, String, Double, SaleStage, Double)] = [
            ("Pullover mit Zopfmuster", "Pullover", 28, .listed, 0),
            ("Braune Schnürschuhe", "Halbschuhe", 40, .priced, 0),
            ("Schwarze Sneaker", "Sneaker", 30, .done, 28),
            ("Stiefel mit Kroko-Prägung", "Stiefel", 60, .done, 55),
            ("Dunkles Sakko", "Sakko", 18, .valued, 0)
        ]
        // Woran erkannt und Zustand je Beispiel, damit kein Teil die Angaben des Pullovers zeigt.
        let details: [(String, [String], String)] = [
            ("Form und Zopfmuster", ["Leichte Knötchen an den Ärmeln"], "Gepflegt, keine Löcher oder Flecken."),
            ("Form, Schnürung und Ledersohle", ["Leichte Gehspuren an der Sohle"], "Gepflegt, Absätze kaum abgelaufen."),
            ("Form und Profilsohle", ["Sohle leicht vergilbt"], "Sauber, keine Risse."),
            ("Schaft und Prägung", ["Kleine Kratzer an der Spitze"], "Gepflegt, Reißverschluss läuft."),
            ("Revers und Knopfleiste", [], "Gepflegt, keine Flecken.")
        ]
        for (index, sample) in samples.enumerated() {
            var analysis = demo
            let detail = details[index]
            analysis.evidence = FactEvidence(kind: detail.0, brand: nil, size: nil, material: nil, model: nil)
            analysis.condition.flaws = detail.1
            analysis.condition.summary = detail.2
            analysis.priceReason = nil
            analysis.tips = []
            analysis.listing.hashtags = []
            analysis.listing.description = ([sample.0 + "."] + [detail.2] + detail.1.map { $0 + "." } + ["Privatverkauf, daher keine Rücknahme."]).joined(separator: " ")
            analysis.item.title = sample.0
            analysis.item.brand = ""
            analysis.item.category = sample.1
            analysis.item.size = ""
            analysis.item.material = ""
            analysis.brandConfidence = "low"
            analysis.listing.title = sample.0
            let factor = sample.2 / max(demo.price.typical, 1)
            analysis.price = PriceEstimate(low: demo.price.low * factor, typical: sample.2, high: demo.price.high * factor, currency: demo.price.currency)
            analysis.markets = demo.markets.map {
                MarketQuote(marketplace: $0.marketplace, low: $0.low * factor, typical: $0.typical * factor, high: $0.high * factor, sellDays: $0.sellDays, note: $0.note)
            }
            // Freie Beispielfotos (Lizenz in Resources/Samples/LIZENZEN.md), falls vorhanden.
            let photo = Bundle.main.url(forResource: "sample-\(index + 1)", withExtension: "jpg")
                .flatMap { try? Data(contentsOf: $0) }.flatMap(UIImage.init(data:)).flatMap { ImagePrep.thumbnailJPEG($0) }
            let item = ClosetItem(analysis: analysis, photo: photo, strategy: .fair)
            item.createdAt = Calendar.app.date(byAdding: .day, value: -index * 2, to: .now) ?? .now
            item.stage = sample.3
            if sample.3 >= .priced { item.askingPrice = Money.roundedToFriendly(sample.2 * 1.1) }
            // Beispiel für Nr. 37: die Schnürschuhe haben den Preis aus der Orientierung übernommen, noch nicht bestätigt.
            if index == 1 {
                item.priceOrigin = PriceOrigin.orientation.rawValue
                item.askingPrice = Selling.orientationPrice(analysis) ?? item.askingPrice
            }
            if sample.3 >= .listed { item.listedAt = item.createdAt }
            if sample.3 >= .priced { item.listingReadyAt = item.createdAt }
            if sample.3.isSold {
                item.soldPrice = sample.4
                item.soldAt = item.createdAt
                item.shippedAt = item.createdAt
            }
            context.insert(item)
        }
        context.keep()
        // Beispiel-Sparziel 150 €, damit Ring (Prozent) und Betrag nicht wie dieselbe Zahl aussehen (Design-Prüfung Punkt 18).
        if defaults.object(forKey: Achievements.goalKey) == nil { defaults.set(150.0, forKey: Achievements.goalKey) }
        if Selling.loadBargains().isEmpty {
            // Beispiel-Verlauf: zwei Prüfungen mit nachgesehenem Vergleichspreis, eine ohne (dann kein Urteil).
            let checks: [(String, Double, PriceEstimate, Double?)] = [
                ("Mantel, Kamel", 35, PriceEstimate(low: 40, typical: 55, high: 70), 52),
                ("Gürtel, braun", 15, PriceEstimate(low: 8, typical: 12, high: 16), nil),
                ("Sneaker, weiß", 60, PriceEstimate(low: 25, typical: 35, high: 45), 38)
            ]
            for (offset, check) in checks.enumerated().reversed() {
                Selling.saveBargain(BargainCheck(
                    title: check.0, asking: check.1, estimate: check.2,
                    verdict: Selling.bargainVerdict(asking: check.1, comparison: check.3),
                    offer: Selling.counterOffer(asking: check.1, comparison: check.3),
                    date: Calendar.app.date(byAdding: .day, value: -offset, to: .now) ?? .now,
                    comparison: check.3
                ))
            }
        }
        let all = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
        Achievements.evaluate(items: all, badges: badges)
        badges.justUnlocked = nil
    }
}

/// WW-0237: Blätter der Startansicht (eines zur Zeit).
enum RootSheet: Identifiable {
    case cap(AnalysisStart)
    case photoStack
    /// „Selbst ausfüllen“ (F3).
    case manual

    var id: String {
        switch self {
        case .cap: return "cap"
        case .photoStack: return "photoStack"
        case .manual: return "manual"
        }
    }
}
