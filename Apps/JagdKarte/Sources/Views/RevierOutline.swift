import SwiftUI

/// Umriss eines Reviers als kleines Bild (man erkennt sein Revier an der Form), Fläche in der hellen Akzent-Tönung.
struct RevierOutline: View {
    let points: [Coord]
    /// Runde 4, Nr. 2: Sitze als Punkte im Umriss – das Revier wird zur kleinen Karte.
    var seats: [Coord] = []

    var body: some View {
        Canvas { ctx, size in
            guard points.count >= 3,
                  let minLat = points.map(\.lat).min(), let maxLat = points.map(\.lat).max(),
                  let minLon = points.map(\.lon).min(), let maxLon = points.map(\.lon).max() else { return }
            // Längengrade werden zum Pol hin schmaler: mit cos(Breite) ausgleichen, sonst ist das Revier zu breit (v7-Nachbau).
            let k = cos((minLat + maxLat) / 2 * .pi / 180)
            let w = max((maxLon - minLon) * k, 1e-9), h = max(maxLat - minLat, 1e-9)
            let scale = min((size.width - 8) / w, (size.height - 8) / h)
            let ox = (size.width - w * scale) / 2, oy = (size.height - h * scale) / 2
            var path = Path()
            for (i, p) in points.enumerated() {
                let pt = CGPoint(x: ox + (p.lon - minLon) * k * scale, y: oy + (maxLat - p.lat) * scale)
                if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
            }
            path.closeSubpath()
            ctx.fill(path, with: .color(AppRecipe.revierFill))  // Designprüfung D16: kühles Grün statt Creme
            ctx.stroke(path, with: .color(AppRecipe.ink), style: StrokeStyle(lineWidth: 1.5, lineJoin: .round))
            let dot = max(4, min(size.width, size.height) * 0.07)
            for p in seats {
                let pt = CGPoint(x: ox + (p.lon - minLon) * k * scale, y: oy + (maxLat - p.lat) * scale)
                ctx.fill(Path(ellipseIn: CGRect(x: pt.x - dot / 2, y: pt.y - dot / 2, width: dot, height: dot)), with: .color(AppRecipe.ink))
            }
        }
        .background(AppRecipe.previewGround, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
