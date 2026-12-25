import SwiftUI
import PhotoCore

/// Geführter Rundgang: Das Auto zeigt, wo du stehst und wie das Foto aussehen soll. Ein Tipp auf „6 von 12 fertig“ zeigt das
/// ganze Auto; dort ist jede Station antippbar, auch übersprungene.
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
    /// Ganzes Auto statt des Ausschnitts.
    @State private var showsAll = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
            ConsentGate(asks: asksConsent(station), onDecline: { scanStation = nil }) { scanFlow(station) }
        }
        .alert(T("walk.cap.title"), isPresented: $showCapAlert) {
            Button(T("common.ok"), role: .cancel) {}
        } message: {
            Text(T("walk.cap.text", Rules.dailyAnalysisCap))
        }
    }

    @ViewBuilder
    private func content(_ inspection: Inspection) -> some View {
        VStack(spacing: 0) {
            header(inspection)
            if typeSize.isAccessibilitySize {
                // Sehr große Schrift: Der Knopf rollt mit, das ganze Auto steht am Ende.
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        words(inspection)
                        controls(inspection).padding(.top, 18)
                        tips.padding(.top, 20)
                        overview(inspection).padding(.top, 12)
                    }
                    .padding(.horizontal, Lupe.margin)
                    .padding(.vertical, 12)
                }
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if showsAll {
                            overview(inspection)
                        } else {
                            WalkScene(inspection: inspection, paint: car?.paint, form: car?.form ?? .compact, station: current) { select($0) }
                                .padding(.horizontal, -Lupe.margin)
                                // Das Auto nimmt den Platz, den Titel und Hinweise übrig lassen.
                                .containerRelativeFrame(.vertical) { length, _ in min(480, max(WalkScene.height, length - 180)) }
                        }
                        words(inspection)
                        tips.padding(.top, 12)
                    }
                    .padding(.horizontal, Lupe.margin)
                    .padding(.bottom, 12)
                }
                controls(inspection)
                    .padding(.horizontal, Lupe.margin)
                    .padding(.top, 10)
                    .padding(.bottom, 4)
                    .background(Lupe.bg)
            }
        }
    }

    private func select(_ station: StationID) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) {
            current = station
            showsAll = false
        }
    }

    /// Ganzes Auto mit allen zwölf Stationen zum Antippen.
    private func overview(_ inspection: Inspection) -> some View {
        CarMap(inspection: inspection, paint: car?.paint, form: car?.form ?? .compact, height: 340, current: current) { select($0) }
            .frame(maxWidth: .infinity)
    }

    private func words(_ inspection: Inspection) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(stationLine).lupe(.body).foregroundStyle(Lupe.mute)
            TitleText(text: current.title)
            lastResult(inspection)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// „Station 7 · links vom Fahrersitz aus“
    private var stationLine: String {
        [T("report.station", current.number), current.sideKey.map { T($0) }].compactMap { $0 }.joined(separator: " · ")
    }

    /// Die zwei wichtigsten Hinweise; alle drei stehen in der Kamera.
    private var tips: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(current.tipKeys.prefix(2), id: \.self) { key in
                Text(T(key)).font(.body).foregroundStyle(Lupe.fg)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Kopf

    private func header(_ inspection: Inspection) -> some View {
        HStack(spacing: 8) {
            RoundIconButton(glyph: .close, label: T("walk.pause")) { onClose(false) }
            Spacer(minLength: 0)
            progress(inspection)
            Spacer(minLength: 0)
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
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, Lupe.margin)
    }

    /// „6 von 12 fertig“. Ein Tipp zeigt das ganze Auto; bei sehr großer Schrift steht es ohnehin auf der Seite.
    @ViewBuilder
    private func progress(_ inspection: Inspection) -> some View {
        let title = Text(T("walk.done", inspection.doneCount))
        if typeSize.isAccessibilitySize {
            title.lupe(.bodyStrong).foregroundStyle(Lupe.fg)
        } else {
            Button {
                Haptics.tick()
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { showsAll.toggle() }
            } label: {
                HStack(spacing: 5) {
                    title.lupe(.bodyStrong)
                    Image(systemName: showsAll ? "chevron.up" : "chevron.down").font(.caption.weight(.semibold))
                }
                .foregroundStyle(Lupe.fg)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("walk.overview"))
        }
    }

    // MARK: Letzte Auswertung

    @ViewBuilder
    private func lastResult(_ inspection: Inspection) -> some View {
        if let text = StationText.lastResult(inspection, current) {
            Text(text).lupe(.body).foregroundStyle(inspection.state(current) == .flag ? Lupe.warn : Lupe.mute)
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
                    primary(T("result.next", next.title)) { select(next) }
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
                        Glyph(kind: .camera, size: 24)
                        Text(T("walk.shoot"))
                    }
                }
                .buttonStyle(LupeButtonStyle())
                .accessibilityLabel(T("walk.shoot.a11y", current.number, current.title))
                Button {
                    skip()
                } label: { Text(T("walk.skip")) }
                    .buttonStyle(QuietButtonStyle())
            }
        }
    }

    private func primary(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { Text(title) }.buttonStyle(LupeButtonStyle())
    }

    // MARK: Ablauf

    private func advance() {
        guard let next = store.inspection(inspectionID)?.nextOpen(after: current) else { return }
        select(next)
    }

    /// Überspringen; war es die letzte offene Station, geht es zum Bericht statt stehen zu bleiben.
    private func skip() {
        store.skip(current, in: inspectionID)
        Haptics.tick()
        switch store.inspection(inspectionID)?.stepAfterSkipping(current) ?? .close {
        case .station(let next):
            select(next)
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

    /// Eigene Seite statt der des Kerns, mit denselben Aussagen. Ohne Zugang zeigt der Kern zuerst die Bezahlseite;
    /// der Kern fragt außerdem selbst nach, falls hier etwas offen bleibt.
    private func asksConsent(_ station: StationID) -> Bool {
        let defaults = UserDefaults.standard
        // Bildschirmfotos überspringen die Zustimmung, außer sie selbst wird fotografiert.
        if defaults.bool(forKey: "shotScan"), !defaults.bool(forKey: "shotConsent") { return false }
        return core.gate.canScan || store.isFree(inspectionID, station: station)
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
                onClose: scan.close,
                onNext: {
                    scan.close()
                    current = station
                    advance()
                }
            )
        }
    }
}

