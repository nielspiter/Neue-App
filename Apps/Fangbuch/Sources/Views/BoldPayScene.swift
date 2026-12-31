import SwiftUI
import PhotoCore

// Bild der Bezahlseite in der neuen Gestaltung (`LookVariant.bold`): ruhiger Himmel mit dem Titel, ein schmaler Streifen Ufer, die
// Wasserlinie als Maßband, darunter der Fisch mit Art, Herkunft und Länge.

/// Wie groß das Bild ist. Die Bezahlseite nimmt die erste Größe, mit der Preise, Bedingung und Knopf ganz auf den Bildschirm passen.
struct BoldPaySize: Equatable {
    /// Anteil der Breite, den das Maßband bis hinter den Fisch nimmt.
    let share: CGFloat
    let number: CGFloat
    let title: CGFloat
    /// Höhe des Uferstreifens unter dem Titel.
    let shore: CGFloat
    /// Worte rechts neben dem Fisch statt darunter.
    var isBeside = false

    static let full = BoldPaySize(share: 1, number: 64, title: 34, shore: 36)
    static let high = BoldPaySize(share: 0.92, number: 60, title: 34, shore: 32)
    static let wide = BoldPaySize(share: 0.84, number: 56, title: 34, shore: 28)
    static let middle = BoldPaySize(share: 0.76, number: 52, title: 32, shore: 24)
    static let low = BoldPaySize(share: 0.68, number: 48, title: 30, shore: 22)
    static let tight = BoldPaySize(share: 0.64, number: 44, title: 28, shore: 18)
    static let beside = BoldPaySize(share: 0.58, number: 44, title: 30, shore: 20, isBeside: true)
    static let small = BoldPaySize(share: 0.5, number: 40, title: 28, shore: 16, isBeside: true)
    static let least = BoldPaySize(share: 0.44, number: 34, title: 24, shore: 14, isBeside: true)
    /// Sehr große Schrift: kein Uferstreifen, die Worte haben die ganze Breite.
    static let large = BoldPaySize(share: 0.8, number: 56, title: 28, shore: 0)

    static let all: [BoldPaySize] = [.full, .high, .wide, .middle, .low, .tight, .beside, .small, .least, .large]
}

/// Maße unter der Wasserlinie. Reine Rechnung, getestet.
struct BoldPayLayout {
    /// Abstand zwischen Fisch und Worten daneben.
    static let gap: CGFloat = 12
    /// Punkte je Zentimeter.
    let scale: CGFloat
    let fish: CGFloat
    let band: ClosedRange<CGFloat>?
    /// Platz der Worte rechts neben dem Fisch.
    let besideRoom: CGFloat

    init(width: CGFloat, info: LengthInfo, size: BoldPaySize) {
        let best: Double = max(info.best ?? 0, 1)
        let end: Double = max(info.span?.upperBound ?? 0, best)
        // Das Band endet vor der letzten Zahl: Das Maßband läuft bis zum nächsten vollen Fünfer.
        let ruler: Double = max((end / 5).rounded(.up) * 5, 5)
        let free: CGFloat = max(width - BoldTodayMath.left * 2, 100)
        let points: CGFloat = free * size.share / CGFloat(ruler)
        scale = points
        fish = CGFloat(best) * points
        band = info.span.map { CGFloat($0.lowerBound) * points...CGFloat($0.upperBound) * points }
        besideRoom = width - BoldTodayMath.left - CGFloat(end) * points - Self.gap - FangStyle.gutter
    }
}

/// Himmel der Bezahlseite: heller und ruhiger als auf „Heute“, nachts dunkler, damit der Titel überall mindestens 7:1 hat.
enum BoldPaySky {
    static let top = FangStyle.dynamic(light: 0xCFDDF1, dark: 0x1E2733)
    static let low = FangStyle.dynamic(light: 0xE6EEF8, dark: 0x2C3644)
}

/// Grund hinter dem Titel. Das Ufer steht nur im Streifen darunter, nie hinter der Schrift.
struct BoldPayShore: View {
    @Environment(\.colorScheme) private var scheme
    let height: CGFloat

