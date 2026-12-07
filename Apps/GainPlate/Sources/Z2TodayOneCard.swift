import SwiftUI
import PhotoCore

/// GP-0039 (D210, Nr. 6): Wisch-Karten auf Heute als EINE Karte mit aufklappbarem „Mehr Nährwerte“ (Vorschlag, erst Bildpaar).
/// Eigenes Test-Startargument `-todayOneCard YES` (Schlüssel `todayOneCard`), ab Werk AUS, und nur in Stufe 2. Ohne
/// Blindurteil wird es nicht eingeschaltet; Stufe 1 und Stufe 2 ohne das Argument bleiben beim Wischen.
enum Z2TodayOneCard {
    static let defaultsKey = "todayOneCard"
    /// Gemerkter Zustand (aufgeklappt), wird mit „Alles löschen“ entfernt.
    static let openKey = "ns.todayMoreOpen"

    /// Ein/Aus: nur wenn Stufe 2 aktiv ist UND das Startargument gesetzt ist.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        SurfaceStyle.current(defaults: defaults, fallback: fallback) == SurfaceStyle.stage2
            && defaults.bool(forKey: defaultsKey)
    }

    enum Section: Equatable { case first, micro, water }

    /// Welche Teile die Karte zeigt: zu nur der erste, auf zusätzlich die weiteren Nährwerte und (wenn erlaubt) Wasser.
    static func sections(showsWater: Bool, open: Bool) -> [Section] {
        guard open else { return [.first] }
        return showsWater ? [.first, .micro, .water] : [.first, .micro]
    }
}

struct Z2TodayOneCardLayout<First: View, Micro: View, Water: View>: View {
    let showsWater: Bool
    @ViewBuilder let first: () -> First
    @ViewBuilder let micro: () -> Micro
    @ViewBuilder let water: () -> Water
    @AppStorage(Z2TodayOneCard.openKey) private var open = false

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let parts = Z2TodayOneCard.sections(showsWater: showsWater, open: open)
        VStack(spacing: style.spacing.s) {
            first()
            Button {
                Z2Motion.change { open.toggle() }
            } label: {
                HStack {
                    Text(T(open ? "s2.today.less" : "s2.today.more"))
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    Image(systemName: open ? "chevron.up" : "chevron.down").accessibilityHidden(true)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundColor(style.primaryText.color)
            // DA-0027: der Knopf heißt schon „Mehr Nährwerte“ bzw. „Weniger zeigen“; ein gleichlautender Wert würde doppelt vorgelesen.
            if parts.contains(.micro) { micro() }
            if parts.contains(.water) { water() }
        }
    }
}
