import AVFoundation
import PhotosUI
import SwiftUI
import PhotoCore

/// Eigener Entdecken-Ablauf dieser App (statt des Kern-Ablaufs), weil ein Kind ihn bedient:
/// 1. Vor dem Senden sucht das iPhone selbst nach Menschen auf dem Foto. Findet es einen, wird nichts gesendet.
/// 2. Die Bezahlseite erscheint hier nie; das regelt der Hauptbereich hinter der Elternsperre.
struct DiscoverFlow: View {
    @Environment(CoreServices.self) private var core

    let profile: FamilyProfile
    let keepPhotos: Bool
    /// Foto, das ohne Internet aufgehoben wurde und jetzt angeschaut werden soll.
    var waiting: URL?
    /// Die Gratis-Entdeckungen von heute sind verbraucht.
    let onSleep: () -> Void
    let onClose: (_ savedFind: Bool) -> Void

    enum Phase {
        case intro
        /// Ohne eingerichtete KI gibt es kein Ergebnis und auch kein Beispiel: Nichts wird gesendet, gespeichert oder gezählt.
        case unavailable
        case camera
        case cameraDenied
        case person
        case notChecked
        case thinking(UIImage)
        case result(UIImage, FindAnalysis)
        case failed(Attempt, AnalysisError)
    }

    /// Ein Versuch mit allem, was dazugehört. „Noch einmal“ schickt genau denselben, auch mit dem Hinweis der Familie.
    struct Attempt {
        let image: UIImage
        /// Hinweis nach „Das stimmt nicht“; dann zählt es nicht als neue Entdeckung.
        var hint: String?

        var isNewDiscovery: Bool { hint == nil }

        func context(for profile: FamilyProfile) -> [String: String] {
            var context = profile.context
            if let hint { context["description"] = String(hint.prefix(60)) }
            return context
        }
    }

    /// So oft darf die Familie dasselbe Foto mit einem Hinweis noch einmal anschauen lassen.
    static let maxReasks = 2

    @State private var phase: Phase = .intro
    @State private var pickerItem: PhotosPickerItem?
    @State private var task: Task<Void, Never>?
    /// Lädt das ausgesuchte Foto (kann aus der iCloud dauern). Nur die letzte Auswahl zählt.
    @State private var loading: Task<Void, Never>?
    @State private var reasks = 0
    @State private var openWaiting: URL?
    @State private var showSettingsGate = false
    @State private var keepFailed = false
    @AppStorage(Prefs.seenIntro) private var seenIntro = false

