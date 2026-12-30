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
    @State private var showOffAlert = false
    @State private var prepared = false
    /// Ganzes Auto statt des Ausschnitts.
    @State private var showsAll = false
    /// Kamerazeichen im Knopf, wächst mit der Schrift.
    @ScaledMetric(relativeTo: .body) private var cameraSize: CGFloat = 24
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
        .alert(T("walk.off.title"), isPresented: $showOffAlert) {
            Button(T("common.ok"), role: .cancel) {}
        } message: {
            Text(T("walk.off.text"))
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
            SaveNotice()
            if typeSize.isAccessibilitySize {
                // Sehr große Schrift: Der Knopf rollt mit, Beispielbild und ganzes Auto stehen am Ende.
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        words(inspection)
                        controls(inspection).padding(.top, 18)
                        tips.padding(.top, 20)
                        StationPicture(station: current, paint: car?.paint, form: car?.form ?? .compact, size: 260)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 24)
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
        let stops = inspection.driveStops(at: current)
        if !stops.isEmpty {
            StopNotice(stops: stops).padding(.top, 8)
        } else if let text = StationText.lastResult(inspection, current) {
            Text(text).lupe(.body).foregroundStyle(inspection.state(current) == .flag ? Lupe.warn : Lupe.mute)
                .padding(.top, 4)
        }
    }

    // MARK: Knöpfe unten: eine Hauptaktion, eine leise zweite

    @ViewBuilder
    private func controls(_ inspection: Inspection) -> some View {
        let done = inspection.record(current).done
        let next = inspection.nextOpen(after: current)
        VStack(spacing: typeSize.isAccessibilitySize ? 16 : 4) {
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
                        // Die Knopfschrift wächst nur bis zur zweitgrößten Stufe, das Zeichen auch.
                        Glyph(kind: .camera, size: min(cameraSize, 50))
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
        // Ohne Adresse des KI-Dienstes gar nicht erst fotografieren lassen.
        guard core.analysis.proxy.isConfigured || core.analysis.isDemo else {
            showOffAlert = true
            return
        }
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

/// Großes Beispielbild der Station, dahinter das Auto von oben: Eine Linie führt vom Bild zu der Stelle, an der du stehst.
struct WalkScene: View {
    let inspection: Inspection
    let paint: CarPaint?
    var form: CarForm = .compact
    let station: StationID
    let onTap: (StationID) -> Void

    /// Mindesthöhe; auf hohen Bildschirmen mehr.
    static let height: CGFloat = 400
    private static let carHeight: CGFloat = 600

    /// Maße für eine Fläche. Vordere Stationen stehen oben und das Bild darunter, hintere umgekehrt; so bleibt das Auto zu sehen.
    private struct Plan {
        let circle: CGFloat
        /// Mitte des Beispielbilds.
        let focus: CGPoint
        /// Mitte des Autos.
        let car: CGPoint
        let isUp: Bool

        init(_ station: StationID, _ size: CGSize) {
            let map = station.mapPoint
            // Stationen rechts am Auto: Das Auto steht links, das Bild rechts. Sonst umgekehrt.
            let isRight = map.x > 50
            let isUp = map.y <= 110
            let circle: CGFloat = max(120, min(280, size.height - 132, size.width - 100))
            let air: CGFloat = max(0, (size.height - circle - 110) / 2)
            let row: CGFloat = isUp ? 56 + air : size.height - 56 - air
            let side: CGFloat = Lupe.margin + circle / 2
            let reach: CGFloat = 38 + circle / 2
            self.circle = circle
            self.isUp = isUp
            focus = CGPoint(x: isRight ? size.width - side : side, y: isUp ? row + reach : row - reach)
            car = CGPoint(x: size.width * (isRight ? 0.206 : 0.794), y: row - (map.y - 110) * WalkScene.carHeight / 220)
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let plan = Plan(station, proxy.size)
            let here = CarPlace.point(station.mapPoint, center: plan.car, height: Self.carHeight)
            ZStack(alignment: .topLeading) {
                backdrop(plan)
                ForEach(others(plan, proxy.size)) { other in pin(other, plan) }
                front.position(x: plan.car.x, y: 24)
                Pointer(from: plan.focus, to: here, radius: plan.circle / 2, color: Lupe.btn, width: 3)
                StationPicture(station: station, paint: paint, form: form, size: plan.circle - 12).position(plan.focus)
                StationPin(station: station, state: .open, isCurrent: true).position(here)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                caption(plan)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .clipped()
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private func backdrop(_ plan: Plan) -> some View {
        CarPicture(paint: paint, form: form, height: Self.carHeight).position(plan.car)
            .mask(alignment: .topLeading) {
                LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.12),
                                       .init(color: .black, location: 0.86), .init(color: .clear, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            }
    }

    /// Andere Stationen, die im Ausschnitt ganz frei liegen.
    private func others(_ plan: Plan, _ size: CGSize) -> [StationID] {
        StationID.allCases.filter { other in
            guard other != station else { return false }
            let place = CarPlace.point(other.mapPoint, center: plan.car, height: Self.carHeight)
            // Unter dem Schild „Vorn“ wäre ein Punkt nur halb zu sehen.
            let top: CGFloat = abs(place.x - plan.car.x) < 64 ? 56 : 30
            let gap: CGFloat = hypot(place.x - plan.focus.x, place.y - plan.focus.y)
            guard place.y >= top, place.y <= size.height - 30, place.x >= 18, place.x <= size.width - 18 else { return false }
            return gap >= plan.circle / 2 + 20
        }
    }

    private func pin(_ other: StationID, _ plan: Plan) -> some View {
        Button {
            Haptics.tick()
            onTap(other)
        } label: { StationPin(station: other, state: inspection.state(other)) }
            .buttonStyle(.plain)
            .accessibilityLabel(T("a11y.station", other.number, other.title, inspection.state(other).title))
            .position(CarPlace.point(other.mapPoint, center: plan.car, height: Self.carHeight))
    }

    /// Schild auf dem Rand des Bilds, auf der Seite gegenüber der Linie.
    private func caption(_ plan: Plan) -> some View {
        Text(T("walk.guide")).lupe(.noteStrong).foregroundStyle(Lupe.fg)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 12)
            .frame(height: 28)
            .background(Capsule().fill(Lupe.tag).shadow(color: .black.opacity(0.2), radius: 5, y: 2))
            .frame(maxWidth: plan.circle - 20)
            .position(x: plan.focus.x, y: plan.focus.y + (plan.isUp ? 1 : -1) * plan.circle / 2)
            .allowsHitTesting(false)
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
