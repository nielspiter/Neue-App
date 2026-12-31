import SwiftUI
import PhotoCore

/// „Himmel und Stimmung“ (Plus): der Fund als Satz und in zwei Zahlen, die gezählten Tage einzeln auf der Mondscheibe und wie sicher sie sind.
/// „Kein Zusammenhang“ ist ein gleichwertiges Ergebnis.
struct PatternView: View {
    let report: PatternReport?
    let birth: BirthData?
    /// Heute eintragen (nur neue Gestaltung); nil, wenn der Tag schon einen Eintrag hat.
    var onAdd: (() -> Void)?
    @State private var shown = 0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let report, let birth {
                    if report.findings.indices.contains(shown) {
                        finding(report.findings[shown], report, birth)
                    } else if LookVariant.shown(lookRaw) == .bold {
                        PatternNone(report: report, onAdd: onAdd)
                    } else {
                        nothing(report, birth)
                    }
                } else {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 200)
                }
            }
            .padding(.bottom, 24)
        }
        .clearsTabBar()
        .fadesIntoTabBar()
        .background(Ink.sheet.ignoresSafeArea())
        // Derselbe Zurück-Knopf wie bei einem Tag und im Vergleich.
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    // MARK: Ein Fund

    private func finding(_ finding: PatternReport.Finding, _ report: PatternReport, _ birth: BirthData) -> some View {
        let parts = TransitText.parts(finding.key)
        let natal = parts?.natal ?? .sun
        return VStack(alignment: .leading, spacing: 0) {
            Headline(text: PatternText.headline(finding)).padding(.horizontal, Ink.gutter).padding(.top, 14)
            // Zuerst das Ergebnis in zwei Zahlen, darunter die einzelnen Tage als Beleg.
            VStack(alignment: .leading, spacing: 2) {
                versus(finding)
                Text(PatternText.moods(finding)).font(InkFont.text(15)).foregroundStyle(Ink.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Ink.gutter)
            .padding(.top, 8)
            MonthDisc(dots: Self.dots(report, finding: finding, birth: birth), natal: natal, kind: parts?.kind, radius: 156, spoken: PatternText.white(finding))
                .padding(.top, 12)
            Text(PatternText.checked(report)).font(InkFont.small()).foregroundStyle(Ink.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Ink.gutter)
                .padding(.top, 10)
            others(report)
            Text(T("pattern.next", report.nextCheck)).font(InkFont.small()).foregroundStyle(Ink.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Ink.gutter)
                .padding(.top, 12)
        }
    }

    /// „1,5 gegen 3,8“ groß direkt unter der Überschrift; der Satz darunter sagt, was die Zahlen heißen.
    private func versus(_ finding: PatternReport.Finding) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(finding.moodWith.oneDecimal).font(InkFont.title(36)).foregroundStyle(Ink.ink)
            Text(T("pattern.versus")).font(InkFont.text(17)).foregroundStyle(Ink.mute)
            Text(finding.moodWithout.oneDecimal).font(InkFont.title(36)).foregroundStyle(Ink.mute)
        }
        .monospacedDigit()
        .lineLimit(1)
        .accessibilityHidden(true)
    }

    /// Weitere Funde: Antippen zeigt sie auf derselben Scheibe.
    private func others(_ report: PatternReport) -> some View {
        VStack(spacing: 0) {
            ForEach(report.findings.indices.filter { $0 != shown }, id: \.self) { i in
                Hairline()
                Button { shown = i } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("pattern.other", PatternText.result(report.findings[i]))).font(InkFont.small()).foregroundStyle(Ink.mute)
                            // Der ganze Satz: Er nennt die andere Geburtsstelle, sonst klänge es wie der Fund oben.
                            Text(TransitText.label(key: report.findings[i].key)).font(InkFont.text(15)).foregroundStyle(Ink.ink)
                        }
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        RowArrow()
                    }
                    .padding(.vertical, 8)
                    .frame(minHeight: 54)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            if report.findings.count > 1 { Hairline() }
        }
        .padding(.horizontal, Ink.gutter)
        .padding(.top, 12)
    }

    // MARK: Kein Fund

    private func nothing(_ report: PatternReport, _ birth: BirthData) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Headline(text: T("pattern.none.title")).padding(.horizontal, Ink.gutter).padding(.top, 14)
            MonthDisc(dots: Self.dots(report, finding: nil, birth: birth), radius: 162, spoken: T("diary.disc.a11y")).padding(.top, 12)
            VStack(alignment: .leading, spacing: 10) {
                Text(T("pattern.none", report.checkedDays)).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                Text(T("pattern.next", report.nextCheck)).font(InkFont.small()).foregroundStyle(Ink.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Ink.gutter)
            .padding(.top, 16)
        }
    }

    /// Alle ausgewerteten Tage dort, wo der Himmelskörper des Funds beim Eintrag stand; die gezählten sind markiert.
    static func dots(_ report: PatternReport, finding: PatternReport.Finding?, birth: BirthData) -> [MonthDot] {
        let parts = finding.flatMap { TransitText.parts($0.key) }
        guard let start = NatalChart(birth: birth).positions[parts?.natal ?? .sun]?.longitude else { return [] }
        return report.checked.compactMap { day in
            guard let date = day.date else { return nil }
            return MonthDot(turn: MonthDisc.turn(parts?.transiting ?? .moon, at: date, from: start), mood: day.mood,
                            isCounted: finding.map { day.keys.contains($0.key) } ?? false)
        }
    }
}

