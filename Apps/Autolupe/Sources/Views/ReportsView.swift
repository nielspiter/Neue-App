import SwiftUI
import PhotoCore

/// Berichte (Platz 1 „Gegenüberstellung“, `entwuerfe/bilder/berichte-2.jpg`): Vergleich von bis zu drei Autos
/// nebeneinander mit Mini-Draufsicht und gleichen Zeilen bis zum realistischen Preis; darunter alle Berichte.
struct ReportsView: View {
    @Environment(GarageStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let startWalk: (UUID) -> Void
    @State private var mode = "compare"
    @State private var path: [UUID] = []

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(T("tab.reports")).lupe(.title).foregroundStyle(Lupe.fg)
                        .accessibilityAddTraits(.isHeader)
                    if store.inspections.isEmpty {
                        empty
                    } else {
                        switcher
                        if mode == "compare" { compare } else { allReports }
                    }
                }
                .padding(.horizontal, Lupe.margin)
                .padding(.vertical, 12)
            }
            .lupeScreen()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                ReportView(inspectionID: id, startWalk: startWalk)
            }
        }
        .onAppear {
            // Nur für Bildschirmfotos (`-shotOpen report`): neuesten fertigen Bericht direkt öffnen.
            guard path.isEmpty, UserDefaults.standard.string(forKey: "shotOpen") == "report",
                  let latest = store.inspections.first(where: { $0.finished != nil }) ?? store.inspections.first else { return }
            path = [latest.id]
        }
    }

    private var switcher: some View {
        HStack(spacing: 0) {
            segment("compare", T("reports.compare", store.compared.count))
            segment("all", T("reports.all", store.inspections.count))
        }
        .overlay(Rectangle().strokeBorder(Lupe.line, lineWidth: Lupe.border))
    }

    private func segment(_ id: String, _ title: String) -> some View {
        let on = mode == id
        return Button {
            mode = id
            Haptics.tick()
        } label: {
            Text(title).lupe(.bodyStrong)
                .foregroundStyle(on ? Lupe.bg : Lupe.fg)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(on ? Lupe.fg : Lupe.card)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("reports.empty.title")).lupe(.rowTitle).foregroundStyle(Lupe.fg)
            Text(T("reports.empty.text")).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 8)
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

    /// Beste Spalte: wenigste auffällige Befunde, dann niedrigster realistischer Preis.
    private func bestID(_ cols: [Column]) -> UUID? {
        guard cols.count > 1 else { return nil }
        return cols.min { a, b in
            let sa = a.inspection.flagCount * 2 + a.inspection.counted.count
            let sb = b.inspection.flagCount * 2 + b.inspection.counted.count
            if sa != sb { return sa < sb }
            return (a.realistic?.high ?? .infinity) < (b.realistic?.high ?? .infinity)
        }?.id
    }

    @ViewBuilder
    private var compare: some View {
        let cols = columns
        if cols.isEmpty {
            Text(T("reports.compare.empty")).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            let best = bestID(cols)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 4) {
                    ForEach(cols) { col in
                        Button { path.append(col.inspection.id) } label: {
                            VStack(spacing: 6) {
                                Text(shortName(col.car)).lupe(.head).foregroundStyle(Lupe.fg)
                                    .lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.center)
                                TopViewDamageMap(inspection: col.inspection, width: 58, showsNumbers: false, onlyFindings: true)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(col.id == best ? Lupe.card : Color.clear)
                        }
                        .buttonStyle(.plain)
                    }
                }
                row(T("reports.row.price"), cols, best) { $0.car.askingPrice.map { Fmt.int($0) } ?? "–" }
                // v2.2 (bewertung-v2.md Nr. 6): im leichten Stil nur drei Kennzahlen – Preis, Befunde, realistischer Preis.
                if !Lupe.light {
                    row(Units.current == .miles ? T("reports.row.miles") : T("reports.row.km"), cols, best) { col in
                        (col.inspection.odometer ?? col.car.mileageKm).map { Units.current == .miles ? Fmt.int($0 / Units.kmPerMile) : Fmt.int($0) } ?? "–"
                    }
                }
                row(T("reports.row.findings"), cols, best, accent: { $0.inspection.flagCount > 0 }) { "\($0.inspection.counted.count)" }
                if !Lupe.light {
                    row(T("reports.row.range"), cols, best) { $0.range.high > 0 ? rangeDigits($0.range.low, $0.range.high) : "0" }
                    row(T("reports.row.tread"), cols, best, accent: { ($0.inspection.treadFront ?? 9) < Rules.recommendedTreadMm }) { col in
                        col.inspection.treadFront.map { $0.formatted(.number.precision(.fractionLength(1)).locale(LupeLanguage.locale)) } ?? "–"
                    }
                }
                row(T("reports.row.realistic"), cols, best, strong: true) { col in
                    col.realistic.map { rangeDigits($0.low, $0.high) } ?? "–"
                }
                if best != nil {
                    Text(T("reports.best.note")).lupe(.note).foregroundStyle(Lupe.mute).padding(.top, 8)
                        .fixedSize(horizontal: false, vertical: true)
                }
                SourceNote(.estimated).padding(.top, 4)
            }
            otherReports(excluding: Set(cols.map(\.id)))
        }
    }

    private func shortName(_ car: Car) -> String {
        let words = car.displayName.split(separator: " ")
        return words.count > 2 ? words.dropFirst().prefix(2).joined(separator: " ") : car.displayName
    }

    private func rangeDigits(_ low: Double, _ high: Double) -> String {
        high > low ? Fmt.int(low) + "–" + Fmt.int(high) : Fmt.int(high)
    }

    private func row(_ title: String, _ cols: [Column], _ best: UUID?, strong: Bool = false,
                     accent: @escaping (Column) -> Bool = { _ in false }, value: @escaping (Column) -> String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            FieldLabel(title).padding(.top, 8)
            HStack(spacing: 4) {
                ForEach(cols) { col in
                    Text(value(col))
                        .font(Lupe.font(.mono))
                        .fontWeight(strong ? (Lupe.light ? .light : .bold) : .regular)
                        .foregroundStyle(accent(col) ? Lupe.warn : Lupe.fg)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                        .background(col.id == best ? Lupe.card : Color.clear)
                }
            }
            LupeRule()
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Alle

    private var allReports: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(store.inspections) { inspection in
                reportRow(inspection)
            }
        }
    }

    @ViewBuilder
    private func otherReports(excluding: Set<UUID>) -> some View {
        let rest = store.inspections.filter { !excluding.contains($0.id) }
        if !rest.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(rest) { inspection in reportRow(inspection) }
            }
            .padding(.top, 10)
        }
    }

    @ViewBuilder
    private func reportRow(_ inspection: Inspection) -> some View {
        let car = store.car(inspection.carID)
        Button { path.append(inspection.id) } label: {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(car?.displayName ?? T("car.unnamed")).lupe(.body).foregroundStyle(Lupe.fg)
                    .multilineTextAlignment(.leading)
                Text(Fmt.dayMonth(inspection.started)).lupe(.monoSmall).foregroundStyle(Lupe.mute)
                Spacer(minLength: 8)
                Text(car?.discarded == true ? T("reports.discarded") : T("reports.findingsCount", inspection.counted.count))
                    .lupe(.note).foregroundStyle(Lupe.fg)
                Glyph(kind: .chevron, size: 12).foregroundStyle(Lupe.mute)
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        LupeRule()
    }
}
