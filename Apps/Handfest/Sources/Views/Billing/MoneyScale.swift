import SwiftUI

/// Eine gemeinsame Skala für das Geld auf der Übersicht: oben das Offene (sein überfälliger Teil unten darin), danach das
/// Eingegangene des Jahres. Reine Rechnung in Cent, getestet.
struct MoneyScale: Equatable {
    let open: Int
    /// Teil von `open`, nie mehr.
    let overdue: Int
    let paid: Int

    init(open: Int, overdue: Int, paid: Int) {
        self.open = max(open, 0)
        self.overdue = min(max(overdue, 0), max(open, 0))
        self.paid = max(paid, 0)
    }

    var total: Int { self.open + paid }

    /// Beträge an der Skala: 1, 2 oder 5 mal eine Zehnerstufe, höchstens fünf Zahlen, mindestens ganze Euro.
    var step: Int {
        var size = 100
        while true {
            for factor in [1, 2, 5] where total / (size * factor) <= 5 { return size * factor }
            size *= 10
        }
    }

    /// Die beschrifteten Stufen ohne Lücke: 1.000, 2.000, 3.000, 4.000.
    var marks: [Int] {
        guard total >= step else { return [] }
        return Array(stride(from: step, through: total, by: step))
    }

    /// Anteil der Skala, 0 bis 1.
    func share(_ cents: Int) -> CGFloat { total > 0 ? CGFloat(cents) / CGFloat(total) : 0 }

    /// Mindesthöhen der drei Felder: Name und Betrag stehen darin.
    static let openRoom: CGFloat = 112
    static let lateRoom: CGFloat = 68
    static let paidRoom: CGFloat = 84
    static let usual: CGFloat = 300
    static let highest: CGFloat = 400

    /// Höhe der Skala, bei der jedes Feld seinen Betrag fasst. `nil`: ein Teil ist zu klein dafür, dann liegt die Skala waagerecht.
    var height: CGFloat? {
        // Noch nichts eingegangen: Liegend steht auch „0,00 €“ da.
        guard open > 0, paid > 0 else { return nil }
        var needed: CGFloat = Self.usual
        let parts: [(cents: Int, room: CGFloat)] = [(open - overdue, Self.openRoom), (overdue, Self.lateRoom), (paid, Self.paidRoom)]
        for (index, part) in parts.enumerated() {
            // Alles überfällig: Dann bliebe über dem roten Feld kein Platz für „Noch offen“.
            if part.cents == 0 && index > 0 { continue }
            guard part.cents > 0 else { return nil }
            needed = max(needed, part.room / share(part.cents))
        }
        return needed <= Self.highest ? needed.rounded(.up) : nil
    }

    static func label(_ cents: Int) -> String {
        (Decimal(cents) / 100).formatted(.number.precision(.fractionLength(0)).locale(DocumentPDF.numberLocale)).plainSpaces
    }
}

/// Die Skala mit ihren Beträgen: stehend über die ganze Breite, wo jeder Teil Platz für seine Zahl hat; sonst und bei sehr großer
/// Schrift liegend unter dem großen Betrag. „Davon überfällig“ ist eingerückt, es steckt in „Noch offen“.
struct MoneyScaleView: View {
    let scale: MoneyScale
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Eine Farbe je Bedeutung, wie auf der Skala eines Auftrags, nur leiser.
    static let paidTint = Palette.lime.opacity(0.38)
    static let lateTint = Palette.alert.opacity(0.14)
    /// Platz für die Zahlen und Striche am rechten Rand.
    private static let ruler: CGFloat = 92

    var body: some View {
        if let height = scale.height, typeSize <= .xLarge {
            upright(height)
        } else {
            lying
        }
    }

    // MARK: Stehend

