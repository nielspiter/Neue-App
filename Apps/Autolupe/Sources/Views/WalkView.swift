import SwiftUI
import PhotoCore

/// Geführter Rundgang mit 12 Foto-Stationen (Platz 1 „Sucher mit Lagekarte“, `entwuerfe/bilder/rundgang-2.jpg`).
/// Jede Station öffnet den Foto-Ablauf des Kerns (bis zu vier Fotos je Auswertung).
struct WalkView: View {
    @Environment(CoreServices.self) private var core
    @Environment(GarageStore.self) private var store
    let inspectionID: UUID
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
            current = inspection?.nextOpen(after: nil) ?? .front
            if UserDefaults.standard.bool(forKey: "shotScan") { scanStation = current }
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
            viewfinder(inspection)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    StationStrip(inspection: inspection, current: current)
                    HStack {
                        Text(T("walk.done", inspection.doneCount)).lupe(.monoSmall)
                        Spacer()
                        Text(T("walk.left", remainingMinutes(inspection))).lupe(.monoSmall)
                    }
                    .foregroundStyle(Lupe.mute)
                    FieldLabel(T("walk.lookFor"))
                    ForEach(Array(current.tipKeys.enumerated()), id: \.offset) { index, key in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("\(index + 1)").lupe(.noteStrong).foregroundStyle(Lupe.ac)
                            Text(T(key)).lupe(.body).foregroundStyle(Lupe.fg)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.vertical, 4)
                        LupeRule()
                    }
                    lastResult(inspection)
                }
                .padding(.horizontal, Lupe.margin)
                .padding(.vertical, 12)
            }
            controls(inspection)
        }
    }

    // MARK: Sucher

    private func viewfinder(_ inspection: Inspection) -> some View {
        Button { open(current) } label: {
            // v2.2 (bewertung-v2.md Nr. 6): im leichten Stil heller Sucher mit grauer Zeichnung statt Schwarzfläche.
            ZStack(alignment: .topLeading) {
                Lupe.light ? Lupe.soft : Lupe.cam
                StationTemplate(station: current)
                    .stroke(Lupe.light ? Lupe.draw : Lupe.onCam, style: StrokeStyle(lineWidth: 2, dash: [7, 5]))
                    .padding(.horizontal, 48)
                    .padding(.top, 70)
                    .padding(.bottom, 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("walk.station", current.number)).lupe(.label).foregroundStyle(Lupe.light ? Lupe.onInk : Lupe.ac)
                    Text(current.title).lupe(.head).foregroundStyle(Lupe.fg)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Lupe.light ? Lupe.bg : Lupe.card, in: RoundedRectangle(cornerRadius: Lupe.light ? 12 : 0, style: .continuous))
                .padding(.leading, Lupe.margin)
                .padding(.trailing, 90)
                .padding(.top, 8)
                VStack {
                    HStack {
                        Spacer()
                        TopViewDamageMap(inspection: inspection, width: 52, showsNumbers: false, current: current)
                            .padding(6)
                            .background(Lupe.light ? Lupe.bg : Lupe.card, in: RoundedRectangle(cornerRadius: Lupe.light ? 12 : 0, style: .continuous))
                    }
                    Spacer()
                    HStack(spacing: 8) {
                        Glyph(kind: .camera, size: 18)
                        Text(T("walk.tapToShoot")).lupe(.noteStrong)
                        Spacer()
                    }
                    .foregroundStyle(Lupe.light ? Lupe.fg : Lupe.onCam)
                }
                .padding(.horizontal, Lupe.margin)
                .padding(.vertical, 10)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 300)
            .clipShape(RoundedRectangle(cornerRadius: Lupe.light ? Lupe.radius : 0, style: .continuous))
            .padding(.horizontal, Lupe.light ? Lupe.margin : 0)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("walk.shoot.a11y", current.number, current.title))
    }

    // MARK: Letzte Auswertung

    @ViewBuilder
    private func lastResult(_ inspection: Inspection) -> some View {
        let record = inspection.record(current)
        if record.done {
            let here = inspection.findings(at: current).filter(\.counts)
            HStack(alignment: .top, spacing: 8) {
                Text(String(format: "%02ld", current.number)).lupe(.monoSmall).foregroundStyle(Lupe.mute)
                Text(here.isEmpty ? T("walk.last.clear", record.summary) : T("walk.last.findings", here.count, here.first?.title ?? ""))
                    .lupe(.note).foregroundStyle(Lupe.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 4)
        } else if record.skipped {
            Text(T("walk.skipped")).lupe(.note).foregroundStyle(Lupe.mute)
        }
    }

    // MARK: Knöpfe unten

    private func controls(_ inspection: Inspection) -> some View {
        VStack(spacing: 8) {
            LupeRule(thick: true)
            HStack(alignment: .center, spacing: 12) {
                Button {
                    store.skip(current, in: inspectionID)
                    Haptics.tick()
                    advance()
                } label: {
                    HStack(spacing: 4) {
                        Glyph(kind: .chevron, size: 14)
                        Text(T("walk.skip")).lupe(.bodyStrong)
                    }
                    .foregroundStyle(Lupe.fg)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
                .buttonStyle(.plain)
                Button { open(current) } label: {
                    ZStack {
                        Circle().strokeBorder(Lupe.fg, lineWidth: 4)
                        Circle().fill(Lupe.ac).padding(8)
                    }
                    .frame(width: 74, height: 74)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("walk.shoot.a11y", current.number, current.title))
                VStack(alignment: .trailing, spacing: 0) {
                    Text(T("walk.photos")).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
                    Text(T("walk.photos.sub")).lupe(.note).foregroundStyle(Lupe.mute)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(.horizontal, Lupe.margin)
            HStack(spacing: 10) {
                Button { onClose(false) } label: { Text(T("walk.pause")) }
                    .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
                Button {
                    store.finish(inspectionID)
                    Haptics.success()
                    onClose(true)
                } label: { Text(T("walk.report")) }
                    .buttonStyle(LupeButtonStyle(kind: inspection.nextOpen(after: nil) == nil ? .accent : .block, compact: true))
                    .disabled(inspection.doneCount == 0)
            }
            .padding(.horizontal, Lupe.margin)
            .padding(.bottom, 8)
        }
        .background(Lupe.bg)
    }

    // MARK: Ablauf

    private func remainingMinutes(_ inspection: Inspection) -> Int {
        let open = StationID.allCases.filter { !inspection.record($0).done }.count
        return Int((Double(open) * 0.75).rounded(.up))
    }

    private func advance() {
        guard let inspection = store.inspection(inspectionID) else { return }
        if let next = inspection.nextOpen(after: current) {
            current = next
        }
    }

    private func open(_ station: StationID) {
        // Faire Grenze im Abo (Kosten je Tag). Die Gratis-Besichtigung ist davon nicht betroffen.
        let isFree = store.isFree(inspectionID, station: station)
        if !isFree, core.purchases.hasAccess, store.isOverDailyCap {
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

/// Gestrichelte Schablone im Sucher, grob je Station (Seite, Front/Heck, Innenraum, Rad).
struct StationTemplate: Shape {
    let station: StationID

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        switch station {
        case .front, .rear:
            p.addRoundedRect(in: CGRect(x: rect.minX + w * 0.05, y: rect.minY + h * 0.25, width: w * 0.9, height: h * 0.55),
                             cornerSize: CGSize(width: 18, height: 18))
            p.addRect(CGRect(x: rect.minX + w * 0.12, y: rect.minY + h * 0.38, width: w * 0.2, height: h * 0.12))
            p.addRect(CGRect(x: rect.maxX - w * 0.32, y: rect.minY + h * 0.38, width: w * 0.2, height: h * 0.12))
        case .tires:
            p.addEllipse(in: CGRect(x: rect.midX - h * 0.42, y: rect.minY + h * 0.08, width: h * 0.84, height: h * 0.84))
            p.addEllipse(in: CGRect(x: rect.midX - h * 0.2, y: rect.minY + h * 0.3, width: h * 0.4, height: h * 0.4))
        case .interior:
            p.addRoundedRect(in: CGRect(x: rect.minX + w * 0.1, y: rect.minY + h * 0.2, width: w * 0.8, height: h * 0.5),
                             cornerSize: CGSize(width: 12, height: 12))
            p.addEllipse(in: CGRect(x: rect.minX + w * 0.2, y: rect.minY + h * 0.3, width: h * 0.3, height: h * 0.3))
            p.addEllipse(in: CGRect(x: rect.maxX - w * 0.2 - h * 0.3, y: rect.minY + h * 0.3, width: h * 0.3, height: h * 0.3))
        case .engine, .trunk:
            p.addRect(CGRect(x: rect.minX + w * 0.08, y: rect.minY + h * 0.12, width: w * 0.84, height: h * 0.76))
        default:
            // Seitenansicht: Linie der Karosserie, zwei Radläufe.
            p.move(to: CGPoint(x: rect.minX, y: rect.minY + h * 0.75))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + h * 0.45))
            p.addLine(to: CGPoint(x: rect.minX + w * 0.25, y: rect.minY + h * 0.4))
            p.addLine(to: CGPoint(x: rect.minX + w * 0.38, y: rect.minY + h * 0.12))
            p.addLine(to: CGPoint(x: rect.minX + w * 0.72, y: rect.minY + h * 0.12))
            p.addLine(to: CGPoint(x: rect.minX + w * 0.85, y: rect.minY + h * 0.4))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + h * 0.48))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + h * 0.75))
            p.addEllipse(in: CGRect(x: rect.minX + w * 0.1, y: rect.minY + h * 0.6, width: h * 0.32, height: h * 0.32))
            p.addEllipse(in: CGRect(x: rect.maxX - w * 0.1 - h * 0.32, y: rect.minY + h * 0.6, width: h * 0.32, height: h * 0.32))
        }
        return p
    }
}
