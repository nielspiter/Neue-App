import SwiftUI
import PhotoCore

/// Reihenfolge der Zahlen am Rad: Die mittlere Reihe zeigt beim Öffnen die eingestellte Zahl, danach geht es in beide Richtungen
/// praktisch endlos weiter (nach 59 kommt 00).
struct WheelScale: Equatable {
    let count: Int
    let start: Int

    static let rounds = 120

    /// Ungerade, damit es eine Mitte gibt.
    var total: Int { count * Self.rounds + 1 }
    var middle: Int { total / 2 }

    func value(at row: Int) -> Int { (((row - middle + start) % count) + count) % count }

    /// Nächste Reihe mit diesem Wert, von `row` aus auf dem kürzeren Weg.
    func row(for value: Int, from row: Int) -> Int {
        let turn = (((value - self.value(at: row)) % count) + count) % count
        return row + (turn > count / 2 ? turn - count : turn)
    }
}

/// Eine Spalte des Rads: die gewählte Zahl groß, die Nachbarn klein und blass darüber und darunter.
struct DigitWheel: View {
    @Binding var value: Int
    let count: Int
    let label: String
    /// Für VoiceOver, z. B. „7:00“ statt „7“.
    let spoken: String
    let size: CGFloat
    let text: (Int) -> String

    init(count: Int, value: Binding<Int>, label: String, spoken: String, size: CGFloat, text: @escaping (Int) -> String) {
        _value = value
        self.count = count
        self.label = label
        self.spoken = spoken
        self.size = size
        self.text = text
    }

    static func pitch(size: CGFloat) -> CGFloat { (size * 0.74).rounded() }
    static func height(size: CGFloat) -> CGFloat { (size * 1.9).rounded() }

    var body: some View {
        WheelStrip(value: $value, count: count, size: size, text: text)
            .frame(width: size * 1.2, height: Self.height(size: size))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .accessibilityValue(spoken)
            .accessibilityAdjustableAction { direction in
                value = (value + (direction == .increment ? 1 : -1) + count) % count
            }
    }
}

/// Die rollende Spalte. In UIKit, weil dort die Rollposition selbst sagt, welche Zahl in der Mitte steht. `scrollPosition` von SwiftUI
/// ruhte eine Reihe daneben: Das Rad zeigte 6:59, gestellt war 7:00.
private struct WheelStrip: UIViewRepresentable {
    @Binding var value: Int
    let count: Int
    let size: CGFloat
    let text: (Int) -> String

    func makeUIView(context: Context) -> WheelScrollView {
        WheelScrollView(scale: WheelScale(count: count, start: value), size: size)
    }

    func updateUIView(_ view: WheelScrollView, context: Context) {
        view.text = text
        view.onChange = { value = $0 }
        view.show(value)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: WheelScrollView, context: Context) -> CGSize? {
        CGSize(width: size * 1.2, height: DigitWheel.height(size: size))
    }
}

final class WheelScrollView: UIScrollView, UIScrollViewDelegate {
    var text: (Int) -> String = { String($0) }
    var onChange: (Int) -> Void = { _ in }
    private let scale: WheelScale
    private let size: CGFloat
    private let pitch: CGFloat
    /// Die Reihe, die zuletzt in der Mitte stand.
    private var row: Int
    private var isPlaced = false
    /// Höhe, für die zuletzt gestellt wurde. Beim Öffnen kann kurz eine andere gelten; dann stünde die falsche Zahl in der Mitte.
    private var placedHeight: CGFloat = 0
    private let labels = (0..<5).map { _ in UILabel() }

