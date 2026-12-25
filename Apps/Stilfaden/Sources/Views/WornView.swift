import SwiftUI
import SwiftData
import PhotoCore

/// Direkt nach „Trage ich heute“: jedes Teil mit seiner Naht, der Stich von heute steht kräftig am Ende.
struct WornView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let event: WearEvent
    let garments: [Garment]

    private var big: Bool { typeSize.isAccessibilitySize }
    private var worn: [Garment] { event.garmentIDs.compactMap { id in garments.first { $0.uid == id } } }

    /// Nur diese Teile haben mit diesem Eintrag einen Stich bekommen; die übrigen waren heute schon gezählt.
    static func counted(_ event: WearEvent) -> Set<UUID> { Set(event.previous.keys) }

    var body: some View {
        let counted = Self.counted(event)
        let items = BodyOrder.sorted(worn) { $0.category }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("today.worn")).font(big ? Face.hero : .system(size: 38, weight: .semibold)).tracking(-0.9).foregroundStyle(Tone.ink)
                    .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                Text(items.allSatisfy { counted.contains($0.uid) } ? T("worn.sub") : T("worn.sub.plain"))
                    .font(Face.body).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
                ForEach(items, id: \.uid) { garment in
                    row(garment, isNew: counted.contains(garment.uid)).padding(.vertical, 18)
                    if garment.uid != items.last?.uid { Hairline() }
                }
            }
            .padding(.horizontal, 24).padding(.top, 24).padding(.bottom, 12)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 2) {
                Button(T("common.done")) { dismiss() }.buttonStyle(.ink)
                Button { undo() } label: { Text(T("common.undo")).font(.subheadline.weight(.semibold)).frame(minHeight: 44).padding(.horizontal, 20) }
                    .buttonStyle(TextButtonStyle())
            }
            .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 4)
            .background(Tone.page).softEdge()
        }
        .pageGround()
        .underClock()
    }

    private func row(_ garment: Garment, isNew: Bool) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(alignment: .top, spacing: 20))
        return layout {
            GarmentPiece(garment: garment).frame(width: 84, height: 118)
            VStack(alignment: .leading, spacing: 0) {
                Text(garment.name).font(Face.strong).foregroundStyle(Tone.ink).fixedSize(horizontal: false, vertical: true)
                StitchField(count: garment.wearCount, pitch: 12, row: 13, width: 3, most: 20, fresh: isNew).padding(.vertical, 10)
                    .accessibilityHidden(true)
                Text(line(garment)).font(.subheadline).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
                if !isNew {
                    Text(T("worn.already")).font(.subheadline).foregroundStyle(Tone.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private func line(_ garment: Garment) -> String {
        guard let cost = garment.costPerWear, garment.wearCount > 0 else { return T("worn.times", garment.wearCount) }
        return T("worn.cost", garment.wearCount, cost.money)
    }

    private func undo() {
        let entry = event, store = context
        dismiss()
        // Erst schließen, dann löschen: Die Seite darf keinen gelöschten Eintrag mehr zeichnen.
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            Wardrobe.undo(entry, context: store)
        }
    }
}
