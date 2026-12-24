import SwiftUI
import SwiftData

/// „Akten“ (Platz 1 = V3 „Treppe übers Jahr“): zurückgeholtes Geld als Stufenlinie, darunter offene und erledigte Akten mit Linien.
@MainActor
struct FilesView: View {
    @Environment(AppNav.self) private var nav
    @Query(sort: \CaseFile.createdAt, order: .reverse) private var cases: [CaseFile]

    @Environment(\.today) private var today
    @State private var catalog = CatalogStore.shared
    /// Gewähltes Jahr; nil = laufendes Jahr.
    @State private var chosenYear: Int?

    private var currentYear: Int { Calendar.current.component(.year, from: today) }
    private var year: Int { chosenYear ?? currentYear }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                ScreenHeader(title: T("tab.files"))
                VStack(alignment: .leading, spacing: 6) {
                    yearLine
                    Text(Ledger.recovered(cases, year: year).money()).font(Typo.value(44, .largeTitle)).foregroundStyle(Palette.ink)
                        .lineLimit(1).minimumScaleFactor(0.6)
                    Staircase(values: Ledger.staircase(cases, year: year),
                              month: year == currentYear ? Calendar.current.component(.month, from: today) : 12).padding(.top, 8)
                }
                section(T("files.open"), cases.filter(\.isOpen))
                section(T("files.done"), cases.filter { !$0.isOpen })
                if cases.isEmpty {
                    Text(T("files.empty")).font(Typo.text(16, .regular, .callout)).foregroundStyle(Palette.muted)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
    }

    /// „2026 zurückgeholt“; gibt es Auszahlungen aus mehreren Jahren, ist das Jahr wählbar.
    @ViewBuilder private var yearLine: some View {
        let years = Ledger.years(cases, now: today)
        let label = Text(T("files.recovered", String(year))).font(Typo.text(14, .regular, .footnote))
        if years.count > 1 {
            Menu {
                ForEach(years, id: \.self) { y in Button(String(y)) { chosenYear = y } }
            } label: {
                HStack(spacing: 4) {
                    label
                    Image(systemName: "chevron.down").font(.caption2)
                }
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityIdentifier("yearMenu")
        } else {
            label.foregroundStyle(Palette.muted)
        }
    }

    @ViewBuilder private func section(_ title: String, _ list: [CaseFile]) -> some View {
        if !list.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.muted).padding(.bottom, 4)
                Rectangle().fill(Palette.line).frame(height: 1)
                ForEach(list) { c in
                    Button { nav.openCase = c } label: {
                        LineRow(title: c.shortTitle, subtitle: CaseStatus.text(c, catalog.proceeding(id: c.proceedingID), now: today), accessory: mini(c)) {
                            Image(systemName: c.kind.symbol).font(.body).foregroundStyle(Palette.muted)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    /// Kleines Fristband (72 × 4 pt) für offene Akten mit laufender Frist (Lauf 5 D1).
    private func mini(_ c: CaseFile) -> AnyView? {
        guard c.isOpen, let d = Fristband.days(c, now: today) else { return nil }
        return AnyView(MiniFristband(fraction: Fristband.fraction(total: d.total, elapsed: d.elapsed)))
    }
}
