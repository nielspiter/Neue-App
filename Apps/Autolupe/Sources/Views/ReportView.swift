import SwiftUI
import UIKit
import UniformTypeIdentifiers
import PhotoCore

/// Prüfbericht: Urteil, dann Fund, Spielraum und neuer Preis als ein Block. Hauptknopf sind die Fragen an den Verkäufer; ein Tipp auf
/// einen Fund zeigt Foto, Begründung und Sicherheit. Stationen, unauffällige Reifen und Kilometer
/// folgen als Zeilen mit kurzem Wert; Auffälliges steht offen da.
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
    @State private var showsTires = false
    @State private var showsMileage = false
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
        .lupeHeader { header }
        .background { SwipeBack() }
        .onDisappear { ReportExport.cleanUp() }
    }

    private var header: some View {
        let inspection = store.inspection(inspectionID)
        let car = inspection.flatMap { store.car($0.carID) }
        return PageHeader(glyph: .back, title: headerTitle(inspection, car), onLeave: { dismiss() }) {
            if let inspection, let car { shareButton(inspection, car) }
        }
    }

    private func headerTitle(_ inspection: Inspection?, _ car: Car?) -> String? {
        guard let inspection, let car else { return nil }
        return car.displayName + " · " + Fmt.dayMonthName(inspection.started)
    }

    private func shareButton(_ inspection: Inspection, _ car: Car) -> some View {
        ShareLink(item: ReportFile(inspection: inspection, car: car),
                  preview: SharePreview(T("report.pdf.title", car.displayName))) {
            Image(systemName: "square.and.arrow.up")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Lupe.fg)
                .frame(width: 44, height: 44)
                .background(Lupe.soft, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("report.share"))
    }

    private func page(_ inspection: Inspection, _ car: Car) -> some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    content(inspection, car, proxy)
                        .padding(.horizontal, Lupe.margin)
                        .padding(.top, 4)
                        .padding(.bottom, Lupe.groupGap)
                }
            }
            if !isLarge {
                // Zeilen blenden als Ganzes aus (`lupeWholeLine`); ein hoher Auslauf läge halb auf der letzten.
                questionsButton(inspection).lupeBottomBar(fade: 8)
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

    private func content(_ inspection: Inspection, _ car: Car, _ proxy: ScrollViewProxy) -> some View {
        let sums = CarSums(inspection, car)
        return VStack(alignment: .leading, spacing: 0) {
            if inspection.hasSample, !sums.hasRange { SampleTag().frame(maxWidth: .infinity, alignment: .trailing).padding(.bottom, 6) }
            TitleText(text: T(Rules.verdict(inspection, listedKm: car.mileageKm).key))
            if isLarge {
                amounts(sums, isSample: inspection.hasSample).padding(.top, 14)
                questionsButton(inspection).padding(.top, 18)
                basis("report.basis", isSample: inspection.hasSample && sums.hasRange).padding(.top, 10)
            }
            issues(inspection, car)
            if inspection.counted.isEmpty {
                if inspection.remarkCount == 0 {
                    Text(T("report.noFindings", inspection.doneCount)).font(.body).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
            } else {
                if isLarge {
                    findings(inspection, sums).padding(.top, 8)
                } else {
                    result(inspection, sums).padding(.top, 8)
                }
            }
            if !isLarge, inspection.counted.isEmpty {
                amounts(sums, isSample: inspection.hasSample).padding(.top, 12)
            }
            striking(inspection, car)
            VStack(alignment: .leading, spacing: 0) {
                LupeRule()
                stations(inspection)
                tires(inspection, proxy)
                mileage(inspection, car, proxy)
            }
            .padding(.top, 14)
            openStations(inspection)
            footer(inspection, car)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func questionsButton(_ inspection: Inspection) -> some View {
        Button {
            Haptics.tap()
            sheet = .questions
        } label: { Text(Fmt.questions(inspection.counted.filter { !$0.question.isEmpty }.count)) }
            .buttonStyle(LupeButtonStyle())
    }

    // MARK: Funde und Summe

    /// Fund, Spielraum und neuer Preis gehören zusammen: ein Block auf ruhigem Grund.
    private func result(_ inspection: Inspection, _ sums: CarSums) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            findings(inspection, sums)
            LupeRule()
            amounts(sums, isSample: inspection.hasSample).padding(.vertical, 12)
        }
        .padding(.horizontal, 16)
        .background(Lupe.soft, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    /// Ein einzelner Betrag wäre genau die große Zahl darunter; dann nennt die Zeile nur den Schaden.
    private func findings(_ inspection: Inspection, _ sums: CarSums) -> some View {
        let list = inspection.counted
        return VStack(spacing: 0) {
            ForEach(list) { finding in
                FindingRow(finding: finding, image: store.image(of: finding, in: inspection),
                           showsAmount: !(sums.hasRange && finding.amountText == sums.rangeText)) { sheet = .finding(finding.id) }
                if finding.id != list.last?.id || isLarge { LupeRule() }
            }
        }
    }

    @ViewBuilder
    private func amounts(_ sums: CarSums, isSample: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if sums.hasRange {
                AmountBlock(text: sums.rangeText, caption: isLarge ? T("report.range") : nil)
                // Wofür die Zahl steht und woher sie kommt, in einem Satz gleich darunter.
                if !isLarge { basis("report.range.basis", isSample: isSample) }
                if let asking = sums.askingText, let after = sums.afterText {
                    VStack(spacing: 4) {
                        priceRow(T("reports.row.price"), asking, isNew: false)
                        priceRow(T("report.realistic"), after, isNew: true)
                    }
                    .padding(.top, 2)
                }
            } else if let asking = sums.askingText {
                Text(T("reports.row.price") + " " + asking).font(.body.monospacedDigit()).foregroundStyle(Lupe.fg)
            }
            // Ohne Spanne bleibt der Hinweis zur KI; bei großer Schrift steht er unter dem Knopf.
            if !isLarge, !sums.hasRange { basis("report.basis", isSample: false) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Woher die Beträge kommen, bei Beispielen mit „Beispiel“ davor: ein Hinweis in einer Zeile statt zweier.
    private func basis(_ key: String, isSample: Bool) -> some View {
        let source = Text(T(key))
        let line: Text = isSample ? Text(T("demo.tag") + ". ").fontWeight(.semibold).foregroundStyle(Lupe.fg) + source : source
        return line.lupe(.note).foregroundStyle(Lupe.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// „Angebot  12.900 €“ und darunter „Angebot nach Abzug  12.000–12.400 €“; der neue Preis führt und bleibt in einer Zeile.
    private func priceRow(_ label: String, _ price: String, isNew: Bool) -> some View {
        LupeStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(label).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
            LupeSpacer()
            Text(price).font((isNew ? Font.title3.weight(.semibold) : Font.body).monospacedDigit()).foregroundStyle(Lupe.fg)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .layoutPriority(1)
        }
        .accessibilityElement(children: .combine)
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

    /// „11 Stellen ohne Fund, 12 von 12 fertig“. Ein Tipp zeigt alle zwölf; von dort lässt sich jede neu fotografieren.
    private func stations(_ inspection: Inspection) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            foldRow(Fmt.clear(inspection.clearCount), T("walk.done", inspection.doneCount), isOpen: showsStations) { showsStations.toggle() }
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

    /// Zeile zum Aufklappen: links worum es geht, rechts der kurze Wert.
    private func foldRow(_ title: String, _ value: String, isOpen: Bool, toggle: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { toggle() }
        } label: {
            HStack(spacing: 10) {
                LupeStack(spacing: 4) {
                    Text(title).font(.body.monospacedDigit()).foregroundStyle(Lupe.fg)
                    LupeSpacer()
                    Text(value).font(.body.monospacedDigit()).foregroundStyle(Lupe.mute)
                        .multilineTextAlignment(isLarge ? .leading : .trailing)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Glyph(kind: .chevron, size: 14).foregroundStyle(Lupe.mute)
                    .rotationEffect(.degrees(isOpen ? -90 : 90))
            }
            .padding(.vertical, 8)
            .frame(minHeight: 46)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T(isOpen ? "a11y.collapse" : "a11y.expand"))
    }

    // MARK: Reifen, Kilometer

    /// Kilometerstand mit der üblichen Spanne zum Alter; `nil` ohne Stand oder Erstzulassung.
    private struct Mileage {
        let km: Double
        let usual: ClosedRange<Double>
        let check: Rules.MileageCheck
    }

    private func mileageData(_ inspection: Inspection, _ car: Car) -> Mileage? {
        guard let km = inspection.odometer ?? car.mileageKm,
              let usual = Rules.usualMileage(firstRegistration: car.firstRegistrationDate, now: inspection.started) else { return nil }
        return Mileage(km: km, usual: usual, check: Rules.mileageCheck(km, usual: usual))
    }

    /// Profil, zu dem oben noch kein Hinweis steht.
    private func tread(_ inspection: Inspection) -> TreadImpression? {
        inspection.issues(at: .tires).contains(.lowTread) ? nil : inspection.tread
    }

    /// Niedriges Profil und ungewöhnliche Kilometer stehen immer offen da.
    @ViewBuilder
    private func striking(_ inspection: Inspection, _ car: Car) -> some View {
        if let tread = tread(inspection), tread != .fine {
            TreadNote(tread: tread)
                .lupeWholeLine()
                .padding(.top, 18)
        }
        if let data = mileageData(inspection, car), data.check != .usual {
            VStack(alignment: .leading, spacing: 10) {
                LupeStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(Fmt.distance(km: data.km)).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                    LupeSpacer()
                    Text(T(mileageKey(data.check))).lupe(.body).foregroundStyle(Lupe.mute)
                        .multilineTextAlignment(isLarge ? .leading : .trailing)
                }
                mileageDetail(data)
            }
            .lupeWholeLine()
            .padding(.top, 18)
        }
    }

    @ViewBuilder
    private func tires(_ inspection: Inspection, _ proxy: ScrollViewProxy) -> some View {
        if tread(inspection) == .fine {
            foldRow(T("report.tires"), T("tread.fine.short"), isOpen: showsTires) {
                showsTires.toggle()
                if showsTires { reveal("tires", proxy) }
            }
            if showsTires { TreadNote(tread: .fine).padding(.bottom, 14).id("tires") }
            LupeRule()
        }
    }

    @ViewBuilder
    private func mileage(_ inspection: Inspection, _ car: Car, _ proxy: ScrollViewProxy) -> some View {
        if let data = mileageData(inspection, car), data.check == .usual {
            foldRow(Fmt.distance(km: data.km), T(mileageKey(data.check)), isOpen: showsMileage) {
                showsMileage.toggle()
                if showsMileage { reveal("mileage", proxy) }
            }
            if showsMileage { mileageDetail(data).padding(.bottom, 14).id("mileage") }
            LupeRule()
        }
    }

    /// Skala und Faustregel; als Ganzes, damit am festen Knopf nie nur ein Rest der Skala steht.
    private func mileageDetail(_ data: Mileage) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            MileageStrip(km: data.km, usual: data.usual)
            Text(T("report.km.source", Fmt.distance(km: Rules.kmPerYear.lowerBound), Fmt.distance(km: Rules.kmPerYear.upperBound)))
                .lupe(.note).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Rollt Aufgeklapptes einmal ganz über den festen Knopf, falls es darunter läge.
    private func reveal(_ id: String, _ proxy: ScrollViewProxy) {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 250_000_000)
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { proxy.scrollTo(id) }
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
                            .overlay(alignment: .topTrailing) {
                                if inspection.record(finding.station).isDemo {
                                    SampleTag().padding(.trailing, Lupe.margin).padding(.top, 24)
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
        .overlay(alignment: .topLeading) {
            PhotoCloseButton { dismiss() }.padding(.leading, Lupe.margin).padding(.top, 16).shadow(color: .black.opacity(0.18), radius: 6)
        }
        .lupeScreen()
        // Das Foto reicht bis an den Blattrand: Blatt und Grund brauchen dieselbe Rundung, sonst steht in der Ecke eine zweite Linie.
        .presentationBackground(Lupe.bg)
        .presentationCornerRadius(28)
    }

    private func marks(_ finding: Finding) -> [SpotPhoto.Mark] {
        guard let spot = finding.spot else { return [] }
        return [SpotPhoto.Mark(id: finding.id, spot: spot, title: finding.title,
                               price: finding.discountHigh > 0 && !finding.dismissed ? finding.labelledAmount : nil)]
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
            .lupeHeader { PageHeader { dismiss() } }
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
