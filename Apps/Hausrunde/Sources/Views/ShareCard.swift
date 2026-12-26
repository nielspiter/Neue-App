import SwiftUI
import UIKit

/// Schutzzone um die Wohnung: Beim Teilen als Bild werden die ersten und letzten Meter der Strecke weggelassen,
/// damit niemand aus dem Bild ablesen kann, wo die Runde beginnt (meist vor der Haustür).
enum PrivacyZone {
    static let meters: Double = 200

    static func trim(_ pts: [GeoPoint], meters: Double = PrivacyZone.meters) -> [GeoPoint] {
        range(pts, meters: meters).map { Array(pts[$0]) } ?? []
    }

    /// Die Punkte, die im Bild bleiben dürfen.
    static func range(_ pts: [GeoPoint], meters: Double = PrivacyZone.meters) -> ClosedRange<Int>? {
        guard pts.count > 2 else { return nil }
        var head = 0, run = 0.0
        while head < pts.count - 1, run < meters { run += pts[head].step(to: pts[head + 1]); head += 1 }
        var tail = pts.count - 1; run = 0
        while tail > head, run < meters { run += pts[tail - 1].step(to: pts[tail]); tail -= 1 }
        guard tail - head >= 1 else { return nil }
        return head...tail
    }
}

/// Bild zum Teilen: Streckenumriss (mit Schutzzone, ohne Karte, ohne Ort), Zeit, Strecke, Tempo.
/// Wird nur auf dem iPhone gezeichnet; geteilt wird nur, was der Nutzer selbst weitergibt.
struct ShareCard: View {
    let title: String
    let date: Date
    let points: [GeoPoint]
    let moving: TimeInterval
    let distance: Double
    let sport: Sport
    let gap: TimeInterval?
    /// Abschnitt je Punkt und Abstand je Abschnitt (`RouteResult`).
    let index: [Int]
    let gaps: [TimeInterval?]
    /// Der dicke Abschnitt.
    var most: Int?

    /// Was sich an einer gespeicherten Einheit noch ändern kann: Gilt eine andere Bestzeit oder heißt die Runde anders, entsteht das Bild neu.
    struct Facts: Equatable {
        var title: String
        var moving: TimeInterval
        var gap: TimeInterval?
        var gaps: [TimeInterval?]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("\(title) · \(date.formatted(.dateTime.day().month(.abbreviated).locale(LanguageChoice.locale)))")
                .font(S.text(17, weight: .semibold)).foregroundStyle(Color(white: 0.42))
            if let shown = PrivacyZone.range(points), index.count == points.count {
                RouteResult(points: Array(points[shown]), index: Array(index[shown]), gaps: gaps, most: most, showsStart: false)
                    .frame(height: 320)
                if gaps.contains(where: { $0 != nil }) { RouteLegend(showsUnknown: RouteVerdict.each(gaps).contains(.unknown)) }
            }
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Text(RouteMath.durationText(moving)).font(.custom("Jost-Light", size: 76)).monospacedDigit()
                if let gap {
                    Text(Units.gap(gap)).font(.custom("Jost-Medium", size: 30)).monospacedDigit()
                        .foregroundStyle(gap > 0 ? S.behind : S.ahead)
                }
            }
            .foregroundStyle(Color(white: 0.07))
            HStack(spacing: 16) {
                Text("\(Units.distance(distance)) \(Units.distanceUnit)")
                Text(sport.showsSpeed ? "\(Units.speed(seconds: moving, meters: distance)) \(Units.speedUnit)"
                                      : "\(Units.pace(seconds: moving, meters: distance)) \(Units.paceUnit)")
            }
            .font(S.text(19, weight: .medium)).foregroundStyle(Color(white: 0.07))
            HStack(spacing: 8) {
                Circle().fill(Color(white: 0.07)).frame(width: 12, height: 12)
                Text(T("share.mark")).font(S.text(14, weight: .medium)).foregroundStyle(Color(white: 0.42))
            }
        }
        .padding(32)
        .frame(width: 540)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }

    /// Zeichnet das Bild und legt es als PNG in den temporären Ordner (zum Teilen).
    @MainActor func fileURL() -> URL? {
        let renderer = ImageRenderer(content: self)
        renderer.scale = 2
        guard let image = renderer.uiImage, let data = image.pngData() else { return nil }
        let url = Export.folder.appendingPathComponent(Export.imageName(date))
        do { try data.write(to: url, options: .atomic) } catch { return nil }
        return url
    }
}
