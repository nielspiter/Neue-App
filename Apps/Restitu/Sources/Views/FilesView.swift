import SwiftUI
import SwiftData

/// „Akten“ (Platz 1 = V3 „Treppe übers Jahr“): zurückgeholtes Geld als Stufenlinie, darunter offene und erledigte Akten mit Linien.
struct FilesView: View {
    @Environment(AppNav.self) private var nav
    @Query(sort: \CaseFile.createdAt, order: .reverse) private var cases: [CaseFile]

    private var year: Int { Calendar.current.component(.year, from: .now) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                ScreenHeader(title: T("tab.files"))
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("files.recovered", String(year))).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
                    Text(Ledger.recovered(cases, year: year).money()).font(Typo.value(44, .largeTitle)).foregroundStyle(Palette.ink)
                    Staircase(values: Ledger.staircase(cases, year: year)).padding(.top, 8)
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
    }

    @ViewBuilder private func section(_ title: String, _ list: [CaseFile]) -> some View {
        if !list.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.muted).padding(.bottom, 4)
                Rectangle().fill(Palette.line).frame(height: 1)
                ForEach(list) { c in
                    Button { nav.openCase = c } label: {
                        LineRow(title: c.shortTitle, subtitle: line(c), accessory: mini(c)) {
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
        guard c.isOpen, let d = Fristband.days(c) else { return nil }
        return AnyView(MiniFristband(fraction: Fristband.fraction(total: d.total, elapsed: d.elapsed)))
    }

    private func line(_ c: CaseFile) -> String {
        switch c.stage {
        case .paid: return T("files.line.paid", c.paidAmount.money())
        case .rejected: return T("stage.rejected")
        case .registered: return T("stage.registered")
        default:
            if let d = c.activeDeadline { return T("files.line.deadline", d.shortDay) }
            return T(c.stage == .conciliation ? "stage.conciliation" : (c.kind == .proceeding ? "stage.draft.proceeding" : "stage.draft"))
        }
    }
}
