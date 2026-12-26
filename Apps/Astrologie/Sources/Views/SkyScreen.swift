import SwiftUI
import AVFoundation
import CoreMotion
import CoreLocation
import PhotoCore

/// Himmel (SOLL V1): der Himmel über dem Ort als Bild und Liste; auf Knopfdruck die Kamera mit Einblendung.
/// Lage kommt aus den Bewegungs-Sensoren, Planetenstand aus der eigenen Rechnung (Sky.swift). Kamera-Bild und Standort bleiben auf dem Gerät.
struct SkyScreen: View {
    let birth: BirthData?
    let sensors: SkySensors
    let onSetup: () -> Void
    @Environment(BadgeStore.self) private var badges
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var cameraAllowed = AVCaptureDevice.authorizationStatus(for: .video) == .authorized
    @State private var started = false
    @State private var showsBelow = false
    @State private var focus: Planet = .moon
    @State private var lens: CameraLens?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Aktueller oder letzter Standort, sonst der Geburtsort; nil = unbekannt (dann kein erfundener Himmel).
    private var place: SkyPlace? {
        SkyPlace.current(birth: birth)
    }

    /// Dunkler Kopf bis unter die Uhr, solange es einen Himmel zu zeigen gibt.
    private var isDark: Bool { started || place != nil }

    var body: some View {
        let _ = sensors.fixes
        // Die Leiste ist leer und fast durchsichtig: Nur über sie lässt sich die Uhr auf dem dunklen Himmel hell stellen.
        NavigationStack {
            ZStack {
                if started {
                    camera
                } else {
                    intro
                }
            }
            .background(Ink.sheet.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.black.opacity(0.01), for: .navigationBar)
            .toolbarBackground(isDark ? .visible : .hidden, for: .navigationBar)
            .toolbarColorScheme(isDark ? .dark : nil, for: .navigationBar)
            .toolbar(started ? .hidden : .visible, for: .navigationBar)
        }
        .task(id: scenePhase) { if scenePhase == .active { sensors.refreshIfStale() } }
        .onDisappear { sensors.stop(); started = false }
    }

    // MARK: Übersicht (D1, D5)

    private var intro: some View {
        TimelineView(.periodic(from: .now, by: 60)) { _ in
            GeometryReader { geo in
                // Höhe hinter Uhr und Akku; die leere Leiste darunter ist 44 pt hoch.
                let status = max(0, geo.safeAreaInsets.top - 44)
                ZStack(alignment: .top) {
                    ScrollView {
                        if let place {
                            overview(place, now: SkyClock.now, status: status)
                        } else {
                            missingPlace.padding(.top, status)
                        }
                    }
                    .defaultScrollAnchor(ShotArgs.anchor)
                    .clearsTabBar()
                    // Beim Scrollen läuft nichts unter der Uhr durch.
                    (place.map { SkyTone(at: SkyClock.now, place: $0).top } ?? Ink.sheet).frame(height: status).allowsHitTesting(false)
                }
                .ignoresSafeArea(edges: .top)
            }
        }
    }

    private var missingPlace: some View {
        VStack(alignment: .leading, spacing: 18) {
            PageTitle(text: T("sky.title"))
            Text(T("sky.noplace")).font(InkFont.text(17)).foregroundStyle(Ink.ink).fixedSize(horizontal: false, vertical: true)
            InkButton(title: T("sky.uselocation"), systemImage: "location") { sensors.locate() }
            InkLink(title: T("setup.button"), action: onSetup).frame(maxWidth: .infinity)
            locationProblem
        }
        .padding(.horizontal, Ink.gutter)
        .padding(.bottom, 24)
    }

