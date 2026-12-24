import SwiftUI
import UIKit
import UniformTypeIdentifiers
import PhotoCore

/// Prüfbericht in drei Ebenen: Urteil, Spanne, Befunde in zwei Zeilen. Begründung, Sicherheit und Foto nach Antippen,
/// danach Reifen, Kilometer und offene Stationen. Der Hinweis „kein Gutachten“ steht einmal am Ende.
struct ReportView: View {
    @Environment(GarageStore.self) private var store
    let inspectionID: UUID
    /// Diesen Rundgang fortsetzen (Rundgang-ID).
    let resumeWalk: (UUID, StationID?) -> Void

    @State private var openID: UUID?
    @State private var showQuestions = false
    @State private var confirmDelete = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if let inspection = store.inspection(inspectionID), let car = store.car(inspection.carID) {
                content(inspection, car)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            ShareLink(item: ReportFile(inspection: inspection, car: car),
                                      preview: SharePreview(T("report.pdf.title", car.displayName))) {
                                Image(systemName: "square.and.arrow.up")
                            }
                            .tint(Lupe.fg)
                            .accessibilityLabel(T("report.share"))
                        }
                    }
            } else {
                Text(T("report.missing")).lupe(.body).foregroundStyle(Lupe.mute).padding()
            }
        }
        .lupeScreen()
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { ReportExport.cleanUp() }
    }

    private func content(_ inspection: Inspection, _ car: Car) -> some View {
        let range = Rules.negotiation(inspection.findings, askingPrice: car.askingPrice)
        let counted = inspection.counted
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                LupeStack(spacing: 8) {
                    Text(car.displayName + " · " + Fmt.dayMonth(inspection.started)).lupe(.body).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    if inspection.hasSample { SampleTag() }
                }
                VerdictText(text: T(Rules.verdict(inspection, listedKm: car.mileageKm).key))
                    .padding(.top, 4)
                if range.high > 0 {
                    AmountBlock(low: range.low, high: range.high, caption: T("report.range"))
                        .padding(.top, 12)
                } else if inspection.remarkCount == 0 {
                    Text(T("report.noFindings", inspection.doneCount)).font(.body).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
                findings(counted, inspection)
                    .padding(.top, 10)
                facts(inspection, car, range)
                openStations(inspection)
                questions(counted)
                measurements(inspection, car)
                footer(inspection, car)
            }
            .padding(.horizontal, Lupe.margin)
            .padding(.top, 4)
            .padding(.bottom, Lupe.groupGap)
        }
        .onAppear {
            if UserDefaults.standard.bool(forKey: "shotOpenFinding") { openID = counted.first { $0.photoIndex != nil }?.id }
        }
    }

    // MARK: Befunde

    private func findings(_ counted: [Finding], _ inspection: Inspection) -> some View {
        VStack(spacing: 0) {
            ForEach(counted) { finding in
                FindingLine(finding: finding, isOpen: openID == finding.id, onTap: {
                    withAnimation(.easeOut(duration: 0.2)) { openID = openID == finding.id ? nil : finding.id }
                }) {
                    if let image = photo(finding, inspection) {
                        SpotPhoto(image: image, spot: finding.spot, height: 190)
                    }
                }
            }
        }
    }

    /// Foto mit der Fundstelle, sonst das erste Foto der Station.
    private func photo(_ finding: Finding, _ inspection: Inspection) -> UIImage? {
        let names = inspection.record(finding.station).photos
        let index = finding.photoIndex ?? 0
        guard names.indices.contains(index) else { return nil }
        return store.image(names[index], inspectionID: inspection.id)
    }

    // MARK: Was sonst wichtig ist

    @ViewBuilder
    private func facts(_ inspection: Inspection, _ car: Car, _ range: (low: Double, high: Double)) -> some View {
        if range.high > 0, let after = Rules.realisticPrice(askingPrice: car.askingPrice, range: range) {
            LupeStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(T("report.realistic")).font(.body).foregroundStyle(Lupe.fg)
                LupeSpacer()
                Text(Fmt.euroRange(after.low, after.high)).font(.body.weight(.semibold).monospacedDigit()).foregroundStyle(Lupe.fg)
            }
            .frame(minHeight: 52)
            .accessibilityElement(children: .combine)
        }
        if !inspection.record(.interior).warningLights.isEmpty {
            WarningLights(inspectionID: inspection.id).padding(.top, 16)
        }
        if let read = inspection.odometer, let listed = car.mileageKm, Rules.odometerConflict(read: read, listed: listed) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("report.odometer.conflict", Fmt.distance(km: read), Fmt.distance(km: listed))).lupe(.rowTitle).foregroundStyle(Lupe.warn)
                Text(T("report.odometer.hint")).lupe(.body).foregroundStyle(Lupe.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 16)
        }
    }

    @ViewBuilder
    private func openStations(_ inspection: Inspection) -> some View {
        let open = StationID.allCases.filter { !inspection.record($0).done }
        if !open.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text(T(open.count == 1 ? "report.open.one" : "report.open", open.count)).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                Text(open.map(\.title).joined(separator: ", ")).lupe(.body).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Button { resumeWalk(inspection.id, open.first) } label: { Text(T("report.continue")) }
                    .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
                    .padding(.top, 4)
            }
            .padding(.top, Lupe.groupGap)
        }
    }

    @ViewBuilder
    private func questions(_ counted: [Finding]) -> some View {
        let asks = counted.map(\.question).filter { !$0.isEmpty }
        if !asks.isEmpty {
            DisclosureGroup(isExpanded: $showQuestions) {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(asks, id: \.self) { question in
                        Text(question).font(.body).foregroundStyle(Lupe.fg)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 8)
            } label: {
                Text(T("report.negotiation")).lupe(.rowTitle).foregroundStyle(Lupe.fg).frame(minHeight: 44)
            }
            .tint(Lupe.mute)
            .padding(.top, Lupe.groupGap - 12)
        }
    }

    // MARK: Reifen, Kilometer

    @ViewBuilder
    private func measurements(_ inspection: Inspection, _ car: Car) -> some View {
        if inspection.treadFront != nil || inspection.treadRear != nil {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("report.tread")).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                TreadScale(front: inspection.treadFront, rear: inspection.treadRear)
            }
            .padding(.top, Lupe.groupGap)
        }
        let km = inspection.odometer ?? car.mileageKm
        if let km, let usual = Rules.usualMileage(firstRegistration: car.firstRegistrationDate, now: inspection.started) {
            VStack(alignment: .leading, spacing: 10) {
                LupeStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(Fmt.distance(km: km)).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                    LupeSpacer()
                    Text(T(mileageKey(Rules.mileageCheck(km, usual: usual)))).lupe(.body).foregroundStyle(Lupe.mute)
                        .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                }
                MileageStrip(km: km, usual: usual)
                Text(T("report.km.source", Fmt.distance(km: Rules.kmPerYear.lowerBound), Fmt.distance(km: Rules.kmPerYear.upperBound)))
                    .lupe(.note).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, Lupe.groupGap)
        }
    }

    private func mileageKey(_ check: Rules.MileageCheck) -> String {
        switch check {
        case .low: return "report.km.low"
        case .usual: return "report.km.ok"
        case .high: return "report.km.high"
        }
    }

    // MARK: Ende

    private func footer(_ inspection: Inspection, _ car: Car) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(isOn: Binding(get: { store.car(car.id)?.compare ?? false }, set: { store.setCompared(car.id, $0) })) {
                Text(T("report.inCompare")).font(.body).foregroundStyle(Lupe.fg)
            }
            .tint(Lupe.btn)
            .frame(minHeight: 52)
            Button(role: .destructive) { confirmDelete = true } label: {
                Text(T("report.delete")).font(.body).foregroundStyle(Lupe.warn)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .confirmationDialog(T("report.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("report.delete"), role: .destructive) {
                    dismiss()
                    store.deleteInspection(inspection.id)
                }
            }
            Text(T(inspection.hasSample ? "demo.note" : "report.noExpertise")).lupe(.note).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
        .padding(.top, Lupe.groupGap)
    }
}

