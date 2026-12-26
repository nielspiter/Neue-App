import SwiftUI
import UIKit
import PhotoCore

/// Der Fristsatz aus dem Beispielbrief, für Seiten ohne eigenen Brief. Amtsbriefe bleiben in jeder Sprache deutsch.
enum SampleSentence {
    static let lines = ["Die Abschlusszahlung ist innerhalb", "eines Monats zu entrichten."]

    /// Dieselbe Rechnung wie im Beispielbrief, damit nirgends ein erfundenes Datum steht.
    @MainActor static func day() -> Date? {
        guard let demo = ScreenshotSupport.demoAnalysis() else { return nil }
        return DeadlineRules.plan(for: demo, receivedAt: nil, country: "DE").date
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

/// Profil: So klingt derselbe Satz in der gewählten Sprache der Erklärung. Wechselt mit der Auswahl.
struct ExplainSample: View {
    @ScaledMetric(relativeTo: .title2) private var size: CGFloat = 24
    /// Kennung aus `Letters.languageOptions`.
    let language: String

    var body: some View {
        if let words = Self.words(language, day: SampleSentence.day()) {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("paywall.sample")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                Text(verbatim: SampleSentence.lines.joined(separator: " "))
                    .font(.letter(size: 16))
                    .foregroundStyle(Palette.soft)
                    .lineSpacing(3)
                    .padding(.top, 6)
                part(words.when).lineLimit(1).minimumScaleFactor(0.6)
                    .marked(tail: 20, extra: 5, seed: 4)
                    .padding(.top, 16)
                part(words.what).foregroundStyle(Palette.ink)
                    .padding(.top, 10)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
        }
    }

    /// Arabisch und Persisch lesen sich von rechts nach links; der Strich beginnt trotzdem links am Rand.
    private func part(_ text: String) -> some View {
        Text(text).font(.post(fixed: min(size, 40)))
            .environment(\.layoutDirection, text.isRightToLeft ? .rightToLeft : .leftToRight)
    }

    /// „Bis 24. Dezember“ und „412 € zahlen.“ in der Sprache der Erklärung.
    static func words(_ language: String, day: Date?) -> (when: String, what: String)? {
        guard let day else { return nil }
        func date(_ code: String) -> String {
            day.formatted(Date.FormatStyle(locale: AppLang.locale(for: code)).day().month(.wide))
        }
        // Sprachen, die es nur für die Erklärung gibt.
        switch language {
        case "Turkish": return ("Son gün: \(date("tr"))", "412 € öde.")
        case "Arabic": return ("حتى \(date("ar"))", "ادفع 412 €")
        case "Ukrainian": return ("До \(date("uk"))", "Сплатити 412 €.")
        case "Russian": return ("До \(date("ru"))", "Заплатить 412 €.")
        case "Romanian": return ("Până pe \(date("ro"))", "Plătește 412 €.")
        case "Persian": return ("تا \(date("fa"))", "412 € پرداخت کن")
        default: break
        }
        let code = appCode(language)
        let bundle = BundleCache.shared.bundle(for: code)
        let by = bundle.localizedString(forKey: "hero.by", value: nil, table: nil)
        let pay = bundle.localizedString(forKey: "demo.pay", value: nil, table: nil)
        return (String(format: by, date(code)), Headline.sentence(String(format: pay, "412 €").sentenceStart))
    }

    private static func appCode(_ language: String) -> String {
        switch language {
        case "app": return AppLang.effective
        case "simple_german": return "de"
        default: return AppLang.options.first { AppLang.englishName($0.id) == language }?.id ?? AppLang.effective
        }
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
