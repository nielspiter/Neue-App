import SwiftUI
import PhotoCore

/// Berichte: Vergleich von bis zu drei Autos nebeneinander mit kleiner Draufsicht und gleichen Zeilen; darunter alle Berichte.
/// Mit nur einem Auto gleich die Liste.
struct ReportsView: View {
    @Environment(GarageStore.self) private var store
    /// Geöffneter Bericht (auch von der Garage und vom Rundgang gesetzt).
    @Binding var path: [UUID]
    let resumeWalk: (UUID, StationID?) -> Void
    @State private var mode = "compare"

    private var canCompare: Bool { store.compared.count > 1 }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("tab.reports")).lupeSize(32, .semibold).foregroundStyle(Lupe.fg)
                        .accessibilityAddTraits(.isHeader)
                    if store.reports.isEmpty {
                        empty
                    } else if canCompare {
                        LupeSwitch(items: [.init(id: "compare", title: T("reports.compare", store.compared.count)),
                                           .init(id: "all", title: T("reports.all", store.reports.count))], selection: $mode)
                        if mode == "compare" { compare } else { allReports }
                    } else {
                        allReports
                    }
                }
                .padding(.horizontal, Lupe.margin)
                .padding(.top, 12)
                .padding(.bottom, Lupe.groupGap)
            }
            .lupeScreen()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                ReportView(inspectionID: id, resumeWalk: resumeWalk)
            }
        }
        .onAppear {
            // Nur für Bildschirmfotos (`-shotOpen report`): neuesten Bericht direkt öffnen.
            guard path.isEmpty, UserDefaults.standard.string(forKey: "shotOpen") == "report", let latest = store.reports.first else { return }
            path = [latest.id]
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 6) {
            CarMap(inspection: nil, height: 220).frame(maxWidth: .infinity).padding(.vertical, 12)
            Text(T("reports.empty.title")).lupe(.head).foregroundStyle(Lupe.fg)
            Text(T("reports.empty.text")).font(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Vergleich

    private struct Column: Identifiable {
        let car: Car
        let inspection: Inspection
        let range: (low: Double, high: Double)
        let realistic: (low: Double, high: Double)?
        var id: UUID { inspection.id }
    }

    private var columns: [Column] {
        store.compared.map { entry in
            let range = Rules.negotiation(entry.inspection.findings, askingPrice: entry.car.askingPrice)
            return Column(car: entry.car, inspection: entry.inspection, range: range,
                          realistic: Rules.realisticPrice(askingPrice: entry.car.askingPrice, range: range))
        }
    }

    private var compare: some View {
        let cols = columns
        let best = Rules.bestInspection(cols.map { (inspection: $0.inspection, price: $0.realistic?.high) })
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 6) {
                ForEach(cols) { col in
                    Button { path.append(col.inspection.id) } label: {
                        VStack(spacing: 6) {
                            CarMap(inspection: col.inspection, height: 130, compact: true)
                            Text(shortName(col.car)).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                                .lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.center)
                            if col.inspection.hasSample { SampleTag() }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(col.id == best ? Lupe.soft : Color.clear, in: RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel([col.car.displayName, col.inspection.hasSample ? T("demo.tag") : nil,
                                         Fmt.findings(col.inspection.remarkCount)].compactMap { $0 }.joined(separator: ", "))
                }
            }
            row(T("reports.row.findings"), cols, best, warn: { $0.inspection.isAlarming }) { "\($0.inspection.remarkCount)" }
            row(T("reports.row.price"), cols, best) { $0.car.askingPrice.map { Fmt.euro($0) } ?? "–" }
            row(T("reports.row.realistic"), cols, best, strong: true) { $0.realistic.map { Fmt.euro($0.high) } ?? "–" }
            if cols.contains(where: { !$0.inspection.isComplete }) {
                row(T("reports.row.stations"), cols, best) { T("lists.count", $0.inspection.doneCount, StationID.allCases.count) }
            }
            Text(T(best == nil ? "reports.best.none" : "reports.best.note")).lupe(.note).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
            otherReports(excluding: Set(cols.map(\.id)))
        }
    }

    private func shortName(_ car: Car) -> String {
        let words = car.displayName.split(separator: " ")
        return words.count > 2 ? words.dropFirst().prefix(2).joined(separator: " ") : car.displayName
    }

    private func row(_ title: String, _ cols: [Column], _ best: UUID?, strong: Bool = false,
                     warn: @escaping (Column) -> Bool = { _ in false }, value: @escaping (Column) -> String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).lupe(.note).foregroundStyle(Lupe.mute)
            HStack(spacing: 6) {
                ForEach(cols) { col in
                    Text(value(col))
                        .font(.body.weight(strong ? .semibold : .regular).monospacedDigit())
                        .foregroundStyle(warn(col) ? Lupe.warn : Lupe.fg)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 10)
            LupeRule()
        }
        .padding(.top, 12)
        .accessibilityElement(children: .combine)
    }

    // MARK: Alle

    private var allReports: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(store.reports) { reportRow($0) }
        }
    }

    @ViewBuilder
    private func otherReports(excluding: Set<UUID>) -> some View {
        let rest = store.reports.filter { !excluding.contains($0.id) }
        if !rest.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(rest) { reportRow($0) }
            }
            .padding(.top, Lupe.groupGap - 12)
        }
    }

    private func reportRow(_ inspection: Inspection) -> some View {
        let car = store.car(inspection.carID)
        let detail = StationText.report(inspection, discarded: car?.discarded == true)
        return VStack(spacing: 0) {
            Button { path.append(inspection.id) } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(car?.displayName ?? T("car.unnamed")).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                            .multilineTextAlignment(.leading)
                        Text(detail).lupe(.note).foregroundStyle(Lupe.mute)
                    }
                    Spacer(minLength: 8)
                    Text(Fmt.findings(inspection.remarkCount)).lupe(.body)
                        .foregroundStyle(inspection.isAlarming ? Lupe.warn : Lupe.mute)
                    Glyph(kind: .chevron, size: 12).foregroundStyle(Lupe.mute)
                }
                .frame(minHeight: 64)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            LupeRule()
        }
    }
}
