import SwiftUI
import PhotoCore
import Vision

/// Typenschild fotografieren: Zustimmung, eigene Kamera, Auswertung im Kern, Ergebnis (passt er zu Zapuno?) mit dem nächsten Schritt.
/// Der Kern bekommt das fertige Foto (`presetImages`) und gibt die laufende Auswertung zurück (`handOff`): Zustimmung, Versand und
/// Gratis-Zählung bleiben ganz bei ihm.
struct LabelScanView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(TVStore.self) private var store
    @Environment(Connector.self) private var connector
    /// Einmal in der Kamera: Das Ergebnis der letzten Gratis-Prüfung bleibt stehen, statt der Bezahlseite zu weichen.
    @State private var isInside = false

    enum Step {
        case camera
        /// Zu dunkel oder unscharf: erst fragen, dann vielleicht trotzdem auswerten.
        case weak(UIImage, PhotoIssue)
        case sending(UIImage)
        case reading(PendingScan<Guide.LabelResult>)
        /// Das mitgelieferte Schild mit seinem Ergebnis, nur auf Wunsch.
        case example(Guide.LabelResult)
    }
    @State private var step: Step

    /// `photo`: schon aufgenommen (Tests und `-shotState flow`): Es geht gleich den ganzen Weg über den Kern bis zum Ergebnis.
    init(photo: UIImage? = ShotArgs.has("flow") ? ShotLabelPage.photo : nil) {
        _step = State(initialValue: photo.map { .sending($0) } ?? .camera)
    }

    var body: some View {
        let shots = UserDefaults.standard, isShot = shots.bool(forKey: "shotScan") || shots.bool(forKey: "shotCameraPreview") || shots.string(forKey: "shotCamera") != nil
        if !core.hasAIConsent && !isShot {
            LabelConsentView(service: core.config.aiService, privacy: core.config.legal.privacy,
                             onAgree: core.giveAIConsent) { nav.close(.label) }
        } else if !isInside && !core.gate.canScan {
            // Gratis-Prüfungen verbraucht: dieselbe Bezahlseite wie überall. Nach dem Kauf geht es hier mit der Kamera weiter.
            FullView { nav.close(.label) }
        } else {
            inside.onAppear { isInside = true }
        }
    }

    @ViewBuilder private var inside: some View {
        if UserDefaults.standard.bool(forKey: "shotScan") { kernel(nil) } else if let shot = ShotArgs.labelPage {
            ShotLabelPage(page: shot, close: close)
        } else {
            switch step {
            case .camera: LabelCameraView(onImage: take, onClose: close)
            case .weak(let image, let issue):
                LabelProblemView(image: image, title: issue.title, text: issue.tip, main: (CoreText.current("failure.retake"), retake),
                                 other: (CoreText.current("quality.anyway"), { step = .sending(image) }), onClose: close)
            // Ohne Dienst gäbe der Kern für jedes Foto das Beispiel zurück. Zum eigenen Foto wäre das falsch: Es heißt ehrlich, dass es nicht geht.
            case .sending(let image) where core.analysis.isDemo: unavailable(image)
            case .sending(let image):
                // Der Kern meldet sich sofort mit der laufenden Auswertung; bis dahin steht das Bild schon da.
                LabelReadingView(image: image, onCancel: retake)
                    .background { kernel(image).opacity(0).allowsHitTesting(false).accessibilityHidden(true) }
            case .reading(let scan):
                LabelRun(scan: scan, onRetake: retake, onSearch: search, onClose: close).id(scan.id)
            case .example(let result):
                LabelResultView(image: ShotLabelPage.photo, result: result, isDemo: true, onRetake: retake, onSearch: search, onDone: close)
            }
        }
    }

    /// Ablauf des Kerns. Mit Foto wertet er nur aus; ohne (`-shotScan YES`) zeigt er das Beispiel-Ergebnis für die Bildschirmfotos.
    private func kernel(_ image: UIImage?) -> some View {
        ScanFlowView<Guide.LabelResult, LabelResultView>(
            config: AppRecipe.labelScan,
            presetImages: image.map { [$0] } ?? [],
            countsAsScan: { $0.isRead },
            handOff: { step = .reading($0) },
            onClose: {}
        ) { scan in
            LabelResultView(image: scan.images.first, result: scan.output, isDemo: scan.isDemo, onRetake: retake, onSearch: search, onDone: close)
        }
    }

    /// Das Foto bleibt auf dem iPhone und kostet nichts.
    private func unavailable(_ image: UIImage) -> some View {
        var other: (String, () -> Void)?
        if let example = Guide.LabelResult.example { other = (T("label.example"), { step = .example(example) }) }
        return LabelProblemView(image: image, title: T("label.off.title"), text: T("label.off"), main: (T("label.find"), { search(nil) }),
                                other: other, onClose: close)
    }

    /// Weiter zur Suche; `brand`: Marke vom Schild, die sie zuerst prüft.
    private func search(_ brand: TVBrand?) {
        if let brand { nav.expectedBrand = brand }
        close()
        if store.devices.isEmpty { nav.home() } else { nav.path = [.devices, .search] }
        connector.search()
    }

    private func close() { nav.close(.label) }

    /// Neues Foto; sind die Gratis-Prüfungen verbraucht, erst die Bezahlseite.
    private func retake() {
        if core.gate.canScan { step = .camera } else { nav.open(.full) }
    }

    /// Nur solange die Kamera offen ist: Ein spätes Bild ersetzt nie eine laufende Auswertung oder ihr Ergebnis.
    private func take(_ image: UIImage) {
        guard case .camera = step else { return }
        if let issue = PhotoQuality.issue(in: image) {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            step = .weak(image, issue)
        } else { step = .sending(image) }
    }
}

