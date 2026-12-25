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
    let label: String
    /// Für VoiceOver, z. B. „7:00“ statt „7“.
    let spoken: String
    let size: CGFloat
    let text: (Int) -> String
    /// Bleibt, wie es beim Öffnen war: Sonst rückten die Zahlen bei jeder Drehung weiter.
    @State private var start: WheelScale
    @State private var row: Int?
    /// Zuletzt vom Rad selbst gemeldet: Nur andere Werte kommen von außen und drehen es.
    @State private var sent: Int

    init(count: Int, value: Binding<Int>, label: String, spoken: String, size: CGFloat, text: @escaping (Int) -> String) {
        let scale = WheelScale(count: count, start: value.wrappedValue)
        _value = value
        self.label = label
        self.spoken = spoken
        self.size = size
        self.text = text
        _start = State(initialValue: scale)
        _row = State(initialValue: scale.middle)
        _sent = State(initialValue: value.wrappedValue)
    }

    private var pitch: CGFloat { (size * 0.74).rounded() }
    private var width: CGFloat { size * 1.2 }
    static func height(size: CGFloat) -> CGFloat { (size * 1.9).rounded() }

    var body: some View {
        let size = self.size, pitch = self.pitch
        let height = Self.height(size: size)
        let small = 36 / size
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(spacing: 0) {
                ForEach(0..<start.total, id: \.self) { index in
                    Text(text(start.value(at: index)))
                        .font(.system(size: size, weight: .light)).monospacedDigit()
                        .tracking(-size * 0.035)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1).fixedSize()
                        .frame(width: width, height: pitch, alignment: .trailing)
                        .visualEffect { content, proxy in
                            let away = min(1, abs(proxy.frame(in: .named("rad")).midY - height / 2) / pitch)
                            return content
                                .scaleEffect(1 - away * (1 - small), anchor: UnitPoint(x: 0.755, y: 0.5))
                                .opacity(1 - Double(away) * 0.4)
                        }
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.vertical, (height - pitch) / 2, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $row, anchor: .center)
        .defaultScrollAnchor(.center)
        .frame(width: width, height: height)
        .coordinateSpace(.named("rad"))
        .onChange(of: row) { _, new in
            guard let new else { return }
            let next = start.value(at: new)
            guard next != sent else { return }
            sent = next
            value = next
            Haptics.tick()
        }
        // Von außen geändert (AM/PM, VoiceOver): Das Rad folgt.
        .onChange(of: value) { _, new in
            guard new != sent else { return }
            sent = new
            row = start.row(for: new, from: row ?? start.middle)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(spoken)
        .accessibilityAdjustableAction { direction in
            value = (value + (direction == .increment ? 1 : -1) + start.count) % start.count
        }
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
                .frame(width: size * 0.34)
                .offset(y: -size * 0.06)
                .accessibilityHidden(true)
            DigitWheel(count: 60, value: $minute, label: T("wheel.minute"), spoken: String(minute), size: size) { String(format: "%02d", $0) }
            if twelve { halves.padding(.leading, 12) }
        }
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