/// Das große Auto im Ausschnitt: Es fährt so, dass die aktuelle Station auf Höhe des Fotokreises steht.
struct WalkScene: View {
    let inspection: Inspection
    let paint: CarPaint?
    var form: CarForm = .compact
    let station: StationID
    let onTap: (StationID) -> Void

    /// Mindesthöhe; auf hohen Bildschirmen mehr.
    static let height: CGFloat = 400
    private static let car: CGFloat = 600
    private static let circle: CGFloat = 132

    var body: some View {
        GeometryReader { proxy in
            let width: CGFloat = proxy.size.width
            let height: CGFloat = proxy.size.height
            // Stationen rechts am Auto: Das Auto steht links, der Kreis rechts. Sonst umgekehrt.
            let isRight = station.mapPoint.x > 50
            let focus = CGPoint(x: isRight ? width - 92 : 92, y: height * 0.46)
            let center = CGPoint(x: isRight ? width * 0.206 : width * 0.794,
                                 y: focus.y - (station.mapPoint.y - 110) * Self.car / 220)
            ZStack(alignment: .topLeading) {
                CarPicture(paint: paint, form: form, height: Self.car).position(center)
                    .mask(alignment: .topLeading) {
                        LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.12),
                                               .init(color: .black, location: 0.84), .init(color: .clear, location: 1)],
                                       startPoint: .top, endPoint: .bottom)
                    }
                ForEach(StationID.allCases.filter { $0 != station }) { other in
                    let place = CarPlace.point(other.mapPoint, center: center, height: Self.car)
                    // Unter dem Schild „Vorn“ wäre ein Punkt nur halb zu sehen.
                    let top: CGFloat = abs(place.x - center.x) < 64 ? 56 : 30
                    if place.y >= top, place.y <= height - 30, place.x >= 18, place.x <= width - 18 {
                        Button {
                            Haptics.tick()
                            onTap(other)
                        } label: { StationPin(station: other, state: inspection.state(other)) }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T("a11y.station", other.number, other.title, inspection.state(other).title))
                            .position(place)
                    }
                }
                Pointer(from: focus, to: CarPlace.point(station.mapPoint, center: center, height: Self.car), radius: Self.circle / 2 + 4,
                        color: Lupe.btn, width: 3)
                guide.position(focus)
                Text(T("walk.guide")).lupe(.note).foregroundStyle(Lupe.mute)
                    .multilineTextAlignment(.center)
                    .frame(width: Self.circle + 20)
                    .position(x: focus.x, y: focus.y + Self.circle / 2 + 26)
                front.position(x: center.x, y: 24)
            }
            .frame(width: width, height: height, alignment: .topLeading)
        }
        .clipped()
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    /// Gestrichelter Kreis mit blasser Zeichnung: So soll das Foto aussehen.
    private var guide: some View {
        ZStack {
            Circle().fill(Lupe.bg)
            Circle().strokeBorder(Lupe.btn, style: StrokeStyle(lineWidth: 3, dash: [8, 6]))
            GuideShape(guide: station.guide)
                .stroke(Lupe.ac, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                .frame(width: 98, height: 63)
                .scaleEffect(x: station.isGuideMirrored ? -1 : 1, y: 1)
        }
        .frame(width: Self.circle, height: Self.circle)
        .accessibilityHidden(true)
    }

    /// Schild „Vorn“: Es sagt, wo beim gezeichneten Auto vorn ist.
    private var front: some View {
        HStack(spacing: 4) {
            Image(systemName: "arrow.up").font(.system(size: 13, weight: .semibold))
            Text(T("walk.front")).lupe(.bodyStrong)
        }
        .foregroundStyle(Lupe.fg)
        .padding(.horizontal, 12)
        .frame(height: 30)
        .background(Capsule().fill(Lupe.tag).shadow(color: .black.opacity(0.2), radius: 5, y: 2))
        .fixedSize()
        .accessibilityHidden(true)
    }
}
