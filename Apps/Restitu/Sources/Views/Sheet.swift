import SwiftUI

/// Das Zeichen der App (wie im App-Symbol): eine Quittung, die als Pfeil zurückkommt.
struct ReturnMark: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width / 180, rect.height / 175)
        let left = rect.midX - 90 * s, top = rect.midY - 87.5 * s
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: left + (x - 60) * s, y: top + (y - 60) * s) }
        var path = Path()
        path.move(to: p(109, 78))
        path.addLine(to: p(157, 138))
        path.addLine(to: p(135, 138))
        path.addLine(to: p(135, 155))
        // Innerer Halbkreis (Radius 26) nach rechts.
        path.addCurve(to: p(161, 181), control1: p(135, 169.4), control2: p(146.6, 181))
        path.addCurve(to: p(187, 155), control1: p(175.4, 181), control2: p(187, 169.4))
        // Gezackte Kante der Quittung.
        path.addLine(to: p(187, 68))
        path.addLine(to: p(200, 80))
        path.addLine(to: p(212, 68))
        path.addLine(to: p(225, 80))
        path.addLine(to: p(238, 68))
        path.addLine(to: p(238, 155))
        // Äußerer Halbkreis (Radius 77) zurück nach links.
        path.addCurve(to: p(161, 232), control1: p(238, 197.5), control2: p(203.5, 232))
        path.addCurve(to: p(84, 155), control1: p(118.5, 232), control2: p(84, 197.5))
        path.addLine(to: p(84, 138))
        path.addLine(to: p(62, 138))
        path.closeSubpath()
        return path
    }
}

/// Der Stempel „Geld ist da“ mit Tag, leicht gedreht.
struct PaidStamp: View {
    let day: Date

    var body: some View {
        VStack(spacing: 1) {
            Text(T("deadlines.paid").uppercased(with: AppLang.locale)).font(Typo.fixed(15, .bold, max: 17)).tracking(0.6)
                .lineLimit(2).minimumScaleFactor(0.7)
            Text(day.longDay).font(Typo.fixed(11, .semibold, max: 13)).lineLimit(1).minimumScaleFactor(0.7)
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(Palette.paid)
        .padding(.horizontal, 10).padding(.vertical, 6)
        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Palette.paid, lineWidth: 2.5))
        .frame(maxWidth: 170, alignment: .trailing)
        .rotationEffect(.degrees(6))
        .accessibilityElement(children: .combine)
    }
}

/// Der Brief als Blatt: Absender, Empfänger, Ort und Datum rechts, Betreff fett, Text in Serifenschrift, Unterschrift.
struct LetterSheet: View {
    let parts: LetterBuilder.Parts
    /// Tag der Auszahlung: Das Blatt trägt dann den Stempel.
    var paidOn: Date?
    /// Kleiner und in fester Größe (Begrüßung, „Geld ist da“).
    var compact = false
    /// Für die Einblendung des Stempels.
    var stampShown = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 1) {
                ForEach(Array(parts.sender.enumerated()), id: \.offset) { _, line in Text(line) }
            }
            .font(font(14)).foregroundStyle(Palette.muted)
            // Der Stempel hat seinen eigenen Platz neben dem Empfänger und verdeckt nichts.
            HStack(alignment: .top, spacing: 12) {
                Text(parts.recipient).font(font(16)).foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                if let paidOn {
                    PaidStamp(day: paidOn)
                        .scaleEffect(stampShown ? 1 : 1.7)
                        .opacity(stampShown ? 1 : 0)
                }
            }
            .padding(.top, compact ? 12 : 18)
            Text(parts.placeAndDate).font(font(14)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.top, compact ? 12 : 18)
            Text(parts.subject).font(font(18, .bold)).foregroundStyle(Palette.ink)
                .padding(.top, compact ? 12 : 20)
            if !parts.reference.isEmpty {
                Text(parts.reference).font(font(14)).foregroundStyle(Palette.muted).padding(.top, 2)
            }
            ForEach(Array(parts.paragraphs.enumerated()), id: \.offset) { _, text in
                Text(text).font(font(17)).foregroundStyle(Palette.ink).lineSpacing(compact ? 2 : 5)
                    .padding(.top, compact ? 11 : 16)
            }
            if !parts.name.isEmpty {
                Text(parts.name).font(Typo.signature(compact ? 24 : 30, fixed: compact)).foregroundStyle(Palette.accent)
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .padding(.top, 10)
                    .accessibilityHidden(true)
                Text(parts.name).font(font(17)).foregroundStyle(Palette.ink).padding(.top, 2)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, compact ? 20 : 24)
        .padding(.vertical, compact ? 20 : 28)
        .paperSheet()
    }

    private func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        compact ? Typo.serifFixed(size * 0.86, weight) : Typo.serif(size, weight)
    }
}

