import SwiftUI
import PhotoCore

/// Ein Fang als Zeile: Bild, Art, wann und wo, rechts die Länge. Im Fangbuch liegt auf der Trennlinie die Länge als Petrol-Strich im
/// Maßstab des Lineals darüber.
struct CatchRow: View {
    let item: Catch
    /// Zweite Zeile, z. B. „Heute, 05:48“.
    let detail: String
    /// Strich auf der Trennlinie: 100 cm = volle Breite.
    var showsLine = false
    var minHeight: CGFloat = 70
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        HStack(spacing: 12) {
            if !large { CatchThumb(item: item) }
            VStack(alignment: .leading, spacing: 0) {
                Text(item.displaySpecies)
                    .font(FangStyle.font(17))
                    .foregroundStyle(FangStyle.ink)
                    .wholeWords(item.displaySpecies)
                Text(large ? CatchTable.list(length, detail) : detail)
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
                Text(length)
                    .font(FangStyle.font(17))
                    .monospacedDigit()
                    .foregroundStyle(item.lengthCm > 0 ? FangStyle.ink : FangStyle.sub)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .leading)
        .overlay(alignment: .bottomLeading) {
            ZStack(alignment: .leading) {
                Rectangle().fill(FangStyle.hairline).frame(height: 1)
                if showsLine, item.lengthCm > 0 {
                    GeometryReader { geo in
                        Rectangle().fill(FangStyle.petrol)
                            .frame(width: geo.size.width * TapeMath.position(item.lengthCm, max: TapeMath.standard))
                    }
                    .frame(height: 2)
                }
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var length: String { CatchTable.lengthText(lengthCm: item.lengthCm, measured: item.measured) }
}

/// Gewässer, Köder und auf Wunsch Montage und Notiz auf einem Blatt.
struct EntrySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var water: String
    @Binding var bait: Bait
    var rig: Binding<String>? = nil
    var note: Binding<String>? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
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
            .fangBackground()
            .navigationTitle(T("entry.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("water.at.done")) { dismiss() } }
            }
        }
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
