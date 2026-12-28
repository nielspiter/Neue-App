import SwiftUI
import UIKit
import PhotoCore

/// Was zu einem Ziel über 135/85 zu sagen ist (`TargetRange.explanation`). Die Zahl bleibt, wie sie eingetragen wurde.
struct PracticeGoalNote: View {
    let target: TargetRange

    var body: some View {
        if let text = target.explanation {
            Text(text).font(Praxis.text(15, target.compared == nil ? .semibold : .regular, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("goal.practice")
        }
    }
}

/// Wo ein Ziel über 135/85 gewählt wird: der Hinweis und, nur bis 145/85, die Bestätigung, dass die Praxis es für zu Hause genannt hat.
/// Aus ist die Vorgabe; erst mit ihr wird verglichen.
struct PracticeGoalConfirm: View {
    let target: TargetRange
    @Binding var isConfirmed: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            PracticeGoalNote(target: target.confirmed(isConfirmed))
            if target.canConfirm {
                Toggle(isOn: $isConfirmed) {
                    Text(T("goal.home.confirm")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .tint(Praxis.action)
                .accessibilityIdentifier("goal.home.confirm")
            }
        }
    }
}

/// „Eine Messung war sehr hoch, deshalb nicht im Ziel.“
struct SingleHighNote: View {
    var body: some View {
        Text(T("goal.single")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("goal.single")
    }
}

/// Ein kurzer Satz statt des Vergleichs, wenn das Ziel für die Praxis gedacht ist. Sonst steht hier nichts.
struct PracticeReason: View {
    let person: Person

    var body: some View {
        if let reason = person.practiceReason {
            Text(reason).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("goal.reason")
        }
    }
}

/// Neutraler Hinweis bei sehr hohen Werten: was jetzt zu tun ist, keine Deutung.
/// Inhalt nach dem Patientenblatt der Nationalen VersorgungsLeitlinie Hypertonie (leitlinien.de).
struct VeryHighNotice: View {
    /// Die Messung, um die es geht („184/100“), wenn auf der Seite groß ein Mittel steht.
    var value: String?
    /// Nur auf „Heute“: Dort bleibt der Hinweis stehen, bis er hiermit geschlossen wird.
    var onClose: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            message
            if let onClose {
                Button(T("veryhigh.close"), action: onClose).buttonStyle(QuietButtonStyle())
                    .accessibilityIdentifier("veryhigh.close")
            }
        }
        .foregroundStyle(Praxis.ink)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Praxis.card, in: RoundedRectangle(cornerRadius: Praxis.radius))
        .overlay(RoundedRectangle(cornerRadius: Praxis.radius).strokeBorder(Praxis.ink, lineWidth: 1))
    }

    private var message: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(value.map { "\(T("veryhigh.title")): \($0)" } ?? T("veryhigh.title")).font(Praxis.text(17, .semibold))
            Text(T("veryhigh.text")).font(Praxis.text(17))
            Text(EmergencyCall.text()).font(Praxis.text(17, .semibold))
            if let place = EmergencyCall.place() { Text(place).font(Praxis.text(15, relativeTo: .footnote)) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Hinweis „misst nicht, ersetzt keinen Arzt“.
struct NotADoctorLine: View {
    var alignment: Alignment = .leading

    var body: some View {
        Text(T("disclaimer.short"))
            .font(Praxis.text(15, relativeTo: .footnote))
            .foregroundStyle(Praxis.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: alignment)
    }
}

/// Auswahlreihe mit Beschriftung: „Arm: links | rechts“. Noch einmal antippen nimmt die Angabe wieder weg.
/// Passt die Reihe nicht nebeneinander, stehen die Antworten untereinander.
struct ChoiceRow: View {
    let label: String
    let options: [ReadingTag]
    @Binding var tags: Set<ReadingTag>

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(Praxis.text(15, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 2) { ForEach(options) { cell($0, fills: true) } }
                VStack(spacing: 2) { ForEach(options) { cell($0, fills: false) } }
            }
            .padding(3)
            .background(Praxis.soft, in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private func cell(_ tag: ReadingTag, fills: Bool) -> some View {
        let on = tags.contains(tag)
        return Button { tags = ReadingTag.toggle(tag, in: tags) } label: {
            Text(tag.title)
                .font(Praxis.text(17, on ? .semibold : .regular))
                .foregroundStyle(on ? Praxis.ink : Praxis.mute)
                // In der Reihe darf kein Wort umbrechen, sonst zählt sie als „passt nicht“.
                .lineLimit(fills ? 1 : nil)
                .fixedSize(horizontal: fills, vertical: true)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(on ? Praxis.chosen : Color.clear, in: RoundedRectangle(cornerRadius: 11))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// Teilen-Fenster von iOS. Meldet, ob wirklich geteilt wurde (nicht nur geöffnet).
struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    let onDone: (Bool) -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        controller.completionWithItemsHandler = { _, completed, _, _ in onDone(completed) }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

/// Datei, die gerade geteilt oder angesehen wird.
struct SharedFile: Identifiable {
    let url: URL
    var id: URL { url }
}

/// „Richtig messen“: die Regeln der Deutschen Hochdruckliga und der ESC-Leitlinie 2024, mit Quellen. Allgemeine Auskunft,
/// kein Bezug auf die eigenen Werte.
struct MeasuringGuideView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer(minLength: 0)
                Button { dismiss() } label: { PillLabel(text: T("common.done")) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("guide.close")
            }
            .padding(.horizontal, Praxis.gutter)
            .padding(.vertical, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    PraxisTitle(text: T("guide.title"))
                    PostureGuide(width: min(UIScreen.main.bounds.width - 2 * Praxis.gutter, 353)).frame(maxWidth: .infinity)
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(1...6, id: \.self) { number in
                            HStack(alignment: .firstTextBaseline, spacing: 14) {
                                Text(verbatim: "\(number)").font(Praxis.text(20, .semibold, max: 34).monospacedDigit()).foregroundStyle(Praxis.ink)
                                    .accessibilityHidden(true)
                                Text(T("guide.\(number)")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .overlay(alignment: .bottom) { Rectangle().fill(Praxis.line).frame(height: 1) }
                        }
                    }
                    CuffPhoto()
                    Text(T("guide.threshold")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("guide.pregnancy")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(T("guide.sources")).font(Praxis.text(15, .semibold)).foregroundStyle(Praxis.mute)
                        source("Deutsche Hochdruckliga", "https://www.hochdruckliga.de")
                        source("ESC 2024", "https://doi.org/10.1093/eurheartj/ehae178")
                        source("leitlinien.de", "https://www.leitlinien.de/themen/hypertonie")
                        source("AWMF 015-018", "https://register.awmf.org/de/leitlinien/detail/015-018")
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        NotADoctorLine()
                        Text(T("guide.images")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.vertical, 8)
                .padding(.bottom, 24)
            }
        }
        .background(Praxis.paper.ignoresSafeArea())
    }

    private func source(_ title: String, _ address: String) -> some View {
        Button(title) { if let url = URL(string: address) { openURL(url) } }
            .buttonStyle(QuietButtonStyle())
    }
}
