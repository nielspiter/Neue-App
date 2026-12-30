import SwiftUI
import SwiftData
import PhotoCore

/// „Akten“: oben groß, was dieses Jahr zurückkam; darunter jede Akte mit ihrem Band, alle im selben Maßstab (`BandRule`).
/// Offene zuerst, die dringendste oben; erledigte mit schmalem Pfeil danach.
@MainActor
struct FilesView: View {
    @Environment(AppNav.self) private var nav
    @Query(sort: \CaseFile.createdAt, order: .reverse) private var cases: [CaseFile]

    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var catalog = CatalogStore.shared
    /// Gewähltes Jahr; nil = laufendes Jahr.
    @State private var chosenYear: Int?

    private var currentYear: Int { TextLanguage.calendar.component(.year, from: today) }
    private var year: Int { chosenYear ?? currentYear }

    var body: some View {
        let list = sorted
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenHeader(title: T("tab.files"))
                    if cases.isEmpty { emptyBlock } else { recovered }
                }
                ForEach(list) { row($0) }
            }
            .padding(.horizontal, BandMetrics.edge)
            .padding(.bottom, 32)
        }
        .fixedFooter(shown: cases.isEmpty && !typeSize.isAccessibilitySize) { checkButton }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
    }

    /// Reihenfolge wie auf „Fristen“: dringendste, dann wo Sie dran sind, dann was wartet, zuletzt Erledigtes.
    private var sorted: [CaseFile] {
        let agenda = Agenda(cases, now: today) { catalog.proceeding(id: $0) }
        return [agenda.lead].compactMap { $0 } + agenda.yours + agenda.later + cases.filter { !$0.isOpen }
    }

    private var recovered: some View {
        VStack(alignment: .leading, spacing: 0) {
            BigNumber(text: Ledger.recovered(cases, year: year).money()).accessibilityIdentifier("yearAmount")
            yearLine
        }
    }

    /// Ein Satz und das blasse Band: der Weg, den eine Akte nimmt.
    private var emptyBlock: some View {
        let big = typeSize.isAccessibilitySize
        return VStack(alignment: .leading, spacing: big ? 28 : 40) {
            Text(T("files.empty")).font(Typo.lead()).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if big { checkButton }
            BandView(metrics: big ? .low : .large, look: .pale, backText: big ? "" : T("empty.lane.start"), backSize: 17,
                     frontText: big ? "" : T("deadlines.paid"))
                .padding(.horizontal, -BandMetrics.edge)
        }
        .padding(.top, 6)
    }

    private var checkButton: some View {
        MainButton(title: T("deadlines.check")) { nav.tab = .check }
            .accessibilityIdentifier("filesCheck")
    }

    /// „2026 zurückgeholt“; gibt es Auszahlungen aus mehreren Jahren, ist das Jahr wählbar.
    @ViewBuilder private var yearLine: some View {
        let years = Ledger.years(cases, now: today)
        let label = Text(T("files.recovered", String(year))).font(Typo.text(17))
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

    private func row(_ c: CaseFile) -> some View {
        let p = catalog.proceeding(id: c.proceedingID)
        return Button { nav.openCase = c } label: {
            VStack(alignment: .leading, spacing: 10) {
                FileHead(title: c.listTitle, status: CaseStatus.withDays(c, p, now: today), amount: amount(c),
                         isYours: c.isOpen && TurnLine.isYours(c, now: today))
                DayArrow(look: FileBand.of(c, proceeding: p, now: today)).padding(.trailing, -BandMetrics.edge)
            }
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(PressStyle())
    }

    private func amount(_ c: CaseFile) -> String {
        let value = c.stage == .paid ? c.paidAmount : c.claimAmount
        return value > 0 ? value.money() : ""
    }
}

/// Name und Betrag, darunter der Stand. Ohne Betrag (Klagen) steht rechts, dass Sie dran sind. Bei großer Schrift untereinander.
private struct FileHead: View {
    let title: String
    let status: String
    let amount: String
    let isYours: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if !big { side }
                Chevron()
            }
            if big { side }
            Text(status).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var side: some View {
        if !amount.isEmpty {
            Text(amount).font(Typo.text(20, .regular, .title3)).foregroundStyle(Palette.ink).lineLimit(1).fixedSize()
        } else if isYours {
            Text(T("deadlines.yours")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.accent).lineLimit(1).fixedSize()
        }
    }
}
