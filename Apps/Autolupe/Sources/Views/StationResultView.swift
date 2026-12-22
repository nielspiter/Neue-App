import SwiftUI
import PhotoCore

/// Ergebnis einer Station in drei Ebenen: Foto mit markierter Stelle, Urteil und Betrag, dann die Befunde.
/// Einzelheiten erst nach Antippen. Wird sofort in die Besichtigung übernommen; der Knopf führt nur weiter.
struct StationResultView: View {
    @Environment(GarageStore.self) private var store
    let scan: ScanResult<StationAnalysis>
    let station: StationID
    let inspectionID: UUID
    let onCorrect: ([String: String]) -> Void
    let onNext: () -> Void

    @State private var counted: Set<UUID> = []
    @State private var showCorrection = false
    /// Aufgeklappter Befund; der Ring auf dem Foto folgt ihm.
    @State private var openID: UUID?
    @State private var page = 0

    private struct ApplyKey: Equatable {
        let capture: UUID
        let output: StationAnalysis
    }

    private var inspection: Inspection? { store.inspection(inspectionID) }
    /// Ohne eingerichtete Auswertung: Beispiel dieser Station statt einer echten Antwort.
    private var output: StationAnalysis { scan.isDemo ? .sample(for: station) : scan.output }
    private var list: [Finding] { (inspection?.findings ?? []).filter { $0.station == station } }
    /// Befund, dessen Stelle markiert ist: der aufgeklappte, sonst der erste mit Fundstelle.
    private var marked: Finding? { list.first { $0.id == openID } ?? list.first { $0.spot != nil && $0.counts } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                photos
                Text(T("report.station", station.number) + " · " + station.title).lupe(.body).foregroundStyle(Lupe.mute)
                    .padding(.top, 16)
                VerdictText(text: verdict)
                    .padding(.top, 2)
                if output.isInconclusive {
                    Text(output.retakeTip).font(.body).foregroundStyle(Lupe.fg)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                } else {
                    result
                }
                Text(T(scan.isDemo ? "demo.note" : "report.basis")).lupe(.note).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
            }
            .padding(.horizontal, Lupe.margin)
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { buttons }
        .lupeScreen()
        .task(id: ApplyKey(capture: scan.captureID, output: scan.output)) { apply() }
        .sheet(isPresented: $showCorrection) {
            CorrectionSheet(title: T("result.correct.title"), fields: [], allowsFreeText: true) { changes in
                onCorrect(changes)
            }
        }
    }

    /// Ergebnis übernehmen. Zählt je Aufnahme einmal (neu auswerten derselben Fotos zählt nicht).
    private func apply() {
        let isNew = !counted.contains(scan.captureID)
        counted.insert(scan.captureID)
        store.apply(output, station: station, images: isNew ? scan.images : [], to: inspectionID,
                    isDemo: scan.isDemo, countsAnalysis: isNew)
        page = marked?.photoIndex ?? 0
        if UserDefaults.standard.bool(forKey: "shotOpenFinding") { openID = list.first?.id }
    }

    // MARK: Foto

    private var photos: some View {
        TabView(selection: $page) {
            ForEach(Array(scan.images.enumerated()), id: \.offset) { index, image in
                SpotPhoto(image: image, spot: marked?.photoIndex == index ? marked?.spot : nil)
                    .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: scan.images.count > 1 ? .always : .never))
        .frame(height: 220)
        .overlay(alignment: .topLeading) {
            if scan.isDemo { SampleTag().padding(10) }
        }
    }

    // MARK: Urteil und Befunde

    private var verdict: String {
        if output.isInconclusive { return T("result.verdict.unclear") }
        let active = list.filter(\.counts)
        if active.contains(where: { $0.severity == .critical && $0.confidence != .low }) { return T("result.verdict.workshop") }
        if active.contains(where: \.isFlag) { return T("result.verdict.flag") }
        if !active.isEmpty || !output.warningLights.isEmpty { return T("result.verdict.check") }
        return T("result.verdict.clear")
    }

    @ViewBuilder
    private var result: some View {
        let range = Rules.negotiation(list, askingPrice: nil)
        if range.high > 0 {
            AmountBlock(low: range.low, high: range.high, caption: T("report.range"))
                .padding(.top, 10)
        }
        if list.isEmpty, !output.summary.isEmpty {
            Text(output.summary).font(.body).foregroundStyle(Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
        if !list.isEmpty {
            VStack(spacing: 0) {
                ForEach(list) { finding in
                    FindingLine(finding: finding, isOpen: openID == finding.id, onTap: { toggle(finding) }) {
                        Button {
                            store.setDismissed(finding.id, in: inspectionID, !finding.dismissed)
                            Haptics.tick()
                        } label: {
                            Text(T(finding.dismissed ? "result.undismiss" : "result.dismiss"))
                                .lupe(.bodyStrong).foregroundStyle(Lupe.ac)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.top, 8)
        }
        measurements
    }

    private func toggle(_ finding: Finding) {
        withAnimation(.easeOut(duration: 0.2)) {
            openID = openID == finding.id ? nil : finding.id
            if openID != nil, let index = finding.photoIndex { page = index }
        }
    }

    @ViewBuilder
    private var measurements: some View {
        let output = output
        if output.treadFront != nil || output.treadRear != nil {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("report.tread")).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                TreadScale(front: output.treadFront, rear: output.treadRear)
            }
            .padding(.top, Lupe.groupGap)
        }
        if let km = output.odometer {
            HStack {
                Text(T("result.odometer")).font(.body).foregroundStyle(Lupe.fg)
                Spacer()
                Text(Fmt.distance(km: km)).font(.body.monospacedDigit()).foregroundStyle(Lupe.fg)
            }
            .frame(minHeight: 52)
        }
        if !output.warningLights.isEmpty {
            WarningLights(names: output.warningLights)
                .padding(.top, 16)
        }
    }

    // MARK: Knöpfe

    private var nextTitle: String {
        if let next = inspection?.nextOpen(after: station), next != station { return T("result.next", next.title) }
        return T("result.toWalk")
    }

    private var buttons: some View {
        VStack(spacing: 4) {
            if output.isInconclusive {
                Button { scan.retake() } label: { Text(T("result.retake")) }.buttonStyle(LupeButtonStyle(kind: .accent))
                Button { onNext() } label: { Text(T("result.later")) }.buttonStyle(QuietButtonStyle())
            } else {
                Button {
                    Haptics.success()
                    onNext()
                } label: { Text(nextTitle) }
                    .buttonStyle(LupeButtonStyle(kind: .accent))
                HStack(spacing: 10) {
                    Button { scan.retake() } label: { Text(T("result.retake")) }.buttonStyle(QuietButtonStyle())
                    if scan.canReanalyze, !scan.isDemo {
                        Button { showCorrection = true } label: { Text(T("result.correct")) }.buttonStyle(QuietButtonStyle())
                    }
                }
            }
        }
        .padding(.horizontal, Lupe.margin)
        .padding(.top, 10)
        .padding(.bottom, 4)
        .background(Lupe.bg)
    }
}

/// Warnleuchten, die auf dem Foto leuchten. Ob sie bei laufendem Motor ausgehen, muss vor Ort geprüft werden.
struct WarningLights: View {
    let names: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("result.warnings") + ": " + names.joined(separator: ", ")).lupe(.rowTitle).foregroundStyle(Lupe.warn)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("result.warnings.hint")).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