/// Eine laufende Auswertung: Warten, Ergebnis oder was schiefging.
struct LabelRun: View {
    @Environment(\.scenePhase) private var phase
    let scan: PendingScan<Guide.LabelResult>
    let onRetake: () -> Void
    let onSearch: (TVBrand?) -> Void
    let onClose: () -> Void
    /// Die App lag währenddessen im Hintergrund, und ob deswegen schon einmal still neu begonnen wurde.
    @State private var left = false
    @State private var retried = false

    var body: some View {
        Group {
            switch scan.state {
            case .running: LabelReadingView(image: scan.images[0]) { scan.cancel(); onRetake() }
            case .done(let result):
                LabelResultView(image: scan.images.first, result: result, isDemo: false, onRetake: onRetake, onSearch: onSearch, onDone: onClose)
            case .failed(let error): failed(error)
            // Zapuno weist im Kern nichts ab; käme es doch, hilft ein neues Foto.
            case .rejected(let why):
                LabelProblemView(image: scan.images[0], title: why.title ?? CoreText.current("failure.title"), text: why.tip,
                                 main: (CoreText.current("failure.retake"), onRetake), other: nil, onClose: onClose)
            }
        }
        .onChange(of: phase) { _, now in
            if now != .active { if scan.isRunning { left = true } } else { resume() }
        }
        .onChange(of: scan.isRunning) { _, running in if !running { resume() } }
        .onDisappear { if scan.isRunning { scan.cancel() } }
    }

    private func failed(_ error: AnalysisError) -> some View {
        let again: (String, () -> Void) = (CoreText.current("common.retry"), { left = false; retried = false; scan.retry() }), new: (String, () -> Void) = (CoreText.current("failure.retake"), onRetake)
        let canRepeat = error != .notConfigured
        return LabelProblemView(image: scan.images[0], title: CoreText.current("failure.title"), text: canRepeat ? error.errorDescription ?? "" : T("label.off"),
                                main: canRepeat ? again : new, other: canRepeat ? new : nil, onClose: onClose)
    }

    /// Brach die Leitung nur ab, weil die App im Hintergrund lag: einmal still mit demselben Foto weiter.
    private func resume() {
        guard phase == .active, case .failed(let error) = scan.state, Self.repeats(error, left: left, retried: retried) else { return }
        retried = true
        scan.retry()
    }

    nonisolated static func repeats(_ error: AnalysisError, left: Bool, retried: Bool) -> Bool {
        left && !retried && (error == .offline || error == .server(retryable: true))
    }
}

