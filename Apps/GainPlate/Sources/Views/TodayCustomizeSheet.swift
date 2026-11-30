import SwiftUI
import PhotoCore

/// „Übersicht anpassen“ (Vorbild MacroFactor „Dashboard anpassen“): Seiten im Kopf an oder aus, Teile von „Heute“
/// an oder aus und per Ziehen sortieren. Liegt nur auf dem iPhone (TodayLayout, `@AppStorage`).
struct TodayCustomizeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @AppStorage(TodayLayout.storageKey) private var layoutRaw = ""

    private var layout: TodayLayout { TodayLayout.decode(layoutRaw) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(TodayLayout.Page.allCases) { page in
                        if page != .balance || Protection.showsBalancePage(plan: planStore.plan) {
                            Toggle(page.title, isOn: pageBinding(page))
                        }
                    }
                } header: {
                    Text(T("layout.pages"))
                } footer: {
                    Text(T("layout.pages.footer"))
                }

                Section {
                    ForEach(layout.entries, id: \.section) { entry in
                        Toggle(isOn: sectionBinding(entry.section)) {
                            Label(entry.section.title, systemImage: entry.section.symbol)
                        }
                    }
                    .onMove { from, to in
                        update { $0.move(fromOffsets: from, toOffset: to) }
                    }
                } header: {
                    Text(T("layout.sections"))
                } footer: {
                    Text(T("layout.sections.footer") + (Protection(plan: planStore.plan).isActive ? " " + T("layout.sections.footer.protect") : ""))
                }

                Section {
                    Button(T("layout.reset")) {
                        layoutRaw = ""
                        Haptics.tap()
                    }
                    .disabled(layout == .standard)
                }
            }
            .navigationTitle(T("layout.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Sortieren: mit „Bearbeiten“ die Griffe zeigen; langes Drücken und Ziehen geht auch so.
                ToolbarItem(placement: .topBarLeading) { EditButton() }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("layout.done")) { dismiss() }
                }
            }
        }
    }

    private func update(_ change: (inout TodayLayout) -> Void) {
        var next = layout
        change(&next)
        layoutRaw = next.encoded
    }

    private func pageBinding(_ page: TodayLayout.Page) -> Binding<Bool> {
        Binding(get: { layout.isPageShown(page) }, set: { shown in update { $0.setPage(page, shown: shown) } })
    }

    private func sectionBinding(_ section: TodayLayout.Section) -> Binding<Bool> {
        Binding(get: { layout.isVisible(section) }, set: { visible in update { $0.setVisible(section, visible) } })
    }
}
