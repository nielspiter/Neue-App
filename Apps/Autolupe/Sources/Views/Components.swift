import SwiftUI
import PhotoCore

// MARK: - Fahrgestellnummer-Streifen

/// 17 Stellen in Gruppen 3/3/2/1/1/1/6; entschlüsselte Felder (Modell, Modelljahr, Werk) im Akzent.
/// Leichter Stil (v2.2): kein Kastengitter, Hervorhebung nur über Schriftfarbe und feine Unterstreichung.
struct FinStrip: View {
    let vin: VIN
    var large = false
    var referenceYear: Int = Calendar(identifier: .gregorian).component(.year, from: Date())
    var registrationYear: Int?

    private var chars: [Character] { Array(vin.text.prefix(17)) }

    private func isHighlighted(_ position: Int) -> Bool {
        guard vin.isWellFormed else { return false }
        switch position {
        case 7, 8: return vin.modelName != nil
        case 10: return !vin.modelYears(referenceYear: referenceYear, registrationYear: registrationYear).isEmpty
        case 11: return vin.plantName != nil
        default: return false
        }
    }

    var body: some View {
        Group {
            if Lupe.light { lightStrip } else { boxStrip }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("a11y.vin", vin.text.map { String($0) }.joined(separator: " ")))
    }

    private var lightStrip: some View {
        HStack(spacing: 0) {
            ForEach(1...17, id: \.self) { position in
                let ch = position <= chars.count ? String(chars[position - 1]) : "·"
                let highlight = isHighlighted(position)
                let invalid = vin.invalidPositions.contains(position)
                VStack(spacing: 3) {
                    Text(ch)
                        .font(Lupe.font(large ? .mono : .monoSmall))
                        .fontWeight(highlight ? .semibold : .regular)
                        .foregroundStyle(invalid ? Lupe.warn : (highlight ? Lupe.ac : (position <= chars.count ? Lupe.fg : Lupe.mute)))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Capsule()
                        .fill(invalid ? Lupe.warn : (highlight ? Lupe.ac : Color.clear))
                        .frame(height: 2)
                }
                .frame(maxWidth: .infinity, minHeight: large ? 30 : 22)
                if [3, 6, 8, 9, 10, 11].contains(position) {
                    Spacer().frame(width: large ? 6 : 4)
                }
            }
        }
    }

    private var boxStrip: some View {
        HStack(spacing: 0) {
            ForEach(1...17, id: \.self) { position in
                let ch = position <= chars.count ? String(chars[position - 1]) : ""
                let highlight = isHighlighted(position)
                let invalid = vin.invalidPositions.contains(position)
                Text(ch)
                    .font(Lupe.font(large ? .mono : .monoSmall))
                    .foregroundStyle(highlight ? Lupe.onAc : (invalid ? Lupe.warn : Lupe.fg))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: .infinity, minHeight: large ? 34 : 26)
                    .background(highlight ? Lupe.ac : Lupe.card)
                    .overlay(Rectangle().strokeBorder(invalid ? Lupe.warn : Lupe.line, lineWidth: 1))
                if [3, 6, 8, 9, 10, 11].contains(position) {
                    Spacer().frame(width: large ? 5 : 3)
                }
            }
        }
    }
}

/// Legende unter dem Streifen: was jede Stelle bedeutet.
struct FinLegend: View {
    let vin: VIN
    var referenceYear: Int = Calendar(identifier: .gregorian).component(.year, from: Date())
    var registrationYear: Int?