/// Das Foto steht im Fernseher, darunter, was gerade geschieht.
struct LabelReadingView: View {
    @Environment(\.accessibilityReduceMotion) private var still
    let image: UIImage
    let onCancel: () -> Void
    @State private var done = ShotArgs.isActive ? 1 : 0

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PhotoTV(image: image).frame(maxWidth: .infinity).padding(.top, Screen.isLow ? 32 : 88).padding(.bottom, Screen.isLow ? 44 : 64)
                    ForEach(Array(AppRecipe.labelScan.analyzingSteps.enumerated()), id: \.offset) { i, step in row(step, i) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24).padding(.bottom, SoftBottom.height)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(CoreText.current("discovery.accessibility"))
            }
            .scrollBounceBehavior(.basedOnSize)
            .softBottom()
            TextButton(title: CoreText.current("discovery.cancel"), action: onCancel).padding(.horizontal, 24).padding(.bottom, 24)
        }
        .pageBackground()
        .task {
            guard !ShotArgs.isActive else { return }
            // Der letzte Schritt bleibt offen, bis die Antwort da ist: Niemand weiß, wie lange sie braucht.
            for i in 1..<max(2, AppRecipe.labelScan.analyzingSteps.count) {
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled { return }
                withAnimation(still ? nil : .easeInOut(duration: 0.2)) { done = i }
            }
        }
    }

    private func row(_ text: String, _ i: Int) -> some View {
        HStack(spacing: 14) {
            Group {
                if i < done { Image(systemName: "checkmark").font(.system(size: 20, weight: .bold)).foregroundStyle(Palette.blue) }
                else if i == done { ProgressView() }
                else { Image(systemName: "circle").font(.system(size: 20)).foregroundStyle(Palette.rim) }
            }
            .frame(width: 28)
            Text(text).font(StyleFont.text(20, .semibold)).foregroundStyle(i <= done ? Palette.ink : Palette.sub)
        }
        .padding(.vertical, 12)
    }
}

/// Das Foto auf dem Bildschirm des gezeichneten Fernsehers.
struct PhotoTV: View {
    let image: UIImage
    var size = CGSize(width: 240, height: 150)
    var color = Palette.ink

    var body: some View {
        TVDrawing(size: size, line: 3, color: color) {
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: size.width, height: size.height)
                .clipShape(RoundedRectangle(cornerRadius: size.height * 0.19, style: .continuous))
        }
        .accessibilityHidden(true)
    }
}

/// Foto zu dunkel oder unscharf, oder die Auswertung ging nicht: was los ist und der nächste Schritt. Kostet nie eine Gratis-Prüfung.
struct LabelProblemView: View {
    let image: UIImage
    let title: String
    let text: String
    /// Was auf dem Knopf steht und was er tut.
    let main: (String, () -> Void)
    let other: (String, () -> Void)?
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 14) {
                    HStack { CloseButton(action: onClose).padding(.leading, -10); Spacer(minLength: 0) }
                    PhotoTV(image: image, size: CGSize(width: 200, height: 125), color: Palette.sub).padding(.top, Screen.isLow ? 8 : 32).padding(.bottom, Screen.isLow ? 24 : 40)
                    Text(title).font(StyleFont.title(28)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                    Text(text).font(StyleFont.text(17)).foregroundStyle(Palette.ink)
                    Text(CoreText.current("failure.notCounted")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                }
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity).padding(.horizontal, 24).padding(.top, 4).padding(.bottom, SoftBottom.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .softBottom()
            VStack(spacing: 4) {
                MainButton(title: main.0, action: main.1)
                if let other { TextButton(title: other.0, action: other.1) }
            }
            .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 24)
        }
        .pageBackground()
        .onAppear {
            guard UIAccessibility.isVoiceOverRunning else { return }
            let words = title + ". " + text
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { UIAccessibility.post(notification: .screenChanged, argument: words) }
        }
    }
}

/// Warten, schwaches Foto und Fehler, nur für Bildschirmfotos; dazu das mitgelieferte Beispielfoto.
struct ShotLabelPage: View {
    static var photo: UIImage { Bundle.main.path(forResource: "demo-photo", ofType: "jpg").flatMap { UIImage(contentsOfFile: $0) } ?? UIImage() }

    let page: String
    let close: () -> Void

