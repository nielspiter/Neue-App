import SwiftUI
import UIKit
import AVFoundation
import PhotoCore

/// Ein Auftrag an die Foto-KI: Echtheits-Prüfung (Selfie + Profilfotos) oder Foto-Rat (Profilfotos).
struct CheckJob: Identifiable {
    let id = UUID()
    let mode: AppRecipe.CheckMode
    var selfie: UIImage?
    let photos: [UIImage]
    /// Dateinamen der mitgeschickten Profilfotos, in derselben Reihenfolge wie in der Auswertung (Foto 1, 2, …).
    let photoFiles: [String]
    /// Alle Profilfotos in der Reihenfolge des Steckbriefs (nur für die Echtheits-Prüfung).
    var profilePhotos: [String] = []

    /// Profilfotos, die nicht mitgehen (es sind höchstens drei): Für sie sagt das Ergebnis nichts.
    var unsentNumbers: [Int] { profilePhotos.indices.filter { !photoFiles.contains(profilePhotos[$0]) }.map { $0 + 1 } }

    /// Ohne genaues Geburtsdatum und unter 18 gibt es keinen Auftrag, also geht auch kein Foto hinaus.
    func allowed(for me: MyProfile, now: Date) -> CheckJob? { me.isReady(now: now) ? self : nil }

    /// So geht es an die Foto-KI: Selfie zuerst.
    var images: [UIImage] { (selfie.map { [$0] } ?? []) + photos }

    /// Gehört ein Ergebnis zu genau diesen Bildern? Die Kamera des Kerns („Neues Foto“ auf der Fehlerseite) kennt nur ein
    /// Bild; so ein Ergebnis passt nicht zu den Profilfotos und wird nicht gespeichert.
    func matches(_ used: [UIImage]) -> Bool {
        used.count == images.count && zip(used, images).allSatisfy { $0 === $1 }
    }

    /// Was das Ergebnis für das Zeichen „echt“ bedeutet: genau die Regel, nach der gespeichert wird (`Verification`).
    func standing(of output: CheckOutput, isDemo: Bool, now: Date) -> Verification.Standing {
        // Das Beispiel zeigt nur, wie ein bestandenes Ergebnis aussieht, und wird nie gespeichert.
        if isDemo { return output.usable && output.verification.isConfirmed ? .valid : .notConfirmed }
        return Verification.make(from: output, isDemo: false, checked: photoFiles, allPhotos: profilePhotos, now: now)?
            .standing(at: now, photoFiles: profilePhotos) ?? .notConfirmed
    }
}

/// Was nach einem gescheiterten Versuch angeboten wird. Die Kamera des Kerns gehört nie dazu: Sie macht ein einzelnes Bild ohne die
/// Profilfotos, und das passt nicht zum Auftrag.
enum CheckRetry: Equatable {
    /// Dieselben Bilder noch einmal.
    case again
    /// Eigene Selfie-Kamera, danach wieder mit allen Profilfotos.
    case newSelfie

    static func choices(for error: AnalysisError, mode: AppRecipe.CheckMode) -> [CheckRetry] {
        (error == .notConfigured ? [] : [.again]) + (mode == .verify ? [.newSelfie] : [])
    }
}

/// Eine Prüfung mit der Foto-KI im Ablauf des Kerns. Scheitert sie, steht hier die eigene Seite statt der des Kerns, deren „Neues Foto“ in
/// eine Sackgasse führt.
struct CheckRun: View {
    let job: CheckJob
    let onNewSelfie: () -> Void
    let onClose: () -> Void
    let result: (_ output: CheckOutput, _ isDemo: Bool, _ belongs: Bool, _ restart: @escaping () -> Void) -> CheckResultView
    @State private var failure: AnalysisError?
    @State private var attempt = 0

