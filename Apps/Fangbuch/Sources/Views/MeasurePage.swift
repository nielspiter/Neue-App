import SwiftUI
import PhotoCore

/// Lineal zum Anfassen: Der Fisch wächst mit der Zahl. Das helle Band ist die geschätzte Spanne, die Linie am Fisch das Schonmaß der
/// Tabelle. Der runde Griff am Schwanzende verstellt die Länge in halben Zentimetern.
struct MeasureStage: View {
    let picture: FishPicture
    @Binding var value: Double
    var range: ClosedRange<Double>? = nil
    var minSize: Double = 0
    /// Höhe der Latte.
    var height: CGFloat = 280
    /// Beim Ziehen bleibt der Maßstab stehen, sonst liefe der Fisch dem Finger davon.
    @State private var heldTop: Double?

    private static let handle: CGFloat = 44
    private static let space = "measureStage"

    var body: some View {
        let top = heldTop ?? TapeMath.top(length: value, range: range, minSize: minSize)
        // Unabhängig von der Länge gleich hoch, damit beim Ziehen nichts springt.
        let tall = HangMath.height(most: height, ratio: picture.ratio, share: 1, widest: 210)
        HangingFish(picture: picture, info: value > 0 ? .measured(value) : .unknown, minSize: minSize, top: top, height: tall, guess: range)
            .overlay(alignment: .topTrailing) {
                grip
                    .highPriorityGesture(drag(tall: tall, top: top))
                    .padding(.trailing, FangStyle.gutter)
                    .offset(y: max(HangMath.zero + tall * CGFloat(TapeMath.position(value, max: top)) - Self.handle / 2, 4))
                    .accessibilityHidden(true)
            }
            // Der Griff ragt bei voller Länge unter die Latte.
            .padding(.bottom, 12)
            .coordinateSpace(.named(Self.space))
    }

    private var grip: some View {
        Image(systemName: "chevron.up.chevron.down")
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(FangStyle.onChartreuse)
            .frame(width: Self.handle, height: Self.handle)
            .background(Circle().fill(FangStyle.chartreuse))
            .contentShape(Circle())
    }

    private func drag(tall: CGFloat, top: Double) -> some Gesture {
        DragGesture(minimumDistance: 1, coordinateSpace: .named(Self.space))
            .onChanged { move in
                if heldTop == nil { heldTop = top }
                let new = TapeMath.value(at: Double((move.location.y - HangMath.zero) / tall), top: heldTop ?? top)
                guard new != value else { return }
                if TapeMath.crosses(from: value, to: new, minSize: minSize) {
                    Haptics.tap()
                } else if Int(new) != Int(value) {
                    Haptics.tick()
                }
                value = new
            }
            .onEnded { _ in withAnimation(.easeOut(duration: 0.2)) { heldTop = nil } }
    }
}

/// „Nachmessen“ als eigene Seite. Als gemessen gilt die Zahl erst, wenn jemand den Knopf „Selbst gemessen“ drückt.
struct MeasurePage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let picture: FishPicture
    let estimate: LengthInfo
    let start: Double
    let minSize: Double
    /// Zweiter Weg unter dem Knopf, z. B. „Als Schätzung speichern“.
    let secondTitle: String
    let onApply: (Double) -> Void
    let onSecond: () -> Void
    let onBack: () -> Void
    @State private var value: Double = 0

    private var range: ClosedRange<Double>? {
        estimate.span
    }

    var body: some View {
        VStack(spacing: 0) {
            FangHeader(title: T("measure.title"), symbol: "chevron.left", label: T("common.back"), action: onBack)
            FangActionPage {
                page
            } actions: {
                Button(value > 0 ? T("measure.apply", CatchInsights.cm(value).glued) : T("measure.apply.empty")) { onApply(value) }
                    .buttonStyle(FangPrimaryButtonStyle())
                    .disabled(value <= 0)
                Button(secondTitle, action: onSecond).buttonStyle(FangTextButtonStyle())
            } more: {
                // Bei großer Schrift steht die Anleitung unter den Knöpfen, damit Zahl und Knopf zusammenbleiben.
                if typeSize.isAccessibilitySize {
                    VStack(spacing: 0) { hints }
                        .foregroundStyle(FangStyle.ink)
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 24)
                }
            }
        }
        .background(FangStyle.paper.ignoresSafeArea())
        .onAppear { if value == 0 { value = start } }
    }

    private var page: some View {
        VStack(spacing: 0) {
            MeasureStage(picture: picture, value: $value, range: range, minSize: minSize,
                         height: typeSize.isAccessibilitySize ? 170 : 290)
                .padding(.top, 8)
            Group {
                let guess = LengthLabel(estimate)
                // Die Spanne „49–55 cm“ bricht am Strich nicht um.
                Text(guess.origin == .none ? T("result.length.noReference")
                    : guess.word + ": " + guess.text.replacingOccurrences(of: "–", with: "\u{2060}–\u{2060}"))
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .padding(.top, 8)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, FangStyle.gutter)
            LengthEntry(value: $value)
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 8)
            if !typeSize.isAccessibilitySize { hints }
        }
        .foregroundStyle(FangStyle.ink)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var hints: some View {
        Text(T("measure.how") + "\n" + T("measure.tap"))
            .font(FangStyle.font(15))
            .foregroundStyle(FangStyle.sub)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 20)
        Text(T("measure.counts"))
            .font(FangStyle.font(15))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 12)
            .padding(.horizontal, FangStyle.gutter)
    }
}
