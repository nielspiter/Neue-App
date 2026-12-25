import SwiftUI
import PhotoCore

/// Ein Fang als Zeile: Bild, Art, wann und wo, rechts die Länge. Geschätztes sagt das dazu.
struct CatchRow: View {
    let item: Catch
    /// Zweite Zeile, z. B. „Heute, 05:48“.
    let detail: String
    var minHeight: CGFloat = 70
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let label = item.lengthLabel
        let guessed = label.origin == .estimated ? T("length.estimated.word") : ""
        HStack(spacing: 12) {
            if !large { CatchThumb(item: item) }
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
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Gewässer, Köder und auf Wunsch Verbleib, Montage und Notiz auf einem Blatt.
struct EntrySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var water: String
    @Binding var bait: Bait
    var rig: Binding<String>? = nil
    var note: Binding<String>? = nil
    /// Zurückgesetzt oder entnommen, `nil` = hier nicht gefragt.
    var released: Binding<Bool>? = nil
    /// Hinweis unter „Entnommen“, wenn das Urteil dagegen spricht.
    var keepWarning: String? = nil

    var body: some View {
        VStack(spacing: 0) {
            // Alles gilt sofort beim Tippen, das Kreuz schließt nur.
            FangHeader(closing: T(released == nil ? "entry.title" : "log.entry")) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if let released {
                        VStack(alignment: .leading, spacing: 8) {
                            label(T("result.log.fate"))
                            FateSwitch(released: released)
                            if let keepWarning {
                                Text(keepWarning)
                                    .font(FangStyle.font(15, .semibold))
                                    .foregroundStyle(FangStyle.bad)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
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
