import SwiftUI
import PhotoCore

/// Untere Leiste mit vier Bereichen und selbst gezeichneten Zeichen. Gedrückt halten zeigt das Wort bei großer Schrift groß.
struct TabBar: View {
    @Binding var selection: String

    var body: some View {
        VStack(spacing: 0) {
            Hairline()
            HStack(alignment: .top, spacing: 0) {
                area("home", T("tab.home"), .today)
                area("spaces", T("tab.spaces"), .rooms)
                area("progress", T("tab.progress"), .gone)
                area("profile", T("tab.profile"), .me)
            }
            .padding(.horizontal, 10)
            .padding(.top, 8)
        }
        .background(Style.page, ignoresSafeAreaEdges: .bottom)
    }

    private func area(_ id: String, _ title: String, _ sign: TabSign.Kind) -> some View {
        let isOn = selection == id
        return Button {
            if !isOn { Haptics.tick() }
            selection = id
        } label: {
            VStack(spacing: 4) {
                TabSign(kind: sign).frame(width: 24, height: 24)
                Text(title)
                    .font(.system(size: 11, weight: isOn ? .semibold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(isOn ? Style.ink : Style.mute)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityShowsLargeContentViewer {
            TabSign(kind: sign).frame(width: 60, height: 60)
            Text(title)
        }
    }
}

/// Zeichen der Leiste, gezeichnet in einem Feld von 24 mal 24.
struct TabSign: View {
    enum Kind { case today, rooms, gone, me }
    let kind: Kind

    var body: some View {
        GeometryReader { geo in
            let unit = min(geo.size.width, geo.size.height) / 24
            let scale = CGAffineTransform(scaleX: unit, y: unit)
            ZStack {
                lines.applying(scale).stroke(style: StrokeStyle(lineWidth: 1.9 * unit, lineCap: .round, lineJoin: .round))
                if kind == .today { Path(CGRect(x: 4, y: 8.5, width: 16, height: 7)).applying(scale).fill() }
            }
        }
        .accessibilityHidden(true)
    }

    private var lines: Path {
        Path { path in
            switch kind {
            case .today:
                // Eine Zone zwischen zwei schon leeren.
                path.move(to: CGPoint(x: 4, y: 4.5)); path.addLine(to: CGPoint(x: 20, y: 4.5))
                path.move(to: CGPoint(x: 4, y: 19.5)); path.addLine(to: CGPoint(x: 20, y: 19.5))
            case .rooms:
                path.addRoundedRect(in: CGRect(x: 4, y: 4, width: 6.5, height: 16), cornerSize: CGSize(width: 1, height: 1))
                path.addRoundedRect(in: CGRect(x: 13.5, y: 4, width: 6.5, height: 16), cornerSize: CGSize(width: 1, height: 1))
            case .gone:
                // Geschlossene Kiste mit Haken; ein Pfeil nach oben sähe aus wie „Teilen“.
                path.addRoundedRect(in: CGRect(x: 3.5, y: 4.5, width: 17, height: 4.5), cornerSize: CGSize(width: 1, height: 1))
                path.move(to: CGPoint(x: 5, y: 9)); path.addLine(to: CGPoint(x: 5, y: 19.5))
                path.addLine(to: CGPoint(x: 19, y: 19.5)); path.addLine(to: CGPoint(x: 19, y: 9))
                path.move(to: CGPoint(x: 9, y: 14.2)); path.addLine(to: CGPoint(x: 11.2, y: 16.4)); path.addLine(to: CGPoint(x: 15.2, y: 12.2))
            case .me:
                path.addEllipse(in: CGRect(x: 8.2, y: 4.2, width: 7.6, height: 7.6))
                path.move(to: CGPoint(x: 4.5, y: 20))
                path.addCurve(to: CGPoint(x: 12, y: 14), control1: CGPoint(x: 5.3, y: 16), control2: CGPoint(x: 8.2, y: 14))
                path.addCurve(to: CGPoint(x: 19.5, y: 20), control1: CGPoint(x: 15.8, y: 14), control2: CGPoint(x: 18.7, y: 16))
            }
        }
    }
}