    private var isScreenshot: Bool { ShotArgs.flag("shotScan") }
    private var hasCamera: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    var body: some View {
        content
            .foxBackground()
            .saveAlert($keepFailed)
            .onAppear(perform: begin)
            .onDisappear {
                loading?.cancel()
                task?.cancel()
            }
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                pickerItem = nil
                loading?.cancel()
                loading = Task { @MainActor in
                    let data = try? await item.loadTransferable(type: Data.self)
                    guard !Task.isCancelled else { return }
                    if let data, let image = ImagePrep.downsampled(data: data) {
                        check(image)
                    } else {
                        phase = .notChecked
                    }
                }
            }
            .fullScreenCover(isPresented: $showSettingsGate) {
                ParentGateView(reason: T("gate.reason.settings"), onPass: {
                    showSettingsGate = false
                    if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                }, onCancel: { showSettingsGate = false })
            }
    }

    @ViewBuilder private var content: some View {
        switch phase {
        case .intro:
            intro
        case .unavailable:
            MessagePage(title: T("unavailable.title"), message: T("unavailable.body"), mood: .calm, top: { EmptyView() }, extra: { EmptyView() }, buttons: {
                Button(T("common.close")) { onClose(false) }.buttonStyle(FoxButtonStyle())
            })
        case .camera:
            CameraPicker { image in
                if let image { check(image) } else { phase = .intro }
            }
        case .cameraDenied:
            MessagePage(title: T("camera.denied.title"), message: T("camera.denied.body"), top: { closeRow }, extra: { EmptyView() }, buttons: {
                PhotosPicker(selection: $pickerItem, matching: .images) { Text(T("intro.library")) }
                    .buttonStyle(FoxButtonStyle())
                Button(T("camera.denied.settings")) { showSettingsGate = true }
                    .buttonStyle(QuietButtonStyle(onScene: true))
            })
        case .person:
            RefusalView(title: T("person.title"), message: T("person.body"),
                        mainTitle: T("refusal.again"), main: again, secondTitle: T("common.close"), second: { onClose(false) })
        case .notChecked:
            RefusalView(title: T("notchecked.title"), message: T("notchecked.body"),
                        mainTitle: T("refusal.again"), main: again, secondTitle: T("common.close"), second: { onClose(false) })
        case .thinking(let image):
            ThinkingView(image: image, onCancel: {
                task?.cancel()
                again()
            })
        case .result(let image, let analysis):
            FindResultView(
                image: image, analysis: analysis, profile: profile, keepPhoto: keepPhotos, isDemo: core.analysis.isDemo,
                onAgain: again,
                onReask: reaskAction(for: image),
                onDone: { saved in onClose(saved) }
            )
        case .failed(let attempt, let error):
            FailedView(error: error, retry: { send(attempt) }, keep: keepAction(for: attempt.image, error: error),
                       retake: again, close: { onClose(false) })
        }
    }

    private var closeRow: some View {
        HStack {
            Spacer()
            CloseButton { onClose(false) }
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
    }

    // MARK: Vor der Kamera

    private var intro: some View {
        MessagePage(title: T("intro.title"), pose: .sniff, stand: 0.32, top: { closeRow }, extra: {
            VStack(alignment: .leading, spacing: 14) {
                rule("camera", T("intro.rule.things"))
                rule("person.crop.circle.badge.xmark", T("intro.rule.people"))
                rule("hand.raised", T("intro.rule.touch"))
            }
            .padding(.top, 4)
        }, buttons: {
            if hasCamera {
                Button(action: openCamera) { PhotoLabel(text: T("intro.camera")) }.buttonStyle(FoxButtonStyle())
                PhotosPicker(selection: $pickerItem, matching: .images) { Text(T("intro.library")) }
                    .buttonStyle(QuietButtonStyle(onScene: true))
            } else {
                PhotosPicker(selection: $pickerItem, matching: .images) { Text(T("intro.library")) }
                    .buttonStyle(FoxButtonStyle())
            }
            if !core.purchases.hasAccess {
                Text(T("intro.left", DailyAllowance.left()))
                    .font(.fox(.footnote, .semibold))
                    .foregroundStyle(Color.foxInk)
            }
        })
    }

    private func rule(_ symbol: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Image(systemName: symbol)
                .font(.fox(.title3, .semibold))
                .frame(minWidth: 32)
                .accessibilityHidden(true)
            Text(text)
                .font(.fox(.title3, .semibold))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Color.foxInk)
        .accessibilityElement(children: .combine)
    }

    // MARK: Ablauf

    private var isUsedUp: Bool { DailyAllowance.isUsedUp(hasAccess: core.purchases.hasAccess) }

    /// Zurück zum Anfang für ein neues Foto, solange heute noch eine Entdeckung frei ist.
    private func again() {
        if isUsedUp { onSleep() } else { phase = .intro }
    }

    private func begin() {
        guard case .intro = phase else { return }
        if let shot = ShotArgs.string("shotCamera") {
            if shot == "denied" { phase = .cameraDenied }
            if shot == "unavailable" { phase = .unavailable }
            if shot == "person" { phase = .person }
            if shot == "notchecked" { phase = .notChecked }
            if shot == "offline", let photo = DemoData.photo("demo-kaefer") { phase = .failed(Attempt(image: photo), .offline) }
        } else if ShotArgs.flag("shotThinking") {
            // Bildschirmfoto: beim Hinschauen stehen bleiben, nichts wird gesendet.
            if let photo = DemoData.photo("demo-kaefer") { phase = .thinking(photo) }
        } else if isScreenshot {
            if let photo = DemoData.photo("demo-kaefer") { send(Attempt(image: photo)) }
        } else if !core.analysis.proxy.isConfigured {
            phase = .unavailable
        } else if let waiting, let data = try? Data(contentsOf: waiting), let image = UIImage(data: data) {
            check(image, from: waiting)
        } else if seenIntro, hasCamera, AVCaptureDevice.authorizationStatus(for: .video) == .authorized {
            // Ab dem zweiten Mal ohne Umweg in die Kamera; „Abbrechen“ dort führt zu den Regeln und zur Fotoauswahl.
            phase = .camera
        }
    }

    private func openCamera() {
        loading?.cancel()
        seenIntro = true
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            phase = .camera
        case .notDetermined:
            Task {
                let allowed = await AVCaptureDevice.requestAccess(for: .video)
                phase = allowed ? .camera : .cameraDenied
            }
        default:
            phase = .cameraDenied
        }
    }

    /// Erst auf dem Gerät nach Menschen suchen, dann senden.
    /// - Parameter file: aufgehobenes Foto, das danach nicht mehr gebraucht wird.
    private func check(_ image: UIImage, from file: URL? = nil) {
        // Jedes neue Foto ist eine neue Entdeckung. Ein aufgehobenes Foto bleibt dabei liegen.
        guard !isUsedUp else {
            onSleep()
            return
        }
        openWaiting = file
        reasks = 0
        phase = .thinking(image)
        task?.cancel()
        task = Task { @MainActor in
            let verdict = await PersonCheck.verdict(for: image)
            guard !Task.isCancelled else { return }
            switch verdict {
            case .clear:
                send(Attempt(image: image))
            case .person:
                Haptics.warning()
                forgetWaiting()
                phase = .person
            case .unknown:
                Haptics.warning()
                forgetWaiting()
                phase = .notChecked
            }
        }
    }

    private func send(_ attempt: Attempt) {
        let image = attempt.image
        // Der Kern sendet nur mit gespeicherter Zustimmung. Die Eltern-Erlaubnis liegt im selben Speicher;
        // hier wird nur die Anzeige des Kerns angeglichen (und im Bildschirmfoto-Lauf erteilt).
        if !core.hasAIConsent && (ParentConsent.isGiven || isScreenshot) { core.giveAIConsent() }
        guard core.hasAIConsent else {
            onClose(false)
            return
        }
        phase = .thinking(image)
        task?.cancel()
        task = Task { @MainActor in
            let started = Date()
            guard let jpeg = ImagePrep.uploadJPEG(image) else {
                phase = .failed(attempt, .unreadable)
                return
            }
            do {
                let answer = try await core.analysis.analyzeDetailed(FindAnalysis.self, imagesJPEG: [jpeg], context: attempt.context(for: profile))
                var raw = answer.output
                raw.language = AppLang.answerLanguage
                // Bildschirmfoto: dieselbe Antwort, aber nur geraten.
                if ShotArgs.flag("shotGuess") { raw.confidence = Certainty.guess.rawValue }
                if isScreenshot { raw = DemoData.shotVariant(of: raw) }
                let analysis = raw.cleaned
                let wait = isScreenshot ? 0 : 1.6 - Date().timeIntervalSince(started)
                if wait > 0 { try await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000)) }
                try Task.checkCancellation()
                if analysis.isUsable {
                    // Dasselbe Foto noch einmal (Antwort lag schon auf dem iPhone) kostet keine Entdeckung.
                    if !core.purchases.hasAccess, attempt.isNewDiscovery, !answer.fromCache { DailyAllowance.record() }
                    Haptics.success()
                }
                forgetWaiting()
                phase = .result(image, analysis)
            } catch is CancellationError {
                return
            } catch let error as AnalysisError {
                guard !Task.isCancelled else { return }
                phase = .failed(attempt, error)
            } catch {
                guard !Task.isCancelled else { return }
                phase = .failed(attempt, .server(retryable: true))
            }
        }
    }

    private func reaskAction(for image: UIImage) -> ((String) -> Void)? {
        guard reasks < Self.maxReasks else { return nil }
        return { hint in
            reasks += 1
            send(Attempt(image: image, hint: hint))
        }
    }

    // MARK: Fotos ohne Internet aufheben

    private func forgetWaiting() {
        if let openWaiting { PendingPhotos.remove(openWaiting) }
        openWaiting = nil
    }

    /// Nur wenn der Fehler vom Netz kommt und noch Platz ist. Ein schon aufgehobenes Foto bleibt einfach liegen.
    private func keepAction(for image: UIImage, error: AnalysisError) -> (() -> Void)? {
        switch error {
        case .offline, .server, .rateLimited, .paused: break
        default: return nil
        }
        if openWaiting != nil { return { onClose(false) } }
        guard PendingPhotos.all().count < PendingPhotos.limit else { return nil }
        return { Self.keepForLater(image, kept: { onClose(false) }, failed: { keepFailed = true }) }
    }

    /// Erst schließen, wenn das Foto wirklich liegt: Ein Kamerafoto gibt es sonst nirgends mehr.
    static func keepForLater(_ image: UIImage, add: (UIImage) -> Bool = { PendingPhotos.add($0) }, kept: () -> Void, failed: () -> Void) {
        if add(image) { kept() } else { failed() }
    }
}

