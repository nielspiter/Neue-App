import SwiftUI

/// GP-0293 (Soll-Video 9.12.2026, Paket 1): Zeichen und Name der App rechts oben auf „Heute“.
/// GP-0346 (Video „Mein Film 7“, Paket 1): im aktiven Kopf (`NewTodayView.topBar`) steht es ganz rechts in der Kopfzeile,
/// nach dem Kalender-Symbol; dort ist es für VoiceOver ausgeblendet (Schmuck, die Überschrift trägt den Inhalt).
/// GP-0374: dasselbe Zeichen wie das App-Symbol, nur hier und auf Willkommen.
struct Z2HeaderMark: View {
    var side: CGFloat = 26
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        HStack(spacing: style.spacing.s) {
            Z2AppMark(side: side)
            Text(AppName.display)
                .font(.callout.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(minHeight: 44)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(AppName.display)
    }
}

/// Das K mit dem Balken darunter, gezeichnet wie das App-Symbol (Maße auf 1024 Punkte bezogen).
struct Z2AppMark: View {
    var side: CGFloat = 26
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let ink: Color = style.primaryButtonText.color
        ZStack {
            RoundedRectangle(cornerRadius: side * 0.225, style: .continuous).fill(style.primaryButtonFill.color)
            Letter().stroke(ink, style: StrokeStyle(lineWidth: side * 0.109, lineCap: .round, lineJoin: .round))
            bar(x: 230, width: 564).fill(ink.opacity(0.45))
            bar(x: 430, width: 250).fill(ink)
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }

    private func bar(x: CGFloat, width: CGFloat) -> Path {
        let unit: CGFloat = side / 1024
        return Path(roundedRect: CGRect(x: x * unit, y: 720 * unit, width: width * unit, height: 84 * unit), cornerRadius: 42 * unit)
    }

    private struct Letter: Shape {
        func path(in rect: CGRect) -> Path {
            let unit: CGFloat = rect.width / 1024
            func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * unit, y: rect.minY + y * unit) }
            var path = Path()
            path.move(to: at(330, 210))
            path.addLine(to: at(330, 600))
            path.move(to: at(690, 210))
            path.addLine(to: at(400, 420))
            path.addLine(to: at(690, 600))
            return path
        }
    }
}
