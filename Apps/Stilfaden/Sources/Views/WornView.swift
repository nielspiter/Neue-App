import SwiftUI
import SwiftData
import PhotoCore

/// Direkt nach „Trage ich heute“: jedes Teil mit seiner Naht, der Stich von heute steht kräftig am Ende.
struct WornView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 0 = die Stiche von heute fehlen noch, 1 = genäht.
    @State private var sewn: CGFloat = 0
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
                ForEach(Array(items.enumerated()), id: \.element.uid) { index, garment in
                    row(garment, isNew: counted.contains(garment.uid), delay: Self.delay(index, of: items.count)).padding(.vertical, 18)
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
        .task {
            // Der Faden näht an jedem Teil den Stich von heute, von oben nach unten; wer schon weitergeht, wartet auf nichts.
            sewn = 1
            guard !counted.isEmpty else { return }
            if !reduceMotion { try? await Task.sleep(nanoseconds: UInt64((Self.delay(items.count - 1, of: items.count) + Self.stitch) * 1_000_000_000)) }
            if !Task.isCancelled { Haptics.tick() }
        }
    }

    /// Dauer eines Stichs und wann er beginnt: zusammen nie länger als eine Sekunde, gleich wie viele Teile es sind.
    static let stitch = 0.4
    static func delay(_ index: Int, of count: Int) -> Double {
        0.15 + min(0.15, 0.45 / Double(max(count - 1, 1))) * Double(max(index, 0))
    }

    private func row(_ garment: Garment, isNew: Bool, delay: Double) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(alignment: .top, spacing: 20))
        return layout {
            GarmentPiece(garment: garment).frame(width: 84, height: 118)
            VStack(alignment: .leading, spacing: 0) {
                Text(garment.name).font(Face.strong).foregroundStyle(Tone.ink).fixedSize(horizontal: false, vertical: true)
                StitchField(count: garment.wearCount, pitch: 12, row: 13, width: 3, most: 20, fresh: isNew, sewn: sewn)
                    .animation(reduceMotion ? nil : .easeInOut(duration: Self.stitch).delay(delay), value: sewn)
                    .padding(.vertical, 10)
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
