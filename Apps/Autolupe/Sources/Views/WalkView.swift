import SwiftUI
import PhotoCore

/// Geführter Rundgang: Das Auto zeigt, wo du stehst; jede der zwölf Stationen ist antippbar, auch übersprungene.
/// Der Hauptknopf öffnet den Foto-Ablauf des Kerns (bis zu vier Fotos je Auswertung).
struct WalkView: View {
    @Environment(CoreServices.self) private var core
    @Environment(GarageStore.self) private var store
    let inspectionID: UUID
    /// Gleich an dieser Station beginnen (Tipp auf die Karte in der Garage).
    var startAt: StationID?
    /// Schließen; `true` = danach den Bericht zeigen.
    let onClose: (Bool) -> Void

    @State private var current: StationID = .front
    @State private var scanStation: StationID?
    @State private var showCapAlert = false
    @State private var prepared = false

    private var inspection: Inspection? { store.inspection(inspectionID) }
    private var car: Car? { inspection.flatMap { store.car($0.carID) } }

    var body: some View {
        Group {
            if let inspection {
                content(inspection)
            } else {
                Color.clear.onAppear { onClose(false) }
            }
        }
        .lupeScreen()
        .onAppear {
            guard !prepared else { return }
            prepared = true
            current = startAt ?? inspection?.resumeStation ?? .front
            if UserDefaults.standard.bool(forKey: "shotScan") {
                // Nur Bildschirmfoto: die Station mit Beispielfoto auswerten.
                current = .fenderFR
                scanStation = .fenderFR
            }
        }
        .fullScreenCover(item: $scanStation) { station in
            scanFlow(station)
        }
        .alert(T("walk.cap.title"), isPresented: $showCapAlert) {
            Button(T("common.ok"), role: .cancel) {}
        } message: {
            Text(T("walk.cap.text", Rules.dailyAnalysisCap))
        }
    }

    private func content(_ inspection: Inspection) -> some View {
        VStack(spacing: 0) {
            header(inspection)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    CarMap(inspection: inspection, height: 250, current: current) { current = $0 }
                        .frame(maxWidth: .infinity)
                    Text(T("walk.station", current.number)).lupe(.body).foregroundStyle(Lupe.mute)
                        .padding(.top, 6)
                    Text(current.title).lupe(.title).foregroundStyle(Lupe.fg)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    lastResult(inspection)
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(current.tipKeys, id: \.self) { key in
                            HStack(alignment: .firstTextBaseline, spacing: 12) {
                                Circle().fill(Lupe.btn).frame(width: 6, height: 6)
                                    .alignmentGuide(.firstTextBaseline) { $0[.bottom] + 3 }
                                Text(T(key)).font(.body).foregroundStyle(Lupe.fg)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .padding(.top, 16)
                }
                .padding(.horizontal, Lupe.margin)
                .padding(.vertical, 12)
            }
            controls(inspection)
        }
    }

    // MARK: Kopf

    private func header(_ inspection: Inspection) -> some View {
        VStack(spacing: 10) {
            HStack {
                RoundIconButton(glyph: .close, label: T("walk.pause")) { onClose(false) }
                Spacer()
                Text(T("walk.done", inspection.doneCount)).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
                Spacer()
                Button {
                    store.finish(inspectionID)
                    onClose(true)
                } label: {
                    Text(T("walk.report.short")).lupe(.bodyStrong)
                        .foregroundStyle(inspection.doneCount == 0 ? Lupe.mute : Lupe.ac)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(inspection.doneCount == 0)
                .accessibilityLabel(T("walk.report"))
            }
            ProgressLine(done: inspection.doneCount, total: StationID.allCases.count)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, Lupe.margin)
        .padding(.top, 6)
    }

    // MARK: Letzte Auswertung

    @ViewBuilder
    private func lastResult(_ inspection: Inspection) -> some View {
        if let text = StationText.lastResult(inspection, current) {
            Text(text).lupe(.body).foregroundStyle(inspection.state(current) == .flag ? Lupe.warn : Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
    }

    // MARK: Knöpfe unten: eine Hauptaktion, eine leise zweite

    @ViewBuilder
    private func controls(_ inspection: Inspection) -> some View {
        let done = inspection.record(current).done
        let next = inspection.nextOpen(after: current)
        VStack(spacing: 4) {
            if done {
                if let next {
                    primary(T("result.next", next.title)) { current = next }
                } else {
                    primary(T("walk.report")) {
                        store.finish(inspectionID)
                        Haptics.success()
                        onClose(true)
                    }
                }
                Button { open(current) } label: { Text(T("walk.again")) }.buttonStyle(QuietButtonStyle())
            } else {
                Button { open(current) } label: {
                    HStack(spacing: 10) {
                        Glyph(kind: .camera, size: 20)
                        Text(T("walk.shoot"))
                    }
                }
                .buttonStyle(LupeButtonStyle(kind: .accent))
                .accessibilityLabel(T("walk.shoot.a11y", current.number, current.title))
                Button {
                    skip()
                } label: { Text(T("walk.skip")) }
                    .buttonStyle(QuietButtonStyle())
            }
        }
        .padding(.horizontal, Lupe.margin)
        .padding(.top, 10)
        .padding(.bottom, 4)
        .background(Lupe.bg)
    }

    private func primary(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { Text(title) }.buttonStyle(LupeButtonStyle(kind: .accent))
    }

    // MARK: Ablauf

    private func advance() {
        guard let next = store.inspection(inspectionID)?.nextOpen(after: current) else { return }
        current = next
    }

    /// Überspringen; war es die letzte offene Station, geht es zum Bericht statt stehen zu bleiben.
    private func skip() {
        store.skip(current, in: inspectionID)
        Haptics.tick()
        switch store.inspection(inspectionID)?.stepAfterSkipping(current) ?? .close {
        case .station(let next):
            current = next
        case .report:
            store.finish(inspectionID)
            onClose(true)
        case .close:
            onClose(false)
        }
    }

    private func open(_ station: StationID) {
        // Faire Grenze (Kosten je Tag), auch gratis: Unklare Fotos verbrauchen keinen Gratis-Versuch, kosten aber.
        let isFree = store.isFree(inspectionID, station: station)
        if isFree || core.purchases.hasAccess, store.isOverDailyCap {
            showCapAlert = true
            return
        }
        Haptics.tap()
        scanStation = station
    }

    private func scanFlow(_ station: StationID) -> some View {
        let isFree = store.isFree(inspectionID, station: station)
        return ScanFlowView<StationAnalysis, StationResultView>(
            config: AppRecipe.scanConfig(station: station, car: car, isFree: isFree),
            countsAsScan: { $0.isVehicle },
            rejection: { output in
                output.isVehicle ? nil : ScanRejection(tip: output.retakeTip.isEmpty ? T("scan.reject") : output.retakeTip)
            },
            onClose: { scanStation = nil }
        ) { scan in
            StationResultView(
                scan: scan,
                station: station,
                inspectionID: inspectionID,
                onCorrect: scan.reanalyze,
                onNext: {
                    scan.close()
                    current = station
                    advance()
                }
            )
        }
    }
}
