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
    @State private var wrongSign = false

    private var knownSigns: [String] {
        Array(Set(store.bank.compactMap(\.sign))).sorted()
    }
    private var freeLeft: Int { max(0, FreeLimits.signPhotos - store.data.signPhotosUsed) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let photo {
                    resultBlock(photo).padding(.top, 8)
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
        .onAppear { showDemoIfRequested() }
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

    /// Ergebnis (Design v2, Platz 1 Astra-a „Schild verstanden“): Kopf „Schild erkannt“ mit „Neu scannen“, das Zeichen selbst gezeichnet
    /// neben Nummer, Name und Erkennungs-Sicherheit, darunter die Bedeutung in einem Satz, das eigene Foto (wird nicht gespeichert),
    /// was zu tun ist, „passende Fragen üben“ und „Falsches Schild erkannt?“.
    @ViewBuilder private func resultBlock(_ img: UIImage) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(headerTitle).font(AppFont.text(28, weight: .semibold, relativeTo: .title)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Button { startPhoto() } label: {
                    Label(T("signs.rescan"), systemImage: "camera").font(AppFont.bodyBold).foregroundStyle(Palette.ink)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .disabled(busy)
            }
            .padding(.top, 8)

            if busy {
                HStack(spacing: 10) { ProgressView().tint(Palette.accent); Text(T("signs.reading")).font(AppFont.body).foregroundStyle(Palette.ink) }
                    .padding(.top, 18)
                photoCard(img).padding(.top, 18)
            } else if let error {
                Text(error).font(AppFont.body).foregroundStyle(Palette.bad).padding(.top, 18)
                photoCard(img).padding(.top, 18)
            } else if let r = result, let s = r.signs.first, r.found != "none" {
                recognized(s, note: r.note, img: img)
            } else if result != nil {
                Text(T("signs.noneFound")).font(AppFont.body).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 18)
                photoCard(img).padding(.top, 18)
            }
            UnderlineButton(title: T("signs.another")) { reset() }.padding(.top, 10)
        }
        .padding(.horizontal, 24)
    }

    private var headerTitle: String {
        if busy { return T("tab.signs") }
        if let r = result, r.found != "none", !r.signs.isEmpty { return T("signs.recognized") }
        return T("tab.signs")
    }

    @ViewBuilder private func recognized(_ s: SignResult.Sign, note: String, img: UIImage) -> some View {
        let base = s.number.split(separator: "-").first.map(String.init) ?? s.number
        HStack(alignment: .top, spacing: 20) {
            if SignView.drawn.contains(base) {
                SignView(number: s.number, size: 112)
            } else {
                Image(uiImage: img).resizable().scaledToFill().frame(width: 112, height: 112)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.small)).accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(T("signs.number", s.number.isEmpty ? "?" : s.number)).font(AppFont.small).foregroundStyle(Palette.muted)
                Text(s.name).font(AppFont.text(26, weight: .semibold, relativeTo: .title2)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("signs.recognition", T("certainty.\(level(s.certainty) - 1)")))
                    .font(AppFont.smallBold).foregroundStyle(level(s.certainty) == 3 ? Palette.ok : level(s.certainty) == 2 ? Palette.warn : Palette.bad)
            }
        }
        .padding(.top, 22)
        if level(s.certainty) == 1 {
            Text(T("signs.certainty.low")).font(AppFont.small).foregroundStyle(Palette.bad).padding(.top, 8)
        }
        Text(s.meaning).font(AppFont.text(18)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 20)
        photoCard(img).padding(.top, 18)
        Text(s.what_to_do).font(AppFont.body).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
        if !note.isEmpty {
            Text(note).font(AppFont.small).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
        }
        let qs = store.questions(sign: s.number)
        if !qs.isEmpty {
            LaneButton(title: T("signs.practice", qs.count)) { practice(s.number) }.padding(.top, 22)
        }
        Button { wrongSign = true } label: {
            Text(T("signs.wrong")).font(AppFont.bodyBold).underline().foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.plain)
        .padding(.top, 6)
        if wrongSign {
            Text(T("signs.wrongHint")).font(AppFont.small).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.small))
        }
    }

    /// Das eigene Foto in einer ruhigen Karte mit Erkennungsrahmen und Hinweis, dass es nicht gespeichert wird.
    private func photoCard(_ img: UIImage) -> some View {
        Image(uiImage: img).resizable().scaledToFill()
            .frame(height: 180).frame(maxWidth: .infinity).clipped()
            .overlay { CornerFrame().stroke(Palette.marker, lineWidth: 3).padding(28) }
            .overlay(alignment: .bottomLeading) {
                Text(T("signs.notStored")).font(AppFont.smallBold).foregroundStyle(Palette.ink)
                    .padding(.horizontal, 8).padding(.vertical, 5)
                    .background(Palette.bg.opacity(0.9), in: Capsule()).padding(12)
            }
            .clipShape(RoundedRectangle(cornerRadius: Radius.card))
            .accessibilityElement()
            .accessibilityLabel(T("signs.yourPhoto") + ", " + T("signs.notStored"))
    }

    private func level(_ c: String) -> Int { c == "high" ? 3 : c == "medium" ? 2 : 1 }

    private func reset() { photo = nil; result = nil; error = nil; wrongSign = false }

    /// Nur für automatische Bildschirmfotos (`-shotSign YES`): Ergebnis „Vorfahrt gewähren“ ohne Kamera und ohne Netz.
    private func showDemoIfRequested() {
        guard photo == nil, UserDefaults.standard.bool(forKey: "shotSign") else { return }
        let scene = ZStack {
            LinearGradient(colors: [Color(hex: 0x9FB4C7), Color(hex: 0xD8DEE4)], startPoint: .top, endPoint: .bottom)
            Rectangle().fill(Color(hex: 0x6B6F73)).frame(width: 10, height: 260).offset(y: 120)
            SignView(number: "205", size: 150).offset(y: -20)
        }
        .frame(width: 600, height: 400)
        let r = ImageRenderer(content: scene)
        r.scale = 2
        guard let img = r.uiImage else { return }
        photo = img
        result = SignResult(found: "sign", signs: [SignResult.Sign(
            number: "205", name: T("sign.205"), category: "priority",
            meaning: T("signs.demo.meaning"), what_to_do: T("signs.demo.todo"), certainty: "high")],
            country_hint: "DE", confidence: 0.94, note: "")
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
        photo = img; result = nil; error = nil; wrongSign = false; busy = true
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