    /// Muster je Urteil, damit jedes einmal zu sehen ist.
    static func result(_ page: String) -> Guide.LabelResult {
        guard page != "unread", var r = Guide.LabelResult.example else { return .blank }
        switch page {
        case "unsure": r.model = ""; r.year = 0; r.confidence = 0.5; r.retake = "closer"; r.reasons = [T("label.ex.1")]
        case "search": r.brand = "panasonic"; r.model = "TX-55JXW834"; r.year = 2021; r.platform = "unknown"; r.wifi_control = "maybe"; r.reasons = []
        case "nofit": r.model = "42LM660S"; r.year = 2012; r.platform = "netcast"; r.wifi_control = "unlikely"; r.reasons = [T("label.ex.1")]
        default: r.reasons = Guide.LabelResult.exampleReasons.map { T($0) }
        }
        return r
    }

    var body: some View {
        let image = Self.photo
        switch page {
        case "reading": LabelReadingView(image: image, onCancel: close)
        case "fits", "unsure", "search", "nofit", "unread":
            // Unscharf wie ein wirklich unlesbares Schild; auch wo das Muster nicht zum mitgelieferten Foto passt.
            let blurred = image.preparingThumbnail(of: CGSize(width: 30, height: 20)) ?? image
            LabelResultView(image: page == "fits" ? image : blurred, result: Self.result(page), isDemo: false, onRetake: close, onSearch: { _ in close() }, onDone: close)
        case "weak": LabelProblemView(image: image, title: PhotoIssue.tooDark.title, text: PhotoIssue.tooDark.tip, main: (CoreText.current("failure.retake"), close), other: (CoreText.current("quality.anyway"), close), onClose: close)
        default: LabelProblemView(image: image, title: CoreText.current("failure.title"), text: AnalysisError.offline.errorDescription ?? "", main: (CoreText.current("common.retry"), close), other: (CoreText.current("failure.retake"), close), onClose: close)
        }
    }
}

/// Vor dem ersten Foto: was gesendet wird, an wen, was hier bleibt. Drei Absätze, ein Knopf.
struct LabelConsentView: View {
    let service: AIService
    let privacy: URL
    let onAgree: () -> Void
    let onDecline: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    CloseButton(action: onDecline).padding(.leading, -10)
                    Text(T("ai.title")).font(StyleFont.title()).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader).padding(.top, 20).padding(.bottom, 8)
                    ForEach([T("ai.1"), T("ai.2", service.name), T("ai.3")], id: \.self) { text in
                        Text(text).font(StyleFont.text(17)).foregroundStyle(Palette.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 16)
                            .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
                    }
                    link(T("ai.privacy", service.name)) { openURL(service.privacy) }.padding(.top, 8)
                    link(T("ai.privacy", "Zapuno")) { openURL(privacy) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24).padding(.top, 4).padding(.bottom, SoftBottom.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .softBottom()
            MainButton(title: T("ai.agree"), action: onAgree).padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 24)
        }
        .pageBackground()
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(StyleFont.text(17, .medium)).foregroundStyle(Palette.blue).multilineTextAlignment(.leading)
                .frame(minHeight: 48).contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
    }
}

/// Das fotografierte Schild; die gelesene Modellnummer ist darin blau umrandet.
struct LabelPhoto: View {
    let image: UIImage
    let model: String
    @State private var box: CGRect?
    private let height: CGFloat = 196

