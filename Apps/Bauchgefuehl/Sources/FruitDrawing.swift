import SwiftUI

/// Liest die Pfad-Befehle aus `FruitPaths` (M, L, Q, C, Z wie in SVG, absolut; E = Ellipse: Mitte x y, Radien x y).
enum FruitPath {
    enum Command: Equatable {
        case move(CGPoint), line(CGPoint), quad(CGPoint, CGPoint), cubic(CGPoint, CGPoint, CGPoint), ellipse(CGRect), close
    }

    /// `nil`, wenn etwas nicht stimmt (der Test prüft alle Zeichnungen).
    static func parse(_ text: String) -> [Command]? {
        var out: [Command] = []
        var tokens = text.split(separator: " ")[...]
        func numbers(_ count: Int) -> [CGFloat]? {
            let values = tokens.prefix(count).compactMap { Double($0) }.map { CGFloat($0) }
            guard values.count == count else { return nil }
            tokens = tokens.dropFirst(count)
            return values
        }
        while let command = tokens.popFirst() {
            switch command {
            case "M": guard let v = numbers(2) else { return nil }; out.append(.move(CGPoint(x: v[0], y: v[1])))
            case "L": guard let v = numbers(2) else { return nil }; out.append(.line(CGPoint(x: v[0], y: v[1])))
            case "Q": guard let v = numbers(4) else { return nil }; out.append(.quad(CGPoint(x: v[0], y: v[1]), CGPoint(x: v[2], y: v[3])))
            case "C":
                guard let v = numbers(6) else { return nil }
                out.append(.cubic(CGPoint(x: v[0], y: v[1]), CGPoint(x: v[2], y: v[3]), CGPoint(x: v[4], y: v[5])))
            case "E":
                guard let v = numbers(4) else { return nil }
                out.append(.ellipse(CGRect(x: v[0] - v[2], y: v[1] - v[3], width: v[2] * 2, height: v[3] * 2)))
            case "Z": out.append(.close)
            default: return nil
            }
        }
        return out.isEmpty ? nil : out
    }

    static func path(_ text: String) -> Path {
        var path = Path()
        for command in parse(text) ?? [] {
            switch command {
            case .move(let p): path.move(to: p)
            case .line(let p): path.addLine(to: p)
            case .quad(let c, let p): path.addQuadCurve(to: p, control: c)
            case .cubic(let a, let b, let p): path.addCurve(to: p, control1: a, control2: b)
            case .ellipse(let rect): path.addEllipse(in: rect)
            case .close: path.closeSubpath()
            }
        }
        return path
    }
}

/// Markenzeichen: die Frucht der Woche als Strichzeichnung. Die Linie bleibt in jeder Größe gleich dick.
struct FruitDrawing: View {
    let key: String
    var lineWidth: CGFloat = 2.5

    var body: some View {
        Canvas { context, size in
            // Etwas Rand, damit die Linie nicht abgeschnitten wird.
            let side = min(size.width, size.height) - lineWidth
            let scale = CGAffineTransform(translationX: (size.width - side) / 2, y: (size.height - side) / 2).scaledBy(x: side / 100, y: side / 100)
            let style = StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
            for text in FruitPaths.outline[key] ?? [] {
                let path = FruitPath.path(text).applying(scale)
                context.fill(path, with: .color(Pass.fruit))
                context.stroke(path, with: .color(Pass.stamp), style: style)
            }
            for text in FruitPaths.detail[key] ?? [] {
                context.stroke(FruitPath.path(text).applying(scale), with: .color(Pass.stamp), style: style)
            }
        }
        .accessibilityHidden(true)
    }

    /// Anteil der vollen Größe: wächst mit jeder Woche, zwischen zwei Wochen stufenlos (beim Wischen).
    static func growth(week: Double) -> CGFloat {
        let clamped = min(max(week, Double(WeekInfo.first)), 40)
        return CGFloat(0.4 + 0.6 * (clamped - Double(WeekInfo.first)) / Double(40 - WeekInfo.first))
    }
}

/// Bild der Begrüßung: drei Früchte aus drei Wochen, so wächst es.
struct WelcomeFruits: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: 18) {
            FruitDrawing(key: "raspberry", lineWidth: 2).frame(width: 40, height: 40)
            FruitDrawing(key: "lemon", lineWidth: 2).frame(width: 72, height: 72)
            FruitDrawing(key: "grapefruit", lineWidth: 2).frame(width: 116, height: 116)
        }
        .accessibilityHidden(true)
    }
}

/// Senkrechte Messlinie mit der echten Länge.
struct MeasureLine: View {
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            VStack(spacing: 0) {
                Rectangle().frame(width: 14, height: 2)
                Rectangle().frame(width: 2)
                Rectangle().frame(width: 14, height: 2)
            }
            .foregroundStyle(Pass.stamp)
            Text(text)
                .font(Pass.head(17, relativeTo: .headline))
                .foregroundStyle(Pass.ink)
                .monospacedDigit()
                .fixedSize()
        }
        .accessibilityHidden(true)
    }
}
