import SwiftUI
import UIKit
import PhotoCore

/// Ein Auftrag an die Foto-KI: Echtheits-Prüfung (Selfie + Profilfotos) oder Foto-Rat (Profilfotos).
struct CheckJob: Identifiable {
    let id = UUID()
    let mode: AppRecipe.CheckMode
    let images: [UIImage]
    /// Dateinamen der mitgeschickten Profilfotos, in derselben Reihenfolge wie in der Auswertung (Foto 1, 2, …).
    let photoFiles: [String]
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

/// Prüf-Protokoll (Platz 1 „Prüf-Protokoll mit Stempel“): womit verglichen wurde, Ergebnis als gerader Stempel,
/// Sicherheitsstufe, Begründungen. Nie „Fake“, sondern „nicht bestätigt“. Foto-Rat: je Foto ein Hinweis mit Begründung.
struct CheckResultView: View {
    let job: CheckJob
    let scan: ScanResult<CheckOutput>
    let onResult: (CheckOutput, Bool) -> Void
    let onNewSelfie: () -> Void
    @State private var saved = false

    private var output: CheckOutput { scan.output }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(job.mode == .verify ? T("verify.title") : T("advice.title"))
                    .font(Typo.head(34, .largeTitle)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Kicker(text: T("check.result.kicker", Date.now.numericDay, Date.now.timeText))
                if scan.isDemo {
                    Text(T("check.demo")).font(Typo.small).foregroundStyle(Palette.onMarker)
                        .padding(6).background(Palette.marker, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                if job.mode == .verify { verify } else { advice }
                Text(job.mode == .verify ? T("verify.footer") : T("advice.footer"))
                    .font(Typo.small).foregroundStyle(Palette.sub)
            }
            .padding(16)
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 10) {
                if job.mode == .verify && !output.verification.isConfirmed {
                    Button(T("verify.newSelfie")) { onNewSelfie() }.buttonStyle(.blockOutline)
                }
                Button(T("common.done")) { scan.close() }.buttonStyle(.block)
            }
            .padding(16)
            .background(Palette.paper)
        }
        .paperBackground()
        .onAppear {
            guard !saved else { return }
            saved = true
            onResult(output, scan.isDemo)
        }
    }

    private func thumb(_ image: UIImage?, label: String, faded: Bool = false) -> some View {
        VStack(spacing: 4) {
            Group {
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Silhouette(size: 64)
                }
            }
            .frame(width: 64, height: 64)
            .clipped()
            .opacity(faded ? 0.45 : 1)
            Text(label).font(Typo.text(11, .regular, .caption2)).foregroundStyle(Palette.sub).lineLimit(1)
        }
    }

    private var verify: some View {
        let v = output.verification
        let confirmed = v.isConfirmed
        let profileImages = Array(job.images.dropFirst())
        return VStack(alignment: .leading, spacing: 14) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 8) {
                    thumb(job.images.first, label: T("verify.selfie"))
                    Text("=").font(Typo.mono(18)).foregroundStyle(Palette.sub).padding(.top, 22)
                    ForEach(Array(profileImages.enumerated()), id: \.offset) { i, image in
                        let entry = v.compared.first { $0.photo == i + 1 }
                        thumb(image, label: T("verify.photo", i + 1) + mark(entry), faded: entry?.isSame != true)
                    }
                }
            }
            HStack(alignment: .center, spacing: 12) {
                if confirmed {
                    Stamp(top: T("verify.stamp.top"), big: T("verify.stamp.ok"),
                          bottom: T("verify.stamp.until", Verification.make(confirmed: true, isDemo: scan.isDemo, now: .now).validUntil.numericDay),
                          color: Palette.accent, bigFont: Typo.text(20, .heavy, .title3))
                    Text(T("verify.ok.body")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.ink)
                } else {
                    Stamp(top: T("verify.stamp.top"), big: T("verify.stamp.not"), bottom: T("verify.stamp.retry"), color: Palette.ink,
                          bigFont: Typo.text(20, .heavy, .title3))
                    Text(T("verify.not.body")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.ink)
                }
            }
            Kicker(text: T("verify.level"))
            HStack(spacing: 0) {
                ForEach([Confidence.low, .medium, .high], id: \.self) { level in
                    Text(level.title)
                        .font(Typo.text(13, level == v.confidence ? .bold : .regular, .footnote))
                        .foregroundStyle(level == v.confidence ? Palette.onAccent : Palette.ink)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(level == v.confidence ? Palette.accent : Palette.card)
                        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                        .lineLimit(1).minimumScaleFactor(0.6)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("verify.level.a11y", v.confidence.title))
            DoubleRule()
            VStack(alignment: .leading, spacing: 0) {
                ForEach(v.compared) { c in
                    reason(c.isSame ? "checkmark" : (c.isDifferent ? "xmark" : "person.2"), T("verify.photo", c.photo) + ": " + c.reason)
                }
                reason(v.strongFilter ? "exclamationmark.triangle" : "sun.max",
                       v.strongFilter ? T("verify.filter.yes") : (v.lightOk ? T("verify.filter.no") : T("verify.light.bad")))
                if !v.retakeTip.isEmpty { reason("lightbulb", v.retakeTip) }
                if !output.note.isEmpty { reason("info.circle", output.note) }
            }
        }
    }

    private func mark(_ entry: CheckOutput.Compared?) -> String {
        guard let entry else { return " –" }
        if entry.isSame { return " ✓" }
        if entry.isDifferent { return " ✗" }
        return " –"
    }

    private func reason(_ symbol: String, _ text: String) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: symbol).font(.system(size: 14)).foregroundStyle(Palette.ink).frame(width: 20).accessibilityHidden(true)
                Text(text).font(Typo.text(15, .regular, .body)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 9)
            Hair()
        }
    }

    /// Schlüssel der Bezeichnung je Art des Foto-Rats (`advice.kind.ok`, `advice.kind.group` …).
    static func kindKey(_ kind: String) -> String {
        let known = ["ok", "light", "face_hidden", "group", "sunglasses", "blurry", "strong_filter", "no_person", "other"]
        return "advice.kind." + (known.contains(kind) ? kind : "other")
    }

    private var advice: some View {
        VStack(alignment: .leading, spacing: 0) {
            DoubleRule()
            if output.photoAdvice.isEmpty {
                reason("info.circle", output.note.isEmpty ? T("advice.none") : output.note)
            }
            ForEach(output.photoAdvice) { item in
                HStack(alignment: .top, spacing: 12) {
                    thumb(item.photo >= 1 && item.photo <= job.images.count ? job.images[item.photo - 1] : nil,
                          label: T("verify.photo", item.photo))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T(Self.kindKey(item.kind)))
                            .font(Typo.text(12, .bold, .caption))
                            .foregroundStyle(item.isOK ? Palette.onAccent : Palette.onMarker)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(item.isOK ? Palette.accent : Palette.marker, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                        Text(item.advice).font(Typo.text(15, .bold, .body)).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(T("advice.because", item.because)).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.vertical, 10)
                Hair()
            }
        }
    }
}
