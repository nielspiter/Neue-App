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

/// Vor dem Selfie: was passiert, was gesendet wird, worauf es ankommt. Fragt erst danach nach der Kamera.
struct VerifyIntroView: View {
    /// Foto-KI noch nicht verbunden: Es gibt nur ein Beispiel-Ergebnis, ohne Selfie.
    let isDemo: Bool
    let onStart: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var denied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(T("verify.title")).font(Typo.head(30, .title)).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("me.verify.intro")).font(Typo.body).foregroundStyle(Palette.ink)
                    if isDemo {
                        Text(T("verify.intro.demo")).font(Typo.body).foregroundStyle(Palette.sub)
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            tip("person", T("verify.tip1"))
                            tip("sun.max", T("verify.tip2"))
                            tip("sunglasses", T("verify.tip3"))
                        }
                        Text(T("verify.intro.sent")).font(Typo.body).foregroundStyle(Palette.sub)
                    }
                    if denied {
                        Text(T("verify.camera.denied")).font(Typo.text(16, .medium, .body)).foregroundStyle(Palette.warn)
                        Button(T("common.openSettings")) { SystemSettings.open() }.buttonStyle(.blockOutline)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(20)
                .padding(.top, 8)
            }
            VStack(spacing: 8) {
                Button(isDemo ? T("verify.start.demo") : T("verify.start")) { start() }.buttonStyle(.block)
                Button(T("common.cancel")) { dismiss() }
                    .buttonStyle(.plain)
                    .font(Typo.text(16, .medium, .body)).foregroundStyle(Palette.sub)
                    .frame(minHeight: 44)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .paperBackground()
    }

    private func tip(_ symbol: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: symbol).foregroundStyle(Palette.accent).frame(width: 24).accessibilityHidden(true)
            Text(text).font(Typo.body).foregroundStyle(Palette.ink)
        }
    }

    private func start() {
        guard !isDemo else { onStart(); return }
        Task { @MainActor in
            if await CameraAccess.request() { onStart() } else { denied = true }
        }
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

/// Ergebnis der Foto-KI (Verabredet-D1): zwei Kreise, dazwischen das Häkchen, ein Satz. Darunter je Foto die Begründung.
/// Nie „Fake“, sondern „nicht bestätigt“. Ein Beispiel-Ergebnis sagt es oben und wird nicht gespeichert.
struct CheckResultView: View {
    let job: CheckJob
    let output: CheckOutput
    let isDemo: Bool
    /// `false`: Das Ergebnis gehört nicht zu den Bildern dieses Auftrags und zählt nicht.
    let belongsToJob: Bool
    let onResult: (CheckOutput) -> Void
    let onNewSelfie: () -> Void
    let onClose: () -> Void
    @State private var saved = false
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
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if !belongsToJob {
                        Text(T("check.restart.title")).font(Typo.head(28, .title)).foregroundStyle(Palette.ink)
                        Text(T("check.restart.body")).font(Typo.body).foregroundStyle(Palette.sub)
                    } else if job.mode == .verify {
                        verify
                    } else {
                        advice
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
                .padding(.vertical, 28)
            }
            .clearStatusBar()
            VStack(spacing: 8) {
                if belongsToJob, job.mode == .verify, !confirmed, betterPhoto == nil, !isDemo {
                    Button(T("verify.newSelfie")) { onNewSelfie() }.buttonStyle(.block)
                    Button(T("common.done")) { onClose() }.buttonStyle(.blockOutline)
                } else {
                    Button(T("common.done")) { onClose() }.buttonStyle(.block)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .paperBackground()
        .onAppear {
            guard !saved, belongsToJob else { return }
            saved = true
            onResult(output)
        }
    }

    private func circle(_ image: UIImage?, symbol: String, label: String) -> some View {
        VStack(spacing: 8) {
            Group {
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Image(systemName: symbol).font(.system(size: 34, weight: .regular)).foregroundStyle(Palette.accent)
                        .frame(width: 88, height: 88).background(Palette.soft)
                }
            }
            .frame(width: 88, height: 88)
            .clipShape(Circle())
            .accessibilityHidden(true)
            Text(label).font(Typo.small).foregroundStyle(Palette.sub).multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: 130)
    }

    private var verify: some View {
        let v = output.verification
        return VStack(spacing: 22) {
            HStack(alignment: .top, spacing: 10) {
                circle(job.selfie, symbol: "person", label: T("verify.selfie"))
                Image(systemName: confirmed ? "checkmark" : "questionmark")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(confirmed ? Palette.accent : Palette.sub)
                    .frame(width: 28, height: 88)
                    .accessibilityHidden(true)
                circle(job.photos.first, symbol: "photo", label: T("verify.photo", 1))
            }
            .frame(maxWidth: .infinity)
            VStack(spacing: 8) {
                if isDemo { SampleMark() }
                Text(confirmed ? T("verify.ok.title") : (betterPhoto == nil ? T("verify.not.title") : T("verify.first.title")))
                    .font(Typo.head(28, .title)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(subtitle).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            if isDemo { NoteLine(text: T("check.demo")) }
            VStack(alignment: .leading, spacing: 0) {
                Hair()
                ForEach(v.compared) { c in
                    reason(c.isSame ? "checkmark" : (c.isDifferent ? "xmark" : "person.2"), T("verify.photo", c.photo) + ": " + c.reason)
                }
                reason(v.strongFilter ? "exclamationmark.triangle" : "sun.max",
                       v.strongFilter ? T("verify.filter.yes") : (v.lightOk ? T("verify.filter.no") : T("verify.light.bad")))
                reason("gauge.with.dots.needle.50percent", T("verify.level.a11y", v.confidence.title))
                if !v.retakeTip.isEmpty { reason("lightbulb", v.retakeTip) }
                if !output.note.isEmpty { reason("info.circle", output.note) }
            }
            NoteLine(text: T("verify.footer"))
        }
    }

    private var subtitle: String {
        if let betterPhoto { return T("verify.first.body", betterPhoto) }
        guard confirmed else { return T("verify.not.body") }
        return isDemo ? T("verify.ok.demo") : T("verify.stamp.until", Verification.until(from: .now).numericDay)
    }

    private func reason(_ symbol: String, _ text: String) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Image(systemName: symbol).font(.system(size: 15)).foregroundStyle(Palette.accent).frame(width: 22).accessibilityHidden(true)
                Text(text).font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 12)
            Hair()
        }
    }

    /// Schlüssel der Bezeichnung je Art des Foto-Rats (`advice.kind.ok`, `advice.kind.group` …).
    static func kindKey(_ kind: String) -> String {
        let known = ["ok", "light", "face_hidden", "group", "sunglasses", "blurry", "strong_filter", "no_person", "other"]
        return "advice.kind." + (known.contains(kind) ? kind : "other")
    }

    private var advice: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("advice.title")).font(Typo.head(34, .largeTitle)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            if isDemo {
                SampleMark()
                NoteLine(text: T("check.demo"))
            }
            VStack(alignment: .leading, spacing: 0) {
                Hair()
                if output.photoAdvice.isEmpty || !output.usable {
                    reason("info.circle", output.note.isEmpty ? T("advice.none") : output.note)
                }
                ForEach(output.photoAdvice) { item in
                    let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
                        : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
                    layout {
                        photo(item.photo)
                        VStack(alignment: .leading, spacing: 5) {
                            Text("\(T("verify.photo", item.photo)) · \(T(Self.kindKey(item.kind)))")
                                .font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(item.isOK ? Palette.accent : Palette.ink)
                            Text(item.advice).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.ink)
                            Text(T("advice.because", item.because)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.vertical, 14)
                    Hair()
                }
            }
            NoteLine(text: T("advice.footer"))
        }
    }

    @ViewBuilder
    private func photo(_ number: Int) -> some View {
        Group {
            if job.photos.indices.contains(number - 1) {
                Image(uiImage: job.photos[number - 1]).resizable().scaledToFill()
            } else {
                Image(systemName: "photo").font(.system(size: 22)).foregroundStyle(Palette.accent)
                    .frame(width: 64, height: 80).background(Palette.soft)
            }
        }
        .frame(width: 64, height: 80)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .accessibilityHidden(true)
    }
}
