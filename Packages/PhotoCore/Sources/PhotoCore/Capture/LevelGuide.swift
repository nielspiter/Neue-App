import CoreMotion
import SwiftUI

/// Lage des iPhones aus dem Lagesensor, als Hilfe für Fotos „wie beim letzten Mal".
/// Reine Rechnung, damit sie ohne Gerät prüfbar ist. Der Sensor braucht keine Erlaubnis, nichts verlässt das Gerät.
public struct LevelReading: Equatable, Sendable {
    /// Das iPhone liegt (fast) flach, Kamera zeigt nach unten oder oben (z. B. Oberkopf, Tisch, Teller).
    public let isFlat: Bool
    /// Seitliche Neigung in Grad bei aufrechtem iPhone (minus = nach links gekippt). Flach liegend: 0.
    public let roll: Double
    /// Abweichung von „gerade" in Grad, immer positiv (aufrecht: Betrag der seitlichen Neigung,
    /// flach: Winkel zur Waagerechten).
    public let deviation: Double

    /// Gerade genug für ein vergleichbares Foto.
    public var isLevel: Bool { deviation <= (isFlat ? 4 : 2) }

    /// `x`, `y`, `z`: Richtung der Schwerkraft im Hochformat (aufrecht gehalten: 0, −1, 0; flach mit Bildschirm
    /// nach oben: 0, 0, −1).
    public init(gravityX x: Double, y: Double, z: Double) {
        let length = max((x * x + y * y + z * z).squareRoot(), 0.0001)
        let nz = min(1, max(-1, z / length))
        if abs(nz) > 0.8 {
            isFlat = true
            roll = 0
            deviation = acos(abs(nz)) * 180 / .pi
        } else {
            isFlat = false
            let angle = atan2(x, -y) * 180 / .pi
            roll = angle
            deviation = abs(angle)
        }
    }
}

/// Liest den Lagesensor, solange die Kamera offen ist.
@MainActor
final class LevelModel: ObservableObject {
    @Published var reading: LevelReading?
    private let motion = CMMotionManager()

    func start() {
        // Für automatische Bildschirmfotos (`-shotLevel YES`): feste, leicht schiefe Lage zeigen.
        if UserDefaults.standard.bool(forKey: "shotLevel") {
            reading = LevelReading(gravityX: 0.07, y: -0.99, z: -0.05)
            return
        }
        guard motion.isDeviceMotionAvailable, !motion.isDeviceMotionActive else { return }
        motion.deviceMotionUpdateInterval = 1.0 / 20.0
        motion.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
            guard let gravity = data?.gravity else { return }
            let next = LevelReading(gravityX: gravity.x, y: gravity.y, z: gravity.z)
            MainActor.assumeIsolated {
                guard let self else { return }
                let wasLevel = self.reading?.isLevel ?? false
                self.reading = next
                if next.isLevel, !wasLevel { Haptics.tick() }
            }
        }
    }

    func stop() {
        if motion.isDeviceMotionActive { motion.stopDeviceMotionUpdates() }
    }
}

/// Wasserwaage über dem Kamerabild: eine Linie, die mit der Neigung kippt und grün wird, wenn das iPhone gerade ist.
/// Ohne Lagesensor (z. B. im Simulator) bleibt sie unsichtbar.
struct LevelGuide: View {
    /// Eigener Text der App zur Lage; `nil` = Text des Kerns.
    var ownText: ((LevelReading) -> String?)?
    @StateObject private var model = LevelModel()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static func text(for reading: LevelReading, own: ((LevelReading) -> String?)?) -> String {
        if let text = own?(reading) { return text }
        return reading.isLevel ? L("capture.level.ok") : L("capture.level.tilt", Int(reading.deviation.rounded()))
    }

    var body: some View {
        // Die durchsichtige Fläche ist immer da: Nur so löst `onAppear` aus und der Sensor startet,
        // auch solange noch kein Messwert vorliegt (eine leere Gruppe erscheint nie).
        ZStack {
            Color.clear
            if let reading = model.reading {
                let color: Color = reading.isLevel ? .green : .white
                VStack(spacing: 10) {
                    ZStack {
                        Capsule().fill(.white.opacity(0.35)).frame(width: 150, height: 2)
                        if reading.isFlat {
                            Circle().strokeBorder(color, lineWidth: 2.5)
                                .frame(width: 26 + min(reading.deviation, 20) * 2, height: 26 + min(reading.deviation, 20) * 2)
                        } else {
                            Capsule().fill(color).frame(width: 96, height: 3.5)
                                .rotationEffect(.degrees(-max(-30, min(30, reading.roll))))
                        }
                    }
                    .frame(height: 70)
                    Text(Self.text(for: reading, own: ownText))
                        .font(.footnote.weight(.semibold).monospacedDigit())
                        .foregroundStyle(reading.isLevel ? Color.black : Color.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(reading.isLevel ? AnyShapeStyle(Color.green) : AnyShapeStyle(.ultraThinMaterial), in: Capsule())
                }
                .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: reading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Self.text(for: reading, own: ownText))
            }
        }
        .allowsHitTesting(false)
        .onAppear { model.start() }
        .onDisappear { model.stop() }
    }
}
