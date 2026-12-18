import SwiftUI
import UIKit
import PhotoCore

/// Prüfbericht (Platz 1 „Urteil zuerst“, `entwuerfe/bilder/bericht-2.jpg`): Urteil in einem Satz, Hinweis „kein Gutachten“,
/// Verhandlungsspanne, Befunde nach Gewicht mit Sicherheitsstufe und Begründung, Verhandlungsliste, Reifen und Kilometer.
struct ReportView: View {
    @Environment(GarageStore.self) private var store
    let inspectionID: UUID
    let startWalk: (UUID) -> Void

    @State private var pdfURL: URL?
    @State private var showDetails = true
    @State private var confirmDelete = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if let inspection = store.inspection(inspectionID), let car = store.car(inspection.carID) {
                content(inspection, car)
            } else {
                Text(T("report.missing")).lupe(.body).foregroundStyle(Lupe.mute).padding()
            }
        }
        .lupeScreen()
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ inspection: Inspection, _ car: Car) -> some View {
        let range = Rules.negotiation(inspection.findings, askingPrice: car.askingPrice)
        let verdict = Rules.verdict(inspection)
        let counted = inspection.counted
        return ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                LupeHeader(label: T("report.label", car.displayName, Fmt.dayMonth(inspection.started), Fmt.time(inspection.started)),
                           title: nil) {
                    if let pdfURL {
                        ShareLink(item: pdfURL) {
                            HStack(spacing: 6) {
                                Glyph(kind: .share, size: 16)
                                Text(T("report.pdf"))
                            }
                        }
                        .buttonStyle(LupeChipStyle())
                    }
                }
                Text(T(verdict.key)).lupe(.title).foregroundStyle(Lupe.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(T(counted.count == 1 ? "report.sub.one" : "report.sub", counted.count, inspection.clearCount, inspection.photoCount))
                    .lupe(.body).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("report.noExpertise")).lupe(.noteStrong).foregroundStyle(Lupe.fg)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lupeBox(fill: Color.clear, dashed: true)
                    .fixedSize(horizontal: false, vertical: true)
                if inspection.stations.contains(where: \.isDemo) {
                    DemoPill()
                }
                rangeBlock(range, car)
                findingsBlock(counted)
                negotiationList(counted, range)
                detailsBlock(inspection, car)
                openStations(inspection)
                footer(inspection, car)
            }
            .padding(Lupe.margin)
        }
        .task(id: inspection) { pdfURL = ReportExport.write(inspection: inspection, car: car) }
    }

    // MARK: Spanne

    @ViewBuilder
    private func rangeBlock(_ range: (low: Double, high: Double), _ car: Car) -> some View {
        if range.high > 0 {
            VStack(alignment: .leading, spacing: 6) {
                EstimateRange(low: range.low, high: range.high, caption: T("report.range"), style: .text) { Fmt.euro($0) }
                    .foregroundStyle(Lupe.ac)
                RangeBar(low: range.low, high: range.high, maximum: max(1000, (range.high * 1.4 / 500).rounded(.up) * 500))
                if let realistic = Rules.realisticPrice(askingPrice: car.askingPrice, range: range) {
                    HStack {
                        Text(T("report.realistic")).lupe(.note).foregroundStyle(Lupe.mute)
                        Spacer()
                        Text(Fmt.euroRange(realistic.low, realistic.high)).lupe(.mono).foregroundStyle(Lupe.fg)
                    }
                }
                SourceNote(.estimated)
            }
        }
    }

    // MARK: Befunde

    @ViewBuilder
    private func findingsBlock(_ counted: [Finding]) -> some View {
        if counted.isEmpty {
            Text(T("report.noFindings")).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(counted) { finding in
                    FindingRow(finding: finding)
                    LupeRule()
                }
            }
        }
    }

    @ViewBuilder
    private func negotiationList(_ counted: [Finding], _ range: (low: Double, high: Double)) -> some View {
        let asks = counted.filter { !$0.question.isEmpty }
        if !asks.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                FieldLabel(T("report.negotiation"))
                ForEach(asks) { finding in
                    ReasonRow(finding.question, because: finding.reason, confidence: finding.confidence)
                }
                if range.high > 0 {
                    HStack {
                        Text(T("report.negotiation.total")).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
                        Spacer()
                        Text(Fmt.euroRange(range.low, range.high)).lupe(.mono).foregroundStyle(Lupe.fg)
                    }
                }
            }
        }
    }

    // MARK: Reifen, Kilometer

    @ViewBuilder
    private func detailsBlock(_ inspection: Inspection, _ car: Car) -> some View {
        let km = inspection.odometer ?? car.mileageKm
        let usual = Rules.usualMileage(firstRegistration: car.firstRegistrationDate, now: inspection.started)
        if inspection.treadFront != nil || inspection.treadRear != nil || (km != nil && usual != nil) {
            DisclosureGroup(isExpanded: $showDetails) {
                VStack(alignment: .leading, spacing: 14) {
                    if inspection.treadFront != nil || inspection.treadRear != nil {
                        VStack(alignment: .leading, spacing: 6) {
                            FieldLabel(T("report.tread"))
                            TreadScale(front: inspection.treadFront, rear: inspection.treadRear)
                        }
                    }
                    if let km, let usual {
                        VStack(alignment: .leading, spacing: 6) {
                            FieldLabel(T("report.km"))
                            HStack(alignment: .firstTextBaseline) {
                                Text(Fmt.distance(km: km)).lupe(.monoBig).foregroundStyle(Lupe.fg)
                                Spacer()
                                Text(T(mileageKey(Rules.mileageCheck(km, usual: usual)))).lupe(.noteStrong).foregroundStyle(Lupe.fg)
                            }
                            MileageStrip(km: km, usual: usual)
                            SourceNote(.calculated, source: T("report.km.source"))
                        }
                    }
                }
                .padding(.top, 8)
            } label: {
                FieldLabel(T("report.details"))
            }
            .tint(Lupe.fg)
        }
    }

    private func mileageKey(_ check: Rules.MileageCheck) -> String {
        switch check {
        case .low: return "report.km.low"
        case .usual: return "report.km.ok"
        case .high: return "report.km.high"
        }
    }

    @ViewBuilder
    private func openStations(_ inspection: Inspection) -> some View {
        let open = StationID.allCases.filter { !inspection.record($0).done }
        if !open.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                FieldLabel(T("report.open", open.count))
                Text(open.map { "\($0.number) \($0.title)" }.joined(separator: " · ")).lupe(.note).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Button { startWalk(inspection.carID) } label: { Text(T("report.continue")) }
                    .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
            }
        }
    }

    private func footer(_ inspection: Inspection, _ car: Car) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            LupeRule(thick: true).padding(.top, 8)
            Toggle(isOn: Binding(get: { store.car(car.id)?.compare ?? false }, set: { store.setCompared(car.id, $0) })) {
                Text(T("report.inCompare")).lupe(.body).foregroundStyle(Lupe.fg)
            }
            .tint(Lupe.ac)
            Button(role: .destructive) { confirmDelete = true } label: {
                Text(T("report.delete")).lupe(.noteStrong).foregroundStyle(Lupe.warn)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            .confirmationDialog(T("report.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("report.delete"), role: .destructive) {
                    store.deleteInspection(inspection.id)
                    dismiss()
                }
            }
        }
    }
}