    var body: some View {
        GeometryReader { geo in
            let place = Self.place(image: image.size, in: geo.size, focus: box)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image).resizable().frame(width: place.width, height: place.height)
                if let box {
                    RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Palette.photoFrame, lineWidth: 3)
                        .frame(width: box.width * place.width + 12, height: box.height * place.height + 10)
                        .offset(x: box.minX * place.width - 6, y: box.minY * place.height - 5)
                }
            }
            .offset(x: place.minX, y: place.minY)
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .accessibilityHidden(true)
        .task(id: model) { box = await Self.find(model, in: image) }
    }

    /// Bild flächenfüllend, verschoben, so dass die gesuchte Stelle sichtbar ist.
    nonisolated static func place(image: CGSize, in frame: CGSize, focus: CGRect?) -> CGRect {
        guard image.width > 0, image.height > 0 else { return CGRect(origin: .zero, size: frame) }
        let scale = max(frame.width / image.width, frame.height / image.height)
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let mid = CGPoint(x: focus?.midX ?? 0.5, y: focus?.midY ?? 0.5)
        return CGRect(x: min(0, max(frame.width - size.width, frame.width / 2 - mid.x * size.width)),
                      y: min(0, max(frame.height - size.height, frame.height / 2 - mid.y * size.height)),
                      width: size.width, height: size.height)
    }

    /// Sucht die Modellnummer auf dem iPhone selbst (Texterkennung von Apple); findet er sie nicht, bleibt das Foto ohne Rahmen.
    private static func find(_ model: String, in image: UIImage) async -> CGRect? {
        let wanted = plain(model)
        guard wanted.count >= 4 else { return nil }
        let upright = UIGraphicsImageRenderer(size: image.size).image { _ in image.draw(in: CGRect(origin: .zero, size: image.size)) }
        guard let cg = upright.cgImage else { return nil }
        return await Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = false
            try? VNImageRequestHandler(cgImage: cg).perform([request])
            for o in request.results ?? [] {
                guard let t = o.topCandidates(1).first, plain(t.string).contains(wanted) else { continue }
                // Nur die Modellnummer umranden, nicht die ganze Zeile.
                let exact = t.string.range(of: model, options: .caseInsensitive).flatMap { try? t.boundingBox(for: $0)?.boundingBox }
                let b = exact ?? o.boundingBox
                return CGRect(x: b.minX, y: 1 - b.maxY, width: b.width, height: b.height)
            }
            return nil
        }.value
    }

    nonisolated static func plain(_ s: String) -> String { s.uppercased().filter { $0.isLetter || $0.isNumber } }
}

/// Ergebnis: zuerst, ob der Fernseher zu Zapuno passt, dann das Gerät und ein nächster Schritt. Gründe und Einstellungen klappen auf.
struct LabelResultView: View {
    let image: UIImage?
    let result: Guide.LabelResult
    /// Ein Beispiel behauptet nichts: kein Urteil, keine Sicherheitsstufe, und die Suche richtet sich nicht nach seiner Marke.
    let isDemo: Bool
    let onRetake: () -> Void
    let onSearch: (TVBrand?) -> Void
    let onDone: () -> Void
    @Environment(\.dynamicTypeSize) private var size
    @State private var showsWhy = ShotArgs.has("open")
    @State private var showsSteps = false
    @State private var picksBrand = ShotArgs.has("pick")

    private var verdict: Guide.Verdict { result.verdict }
    /// Marke, nach der sich zu suchen lohnt.
    private var brand: TVBrand? { result.searchBrand }
    private var steps: [String] { brand.map(Guide.steps) ?? [] }
    /// Ohne Marke geht es nur mit einem neuen Foto oder der eigenen Auswahl weiter; dann schließt das Kreuz oben.
    private var asksBrand: Bool { !isDemo && verdict != .no && brand == nil && !result.searchesAll }

    var body: some View {
        if picksBrand { BrandPick(onBack: { picksBrand = false }, onChoice: onSearch) } else { page }
    }

    private var page: some View {
        VStack(spacing: 0) {
            if asksBrand { HStack { CloseButton(action: onDone); Spacer(minLength: 0) }.padding(.leading, 14).padding(.top, 4) }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    let endsWithPhoto = Self.endsWithPhoto(isLow: Screen.isLow, large: size.isAccessibilitySize)
                    if let image, !endsWithPhoto { LabelPhoto(image: image, model: result.model).padding(.bottom, 24) }
                    if isDemo { example } else { answer }
                    VStack(alignment: .leading, spacing: 0) { folds }.padding(.top, 20)
                    if let image, endsWithPhoto { LabelPhoto(image: image, model: result.model).padding(.top, 24) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, SoftBottom.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .softBottom()
            VStack(spacing: 4) { buttons }
                .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 12)
        }
        .pageBackground()
    }

