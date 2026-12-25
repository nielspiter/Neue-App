import SwiftUI
import SwiftData

/// „Akten“: oben groß, was dieses Jahr zurückkam, als grüner Pfeil aus allen Auszahlungen; darunter offene und
/// erledigte Akten, jede mit ihrer kleinen Kehre in fester Spalte.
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
                VStack(alignment: .leading, spacing: 4) {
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
        let parts = YearArrow.parts(cases, year: year)
        return VStack(alignment: .leading, spacing: 2) {
            BigNumber(text: Ledger.recovered(cases, year: year).money()).accessibilityIdentifier("yearAmount")
            yearLine
            // Ohne Auszahlung kein leeres Bild.
            if !parts.isEmpty { YearArrow(parts: parts).padding(.top, 18) }
        }
    }

    private var emptyBlock: some View {
        VStack(alignment: .leading, spacing: 28) {
            Text(T("files.empty")).font(Typo.sentence()).sentenceStyle()
            // Die offene Bahn ohne Inhalt: Hier kommt etwas zurück.
            ReturnLane(metrics: .file, value: 0)
            MainButton(title: T("deadlines.check")) { nav.tab = .check }
                .accessibilityIdentifier("filesCheck")
        }
        .padding(.top, 6)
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
                RowStack(items: list) { c in
                    let p = catalog.proceeding(id: c.proceedingID)
                    let amount = c.stage == .paid ? c.paidAmount : c.claimAmount
                    Button { nav.openCase = c } label: {
                        LaneRow(look: MiniLane.look(c, proceeding: p, now: today), title: c.listTitle,
                                subtitle: CaseStatus.text(c, p, now: today), value: amount > 0 ? amount.money() : "")
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
