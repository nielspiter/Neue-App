import SwiftUI
import AVFoundation
import CoreMotion
import CoreLocation
import PhotoCore

/// Himmel per Kamera (SOLL V1): Handy an den Himmel halten → Sonne, Mond und Planeten werden eingeblendet, auch unter dem Horizont.
/// Lage kommt aus den Bewegungs-Sensoren, Planetenstand aus der eigenen Rechnung (Sky.swift). Kamera-Bild und Standort bleiben auf dem Gerät.
struct SkyScreen: View {
    let birth: BirthData?
    @Environment(BadgeStore.self) private var badges
    @State private var sensors = SkySensors()
    @State private var cameraAllowed = AVCaptureDevice.authorizationStatus(for: .video) == .authorized
    @State private var started = false

    @State private var focus: Planet = .moon

    var body: some View {
        ZStack {
            if started {
                if cameraAllowed { CameraPreview().ignoresSafeArea() } else { Color.black.ignoresSafeArea() }
                SkyOverlay(sensors: sensors, natal: birth.map { NatalChart(birth: $0).positions })
                    .ignoresSafeArea()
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
                                .background(.black.opacity(0.45), in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                    statusLine
                    focusCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 90)
            } else {
                intro
            }
        }
        .background(Ink.sheet)
        .onDisappear { sensors.stop() }
    }

    /// Platz 1 s3-v5 (Blindprüfung): Startseite ohne Kamera – wer gerade oben steht, Höhe, Richtung; auch tagsüber und bei Wolken nützlich.
    private var intro: some View {
        let lat: Double = sensors.location?.latitude ?? Self.stored("sky.lastLat") ?? birth?.latitude ?? 48.2
        let lon: Double = sensors.location?.longitude ?? Self.stored("sky.lastLon") ?? birth?.longitude ?? 16.37
        let now = Sky.now(.now, latitude: lat, longitude: lon)
        var rows: [SkyRow] = []
        for b in DailyReading.bodies {
            if let pos = now[b] { rows.append(SkyRow(body: b, pos: pos)) }
        }
        rows.sort { $0.pos.altitude > $1.pos.altitude }
        return ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(T("sky.title")).font(InkFont.title(26)).padding(.top, 8)
                HorizonStrip(rows: rows)
                    .frame(height: 130)
                VStack(spacing: 0) {
                    ForEach(rows) { row in
                        HStack {
                            Circle().fill(row.body == .sun ? Ink.sun : Ink.midnight).frame(width: 8, height: 8)
                                .opacity(row.pos.altitude < 0 ? 0.35 : 1)
                            Text(TransitText.body(row.body)).font(InkFont.text(16, weight: .medium))
                                .foregroundStyle(row.pos.altitude < 0 ? Ink.mute : Ink.ink)
                            Spacer()
                            Text(SkyText.row(row.pos))
                                .font(InkFont.mono(14))
                                .foregroundStyle(Ink.mute)
                        }
                        .padding(.vertical, 11)
                        Divider().overlay(Ink.line)
                    }
                }
                Text(T("sky.text")).font(InkFont.small()).foregroundStyle(Ink.mute)
                InkButton(title: T("sky.start"), systemImage: "camera.viewfinder") {
                    Task { await start() }
                }
                Text(T("sky.private")).font(InkFont.small(12)).foregroundStyle(Ink.mute)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
    }

    private static func stored(_ key: String) -> Double? {
        UserDefaults.standard.object(forKey: key) as? Double
    }