extension View {
    /// Weißes Papier mit feiner Kante und weichem Schatten.
    func paperSheet() -> some View {
        background {
            RoundedRectangle(cornerRadius: 3, style: .continuous).fill(Palette.sheet)
                .shadow(color: Color(red: 0.04, green: 0.08, blue: 0.19).opacity(0.13), radius: 14, y: 8)
                .overlay(RoundedRectangle(cornerRadius: 3, style: .continuous).strokeBorder(Palette.sheetEdge.opacity(0.6), lineWidth: 0.5))
        }
    }
}

/// Der Brief schräg auf dem Schreibtisch, unten angeschnitten wie ein Foto davon. Reiner Schmuck mit Vorlesetext.
struct SheetOnDesk: View {
    let parts: LetterBuilder.Parts
    var paidOn: Date?
    var stampShown = true
    /// Kleine Zeile „Beispiel“, wenn es nicht der eigene Brief ist.
    var isSample = false

    var body: some View {
        Palette.desk
            .overlay(alignment: .top) {
                VStack(alignment: .leading, spacing: 10) {
                    if isSample {
                        Text(T("sample.note")).font(Typo.fixed(13, .medium, max: 17)).foregroundStyle(Palette.muted)
                    }
                    LetterSheet(parts: parts, paidOn: paidOn, compact: true, stampShown: stampShown)
                        .rotationEffect(.degrees(-1.6), anchor: .top)
                }
                .padding(.horizontal, 28)
                .padding(.top, isSample ? 14 : 28)
            }
            .clipped()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel((isSample ? T("sample.note") + ": " : "") + parts.subject)
    }
}

/// Der erfundene Beispielbrief für Begrüßung und leere Seiten: keine echte Fluggesellschaft, keine echten Daten.
enum SampleLetter {
    static func parts(now: Date = .now) -> LetterBuilder.Parts {
        let c = CaseFile(kind: .flight, counterparty: T("welcome.example.party"), reference: "XY 1172")
        c.origin = "FRA"; c.destination = "LIS"
        c.travel = Calendar.current.date(byAdding: .day, value: -40, to: now)
        c.disruptionRaw = Disruption.delay.rawValue; c.delayMinutes = 220
        c.amountLow = 400; c.amountHigh = 400; c.sourceKey = "src.eu261"
        c.passengerName = "Erika Mustermann"; c.address = "Musterweg 1, 60311 Frankfurt am Main"; c.bookingCode = "X7KQ2P"
        return LetterBuilder.parts(c, now: Calendar.current.date(byAdding: .day, value: -26, to: now) ?? now)
    }
}

/// Das Blatt im Kleinen, immer gleich breit: Entwurf gestrichelt, gesendet voll, bezahlt mit Stempel, Klage als Formular.
struct MiniSheet: View {
    enum Look: Equatable { case draft, sent, paid, rejected, form }

    let look: Look

    static func look(_ c: CaseFile) -> Look {
        switch c.stage {
        case .paid: return .paid
        case .rejected: return .rejected
        case .registered: return .form
        case .draft: return c.kind == .proceeding ? .form : .draft
        case .waitingFirst, .waitingSecond, .conciliation: return .sent
        }
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 3, style: .continuous).fill(Palette.sheet)
                .overlay(RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .strokeBorder(look == .draft ? Palette.muted : Palette.sheetEdge,
                                  style: StrokeStyle(lineWidth: 1, dash: look == .draft ? [3, 2] : [])))
            if look == .form { form } else { lines }
        }
        .frame(width: 40, height: 52)
        .overlay(alignment: .bottomTrailing) {
            if look == .paid || look == .rejected { mark.offset(x: 6, y: 3) }
        }
        .padding(.trailing, 4)
        .accessibilityHidden(true)
    }

    private var lines: some View {
        VStack(alignment: .leading, spacing: 4) {
            line(16)
            line(9).frame(maxWidth: .infinity, alignment: .trailing)
            Rectangle().fill(Palette.accent).frame(width: 22, height: 3)
            line(28)
            line(28)
            line(18)
        }
        .padding(6)
    }

    private func line(_ width: CGFloat) -> some View { Rectangle().fill(Palette.bandOpen).frame(width: width, height: 2) }

    private var form: some View {
        VStack(spacing: 3) {
            ForEach(0..<4, id: \.self) { i in
                Rectangle().strokeBorder(i == 0 ? Palette.accent : Palette.bandOpen, lineWidth: 1).frame(height: 7)
            }
        }
        .padding(6)
    }

    private var mark: some View {
        let color = look == .paid ? Palette.paid : Palette.muted
        return Image(systemName: look == .paid ? "checkmark" : "xmark")
            .font(.system(size: 10, weight: .bold)).foregroundStyle(color)
            .frame(width: 20, height: 20)
            .background(Palette.sheet, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).strokeBorder(color, lineWidth: 1.5))
            .rotationEffect(.degrees(-10))
    }
}