    var body: some View {
        if let failure {
            CheckFailedView(mode: job.mode, error: failure, onAgain: restart, onNewSelfie: onNewSelfie, onClose: onClose)
        } else {
            ScanFlowView<CheckOutput, CheckResultView>(
                config: AppRecipe.checkConfig(job.mode, photoCount: job.photoFiles.count),
                presetImages: job.images,
                onFailure: { info in
                    if case .analysis(let error) = info.reason { failure = error }
                },
                onClose: onClose
            ) { scan in
                result(scan.output, scan.isDemo, scan.isDemo || job.matches(scan.images), restart)
            }
            .id(attempt)
        }
    }

    private func restart() {
        failure = nil
        attempt += 1
    }
}

/// Die Prüfung ist gescheitert: warum, dass der Versuch nicht zählt, und was jetzt geht.
struct CheckFailedView: View {
    let mode: AppRecipe.CheckMode
    let error: AnalysisError
    let onAgain: () -> Void
    let onNewSelfie: () -> Void
    let onClose: () -> Void

    var body: some View {
        let choices = CheckRetry.choices(for: error, mode: mode)
        VStack(spacing: 0) {
            SheetTop(title: mode == .verify ? T("verify.title") : T("advice.title"), onClose: onClose)
            FootPage {
                Txt(C("failure.title"), .title).padding(.top, 8).accessibilityAddTraits(.isHeader)
                Txt(error.errorDescription ?? "").padding(.top, 8)
                Txt(C("failure.notCounted"), .note, Palette.sub).padding(.top, 8)
            } foot: {
                if choices.contains(.again) { Pill(C("common.retry"), action: onAgain) }
                if choices.contains(.newSelfie) { Pill(T("verify.newSelfie"), .second, action: onNewSelfie) }
                if choices.isEmpty { Pill(C("common.close"), action: onClose) }
            }
        }
        .paperBackground()
    }
}

/// Vor dem Selfie: was passiert und worauf es ankommt. Fragt erst danach nach der Kamera; vor dem Senden kommt die Zustimmung.
struct VerifyIntroView: View {
    /// Foto-KI noch nicht verbunden: Es gibt nur ein Beispiel-Ergebnis, ohne Selfie.
    let isDemo: Bool
    let onStart: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var denied = false

    var body: some View {
        VStack(spacing: 0) {
            SheetTop(title: T("verify.title")) { dismiss() }.padding(.top, 8)
            FootPage {
                Txt(T("verify.question"), .title).padding(.top, 8).accessibilityAddTraits(.isHeader)
                Txt(T("me.verify.intro")).padding(.top, 8)
                VStack(alignment: .leading, spacing: 0) {
                    CheckLine(symbol: "person", text: T("verify.tip1"))
                    CheckLine(symbol: "sun.max", text: T("verify.tip2"))
                    CheckLine(symbol: "sunglasses", text: T("verify.tip3"))
                }
                .padding(.top, 14)
                Txt(isDemo ? T("verify.intro.demo") : T("verify.intro.sent"), .note, Palette.sub).padding(.top, 18)
                if denied {
                    Txt(T("verify.camera.denied"), .note, Palette.warn, weight: .medium).padding(.top, 16)
                    LinkButton(T("common.openSettings")) { SystemSettings.open() }
                }
            } foot: {
                Pill(isDemo ? T("verify.start.demo") : T("verify.start")) { start() }
            }
        }
        .paperBackground()
    }

    private func start() {
        guard !isDemo else { onStart(); return }
        Task { @MainActor in
            if await CameraAccess.request() { onStart() } else { denied = true }
        }
    }
}

/// Zeile mit Zeichen und Text, darunter eine Haarlinie.
struct CheckLine: View {
    let symbol: String
    let text: String

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Image(systemName: symbol).font(.system(size: 17)).foregroundStyle(Palette.accent).frame(width: 24)
                    .accessibilityHidden(true)
                Txt(text, inset: 80).frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 12)
            Hair()
        }
    }
}