    var body: some View {
        FlowLayout(spacing: 10) {
            if let m = vin.manufacturer {
                entry(vin.wmi, m.detail.isEmpty ? m.brand : "\(m.brand) \(m.detail)", accent: false)
            } else if vin.text.count >= 3 {
                entry(vin.wmi, T("vin.wmi.unknown"), accent: false)
            }
            if let code = vin.modelCode, let name = vin.modelName {
                entry(code, name, accent: true)
            }
            if let ninth = vin.char(9), vin.isWellFormed {
                entry(String(ninth), T("vin.check.short"), accent: false)
            }
            if let year = vin.modelYearText(referenceYear: referenceYear, registrationYear: registrationYear), let code = vin.char(10) {
                entry(String(code), T("vin.year.value", year), accent: true)
            }
            if let code = vin.plantCode {
                if let plant = vin.plantName {
                    entry(String(code), T("vin.plant.value", plant), accent: true)
                } else {
                    entry(String(code), T("vin.plant.code"), accent: false)
                }
            }
        }
    }

    private func entry(_ code: String, _ text: String, accent: Bool) -> some View {
        HStack(spacing: 4) {
            Text(code).font(Lupe.font(.noteStrong)).foregroundStyle(accent ? Lupe.ac : Lupe.fg)
            Text(text).lupe(.note).foregroundStyle(Lupe.fg)
        }
    }
}

// MARK: - Zeitleiste der Besichtigung

struct InspectionTimeline: View {
    let car: Car
    @Environment(GarageStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Fünf Spalten sind für sehr große Schrift zu schmal: dann eine Liste.
        if typeSize.isAccessibilitySize { list } else { columns }
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Milestone.allCases, id: \.self) { milestone in
                let done = store.isDone(milestone, car: car)
                HStack(spacing: 12) {
                    Capsule().fill(done ? Lupe.btn : Lupe.line).frame(width: 4, height: 32)
                    Text(T(milestone.titleKey)).lupe(.note).foregroundStyle(done ? Lupe.fg : Lupe.mute)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T(milestone.titleKey) + ", " + T(done ? "state.done" : "state.open"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var columns: some View {
        HStack(alignment: .top, spacing: 4) {
            ForEach(Milestone.allCases, id: \.self) { milestone in
                let done = store.isDone(milestone, car: car)
                VStack(alignment: .leading, spacing: 4) {
                    Capsule().fill(done ? Lupe.btn : Lupe.line).frame(height: 4)
                    Text(T(milestone.titleKey))
                        .lupe(.note)
                        .foregroundStyle(done ? Lupe.fg : Lupe.mute)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T(milestone.titleKey) + ", " + T(done ? "state.done" : "state.open"))
            }
        }
    }
}

// MARK: - Spanne, Reifen, Kilometer

/// Reifenprofil 0–8 mm: unter 1,6 mm verboten (schraffiert), Markierung vorn (und hinten, falls bekannt).
struct TreadScale: View {
    let front: Double?
    let rear: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { proxy in
                let w = proxy.size.width
                let unit = w / 8
                ZStack(alignment: .leading) {
                    if Lupe.light {
                        // v2.2: feine Skala, verbotene Zone zart in Warnfarbe, keine Schraffur.
                        Capsule().fill(Lupe.line).frame(height: 4)
                        Capsule().fill(Lupe.warn).frame(width: unit * Rules.legalTreadMm, height: 4)
                        Rectangle().fill(Lupe.warnSoft)
                            .frame(width: unit * (Rules.recommendedTreadMm - Rules.legalTreadMm), height: 4)
                            .offset(x: unit * Rules.legalTreadMm)
                    } else {
                        Rectangle().fill(Lupe.soft)
                        Rectangle().fill(Lupe.ac).frame(width: unit * Rules.legalTreadMm)
                        HatchShape().stroke(Lupe.ac, lineWidth: 2)
                            .frame(width: unit * (Rules.recommendedTreadMm - Rules.legalTreadMm))
                            .clipped()
                            .offset(x: unit * Rules.legalTreadMm)
                    }
                    if let front {
                        Rectangle().fill(Lupe.fg).frame(width: 3, height: 26).offset(x: unit * min(front, 8) - 1.5)
                    }
                    if let rear {
                        Rectangle().fill(Lupe.mute).frame(width: 2, height: 22).offset(x: unit * min(rear, 8) - 1)
                    }
                }
            }
            .frame(height: 22)
            HStack {
                ForEach([0, 2, 4, 6, 8], id: \.self) { mm in
                    Text("\(mm)").lupe(.monoSmall).foregroundStyle(Lupe.mute).lineLimit(1).fixedSize()
                    if mm < 8 { Spacer() }
                }
            }
            LupeStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(T("report.tread.legal")).lupe(.note).foregroundStyle(Lupe.mute)
                LupeSpacer()
                Text(treadText).lupe(.noteStrong).foregroundStyle(isIllegal ? Lupe.warn : Lupe.fg)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("report.tread") + ": " + treadText)
    }

    private var isIllegal: Bool { [front, rear].compactMap { $0 }.contains { $0 < Rules.legalTreadMm } }

    private var treadText: String {
        var parts: [String] = []
        if let front { parts.append(T("report.tread.front", Fmt.mm(front))) }
        if let rear { parts.append(T("report.tread.rear", Fmt.mm(rear))) }
        return parts.isEmpty ? T("report.tread.none") : parts.joined(separator: " · ")
    }
}

struct HatchShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        var x = rect.minX - rect.height
        while x < rect.maxX {
            p.move(to: CGPoint(x: x, y: rect.maxY))
            p.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
            x += 6
        }
        return p
    }
}

