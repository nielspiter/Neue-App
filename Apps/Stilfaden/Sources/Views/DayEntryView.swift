import SwiftUI
import SwiftData
import PhotoCore

/// Welcher Tag im Kalender geändert wird; ohne Eintrag wird nachgetragen.
struct DayEdit: Identifiable {
    let day: Date
    let event: WearEvent?
    let id = UUID()
}

/// Einen Tag nachtragen oder berichtigen: Teile antippen, die man getragen hat.
struct DayEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Garment.addedAt, order: .reverse) private var garments: [Garment]
    let edit: DayEdit
    @State private var chosen: [UUID] = []

    private var pieces: [Garment] { chosen.compactMap { id in garments.first { $0.uid == id } } }
    private var hasChanges: Bool { Set(chosen) != Set(edit.event?.garmentIDs ?? []) }
    private var categories: [GarmentCategory] {
        GarmentCategory.allCases.filter { category in garments.contains { $0.category == category } }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("day.entry.intro")).font(Face.body).foregroundStyle(Tone.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 24).padding(.vertical, 12)
                    ForEach(categories) { category in
                        SectionTitle(category.title).padding(.horizontal, 24).padding(.top, 20).padding(.bottom, 10)
                        LazyVGrid(columns: ClosetGrid.columns(typeSize), spacing: 14) {
                            ForEach(garments.filter { $0.category == category }) { garment in
                                Button { toggle(garment) } label: {
                                    ClosetCell(garment: garment, selected: chosen.contains(garment.uid))
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(chosen.contains(garment.uid) ? .isSelected : [])
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom) {
                Button(T("day.entry.save"), action: save).buttonStyle(.ink).disabled(pieces.isEmpty)
                    .padding(.horizontal, 24).padding(.vertical, 10).background(Tone.page).softEdge()
            }
            .pageGround()
            .navigationTitle(edit.day.formatted(.appDateTime.weekday(.abbreviated).day().month(.abbreviated).locale(AppLang.locale)).capitalizedFirst)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { DraftClose(hasChanges: hasChanges) } }
            .interactiveDismissDisabled(hasChanges)
            .onAppear { if chosen.isEmpty { chosen = edit.event?.garmentIDs ?? [] } }
        }
        .presentationBackground(Tone.page)
    }

    private func toggle(_ garment: Garment) {
        Haptics.tick()
        if chosen.contains(garment.uid) {
            chosen.removeAll { $0 == garment.uid }
        } else {
            chosen = BuildOutfitView.adding(garment.category, to: chosen) { id in garments.first { $0.uid == id }?.category }
            chosen.append(garment.uid)
        }
    }

    private func save() {
        let occasion = edit.event?.occasion ?? WeekOccasions.occasion(on: edit.day) ?? .casual
        // Nicht gespeichert: Die Auswahl bleibt offen stehen.
        guard Wardrobe.log(pieces, on: edit.day, occasion: occasion, replacing: edit.event, context: context, badges: badges) != nil else { return }
        Haptics.success()
        dismiss()
    }
}

extension WearEvent {
    var occasion: Occasion { Occasion(rawValue: occasionRaw) ?? .casual }
}
