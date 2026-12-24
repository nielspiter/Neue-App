import SwiftUI

/// Rechnung hinter einem Transit: wo der Planet am Himmel steht, wo der andere bei der Geburt stand und welcher Winkel dazwischen liegt.
struct TransitProof {
    let hit: TransitHit
    /// Beim Mond der Augenblick des genauen Winkels, sonst Mittag des Tages.
    let moment: Date
    let sky: Double
    let birth: Double
    /// Kürzerer Winkel zwischen beiden, 0…180 Grad.
    let angle: Double

    init?(hit: TransitHit, natal: [Planet: EclipticPosition], reference: Date) {
        guard let born = natal[hit.natal]?.longitude else { return nil }
        self.hit = hit
        moment = hit.exactAt ?? reference
        birth = born
        sky = Ephemeris.position(of: hit.transiting, jdUT: Ephemeris.julianDay(moment)).longitude
        angle = Aspects.separation(sky, born)
    }

    /// „14,3° Löwe“. Abgeschnitten statt gerundet, damit nie „30,0°“ dasteht.
    static func place(_ longitude: Double) -> String {
        let inSign = Ephemeris.norm(longitude).truncatingRemainder(dividingBy: 30)
        return ((inSign * 10).rounded(.down) / 10).oneDecimal + "° " + TransitText.sign(Sign(longitude: longitude))
    }
}

/// Was die Rechnung gerade zeigt (für das Blatt).
struct ProofItem: Identifiable {
    let id = UUID()
    let proof: TransitProof
}

/// „So gerechnet“: der eigene Nutzen von Aspekta in einem Blatt. Jede Aussage lässt sich mit einer Planeten-Tabelle und am echten Himmel
/// nachprüfen, und die App sagt, wo die Rechnung aufhört und die Deutung beginnt.
struct ProofView: View {
    let proof: TransitProof
    let timeKnown: Bool
    let place: SkyPlace?
    let onSky: () -> Void
    let onClose: () -> Void

    private var hit: TransitHit { proof.hit }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(TransitText.why(hit))
                        .font(InkFont.title(24))
                        .foregroundStyle(Ink.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    AngleFigure(proof: proof)
                        .frame(width: 220, height: 220)
                        .frame(maxWidth: .infinity)
                    VStack(alignment: .leading, spacing: 0) {
                        row(T("proof.sky", TransitText.body(hit.transiting), momentText), TransitProof.place(proof.sky))
                        row(T("proof.birth", TransitText.body(hit.natal)), TransitProof.place(proof.birth))
                        row(T("proof.angle"), proof.angle.oneDecimal + "°")
                    }
                    Text(rule).font(InkFont.text(16)).foregroundStyle(Ink.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if !timeKnown {
                        Text(T("proof.notime")).font(InkFont.text(15)).foregroundStyle(Ink.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let place { live(place) }
                    Divider().overlay(Ink.line)
                    Text(T("proof.limit")).font(InkFont.text(15)).foregroundStyle(Ink.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
            }
            .background(Ink.sheet.ignoresSafeArea())
            .navigationTitle(T("proof.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("sky.close"), action: onClose) }
            }
        }
        .dynamicTypeSize(...InkFont.largest)
    }

    /// Ohne Geburtszeit wäre die Uhrzeit des Mond-Winkels auf Minuten genau vorgetäuscht.
    private var momentText: String {
        guard hit.exactAt != nil else { return T("proof.noon") }
        return timeKnown ? DateText.time(proof.moment) : T("proof.today")
    }

    private var rule: String {
        let name = TransitText.aspect(hit.kind), degrees = Int(hit.kind.rawValue)
        if hit.transiting == .moon { return T("proof.rule.moon", name, degrees) }
        return T("proof.rule", name, degrees, (hit.kind.orb * 0.5).oneDecimal)
    }

    private func row(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(title).foregroundStyle(Ink.mute)
                    Spacer(minLength: 12)
                    Text(value).foregroundStyle(Ink.ink).monospacedDigit()
                }
                .lineLimit(1)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).foregroundStyle(Ink.mute)
                    Text(value).foregroundStyle(Ink.ink).monospacedDigit()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(InkFont.text(16))
            .padding(.vertical, 12)
            Divider().overlay(Ink.line)
        }
        .accessibilityElement(children: .combine)
    }