/// Zustimmung vor dem Senden, mit genau den Bildern, um die es geht: wie viele, an wen, was sonst mitgeht. Das Kreuz sendet nichts.
struct CheckConsentView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    let job: CheckJob
    let onAgree: () -> Void
    let onClose: () -> Void
    @State private var showDetails = false

    var body: some View {
        let provider = core.config.aiService
        let verify = job.mode == .verify
        VStack(spacing: 0) {
            SheetTop(title: verify ? T("verify.title") : T("advice.title"), onClose: onClose)
            FootPage {
                Txt(verify ? T("verify.question") : T("advice.question"), .title).padding(.top, 8).accessibilityAddTraits(.isHeader)
                Txt(verify ? T("me.verify.intro") : T("advice.footer")).padding(.top, 8)
                pictures.padding(.top, 24)
                Heading(T("consent.need")).padding(.top, 26)
                Txt(P("consent.images", job.images.count, provider.name)).padding(.top, 6)
                LinkButton(T("consent.everything"), .body) { withAnimation(.easeInOut(duration: 0.2)) { showDetails.toggle() } }
                    .accessibilityAddTraits(showDetails ? .isSelected : [])
                if showDetails {
                    Txt(C("consent.details.text"), .note, Palette.sub)
                    LinkButton(C("consent.privacyOf", provider.name)) { openURL(provider.privacy) }
                }
            } foot: {
                Pill(verify ? T("consent.agree.verify") : T("consent.agree.advice")) {
                    core.giveAIConsent()
                    onAgree()
                }
                .accessibilityIdentifier("consentAgree")
                FootLine(text: T("consent.takeBack"), centered: true)
            }
        }
        .paperBackground()
    }

    /// Alle Bilder gleich groß im Hochformat, in dem ein iPhone fotografiert: So bleibt jedes Gesicht ganz sichtbar. Links das Selfie
    /// von eben, daneben die Profilfotos; beim Foto-Rat nur die Profilfotos.
    private var pictures: some View {
        let count = CGFloat(max(1, job.images.count))
        let width = min(128, (Typo.screenWidth - 2 * Palette.margin - Self.gap * (count - 1)) / count)
        return HStack(alignment: .top, spacing: Self.gap) {
            if let selfie = job.selfie { group([selfie], width: width, caption: T("consent.selfie")) }
            group(job.photos, width: width, caption: T("consent.photos"))
        }
        .accessibilityElement(children: .combine)
    }

    private static let gap: CGFloat = 10

    private func group(_ images: [UIImage], width: CGFloat, caption: String) -> some View {
        let count = CGFloat(max(1, images.count))
        let total = width * count + Self.gap * (count - 1)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: Self.gap) {
                ForEach(Array(images.enumerated()), id: \.offset) { _, image in
                    tile(image).frame(width: width, height: width * 4 / 3)
                }
            }
            Txt(caption, .note, weight: .semibold, inset: Typo.screenWidth - total)
        }
        .frame(width: total, alignment: .leading)
    }

    /// Längere Bilder verlieren unten, nie oben am Kopf.
    private func tile(_ image: UIImage) -> some View {
        Palette.card
            .overlay(alignment: .top) { Image(uiImage: image).resizable().scaledToFill() }
            .clipShape(RoundedRectangle(cornerRadius: Palette.smallPictureRadius, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Kamera-Erlaubnis. Ohne Kamera (Simulator) öffnet sich stattdessen die Mediathek, die keine Erlaubnis braucht.
enum CameraAccess {
    @MainActor
    static func request() async -> Bool {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { return true }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: return true
        case .notDetermined: return await AVCaptureDevice.requestAccess(for: .video)
        default: return false
        }
    }
}

/// Selfie aufnehmen (Frontkamera). Ohne Kamera (Simulator) öffnet sich die Mediathek.
struct SelfiePicker: UIViewControllerRepresentable {
    let onImage: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            picker.sourceType = .camera
            if UIImagePickerController.isCameraDeviceAvailable(.front) { picker.cameraDevice = .front }
        } else {
            picker.sourceType = .photoLibrary
        }
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onImage: onImage) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onImage: (UIImage?) -> Void
        init(onImage: @escaping (UIImage?) -> Void) { self.onImage = onImage }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            onImage(info[.originalImage] as? UIImage)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onImage(nil)
        }
    }
}

