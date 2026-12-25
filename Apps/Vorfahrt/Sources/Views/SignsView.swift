import SwiftUI
import UIKit
import AVFoundation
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

    /// Nur ein wirklich erkanntes Schild verbraucht ein Gratis-Foto.
    var countsAsScan: Bool { found != "none" && !signs.isEmpty }
}

/// Schilder: oben die Schild-Kamera (Foto → Name, Bedeutung, Sicherheit, passende Fragen), darunter die Übersicht der
/// wichtigsten Zeichen nach Gruppen; Antippen zeigt das Zeichen groß mit Bedeutung.
struct SignsView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.openURL) private var openURL
    @AppStorage(ContentLang.key) private var content = ""
    @State private var picker: PickerSource?
    @State private var wanted: PickerSource = .camera
    @State private var notice: Notice?
    @State private var photo: UIImage?
    @State private var result: SignResult?
    @State private var busy = false
    @State private var error: String?
    @State private var wrongSign = false
    @State private var group: SignInfo.Group?
    @State private var detail: SignInfo?

    enum PickerSource: Int, Identifiable {
        case camera, library
        var id: Int { rawValue }
    }

    private var catalog: [SignInfo] { SignCatalog.load(language: ContentLang.resolve(choice: content, app: AppLang.current)) }

    var body: some View {
        let all = catalog
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let photo {
                    resultBlock(photo)
                } else {
                    ScreenTitle(text: T("tab.signs"))
                    Text(T("signs.intro")).font(AppFont.body).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                    LaneButton(title: T("signs.photo"), systemImage: "camera") { startPhoto(.camera) }.padding(.top, 20)
                    HStack(alignment: .center, spacing: 12) {
                        UnderlineButton(title: T("signs.library")) { startPhoto(.library) }
                        Spacer(minLength: 0)
                        if !core.purchases.hasAccess {
                            Text(T("signs.freeLeft", core.gate.freeScansLeft, FreeLimits.signPhotos))
                                .font(AppFont.small).foregroundStyle(Palette.muted).multilineTextAlignment(.trailing)
                        }
                    }
                    .padding(.top, 6)
                }
                Text(T("signs.gallery")).font(AppFont.section).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader).padding(.top, 28)
                Text(T("signs.gallery.note", all.count)).font(AppFont.small).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
                groups.padding(.top, 14)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: typeSize.isAccessibilitySize ? 260 : 140), spacing: 16, alignment: .top)], alignment: .leading, spacing: 30) {
                    ForEach(all.filter { group == nil || $0.group == group }) { s in tile(s) }
                }
                .padding(.top, 20)
            }
            .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 32)
        }
        .shotScroll()
        .onAppear { showDemoIfRequested() }
        .sheet(item: $picker) { source in
            ImagePicker(source: source == .camera ? .camera : .photoLibrary) { img in
                picker = nil
                if let img { analyze(img) }
            }
            .ignoresSafeArea()
        }
        .sheet(item: $detail) { s in
            SignDetail(info: s, count: store.questions(sign: s.number).count) {
                detail = nil
                Task { try? await Task.sleep(nanoseconds: 450_000_000); practice(s.number) }
            }
        }
        .notice($notice)
    }

    /// Vor dem ersten Foto: wohin es geht und was damit passiert.
    private func askConsent() {
        notice = Notice(title: T("consent.title"), text: T("consent.text", core.config.aiService.name, core.config.aiService.name),
                        actions: [.init(title: T("consent.yes")) { core.giveAIConsent(); openPicker() }])
    }

    private func showDenied() {
        notice = Notice(title: T("signs.camera.denied.title"), text: T("signs.camera.denied"), actions: [
            .init(title: T("common.openSettings")) { if let u = URL(string: UIApplication.openSettingsURLString) { openURL(u) } },
            .init(title: T("signs.library"), weight: .plain) { picker = .library }
        ])
    }

    // MARK: Übersicht

    private var groups: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(T("signs.group.all"), on: group == nil) { group = nil }
                ForEach(SignInfo.Group.allCases, id: \.self) { g in
                    chip(T("signs.group.\(g.rawValue)"), on: group == g) { group = g }
                }
            }
            .padding(.horizontal, 24).padding(.vertical, 1)
        }
        .padding(.horizontal, -24)
    }

    private func chip(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(AppFont.body).foregroundStyle(on ? Palette.onAccent : Palette.ink)
                .padding(.horizontal, 16).frame(minHeight: 44)
                .background(on ? Palette.accent : Palette.card, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func tile(_ s: SignInfo) -> some View {
        Button { detail = s } label: {
            VStack(spacing: 10) {
                SignView(number: s.number, size: 96)
                // Zwei breite Spalten: Die Namen passen ohne Trennung. Nur bei sehr großer Schrift helfen Trennstellen.
                Text(typeSize.isAccessibilitySize ? SignCatalog.hyphenated(s.name) : s.name).font(AppFont.small).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .top).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(s.name)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Ergebnis

    /// Kopf „Schild erkannt“, das Zeichen neben Nummer, Name und Sicherheit, darunter Bedeutung, was zu tun ist, das eigene Foto
    /// (wird nicht gespeichert), „passende Fragen üben“ und „Falsches Schild erkannt?“.
    @ViewBuilder private func resultBlock(_ img: UIImage) -> some View {
        ScreenTitle(text: headerTitle)
        if busy {
            HStack(spacing: 10) { ProgressView().tint(Palette.accent); Text(T("signs.reading")).font(AppFont.body).foregroundStyle(Palette.ink) }
                .padding(.top, 18)
            photoCard(img).padding(.top, 18)
        } else if let error {
            Text(error).font(AppFont.text(18)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 14)
            photoCard(img).padding(.top, 18)
            LaneButton(title: T("common.retry"), systemImage: "arrow.clockwise") { analyze(img) }.padding(.top, 20)
        } else if let r = result, let s = r.signs.first, r.found != "none" {
            recognized(s, note: r.note, img: img)
        } else if result != nil {
            Text(T("signs.noneFound")).font(AppFont.text(18)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 14)
            photoCard(img).padding(.top, 18)
            LaneButton(title: T("signs.rescan"), systemImage: "camera") { startPhoto(.camera) }.padding(.top, 20)
        }
        if !busy {
            HStack(spacing: 24) {
                UnderlineButton(title: T("signs.another")) { reset(); startPhoto(.camera) }
                UnderlineButton(title: T("common.close")) { reset() }
            }
            .padding(.top, 8)
        }
    }

    private var headerTitle: String {
        if !busy, let r = result, r.found != "none", !r.signs.isEmpty { return T("signs.recognized") }
        return T("tab.signs")
    }

    @ViewBuilder private func recognized(_ s: SignResult.Sign, note: String, img: UIImage) -> some View {
        let sure = level(s.certainty)
        HStack(alignment: .top, spacing: 20) {
            if SignView.drawn.contains(SignCatalog.base(s.number)) {
                SignView(number: s.number, size: 104)
            } else {
                Image(uiImage: img).resizable().scaledToFill().frame(width: 104, height: 104)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.small)).accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 4) {
                if !s.number.isEmpty { Text(T("signs.number", s.number)).font(AppFont.small).foregroundStyle(Palette.muted) }
                Text(s.name).font(AppFont.head(24, relativeTo: .title2)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("signs.recognition", T("certainty.\(sure - 1)")))
                    .font(AppFont.smallBold).foregroundStyle(sure == 3 ? Palette.ok : sure == 2 ? Palette.warn : Palette.bad)
            }
        }
        .padding(.top, 20)
        if sure == 1 {
            Text(T("signs.certainty.low")).font(AppFont.small).foregroundStyle(Palette.bad)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
        }
        Text(s.meaning).font(AppFont.text(18)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 20)
        Text(s.what_to_do).font(AppFont.body).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
        if !note.isEmpty {
            Text(note).font(AppFont.small).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
        }
        let count = store.questions(sign: s.number).count
        if count > 0 { LaneButton(title: T("signs.practice", count)) { practice(s.number) }.padding(.top, 20) }
        photoCard(img).padding(.top, 20)
        UnderlineButton(title: T("signs.wrong")) { wrongSign = true }.padding(.top, 8)
        if wrongSign {
            Text(T("signs.wrongHint")).font(AppFont.body).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.small))
        }
    }

    /// Das eigene Foto in einer ruhigen Karte mit Erkennungsrahmen und Hinweis, dass es nicht gespeichert wird.
    private func photoCard(_ img: UIImage) -> some View {
        Image(uiImage: img).resizable().scaledToFill()
            .frame(minWidth: 0, maxWidth: .infinity).frame(height: 180).clipped()
            .overlay { CornerFrame().stroke(Palette.marker, lineWidth: 3).padding(28) }
            .overlay(alignment: .bottomLeading) {
                Text(T("signs.notStored")).font(AppFont.smallBold).foregroundStyle(Palette.ink)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(Palette.bg.opacity(0.9), in: Capsule()).padding(12)
            }
            .clipShape(RoundedRectangle(cornerRadius: Radius.card))
            .accessibilityElement()
            .accessibilityLabel(T("signs.yourPhoto") + ", " + T("signs.notStored"))
    }

    private func level(_ c: String) -> Int { c == "high" ? 3 : c == "medium" ? 2 : 1 }

    private func reset() { photo = nil; result = nil; error = nil; wrongSign = false }

    /// Nur für automatische Bildschirmfotos: `-shotSign YES` = Ergebnis „Vorfahrt gewähren“ ohne Kamera und ohne Netz,
    /// `-shotSignError YES` = kein Netz, `-shotAlert consent|denied` = Hinweise, `-shotDetail 306` = ein Schild groß.
    private func showDemoIfRequested() {
        switch UserDefaults.standard.string(forKey: "shotAlert") {
        case "consent": askConsent()
        case "denied": showDenied()
        default: break
        }
        if let n = UserDefaults.standard.string(forKey: "shotDetail") { detail = catalog.first { $0.number == n } }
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
        if UserDefaults.standard.bool(forKey: "shotSignError") { error = AnalysisError.offline.errorDescription; return }
        result = SignResult(found: "sign", signs: [SignResult.Sign(
            number: "205", name: T("sign.205"), category: "priority",
            meaning: T("signs.demo.meaning"), what_to_do: T("signs.demo.todo"), certainty: "high")],
            country_hint: "DE", confidence: 0.94, note: "")
    }

    // MARK: Ablauf

    private func practice(_ n: String) {
        nav.practice(store.questions(sign: n), kind: .sign(n), store: store)
    }

    private func startPhoto(_ source: PickerSource) {
        guard core.gate.canScan else { nav.paywall = true; return }
        wanted = source
        if core.hasAIConsent { openPicker() } else { askConsent() }
    }

    /// Kamera nur mit Erlaubnis öffnen (sonst zeigt iOS nur Schwarz). Ohne Kamera (Simulator) die Fotos.
    private func openPicker() {
        guard wanted == .camera, UIImagePickerController.isSourceTypeAvailable(.camera) else { picker = .library; return }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: picker = .camera
        case .notDetermined:
            Task { if await AVCaptureDevice.requestAccess(for: .video) { picker = .camera } else { showDenied() } }
        default: showDenied()
        }
    }

    private func analyze(_ img: UIImage) {
        photo = img; result = nil; error = nil; wrongSign = false; busy = true
        Task {
            defer { busy = false }
            guard let jpeg = img.downscaled(maxSide: 1280).jpegData(compressionQuality: 0.75) else { error = T("signs.error"); return }
            do {
                // Der Kern meldet dem Dienst die iPhone-Sprache; die in der App gewählte Sprache geht darum extra mit.
                let answer = try await core.analysis.analyzeDetailed(SignResult.self, imagesJPEG: [jpeg],
                                                                     context: ["answer_language": AppLang.current])
                result = answer.output
                if answer.output.countsAsScan, !answer.fromCache { core.gate.recordSuccessfulScan() }
            } catch {
                self.error = (error as? LocalizedError)?.errorDescription ?? T("signs.error")
            }
        }
    }
}

/// Ein Zeichen groß mit Name, Bedeutung und passenden Fragen.
struct SignDetail: View {
    let info: SignInfo
    let count: Int
    let onPractice: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SignView(number: info.number, size: 150).frame(maxWidth: .infinity).padding(.top, 36)
                Text(T("signs.number", info.number)).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 28)
                Text(info.name).font(AppFont.head(26)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
                Text(info.meaning).font(AppFont.text(18)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
                if count > 0 { LaneButton(title: T("signs.practice", count), action: onPractice).padding(.top, 28) }
                UnderlineButton(title: T("common.close")) { dismiss() }.padding(.top, 8)
            }
            .padding(.horizontal, 24).padding(.bottom, 24)
        }
        .asphalt()
        .presentationDetents([.fraction(0.72), .large])
        .presentationDragIndicator(.visible)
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

/// Kamera oder Fotos.
struct ImagePicker: UIViewControllerRepresentable {
    let source: UIImagePickerController.SourceType
    let onPick: (UIImage?) -> Void
    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let c = UIImagePickerController()
        c.sourceType = UIImagePickerController.isSourceTypeAvailable(source) ? source : .photoLibrary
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
