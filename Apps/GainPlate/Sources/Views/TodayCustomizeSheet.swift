import SwiftUI
import PhotoCore

/// „Übersicht anpassen“ (Vorbild MacroFactor „Dashboard anpassen“): welche Teile unter dem festen Tageskern von „Heute“
/// erscheinen, in welcher Reihenfolge, und welche Seiten „Meine Woche“ hat. Liegt nur auf dem iPhone (TodayLayout,
/// `@AppStorage`). Stammplatz laut Navigationskarte Fassung 3: App und Daten › Darstellung › „Übersicht anpassen“
/// (Einstieg dort: `TodayCustomizeEntry`); auf „Heute“ selbst gibt es keinen Regler mehr (D-5).
struct TodayCustomizeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @AppStorage(TodayLayout.storageKey) private var layoutRaw = ""
    /// GP-0175: Serie auf „Heute“ ausgeblendet.
    @AppStorage(Z2StreakSwitch.hiddenKey) private var streakHidden = false

    /// Im Blatt mit „Fertig“; als Seite in einer Navigation (`TodayCustomizeEntry`) ohne eigene Navigation.
    var asSheet = true

    private var layout: TodayLayout { TodayLayout.decode(layoutRaw) }

    var body: some View {
        if asSheet {
            NavigationStack {
                content
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(T("layout.done")) { dismiss() }
                        }
                    }
            }
        } else {
            content
        }
    }

    private var content: some View {
        List {
            Section {
                Text(T("casc3.layout.purpose"))
                    .font(.subheadline)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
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
                Text(T("casc3.layout.sections.footer") + (Protection(plan: planStore.plan).isActive ? " " + T("layout.sections.footer.protect") : ""))
            }

            // GP-0175: Serie auf „Heute“ (nur Stufe 2, nie im Schutzfall oder in der Pause).
            if Z2StreakSwitch.isOn(), Protection.showsStreak(plan: planStore.plan) {
                Section {
                    Toggle(isOn: Binding(get: { !streakHidden }, set: { streakHidden = !$0 })) {
                        Label(T("gp175.toggle"), systemImage: Z2Streak.symbol)
                    }
                } footer: {
                    Text(T("gp175.toggle.d"))
                }
            }

            // Paket P5 (Nr. 25, 26): Kacheln mit eigener Reihenfolge und Anzeige je Kachel.
            Section {
                NavigationLink {
                    TodayTilesEditor(asSheet: false)
                } label: {
                    Label(T("p5.tiles.editTitle"), systemImage: "square.grid.2x2")
                }
            } footer: {
                Text(T("p5.tiles.row"))
            }

            // Seiten von „Meine Woche“: seit Fassung 4.1 nur die Woche (D-32); die eine Bilanz liegt in Fortschritt.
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
        }
    }

    private func isLastShownPage(_ page: TodayLayout.Page) -> Bool {
        let shown = layout.pages(plan: planStore.plan)
        return shown.count == 1 && shown.first == page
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

/// Fertige Zeile für App und Daten › Darstellung: „Übersicht anpassen“ mit Zweck-Zeile, öffnet die Seite in der
/// umgebenden Navigation. Zum Einbauen in eine `List` oder `Form`.
struct TodayCustomizeEntry: View {
    var body: some View {
        NavigationLink {
            TodayCustomizeSheet(asSheet: false)
        } label: {
            PurposeRow(title: T("layout.title"), purpose: T("casc3.layout.row"), systemImage: "slider.horizontal.3")
        }
    }
}