    /// Jetzt am Himmel: der Beweis für draußen.
    @ViewBuilder private func live(_ place: SkyPlace) -> some View {
        if let now = SkyRow.all(at: SkyClock.now, place: place).first(where: { $0.body == hit.transiting }) {
            VStack(alignment: .leading, spacing: 4) {
                Text(SkyText.focus(now.body, now.pos, isUp: now.isUp)).font(InkFont.text(16)).foregroundStyle(Ink.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let note = place.note { Text(note).font(InkFont.small()).foregroundStyle(Ink.mute) }
                InkLink(title: T("proof.look"), systemImage: "moon.stars", action: onSky)
            }
        }
    }
}

/// Tierkreis mit zwei Zeigern: der Planet am Himmel (Akzent) und die Stelle bei der Geburt (orange), dazwischen der Winkel als Bogen.
struct AngleFigure: View {
    let proof: TransitProof

    var body: some View {
        Canvas { context, size in draw(context, size) }
            .accessibilityHidden(true)
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        let radius = min(size.width, size.height) / 2 - 16
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        func point(_ longitude: Double, _ r: CGFloat) -> CGPoint { WheelLayout.point(longitude, ascendant: 0, radius: r, center: center) }

        let ring = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius))
        context.fill(ring, with: .color(Ink.card))
        context.stroke(ring, with: .color(Ink.line), lineWidth: 1)
        for step in 0..<12 {
            var tick = Path()
            tick.move(to: point(Double(step) * 30, radius))
            tick.addLine(to: point(Double(step) * 30, radius - 8))
            context.stroke(tick, with: .color(Ink.midnight), lineWidth: 1)
        }

        // Bogen auf dem kürzeren Weg von der Geburtsstelle zum Himmel.
        var turn = Ephemeris.norm(proof.sky - proof.birth)
        if turn > 180 { turn -= 360 }
        var arc = Path()
        for i in 0...60 {
            let p = point(proof.birth + turn * Double(i) / 60, radius * 0.34)
            if i == 0 { arc.move(to: p) } else { arc.addLine(to: p) }
        }
        context.stroke(arc, with: .color(Ink.midnight), style: StrokeStyle(lineWidth: 2, lineCap: .round))

        hand(context, from: center, to: point(proof.birth, radius), color: Ink.sun)
        hand(context, from: center, to: point(proof.sky, radius), color: Ink.midnight)
        // Bei einer Konjunktion liegen beide Stellen übereinander: die Zeichen auseinanderrücken.
        let apart = proof.angle < 24 ? (24 - proof.angle) / 2 : 0
        let side: Double = turn >= 0 ? 1 : -1
        glyph(proof.hit.natal, context, at: point(proof.birth - side * apart, radius * 0.72), color: Ink.sun)
        glyph(proof.hit.transiting, context, at: point(proof.sky + side * apart, radius * 0.72), color: Ink.midnight)
    }

    private func hand(_ context: GraphicsContext, from center: CGPoint, to end: CGPoint, color: Color) {
        var line = Path()
        line.move(to: center)
        line.addLine(to: end)
        context.stroke(line, with: .color(color), lineWidth: 1.5)
        context.fill(Path(ellipseIn: CGRect(x: end.x - 5, y: end.y - 5, width: 10, height: 10)), with: .color(color))
    }

    private func glyph(_ body: Planet, _ context: GraphicsContext, at point: CGPoint, color: Color) {
        context.fill(Path(ellipseIn: CGRect(x: point.x - 15, y: point.y - 15, width: 30, height: 30)), with: .color(Ink.card))
        GlyphData.draw(GlyphData.planets[body] ?? "", in: context, at: point, size: 20, color: color, weight: 1.7)
    }
}
