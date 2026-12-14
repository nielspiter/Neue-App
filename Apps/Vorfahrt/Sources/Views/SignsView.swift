import SwiftUI
import UIKit
import PhotoCore

/// Antwort der Schild-Kamera (Proxy-Rezept `fuehrerschein`).
struct SignResult: Codable, Equatable {
    struct Sign: Codable, Equatable {
        let number: String
        let name: String
        let category: String
        let meaning: String
        let what_to_do: String
        let certainty: String
    }
    let found: String
    let signs: [Sign]
    let country_hint: String
    let confidence: Double
    let note: String
}

/// Schilder: oben die Schild-Kamera (Foto → Name, Bedeutung, Sicherheit, passende Fragen), darunter alle Zeichen der Übungsfragen.
/// Ergebnis-Aufbau Platz 1 „Foto mit Erkennungsrahmen“: Foto oben mit Rahmen, Hinweis „wird nicht gespeichert“, darunter Name groß.
struct SignsView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @State private var showPicker = false
    @State private var showConsent = false
    @State private var photo: UIImage?
    @State private var result: SignResult?
    @State private var busy = false
    @State private var error: String?

    private var knownSigns: [String] {
        Array(Set(store.bank.compactMap(\.sign))).sorted()
    }
    private var freeLeft: Int { max(0, FreeLimits.signPhotos - store.data.signPhotosUsed) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let photo {
                    resultBlock(photo)
                } else {
                    Text(T("tab.signs")).font(AppFont.pageTitle).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                        .padding(.horizontal, 20).padding(.top, 8)
                    Text(T("signs.intro")).font(AppFont.body).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 20).padding(.top, 6)
                    LaneButton(title: T("signs.photo"), systemImage: "camera") { startPhoto() }
                        .padding(.horizontal, 20).padding(.top, 16)
                    if !core.purchases.hasAccess {
                        Text(T("signs.freeLeft", freeLeft, FreeLimits.signPhotos)).font(AppFont.small).foregroundStyle(Palette.muted)
                            .padding(.horizontal, 20).padding(.top, 6)
                    }
                }
                StopLine().padding(.horizontal, 20).padding(.vertical, 24)
                Text(T("signs.all")).font(AppFont.section).foregroundStyle(Palette.ink).padding(.horizontal, 20)
                ForEach(knownSigns, id: \.self) { n in
                    Button { practice(n) } label: {
                        HStack(spacing: 16) {
                            SignView(number: n, size: 52)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("sign.\(n)")).font(AppFont.bodyBold).foregroundStyle(Palette.ink)
                                Text(T("signs.number", n) + " · " + T("signs.questions", store.questions(sign: n).count))
                                    .font(AppFont.small).foregroundStyle(Palette.muted)
                            }
                            Spacer()
                            Image(systemName: "arrow.right").foregroundStyle(Palette.muted).accessibilityHidden(true)
                        }
                        .frame(minHeight: 64)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 20)
                    LaneDivider().padding(.horizontal, 20)
                }
            }
            .padding(.bottom, 24)
        }
        .sheet(isPresented: $showPicker) {
            ImagePicker { img in showPicker = false; if let img { analyze(img) } }.ignoresSafeArea()
        }
        .alert(T("consent.title"), isPresented: $showConsent) {
            Button(T("consent.yes")) { core.giveAIConsent(); showPicker = true }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("consent.text", core.config.aiService.name))
        }
    }

    @ViewBuilder private func resultBlock(_ img: UIImage) -> some View {
        ZStack(alignment: .bottomLeading) {
            Image(uiImage: img).resizable().scaledToFill().frame(height: 280).frame(maxWidth: .infinity).clipped()
                .overlay { CornerFrame().stroke(Palette.accent, lineWidth: 4).padding(40) }
                .accessibilityHidden(true)
            Text(T("signs.notStored")).font(AppFont.smallBold).foregroundStyle(Palette.ink)
                .padding(.horizontal, 8).padding(.vertical, 5).background(Palette.bg.opacity(0.85)).padding(14)
        }
        VStack(alignment: .leading, spacing: 10) {
            if busy {
                HStack(spacing: 10) { ProgressView().tint(Palette.accent); Text(T("signs.reading")).font(AppFont.body).foregroundStyle(Palette.ink) }
            } else if let error {
                Text(error).font(AppFont.body).foregroundStyle(Palette.bad)
            } else if let r = result {
                if let s = r.signs.first, r.found != "none" {
                    Text(T("signs.number", s.number.isEmpty ? "?" : s.number)).font(AppFont.small).foregroundStyle(Palette.muted)
                    Text(s.name).font(AppFont.head(34)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    certainty(s.certainty)
                    Text(s.meaning).font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    Text(s.what_to_do).font(AppFont.bodyBold).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    if !r.note.isEmpty {
                        Text(r.note).font(AppFont.body).foregroundStyle(Palette.ink)
                            .padding(12).frame(maxWidth: .infinity, alignment: .leading).background(Palette.card)
                            .overlay(alignment: .leading) { Rectangle().fill(Palette.accent).frame(width: 4) }
                    }
                    let qs = store.questions(sign: s.number)
                    if !qs.isEmpty {
                        LaneButton(title: T("signs.practice", qs.count)) { practice(s.number) }.padding(.top, 8)
                    }
                } else {
                    Text(T("signs.noneFound")).font(AppFont.body).foregroundStyle(Palette.ink)
                }
            }
            UnderlineButton(title: T("signs.another")) { photo = nil; result = nil; error = nil }
        }
        .padding(.horizontal, 20).padding(.top, 16)
    }

    private func certainty(_ c: String) -> some View {
        let level = c == "high" ? 3 : c == "medium" ? 2 : 1
        return HStack(spacing: 8) {
            HStack(spacing: 3) {
                ForEach(0..<3) { i in Rectangle().fill(i < level ? Palette.ok : Palette.line).frame(width: 22, height: 6) }
            }
            Text(T("signs.certainty.\(c)")).font(AppFont.smallBold).foregroundStyle(Palette.ink)
        }
        .accessibilityElement(children: .combine)
    }

    private func practice(_ n: String) {
        let qs = store.questions(sign: n)
        guard !qs.isEmpty else { return }
        nav.session = Session(kind: .sign(n), questions: qs)
    }

    private func startPhoto() {
        if !core.purchases.hasAccess && freeLeft == 0 { core.isPaywallPresented = true; return }
        if AIConsent.isGiven(for: core.config.aiService) { showPicker = true } else { showConsent = true }
    }

    private func analyze(_ img: UIImage) {
        photo = img; result = nil; error = nil; busy = true
        Task {
            defer { busy = false }
            guard let jpeg = img.downscaled(maxSide: 1280).jpegData(compressionQuality: 0.75) else { return }
            do {
                result = try await core.analysis.analyze(SignResult.self, imageJPEG: jpeg, context: [:])
                store.useSignPhoto()
            } catch {
                self.error = (error as? LocalizedError)?.errorDescription ?? T("signs.error")
            }
        }
    }
}