    init(scale: WheelScale, size: CGFloat) {
        self.scale = scale
        self.size = size
        pitch = DigitWheel.pitch(size: size)
        row = scale.middle
        super.init(frame: .zero)
        delegate = self
        showsVerticalScrollIndicator = false
        contentInsetAdjustmentBehavior = .never
        decelerationRate = .fast
        scrollsToTop = false
        for label in labels {
            label.textAlignment = .right
            label.textColor = UIColor(Palette.ink)
            label.layer.anchorPoint = CGPoint(x: 0.755, y: 0.5)
            addSubview(label)
        }
    }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError("nur im Code") }

    /// Rollposition, bei der die Reihe genau in der Mitte steht.
    private func offset(of row: Int) -> CGFloat { (CGFloat(row) + 0.5) * pitch - bounds.height / 2 }
    private func row(at offset: CGFloat) -> Int {
        min(max(Int(((offset + bounds.height / 2) / pitch - 0.5).rounded()), 0), scale.total - 1)
    }

    /// Von außen geändert (AM/PM, VoiceOver): Das Rad folgt auf dem kürzeren Weg.
    func show(_ value: Int) {
        guard value != scale.value(at: row) else { return setNeedsLayout() }
        row = scale.row(for: value, from: row)
        guard isPlaced else { return }
        setContentOffset(CGPoint(x: 0, y: offset(of: row)), animated: false)
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.height > 0 else { return }
        if !isPlaced || bounds.height != placedHeight {
            placedHeight = bounds.height
            contentSize = CGSize(width: bounds.width, height: CGFloat(scale.total) * pitch)
            isPlaced = true
            contentOffset = CGPoint(x: 0, y: offset(of: row))
        }
        drawRows()
    }

    /// 1, wenn in dieser Reihe zwei Ziffern stehen, sonst 0.
    private func digits(_ row: Int) -> CGFloat { text(scale.value(at: row)).count > 1 ? 1 : 0 }

    private func drawRows() {
        let middle = contentOffset.y + bounds.height / 2
        let nearest = row(at: contentOffset.y)
        let small = 36 / size
        // Zweistellige Nachbarn ruhen mittig über und unter einer zweistelligen Zahl, einstellige über deren rechter Ziffer.
        let place = middle / pitch - 0.5
        let part = min(max(place - place.rounded(.down), 0), 1)
        let pair = digits(Int(place.rounded(.down))) * (1 - part) + digits(Int(place.rounded(.down)) + 1) * part
        for (index, label) in labels.enumerated() {
            let own = nearest + index - labels.count / 2
            label.isHidden = own < 0 || own >= scale.total
            guard !label.isHidden else { continue }
            let y = (CGFloat(own) + 0.5) * pitch
            let away = min(1, abs(y - middle) / pitch)
            let word = text(scale.value(at: own))
            if label.attributedText?.string != word {
                label.attributedText = NSAttributedString(string: word, attributes: [
                    .font: UIFont.monospacedDigitSystemFont(ofSize: size, weight: .light), .kern: -size * 0.035,
                    .foregroundColor: UIColor(Palette.ink),
                ])
            }
            label.transform = .identity
            label.bounds = CGRect(x: 0, y: 0, width: bounds.width, height: pitch)
            let isPair = word.count > 1
            let shift = 0.255 * pair
            label.layer.anchorPoint.x = isPair ? 0.755 - shift : 0.755
            label.center = CGPoint(x: bounds.width * (0.755 - shift * (isPair ? 1 : away)), y: y)
            let factor = 1 - away * (1 - small)
            label.transform = CGAffineTransform(scaleX: factor, y: factor)
            label.alpha = 1 - away * 0.4
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // Nur wenn das Rad für seine jetzige Höhe gestellt ist: Eine Größenänderung ist kein Drehen.
        guard isPlaced, bounds.height == placedHeight else { return }
        let next = row(at: contentOffset.y)
        guard next != row else { return }
        row = next
        Haptics.tick()
        onChange(scale.value(at: next))
    }

    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        targetContentOffset.pointee.y = offset(of: row(at: targetContentOffset.pointee.y))
    }
}

/// Uhrzeit-Rad: Stunde und Minute groß in der Mitte, bei 12-Stunden-Uhr daneben AM und PM.
struct TimeWheel: View {
    @Binding var hour: Int
    @Binding var minute: Int
    var available: CGFloat = UIScreen.main.bounds.width - 2 * Metrics.side

    static func usesTwelveHours(_ locale: Locale) -> Bool { locale.hourCycle == .oneToTwelve || locale.hourCycle == .zeroToEleven }

    /// Stunde, wie sie der Nutzer schreibt: „7“, bei 12 Stunden „12“ für Mitternacht und Mittag.
    static func hourText(_ hour: Int, twelve: Bool) -> String {
        twelve ? String((hour + 11) % 12 + 1) : String(hour)
    }

    var body: some View {
        let twelve = Self.usesTwelveHours(AppSprache.locale)
        let size = twelve ? min(88, (available - 56) / 3) : min(112, available / 3)
        HStack(spacing: 0) {
            DigitWheel(count: 24, value: $hour, label: T("wheel.hour"), spoken: SleepMath.clockLabel(minutesOfDay: hour * 60), size: size) { Self.hourText($0, twelve: twelve) }
            Text(":").font(.system(size: size, weight: .light)).foregroundStyle(Palette.ink)
                // Die Ziffern stehen rechts in ihrer Spalte: Der Doppelpunkt rückt in die Mitte der Lücke.
                .frame(width: size * 0.34)
                .offset(x: size * 0.045)
                .offset(y: -size * 0.06)
                .accessibilityHidden(true)
            DigitWheel(count: 60, value: $minute, label: T("wheel.minute"), spoken: String(minute), size: size) { String(format: "%02d", $0) }
            if twelve { halves.padding(.leading, 12) }
        }
        // Einstellige Stunden stehen rechts in ihrer Spalte: weiter nach links, damit „7:00“ wie „23:15“ in der Mitte ruht.
        .offset(x: twelve ? 0 : -size * (hour < 10 ? 0.33 : 0.03))
        .animation(.easeOut(duration: 0.2), value: hour < 10)
        .frame(maxWidth: .infinity)
        .environment(\.layoutDirection, .leftToRight)
    }

    private var halves: some View {
        var calendar = Calendar.current
        calendar.locale = AppSprache.locale
        let names = [calendar.amSymbol, calendar.pmSymbol]
        return VStack(spacing: 4) {
            ForEach(0..<2, id: \.self) { half in
                let on = hour / 12 == half
                Button { if !on { hour = (hour + 12) % 24 } } label: {
                    Text(names[half]).font(.system(size: 20, weight: on ? .semibold : .regular))
                        .foregroundStyle(on ? Palette.ink : Palette.muted)
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}
