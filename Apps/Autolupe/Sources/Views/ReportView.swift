import SwiftUI
import UIKit
import UniformTypeIdentifiers
import PhotoCore

/// Prüfbericht: Urteil, Funde mit Foto und Betrag, darunter die Summe. Hauptknopf sind die Fragen an den Verkäufer; ein Tipp auf
/// einen Fund zeigt Foto, Begründung und Sicherheit. Stationen, Reifen und Kilometer folgen darunter.
struct ReportView: View {
    @Environment(GarageStore.self) private var store
    let inspectionID: UUID
    /// Diesen Rundgang fortsetzen (Rundgang-ID).
    let resumeWalk: (UUID, StationID?) -> Void

    private enum Sheet: Identifiable {
        case finding(UUID)
        case questions

        var id: String {
            switch self {
            case .finding(let id): return id.uuidString
            case .questions: return "questions"
            }
        }
    }

    @State private var sheet: Sheet?
    @State private var showsStations = false
    @State private var confirmDelete = false
    @State private var prepared = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if let inspection = store.inspection(inspectionID), let car = store.car(inspection.carID) {
                page(inspection, car)
            } else {
                Text(T("report.missing")).lupe(.body).foregroundStyle(Lupe.mute).padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .lupeScreen()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .onDisappear { ReportExport.cleanUp() }
    }

