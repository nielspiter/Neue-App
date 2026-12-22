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
    let onClose: (_ savedFind: Bool) -> Void

    enum Phase {
        case intro
        case camera
        case cameraDenied
        case person
        case notChecked
        case thinking(UIImage)
        case result(UIImage, FindAnalysis)
        case failed(UIImage, AnalysisError)
    }

    /// So oft darf die Familie dasselbe Foto mit einem Hinweis noch einmal anschauen lassen.
    static let maxReasks = 2

    @State private var phase: Phase = .intro
    @State private var pickerItem: PhotosPickerItem?
    @State private var task: Task<Void, Never>?
    @State private var reasks = 0
    @State private var openWaiting: URL?
    @State private var showSettingsGate = false
    @AppStorage(Prefs.seenIntro) private var seenIntro = false

    private var isScreenshot: Bool { ShotArgs.flag("shotScan") }
    private var hasCamera: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    var body: some View {
        content
            .foxBackground()
            .onAppear(perform: begin)
            .onDisappear { task?.cancel() }
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                pickerItem = nil
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self), let image = ImagePrep.downsampled(data: data) {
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
        case .camera:
            CameraPicker { image in
                if let image { check(image) } else { phase = .intro }
            }
            .ignoresSafeArea()
        case .cameraDenied:
            VStack(spacing: 0) {
                closeRow
                MessageBody(title: T("camera.denied.title"), message: T("camera.denied.body"))
                VStack(spacing: 4) {
                    PhotosPicker(selection: $pickerItem, matching: .images) { Text(T("intro.library")) }
                        .buttonStyle(FoxButtonStyle())
                    Button(T("camera.denied.settings")) { showSettingsGate = true }
                        .buttonStyle(QuietButtonStyle())
                }
                .padding(24)
            }
        case .person:
            RefusalView(title: T("person.title"), message: T("person.body"), sleeping: false,
                        mainTitle: T("refusal.again"), main: { phase = .intro }, secondTitle: T("common.close"), second: { onClose(false) })
        case .notChecked:
            RefusalView(title: T("notchecked.title"), message: T("notchecked.body"), sleeping: false,
                        mainTitle: T("refusal.again"), main: { phase = .intro }, secondTitle: T("common.close"), second: { onClose(false) })
        case .thinking(let image):
            ThinkingView(image: image, onCancel: {
                task?.cancel()
                phase = .intro
            })
        case .result(let image, let analysis):
            FindResultView(
                image: image, analysis: analysis, profile: profile, keepPhoto: keepPhotos, isDemo: core.analysis.isDemo,
                onAgain: { phase = .intro },
                onReask: reaskAction(for: image),
                onDone: { saved in onClose(saved) }
            )
        case .failed(let image, let error):
            FailedView(error: error, retry: { send(image) }, keep: keepAction(for: image, error: error),
                       retake: { phase = .intro }, close: { onClose(false) })
        }
    }

    private var closeRow: some View {
        HStack {
            Spacer()
            CloseButton { onClose(false) }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    // MARK: Vor der Kamera

    private var intro: some View {
        VStack(spacing: 0) {
            closeRow
            VStack(spacing: 24) {
                Spacer(minLength: 0)
                FoxView(size: 150)
                Text(T("intro.title"))
                    .font(.fox(.largeTitle, .heavy))
                    .foregroundStyle(Color.foxInk)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: 16) {
                    rule("camera.fill", T("intro.rule.things"))
                    rule("person.fill.xmark", T("intro.rule.people"))
                    rule("hand.raised.fill", T("intro.rule.touch"))
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 28)
            .fillsScreenOrScrolls()
            VStack(spacing: 4) {
                if hasCamera {
                    Button(T("intro.camera"), action: openCamera).buttonStyle(FoxButtonStyle())
                    PhotosPicker(selection: $pickerItem, matching: .images) { Text(T("intro.library")) }
                        .buttonStyle(QuietButtonStyle())
                } else {
                    PhotosPicker(selection: $pickerItem, matching: .images) { Text(T("intro.library")) }
                        .buttonStyle(FoxButtonStyle())
                }
                if !core.purchases.hasAccess {
                    Text(T("intro.left", DailyAllowance.left()))
                        .font(.fox(.footnote, .medium))
                        .foregroundStyle(Color.foxQuiet)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
    }

    private func rule(_ symbol: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Image(systemName: symbol)
                .font(.fox(.title3, .semibold))
                .foregroundStyle(Color.foxAccentText)
                .frame(width: 32)
            Text(text).font(.fox(.title3, .semibold)).foregroundStyle(Color.foxInk)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Ablauf

    private func begin() {
        guard case .intro = phase else { return }
        if let shot = ShotArgs.string("shotCamera") {
            if shot == "denied" { phase = .cameraDenied }
        } else if isScreenshot {
            if let photo = DemoData.photo("demo-kaefer") { send(photo) }
        } else if let waiting, let data = try? Data(contentsOf: waiting), let image = UIImage(data: data) {
            check(image, from: waiting)
        } else if seenIntro, hasCamera, AVCaptureDevice.authorizationStatus(for: .video) == .authorized {
            // Ab dem zweiten Mal ohne Umweg in die Kamera; „Abbrechen“ dort führt zu den Regeln und zur Fotoauswahl.
            phase = .camera
        }
    }

    private func openCamera() {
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
        openWaiting = file
        reasks = 0
        phase = .thinking(image)
        task?.cancel()
        task = Task { @MainActor in
            let verdict = await PersonCheck.verdict(for: image)
            guard !Task.isCancelled else { return }
            switch verdict {
            case .clear:
                send(image)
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

    /// - Parameter hint: Hinweis der Familie nach „Das stimmt nicht“; dann zählt es nicht als neue Entdeckung.
    private func send(_ image: UIImage, hint: String? = nil) {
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
                phase = .failed(image, .unreadable)
                return
            }
            do {
                var context = profile.context
                if let hint { context["description"] = String(hint.prefix(60)) }
                let answer = try await core.analysis.analyzeDetailed(FindAnalysis.self, imagesJPEG: [jpeg], context: context)
                var raw = answer.output
                raw.language = AppLang.answerLanguage
                let analysis = raw.cleaned
                let wait = isScreenshot ? 0 : 1.6 - Date().timeIntervalSince(started)
                if wait > 0 { try await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000)) }
                try Task.checkCancellation()
                if analysis.isUsable {
                    // Dasselbe Foto noch einmal (Antwort lag schon auf dem iPhone) kostet keine Entdeckung.
                    if !core.purchases.hasAccess, hint == nil, !answer.fromCache { DailyAllowance.record() }
                    Haptics.success()
                }
                forgetWaiting()
                phase = .result(image, analysis)
            } catch is CancellationError {
                return
            } catch let error as AnalysisError {
                guard !Task.isCancelled else { return }
                phase = .failed(image, error)
            } catch {
                guard !Task.isCancelled else { return }
                phase = .failed(image, .server(retryable: true))
            }
        }
    }

    private func reaskAction(for image: UIImage) -> ((String) -> Void)? {
        guard reasks < Self.maxReasks else { return nil }
        return { hint in
            reasks += 1
            send(image, hint: hint)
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
        return {
            PendingPhotos.add(image)
            onClose(false)
        }
    }
}

/// Der Fuchs denkt nach: Das Foto liegt als runder Sticker da, der Fuchs schaut es sich an.
struct ThinkingView: View {
    let image: UIImage
    let onCancel: () -> Void
    @State private var line = 0
    private let timer = Timer.publish(every: 1.8, on: .main, in: .common).autoconnect()

    private var lines: [String] { [T("think.1"), T("think.2"), T("think.3")] }

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            ZStack(alignment: .bottomTrailing) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 240, height: 240)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(.white, lineWidth: 9))
                    .shadow(color: Color(uiColor: UIColor(rgb: 0x1B1F3B)).opacity(0.18), radius: 6, x: 0, y: 3)
                    .rotationEffect(.degrees(-4))
                    .accessibilityHidden(true)
                FoxView(size: 120, thinking: true).offset(x: 34, y: 34)
            }
            Text(lines[line % lines.count])
                .font(.fox(.title2, .heavy))
                .foregroundStyle(Color.foxInk)
                .multilineTextAlignment(.center)
                .frame(minHeight: 70, alignment: .top)
                .padding(.top, 20)
            Spacer()
            Button(T("common.cancel"), action: onCancel).buttonStyle(QuietButtonStyle())
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onReceive(timer) { _ in line += 1 }
    }
}

/// Fuchs, Überschrift und ein Satz, mittig.
struct MessageBody: View {
    let title: String
    let message: String
    var sleeping = false

    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 0)
            FoxView(size: 170, sleeping: sleeping)
            Text(title)
                .font(.fox(.title, .heavy))
                .foregroundStyle(Color.foxInk)
                .accessibilityAddTraits(.isHeader)
            Text(message)
                .font(.fox(.title3))
                .foregroundStyle(Color.foxQuiet)
            Spacer(minLength: 0)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 28)
        .fillsScreenOrScrolls()
    }
}

