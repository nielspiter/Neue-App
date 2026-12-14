import SwiftUI
import PhotoCore

/// Ergebnis einer Station. Wird sofort in die Besichtigung übernommen (eine bezahlte Auswertung geht nie verloren);
/// der Knopf führt nur zur nächsten Station.
struct StationResultView: View {
    @Environment(GarageStore.self) private var store
    let scan: ScanResult<StationAnalysis>
    let station: StationID
    let inspectionID: UUID
    let onCorrect: ([String: String]) -> Void
    let onNext: () -> Void

    @State private var counted: Set<UUID> = []
    @State private var showCorrection = false

    private struct ApplyKey: Equatable {
        let capture: UUID
        let output: StationAnalysis
    }

    private var inspection: Inspection? { store.inspection(inspectionID) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    LupeHeader(label: T("result.label", station.number), title: station.title)
                    if scan.isDemo { DemoPill() }
                    photos
                    if !scan.output.summary.isEmpty {
                        Text(scan.output.summary).lupe(.body).foregroundStyle(Lupe.fg)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    findings
                    measurements
                    if let question = scan.question, !scan.output.answer.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            FieldLabel(question)
                            Text(scan.output.answer).lupe(.body).foregroundStyle(Lupe.fg)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    SourceNote(.estimated)
                    Text(T("report.noExpertise")).lupe(.note).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    buttons
                }
                .padding(Lupe.margin)
            }
            .lupeScreen()
            .toolbar(.hidden, for: .navigationBar)
        }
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
        store.apply(scan.output, station: station, images: isNew ? scan.images : [], to: inspectionID,
                    isDemo: scan.isDemo, countsAnalysis: isNew)
    }

    private var photos: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(Array(scan.images.enumerated()), id: \.offset) { _, image in
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 96, height: 72)
                        .clipped()
                        .overlay(Rectangle().strokeBorder(Lupe.line, lineWidth: 1))
                        .accessibilityHidden(true)
                }
            }
        }
    }

    @ViewBuilder
    private var findings: some View {
        let list = (inspection?.findings ?? []).filter { $0.station == station }
        if list.isEmpty {
            HStack(alignment: .top, spacing: 8) {
                Glyph(kind: .check, size: 18).foregroundStyle(Lupe.fg)
                Text(T("result.clear")).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            VStack(alignment: .leading, spacing: 10) {
                FieldLabel(T("result.findings", list.filter(\.counts).count))
                ForEach(list) { finding in
                    VStack(alignment: .leading, spacing: 6) {
                        FindingRow(finding: finding)
                            .opacity(finding.dismissed ? 0.45 : 1)
                        if !finding.question.isEmpty, !finding.dismissed {
                            ReasonRow(T("result.ask", finding.question), because: "")
                        }
                        Button {
                            store.setDismissed(finding.id, in: inspectionID, !finding.dismissed)
                            Haptics.tick()
                        } label: {
                            Text(T(finding.dismissed ? "result.undismiss" : "result.dismiss"))
                                .lupe(.noteStrong).underline()
                                .foregroundStyle(Lupe.fg)
                                .frame(minHeight: 44)
                        }
                        .buttonStyle(.plain)
                        LupeRule()
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var measurements: some View {
        let output = scan.output
        if output.treadFront != nil || output.treadRear != nil {
            VStack(alignment: .leading, spacing: 6) {
                FieldLabel(T("report.tread"))
                TreadScale(front: output.treadFront, rear: output.treadRear)
            }
        }
        if let km = output.odometer {
            HStack {
                FieldLabel(T("result.odometer"))
                Spacer()
                Text(Fmt.distance(km: km)).lupe(.mono).foregroundStyle(Lupe.fg)
            }
        }
        if !output.warningLights.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                FieldLabel(T("result.warnings"))
                Text(output.warningLights.joined(separator: " · ")).lupe(.bodyStrong).foregroundStyle(Lupe.warn)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var nextTitle: String {
        if let next = inspection?.nextOpen(after: station) {
            return T("result.next", next.number, next.title)
        }
        return T("result.toReport")
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            Button {
                Haptics.success()
                onNext()
            } label: { Text(nextTitle) }
                .buttonStyle(LupeButtonStyle(kind: .accent))
            HStack(spacing: 10) {
                Button { scan.retake() } label: { Text(T("result.retake")) }
                    .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
                if scan.canReanalyze {
                    Button { showCorrection = true } label: { Text(T("result.correct")) }
                        .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
                }
            }
        }
        .padding(.top, 6)
    }
}