/// Der Fuchs denkt nach: Er sitzt vor dem Foto und schaut es sich an.
struct ThinkingView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage
    let onCancel: () -> Void
    @State private var line = 0
    private let timer = Timer.publish(every: 1.8, on: .main, in: .common).autoconnect()

    private var lines: [String] { [T("think.1"), T("think.2"), T("think.3")] }

    var body: some View {
        GeometryReader { proxy in
            let height = proxy.size.height
            let ground = height * (typeSize.isAccessibilitySize ? 0.5 : 0.69)
            // So niedrig, dass die Ohren unter der Bildmitte bleiben: Dort sitzt das fotografierte Ding.
            let fox = min(200, ground * 0.32)
            ZStack(alignment: .top) {
                // Breite fest: Ein Querformat-Foto darf die Seite nicht auseinanderziehen.
                Color.earth
                    .frame(width: proxy.size.width, height: ground + 40)
                    .overlay { Image(uiImage: image).resizable().scaledToFill() }
                    .overlay(alignment: .top) {
                        // Die Uhr bleibt auf jedem Foto lesbar.
                        LinearGradient(colors: [Color.black.opacity(0.5), Color.black.opacity(0)], startPoint: .top, endPoint: .bottom)
                            .frame(height: 120)
                    }
                    .clipped()
                    .accessibilityHidden(true)
                Meadow(hill: Hill(left: 34, top: 6, right: 36), tufts: [0.07, 0.13, 0.3, 0.64, 0.84, 0.93])
                    .frame(height: height - ground)
                    .offset(y: ground)
                FoxView(pose: .back, width: fox, thinking: true)
                    .offset(y: ground + 10 - fox * 220 / 250)
                words
                    .frame(height: height - ground - 46)
                    .offset(y: ground + 46)
            }
            .frame(width: proxy.size.width, height: height, alignment: .top)
        }
        .ignoresSafeArea()
        .background(Color.earth.ignoresSafeArea())
        .onReceive(timer) { _ in line += 1 }
    }

    private var words: some View {
        VStack(spacing: 12) {
            Text(lines[line % lines.count])
                .font(.fox(.title, .heavy))
                .foregroundStyle(Color.foxInk)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.5)
                .frame(maxHeight: .infinity)
            Button(T("common.cancel"), action: onCancel)
                .buttonStyle(SkyButtonStyle(height: 52, onEarth: true))
                .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : 200)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 40)
    }
}

