import SwiftUI
import PhotoCore

/// Lineal zum Anfassen: Der Fisch wächst mit der Zahl. Die Tönung ist die geschätzte Spanne, der rote Strich das Schonmaß der Tabelle.
/// Waagerechtes Ziehen verstellt die Länge in halben Zentimetern.
struct MeasureStage: View {
    let picture: FishPicture
    @Binding var value: Double
    var range: ClosedRange<Double>? = nil
    var minSize: Double = 0
    /// Petrol-Strich, der bei der Länge durch den Fisch läuft.
    var showsLength = true
    var minHeight: CGFloat = 220
    /// Beim Ziehen bleibt der Maßstab stehen, sonst liefe der Fisch dem Finger davon.
    @State private var heldTop: Double?

    var body: some View {
        let top = heldTop ?? TapeMath.top(length: value, range: range, minSize: minSize)
        FishAtTape(picture: picture, length: value, minSize: minSize, top: top)
            .frame(minHeight: minHeight, alignment: .top)
            // Hintergrund und Auflage bekommen genau die Größe des Fischs am Lineal.
            .background { GeometryReader { geo in band(geo.size, top: top) } }
            .overlay { GeometryReader { geo in lines(geo.size, top: top) }.allowsHitTesting(false) }
        .overlay {
            GeometryReader { geo in
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(drag(width: geo.size.width, top: top))
            }
            .accessibilityHidden(true)
        }
    }

    private func x(_ cm: Double, _ size: CGSize, _ top: Double) -> CGFloat {
        FangStyle.gutter + (size.width - FangStyle.gutter * 2) * CGFloat(TapeMath.position(cm, max: top))
    }

    @ViewBuilder private func band(_ size: CGSize, top: Double) -> some View {
        if let range, range.upperBound > range.lowerBound {
            let left = x(range.lowerBound, size, top)
            Rectangle().fill(FangStyle.petrolSoft)
                .frame(width: x(range.upperBound, size, top) - left, height: max(size.height - MeasureTape.height, 0))
                .offset(x: left, y: MeasureTape.height)
        }
    }

    @ViewBuilder private func lines(_ size: CGSize, top: Double) -> some View {
        if minSize > 0 {
            Rectangle().fill(FangStyle.bad)
                .frame(width: 2, height: max(size.height - MeasureTape.height, 0))
                .offset(x: x(minSize, size, top) - 1, y: MeasureTape.height)
        }
        if showsLength, value > 0 {
            Rectangle().fill(FangStyle.petrol)
                .frame(width: 2, height: max(size.height - 24, 0))
                .offset(x: x(value, size, top) - 1, y: 24)
        }
    }

    private func drag(width: CGFloat, top: Double) -> some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { move in
                // Senkrechtes Wischen gehört dem Rollen der Seite.
                if heldTop == nil {
                    guard abs(move.translation.width) > abs(move.translation.height) else { return }
                    heldTop = top
                }
                let inner = max(width - FangStyle.gutter * 2, 1)
                let new = TapeMath.value(at: Double((move.location.x - FangStyle.gutter) / inner), top: heldTop ?? top)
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
        if case .estimated(let low, _, let high) = estimate { return low...high }
        return nil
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
                         minHeight: typeSize.isAccessibilitySize ? 0 : 190)
                .padding(.top, typeSize.isAccessibilitySize ? 8 : 24)
            Group {
                if let span = MeasureDraft.estimateText(estimate) {
                    Text(T("measure.fromPhoto")).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub).padding(.top, 20)
                    Text("≈ " + span).font(FangStyle.font(17, .semibold)).padding(.top, 2)
                } else {
                    Text(T("result.length.noReference")).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub).padding(.top, 20)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, FangStyle.gutter)
            LengthEntry(value: $value)
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 20)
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
