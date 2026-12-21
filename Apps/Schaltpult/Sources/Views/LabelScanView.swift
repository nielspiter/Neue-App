import SwiftUI
import PhotoCore

/// Typenschild fotografieren → „Prüfschein“ (Platz 1): Foto, Marke/Modell/Baujahr mit Sicherheitsstufe,
/// Urteil in Klartext (geht / unsicher / noch nicht / geht nicht) und die genaue Einstellung in wenigen Schritten.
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
                if isDemo { Text(T("label.demo")).font(StyleFont.text(15)).foregroundStyle(Palette.accent) }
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
                        ForEach(result.reasons, id: \.self) { Text("· " + $0).font(StyleFont.text(15)).foregroundStyle(Palette.sub) }
                    }
                }
                if let b = result.tvBrand, b.supported, result.verdict != .no {
                    Panel {
                        FieldTitle(text: T("label.steps"))
                        ForEach(Array(Guide.steps(for: b).enumerated()), id: \.offset) { i, key in
                            Text("\(i + 1). " + T(key)).font(StyleFont.text(15)).foregroundStyle(Palette.ink)
                        }
                    }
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

    /// Kopf des Ergebnisses (Blindtest f): Vorschau des Typenschild-Fotos links, Haken bzw. Zeichen und Urteil in Klartext rechts.
    private var stamp: some View {
        let v: (key: String, color: Color, symbol: String) = switch result.verdict {
        case .yes: ("label.verdict.yes", Palette.ok, "checkmark.circle.fill")
        case .unsure: ("label.verdict.unsure", Palette.caution, "questionmark.circle.fill")
        case .notYet: ("label.verdict.notYet", Palette.caution, "clock.fill")
        case .no: ("label.verdict.no", Palette.warn, "xmark.circle.fill")
        }
        return HStack(alignment: .center, spacing: 14) {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 96, height: 96)
                    .clipShape(RoundedRectangle(cornerRadius: Palette.keyRadius, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: Palette.keyRadius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: v.symbol)
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(v.color)
                    .accessibilityHidden(true)
                Text(T(v.key)).font(StyleFont.label(22)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .shadow(color: Palette.shadow, radius: 8, y: 4)
        .accessibilityElement(children: .combine)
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
            Text(label).font(StyleFont.label(13)).foregroundStyle(Palette.sub)
            Spacer()
            Text(value).font(StyleFont.number(16)).foregroundStyle(Palette.ink)
        }
        .accessibilityElement(children: .combine)
    }
}
