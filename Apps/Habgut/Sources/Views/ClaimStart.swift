import SwiftUI
import PhotoCore

// Anfang der Schadensakte in der neuen Gestaltung (`LookVariant.bold`): erst die Ursache mit einem Tipp, dann das Dringende Schritt
// für Schritt. Sobald etwas markiert oder das Dringende erledigt ist, gilt die bisherige Seite (`ClaimView`).

extension ClaimDraft.Cause {
    var symbol: String {
        switch self {
        case .burglary: return "door.left.hand.open"
        case .water: return "drop"
        case .fire: return "flame"
        case .storm: return "wind"
        case .other: return "ellipsis"
        }
    }
}

extension ClaimDraft {
    /// Was nicht warten kann, bis die Sachen markiert sind.
    static let urgent: Set<Step> = [.limit, .police, .cards, .insurer]

    /// Der erste offene dringende Schritt und seine Nummer in der ganzen Liste; `nil` ohne Ursache oder wenn alles Dringende erledigt ist.
    var urgentStep: (step: Step, number: Int)? {
        guard cause != nil else { return nil }
        let all: [Step] = steps
        guard let index = all.firstIndex(where: { Self.urgent.contains($0) && !done.contains($0) }) else { return nil }
        return (step: all[index], number: index + 1)
    }
}

/// „Was ist passiert?“: fünf große Flächen, der Tag und was danach kommt.
struct ClaimStart: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var draft: ClaimDraft
    /// Sichtbare Höhe der Seite: Auf dem kleinen iPhone sind die Flächen flacher.
    let pageHeight: CGFloat
    let onClose: () -> Void

    private var big: Bool { typeSize.isAccessibilitySize }
    private var tileHeight: CGFloat { min(max((pageHeight - 440) / 2, 80), 132) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                PageTitle(T("claim.cause"))
                RoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
                    .accessibilityIdentifier("claim.close")
            }
            Text(T("claim.danger")).font(.body).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
            causes.padding(.top, 20)
            DatePicker(T("claim.date"), selection: $draft.date, in: ...Date.now, displayedComponents: .date)
                .font(.body).foregroundStyle(Tone.ink)
                .frame(minHeight: 52)
                .padding(.vertical, 6)
            Rule()
            PartTitle(T("claim.steps")).padding(.top, 18).padding(.bottom, 4)
            ForEach(1...3, id: \.self) { number in
                NumberedLine(number: number, text: Self.outlook(number))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    static func outlook(_ number: Int) -> String {
        switch number {
        case 1: return T("claim.start.1")
        case 2: return T("claim.start.2")
        default: return T("claim.start.3")
        }
    }

    @ViewBuilder private var causes: some View {
        if big {
            VStack(spacing: 10) {
                ForEach(ClaimDraft.Cause.allCases) { cause in row(cause) }
            }
        } else {
            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    tile(.burglary)
                    tile(.water)
                }
                HStack(spacing: 10) {
                    tile(.fire)
                    tile(.storm)
                }
                row(.other)
            }
        }
    }

    private func tile(_ cause: ClaimDraft.Cause) -> some View {
        Button { choose(cause) } label: {
            VStack(alignment: .leading, spacing: 0) {
                Image(systemName: cause.symbol).font(.system(size: 26)).foregroundStyle(Tone.line)
                    .frame(height: 32)
                    .accessibilityHidden(true)
                Spacer(minLength: 4)
                Text(cause.title).font(.body.weight(.semibold)).foregroundStyle(Tone.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: tileHeight)
            .modifier(ChoiceOutline())
        }
        .buttonStyle(PressDim())
        .accessibilityLabel(cause.title)
        .accessibilityIdentifier("claim.start.\(cause.rawValue)")
    }

    private func row(_ cause: ClaimDraft.Cause) -> some View {
        Button { choose(cause) } label: {
            HStack(spacing: 14) {
                Image(systemName: cause.symbol).font(.system(size: 22)).foregroundStyle(Tone.line)
                    .frame(width: 30)
                    .accessibilityHidden(true)
                Text(cause.title).font(.body.weight(.semibold)).foregroundStyle(Tone.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .modifier(ChoiceOutline())
        }
        .buttonStyle(PressDim())
        .accessibilityLabel(cause.title)
        .accessibilityIdentifier("claim.start.\(cause.rawValue)")
    }

    private func choose(_ cause: ClaimDraft.Cause) {
        Haptics.tick()
        draft.setCause(cause)
    }
}

/// Umrandete Fläche zum Antippen, wie bei der Auswahl der Räume.
private struct ChoiceOutline: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Tone.page, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Tone.edge, lineWidth: 1) }
            .contentShape(Rectangle())
    }
}

/// Nummer im Kreis und ein kurzer Satz.
struct NumberedLine: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            NumberMark(number: number, isOn: false).accessibilityHidden(true)
            Text(text).font(.callout).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 7)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(number). \(text)")
    }
}
