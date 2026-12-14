import SwiftUI
import PhotoCore

// MARK: - Fahrgestellnummer-Streifen

/// 17 Stellen in Gruppen 3/3/2/1/1/1/6; entschlüsselte Felder (Modell, Modelljahr, Werk) im Akzent.
/// Leichter Stil (v2.2): kein Kastengitter, Hervorhebung nur über Schriftfarbe und feine Unterstreichung.
struct FinStrip: View {
    let vin: VIN
    var large = false
    var referenceYear: Int = Calendar(identifier: .gregorian).component(.year, from: Date())

    private var chars: [Character] { Array(vin.text.prefix(17)) }

    private func isHighlighted(_ position: Int) -> Bool {
        guard vin.isWellFormed else { return false }
        switch position {
        case 7, 8: return vin.modelName != nil
        case 10: return vin.modelYear(referenceYear: referenceYear) != nil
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
            if let year = vin.modelYear(referenceYear: referenceYear), let code = vin.char(10) {
                entry(String(code), T("vin.year.value", String(year)), accent: true)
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

// MARK: - Stationsstreifen

/// 12 Felder: fertig = Schwarz, aktuell = Zinnober, offen = Grau, übersprungen = Rahmen.
struct StationStrip: View {
    let inspection: Inspection
    let current: StationID?

    var body: some View {
        HStack(spacing: Lupe.light ? 4 : 3) {
            ForEach(StationID.allCases) { station in
                let record = inspection.record(station)
                if Lupe.light {
                    // v2.2: feine 3-pt-Linien statt Blöcke.
                    Capsule()
                        .fill(station == current ? Lupe.ac : (record.done ? Lupe.fg.opacity(0.55) : Lupe.line))
                        .frame(height: 3)
                } else {
                    Rectangle()
                        .fill(station == current ? Lupe.ac : (record.done ? Lupe.fg : Lupe.soft))
                        .overlay(Rectangle().strokeBorder(record.skipped && !record.done ? Lupe.fg : Color.clear, lineWidth: 1))
                        .frame(height: 8)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("walk.progress", inspection.doneCount))
    }
}

// MARK: - Zeitleiste der Besichtigung

struct InspectionTimeline: View {
    let car: Car
    @Environment(GarageStore.self) private var store

    var body: some View {
        HStack(alignment: .top, spacing: 4) {
            ForEach(Milestone.allCases, id: \.self) { milestone in
                let done = store.isDone(milestone, car: car)
                VStack(alignment: .leading, spacing: 4) {
                    Capsule().fill(done ? (Lupe.light ? Lupe.ac : Lupe.fg) : (Lupe.light ? Lupe.line : Lupe.soft)).frame(height: Lupe.light ? 2 : 6)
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

/// Balken 0 … Höchstwert mit der Spanne als Zinnober-Feld.
struct RangeBar: View {
    let low: Double
    let high: Double
    let maximum: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            GeometryReader { proxy in
                let w = proxy.size.width
                let m = max(maximum, high, 1)
                ZStack(alignment: .leading) {
                    Capsule().fill(Lupe.light ? Lupe.line : Lupe.soft)
                    Capsule().fill(Lupe.ac)
                        .frame(width: max(4, w * CGFloat((high - low) / m)))
                        .offset(x: w * CGFloat(low / m))
                }
            }
            .frame(height: Lupe.light ? 4 : 18)
            HStack {
                Text(Fmt.euro(0)).lupe(.monoSmall)
                Spacer()
                Text(Fmt.euro(max(maximum, high))).lupe(.monoSmall)
            }
            .foregroundStyle(Lupe.mute)
        }
        .accessibilityHidden(true)
    }
}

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
                    Text("\(mm)").lupe(.monoSmall).foregroundStyle(Lupe.mute)
                    if mm < 8 { Spacer() }
                }
            }
            HStack(alignment: .firstTextBaseline) {
                Text(T("report.tread.legal")).lupe(.note).foregroundStyle(Lupe.mute)
                Spacer(minLength: 8)
                Text(treadText).lupe(.noteStrong).foregroundStyle(Lupe.fg)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("report.tread") + ": " + treadText)
    }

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
            Text(T("report.km.usual", Fmt.int((usual.lowerBound / 1000).rounded()), Fmt.int((usual.upperBound / 1000).rounded())))
                .lupe(.monoSmall).foregroundStyle(Lupe.mute)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Zeile im Bericht: Kante links (Zinnober = auffällig, Grau = sonst), Titel, Euro, Sicherheit, Station, Begründung.
struct FindingRow: View {
    let finding: Finding

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            if Lupe.light {
                // v2.2: kleiner Punkt statt dickem Streifen; Warnfarbe nur bei echten Mängeln.
                Circle().fill(finding.isFlag ? Lupe.warn : Lupe.line).frame(width: 8, height: 8).padding(.top, 7)
            } else {
                Rectangle().fill(finding.isFlag ? Lupe.ac : Lupe.soft).frame(width: 5)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(finding.title).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 6)
                    if finding.discountHigh > 0 {
                        Text(Fmt.euroRange(finding.discountLow, finding.discountHigh)).lupe(.mono).foregroundStyle(Lupe.fg)
                    }
                }
                HStack(spacing: 8) {
                    ConfidenceBadge(finding.confidence, style: .dots)
                    Text(T("report.station", finding.station.number)).lupe(.note).foregroundStyle(Lupe.mute)
                    Text(T(finding.severity.titleKey)).lupe(.note).foregroundStyle(Lupe.mute)
                }
                if !finding.reason.isEmpty {
                    Text(finding.reason).lupe(.note).foregroundStyle(Lupe.fg)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Hilfen

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}

/// Zahl aus einem Eingabefeld („12.900“, „12 900 €“, „12900,50“).
enum NumberInput {
    static func parse(_ text: String) -> Double? {
        let digits = text.filter { $0.isNumber || $0 == "," || $0 == "." }
        guard !digits.isEmpty else { return nil }
        // Tausenderpunkte entfernen; ein Komma mit 1–2 Stellen dahinter gilt als Dezimalkomma.
        var cleaned = digits
        if let comma = cleaned.lastIndex(of: ","), cleaned.distance(from: comma, to: cleaned.endIndex) <= 3 {
            cleaned = cleaned.replacingOccurrences(of: ".", with: "")
            cleaned = cleaned.replacingOccurrences(of: ",", with: ".")
        } else {
            cleaned = cleaned.replacingOccurrences(of: ",", with: "").replacingOccurrences(of: ".", with: "")
        }
        return Double(cleaned)
    }
}