    private func overview(_ place: SkyPlace, now: Date, status: CGFloat) -> some View {
        let rows = SkyRow.all(at: now, place: place)
        let look = MoonLook(at: now, place: place)
        let sights = SkyRow.sights(rows, moonLit: look.illuminated)
        let below = rows.filter { !$0.isUp }
        let tone = SkyTone(at: now, place: place)
        let sun = rows.first { $0.body == .sun }?.pos.altitude ?? -90
        let stars = BrightStars.visible(at: now, latitude: place.latitude, longitude: place.longitude, sunAltitude: sun)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                head(place, now: now, look: look).padding(.top, max(0, status - 2))
                SkyPanorama(rows: rows, sights: sights, look: look, isSouthern: place.latitude < 0, tone: tone, stars: stars)
            }
            // Hinter der Uhr dieselbe Farbe wie die ruhende Fläche darüber, der Verlauf beginnt erst darunter: keine Kante über dem Titel.
            .background {
                VStack(spacing: 0) {
                    tone.top.frame(height: status)
                    tone.gradient
                }
            }
            // Luft zwischen Bild und erster Zeile; dafür rückt der Knopf näher an die letzte.
            VStack(alignment: .leading, spacing: 0) {
                ForEach(rows.filter(\.isUp)) { row($0, sight: sights[$0.body], look: look) }
                if !below.isEmpty {
                    belowToggle(below.count)
                    if showsBelow { ForEach(below) { row($0, sight: nil, look: look) } }
                }
                InkButton(title: T("sky.start"), systemImage: "camera") { Task { await start() } }.padding(.top, 4)
                facts(place, now: now, showsStars: !stars.isEmpty).padding(.top, 26)
            }
            .padding(.top, 10)
            .padding(.horizontal, Ink.gutter)
            .padding(.bottom, 24)
        }
    }

    /// Titel auf dem Himmel, darunter Ort, Uhrzeit und wie viel vom Mond im Licht liegt.
    private func head(_ place: SkyPlace, now: Date, look: MoonLook) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("sky.title")).font(InkFont.title(34)).tracking(-0.8).foregroundStyle(Ink.onSky)
                .accessibilityAddTraits(.isHeader)
            Text(T("sky.sub", place.birthPlace ?? T("sky.here"), DateText.time(now, zone: place.timeZone), look.illuminated.percent))
                .font(InkFont.text(15)).foregroundStyle(Ink.skyMute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Ink.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func belowToggle(_ count: Int) -> some View {
        Button {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { showsBelow.toggle() }
        } label: {
            HStack {
                Text(T("sky.below.count", count)).font(InkFont.text(17)).foregroundStyle(Ink.mute)
                    .multilineTextAlignment(.leading)
                Spacer()
                RowArrow(systemImage: showsBelow ? "chevron.up" : "chevron.down")
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Mondphase, Auf- und Untergang, und für welchen Ort das alles gilt.
    private func facts(_ place: SkyPlace, now: Date, showsStars: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T(MoonPhase(at: now).name.key)).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
            ForEach([Planet.sun, Planet.moon], id: \.self) { body in
                Text(SkyText.pass(body, at: now, place: place)).font(InkFont.text(15)).foregroundStyle(Ink.ink)
            }
            if showsStars { Text(T("sky.stars")).font(InkFont.small()).foregroundStyle(Ink.mute) }
            // Der Standort steht bei dem Ort, für den der Himmel gerade gilt, nicht eng über der Menüleiste.
            if let note = place.note { Text(note).font(InkFont.small()).foregroundStyle(Ink.mute) }
            InkLink(title: T(place.isHere ? "sky.updatelocation" : "sky.uselocation"), systemImage: "location") { sensors.locate() }
            locationProblem
            Text(T("sky.text")).font(InkFont.small()).foregroundStyle(Ink.mute)
            Text(T("sky.private")).font(InkFont.small()).foregroundStyle(Ink.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Zeichen vor dem Namen, wächst mit der Schrift. Der Mond zeigt dieselbe Phase wie im Bild darüber.
    @ViewBuilder private func mark(_ item: SkyRow, look: MoonLook) -> some View {
        let size = 20 * InkFont.scaled(17) / 17
        if item.body == .moon {
            MoonDisc(look: look).frame(width: size, height: size).opacity(item.isUp ? 1 : 0.6)
        } else {
            AstroGlyph(planet: item.body, size: size, color: item.isUp ? Ink.midnight : Ink.mute)
        }
    }

    private func row(_ item: SkyRow, sight: Sight?, look: MoonLook) -> some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 10))
        return VStack(spacing: 0) {
            HStack(spacing: 12) {
                mark(item, look: look)
                layout {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(TransitText.body(item.body)).font(InkFont.text(17)).foregroundStyle(item.isUp ? Ink.ink : Ink.mute)
                        if let sight { Text(sight.text).font(InkFont.small()).foregroundStyle(Ink.mute) }
                    }
                    if !big { Spacer(minLength: 8) }
                    Text(SkyText.row(item.pos, isUp: item.isUp)).font(InkFont.text(17)).monospacedDigit().foregroundStyle(Ink.mute)
                }
                if big { Spacer(minLength: 0) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 5)
            .frame(minHeight: 48)
            Hairline()
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var locationProblem: some View {
        switch sensors.problem {
        case .none: EmptyView()
        case .denied:
            VStack(alignment: .leading, spacing: 0) {
                Text(T("sky.location.denied")).font(InkFont.small()).foregroundStyle(Ink.ink)
                InkLink(title: T("common.settings")) { if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) } }
            }
        case .failed:
            Text(T("sky.location.failed")).font(InkFont.small()).foregroundStyle(Ink.ink)
        }
    }

    // MARK: Kamera

    private var camera: some View {
        ZStack {
            if cameraAllowed { CameraPreview { lens = $0 }.ignoresSafeArea() } else { Color.black.ignoresSafeArea() }
            if let place {
                SkyOverlay(sensors: sensors, place: place, chart: birth.map { NatalChart(birth: $0) }, lens: cameraAllowed ? lens : nil, focus: focus)
                    .ignoresSafeArea()
            }
            VStack(spacing: 10) {
                HStack {
                    Spacer()
                    Button {
                        sensors.stop()
                        started = false
                    } label: {
                        Text(T("sky.close"))
                            .font(InkFont.text(15, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .frame(minHeight: 44)
                            .background(.black.opacity(0.55), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
                statusLine
                focusCard
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }

    /// Blatt unten in der Kamera (aus s3-v3): Planet wählen, Satz „steht gerade dort“ mit Höhe, Richtung und Geburtsstand.
    private var focusCard: some View {
        let item = place.flatMap { place in SkyRow.all(at: .now, place: place).first { $0.body == focus } }
        let natal = birth.flatMap { TransitText.birthPosition(NatalChart(birth: $0), focus) }
        return VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(DailyReading.bodies, id: \.self) { b in
                        Button {
                            focus = b
                        } label: {
                            Text(TransitText.body(b))
                                .font(InkFont.text(15, weight: .medium))
                                .foregroundStyle(b == focus ? Ink.onMidnight : Ink.ink)
                                .padding(.horizontal, 14)
                                .frame(minHeight: 44)
                                .background(b == focus ? Ink.midnight : Ink.card, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            if let item {
                Text(SkyText.focus(focus, item.pos, isUp: item.isUp))
                    .font(InkFont.text(15))
                    .foregroundStyle(Ink.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let natal {
                Text(T("sky.natal", natal))
                    .font(InkFont.small())
                    .foregroundStyle(Ink.mute)
            }
        }
        .padding(16)
        .background(Ink.sheet, in: RoundedRectangle(cornerRadius: Ink.radius, style: .continuous))
    }

    private var statusText: String {
        if !cameraAllowed { return T("sky.camera.denied") }
        if !sensors.hasMotion { return T("sky.nomotion") }
        guard let place else { return T("sky.noplace") }
        return place.isHere ? T("sky.hint") : (place.birthPlace == nil ? place.note ?? "" : T("sky.nolocation"))
    }

    private var statusLine: some View {
        Text(statusText)
            .font(InkFont.small())
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    @MainActor private func start() async {
        if AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined {
            cameraAllowed = await AVCaptureDevice.requestAccess(for: .video)
        } else {
            cameraAllowed = AVCaptureDevice.authorizationStatus(for: .video) == .authorized
        }
        sensors.start()
        started = true
        badges.evaluate("sky_1", when: true)
    }
}

/// Bewegungs-Sensoren und Standort für die Himmels-Ansicht.
@Observable
final class SkySensors: NSObject, CLLocationManagerDelegate {
    /// Blickrichtung der Rückkamera: Azimut (ab Nord über Ost), Höhe, Drehung um die Blickachse.
    var azimuth: Double = 0
    var altitude: Double = 0
    var roll: Double = 0
    /// Zählt neue Standorte dieser Sitzung.
    private(set) var fixes = 0
    private(set) var hasMotion = true
    enum Problem { case none, denied, failed }
    private(set) var problem: Problem = .none

    @ObservationIgnored private let motion = CMMotionManager()
    @ObservationIgnored private let locations = CLLocationManager()
    @ObservationIgnored private var wantsLocation = false
    @ObservationIgnored private var isPointing = false

    /// Standort einmal holen (fragt beim ersten Mal um Erlaubnis).
    func locate() {
        problem = .none
        wantsLocation = true
        locations.delegate = self
        locations.desiredAccuracy = kCLLocationAccuracyKilometer
        switch locations.authorizationStatus {
        case .notDetermined: locations.requestWhenInUseAuthorization()
        case .denied, .restricted:
            forgetPlace()
            problem = .denied
        default: locations.requestLocation()
        }
    }

    /// Beim Öffnen von „Heute“ und „Himmel“: Ist der Standort erlaubt und nicht mehr aktuell, wird er still neu geholt. Fragt nie um
    /// Erlaubnis. Wurde sie entzogen, vergisst die App den gemerkten Standort.
    func refreshIfStale() {
        switch locations.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            guard SkyPlace.current(birth: nil)?.isHere != true else { return }
            locations.delegate = self
            locations.desiredAccuracy = kCLLocationAccuracyKilometer
            locations.requestLocation()
        case .denied, .restricted: forgetPlace()
        default: break
        }
    }

    private func forgetPlace() {
        guard SkyPlace.current(birth: nil) != nil else { return }
        SkyPlace.forget()
        fixes += 1
    }

    func start() {
        locate()
        hasMotion = motion.isDeviceMotionAvailable
        guard hasMotion else { return }
        isPointing = true
        point(trueNorth: canUseTrueNorth)
    }

    /// Der geografische Norden braucht den Standort. Ohne Erlaubnis liefert iOS dafür gar keine Lage, und die Planeten blieben am Bild kleben:
    /// Dann gilt der magnetische Norden (in Mitteleuropa wenige Grad daneben).
    private var canUseTrueNorth: Bool {
        let status = locations.authorizationStatus
        return (status == .authorizedWhenInUse || status == .authorizedAlways)
            && CMMotionManager.availableAttitudeReferenceFrames().contains(.xTrueNorthZVertical)
    }

    private func point(trueNorth: Bool) {
        motion.stopDeviceMotionUpdates()
        motion.deviceMotionUpdateInterval = 1.0 / 30
        // iOS zeigt bei Bedarf seine eigene Anleitung zum Einstellen des Kompasses.
        motion.showsDeviceMovementDisplay = true
        let frame: CMAttitudeReferenceFrame = trueNorth ? .xTrueNorthZVertical : .xMagneticNorthZVertical
        motion.startDeviceMotionUpdates(using: frame, to: .main) { [weak self] data, error in
            guard let self, self.isPointing else { return }
            guard let data else {
                if error != nil, trueNorth { self.point(trueNorth: false) }
                return
            }
            let pose = SkyPose(rotation: data.attitude.rotationMatrix)
            self.azimuth = pose.azimuth
            self.altitude = pose.altitude
            self.roll = pose.roll
        }
    }

    func stop() {
        isPointing = false
        motion.stopDeviceMotionUpdates()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let c = locations.last?.coordinate else { return }
        problem = .none
        // Für „Heute“ gemerkt: auf 0,1° gerundet (etwa 10 km), nur auf dem Gerät.
        SkyPlace.remember(latitude: c.latitude, longitude: c.longitude)
        fixes += 1
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        guard wantsLocation else { return }
        problem = (error as? CLError)?.code == .denied ? .denied : .failed
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            if wantsLocation { manager.requestLocation() }
            if isPointing { point(trueNorth: canUseTrueNorth) }
        case .denied, .restricted:
            forgetPlace()
            // Nur melden, wenn hier jemand den Standort wollte; beim stillen Auffrischen genügt der Ort in der Kopfzeile.
            if wantsLocation { problem = .denied }
        default: break
        }
    }
}

/// Blickrichtung aus der Lage-Matrix (Bezug: x = Nord, y = West, z = oben). Die Rückkamera schaut entlang −z des Geräts.
struct SkyPose: Equatable {
    var azimuth: Double
    var altitude: Double
    var roll: Double

    init(rotation r: CMRotationMatrix) {
        // Zeile k der Matrix = Geräte-Achse k im Bezugssystem. Umrechnen nach Ost/Nord/Oben.
        func enu(_ x: Double, _ y: Double, _ z: Double) -> (Double, Double, Double) { (-y, x, z) }
        let f = enu(-r.m31, -r.m32, -r.m33)
        let right = enu(r.m11, r.m12, r.m13)
        self.init(forward: f, right: right)
    }

    /// Aus Blickrichtung und Bildschirm-Rechts (beide in Ost/Nord/Oben).
    init(forward f: (Double, Double, Double), right dr: (Double, Double, Double)) {
        let rad = Double.pi / 180
        altitude = asin(max(-1, min(1, f.2))) / rad
        var az = atan2(f.0, f.1) / rad
        if az < 0 { az += 360 }
        azimuth = az
        // Waagrechtes Rechts (wie in Sky.project) und Drehwinkel zum Bildschirm-Rechts um die Blickachse.
        var hr = (f.1, -f.0, 0.0)
        let n = (hr.0 * hr.0 + hr.1 * hr.1).squareRoot()
        if n < 1e-9 { hr = (cos(az * rad), -sin(az * rad), 0) } else { hr = (hr.0 / n, hr.1 / n, 0) }
        let cross = (hr.1 * dr.2 - hr.2 * dr.1, hr.2 * dr.0 - hr.0 * dr.2, hr.0 * dr.1 - hr.1 * dr.0)
        let sinA = cross.0 * f.0 + cross.1 * f.1 + cross.2 * f.2
        let cosA = hr.0 * dr.0 + hr.1 * dr.1 + hr.2 * dr.2
        roll = atan2(sinA, cosA) / rad
    }

    static func == (a: SkyPose, b: SkyPose) -> Bool { a.azimuth == b.azimuth && a.altitude == b.altitude && a.roll == b.roll }
}

/// Einblendung: Horizont-Linie, Himmelsrichtungen, Planeten (eigene Geburts-Stellung als Ring dazu).
struct SkyOverlay: View {
    let sensors: SkySensors
    let place: SkyPlace
    let chart: NatalChart?
    /// Bildwinkel der Kamera; nil ohne Kamerabild (dann ein weiter, fester Ausschnitt).
    let lens: CameraLens?
    let focus: Planet

    /// Ein sichtbarer Himmelskörper mit Bildschirm-Position (0…1).
    private struct Placed: Identifiable {
        let body: Planet
        let x: Double
        let y: Double
        let below: Bool
        var id: Planet { body }
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 30)) { timeline in
            GeometryReader { geo in
                content(date: timeline.date, size: geo.size)
            }
        }
    }

    private func content(date: Date, size: CGSize) -> some View {
        let aspect = Double(size.height / max(size.width, 1))
        let view = lens?.horizontal(viewAspect: aspect) ?? 62
        let items = placed(date: date, aspect: aspect, view: view)
        return ZStack {
            horizon(size: size, aspect: aspect, view: view)
            ForEach(items) { item in
                marker(body: item.body, below: item.below, showsDetail: item.body == focus || isAlone(item, among: items, size: size))
                    .position(x: item.x * size.width, y: item.y * size.height)
            }
        }
    }

    /// Stehen Planeten dicht beieinander, zeigt nur der gewählte die zweite Zeile; sonst lägen die Texte übereinander.
    private func isAlone(_ item: Placed, among items: [Placed], size: CGSize) -> Bool {
        items.allSatisfy { other in
            other.id == item.id || abs(other.x - item.x) * size.width > 150 || abs(other.y - item.y) * size.height > 64
        }
    }

    private func placed(date: Date, aspect: Double, view: Double) -> [Placed] {
        let now = Sky.now(date, latitude: place.latitude, longitude: place.longitude)
        var result: [Placed] = []
        for b in DailyReading.bodies {
            guard let h = now[b] else { continue }
            guard let p = Sky.project(h, cameraAzimuth: sensors.azimuth, cameraAltitude: sensors.altitude,
                                      roll: sensors.roll, horizontalFOV: view, aspect: aspect) else { continue }
            result.append(Placed(body: b, x: p.x, y: p.y, below: h.altitude < 0))
        }
        return result
    }

    private func horizon(size: CGSize, aspect: Double, view: Double) -> some View {
        Canvas { context, _ in
            var path = Path()
            var started = false
            for step in 0...72 {
                let az = Double(step) * 5
                guard let p = Sky.project(Horizontal(altitude: 0, azimuth: az), cameraAzimuth: sensors.azimuth, cameraAltitude: sensors.altitude,
                                          roll: sensors.roll, horizontalFOV: view, aspect: aspect) else { started = false; continue }
                let pt = CGPoint(x: p.x * size.width, y: p.y * size.height)
                if started { path.addLine(to: pt) } else { path.move(to: pt); started = true }
            }
            context.stroke(path, with: .color(.white.opacity(0.5)), lineWidth: 1)
            for (az, key) in [(0.0, "sky.n"), (90.0, "sky.e"), (180.0, "sky.s"), (270.0, "sky.w")] {
                if let p = Sky.project(Horizontal(altitude: 0, azimuth: az), cameraAzimuth: sensors.azimuth, cameraAltitude: sensors.altitude,
                                       roll: sensors.roll, horizontalFOV: view, aspect: aspect) {
                    context.draw(Text(T(key)).font(.system(size: 13, weight: .semibold)).foregroundColor(.white),
                                 at: CGPoint(x: p.x * size.width, y: p.y * size.height - 12))
                }
            }
        }
    }

    private func markerColor(_ body: Planet) -> Color { body == .sun ? Color(hex: 0xFFE7A0) : Color.white }

    private func markerSize(_ body: Planet) -> CGFloat {
        let big: Bool = body == .sun || body == .moon
        return big ? 18 : 10
    }

    /// Der Punkt selbst sitzt genau auf der gerechneten Stelle; die Schrift hängt darunter und verschiebt ihn nicht.
    private func marker(body: Planet, below: Bool, showsDetail: Bool) -> some View {
        let size = markerSize(body)
        let isFocus = body == focus
        return Circle()
            .fill(markerColor(body))
            .frame(width: size, height: size)
            .opacity(below ? 0.45 : 1)
            .overlay {
                if isFocus { Circle().stroke(Color.white, lineWidth: 1.5).frame(width: size + 14, height: size + 14) }
            }
            .overlay(alignment: .top) {
                markerText(body: body, below: below, showsDetail: showsDetail)
                    .fixedSize()
                    .offset(y: size + (isFocus ? 12 : 4))
            }
            .shadow(color: .black.opacity(0.4), radius: 3)
    }

    private func markerText(body: Planet, below: Bool, showsDetail: Bool) -> some View {
        VStack(spacing: 2) {
            Text(TransitText.body(body)).font(.system(size: 13, weight: .semibold))
            if showsDetail, let natal = chart.flatMap({ TransitText.birthPosition($0, body) }) {
                Text(T("sky.natal", natal)).font(.system(size: 12))
            }
            if showsDetail, below {
                Text(T("sky.below")).font(.system(size: 12))
            }
        }
        .foregroundStyle(.white)
    }
}

/// Bildwinkel der Rückkamera. Nur damit sitzen die Planeten auf dem Kamerabild dort, wo sie draußen wirklich stehen.
struct CameraLens: Equatable, Sendable {
    /// Bildwinkel entlang der langen Seite des Videobilds in Grad (`videoFieldOfView`).
    var longSide: Double
    /// Lange durch kurze Seite des Videobilds, z. B. 16 : 9.
    var videoAspect: Double

    /// Waagrechter Bildwinkel im Hochformat, wenn das Videobild die Ansicht füllt (`resizeAspectFill`). `viewAspect` = Höhe durch Breite.
    /// Ist die Ansicht schmaler als das Video, ist die ganze Höhe zu sehen und die Seiten sind abgeschnitten; sonst umgekehrt.
    func horizontal(viewAspect: Double) -> Double {
        let long = tan(longSide / 2 * .pi / 180)
        return 2 * atan(long / max(viewAspect, videoAspect)) * 180 / .pi
    }
}

/// Live-Bild der Rückkamera (nur Anzeige, nichts wird gespeichert oder gesendet).
struct CameraPreview: UIViewRepresentable {
    let onLens: @MainActor (CameraLens) -> Void

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
        let session = AVCaptureSession()
    }

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer.session = view.session
        view.previewLayer.videoGravity = .resizeAspectFill
        let session = view.session, report = onLens
        DispatchQueue.global(qos: .userInitiated).async {
            session.beginConfiguration()
            if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
               let input = try? AVCaptureDeviceInput(device: device), session.canAddInput(input) {
                session.addInput(input)
            }
            session.commitConfiguration()
            if let format = (session.inputs.first as? AVCaptureDeviceInput)?.device.activeFormat {
                let size = CMVideoFormatDescriptionGetDimensions(format.formatDescription)
                let long = Double(max(size.width, size.height)), short = Double(max(1, min(size.width, size.height)))
                let lens = CameraLens(longSide: Double(format.videoFieldOfView), videoAspect: long / short)
                if lens.longSide > 0 { Task { @MainActor in report(lens) } }
            }
            session.startRunning()
        }
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {}

    static func dismantleUIView(_ uiView: PreviewView, coordinator: ()) {
        let session = uiView.session
        DispatchQueue.global(qos: .userInitiated).async { session.stopRunning() }
    }
}

/// Ein Himmelskörper mit Höhe und Richtung.
struct SkyRow: Identifiable, Equatable {
    let body: Planet
    let pos: Horizontal
    /// Sichtbar über dem (ebenen) Horizont, wie bei Auf- und Untergang mit Lichtbrechung gerechnet.
    let isUp: Bool
    var id: Planet { body }

    /// Alle zehn, die höchsten zuerst.
    static func all(at date: Date, place: SkyPlace) -> [SkyRow] {
        let sky = Sky.now(date, latitude: place.latitude, longitude: place.longitude)
        return DailyReading.bodies.compactMap { body in
            sky[body].map { SkyRow(body: body, pos: $0, isUp: SkyDay.clearance(body, at: date, latitude: place.latitude, longitude: place.longitude) >= 0) }
        }
        .sorted { $0.pos.altitude > $1.pos.altitude }
    }

    /// Womit jeder Körper gerade zu sehen ist.
    static func sights(_ rows: [SkyRow], moonLit: Double) -> [Planet: Sight] {
        let sun = rows.first { $0.body == .sun }?.pos.altitude ?? -90
        return Dictionary(uniqueKeysWithValues: rows.map { row in
            (row.body, Sight(row.body, altitude: row.pos.altitude, sunAltitude: sun, moonLit: moonLit))
        })
    }
}

/// Höhe und Himmelsrichtung in Worten (8 Richtungen, Kürzel je Sprache).
enum SkyText {
    /// „32° hoch, SO“ bzw. nur die Richtung, wenn der Körper unter dem Horizont steht.
    static func row(_ pos: Horizontal, isUp: Bool) -> String {
        isUp ? T("sky.row", max(0, Int(pos.altitude.rounded())), direction(pos.azimuth)) : direction(pos.azimuth)
    }

    /// „Mars steht gerade 32° über dem Horizont, Richtung SO.“
    static func focus(_ body: Planet, _ pos: Horizontal, isUp: Bool) -> String {
        let name = TransitText.body(body), dir = direction(pos.azimuth)
        return isUp ? T("sky.focus.up", name, max(0, Int(pos.altitude.rounded())), dir) : T("sky.focus.below", name, dir)
    }

    /// „Mond steht am Himmel, Aufgang 14:02, Untergang 6:31“.
    static func pass(_ body: Planet, at date: Date, place: SkyPlace) -> String {
        let name = TransitText.body(body)
        let pass = SkyDay.pass(body, at: date, latitude: place.latitude, longitude: place.longitude)
        if pass.rise == nil && pass.set == nil { return T(pass.isUp ? "arc.a11y.always" : "arc.a11y.never", name) }
        func text(_ moment: Date?) -> String { moment.map { DateText.nearTime($0, reference: date, zone: place.timeZone) } ?? "–" }
        return T(pass.isUp ? "arc.a11y.up" : "arc.a11y.down", name, text(pass.rise), text(pass.set))
    }

    static func direction(_ azimuth: Double) -> String {
        let keys = ["n", "ne", "e", "se", "s", "sw", "w", "nw"]
        let i = Int(((Ephemeris.norm(azimuth) + 22.5) / 45).rounded(.down)) % 8
        return T("sky.dir.\(keys[i])")
    }
}
