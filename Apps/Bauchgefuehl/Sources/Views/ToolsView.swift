import SwiftUI
import SwiftData
import PhotoCore

/// Werkzeuge (wie Leitbild „Tools“) im Grundstil „Mutterpass“: Register in drei Gruppen statt Kacheln.
struct ToolsView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    let onScan: () -> Void
    let onOpenCheck: (FoodCheck) -> Void

    enum Tool: String, CaseIterable, Identifiable {
        case kicks, contractions, measure, symptoms, appointments, care, bag, plan, names, bump, lexicon, checks, report
        var id: String { rawValue }
        var symbol: String {
            switch self {
            case .kicks: return "shoeprints.fill"
            case .contractions: return "stopwatch"
            case .measure: return "scalemass"
            case .symptoms: return "face.smiling"
            case .appointments: return "calendar"
            case .care: return "list.bullet.rectangle"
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

    /// Register wie im Vorsorgeheft: drei Gruppen, je Zeile Name und kurze Erklärung, Plus als Stempelwort.
    private struct ToolGroup: Identifiable {
        let key: String
        let tools: [Tool]
        var id: String { key }
    }

    private static let groups: [ToolGroup] = [
        ToolGroup(key: "tools.group.count", tools: [.kicks, .contractions, .measure, .symptoms]),
        ToolGroup(key: "tools.group.plan", tools: [.appointments, .care, .bag, .plan, .names, .bump]),
        ToolGroup(key: "tools.group.food", tools: [.lexicon, .checks, .report])
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("tools.footer"))
                        .font(Pass.body(14))
                        .foregroundStyle(Pass.mute)
                        .padding(.bottom, 8)
                    // Aus Astras Entwurf 4-a übernommen: der eiligste Weg als großer Knopf ganz oben.
                    NavigationLink { ContractionTimerView() } label: {
                        HStack {
                            Text(T("tool.contractions")).font(Pass.head(20, relativeTo: .title3))
                            Spacer()
                            Image(systemName: "arrow.right").font(.system(size: 18, weight: .bold))
                        }
                        .foregroundStyle(Pass.stamp)
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity, minHeight: 58)
                        .background(Pass.paper, in: RoundedRectangle(cornerRadius: Pass.corner, style: .continuous))
                        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
                    }
                    .buttonStyle(.plain)
                    .padding(.vertical, 6)
                    ForEach(Self.groups) { group in
                        Text(T(group.key))
                            .font(Pass.head(17, relativeTo: .headline))
                            .foregroundStyle(Pass.ink)
                            .padding(.top, 18).padding(.bottom, 6)
                            .accessibilityAddTraits(.isHeader)
                        PassRule()
                        ForEach(group.tools) { tool in
                            if tool.isPlus && !core.purchases.isPremium {
                                Button { core.isPaywallPresented = true } label: { row(tool) }
                                    .buttonStyle(.plain)
                            } else {
                                NavigationLink { destination(tool) } label: { row(tool) }
                                    .buttonStyle(.plain)
                            }
                            PassRule(strong: false)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 100)
            }
            .background(Pass.background.ignoresSafeArea())
            .navigationTitle(T("tab.tools"))
        }
    }

    private func row(_ tool: Tool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("tool.\(tool.rawValue)")).font(Pass.body(16, bold: true)).foregroundStyle(Pass.ink)
                Text(T("tool.\(tool.rawValue).sub")).font(Pass.body(13, relativeTo: .footnote)).foregroundStyle(Pass.mute)
            }
            Spacer(minLength: 8)
            if tool.isPlus && !core.purchases.isPremium {
                // Plus nicht in Rot (wirkt sonst wie eine Warnung, Prüfer-Runde 2).
                Label(T("tools.plus"), systemImage: "lock.fill").font(.system(size: 12, weight: .semibold)).foregroundStyle(Pass.mute)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(Pass.background, in: Capsule())
            }
        }
        .padding(.vertical, 11)
        .contentShape(Rectangle())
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
        case .care: CarePlanView()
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