    private func page(_ inspection: Inspection, _ car: Car) -> some View {
        ScrollView {
            content(inspection, car)
                .padding(.horizontal, Lupe.margin)
                .padding(.top, 4)
                .padding(.bottom, Lupe.groupGap)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isLarge {
                questionsButton(inspection).lupeBottomBar()
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(car.displayName + " · " + Fmt.dayMonthName(inspection.started)).lupe(.body).foregroundStyle(Lupe.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
            }
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: ReportFile(inspection: inspection, car: car),
                          preview: SharePreview(T("report.pdf.title", car.displayName))) {
                    Image(systemName: "square.and.arrow.up")
                }
                .tint(Lupe.fg)
                .accessibilityLabel(T("report.share"))
            }
        }
        .sheet(item: $sheet) { item in
            switch item {
            case .finding(let id): FindingSheet(inspectionID: inspectionID, findingID: id)
            case .questions: QuestionsSheet(findings: inspection.counted)
            }
        }
        .onAppear {
            guard !prepared else { return }
            prepared = true
            // Nur Bildschirmfotos: ersten Fund oder die Fragen gleich öffnen.
            if UserDefaults.standard.bool(forKey: "shotOpenFinding") {
                if let first = inspection.counted.first { sheet = .finding(first.id) }
            } else if UserDefaults.standard.bool(forKey: "shotQuestions") {
                sheet = .questions
            }
        }
    }

    // MARK: Aufbau

    private func content(_ inspection: Inspection, _ car: Car) -> some View {
        let sums = CarSums(inspection, car)
        return VStack(alignment: .leading, spacing: 0) {
            if inspection.hasSample, isLarge || !sums.hasRange { SampleTag().padding(.bottom, 6) }
            TitleText(text: T(Rules.verdict(inspection, listedKm: car.mileageKm).key))
            if isLarge {
                amounts(sums).padding(.top, 14)
                questionsButton(inspection).padding(.top, 18)
                basis.padding(.top, 10)
                counts(inspection).padding(.top, 14)
            } else {
                counts(inspection).padding(.top, 4)
            }
            issues(inspection, car)
            if inspection.counted.isEmpty {
                if inspection.remarkCount == 0 {
                    Text(T("report.noFindings", inspection.doneCount)).font(.body).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
            } else {
                findings(inspection).padding(.top, 8)
            }
            if !isLarge {
                if sums.hasRange {
                    Rectangle().fill(Lupe.fg).frame(height: 2).accessibilityHidden(true)
                        .padding(.top, 8)
                }
                amounts(sums).padding(.top, 12)
                    .overlay(alignment: .topTrailing) {
                        // Neben der Summe: Dort zählt am meisten, dass sie nur ein Beispiel ist.
                        if inspection.hasSample, sums.hasRange { SampleTag().padding(.top, 28) }
                    }
            }
            stations(inspection).padding(.top, 14)
            openStations(inspection)
            measurements(inspection, car)
            footer(inspection, car)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „3 Funde · 10 Stellen ohne Fund“; bei Beispielen gleich darunter, dass die Bilder nachgestellt sind.
    private func counts(_ inspection: Inspection) -> some View {
        let parts = [inspection.remarkCount > 0 ? Fmt.findings(inspection.remarkCount) : nil, Fmt.clear(inspection.clearCount)]
        return VStack(alignment: .leading, spacing: 4) {
            Text(parts.compactMap { $0 }.joined(separator: " · ")).lupe(.body)
            if inspection.hasSample { Text(T("demo.note")).lupe(.note) }
        }
        .foregroundStyle(Lupe.mute)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func questionsButton(_ inspection: Inspection) -> some View {
        Button {
            Haptics.tap()
            sheet = .questions
        } label: { Text(Fmt.questions(inspection.counted.filter { !$0.question.isEmpty }.count)) }
            .buttonStyle(LupeButtonStyle())
    }

    // MARK: Funde und Summe

    private func findings(_ inspection: Inspection) -> some View {
        let list = inspection.counted
        return VStack(spacing: 0) {
            ForEach(list) { finding in
                FindingRow(finding: finding, image: store.image(of: finding, in: inspection)) { sheet = .finding(finding.id) }
                if finding.id != list.last?.id || isLarge { LupeRule() }
            }
        }
    }

    @ViewBuilder
    private func amounts(_ sums: CarSums) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if sums.hasRange {
                AmountBlock(text: sums.rangeText, caption: T("report.range"))
                // Die Spanne bleibt in einer Zeile zusammen.
                if let asking = sums.askingText, let after = sums.afterText?.replacingOccurrences(of: "–", with: "\u{2060}–\u{2060}") {
                    Text(afterLine(asking, after)).font(.body.monospacedDigit()).foregroundStyle(Lupe.fg)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else if let asking = sums.askingText {
                Text(T("reports.row.price") + " " + asking).font(.body.monospacedDigit()).foregroundStyle(Lupe.fg)
            }
            // Woher die Beträge kommen, steht gleich bei ihnen; bei großer Schrift unter dem Knopf.
            if !isLarge { basis }
        }
        // Volle Breite: Das Schild „Beispiel“ daneben rückte sonst über die Summe.
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var basis: some View {
        Text(T("report.basis")).lupe(.note).foregroundStyle(Lupe.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// „Angebot 12.900 €, danach 12.050–12.450 €“, der neue Preis halbfett.
    private func afterLine(_ asking: String, _ after: String) -> AttributedString {
        var line = AttributedString(T("report.after", asking, after))
        let bold: Font = .body.weight(.semibold).monospacedDigit()
        if let range = line.range(of: after) { line[range].font = bold }
        return line
    }

    // MARK: Auffällige Messwerte

    @ViewBuilder
    private func issues(_ inspection: Inspection, _ car: Car) -> some View {
        if !inspection.record(.interior).warningLights.isEmpty {
            WarningLights(inspectionID: inspection.id).padding(.top, 14)
        }
        if let read = inspection.odometer, let listed = car.mileageKm, Rules.odometerConflict(read: read, listed: listed) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("report.odometer.conflict", Fmt.distance(km: read), Fmt.distance(km: listed))).lupe(.rowTitle).foregroundStyle(Lupe.warn)
                Text(T("report.odometer.hint")).lupe(.body).foregroundStyle(Lupe.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 14)
        }
        if inspection.issues(at: .tires).contains(.lowTread) {
            TreadNote(tread: .veryLow).padding(.top, 14)
        }
    }

    // MARK: Stationen

    /// „Rundgang, 12 von 12 fertig“. Ein Tipp zeigt alle zwölf; von dort lässt sich jede neu fotografieren.
    private func stations(_ inspection: Inspection) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            LupeRule()
            Button {
                Haptics.tick()
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { showsStations.toggle() }
            } label: {
                HStack(spacing: 10) {
                    LupeStack(spacing: 4) {
                        Text(T("ms.walk")).font(.body).foregroundStyle(Lupe.fg)
                        LupeSpacer()
                        Text(T("walk.done", inspection.doneCount)).font(.body.monospacedDigit()).foregroundStyle(Lupe.mute)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Glyph(kind: .chevron, size: 14).foregroundStyle(Lupe.mute)
                        .rotationEffect(.degrees(showsStations ? -90 : 90))
                }
                .padding(.vertical, 8)
                .frame(minHeight: 46)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T(showsStations ? "a11y.collapse" : "a11y.expand"))
            if showsStations {
                ForEach(StationID.allCases) { station in
                    LinkRow(title: "\(station.number)  " + station.title, value: inspection.state(station).title) {
                        resumeWalk(inspection.id, station)
                    }
                }
                // Hinweise ohne Betrag und Funde, die nicht mitzählen: hier wieder zurückzuholen.
                ForEach(inspection.findings.filter { !$0.counts }) { finding in
                    LinkRow(title: finding.title, value: finding.amountText) { sheet = .finding(finding.id) }
                }
            }
            LupeRule()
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

    // MARK: Reifen, Kilometer

    @ViewBuilder
    private func measurements(_ inspection: Inspection, _ car: Car) -> some View {
        // Steht oben schon ein Hinweis zum Profil, dann nicht noch einmal.
        if let tread = inspection.tread, !inspection.issues(at: .tires).contains(.lowTread) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("report.tread")).lupe(.note).foregroundStyle(Lupe.mute)
                TreadNote(tread: tread)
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
                        .multilineTextAlignment(isLarge ? .leading : .trailing)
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
            Text(T("report.noExpertise")).lupe(.note).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
        .padding(.top, Lupe.groupGap)
    }
}

// MARK: - Blätter über dem Bericht

/// Ein Fund mit Foto, Begründung und der Frage dazu; hier lässt er sich auch aus der Rechnung nehmen.
private struct FindingSheet: View {
    @Environment(GarageStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let inspectionID: UUID
    let findingID: UUID

    var body: some View {
        let inspection = store.inspection(inspectionID)
        let finding = inspection?.findings.first { $0.id == findingID }
        ScrollView {
            if let inspection, let finding {
                VStack(alignment: .leading, spacing: 0) {
                    if let image = store.image(of: finding, in: inspection) {
                        SpotPhoto(image: image, marks: marks(finding), selected: finding.id)
                            .frame(height: 320)
                            .overlay(alignment: .bottomLeading) {
                                if inspection.record(finding.station).isDemo {
                                    SampleTag().padding(.leading, Lupe.margin).padding(.bottom, 12)
                                }
                            }
                    } else {
                        Color.clear.frame(height: 60)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        FindingWords(finding: finding)
                        Button {
                            store.setDismissed(finding.id, in: inspectionID, !finding.dismissed)
                            Haptics.tick()
                        } label: { Text(T(finding.dismissed ? "result.undismiss" : "result.dismiss")) }
                            .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
                            .padding(.top, 20)
                        Text(T(inspection.record(finding.station).isDemo ? "demo.note" : "report.basis")).lupe(.note).foregroundStyle(Lupe.mute)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 14)
                    }
                    .padding(Lupe.margin)
                }
            }
        }
        .overlay(alignment: .topTrailing) {
            PhotoCloseButton { dismiss() }.padding(16).shadow(color: .black.opacity(0.18), radius: 6)
        }
        .lupeScreen()
    }

    private func marks(_ finding: Finding) -> [SpotPhoto.Mark] {
        guard let spot = finding.spot else { return [] }
        return [SpotPhoto.Mark(id: finding.id, spot: spot, title: finding.title,
                               price: finding.discountHigh > 0 && !finding.dismissed ? finding.amountText : nil)]
    }
}

/// Fragen an den Verkäufer: erst die zu den Funden, dann die allgemeinen aus der Checkliste. Lässt sich als Text teilen.
struct QuestionsSheet: View {
    let findings: [Finding]
    @Environment(\.dismiss) private var dismiss

    private var asked: [Finding] { findings.filter { !$0.question.isEmpty } }

    /// Text zum Verschicken, eine Frage je Zeile.
    static func text(_ findings: [Finding]) -> String {
        (findings.map(\.question).filter { !$0.isEmpty } + general).map { "• " + $0 }.joined(separator: "\n")
    }

    static var general: [String] { Checklist.questions.itemKeys.map { T($0 + ".d") } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TitleText(text: T("report.negotiation")).padding(.bottom, 8)
                    ForEach(asked) { finding in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(finding.title).lupe(.body).foregroundStyle(Lupe.mute)
                            Text(finding.question).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 12)
                        .accessibilityElement(children: .combine)
                        LupeRule()
                    }
                    Text(T("ask.general")).lupe(.head).foregroundStyle(Lupe.fg)
                        .padding(.top, asked.isEmpty ? 8 : Lupe.groupGap)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Self.general, id: \.self) { question in
                        Text(question).font(.body).foregroundStyle(Lupe.fg)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.vertical, 10)
                    }
                    ShareLink(item: Self.text(findings)) { Text(T("ask.share")) }
                        .buttonStyle(LupeButtonStyle())
                        .padding(.top, 16)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Lupe.margin)
                .padding(.bottom, Lupe.groupGap)
            }
            .lupeScreen()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }.tint(Lupe.fg)
                }
            }
        }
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
        let sums = CarSums(inspection, car)
        var blocks: [ReportBlock] = [.heading(T(Rules.verdict(inspection, listedKm: car.mileageKm).key))]
        if inspection.hasSample { blocks.append(.note(T("demo.note"))) }
        for issue in inspection.issues { blocks.append(.paragraph(issue.text)) }
        var facts: [(String, String)] = [(T("ms.walk"), T("walk.done", inspection.doneCount))]
        if sums.hasRange { facts.append((T("report.range"), sums.rangeText)) }
        if !car.vin.isEmpty { facts.append((T("form.vin"), car.vin)) }
        if !car.firstRegistration.isEmpty { facts.append((T("form.firstReg"), car.firstRegistration)) }
        if let km = car.mileageKm { facts.append((T("pdf.km.listing"), Fmt.distance(km: km))) }
        if let km = inspection.odometer { facts.append((T("result.odometer"), Fmt.distance(km: km))) }
        if let asking = sums.askingText { facts.append((T("reports.row.price"), asking)) }
        if sums.hasRange, let after = sums.afterText { facts.append((T("report.realistic"), after)) }
        // Ein Foto ist keine Messung: nur der Eindruck, nie ein Wert.
        if let tread = inspection.tread { facts.append((T("report.tread"), T(tread.key))) }
        if !inspection.warningLights.isEmpty { facts.append((T("result.warnings"), inspection.warningLights.joined(separator: ", "))) }
        blocks.append(.keyValues(facts))
        let rows: [[String]] = inspection.counted.map { f in
            [f.station.title, line(f), f.confidence.title,
             f.discountHigh > 0 ? f.amountText : "–"]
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

    /// „Delle über dem Radlauf. Der Lichtreflex knickt hier ab. (Ausbeulen ohne Lackieren)“
    private static func line(_ f: Finding) -> String {
        var text = f.title
        if !f.reason.isEmpty { text += ". " + f.reason }
        if let work = f.work { text += " (" + work + ")" }
        return text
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