enum PatternText {
    /// „Noch 1 Tag …“ oder „Noch 5 Tage …“.
    static func wait(_ days: Int) -> String { days == 1 ? T("pattern.wait.one") : T("pattern.wait", days) }

    /// Zeile im Tagebuch: „Schwerere Tage: Mond im rechten Winkel“. Zuerst das Ergebnis.
    static func line(_ report: PatternReport, isOpen: Bool) -> String {
        guard report.isReady else { return wait(max(PatternReport.minimumDays - report.days, 0)) }
        guard isOpen else { return T("pattern.locked", report.checkedDays) }
        guard let first = report.findings.first else { return T("pattern.none.title") }
        return T("pattern.line", result(first).firstUpper, subject(first.key))
    }

    /// „schwerere Tage“ oder „hellere Tage“.
    static func result(_ finding: PatternReport.Finding) -> String { T(finding.difference < 0 ? "pattern.heavier" : "pattern.lighter") }

    /// „Mond im rechten Winkel“, „Überwiegend günstige Winkel“.
    static func subject(_ key: String) -> String {
        guard let p = TransitText.parts(key) else { return TransitText.label(key: key) }
        return T("pattern.subject", TransitText.body(p.transiting), T("word.\(p.kind).short"))
    }

    /// „Stand der Mond im rechten Winkel, war dein Tag schwerer.“
    static func headline(_ finding: PatternReport.Finding) -> String {
        let result = T(finding.difference < 0 ? "pattern.result.down" : "pattern.result.up")
        guard let p = TransitText.parts(finding.key) else { return T("pattern.when.\(finding.key)") + " " + result }
        return T("pattern.when.\(p.kind)", T("the.\(p.transiting.rawValue)")) + " " + result
    }

    /// „Weiß: 4 Tage, Mond im rechten Winkel (90°)“.
    static func white(_ finding: PatternReport.Finding) -> String {
        guard let p = TransitText.parts(finding.key) else { return T("pattern.white.tone", finding.days, subject(finding.key)) }
        return T("pattern.white", finding.days, subject(finding.key), Int(p.kind.rawValue))
    }

    /// Die beiden Mittelwerte, fett.
    static func moods(_ finding: PatternReport.Finding) -> AttributedString {
        T("pattern.moods", finding.days, "**\(finding.moodWith.oneDecimal)**", "**\(finding.moodWithout.oneDecimal)**").markdown
    }

    /// Zeitraum der ausgewerteten Tage und wie sicher der Fund ist.
    static func checked(_ report: PatternReport) -> String {
        let dates = report.checked.compactMap(\.date)
        guard let first = dates.first, let last = dates.last else { return T("pattern.caveat") }
        return T("pattern.checked", report.checkedDays, DateText.dayMonth(first), DateText.dayMonth(last)) + " " + T("pattern.caveat")
    }
}
