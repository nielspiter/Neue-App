import SwiftUI
import PhotoCore
import Vision

/// Typenschild fotografieren: Zustimmung, Kamera (Kern), Ergebnis in einem Wort mit dem nächsten Schritt.
struct LabelScanView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var size
    /// Einmal in der Kamera: Das Ergebnis der letzten Gratis-Prüfung bleibt stehen, statt der Bezahlseite zu weichen.
    @State private var isInside = false

    var body: some View {
        if !core.hasAIConsent && !["shotScan", "shotCameraPreview"].contains(where: UserDefaults.standard.bool(forKey:)) {
            LabelConsentView(service: core.config.aiService, privacy: core.config.legal.privacy,
                             onAgree: core.giveAIConsent) { nav.close(.label) }
        } else if !isInside && !core.gate.canScan {
            // Gratis-Prüfungen verbraucht: dieselbe Bezahlseite wie überall. Nach dem Kauf geht es hier mit der Kamera weiter.
            FullView { nav.close(.label) }
        } else {
            scan.onAppear { isInside = true }
        }
    }

    private var scan: some View {
        ScanFlowView<Guide.LabelResult, LabelResultView>(
            config: AppRecipe.labelScan,
            countsAsScan: { $0.found != "other" },
            onClose: { nav.close(.label) }
        ) { scan in
            LabelResultView(image: scan.images.first, result: scan.output, isDemo: scan.isDemo,
                            onRetake: { if core.gate.canScan { scan.retake() } else { nav.open(.full) } }, onDone: scan.close, size: size)
        }
        // Titel und Satz liegen über dem Kamerabild: Noch größer verdeckten sie das Schild. Das Ergebnis behält die volle Größe.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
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

/// Ergebnis: ein Wort als Urteil, das Gerät, ein nächster Schritt. Gründe und Einstellungen klappen auf.
struct LabelResultView: View {
    let image: UIImage?
    let result: Guide.LabelResult
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: () -> Void
    /// Schriftgröße des iPhones; die Kamera davor ist begrenzt.
    let size: DynamicTypeSize
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(Connector.self) private var connector
    @State private var showsWhy = ShotArgs.has("open")
    @State private var showsSteps = false

    /// Marke, nach der sich zu suchen lohnt.
    private var brand: TVBrand? { result.verdict == .yes || result.verdict == .unsure ? result.tvBrand : nil }
    private var steps: [String] { result.verdict == .no ? [] : result.tvBrand.map(Guide.steps) ?? [] }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let image { LabelPhoto(image: image, model: result.model).padding(.bottom, 24) }
                    if isDemo { Text(T("label.demo")).font(StyleFont.text(15)).foregroundStyle(Palette.sub).padding(.bottom, 12) }
                    verdict
                    Text(device).font(StyleFont.text(20, .semibold)).foregroundStyle(Palette.ink).padding(.top, 10)
                    if brand != nil { Text(T("label.ready")).font(StyleFont.text(17)).foregroundStyle(Palette.ink).padding(.top, 10) }
                    VStack(alignment: .leading, spacing: 0) { folds }.padding(.top, 20)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, SoftBottom.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .softBottom()
            VStack(spacing: 4) {
                if let brand {
                    MainButton(title: T("label.find")) { search(brand) }
                    if result.retake != "none" { TextButton(title: retakeTitle, action: onRetake) }
                } else {
                    MainButton(title: retakeTitle, action: onRetake)
                }
                TextButton(title: T("common.done"), action: onDone)
            }
            .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 12)
        }
        .pageBackground()
        .environment(\.dynamicTypeSize, size)
    }

    /// „LG OLED65C36LC · 2023“; was nicht zu lesen war, steht auch so da.
    private var device: String {
        let name = result.tvBrand?.name ?? (result.brand == "unknown" ? "" : result.brand.capitalized)
        let full = [name, result.model].filter { !$0.isEmpty }.joined(separator: " ")
        return dotted([full.isEmpty ? T("label.unknown") : full, result.year > 0 ? String(result.year) : ""], large: size.isAccessibilitySize)
    }

    /// Das Urteil in einem Wort, immer in Textfarbe; Haken, Kreis oder Kreuz sagt dasselbe.
    private var verdict: some View {
        let v: (key: String, symbol: String, color: Color) = switch result.verdict {
        case .yes: ("label.verdict.yes", "checkmark", Palette.blue)
        case .unsure: ("label.verdict.unsure", "circle", Palette.rim)
        case .notYet: ("label.verdict.notYet", "circle", Palette.rim)
        case .no: ("label.verdict.no", "xmark", Palette.bad)
        }
        return HStack(alignment: .firstTextBaseline, spacing: 14) {
            Image(systemName: v.symbol).font(.system(size: 28, weight: .bold)).foregroundStyle(v.color).accessibilityHidden(true)
            Text(T(v.key)).font(StyleFont.title(34)).foregroundStyle(Palette.ink)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private var folds: some View {
        Rectangle().fill(Palette.line).frame(height: 1)
        if !result.reasons.isEmpty {
            FoldRow(title: T("label.why"), value: T(Guide.confidenceKey(result.confidence)), isOpen: $showsWhy) {
                ForEach(result.reasons, id: \.self) { Text($0) }
            }
        }
        if !steps.isEmpty {
            FoldRow(title: T("label.setup"), value: nil, isOpen: $showsSteps) {
                ForEach(Array(steps.enumerated()), id: \.offset) { i, key in Text("\(i + 1). " + T(key)) }
            }
        }
    }

    private func search(_ brand: TVBrand) {
        nav.expectedBrand = brand
        onDone()
        if store.devices.isEmpty { nav.home() } else { nav.path = [.devices, .search] }
        connector.search()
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
