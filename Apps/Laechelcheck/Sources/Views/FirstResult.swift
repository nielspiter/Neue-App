import SwiftUI
import PhotoCore

// Neue Gestaltung des Ergebnisses (`LookVariant.bold`): die erste Farbstufe erklärt sich selbst, und ein Foto, das nicht zählt, führt
// zum nächsten.

/// Wie es nach einem Foto weitergeht, das nicht zählt (getestet).
enum RetakePlan {
    /// Reihenfolge der drei Handgriffe (`first.1` bis `first.3`): Was gefehlt hat, steht vorn.
    static func steps(_ conditions: PhotoConditions, light: LightCheck.Result?) -> [Int] {
        // Zu hell: „Ans Fenster“ wäre der falsche Rat. Wohin man geht, steht schon unter dem Titel.
        if conditions.lighting == "too_bright" || (conditions.paper && light?.cast == .clipped) { return [2, 3] }
        let isLight: Bool = ["too_warm", "too_cool", "flash", "too_dark", "mixed"].contains(conditions.lighting)
        let isTinted: Bool = conditions.paper && (light?.cast == .warm || light?.cast == .cool)
        if isLight || isTinted { return [1, 2, 3] }
        if !conditions.fullView { return [3, 1, 2] }
        return conditions.paper ? [1, 2, 3] : [2, 1, 3]
    }

    /// Abends hilft ein neues Foto nicht: Dann steht die Erinnerung für morgen vorn.
    static func remindsFirst(hour: Int) -> Bool { !(9..<16).contains(hour) }

    /// `-shotHour 19`: Uhrzeit für Bildschirmfotos, nur im Entwicklungs-Bau.
    static func hour(_ now: Date = .now) -> Int {
        #if DEBUG
        if let set = UserDefaults.standard.string(forKey: "shotHour").flatMap(Int.init) { return set }
        #endif
        return Calendar.current.component(.hour, from: now)
    }
}

/// Die Handgriffe für das nächste Foto, nummeriert.
struct RetakeSteps: View {
    let steps: [Int]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: 12) {
                    Text(verbatim: "\(index + 1)")
                        .font(.subheadline.weight(.semibold)).foregroundStyle(Smile.accent)
                        .frame(width: 28, height: 28)
                        .background(Smile.tint, in: Circle())
                        .dynamicTypeSize(...DynamicTypeSize.xLarge)
                    Fact(title: T("first.\(step).title"), detail: T("first.\(step).detail"))
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

/// Fotos oben im neuen Ergebnis: das frühere schmal, darunter das neue groß. Auf dem iPhone SE niedriger.
struct ResultPhotos: View {
    @Environment(\.screenHeight) private var screenHeight
    let before: SmileCheck?
    let picture: SmilePicture?
    let label: String

    /// Höhe des früheren und des neuen Fotos.
    static func heights(screen: CGFloat, hasBefore: Bool) -> (before: CGFloat, new: CGFloat) {
        let isSmall: Bool = screen > 0 && screen < 600
        if hasBefore { return isSmall ? (56, 112) : (92, 200) }
        return (0, isSmall ? 140 : 220)
    }

    var body: some View {
        let size = Self.heights(screen: screenHeight, hasBefore: before != nil)
        VStack(spacing: 0) {
            if let before { CheckStrip(check: before, height: size.before) }
            SmileStrip(picture: picture, height: size.new, label: label)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("result.photo.a11y"))
        }
    }
}

/// Die Farbleiste groß: Die Spanne trägt ihren Namen, und an den Enden steht, was 1 und 16 bedeuten.
struct BigLadder: View {
    let range: ClosedRange<Int>
    var bar: CGFloat = 40
    /// Jede Stufe der Spanne trägt ihre Zahl im eigenen Feld (7, 8, 9), feine Striche trennen alle 16 Felder. „Stufe 7 bis 9“ darüber
    /// entfällt: Auf „Heute“ steht es schon im Titel.
    var isInside = false