    /// Blatt unten in der Kamera (aus s3-v3): Planet wählen, Satz „steht gerade dort“ mit Höhe, Richtung und Geburtsstand.
    private var focusCard: some View {
        let coordinate = sensors.location ?? sensors.fallback ?? CLLocationCoordinate2D(latitude: 48.2, longitude: 16.37)
        let h = Sky.now(.now, latitude: coordinate.latitude, longitude: coordinate.longitude)[focus]
        let natal = birth.flatMap { NatalChart(birth: $0).positions[focus] }
        return VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(DailyReading.bodies, id: \.self) { b in
                        Button {
                            focus = b
                        } label: {
                            Text(TransitText.body(b))
                                .font(InkFont.text(14, weight: .medium))
                                .foregroundStyle(b == focus ? Color.white : Ink.ink)
                                .padding(.horizontal, 14)
                                .frame(minHeight: 44)
                                .background(b == focus ? Ink.midnight : Ink.card, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            if let h {
                Text(SkyText.focus(focus, h))
                    .font(InkFont.text(15))
                    .foregroundStyle(Ink.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let natal {
                Text(T("sky.natal", TransitText.degree(natal.longitude)))
                    .font(InkFont.small(12))
                    .foregroundStyle(Ink.mute)
            }
        }
        .padding(16)
        .background(Ink.sheet, in: RoundedRectangle(cornerRadius: Ink.radius, style: .continuous))
    }

    private var statusLine: some View {
        Text(sensors.location == nil ? T("sky.nolocation") : T("sky.hint"))
            .font(InkFont.small())
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.black.opacity(0.45), in: Capsule())
    }

    @MainActor private func start() async {
        if AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined {
            cameraAllowed = await AVCaptureDevice.requestAccess(for: .video)
        } else {
            cameraAllowed = AVCaptureDevice.authorizationStatus(for: .video) == .authorized
        }
        sensors.start(fallback: birth)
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
    var location: CLLocationCoordinate2D?
    var fallback: CLLocationCoordinate2D?

    @ObservationIgnored private let motion = CMMotionManager()
    @ObservationIgnored private let locations = CLLocationManager()

    func start(fallback birth: BirthData?) {
        if let birth { fallback = CLLocationCoordinate2D(latitude: birth.latitude, longitude: birth.longitude) }
        locations.delegate = self
        locations.desiredAccuracy = kCLLocationAccuracyKilometer
        locations.requestWhenInUseAuthorization()
        locations.requestLocation()
        guard motion.isDeviceMotionAvailable else { return }
        motion.deviceMotionUpdateInterval = 1.0 / 30
        let frames = CMMotionManager.availableAttitudeReferenceFrames()
        let frame: CMAttitudeReferenceFrame = frames.contains(.xTrueNorthZVertical) ? .xTrueNorthZVertical : .xMagneticNorthZVertical
        motion.startDeviceMotionUpdates(using: frame, to: .main) { [weak self] data, _ in
            guard let self, let data else { return }
            let pose = SkyPose(rotation: data.attitude.rotationMatrix)
            self.azimuth = pose.azimuth
            self.altitude = pose.altitude
            self.roll = pose.roll
        }
    }

    func stop() {
        motion.stopDeviceMotionUpdates()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        location = locations.last?.coordinate
        // Für die Himmelsuhr auf „Heute“: grob gerundet, nur auf dem Gerät.
        if let c = location {
            UserDefaults.standard.set((c.latitude * 10).rounded() / 10, forKey: "sky.lastLat")
            UserDefaults.standard.set((c.longitude * 10).rounded() / 10, forKey: "sky.lastLon")
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.requestLocation()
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
    let natal: [Planet: EclipticPosition]?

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
        let items = placed(date: date, aspect: aspect)
        return ZStack {
            horizon(size: size, aspect: aspect)
            ForEach(items) { item in
                marker(body: item.body, below: item.below)
                    .position(x: item.x * size.width, y: item.y * size.height)
            }
        }
    }

    private func placed(date: Date, aspect: Double) -> [Placed] {
        let coordinate = sensors.location ?? sensors.fallback ?? CLLocationCoordinate2D(latitude: 48.2, longitude: 16.37)
        let now = Sky.now(date, latitude: coordinate.latitude, longitude: coordinate.longitude)
        var result: [Placed] = []
        for b in DailyReading.bodies {
            guard let h = now[b] else { continue }
            guard let p = Sky.project(h, cameraAzimuth: sensors.azimuth, cameraAltitude: sensors.altitude,
                                      roll: sensors.roll, horizontalFOV: 62, aspect: aspect) else { continue }
            result.append(Placed(body: b, x: p.x, y: p.y, below: h.altitude < 0))
        }
        return result
    }

    private func horizon(size: CGSize, aspect: Double) -> some View {
        Canvas { context, _ in
            var path = Path()
            var started = false
            for step in 0...72 {
                let az = Double(step) * 5
                guard let p = Sky.project(Horizontal(altitude: 0, azimuth: az), cameraAzimuth: sensors.azimuth, cameraAltitude: sensors.altitude,
                                          roll: sensors.roll, horizontalFOV: 62, aspect: aspect) else { started = false; continue }
                let pt = CGPoint(x: p.x * size.width, y: p.y * size.height)
                if started { path.addLine(to: pt) } else { path.move(to: pt); started = true }
            }
            context.stroke(path, with: .color(.white.opacity(0.5)), lineWidth: 1)
            for (az, key) in [(0.0, "sky.n"), (90.0, "sky.e"), (180.0, "sky.s"), (270.0, "sky.w")] {
                if let p = Sky.project(Horizontal(altitude: 0, azimuth: az), cameraAzimuth: sensors.azimuth, cameraAltitude: sensors.altitude,
                                       roll: sensors.roll, horizontalFOV: 62, aspect: aspect) {
                    context.draw(Text(T(key)).font(.system(size: 13, weight: .semibold)).foregroundColor(.white),
                                 at: CGPoint(x: p.x * size.width, y: p.y * size.height - 12))
                }
            }
        }
    }

    private func markerColor(_ body: Planet) -> Color { body == .sun ? Ink.sun : Color.white }

    private func markerSize(_ body: Planet) -> CGFloat {
        let big: Bool = body == .sun || body == .moon
        return big ? 18 : 10
    }

    private func marker(body: Planet, below: Bool) -> some View {
        VStack(spacing: 4) {
            Circle()
                .fill(markerColor(body))
                .frame(width: markerSize(body), height: markerSize(body))
                .opacity(below ? 0.45 : 1)
            Text(TransitText.body(body))
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
            if let natal, let p = natal[body] {
                Text(T("sky.natal", TransitText.degree(p.longitude)))
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.8))
            }
            if below {
                Text(T("sky.below")).font(.system(size: 10)).foregroundStyle(.white.opacity(0.7))
            }
        }
        .shadow(color: .black.opacity(0.4), radius: 3)
    }
}

/// Live-Bild der Rückkamera (nur Anzeige, nichts wird gespeichert oder gesendet).
struct CameraPreview: UIViewRepresentable {
    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
        let session = AVCaptureSession()
    }

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer.session = view.session
        view.previewLayer.videoGravity = .resizeAspectFill
        let session = view.session
        DispatchQueue.global(qos: .userInitiated).async {
            session.beginConfiguration()
            if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
               let input = try? AVCaptureDeviceInput(device: device), session.canAddInput(input) {
                session.addInput(input)
            }
            session.commitConfiguration()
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

/// Eine Zeile der Liste „Wer ist gerade oben?“.
struct SkyRow: Identifiable {
    let body: Planet
    let pos: Horizontal
    var id: Planet { body }
}

/// Himmelsrichtung in 8 Stufen (Kürzel je Sprache).
enum SkyText {
    /// „32° hoch · SO“ bzw. „unter dem Horizont · NW“.
    static func row(_ pos: Horizontal) -> String {
        let dir = direction(pos.azimuth)
        if pos.altitude < 0 { return T("sky.row.below", dir) }
        let height = Int(pos.altitude.rounded())
        return T("sky.row", height, dir)
    }

    /// „Mars steht gerade 32° über dem Horizont, Richtung SO.“
    static func focus(_ body: Planet, _ pos: Horizontal) -> String {
        let name = TransitText.body(body)
        let dir = direction(pos.azimuth)
        if pos.altitude < 0 { return T("sky.focus.below", name, dir) }
        let height = Int(pos.altitude.rounded())
        return T("sky.focus.up", name, height, dir)
    }

    static func direction(_ azimuth: Double) -> String {
        let keys = ["n", "ne", "e", "se", "s", "sw", "w", "nw"]
        let i = Int(((Ephemeris.norm(azimuth) + 22.5) / 45).rounded(.down)) % 8
        return T("sky.dir.\(keys[i])")
    }
}

/// Horizont-Streifen (s3-v5): waagrecht die Himmelsrichtung (N–O–S–W–N), senkrecht die Höhe; Linie = Horizont.
struct HorizonStrip: View {
    let rows: [SkyRow]

    var body: some View {
        Canvas { context, size in
            let horizonY = size.height * 0.62
            let rect = CGRect(origin: .zero, size: size)
            context.fill(Path(roundedRect: rect, cornerRadius: Ink.radius), with: .color(Ink.mist))
            var line = Path()
            line.move(to: CGPoint(x: 0, y: horizonY))
            line.addLine(to: CGPoint(x: size.width, y: horizonY))
            context.stroke(line, with: .color(Ink.mute.opacity(0.6)), lineWidth: 1)
            for (i, key) in ["sky.n", "sky.e", "sky.s", "sky.w", "sky.n"].enumerated() {
                let x = CGFloat(i) / 4 * (size.width - 24) + 12
                context.draw(Text(T(key)).font(.system(size: 10, weight: .medium)).foregroundColor(Ink.mute),
                             at: CGPoint(x: x, y: size.height - 10))
            }
            // Beschriftungen, die sich überdecken würden, weglassen (die höher stehende behält ihre).
            var labelled: [CGPoint] = []
            for row in rows {
                let body = row.body
                let pos = row.pos
                let x = CGFloat(Ephemeris.norm(pos.azimuth) / 360) * (size.width - 24) + 12
                let y = horizonY - CGFloat(pos.altitude / 90) * (horizonY - 14)
                let clampedY = min(max(y, 10), size.height - 22)
                let dot: CGFloat = body == .sun || body == .moon ? 9 : 6
                let color = body == .sun ? Ink.sun : Ink.midnight
                context.fill(Path(ellipseIn: CGRect(x: x - dot / 2, y: clampedY - dot / 2, width: dot, height: dot)),
                             with: .color(color.opacity(pos.altitude < 0 ? 0.3 : 1)))
                let labelAt = CGPoint(x: x, y: clampedY - 11)
                let free = !labelled.contains { abs($0.x - labelAt.x) < 46 && abs($0.y - labelAt.y) < 14 }
                if pos.altitude >= 0 && free {
                    labelled.append(labelAt)
                    context.draw(Text(TransitText.body(body)).font(.system(size: 10)).foregroundColor(Ink.ink), at: labelAt)
                }
            }
        }
        .accessibilityHidden(true)
    }
}