/// Ergebnis der Foto-KI: zwei Kreise (Selfie und Profilfoto), ein Satz, darunter je Foto die Begründung.
/// Nie „Fake“, sondern „nicht bestätigt“. Ein Beispiel-Ergebnis sagt es oben und wird nicht gespeichert.
struct CheckResultView: View {
    let job: CheckJob
    let output: CheckOutput
    let isDemo: Bool
    /// `false`: Das Ergebnis gehört nicht zu den Bildern dieses Auftrags und zählt nicht.
    let belongsToJob: Bool
    let onResult: (CheckOutput) -> Void
    let onNewSelfie: () -> Void
    /// Dieselbe Prüfung mit den richtigen Bildern noch einmal.
    let onRestart: () -> Void
    let onClose: () -> Void
    @State private var saved = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Environment(\.dynamicTypeSize) private var typeSize

    private var standing: Verification.Standing { job.standing(of: output, isDemo: isDemo, now: .now) }
    private var confirmed: Bool { standing == .valid }
    /// Nur das erste Foto war nicht vergleichbar: Umstellen hilft, ein neues Selfie nicht.
    private var betterPhoto: Int? {
        if case .moveToFront(let number) = standing { return number }
        return nil
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetTop(title: job.mode == .verify ? T("verify.title") : T("advice.title"), onClose: onClose)
            FootPage {
                if !belongsToJob {
                    Txt(T("check.restart.title"), .title).padding(.top, 8).accessibilityAddTraits(.isHeader)
                    Txt(T("check.restart.body")).padding(.top, 8)
                } else if job.mode == .verify {
                    if !confirmed, betterPhoto == nil, LookVariant.shown(lookRaw) == .bold {
                        NotConfirmedView(job: job, output: output)
                        if isDemo { demoNote }
                    } else {
                        verify
                    }
                } else {
                    advice
                }
            } foot: {
                if !belongsToJob {
                    Pill(T("check.restart.action"), action: onRestart)
                    Pill(T("common.done"), .second, action: onClose)
                } else if job.mode == .verify, !confirmed, betterPhoto == nil, !isDemo {
                    Pill(T("verify.newSelfie"), action: onNewSelfie)
                    Pill(T("common.done"), .second, action: onClose)
                } else {
                    Pill(T("common.done"), action: onClose)
                }
            }
        }
        .paperBackground()
        .onAppear {
            guard !saved, belongsToJob else { return }
            saved = true
            onResult(output)
        }
    }

    // MARK: Echtheit

    private var verify: some View {
        let check = output.verification
        return VStack(alignment: .leading, spacing: 0) {
            // Dieselben zwei Kreise wie bei einem Plan: Bestanden rücken sie zusammen.
            HStack(spacing: confirmed ? -26 : 10) {
                circle(job.selfie, symbol: "person")
                circle(job.photos.first, symbol: "photo")
            }
            .padding(.top, 14)
            .accessibilityHidden(true)
            Txt(resultTitle, .title).padding(.top, 20).accessibilityAddTraits(.isHeader)
            Txt(subtitle).padding(.top, 6)
            if isDemo { demoNote }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(check.compared) { item in
                    CheckLine(symbol: item.isSame ? "checkmark" : (item.isDifferent ? "xmark" : "person.2"),
                              text: T("verify.photo", item.photo) + ": " + item.reason)
                }
                if let note = Verification.note(uncompared: job.unsentNumbers) { CheckLine(symbol: "minus", text: note) }
                CheckLine(symbol: check.strongFilter ? "exclamationmark.triangle" : "sun.max", text: lightText(check))
                CheckLine(symbol: "gauge.with.dots.needle.50percent", text: T("verify.level.a11y", check.confidence.title))
                if !check.retakeTip.isEmpty { CheckLine(symbol: "lightbulb", text: check.retakeTip) }
                if !output.note.isEmpty { CheckLine(symbol: "info.circle", text: output.note) }
            }
            .padding(.top, 12)
            FootLine(text: T("verify.footer")).padding(.top, 16)
        }
    }

    private var resultTitle: String {
        if confirmed { return T("verify.ok.title") }
        return betterPhoto == nil ? T("verify.not.title") : T("verify.first.title")
    }

    private var subtitle: String {
        if let betterPhoto { return T("verify.first.body", betterPhoto) }
        guard confirmed else { return T("verify.not.body") }
        return isDemo ? T("verify.ok.demo") : T("verify.stamp.until", Verification.until(from: .now).numericDay)
    }

    private func lightText(_ check: CheckOutput.VerificationPart) -> String {
        if check.strongFilter { return T("verify.filter.yes") }
        return check.lightOk ? T("verify.filter.no") : T("verify.light.bad")
    }

    private func circle(_ image: UIImage?, symbol: String) -> some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Image(systemName: symbol).font(.system(size: 34, weight: .regular)).foregroundStyle(Palette.accent)
                    .frame(width: 104, height: 104)
                    .background(Palette.soft)
            }
        }
        .frame(width: 104, height: 104)
        .clipShape(Circle())
        .padding(5)
        .background(Palette.paper, in: Circle())
    }

    private var demoNote: some View {
        VStack(alignment: .leading, spacing: 6) {
            Mark(text: T("common.sample"))
            FootLine(text: T("check.demo"))
            FootLine(text: T("check.demo.photos"))
        }
        .padding(.top, 12)
    }

    // MARK: Foto-Rat

    /// Schlüssel der Bezeichnung je Art des Foto-Rats (`advice.kind.ok`, `advice.kind.group` …).
    static func kindKey(_ kind: String) -> String {
        let known = ["ok", "light", "face_hidden", "group", "sunglasses", "blurry", "strong_filter", "no_person", "other"]
        return "advice.kind." + (known.contains(kind) ? kind : "other")
    }

    private var advice: some View {
        VStack(alignment: .leading, spacing: 0) {
            Txt(T("advice.title"), .title).padding(.top, 8).accessibilityAddTraits(.isHeader)
            if isDemo { demoNote }
            VStack(alignment: .leading, spacing: 0) {
                if output.photoAdvice.isEmpty || !output.usable {
                    CheckLine(symbol: "info.circle", text: output.note.isEmpty ? T("advice.none") : output.note)
                }
                ForEach(output.photoAdvice) { item in
                    adviceRow(item)
                    Hair()
                }
            }
            .padding(.top, 12)
            FootLine(text: T("advice.footer")).padding(.top, 16)
        }
    }

    private func adviceRow(_ item: CheckOutput.Advice) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
        return layout {
            photo(item.photo)
            VStack(alignment: .leading, spacing: 3) {
                PairLine(first: T("verify.photo", item.photo), second: T(Self.kindKey(item.kind)), color: item.isOK ? Palette.accent : Palette.sub)
                Txt(item.advice, .body, weight: .semibold)
                Txt(T("advice.because", item.because), .note, Palette.sub)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 14)
    }

    private func photo(_ number: Int) -> some View {
        Group {
            if job.photos.indices.contains(number - 1) {
                Image(uiImage: job.photos[number - 1]).resizable().scaledToFill()
            } else {
                Image(systemName: "photo").font(.system(size: 22)).foregroundStyle(Palette.accent)
                    .frame(width: 72, height: 72)
                    .background(Palette.soft)
            }
        }
        .frame(width: 72, height: 72)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}
