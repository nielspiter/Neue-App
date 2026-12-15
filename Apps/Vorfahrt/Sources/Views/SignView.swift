import SwiftUI

/// Verkehrszeichen, selbst gezeichnet nach den Formen der StVO (keine fremden Bilder).
struct SignView: View {
    let number: String
    var size: CGFloat = 120

    /// Zeichen, die hier gezeichnet werden (andere zeigt die Kamera als Foto).
    static let drawn: Set<String> = ["101", "201", "205", "206", "215", "220", "250", "267", "274", "283", "286", "301", "306", "720"]

    private var base: String { number.split(separator: "-").first.map(String.init) ?? number }

    var body: some View {
        ZStack { drawing }
            .frame(width: size, height: size)
            .accessibilityElement()
            .accessibilityLabel(T("sign.\(base)"))
    }

    @ViewBuilder private var drawing: some View {
        let s = size
        switch base {
        case "205":
            ZStack {
                SignFormShape(form: .triangle).fill(Palette.signRed).rotationEffect(.degrees(180))
                SignFormShape(form: .triangle).fill(.white).rotationEffect(.degrees(180)).scaleEffect(0.62).offset(y: -s * 0.07)
            }
        case "206":
            ZStack {
                SignFormShape(form: .octagon).fill(.white)
                SignFormShape(form: .octagon).fill(Palette.signRed).scaleEffect(0.92)
                Text("STOP").font(.system(size: s * 0.27, weight: .heavy)).foregroundStyle(.white)
            }
        case "301", "101":
            warning { inner(base) }
        case "201":
            ZStack {
                ForEach([45.0, -45.0], id: \.self) { a in
                    Rectangle().fill(Palette.signRed).frame(width: s * 0.98, height: s * 0.16)
                        .overlay(Rectangle().fill(.white).frame(width: s * 0.94, height: s * 0.09))
                        .rotationEffect(.degrees(a))
                }
            }
        case "306":
            ZStack {
                SignFormShape(form: .diamond).fill(.white)
                SignFormShape(form: .diamond).fill(Palette.signYellow).scaleEffect(0.62)
                SignFormShape(form: .diamond).stroke(Color.black.opacity(0.6), lineWidth: 1)
            }
        case "215":
            ZStack {
                Circle().fill(Palette.signBlue)
                ForEach(0..<3) { i in
                    Image(systemName: "arrow.turn.right.up").font(.system(size: s * 0.22, weight: .bold)).foregroundStyle(.white)
                        .offset(y: -s * 0.24).rotationEffect(.degrees(Double(i) * 120))
                }
            }
        case "720":
            ZStack {
                Rectangle().fill(.black).frame(width: s * 0.8, height: s * 0.55)
                Image(systemName: "arrow.right").font(.system(size: s * 0.36, weight: .heavy)).foregroundStyle(Palette.ok)
            }
        case "274":
            prohibition { Text(number.split(separator: "-").dropFirst().first.map(String.init) ?? "30")
                .font(.system(size: s * 0.36, weight: .heavy)).foregroundStyle(.black) }
        case "250":
            prohibition { EmptyView() }
        case "267":
            ZStack {
                Circle().fill(Palette.signRed)
                Rectangle().fill(.white).frame(width: s * 0.66, height: s * 0.17)
            }
        case "283", "286":
            ZStack {
                Circle().fill(Palette.signBlue)
                Circle().stroke(Palette.signRed, lineWidth: s * 0.1).padding(s * 0.05)
                Rectangle().fill(Palette.signRed).frame(width: s * 0.9, height: s * 0.1).rotationEffect(.degrees(45))
                if base == "283" {
                    Rectangle().fill(Palette.signRed).frame(width: s * 0.9, height: s * 0.1).rotationEffect(.degrees(-45))
                }
            }
            .clipShape(Circle())
        case "220":
            ZStack {
                Rectangle().fill(Palette.signBlue).frame(width: s, height: s * 0.4)
                Image(systemName: "arrow.right").font(.system(size: s * 0.28, weight: .heavy)).foregroundStyle(.white)
            }
        default:
            ZStack {
                RoundedRectangle(cornerRadius: Radius.small).stroke(Palette.line, lineWidth: 2)
                Text(number).font(AppFont.head(s * 0.2)).foregroundStyle(Palette.muted)
            }
        }
    }

    private func warning<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        ZStack {
            SignFormShape(form: .triangle).fill(Palette.signRed)
            SignFormShape(form: .triangle).fill(.white).scaleEffect(0.72).offset(y: size * 0.05)
            content().offset(y: size * 0.12)
        }
    }

    @ViewBuilder private func inner(_ n: String) -> some View {
        let s = size
        if n == "101" {
            Text("!").font(.system(size: s * 0.34, weight: .heavy)).foregroundStyle(.black)
        } else {
            ZStack {
                Rectangle().fill(.black).frame(width: s * 0.07, height: s * 0.34)
                Rectangle().fill(.black).frame(width: s * 0.26, height: s * 0.07).offset(y: -s * 0.04)
            }
        }
    }

    private func prohibition<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        ZStack {
            Circle().fill(Palette.signRed)
            Circle().fill(.white).scaleEffect(0.76)
            content()
        }
    }
}
