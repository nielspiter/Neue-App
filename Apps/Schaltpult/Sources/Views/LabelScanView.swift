import SwiftUI
import PhotoCore

/// Typenschild fotografieren → „Prüfschein“ (Platz 1): Foto, Marke/Modell/Baujahr mit Sicherheitsstufe,
/// Urteils-Stempel (geht / unsicher / noch nicht / geht nicht) und die genaue Einstellung in wenigen Schritten.
struct LabelScanView: View {
    @Environment(AppNav.self) private var nav

    var body: some View {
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
                PageTitle(text: T("label.result.title"))
                if isDemo { Text(T("label.demo")).font(StyleFont.text(13)).foregroundStyle(Palette.accent) }
                if let image {
                    Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 200)
                        .overlay(Rectangle().stroke(Palette.hair, lineWidth: 1))
                        .accessibilityHidden(true)
                }
                stamp
                Panel {
                    fact(T("label.brand"), result.tvBrand?.name ?? (result.brand == "unknown" ? T("label.unknown") : result.brand.capitalized))
                    fact(T("label.model"), result.model.isEmpty ? T("label.unknown") : result.model)
                    fact(T("label.year"), result.year > 0 ? String(result.year) : T("label.unknown"))
                    fact(T("label.confidence"), T(Guide.confidenceKey(result.confidence)))
                }
                if !result.reasons.isEmpty {
                    Panel {
                        FieldTitle(text: T("label.why"))
                        ForEach(result.reasons, id: \.self) { Text("· " + $0).font(StyleFont.text(14)).foregroundStyle(Palette.sub) }
                    }
                }
                if let b = result.tvBrand, b.supported, result.verdict != .no {
                    Panel {
                        FieldTitle(text: T("label.steps"))
                        ForEach(Array(Guide.steps(for: b).enumerated()), id: \.offset) { i, key in
                            Text("\(i + 1). " + T(key)).font(StyleFont.text(15)).foregroundStyle(Palette.ink)
                        }
                    }
                    SignalButton(title: T("label.find"), symbol: "wifi") { nav.expectedBrand = b; onDone(); nav.tab = .devices }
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

    /// Urteils-Stempel: groß, eckig, gedreht wie ein Prüfstempel.
    private var stamp: some View {
        let pair: (key: String, color: Color) = switch result.verdict {
        case .yes: ("label.verdict.yes", Palette.ok)
        case .unsure: ("label.verdict.unsure", Palette.accent)
        case .notYet: ("label.verdict.notYet", Palette.accent)
        case .no: ("label.verdict.no", Palette.warn)
        }
        let key = pair.key, color = pair.color
        return Text(T(key))
            .font(StyleFont.label(24))
            .textCase(.uppercase)
            .foregroundStyle(color)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .overlay(Rectangle().stroke(color, lineWidth: 3))
            .rotationEffect(.degrees(-3))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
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
        HStack {
            Text(label).font(StyleFont.label(13)).textCase(.uppercase).foregroundStyle(Palette.sub)
            Spacer()
            Text(value).font(StyleFont.number(16)).foregroundStyle(Palette.ink)
        }
        .accessibilityElement(children: .combine)
    }
}