    @ViewBuilder private var buttons: some View {
        if isDemo {
            MainButton(title: T("label.find")) { onSearch(nil) }
            TextButton(title: T("common.done"), action: onDone)
        } else if verdict == .no {
            MainButton(title: T("common.done"), action: onDone)
            TextButton(title: CoreText.current("failure.retake"), action: onRetake)
        } else if brand != nil || result.searchesAll {
            MainButton(title: T("label.find")) { onSearch(brand) }
            if result.retake != "none" || verdict == .unsure { TextButton(title: retakeTitle, action: onRetake) }
            TextButton(title: T("common.done"), action: onDone)
        } else {
            MainButton(title: CoreText.current("failure.retake"), action: onRetake)
            TextButton(title: T("label.pickBrand")) { picksBrand = true }
        }
    }

    /// Niedriges iPhone mit großer Schrift: Das Foto steht unter der Antwort, sonst schnitten die Knöpfe das Urteil ab.
    static func endsWithPhoto(isLow: Bool, large: Bool) -> Bool { isLow && large }

    /// Das Urteil, darunter Modell und Baujahr, und was es heißt.
    @ViewBuilder private var answer: some View {
        headline
        if verdict == .unread {
            Text(T(result.unreadKey)).font(StyleFont.text(17)).foregroundStyle(Palette.ink).padding(.top, 10)
            Text(CoreText.current("failure.notCounted")).font(StyleFont.text(13)).foregroundStyle(Palette.sub).padding(.top, 10)
        } else {
            VStack(alignment: .leading, spacing: 2) {
                if !model.isEmpty { Text(model).font(StyleFont.text(20, .semibold)).foregroundStyle(Palette.ink) }
                if result.year > 0 { Text(T("label.year", String(result.year))).font(StyleFont.text(16)).foregroundStyle(Palette.sub) }
            }
            .padding(.top, 10)
            Text(T(meaning)).font(StyleFont.text(17)).foregroundStyle(Palette.ink).padding(.top, 10)
        }
    }

    private var meaning: String {
        switch verdict {
        case .yes: "label.ready"
        case .no: "label.fit.no.sub"
        default: Self.unsureKey(result)
        }
    }

    /// „Die Marke ist nicht sicher zu lesen“ steht nie unter einer Marke, die sicher gelesen ist.
    static func unsureKey(_ r: Guide.LabelResult) -> String {
        r.searchBrand == nil && !r.searchesAll ? "label.fit.unsure.pick" : "label.fit.unsure.sub"
    }

    /// „LG OLED65C36LC“
    private var model: String { [result.brandName, result.model].filter { !$0.isEmpty }.joined(separator: " ") }

    /// Das Modell ist der größte Text; darüber steht in Blau, dass es ein Beispiel ist.
    private var example: some View {
        let small = min(StyleFont.points(17), Self.exampleSmall)
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("devices.demo.name")).font(.system(size: small, weight: .semibold)).foregroundStyle(Palette.blue)
            Text(model).font(.system(size: Self.modelPoints(model, StyleFont.titlePoints(), screen: Screen.size.width), weight: .semibold)).foregroundStyle(Palette.ink)
            if result.year > 0 { Text(T("label.year", String(result.year))).font(.system(size: small)).foregroundStyle(Palette.sub) }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// „Beispiel“ und Baujahr wachsen höchstens bis hier.
    static let exampleSmall: CGFloat = 28

    /// In einer Zeile, wo sie höchstens ein Zehntel kleiner wird; sonst bricht sie zwischen Marke und Modell um.
    static func modelPoints(_ name: String, _ base: CGFloat, screen: CGFloat) -> CGFloat {
        let room = min(screen, 480) - 48, one = Fit.size([name], in: room, base, least: 0.1)
        return one >= 0.9 * base ? one : Fit.size(name.split(separator: " ").map(String.init), in: room, base, least: 0.5)
    }