/// PDF zum Teilen. Es entsteht erst, wenn wirklich geteilt wird.
struct ReportFile: Transferable, Sendable {
    let inspection: Inspection
    let car: Car

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .pdf) { file in
            let url = try await MainActor.run { try ReportExport.write(inspection: file.inspection, car: file.car) }
            return SentTransferredFile(url)
        }
    }
}

/// Inhalt und Datei des Prüfberichts (Kern-Baustein `ReportPDF`). Die Datei liegt nur kurz im Zwischenordner.
enum ReportExport {
    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("Pruefberichte", isDirectory: true) }

    /// Geteilte Dateien wegräumen: beim Start, beim Verlassen des Berichts und bei „Alle Daten löschen“.
    static func cleanUp() { try? FileManager.default.removeItem(at: folder) }

    static func blocks(inspection: Inspection, car: Car) -> [ReportBlock] {
        let range = Rules.negotiation(inspection.findings, askingPrice: car.askingPrice)
        var blocks: [ReportBlock] = [.heading(T(Rules.verdict(inspection, listedKm: car.mileageKm).key))]
        if inspection.hasSample { blocks.append(.note(T("demo.note"))) }
        for issue in inspection.issues { blocks.append(.paragraph(issue.text)) }
        var facts: [(String, String)] = [(T("ms.walk"), T("walk.done", inspection.doneCount))]
        if range.high > 0 { facts.append((T("report.range"), Fmt.euroRange(range.low, range.high))) }
        if !car.vin.isEmpty { facts.append((T("form.vin"), car.vin)) }
        if !car.firstRegistration.isEmpty { facts.append((T("form.firstReg"), car.firstRegistration)) }
        if let km = car.mileageKm { facts.append((T("pdf.km.listing"), Fmt.distance(km: km))) }
        if let km = inspection.odometer { facts.append((T("result.odometer"), Fmt.distance(km: km))) }
        if let price = car.askingPrice { facts.append((T("form.price"), Fmt.euro(price))) }
        let tread = [inspection.treadFront.map { T("report.tread.front", Fmt.mm($0)) }, inspection.treadRear.map { T("report.tread.rear", Fmt.mm($0)) }]
            .compactMap { $0 }
        if !tread.isEmpty { facts.append((T("report.tread"), tread.joined(separator: ", "))) }
        if !inspection.warningLights.isEmpty { facts.append((T("result.warnings"), inspection.warningLights.joined(separator: ", "))) }
        blocks.append(.keyValues(facts))
        let rows = inspection.counted.map { f in
            [f.station.title, f.reason.isEmpty ? f.title : f.title + ". " + f.reason, f.confidence.title,
             f.discountHigh > 0 ? Fmt.euroRange(f.discountLow, f.discountHigh) : "–"]
        }
        if !rows.isEmpty {
            blocks.append(.heading(T("report.findings")))
            blocks.append(.table(ReportTable(columns: [
                .init(T("report.col.station"), share: 1.3),
                .init(T("report.col.finding"), share: 3),
                .init(T("report.col.confidence"), share: 1),
                .init(T("report.col.euro"), share: 1.1, alignment: .right),
            ], rows: rows)))
        }
        let asks = inspection.counted.map(\.question).filter { !$0.isEmpty }
        if !asks.isEmpty {
            blocks.append(.heading(T("report.negotiation")))
            for question in asks { blocks.append(.paragraph("• " + question)) }
        }
        let open = StationID.allCases.filter { !inspection.record($0).done }
        if !open.isEmpty {
            blocks.append(.heading(T(open.count == 1 ? "report.open.one" : "report.open", open.count)))
            blocks.append(.paragraph(open.map(\.title).joined(separator: ", ")))
        }
        blocks.append(.note(T("report.noExpertise")))
        return blocks
    }

    static func write(inspection: Inspection, car: Car) throws -> URL {
        let pdf = ReportPDF(title: T("report.pdf.title", car.displayName), subtitle: Fmt.date(inspection.started),
                            blocks: blocks(inspection: inspection, car: car), footerNote: T("report.pdf.footer"))
        cleanUp()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let safeName = car.displayName.filter { $0.isLetter || $0.isNumber }.prefix(40)
        let url = folder.appendingPathComponent("Rondaro-\(safeName).pdf")
        try pdf.data().write(to: url, options: [.atomic, .completeFileProtection])
        return url
    }
}