/// Freundliche Ablehnung oder Hinweis mit einem Haupt- und einem Nebenknopf.
struct RefusalView: View {
    let title: String
    let message: String
    let mainTitle: String
    let main: () -> Void
    let secondTitle: String
    let second: () -> Void

    var body: some View {
        MessagePage(title: title, message: message, top: { EmptyView() }, extra: { EmptyView() }, buttons: {
            Button(mainTitle, action: main).buttonStyle(FoxButtonStyle())
            Button(secondTitle, action: second).buttonStyle(QuietButtonStyle(onScene: true))
        })
    }
}

/// Technischer Fehler: verständlich, mit nächstem Schritt. Zählt nicht als Entdeckung.
struct FailedView: View {
    let error: AnalysisError
    let retry: () -> Void
    /// Foto für später aufheben, falls möglich.
    let keep: (() -> Void)?
    let retake: () -> Void
    let close: () -> Void

    var body: some View {
        MessagePage(title: T("failed.title"), message: (error.errorDescription ?? "") + " " + T("failed.notCounted"),
                    top: { EmptyView() }, extra: { EmptyView() }, buttons: {
            if error == .notConfigured {
                Button(T("common.close"), action: close).buttonStyle(FoxButtonStyle())
            } else {
                Button(T("common.retry"), action: retry).buttonStyle(FoxButtonStyle())
                if let keep { Button(T("failed.keep"), action: keep).buttonStyle(SkyButtonStyle(onEarth: true)).padding(.top, 4) }
                HStack {
                    Button(T("refusal.again"), action: retake).buttonStyle(QuietButtonStyle(onScene: true))
                    Button(T("common.close"), action: close).buttonStyle(QuietButtonStyle(onScene: true))
                }
            }
        })
    }
}