/// Freundliche Ablehnung (Mensch auf dem Foto, unklares Foto, ungeeignetes Motiv, heute keine Entdeckung mehr).
struct RefusalView: View {
    let title: String
    let message: String
    var sleeping = false
    let mainTitle: String
    let main: () -> Void
    let secondTitle: String
    let second: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            MessageBody(title: title, message: message, sleeping: sleeping)
            VStack(spacing: 4) {
                Button(mainTitle, action: main).buttonStyle(FoxButtonStyle())
                Button(secondTitle, action: second).buttonStyle(QuietButtonStyle())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .foxBackground()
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
        VStack(spacing: 0) {
            MessageBody(title: T("failed.title"), message: (error.errorDescription ?? "") + " " + T("failed.notCounted"), sleeping: true)
            VStack(spacing: 8) {
                if error == .notConfigured {
                    Button(T("common.close"), action: close).buttonStyle(FoxButtonStyle())
                } else {
                    Button(T("common.retry"), action: retry).buttonStyle(FoxButtonStyle())
                    if let keep { Button(T("failed.keep"), action: keep).buttonStyle(SkyButtonStyle()) }
                    HStack {
                        Button(T("refusal.again"), action: retake).buttonStyle(QuietButtonStyle())
                        Button(T("common.close"), action: close).buttonStyle(QuietButtonStyle())
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .foxBackground()
    }
}
