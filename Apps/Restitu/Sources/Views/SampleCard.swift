import SwiftUI

/// Beispiel auf „Prüfen“: Bordkarte beim Flug, Fahrschein bei Bahn und Fernbus. Erfunden, darum steht „Beispiel“ darüber.
struct SampleCard: View {
    let mode: TransportMode
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("sample.note")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
            VStack(alignment: .leading, spacing: 0) {
                if mode == .flight { pass } else { ticket }
            }
            .padding(.horizontal, 26).padding(.vertical, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { shape.fill(Palette.sheet).shadow(color: Color.black.opacity(0.07), radius: 15, y: 8) }
            .overlay { shape.strokeBorder(Palette.edge, lineWidth: 1) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityIdentifier("sampleCard")
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 22, style: .continuous) }

    /// Bezeichnung und Wert, wie auf der Karte.
    private var fields: [(label: String, value: String)] {
        let delay = T("disruption.delay"), minutes = "\u{00A0}" + T("unit.minutes")
        switch mode {
        case .flight:
            let day = Calendar.current.date(byAdding: .day, value: -6, to: today) ?? today
            return [(T("mode.flight"), "EW\u{00A0}7582"), (T("letter.f.date"), day.dayMonth), (T("pass.seat"), "14A")]
        case .rail: return [(T("pass.train"), "ICE\u{00A0}597"), (delay, "75" + minutes), (T("pass.price"), 89.90.money())]
        case .bus: return [(T("mode.bus"), "N42"), (delay, "150" + minutes), (T("pass.price"), 29.90.money())]
        }
    }

    private var spoken: String {
        let places = mode == .flight ? "HAM, PMI" : city("HAM") + ", " + city("CGN")
        return ([T("sample.note"), places] + fields.map { $0.label + " " + $0.value }).joined(separator: ", ")
    }

    private func city(_ code: String) -> String { Airports.find(code)?.localCity ?? code }

    // MARK: Flug

    private var pass: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                Text("HAM")
                Spacer(minLength: 0)
                PlainArrow(length: 50)
                Spacer(minLength: 0)
                Text("PMI")
            }
            .font(Typo.fixed(50, max: 54)).tracking(-1.2).foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.6)
            if !typeSize.isAccessibilitySize { fieldLine.padding(.top, 8) }
            SampleCode()
                .fill(Palette.ink)
                .aspectRatio(CGFloat(SampleCode.columns) / 47, contentMode: .fit)
                .padding(.horizontal, 14).padding(.vertical, 16)
                .overlay { ScanCorners().stroke(Palette.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round)) }
                .padding(.horizontal, -5)
                .padding(.top, 20)
        }
    }

    // MARK: Bahn und Fernbus

    private var ticket: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(city("HAM"))
            HStack(spacing: 12) {
                PlainArrow(length: 32)
                Text(city("CGN"))
            }
            if !typeSize.isAccessibilitySize { fieldLine.padding(.top, 20) }
        }
        .font(Typo.fixed(30, max: 40)).tracking(-0.7).foregroundStyle(Palette.ink)
        .lineLimit(1).minimumScaleFactor(0.6)
    }

    private var fieldLine: some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(fields.indices, id: \.self) { i in
                if i > 0 { Spacer(minLength: 0) }
                VStack(alignment: i == fields.count - 1 ? .trailing : .leading, spacing: 1) {
                    Text(fields[i].label).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                    Text(fields[i].value).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                }
                .tracking(0)
                .lineLimit(1).minimumScaleFactor(0.7)
            }
        }
    }
}

/// Der schlichte Pfeil zwischen Start und Ziel.
struct PlainArrow: View {
    let length: CGFloat
    var color: Color = Palette.accent

    var body: some View {
        Path { path in
            path.addLines([CGPoint(x: 1.3, y: 12), CGPoint(x: length - 1.3, y: 12)])
            path.addLines([CGPoint(x: length - 10, y: 3), CGPoint(x: length - 1.3, y: 12), CGPoint(x: length - 10, y: 21)])
        }
        .stroke(color, style: StrokeStyle(lineWidth: 2.6, lineCap: .round, lineJoin: .round))
        .frame(width: length, height: 24)
        .accessibilityHidden(true)
    }
}

/// Ein erfundener Strichcode in der Art von PDF417. Je Zeile ein Bitmuster, vier Striche je Zeichen.
struct SampleCode: Shape {
    static let columns = 171
    static let rows = [
        "FF547D5F349819A40A61845CE3984D418CFA9F7F452",
        "FF547D41BB3A1E422BEB87046BC4CDC984F5207F452",
        "FF54547831EDDBD06943C4F9DA3C29384CFD687F452",
        "FF546BCFACE618AC0B76062C722D814082E9707F452",
        "FF546BD8305D1F94ECB84739EA8F117D0EF5CE7F452",
        "FF547AF127CC5F5E69F314F98BA9F945E0EBE27F452",
        "FF5474EFB5EF95EF0CC504110BBCD16620A71C7F452",
        "FF547E93BF32D89ECFB097866BE3B5A382AFDC7F452",
        "FF547E98B0E9D05BE986F4343A731D7910FA727F452"
    ]

    func path(in rect: CGRect) -> Path {
        let wide = rect.width / CGFloat(Self.columns), high = rect.height / CGFloat(Self.rows.count)
        return Path { path in
            for (y, row) in Self.rows.enumerated() {
                for (i, sign) in row.enumerated() {
                    let bits = sign.hexDigitValue ?? 0
                    for k in 0..<4 where bits & (8 >> k) != 0 {
                        path.addRect(CGRect(x: rect.minX + CGFloat(4 * i + k) * wide, y: rect.minY + CGFloat(y) * high, width: wide + 0.03, height: high + 0.1))
                    }
                }
            }
        }
    }
}

/// Vier Ecken um den Code: Hier scannt die Kamera.
struct ScanCorners: Shape {
    func path(in rect: CGRect) -> Path {
        let long: CGFloat = 24, r: CGFloat = 11
        /// Eine Ecke; `x` und `y` zeigen nach innen.
        func corner(_ at: CGPoint, _ x: CGFloat, _ y: CGFloat, _ path: inout Path) {
            path.move(to: CGPoint(x: at.x, y: at.y + y * long))
            path.addLine(to: CGPoint(x: at.x, y: at.y + y * r))
            path.addQuadCurve(to: CGPoint(x: at.x + x * r, y: at.y), control: at)
            path.addLine(to: CGPoint(x: at.x + x * long, y: at.y))
        }
        var path = Path()
        corner(CGPoint(x: rect.minX, y: rect.minY), 1, 1, &path)
        corner(CGPoint(x: rect.maxX, y: rect.minY), -1, 1, &path)
        corner(CGPoint(x: rect.minX, y: rect.maxY), 1, -1, &path)
        corner(CGPoint(x: rect.maxX, y: rect.maxY), -1, -1, &path)
        return path
    }
}
