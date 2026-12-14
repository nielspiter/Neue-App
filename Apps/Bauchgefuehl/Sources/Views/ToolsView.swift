import SwiftUI
import SwiftData
import PhotoCore

/// Werkzeuge (wie Leitbild „Tools“): Kacheln zu allen Eintragungen, Listen und zum Bericht.
struct ToolsView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    let onScan: () -> Void
    let onOpenCheck: (FoodCheck) -> Void

    enum Tool: String, CaseIterable, Identifiable {
        case kicks, contractions, measure, symptoms, appointments, bag, plan, names, bump, lexicon, checks, report
        var id: String { rawValue }
        var symbol: String {
            switch self {
            case .kicks: return "shoeprints.fill"
            case .contractions: return "stopwatch"
            case .measure: return "scalemass"
            case .symptoms: return "face.smiling"
            case .appointments: return "calendar"
            case .bag: return "bag"
            case .plan: return "list.clipboard"
            case .names: return "textformat"
            case .bump: return "camera"
            case .lexicon: return "book.closed"
            case .checks: return "clock.arrow.circlepath"
            case .report: return "doc.richtext"
            }
        }
        /// Plus: Listen, Namen, Bauchfotos, Bericht. Alles zum Eintragen bleibt gratis.
        var isPlus: Bool { [.plan, .names, .bump, .report].contains(self) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(Tool.allCases) { tool in
                        if tool.isPlus && !core.purchases.isPremium {
                            Button { core.isPaywallPresented = true } label: { tile(tool) }
                                .buttonStyle(.plain)
                        } else {
                            NavigationLink { destination(tool) } label: { tile(tool) }
                                .buttonStyle(.plain)
                        }
                    }
                }
                .padding(20)
                Text(T("tools.footer"))
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
            }
            .screenBackground()
            .navigationTitle(T("tab.tools"))
        }
    }

    private func tile(_ tool: Tool) -> some View {
        Card(padding: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: tool.symbol)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(theme.accent)
                        .frame(width: 40, height: 40)
                        .background(theme.accent.opacity(0.12), in: Circle())
                    Spacer()
                    if tool.isPlus && !core.purchases.isPremium {
                        Text(T("tools.plus")).font(theme.font(.caption2, weight: .bold))
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(theme.accentSecondary.opacity(0.25), in: Capsule())
                    }
                }
                Text(T("tool.\(tool.rawValue)"))
                    .font(theme.font(.headline))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                Text(T("tool.\(tool.rawValue).sub"))
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func destination(_ tool: Tool) -> some View {
        switch tool {
        case .kicks: KickCounterView()
        case .contractions: ContractionTimerView()
        case .measure: MeasureView(kind: .weight)
        case .symptoms: SymptomsView()
        case .appointments: AppointmentsView()
        case .bag: ChecklistView(list: "bag")
        case .plan: ChecklistView(list: "plan")
        case .names: ChecklistView(list: "names")
        case .bump: BumpPhotosView()
        case .lexicon: LexiconView(onScan: onScan)
        case .checks: HistoryView(onScan: onScan, onOpen: onOpenCheck)
        case .report: ReportView()
        }
    }
}

/// Bericht ansehen und teilen.
struct ReportView: View {
    @Environment(\.theme) private var theme
    @Query private var values: [HealthValue]
    @Query private var kicks: [KickSession]
    @Query private var contractions: [Contraction]
    @Query private var symptoms: [SymptomLog]
    @Query private var appointments: [Appointment]
    @State private var url: URL?

    private var input: ReportBuilder.Input {
        ReportBuilder.Input(due: Pregnancy.storedDue, values: values, kicks: kicks, contractions: contractions, symptoms: symptoms, appointments: appointments)
    }

    var body: some View {
        List {
            Section {
                ForEach(Array(ReportBuilder.lines(input).enumerated()), id: \.offset) { _, line in
                    Text(line.text)
                        .font(line.title ? theme.font(.headline) : theme.font(.footnote))
                }
            } footer: {
                Text(T("report.footer"))
            }
        }
        .navigationTitle(T("tool.report"))
        .toolbar {
            if let url {
                ShareLink(item: url) { Label(T("common.share"), systemImage: "square.and.arrow.up") }
            }
        }
        .task { url = ReportBuilder.pdf(input) }
    }
}