/// Erkennungsrahmen: vier Ecken.
struct CornerFrame: Shape {
    func path(in r: CGRect) -> Path {
        let k = min(r.width, r.height) * 0.16
        var p = Path()
        for (x, y, dx, dy) in [(r.minX, r.minY, 1.0, 1.0), (r.maxX, r.minY, -1.0, 1.0), (r.minX, r.maxY, 1.0, -1.0), (r.maxX, r.maxY, -1.0, -1.0)] {
            p.move(to: CGPoint(x: x, y: y + dy * k)); p.addLine(to: CGPoint(x: x, y: y)); p.addLine(to: CGPoint(x: x + dx * k, y: y))
        }
        return p
    }
}

/// Kamera (oder Fotos, wenn keine Kamera da ist, z. B. im Simulator).
struct ImagePicker: UIViewControllerRepresentable {
    let onPick: (UIImage?) -> Void
    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let c = UIImagePickerController()
        c.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        c.delegate = context.coordinator
        return c
    }
    func updateUIViewController(_ vc: UIImagePickerController, context: Context) {}
    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onPick: (UIImage?) -> Void
        init(onPick: @escaping (UIImage?) -> Void) { self.onPick = onPick }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            onPick(info[.originalImage] as? UIImage)
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { onPick(nil) }
    }
}

extension UIImage {
    func downscaled(maxSide: CGFloat) -> UIImage {
        let side = max(size.width, size.height)
        guard side > maxSide else { return self }
        let f = maxSide / side
        let s = CGSize(width: size.width * f, height: size.height * f)
        return UIGraphicsImageRenderer(size: s).image { _ in draw(in: CGRect(origin: .zero, size: s)) }
    }
}
