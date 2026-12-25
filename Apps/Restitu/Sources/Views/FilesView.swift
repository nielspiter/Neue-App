import SwiftUI
import SwiftData

/// „Akten“: oben groß, was dieses Jahr zurückkam, darunter offene und erledigte Akten – jede mit ihrem Blatt in fester Spalte.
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
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 12) {
                    ScreenHeader(title: T("tab.files"))
                    if cases.isEmpty { emptyBlock } else { recovered }
                }
                section(T("files.open"), cases.filter(\.isOpen))
                section(T("files.done"), cases.filter { !$0.isOpen })
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
    }

    private var recovered: some View {
        let marks = YearAxis.marks(cases, year: year)
        return VStack(alignment: .leading, spacing: 2) {
            yearLine
            Text(Ledger.recovered(cases, year: year).money()).font(Typo.value(44, .largeTitle)).foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
            // Ohne Auszahlung kein leeres Diagramm.
            if marks.count > YearAxis.maxMarks {
                Staircase(values: Ledger.staircase(cases, year: year),
                          month: year == currentYear ? Calendar.current.component(.month, from: today) : 12).padding(.top, 14)
            } else if !marks.isEmpty {
                YearAxis(marks: marks).padding(.top, 14)
            }
        }
    }

    private var emptyBlock: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(T("files.empty")).font(Typo.text(22, .regular, .title3)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            SheetOnDesk(parts: SampleLetter.parts(), isSample: true)
                .frame(height: 320)
                .padding(.horizontal, -20)
            MainButton(title: T("deadlines.check")) { nav.tab = .check }
        }
    }

    /// „2026 zurückgeholt“; gibt es Auszahlungen aus mehreren Jahren, ist das Jahr wählbar.
    @ViewBuilder private var yearLine: some View {
        let years = Ledger.years(cases, now: today)
        let label = Text(T("files.recovered", String(year))).font(Typo.text(15, .regular, .subheadline))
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
                SectionTitle(title)
                ForEach(list) { c in
                    Button { nav.openCase = c } label: {
                        SheetRow(look: MiniSheet.look(c), title: c.listTitle,
                                 subtitle: CaseStatus.text(c, catalog.proceeding(id: c.proceedingID), now: today),
                                 band: c.isOpen ? Fristband.days(c, now: today) : nil)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
