import AVFoundation
import Foundation

/// Entfernungs-Messung zu einem Foto (LiDAR hinten oder TrueDepth vorn). Wird nur auf dem iPhone erhoben und
/// bleibt dort: Die App entscheidet über `ScanFlowConfig.depthContext`, welche abgeleiteten Angaben (z. B.
/// „das Bild zeigt etwa 38 × 29 cm") sie der Auswertung mitgibt, und nennt das in ihrem Datenblatt.
/// Auf Geräten ohne Sensor, im Simulator und bei Fotos aus der Mediathek gibt es keine Messung (`nil`).
public struct DepthReading: Equatable, Sendable {
    public enum Source: String, Sendable {
        /// LiDAR der Rückkamera (genau, etwa 0,2 bis 5 m).
        case lidar
        /// TrueDepth der Frontkamera.
        case trueDepth
    }

    public let source: Source
    /// Größe der verkleinerten Tiefenkarte (Sensor-Ausrichtung, lange Seite = `width`).
    public let width: Int
    public let height: Int
    /// Entfernung in Metern je Punkt, zeilenweise. 0 = kein Messwert an dieser Stelle.
    public let meters: [Float]
    /// Bildwinkel der langen Seite in Grad, Zoom schon eingerechnet.
    public let fieldOfView: Double

    public init(source: Source, width: Int, height: Int, meters: [Float], fieldOfView: Double) {
        self.source = source
        self.width = max(0, width)
        self.height = max(0, height)
        self.meters = meters.count == max(0, width) * max(0, height) ? meters : []
        self.fieldOfView = fieldOfView
    }

    private static func isValid(_ value: Float) -> Bool { value.isFinite && value > 0.05 && value < 10 }

    /// Anteil der Punkte mit Messwert (0...1).
    public var coverage: Double {
        guard !meters.isEmpty else { return 0 }
        return Double(meters.filter(Self.isValid).count) / Double(meters.count)
    }

    /// Mittlere Entfernung (Median) in einem Ausschnitt um die Bildmitte. `share` = Kantenlänge des Ausschnitts (0...1).
    public func distance(centerShare share: Double = 0.3) -> Double? {
        guard !meters.isEmpty, width > 0, height > 0 else { return nil }
        let part = min(max(share, 0.05), 1)
        let spanX = max(1, Int(Double(width) * part)), spanY = max(1, Int(Double(height) * part))
        let startX = (width - spanX) / 2, startY = (height - spanY) / 2
        var values: [Float] = []
        values.reserveCapacity(spanX * spanY)
        for y in startY..<(startY + spanY) {
            for x in startX..<(startX + spanX) {
                let value = meters[y * width + x]
                if Self.isValid(value) { values.append(value) }
            }
        }
        // Zu wenige Messpunkte: lieber keine Angabe als eine zufällige.
        guard values.count >= max(min(3, spanX * spanY), spanX * spanY / 4) else { return nil }
        values.sort()
        return Double(values[values.count / 2])
    }

    /// Entfernung zur Bildmitte in Metern.
    public var centerDistance: Double? { distance() }

    /// So viel zeigt das ganze Foto in der Entfernung der Bildmitte: lange und kurze Seite in Metern.
    /// Gilt für eine Fläche, die ungefähr quer zur Blickrichtung liegt (Foto von oben auf den Teller).
    public var sceneSize: (long: Double, short: Double)? {
        guard let distance = centerDistance, fieldOfView > 1, fieldOfView < 170, width > 0, height > 0 else { return nil }
        let long = 2 * distance * tan(fieldOfView / 2 * .pi / 180)
        return (long, long * Double(height) / Double(width))
    }

    /// Reicht die Messung für eine Größen-Angabe? (genug Messpunkte, Bildmitte zwischen 15 cm und 1,5 m)
    public var isReliable: Bool {
        guard let distance = centerDistance else { return false }
        return coverage >= 0.5 && distance >= 0.15 && distance <= 1.5
    }

    /// Bildwinkel nach Zoom: Zoomen verkleinert den sichtbaren Ausschnitt.
    public static func fieldOfView(base: Double, zoom: Double) -> Double {
        guard base > 1, base < 170, zoom > 0 else { return base }
        return 2 * atan(tan(base / 2 * .pi / 180) / zoom) * 180 / .pi
    }
}

extension DepthReading {
    /// Liest die Tiefendaten eines Fotos und verkleinert sie (höchstens `maxWidth` Punkte breit).
    static func make(from depthData: AVDepthData, source: Source, fieldOfView: Double, maxWidth: Int = 64) -> DepthReading? {
        let converted = depthData.depthDataType == kCVPixelFormatType_DepthFloat32
            ? depthData : depthData.converting(toDepthDataType: kCVPixelFormatType_DepthFloat32)
        let buffer = converted.depthDataMap
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        let fullWidth = CVPixelBufferGetWidth(buffer), fullHeight = CVPixelBufferGetHeight(buffer)
        guard fullWidth > 0, fullHeight > 0, let base = CVPixelBufferGetBaseAddress(buffer) else { return nil }
        let rowBytes = CVPixelBufferGetBytesPerRow(buffer)
        let step = max(1, Int((Double(fullWidth) / Double(max(8, maxWidth))).rounded(.up)))
        let width = fullWidth / step, height = fullHeight / step
        guard width > 0, height > 0 else { return nil }
        var meters = [Float](repeating: 0, count: width * height)
        for y in 0..<height {
            let row = base.advanced(by: y * step * rowBytes).assumingMemoryBound(to: Float32.self)
            for x in 0..<width {
                let value = row[x * step]
                meters[y * width + x] = value.isFinite && value > 0 ? value : 0
            }
        }
        return DepthReading(source: source, width: width, height: height, meters: meters, fieldOfView: fieldOfView)
    }
}
