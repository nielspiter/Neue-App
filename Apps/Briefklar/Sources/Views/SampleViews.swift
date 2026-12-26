import SwiftUI
import UIKit
import PhotoCore

/// Der Fristsatz aus dem Beispielbrief, für Seiten ohne eigenen Brief. Amtsbriefe bleiben in jeder Sprache deutsch.
enum SampleSentence {
    static let lines = ["Die Abschlusszahlung ist innerhalb", "eines Monats zu entrichten."]

    /// Dieselbe Rechnung wie im Beispielbrief, damit nirgends ein erfundenes Datum steht.
    @MainActor static func day(country: String = "DE") -> Date? {
        guard let demo = ScreenshotSupport.demoAnalysis() else { return nil }
        return DeadlineRules.plan(for: demo, receivedAt: nil, country: country).date
    }

    /// „bis 24. Dez.“ in einer Sprache der Erklärung (Kennung aus `Letters.languageOptions`).
    static func when(_ day: Date, in language: String) -> String {
        func date(_ code: String) -> String {
            day.formatted(Date.FormatStyle(locale: AppLang.locale(for: code)).day().month(.abbreviated))
        }
        // Sprachen, die es nur für die Erklärung gibt.
        switch language {
        case "Turkish": return "son gün \(date("tr"))"
        case "Arabic": return "حتى \(date("ar"))"
        case "Ukrainian": return "до \(date("uk"))"
        case "Russian": return "до \(date("ru"))"
        case "Romanian": return "până pe \(date("ro"))"
        case "Persian": return "تا \(date("fa"))"
        default: break
        }
        let code = appCode(language)
        let by = BundleCache.shared.bundle(for: code).localizedString(forKey: "list.by", value: nil, table: nil)
        return String(format: by, date(code))
    }

    private static func appCode(_ language: String) -> String {
        switch language {
        case "app": return AppLang.effective
        case "simple_german": return "de"
        default: return AppLang.options.first { AppLang.englishName($0.id) == language }?.id ?? AppLang.effective
        }
    }

    /// Breite einer Zeile in der Schrift des Briefs, 18 Punkt.
    static func width(_ text: String) -> CGFloat {
        let font = UIFont(name: "Helvetica", size: 18) ?? .systemFont(ofSize: 18)
        return ceil((text as NSString).size(withAttributes: [.font: font]).width)
    }
}

/// Der Beispielsatz mit Textmarker: Diese Stelle sucht Briefklar im Foto.
struct MarkedSentence: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(Array(SampleSentence.lines.enumerated()), id: \.offset) { index, line in
                Text(verbatim: line)
                    .font(.custom("Helvetica", fixedSize: 18))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .marked(lead: 7, tail: 14, extra: 2, seed: CGFloat(index * 3 + 3))
            }
        }
        .accessibilityHidden(true)
    }
}

/// Leere Liste: eine Zeile, wie sie nach dem ersten Foto aussieht.
struct SampleRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var tagSize: CGFloat = 18

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .center, spacing: 10))
        if let day = SampleSentence.day() {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("paywall.sample")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                layout {
                    Text(T("list.by", day.dayMonthShort)).font(.post(fixed: min(tagSize, 34))).lineLimit(1).minimumScaleFactor(0.7)
                        .marked(tail: 13, extra: 6, seed: 3)
                        .frame(width: isLarge ? nil : 128, alignment: .leading)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(T("demo.subject")).font(.post(size: 17, strong: true)).foregroundStyle(Palette.ink)
                        Text(verbatim: "Finanzamt Musterstadt").font(.post(.subheadline)).foregroundStyle(Palette.soft)
                    }
                }
            }
            .padding(.top, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .top) { Rule() }
            .accessibilityElement(children: .combine)
        }
    }
}