    /// „Passt zu Zapuno“, immer in Textfarbe; Haken oder Kreuz sagt dasselbe. Ist es offen, steht kein Zeichen da.
    private var headline: some View {
        let mark: (symbol: String, color: Color)? = switch verdict {
        case .yes: (symbol: "checkmark", color: Palette.blue)
        case .no: (symbol: "xmark", color: Palette.bad)
        case .unsure, .unread: nil
        }
        let points = Self.headlinePoints(T(verdict.titleKey), StyleFont.titlePoints(28), screen: Screen.size.width, marked: mark != nil)
        return HStack(alignment: .firstTextBaseline, spacing: 14) {
            if let mark { Image(systemName: mark.symbol).font(.system(size: 26, weight: .bold)).foregroundStyle(mark.color).accessibilityHidden(true) }
            Text(T(verdict.titleKey)).font(.system(size: points, weight: .semibold)).foregroundStyle(Palette.ink)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// Bei größter Schrift darf das Urteil umbrechen, aber kein Wort reißen.
    static func headlinePoints(_ text: String, _ base: CGFloat, screen: CGFloat, marked: Bool) -> CGFloat {
        Fit.size(text.split(separator: " ").map(String.init), in: min(screen, 480) - 48 - (marked ? 46 : 0), base, least: 0.5)
    }

    /// Überschrift der Gründe. Wo nichts erkannt ist, heißt es nicht „Woran erkannt“, und es steht keine Sicherheitsstufe dabei.
    static func whyKey(_ verdict: Guide.Verdict) -> String { verdict == .unread ? "label.seen" : "label.why" }

    @ViewBuilder private var folds: some View {
        // Die Gründe des Beispiels sind mitgeliefert und stehen in jeder Sprache da.
        let reasons = isDemo ? Guide.LabelResult.exampleReasons.map { T($0) } : result.reasons
        if !reasons.isEmpty || !steps.isEmpty { Rectangle().fill(Palette.line).frame(height: 1) }
        if !reasons.isEmpty {
            FoldRow(title: T(isDemo ? "label.why" : Self.whyKey(verdict)), value: isDemo || verdict == .unread ? nil : T(Guide.confidenceKey(result.confidence)), isOpen: $showsWhy) {
                ForEach(reasons, id: \.self) { Text($0) }
            }
        }
        if !steps.isEmpty {
            FoldRow(title: T("label.setup"), value: nil, isOpen: $showsSteps) {
                ForEach(Array(steps.enumerated()), id: \.offset) { i, key in Text("\(i + 1). " + T(key)) }
            }
        }
    }

    private var retakeTitle: String {
        switch result.retake {
        case "closer": T("label.retake.closer")
        case "less_glare": T("label.retake.less_glare")
        case "whole_label": T("label.retake.whole_label")
        case "other_side": T("label.retake.other_side")
        default: T("label.retake.other")
        }
    }
}

/// „Marke selbst wählen“: dieselben Marken wie in der Begrüßung. Danach sucht Zapuno im WLAN, diese Marke zuerst.
struct BrandPick: View {
    let onBack: () -> Void
    let onChoice: (TVBrand?) -> Void
    static let brands: [TVBrand] = [.samsung, .lg, .roku, .sony, .philips]

    var body: some View {
        VStack(spacing: 0) {
            HStack { CloseButton(symbol: "chevron.left", label: "common.back", action: onBack); Spacer(minLength: 0) }.padding(.leading, 14).padding(.top, 4)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("q.brand.title")).font(StyleFont.title()).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader).padding(.top, 8).padding(.bottom, 12)
                    ForEach(Self.brands) { b in RowButton(title: b.name) { onChoice(b) } }
                    RowButton(title: "Google TV") { onChoice(.androidTV) }
                    RowButton(title: T("q.brand.unknown"), line: false) { onChoice(nil) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24).padding(.bottom, SoftBottom.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .softBottom()
        }
        .pageBackground()
    }
}

/// Zeile, die sich aufklappen lässt.
struct FoldRow<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var still
    let title: String
    let value: String?
    @Binding var isOpen: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { withAnimation(still ? nil : .snappy(duration: 0.2)) { isOpen.toggle() } } label: {
                HStack(spacing: 10) {
                    Text(title).font(StyleFont.text(17, .medium)).multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    if let value { Text(value).font(StyleFont.text(17, .semibold)) }
                    Image(systemName: isOpen ? "chevron.up" : "chevron.down").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.sub)
                        .accessibilityHidden(true)
                }
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressShrink())
            if isOpen {
                VStack(alignment: .leading, spacing: 8, content: content)
                    .font(StyleFont.text(17)).foregroundStyle(Palette.ink).padding(.bottom, 16)
            }
        }
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }
}