    /// Obere Kante der Leiste: Platz für den Rahmen, sonst auch für den Text darüber.
    private var top: CGFloat { isInside ? 6 : 36 }
    private var edge: CGFloat { isInside ? 3 : 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                let cell: CGFloat = geo.size.width / CGFloat(ShadeScale.count)
                let left: CGFloat = CGFloat(range.lowerBound - 1) * cell
                let width: CGFloat = CGFloat(range.count) * cell
                let middle: CGFloat = left + width / 2
                ZStack(alignment: .topLeading) {
                    if !isInside {
                        Text(T("strip.a11y.range", range.lowerBound, range.upperBound))
                            .font(.body.weight(.semibold)).foregroundStyle(Smile.accent)
                            .lineLimit(1).minimumScaleFactor(0.7)
                            .frame(width: 180)
                            .offset(x: min(max(middle, 90), geo.size.width - 90) - 90)
                    }
                    HStack(spacing: 0) {
                        ForEach(1...ShadeScale.count, id: \.self) { stage in
                            Color.shade(stage).overlay(alignment: .trailing) {
                                // Nachbarstufen sind fast gleich hell: Erst der Strich zeigt, wo eine aufhört.
                                if isInside, stage < ShadeScale.count { Smile.paperInk.opacity(0.22).frame(width: 1) }
                            }
                        }
                    }
                    .frame(height: bar)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay { RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(Color.black.opacity(0.1), lineWidth: 1) }
                    .offset(y: top)
                    ZStack {
                        RoundedRectangle(cornerRadius: 9, style: .continuous).strokeBorder(Smile.page, lineWidth: 5)
                        RoundedRectangle(cornerRadius: 9, style: .continuous).strokeBorder(Smile.accent, lineWidth: 3)
                        if isInside { numbers(cell) }
                    }
                    // Etwas breiter als die Felder, damit der Rahmen keine Zahl berührt.
                    .frame(width: width + 2 * edge, height: bar + 12)
                    .offset(x: left - edge, y: top - 6)
                }
            }
            .frame(height: top + bar + 6)
            HStack {
                end(1, isInside ? T("ladder.lightest") : T("ladder.light"))
                Spacer()
                end(ShadeScale.count, isInside ? T("ladder.darkest") : T("ladder.dark"))
            }
        }
        // Feste Felder; die Spanne steht auch unter dem Titel.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("ladder.a11y", range.lowerBound, range.upperBound))
    }

    /// Die Zahl jeder Stufe der Spanne, mitten in ihrem Feld.
    private func numbers(_ cell: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(range), id: \.self) { stage in
                // Die Leiste ist hell und dunkel gleich gefärbt, also auch die Schrift darauf.
                Text(verbatim: "\(stage)").font(.system(size: Self.numberSize(cell), weight: .semibold)).foregroundStyle(Smile.paperInk)
                    .lineLimit(1).fixedSize()
                    .frame(width: cell)
            }
        }
    }

    /// So groß, dass auch „16“ neben dem Rahmen in sein Feld passt (getestet).
    static func numberSize(_ cell: CGFloat) -> CGFloat { min(max((cell * 0.7).rounded(.down), 10), 20) }

    private func end(_ stage: Int, _ word: String) -> some View {
        (Text(verbatim: "\(stage) ").fontWeight(.semibold) + Text(word)).font(.subheadline).foregroundStyle(Smile.ink)
    }
}

/// Vier Plätze bis zum Vergleich: der erste ist mit dem neuen Foto belegt.
struct SeriesSlots: View {
    let picture: SmilePicture?

    var body: some View {
        HStack(spacing: 2) {
            SmileStrip(picture: picture, height: 84)
            ForEach(2...ShadeTrend.photosForMeans, id: \.self) { number in
                Text(T("photo.number", number))
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Smile.mute)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .padding(.horizontal, 4)
                    .frame(maxWidth: .infinity, minHeight: 84)
                    .background(Smile.soft)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        // „Noch 3 Fotos (1 von 4)“ steht direkt darüber.
        .accessibilityHidden(true)
    }
}
