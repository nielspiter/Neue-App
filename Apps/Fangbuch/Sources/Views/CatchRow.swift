import SwiftUI
import PhotoCore

/// Ein Fang als Zeile: das eigene Foto oder ohne Foto die Zeichnung der Art, Art, wann und wo, rechts die Länge. Geschätztes sagt das dazu.
struct CatchRow: View {
    let item: Catch
    /// Zweite Zeile, z. B. „Heute, 05:48“.
    let detail: String
    var minHeight: CGFloat = 70
    /// Der längste Fisch der Liste: Dann zeigt jede Zeile unten ihre Länge als Linie im selben Maßstab, der längste über die ganze Breite.
    /// `nil` = nur die Trennlinie.
    var longest: Double? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let label = item.lengthLabel
        let guessed = label.origin == .estimated ? T("length.estimated.word") : ""
        HStack(spacing: 12) {
            if !large {
                CatchThumb(item: item)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(item.displaySpecies)
                    .font(FangStyle.font(17))
                    .foregroundStyle(FangStyle.ink)
                    .wholeWords(item.displaySpecies)
                Text(large ? CatchTable.list(label.text, guessed, detail) : detail)
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
                if let note = CatchTable.note(item.verdict, released: item.released) {
                    Text(note).font(FangStyle.font(15, .semibold)).foregroundStyle(FangStyle.bad)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !large {
                VStack(alignment: .trailing, spacing: 0) {
                    Text(label.text)
                        .font(FangStyle.font(17))
                        .monospacedDigit()
                        .foregroundStyle(item.lengthCm > 0 ? FangStyle.ink : FangStyle.sub)
                    if !guessed.isEmpty {
                        Text(guessed).font(FangStyle.font(13)).foregroundStyle(FangStyle.sub)
                    }
                }
                .lineLimit(1)
                .fixedSize()
            }
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .leading)
        .overlay(alignment: .bottomLeading) {
            Rectangle().fill(FangStyle.hairline).frame(height: 1)
        }
        .overlay(alignment: .bottomLeading) { lengthLine }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

extension CatchRow {
    /// Die Länge auf der Trennlinie: gemessen in Schriftfarbe, geschätzt leiser.
    @ViewBuilder private var lengthLine: some View {
        let share = Self.share(item.lengthCm, of: longest)
        if share > 0 {
            GeometryReader { geo in
                Rectangle()
                    .fill(item.lengthLabel.origin == .measured ? FangStyle.ink : FangStyle.tick)
                    .frame(width: geo.size.width * share, height: 2)
            }
            .frame(height: 2)
            .accessibilityHidden(true)
        }
    }

    /// Anteil der Zeilenbreite (reine Logik, getestet).
    static func share(_ length: Double, of longest: Double?) -> CGFloat {
        guard let longest, longest > 0, length > 0 else { return 0 }
        return CGFloat(min(length / longest, 1))
    }
}

/// Gewässer, Köder und auf Wunsch Montage und Notiz auf einem Blatt.
struct EntrySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var water: String
    @Binding var bait: Bait
    var rig: Binding<String>? = nil
    var note: Binding<String>? = nil
    /// Verbleib des Fischs, wo er nicht auf der Seite selbst umzuschalten ist.
    var released: Binding<Bool>? = nil
    /// „Entnommen“, obwohl nach der Tabelle etwas dagegen spricht.
    var warning: String? = nil

    var body: some View {
        VStack(spacing: 0) {
            // Alles gilt sofort beim Tippen, das Kreuz schließt nur.
            FangHeader(closing: T("entry.title")) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if let released { fate(released) }
                    field(T("result.log.water"), T("result.log.water.placeholder"), $water)
                        .textInputAutocapitalization(.words)
                    VStack(alignment: .leading, spacing: 8) {
                        label(T("result.log.bait"))
                        BaitPicker(selection: $bait, baits: AnglerProfile(answers: OnboardingStore.load()).orderedBaits)
                    }
                    if let rig { field(T("table.rig"), T("log.rig.placeholder"), rig) }
                    if let note { field(T("catch.note"), T("catch.note"), note) }
                }
                .padding(FangStyle.gutter)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .padding(.top, 10)
        .fangBackground()
        .presentationDetents([.medium, .large])
    }

    private func fate(_ released: Binding<Bool>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            label(T("result.log.fate"))
            FateSwitch(released: released)
            if let warning {
                Text(warning)
                    .font(FangStyle.font(15, .semibold))
                    .foregroundStyle(FangStyle.bad)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub)
    }

    private func field(_ title: String, _ placeholder: String, _ text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            label(title)
            TextField(placeholder, text: text, axis: .vertical)
                .font(FangStyle.font(17))
                .foregroundStyle(FangStyle.ink)
                .padding(.vertical, 10)
                .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: 1) }
                .accessibilityLabel(title)
        }
    }
}