    private func upright(_ height: CGFloat) -> some View {
        let openHeight = height * scale.share(scale.open)
        let lateHeight = height * scale.share(scale.overdue)
        return VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                openAmount
                    .padding(.leading, 20)
                    .frame(height: openHeight - lateHeight, alignment: .leading)
                if scale.overdue > 0 { lateField(lateHeight) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.band)
            paidAmount
                .padding(.leading, 20)
                .padding(.trailing, Self.ruler)
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: height - openHeight)
                .background(Self.paidTint)
                .overlay(alignment: .top) { Rectangle().fill(Palette.ink).frame(height: 1.5) }
        }
        .frame(height: height)
        .overlay(alignment: .trailing) { uprightTicks.frame(width: Self.ruler) }
    }

    private var openAmount: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("overview.open")).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
            BigAmount(text: scale.open.euro)
        }
        .padding(.trailing, Self.ruler - 8)
        .accessibilityElement(children: .combine)
    }

    private func lateField(_ height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("overview.overdue")).font(.app(.subheadline)).foregroundStyle(Palette.ink)
            amount(scale.overdue, size: 26, color: Palette.alert)
        }
        .padding(.leading, 16)
        .padding(.trailing, Self.ruler)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: height)
        .background(Self.lateTint)
        .overlay(alignment: .leading) { Rectangle().fill(Palette.alert).frame(width: 4) }
        // Eingerückt: ein Teil von „Noch offen“, kein dritter Betrag.
        .padding(.leading, 36)
        .accessibilityElement(children: .combine)
    }

    private var paidAmount: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("overview.paidYear")).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
            Text(T("overview.byPayday")).font(.app(.subheadline)).foregroundStyle(Palette.ink)
            amount(scale.paid, size: 30, color: Palette.ink)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .accessibilityElement(children: .combine)
    }

    private func amount(_ cents: Int, size: CGFloat, color: Color) -> some View {
        Text(cents.euro)
            .font(.appSize(size, .medium, relativeTo: .title))
            .monospacedDigit()
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }

    /// Zehn Striche je Stufe, der fünfte länger, an jeder Stufe ihre Zahl.
    private var uprightTicks: some View {
        Canvas { context, size in
            for (index, share) in tickShares.enumerated() where index > 0 {
                let y = size.height * share
                let length: CGFloat = index % 10 == 0 ? 28 : (index % 5 == 0 ? 20 : 11)
                let line = CGRect(x: size.width - length, y: y - 0.5, width: length, height: index % 10 == 0 ? 1.5 : 1)
                context.fill(Path(line), with: .color(index % 10 == 0 ? Palette.ink : Palette.bandTick))
            }
            for mark in scale.marks {
                let text = Text(MoneyScale.label(mark)).font(.appFixed(14, .medium)).foregroundColor(Palette.ink)
                let y = min(max(size.height * scale.share(mark), 9), size.height - 9)
                context.draw(text, at: CGPoint(x: size.width - 34, y: y), anchor: .trailing)
            }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    /// Alle Teilstriche von null bis zum Ende.
    private var tickShares: [CGFloat] {
        let small = max(scale.step / 10, 1)
        return stride(from: 0, through: scale.total, by: small).map { scale.share($0) }
    }

    // MARK: Liegend

    private var lying: some View {
        VStack(alignment: .leading, spacing: 0) {
            BigAmount(text: scale.open.euro)
            Text(T("overview.open")).font(.app(.body)).foregroundStyle(Palette.muted)
            if scale.total > 0 {
                lyingScale.padding(.top, 14)
            }
            if scale.overdue > 0 {
                row(T("overview.overdue"), scale.overdue.euro, color: Palette.alert)
                    .padding(.leading, 12)
                    .overlay(alignment: .leading) { Rectangle().fill(Palette.alert).frame(width: 4) }
                    .padding(.leading, 16)
                    .padding(.top, 12)
            }
            Hairline().padding(.top, 14)
            SideBySide {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("overview.paidYear")).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
                    Text(T("overview.byPayday")).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
            } trailing: {
                amount(scale.paid, size: 28, color: Palette.ink).layoutPriority(1)
            }
            .padding(.top, 12)
            .accessibilityElement(children: .combine)
        }
        .padding(.horizontal, 20)
    }

    private func row(_ title: String, _ value: String, color: Color) -> some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(title).fixedSize(horizontal: false, vertical: true)
        } trailing: {
            Text(value).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6).layoutPriority(1)
        }
        .font(.app(.body, .medium))
        .foregroundStyle(color)
        .accessibilityElement(children: .combine)
    }

    private var lyingScale: some View {
        Canvas { context, size in
            let bar: CGFloat = 28
            let late = scale.open - scale.overdue
            let fields: [(from: Int, to: Int, color: Color)] = [
                (0, scale.open, Palette.term),
                (late, scale.open, Palette.canvas),
                (late, scale.open, Palette.alert.opacity(0.45)),
                (scale.open, scale.total, Palette.lime)
            ]
            for field in fields {
                let x = size.width * scale.share(field.from)
                let box = CGRect(x: x, y: 0, width: size.width * scale.share(field.to) - x, height: bar)
                context.fill(Path(box), with: .color(field.color))
            }
            for (index, share) in tickShares.enumerated() where index > 0 {
                let length: CGFloat = index % 10 == 0 ? bar : (index % 5 == 0 ? 14 : 8)
                let line = CGRect(x: min(size.width * share, size.width - 1), y: 0, width: 1, height: length)
                let ink = share <= scale.share(scale.open) ? Palette.ink : Palette.onLime
                context.fill(Path(line), with: .color(ink.opacity(index % 10 == 0 ? 0.8 : 0.4)))
            }
            for mark in scale.marks {
                let text = context.resolve(Text(MoneyScale.label(mark)).font(.appFixed(13, .medium)).foregroundColor(Palette.muted))
                let half = text.measure(in: size).width / 2
                let x = min(max(size.width * scale.share(mark), half), size.width - half)
                context.draw(text, at: CGPoint(x: x, y: bar + 12))
            }
        }
        .frame(height: 46)
        .accessibilityHidden(true)
    }
}
