import SwiftUI
import PhotoCore

// Neue Gestaltung des Eingangs (`LookVariant.bold`): die offene Fahrt als Frage („13 km Arbeitsweg?“), darunter die Straße
// (`StrassenBild`), die Antworten als Knöpfe und die Frist. Zusammengesetzt in `InboxView`.

/// Worte der Frage.
enum FrageText {
    /// „Fahrt 1 von 3, heute 08:31 bis 08:50“; gibt es nur eine, „Heute, 08:31 bis 08:50“.
    static func which(_ trip: Trip, number: Int, of count: Int) -> String {
        guard count > 1 else { return TripText.when(trip) }
        let today: String = T("day.today.inside")
        let when: String = TripText.when(trip.localStart, trip.localEnd, inside: true)
        var short: String = when
        if WegClock.isToday(trip.localStart), when.hasPrefix(today + ", ") {
            short = today + " " + String(when.dropFirst(today.count + 2))
        }
        return T("inbox.trip.of", number, count, short)
    }

    /// „13 km Arbeitsweg?“; ohne Vorschlag „Wofür war die Fahrt?“. Das Ziel steht auf der Straße und darunter: In der Frage brauchte
    /// es in den acht Sprachen Artikel und Beugung.
    static func ask(_ trip: Trip, purpose: Purpose?) -> String {
        guard let purpose else { return T("classify.ask") }
        guard trip.distance > 0 else { return T("inbox.ask", T(purpose.titleKey)) }
        return T("inbox.ask.\(purpose.rawValue)", trip.distance.kmShort)
    }

    /// „Ja, Arbeitsweg“.
    static func yes(_ purpose: Purpose) -> String { T("inbox.yes.\(purpose.rawValue)") }
}

/// Platz auf der ersten Seite des Eingangs.
enum FrageMass {
    /// Abstand vor jedem Block: Was vom Block `movable` an nicht mehr ganz zu sehen wäre, beginnt erst unter dem ersten Blick.
    static func spaces(_ heights: [CGFloat], movable: Int, viewport: CGFloat) -> [CGFloat] {
        var result: [CGFloat] = []
        var y: CGFloat = 0
        for (index, height) in heights.enumerated() {
            var space: CGFloat = 0
            let isCut: Bool = y > 0 && y < viewport && y + height > viewport + 0.5
            if index >= movable && isCut && height > 0 && height <= viewport { space = viewport - y }
            result.append(space)
            y += space + height
        }
        return result
    }

    /// Höhe der Straße: auf dem iPhone SE etwas flacher, wenn darüber noch das Fahrzeug steht.
    static func roadHeight(screen: CGFloat, hasHead: Bool) -> CGFloat {
        let full: CGFloat = Strasse.openHeight(screen: screen)
        return hasHead && screen < 700 ? full - 24 : full
    }
}

/// Eine Zeile Text: Passt sie nicht, wird sie etwas kleiner; erst danach bricht sie um. Abgeschnitten wird nie.
struct FitLine: View {
    let text: String
    let large: Font
    let middle: Font
    let small: Font

    var body: some View {
        ViewThatFits(in: .horizontal) {
            Text(text).font(large).lineLimit(1).fixedSize()
            Text(text).font(middle).lineLimit(1).fixedSize()
            Text(text).font(small).lineLimit(1).fixedSize()
            Text(text).font(small)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Kopf: klein, welche Fahrt, groß die Frage.
struct FrageKopf: View {
    let which: String
    let question: String

    private func strong(_ size: CGFloat) -> Font { Font.custom("SofiaSans-SemiBold", size: size, relativeTo: .largeTitle) }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            FitLine(text: which, large: W.font(.note), middle: W.font(.small), small: W.font(.small))
                .foregroundStyle(W.mute)
            FitLine(text: question, large: strong(34), middle: strong(30), small: strong(26))
                .foregroundStyle(W.fg)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(question)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Die anderen Antworten: gleich große Knöpfe nebeneinander; passt ein Wort nicht, untereinander.
struct AntwortKnoepfe: View {
    let purposes: [Purpose]
    let answer: (Purpose) -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            EqualRow { buttons }
            VStack(spacing: 8) { buttons }
        }
        .frame(maxWidth: .infinity)
    }

    private var buttons: some View {
        ForEach(purposes) { purpose in
            Button(T(purpose.titleKey)) { answer(purpose) }
                .buttonStyle(AntwortKnopfStyle())
                // Geschäftlich fragt zuerst nach Anlass und Partner, die anderen tragen gleich ein.
                .accessibilityHint(purpose == .business ? "" : TripText.book(purpose))
        }
    }
}

struct AntwortKnopfStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let shape = Capsule(style: .continuous)
        return configuration.label
            .font(.custom("SofiaSans-SemiBold", size: 17, relativeTo: .body))
            .foregroundStyle(W.fg)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(W.soft, in: shape)
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(shape)
    }
}

/// Die nächste Frist. Endet sie heute oder morgen oder ist sie vorbei, steht sie mit Warnzeichen und in Warnfarbe da, eine ferne ruhig.
struct FristZeile: View {
    let text: String
    let isPressing: Bool

    private var ink: Color { isPressing ? WegHex(0x7A5200, 0xFFD260).color : W.mute }

    private func strong(_ size: CGFloat) -> Font {
        Font.custom(isPressing ? "SofiaSans-SemiBold" : "SofiaSans-Regular", size: size, relativeTo: .callout)
    }

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: isPressing ? "exclamationmark.triangle.fill" : "clock")
                .font(.system(.subheadline, weight: .semibold))
                .accessibilityHidden(true)
            FitLine(text: text, large: strong(16), middle: strong(15), small: strong(14))
            Image(systemName: "chevron.right")
                .font(.system(.footnote, weight: .semibold))
                .accessibilityHidden(true)
        }
        .foregroundStyle(ink)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Lücke, die auf der Straße angetippt wurde.
struct LueckenInfo: Identifiable {
    let gap: OdometerGap

    var id: String { "\(gap.fromKm)-\(gap.toKm)" }
}

/// Erklärt „13 km fehlen“: welche Stände, welche Tage, und der Weg, die Lücke zu schließen.
struct LueckenBlatt: View {
    let gap: OdometerGap
    let onClose: () -> Void
    @Environment(\.dismiss) private var dismiss

    private var days: String {
        let from: Date = Trip.local(Date(timeIntervalSince1970: gap.fromTime), zone: gap.zone)
        return T("gap.between", from.dayMonthName, gap.localEnd.dayMonthName)
    }

    /// Stehen Kilometer schon in Fahrten ohne Stand oder kann es ein Messfehler sein, sagt das Blatt genau das.
    private var reason: String {
        let isPlain: Bool = gap.tripIDs.isEmpty && !gap.mayBeMeasuring
        return isPlain ? T("gap.explain.none") : ReportBuilder.gapText(gap)
    }

    var body: some View {
        WegPage(T(gap.mayBeMeasuring ? "gap.maybe.title" : "gap.title", gap.km.kmShort), note: days, onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("gap.explain", gap.fromKm.odo, gap.toKm.odo)).weg(.body)
                Text(reason).weg(.body)
            }
            .foregroundStyle(W.fg)
            .fixedSize(horizontal: false, vertical: true)
            .wegMargin()
            .padding(.top, 20)
        } foot: {
            Button(Sheet.closingTitle(gap)) {
                onClose()
                dismiss()
            }
            .buttonStyle(WegButtonStyle())
        }
    }
}