/// Kilometer passend zum Alter? Übliche Spanne als Band, der Stand als Strich.
struct MileageStrip: View {
    let km: Double
    let usual: ClosedRange<Double>

    private var maximum: Double { max(usual.upperBound * 1.4, km * 1.15, 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { proxy in
                let w = proxy.size.width
                ZStack(alignment: .leading) {
                    if Lupe.light {
                        Capsule().fill(Lupe.line).frame(height: 4)
                        Capsule().fill(Lupe.ink)
                            .frame(width: w * CGFloat((usual.upperBound - usual.lowerBound) / maximum), height: 8)
                            .offset(x: w * CGFloat(usual.lowerBound / maximum))
                        Capsule().fill(Lupe.fg).frame(width: 2, height: 22).offset(x: w * CGFloat(km / maximum) - 1)
                    } else {
                        Rectangle().fill(Lupe.card).overlay(Rectangle().strokeBorder(Lupe.line, lineWidth: 1))
                        Rectangle().fill(Lupe.soft)
                            .frame(width: w * CGFloat((usual.upperBound - usual.lowerBound) / maximum))
                            .offset(x: w * CGFloat(usual.lowerBound / maximum))
                        Rectangle().fill(Lupe.fg).frame(width: 3, height: 30).offset(x: w * CGFloat(km / maximum) - 1.5)
                    }
                }
            }
            .frame(height: 26)
            Text(T("report.km.usual", Fmt.distance(km: (usual.lowerBound / 1000).rounded() * 1000), Fmt.distance(km: (usual.upperBound / 1000).rounded() * 1000)))
                .lupe(.monoSmall).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Hilfen

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}

/// Zahl aus einem Eingabefeld („12.900“, „12 900 €“, „12900,50“, „12,900.50“).
enum NumberInput {
    static func parse(_ text: String) -> Double? {
        let digits = text.filter { $0.isNumber || $0 == "," || $0 == "." }
        guard !digits.isEmpty else { return nil }
        let plain = digits.filter(\.isNumber)
        // Das letzte Zeichen mit 1–2 Stellen dahinter trennt die Nachkommastellen, alle anderen sind Tausenderzeichen.
        guard let last = digits.lastIndex(where: { $0 == "," || $0 == "." }) else { return Double(plain) }
        let decimals = digits.distance(from: last, to: digits.endIndex) - 1
        guard decimals == 1 || decimals == 2 else { return Double(plain) }
        return Double(String(plain.dropLast(decimals)) + "." + String(plain.suffix(decimals)))
    }
}