/// PDF des Prüfberichts (Kern-Baustein `ReportPDF`), als Datei im Zwischenordner zum Teilen.
enum ReportExport {
    @MainActor
    static func write(inspection: Inspection, car: Car) -> URL? {
        let range = Rules.negotiation(inspection.findings, askingPrice: car.askingPrice)
        var blocks: [ReportBlock] = []
        blocks.append(.heading(T(Rules.verdict(inspection).key)))
        blocks.append(.paragraph(T(inspection.counted.count == 1 ? "report.sub.one" : "report.sub", inspection.counted.count, inspection.clearCount, inspection.photoCount)))
        blocks.append(.note(T("report.noExpertise")))
        var facts: [(String, String)] = []
        if !car.vin.isEmpty { facts.append((T("form.vin"), car.vin)) }
        if !car.firstRegistration.isEmpty { facts.append((T("form.firstReg"), car.firstRegistration)) }
        if let km = car.mileageKm { facts.append((T("form.km"), Fmt.distance(km: km))) }
        if let price = car.askingPrice { facts.append((T("form.price"), Fmt.euro(price))) }
        if range.high > 0 { facts.append((T("report.range"), Fmt.euroRange(range.low, range.high))) }
        if !facts.isEmpty { blocks.append(.keyValues(facts)) }
        let rows = inspection.counted.map { f in
            [String(f.station.number), f.title, f.confidence.title, f.discountHigh > 0 ? Fmt.euroRange(f.discountLow, f.discountHigh) : "–"]
        }
        if !rows.isEmpty {
            blocks.append(.heading(T("report.findings")))
            blocks.append(.table(ReportTable(columns: [
                .init(T("report.col.station"), share: 0.6, alignment: .right),
                .init(T("report.col.finding"), share: 3),
                .init(T("report.col.confidence"), share: 1.2),
                .init(T("report.col.euro"), share: 1.2, alignment: .right),
            ], rows: rows)))
        }
        let asks = inspection.counted.filter { !$0.question.isEmpty }
        if !asks.isEmpty {
            blocks.append(.heading(T("report.negotiation")))
            for f in asks { blocks.append(.paragraph("• " + f.question)) }
        }
        let pdf = ReportPDF(title: T("report.pdf.title", car.displayName), subtitle: Fmt.date(inspection.started),
                            blocks: blocks, footerNote: T("report.pdf.footer"))
        let safeName = car.displayName.filter { $0.isLetter || $0.isNumber }.prefix(40)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Rondaro-\(safeName).pdf")
        do {
            try pdf.data().write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}
