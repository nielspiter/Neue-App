import SwiftUI
import Charts
import PhotoCore

// Paket P5, Nr. 28 (Vorbild MacroFactor 94, 147): Diagramme mit Zeitachse verschieben und zoomen. Mit zwei Fingern
// auseinanderziehen oder mit „+“ und „−“ zoomen, dann seitlich verschieben; „Alles“ zeigt wieder den ganzen Zeitraum.
// Solange nicht gezoomt ist, verhält sich das Diagramm wie bisher (Werte antippen, `chartXSelection`).

/// Sichtbarer Ausschnitt eines Diagramms mit Zeitachse. Reine Rechnung, damit die Tests sie festhalten.
struct ChartZoom: Equatable {
    /// Kleinster Ausschnitt: eine Woche (darunter sagen Tageswerte nichts Neues).
    static let minLength: TimeInterval = 7 * 86_400
    /// Ein Tipp auf „+“ halbiert den Ausschnitt, „−“ verdoppelt ihn.
    static let step: Double = 2

    let start: Date
    let end: Date
    /// Sichtbare Länge in Sekunden, immer zwischen `minimum` und `total`.
    let visible: TimeInterval

    init(start: Date, end: Date, visible: TimeInterval? = nil) {
        let first: Date = min(start, end)
        let last: Date = max(start, end)
        self.start = first
        self.end = last
        let total: TimeInterval = last.timeIntervalSince(first)
        let lower: TimeInterval = min(Self.minLength, total)
        self.visible = min(max(visible ?? total, lower), total)
    }

    var total: TimeInterval { end.timeIntervalSince(start) }
    var minimum: TimeInterval { min(Self.minLength, total) }
    /// Zoomen lohnt erst, wenn der Zeitraum länger als zwei Wochen ist.
    var canZoom: Bool { total > Self.minLength * 2 }
    var isZoomed: Bool { visible < total - 1 }
    var canZoomIn: Bool { canZoom && visible > minimum + 1 }
    var canZoomOut: Bool { isZoomed }

    /// Neuer Ausschnitt: `factor` > 1 zoomt hinein (Fingerbewegung auseinander), < 1 hinaus.
    func zoomed(by factor: Double) -> ChartZoom {
        guard factor.isFinite, factor > 0 else { return self }
        return ChartZoom(start: start, end: end, visible: visible / factor)
    }

    /// Linker Rand des Ausschnitts, so begrenzt, dass er ganz im Zeitraum liegt.
    func clampedLeading(_ proposed: Date) -> Date {
        let latest: Date = end.addingTimeInterval(-visible)
        return min(max(proposed, start), max(latest, start))
    }

    /// Linker Rand, wenn der Ausschnitt um `center` herum liegen soll.
    func leading(centeredOn center: Date) -> Date {
        clampedLeading(center.addingTimeInterval(-visible / 2))
    }

    /// Standard: der neueste Teil (rechts).
    var newestLeading: Date { clampedLeading(end.addingTimeInterval(-visible)) }
}

extension View {
    /// Verschieben und Zoomen für ein Diagramm mit Zeitachse von `start` bis `end` (Nr. 28).
    func chartZoomPan(start: Date, end: Date) -> some View {
        modifier(ChartZoomPanModifier(start: start, end: end))
    }
}

struct ChartZoomPanModifier: ViewModifier {
    let start: Date
    let end: Date

    @State private var visible: TimeInterval?
    @State private var leading: Date = .distantPast
    @State private var pinchBase: TimeInterval?

    private var zoom: ChartZoom { ChartZoom(start: start, end: end, visible: visible) }

    func body(content: Content) -> some View {
        let z: ChartZoom = zoom
        VStack(alignment: .trailing, spacing: 4) {
            content
                .chartScrollableAxes(z.isZoomed ? .horizontal : [])
                .chartXVisibleDomain(length: z.visible)
                .chartScrollPosition(x: $leading)
                .simultaneousGesture(
                    MagnifyGesture()
                        .onChanged { value in
                            guard z.canZoom else { return }
                            let base: TimeInterval = pinchBase ?? zoom.visible
                            pinchBase = base
                            let center: Date = leading.addingTimeInterval(zoom.visible / 2)
                            let next: ChartZoom = ChartZoom(start: start, end: end, visible: base / Double(value.magnification))
                            visible = next.visible
                            leading = next.leading(centeredOn: center)
                        }
                        .onEnded { _ in pinchBase = nil }
                )
            if z.canZoom {
                HStack(spacing: 14) {
                    if z.isZoomed {
                        Button(T("p5.zoom.all")) { apply(ChartZoom(start: start, end: end)) }
                    }
                    Button { apply(zoom.zoomed(by: 1 / ChartZoom.step)) } label: {
                        Image(systemName: "minus.magnifyingglass")
                    }
                    .disabled(!z.canZoomOut)
                    .accessibilityLabel(T("p5.zoom.out"))
                    Button { apply(zoom.zoomed(by: ChartZoom.step)) } label: {
                        Image(systemName: "plus.magnifyingglass")
                    }
                    .disabled(!z.canZoomIn)
                    .accessibilityLabel(T("p5.zoom.in"))
                }
                .font(.footnote)
                .buttonStyle(.borderless)
                .frame(minHeight: 24)
            }
        }
        .onAppear { leading = zoom.newestLeading }
        .onChange(of: start) { _, _ in reset() }
        .onChange(of: end) { _, _ in reset() }
    }

    private func apply(_ next: ChartZoom) {
        let center: Date = leading.addingTimeInterval(zoom.visible / 2)
        withAnimation(.easeInOut(duration: 0.2)) {
            visible = next.isZoomed ? next.visible : nil
            leading = next.isZoomed ? next.leading(centeredOn: center) : next.start
        }
        Haptics.tap()
    }

    private func reset() {
        visible = nil
        leading = ChartZoom(start: start, end: end).newestLeading
    }
}
