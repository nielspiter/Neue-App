import SwiftUI
import SwiftData
import PhotoCore

/// Blatt „Eintragen“ der neuen Oberfläche (Paket P5): fünf große Wege. Das Blatt meldet nur die Wahl und schließt sich;
/// `RootView` öffnet danach den vorhandenen Ablauf (erst nach dem Schließen, damit kein zweites Blatt verloren geht).
struct NewEntrySheet: View {
    /// GP-0101 (D271): für „Zuletzt“ in der Stufe-2-Fassung (nur gelesen, nichts geändert).
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]

    let choices: [NewEntryChoice]
    let onPick: (NewEntryChoice) -> Void

    @Environment(\.dismiss) private var dismiss
    /// GP-0340: Foto als Hauptknopf nur, wenn die Schätzung ohne Kauf- oder Grenzen-Hinweis startet.
    @Environment(CoreServices.self) private var core
    /// Paket P11: „Strichcode“ öffnet den eigenen Ablauf direkt aus diesem Blatt (ein Weg, kein zweites Blatt „Hinzufügen“).
    @State private var showBarcode = false
    /// Paket P10: „Suchen“ öffnet das eigene Suchen-Blatt (nur bei neuer Oberfläche), sonst wie bisher `QuickAddView`.
    @State private var showSearch = false
    /// D78: Reiter, mit dem das Suchen-Blatt startet („Gespeichert“ aus der gleichnamigen Zeile).
    @State private var searchTab: NewSearchTab = .all

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Text(T("np45.sheet.title"))
                .font(.title2.weight(.bold))
                .foregroundColor(style.primaryText.color)
            ScrollView {
                if Z2PlusSheet.isOn() {
                    Z2PlusSheetContent(choices: choices, recentNames: z2RecentNames,
                                       onPick: { pick($0) },
                                       onRecent: { pick(.search) },
                                       photoAllowed: PremiumGate.estimateStart(core) == .allowed)
                } else {
                VStack(spacing: style.spacing.s) {
                    ForEach(choices) { choice in
                        Button {
                            pick(choice)
                        } label: {
                            row(choice)
                        }
                        .buttonStyle(.plain)
                    }
                }
                }
            }
        }
        .padding(style.spacing.m)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(style.background.color)
        .presentationDetents([.large])
        .sheet(isPresented: $showBarcode) {
            NewBarcodeFlowView(onFinished: { dismiss() })
        }
        .sheet(isPresented: $showSearch) {
            NewSearchSheet(onFinished: { dismiss() }, initialTab: searchTab)
        }
        // Bildschirmfotos: Strichcode-Ablauf gleich offen (`-shotEntryChoice YES -shotBarcode YES`).
        .onAppear {
            if UserDefaults.standard.bool(forKey: "shotBarcode") { showBarcode = true }
            // Bildschirmfotos: Suchen-Blatt gleich offen (`-shotEntryChoice YES -shotSearch YES`).
            if UserDefaults.standard.bool(forKey: "shotSearch") { showSearch = true }
        }
    }

    /// Wahl eines Wegs (gleich für Stufe 1 und Stufe 2).
    private func pick(_ choice: NewEntryChoice) {
        if choice == .barcode {
            showBarcode = true
        } else if (choice == .search || choice == .saved) && NewSurface.isOn {
            searchTab = choice == .saved ? .saved : .all
            showSearch = true
        } else {
            onPick(choice)
            dismiss()
        }
    }

    /// GP-0101: zuletzt Eingetragenes wie „Zuletzt“ in der Suche (ohne Tagessummen); leer, wenn es nichts gibt.
    private var z2RecentNames: [String] {
        let logged: [Meal] = meals.filter { !$0.isDaySummary }
        return Z2PlusSheet.recentNames(names: logged.map { $0.name }, dates: logged.map { $0.date })
    }

    private func row(_ choice: NewEntryChoice) -> some View {
        HStack(spacing: style.spacing.m) {
            Image(systemName: choice.systemImage)
                .font(.title2)
                .foregroundColor(style.kcalAccent.color)
                .z2IconSlot(36)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(T(Stage2Wording.key(choice.titleKey)))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                Text(T(Stage2Wording.key(choice.detailKey)))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            }
            Spacer(minLength: style.spacing.s)
        }
        .frame(maxWidth: .infinity, minHeight: style.buttonHeight, alignment: .leading)
        .surfaceCard()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
