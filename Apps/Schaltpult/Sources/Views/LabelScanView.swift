import SwiftUI
import PhotoCore
import Vision

/// Typenschild fotografieren → „Prüfschein“ (Platz 1): Foto, Marke/Modell/Baujahr mit Sicherheitsstufe,
/// Urteil in Klartext (geht / unsicher / noch nicht / geht nicht) und die genaue Einstellung in wenigen Schritten.
struct LabelScanView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core

    var body: some View {
        if core.hasAIConsent || UserDefaults.standard.bool(forKey: "shotScan") { scan } else {
            LabelConsentView(service: core.config.aiService, privacy: core.config.legal.privacy,
                             onAgree: core.giveAIConsent) { nav.showLabelScan = false }
        }
    }

    private var scan: some View {
        ScanFlowView<Guide.LabelResult, LabelResultView>(
            config: AppRecipe.labelScan,
            countsAsScan: { $0.found != "other" },
            onClose: { nav.showLabelScan = false }
        ) { scan in
            LabelResultView(image: scan.images.first, result: scan.output, isDemo: scan.isDemo,
                            onRetake: scan.retake, onDone: scan.close)
        }
    }
}

/// Vor dem ersten Foto: was gesendet wird, an wen, was hier bleibt. Drei Zeilen, ein Knopf.
struct LabelConsentView: View {
    let service: AIService
    let privacy: URL
    let onAgree: () -> Void
    let onDecline: () -> Void
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Button(action: onDecline) {
                    Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.ink)
                        .frame(width: 44, height: 44, alignment: .leading).contentShape(Rectangle())
                }
                .accessibilityLabel(T("plus.close"))
                PageTitle(text: T("ai.title")).padding(.top, 8).padding(.bottom, 16)
                row(T("ai.1"))
                row(T("ai.2", service.name))
                row(T("ai.3"), last: true)
                VStack(alignment: .leading, spacing: 0) {
                    link(T("ai.privacy", service.name)) { openURL(service.privacy) }
                    link(T("ai.privacy", "Zapuno")) { openURL(privacy) }
                }
                .padding(.top, 12)
                if size.isAccessibilitySize { agree.padding(.top, 16) }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .safeAreaInset(edge: .bottom) {
            if !size.isAccessibilitySize { agree.padding(.horizontal, 16).padding(.vertical, 8).background(Palette.bg) }
        }
        .stellwerkBackground()
    }

    private var agree: some View { SignalButton(title: T("ai.agree"), action: onAgree) }

    private func row(_ text: String, last: Bool = false) -> some View {
        Text(text).font(StyleFont.text(17)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 16)
            .overlay(alignment: .bottom) { if !last { Rectangle().fill(Palette.line).frame(height: 1) } }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(StyleFont.text(15)).foregroundStyle(Palette.accent).multilineTextAlignment(.leading)
                .frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Das fotografierte Schild über die volle Breite; die gelesene Modellnummer ist darin grün umrandet.
struct LabelPhoto: View {
    let image: UIImage
    let model: String
    @State private var box: CGRect?
    private let height: CGFloat = 160

    var body: some View {
        GeometryReader { geo in
            let place = Self.place(image: image.size, in: geo.size, focus: box)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image).resizable().frame(width: place.width, height: place.height)
                if let box {
                    RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Palette.accent, lineWidth: 3)
                        .frame(width: box.width * place.width + 12, height: box.height * place.height + 10)
                        .offset(x: box.minX * place.width - 6, y: box.minY * place.height - 5)
                }
            }
            .offset(x: place.minX, y: place.minY)
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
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

struct LabelResultView: View {
    let image: UIImage?
    let result: Guide.LabelResult
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: () -> Void
    @Environment(AppNav.self) private var nav

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if isDemo { Text(T("label.demo")).font(StyleFont.text(15)).foregroundStyle(Palette.accent) }
                if let image { LabelPhoto(image: image, model: result.model) }
                verdict
                VStack(spacing: 0) {
                    fact(T("label.model"), [result.tvBrand?.name ?? (result.brand == "unknown" ? "" : result.brand.capitalized), result.model]
                        .filter { !$0.isEmpty }.joined(separator: " "))
                    fact(T("label.year"), result.year > 0 ? String(result.year) : "")
                    fact(T("label.confidence"), T(Guide.confidenceKey(result.confidence)))
                }
                if !result.reasons.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        FieldTitle(text: T("label.why"))
                        ForEach(result.reasons, id: \.self) { Text($0).font(StyleFont.text(15)).foregroundStyle(Palette.ink) }
                    }
                    .padding(.top, 4)
                }
                if let b = result.tvBrand, b.supported, result.verdict != .no {
                    VStack(alignment: .leading, spacing: 10) {
                        FieldTitle(text: T("label.steps"))
                        ForEach(Array(Guide.steps(for: b).enumerated()), id: \.offset) { i, key in
                            Text("\(i + 1). " + T(key)).font(StyleFont.text(15)).foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.top, 4)
                    SignalButton(title: T("label.find"), symbol: "wifi") { nav.expectedBrand = b; nav.addDevice = true; onDone(); nav.tab = .devices }
                }
                if result.retake != "none" {
                    SignalButton(title: retakeTitle, symbol: "camera", filled: false, action: onRetake)
                }
                Button(T("common.done"), action: onDone).font(StyleFont.label(15)).foregroundStyle(Palette.sub)
                    .frame(maxWidth: .infinity)
            }
            .padding(16)
        }
        .stellwerkBackground()
    }

    /// Das Urteil in einem Wort, groß.
    private var verdict: some View {
        let v: (key: String, color: Color) = switch result.verdict {
        case .yes: ("label.verdict.yes", Palette.ok)
        case .unsure: ("label.verdict.unsure", Palette.caution)
        case .notYet: ("label.verdict.notYet", Palette.caution)
        case .no: ("label.verdict.no", Palette.warn)
        }
        return Text(T(v.key)).font(StyleFont.label(40)).foregroundStyle(v.color)
            .lineLimit(1).minimumScaleFactor(0.5)
            .accessibilityAddTraits(.isHeader)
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

    private func fact(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(label).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
            Spacer()
            Text(value.isEmpty ? T("label.unknown") : value).font(StyleFont.text(17, bold: true)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }
}