    var body: some View {
        let end: Color = height > 0 ? BoldPaySky.low : FangStyle.paper
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [BoldPaySky.top, end], startPoint: .top, endPoint: .bottom)
            if height > 0 { strip }
        }
        .accessibilityHidden(true)
    }

    private var strip: some View {
        Color.clear
            .frame(height: height)
            .overlay(alignment: .bottom) {
                Image("szene-ufer").resizable().interpolation(.high).scaledToFill()
                    .overlay(Color.black.opacity(scheme == .dark ? 0.5 : 0))
            }
            .clipped()
            .mask { LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .center) }
    }
}

/// Wasser der Bezahlseite: Hinter dem Maßband bleibt es gleichmäßig hell, darunter wird es gleich tief. So sind die dunklen Zahlen
/// und die weiße Schrift bei jeder Höhe gut lesbar.
private struct BoldPayWater: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let light: Double = scheme == .dark ? 0.08 : 0.12
        ZStack(alignment: .bottom) {
            BoldWater.deep
            VStack(spacing: 0) {
                BoldWater.surface.frame(height: BoldTodayMath.ruler)
                LinearGradient(colors: [BoldWater.surface, BoldWater.middle], startPoint: .top, endPoint: .bottom).frame(height: 14)
                LinearGradient(colors: [BoldWater.middle, BoldWater.deep], startPoint: .top, endPoint: .bottom)
            }
            Color.clear
                .overlay(alignment: .bottom) { Image("szene-grund").resizable().scaledToFill() }
                .clipped()
                .opacity(0.22)
                .mask { LinearGradient(colors: [.clear, .black], startPoint: .center, endPoint: .bottom) }
            Canvas { context, size in BoldWaterColumn.rays(&context, size, light) }
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Alles unter der Wasserlinie. Art und Herkunft („Beispiel, am Maßband geschätzt“) stehen zusammen über der großen Zahl.
struct BoldPayScene: View {
    let figure: FishFigure
    let info: LengthInfo
    let name: String
    let note: String
    let size: BoldPaySize

    var body: some View {
        let layout = BoldPayLayout(width: FangScreen.bounds.width, info: info, size: size)
        VStack(alignment: .leading, spacing: 0) {
            BoldRuler(scale: layout.scale, marks: [])
            Group {
                if size.isBeside {
                    HStack(alignment: .center, spacing: BoldPayLayout.gap) {
                        fish(layout)
                        words
                            // Unter dem hellen Streifen des Maßbands: Weiße Schrift braucht tiefes Wasser.
                            .padding(.top, 12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        fish(layout)
                        bracket(layout).padding(.top, 2)
                        words
                    }
                }
            }
            .padding(.leading, BoldTodayMath.left)
            .padding(.trailing, FangStyle.gutter)
            Spacer(minLength: 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .top) { BoldWaveLine().offset(y: -10) }
        .background { BoldPayWater() }
        .accessibilityElement(children: .combine)
    }

    private func fish(_ layout: BoldPayLayout) -> some View {
        BoldFish(figure: figure, length: layout.fish, band: layout.band, tint: 0.3)
    }

    /// Klammer unter dem hellen Band: So weit reicht die Schätzung.
    @ViewBuilder private func bracket(_ layout: BoldPayLayout) -> some View {
        if let band = layout.band {
            HStack(spacing: 0) {
                Rectangle().frame(width: 2, height: 9)
                Rectangle().frame(height: 2)
                Rectangle().frame(width: 2, height: 9)
            }
            .foregroundStyle(Color.white)
            .frame(width: max(band.upperBound - band.lowerBound, 4), height: 9)
            .padding(.leading, band.lowerBound)
            .accessibilityHidden(true)
        }
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 0) {
            if size.isBeside {
                stackedTitle
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        title.lineLimit(1)
                        origin.lineLimit(1)
                    }
                    stackedTitle
                }
            }
            BigNumber(number: LengthLabel(info).number, unit: T("table.cm"), size: size.number, tint: .white)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var stackedTitle: some View {
        VStack(alignment: .leading, spacing: 0) {
            title.wholeWords(name, lines: 1)
            origin.fixedSize(horizontal: false, vertical: true)
        }
    }

    private var title: some View {
        Text(name).font(FangStyle.font(size.isBeside ? 17 : 20, .semibold)).foregroundStyle(Color.white)
    }

    private var origin: some View {
        Text(note).font(FangStyle.font(size.isBeside ? 13 : 15, .medium)).foregroundStyle(Color.white)
    }
}
