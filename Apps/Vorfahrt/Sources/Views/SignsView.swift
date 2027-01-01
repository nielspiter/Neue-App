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

    /// Alles außer dem Hauptschild; hängen mehrere Schilder am Mast, zeigt die Seite jedes.
    var others: [Sign] { found == "none" ? [] : Array(signs.dropFirst()) }

    /// Nur ein wirklich erkanntes Schild verbraucht ein Gratis-Foto.
    var countsAsScan: Bool { found != "none" && !signs.isEmpty }
}

/// Nur die Antwort zum gerade gezeigten Foto zählt: Schließen oder ein neues Foto macht die laufende Auswertung ungültig.
struct PhotoRun: Equatable {
    private var current = 0
    mutating func begin() -> Int { current += 1; return current }
    mutating func cancel() { current += 1 }
    func isCurrent(_ run: Int) -> Bool { run == current }
}

/// Schilder: oben die Schild-Kamera, darunter die wichtigsten Zeichen nach Gruppen; Antippen zeigt das Zeichen groß mit Bedeutung.
/// Nach dem Foto füllt das Ergebnis die ganze Seite: eigenes Foto randlos, Name, Bedeutung, passende Fragen.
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
    @State private var photoRun = PhotoRun()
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
        Group {
            if let photo { resultPage(photo) } else { gallery }
        }
        .onAppear { showDemoIfRequested() }
        .sheet(item: $picker) { source in
            ImagePicker(source: source == .camera ? .camera : .photoLibrary, onFail: {
                picker = nil
                // Erst wenn die Auswahl zu ist: Zwei Blätter gleichzeitig zeigt iOS nicht.
                Task {
                    try? await Task.sleep(nanoseconds: 450_000_000)
                    notice = Notice(title: T("signs.yourPhoto"), text: T("signs.photoFailed"), cancel: T("common.close"))
                }
            }) { img in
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
        .onChange(of: photo == nil) { _, closed in nav.fullPage = !closed }
        .onDisappear { nav.fullPage = false }
    }

    private var gallery: some View {
        let all = catalog
        let shown = all.filter { group == nil || $0.group == group }
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenTitle(text: T("tab.signs"))
                LaneButton(title: T("signs.photo"), systemImage: "camera") { startPhoto(.camera) }.padding(.top, 14)
                let layout = typeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
                layout {
                    UnderlineButton(title: T("signs.library")) { startPhoto(.library) }
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                    if !core.purchases.hasAccess {
                        Text(T("signs.freeLeft", core.gate.freeScansLeft, FreeLimits.signPhotos))
                            .font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 2)
                groups.padding(.top, 8)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .top), count: columns), alignment: .leading, spacing: 16) {
                    ForEach(shown) { s in tile(s) }
                }
                .padding(.top, 18)
                Text(group == nil ? T("signs.gallery.note", all.count) : T("signs.gallery.some", shown.count, all.count)).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
            }
            .padding(.horizontal, 24).padding(.top, ScreenTitle.top).padding(.bottom, 32)
        }
        .shotScroll()
    }

    /// Drei Spalten; bei großer Schrift zwei, bei sehr großer eine, damit kein Name zerbricht.
    private var columns: Int { typeSize.isAccessibilitySize ? 1 : typeSize > .xLarge ? 2 : 3 }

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
                SignView(number: s.number, size: 76)
                // Drei schmale Spalten: Lange Wörter bekommen Trennstellen.
                Text(SignCatalog.hyphenated(s.name)).font(AppFont.small).foregroundStyle(Palette.ink)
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

    private static let photoHeight: CGFloat = 400

    /// Foto randlos bis unter die Uhr, darunter Name, Bedeutung und was zu tun ist. Unten fest der passende nächste Schritt.
    private func resultPage(_ img: UIImage) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    photoHead(img)
                    VStack(alignment: .leading, spacing: 0) {
                        if busy {
                            HStack(spacing: 10) { ProgressView().tint(Palette.accent); Text(T("signs.reading")).font(AppFont.text(17)).foregroundStyle(Palette.ink) }
                        } else if let error {
                            message(error)
                        } else if let r = result, let s = r.signs.first, r.found != "none" {
                            recognized(s, note: r.note)
                            others(r.others)
                        } else if result != nil {
                            message(T("signs.noneFound"))
                        }
                    }
                    .padding(.horizontal, 24).padding(.top, 22).padding(.bottom, 40)
                }
            }
            .ignoresSafeArea(edges: .top)
            .shotScroll()
            if !busy { resultFooter(img) }
        }
        .overlay(alignment: .topLeading) { RoundClose { reset() }.padding(.leading, 20).padding(.top, 4) }
    }

    private func message(_ text: String) -> some View {
        Text(text).font(AppFont.text(17)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
    }

    /// Das eigene Foto mit Rahmen in der Mitte, wie im Sucher (die Antwort nennt keine Lage).
    private func photoHead(_ img: UIImage) -> some View {
        Color.clear.frame(height: Self.photoHeight).frame(maxWidth: .infinity)
            .overlay { Image(uiImage: img).resizable().scaledToFill() }
            .clipped()
            .overlay {
                CornerFrame().stroke(.white, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                    .frame(width: 212, height: 200).offset(y: -35)
            }
            .accessibilityElement()
            .accessibilityLabel(T("signs.yourPhoto") + ", " + T("signs.notStored"))
    }

    @ViewBuilder private func resultFooter(_ img: UIImage) -> some View {
        let sign = error == nil && result?.found != "none" ? result?.signs.first : nil
        let count = sign.map { store.questions(sign: $0.number).count } ?? 0
        VStack(spacing: 12) {
            Text(T("signs.notStored")).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            if error != nil {
                LaneButton(title: T("common.retry"), systemImage: "arrow.clockwise") { analyze(img) }
            } else if let sign, count > 0 {
                LaneButton(title: T("signs.practice", count)) { practice(sign.number) }
            } else {
                LaneButton(title: T(sign == nil ? "signs.rescan" : "signs.another"), systemImage: "camera") { reset(); startPhoto(.camera) }
            }
        }
        .padding(.horizontal, 24).padding(.vertical, 10)
        .fixedFooter()
    }

    @ViewBuilder private func recognized(_ s: SignResult.Sign, note: String) -> some View {
        let sure = level(s.certainty)
        let certainty = T("signs.recognition", T("certainty.\(sure - 1)"))
        Text(s.number.isEmpty ? certainty : T("signs.number", s.number) + ", " + certainty)
            .font(AppFont.body).foregroundStyle(Palette.muted)
        Text(SignCatalog.hyphenated(s.name)).font(AppFont.pageTitle).tracking(-0.6).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2).accessibilityLabel(s.name)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 2)
        if sure == 1 {
            Text(T("signs.certainty.low")).font(AppFont.body).foregroundStyle(Palette.warn)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
        }
        Text(s.meaning).font(AppFont.text(17)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
        Text(s.what_to_do).font(AppFont.body).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
        if !note.isEmpty {
            Text(note).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
        }
        UnderlineButton(title: T("signs.wrong")) { withAnimation(.easeOut(duration: 0.2)) { wrongSign.toggle() } }.padding(.top, 6)
        if wrongSign {
            Text(T("signs.wrongHint")).font(AppFont.body).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            UnderlineButton(title: T("signs.another")) { reset(); startPhoto(.camera) }
        }
    }

    /// Weitere Schilder auf demselben Foto, darunter gelistet.
    @ViewBuilder private func others(_ list: [SignResult.Sign]) -> some View {
        if !list.isEmpty {
            Text(T("signs.more")).font(AppFont.section).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 24).padding(.bottom, 4)
            ForEach(Array(list.enumerated()), id: \.offset) { _, s in
                VStack(alignment: .leading, spacing: 4) {
                    Text(SignCatalog.hyphenated(s.name)).font(AppFont.text(17, weight: .semibold)).foregroundStyle(Palette.ink).accessibilityLabel(s.name)
                    if !s.number.isEmpty { Text(T("signs.number", s.number)).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted) }
                    if level(s.certainty) == 1 { Text(T("signs.certainty.low")).font(AppFont.body).foregroundStyle(Palette.warn) }
                    Text(s.meaning).font(AppFont.body).foregroundStyle(Palette.ink)
                    Text(s.what_to_do).font(AppFont.body).foregroundStyle(Palette.muted)
                }
                .fixedSize(horizontal: false, vertical: true).padding(.vertical, 12)
                StopLine()
            }
        }
    }

    private func level(_ c: String) -> Int { c == "high" ? 3 : c == "medium" ? 2 : 1 }

    private func reset() { photoRun.cancel(); busy = false; photo = nil; result = nil; error = nil; wrongSign = false }

    /// Nur für automatische Bildschirmfotos: `-shotGroup priority` = Gruppe gewählt,
    /// `-shotSign YES` = Ergebnis „Vorfahrt gewähren“ mit gerechnetem Beispielfoto, ohne Kamera und ohne Netz,
    /// `-shotSignError YES` = kein Netz, `-shotAlert consent|denied` = Hinweise, `-shotDetail 306` = ein Schild groß.
    private func showDemoIfRequested() {
        switch UserDefaults.standard.string(forKey: "shotAlert") {
        case "consent": askConsent()
        case "denied": showDenied()
        default: break
        }
        if let g = UserDefaults.standard.string(forKey: "shotGroup") { group = SignInfo.Group(rawValue: g) }
        if let n = UserDefaults.standard.string(forKey: "shotDetail") { detail = catalog.first { $0.number == n } }
        guard photo == nil, UserDefaults.standard.bool(forKey: "shotSign"), let img = UIImage(named: "BeispielSchild") else { return }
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
        let run = photoRun.begin()
        Task {
            defer { if photoRun.isCurrent(run) { busy = false } }
            guard let jpeg = img.downscaled(maxSide: 1280).jpegData(compressionQuality: 0.75) else { error = T("signs.error"); return }
            do {
                // Der Kern meldet dem Dienst die iPhone-Sprache; die in der App gewählte Sprache geht darum extra mit.
                let answer = try await core.analysis.analyzeDetailed(SignResult.self, imagesJPEG: [jpeg],
                                                                     context: ["answer_language": AppLang.current])
                // Inzwischen geschlossen oder neu fotografiert: Diese Antwort gehört nicht mehr hierher und kostet kein Gratis-Foto.
                guard photoRun.isCurrent(run) else { return }
                result = answer.output
                if answer.output.countsAsScan, !answer.fromCache { core.gate.recordSuccessfulScan() }
            } catch {
                guard photoRun.isCurrent(run) else { return }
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
    /// Gewählt, aber nicht lesbar.
    let onFail: () -> Void
    /// `nil`: abgebrochen.
    let onPick: (UIImage?) -> Void
    func makeCoordinator() -> Coordinator { Coordinator(onFail: onFail, onPick: onPick) }
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let c = UIImagePickerController()
        c.sourceType = UIImagePickerController.isSourceTypeAvailable(source) ? source : .photoLibrary
        c.delegate = context.coordinator
        return c
    }
    func updateUIViewController(_ vc: UIImagePickerController, context: Context) {}
    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onFail: () -> Void
        let onPick: (UIImage?) -> Void
        init(onFail: @escaping () -> Void, onPick: @escaping (UIImage?) -> Void) {
            self.onFail = onFail
            self.onPick = onPick
        }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { onPick(image) } else { onFail() }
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
