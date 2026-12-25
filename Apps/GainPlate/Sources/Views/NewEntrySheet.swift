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
    /// GP-0370 (P8): „Speisekarte, Packung oder Text“ (Foto-Arten und Beschreiben, `QuickAddView` Reiter Foto/KI).
    var onMoreWays: (() -> Void)? = nil
    /// GP-0371 (P12): auf „Heute“ gewählter Tag; nil = heute. Gilt für alle Wege aus diesem Blatt.
    var day: Date? = nil

    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @Environment(\.dismiss) private var dismiss
    /// GP-0340: Foto als Hauptknopf nur, wenn die Schätzung ohne Kauf- oder Grenzen-Hinweis startet.
    @Environment(CoreServices.self) private var core
    /// Paket P11: „Strichcode“ öffnet den eigenen Ablauf direkt aus diesem Blatt (ein Weg, kein zweites Blatt „Hinzufügen“).
    @State private var showBarcode = false
    /// Paket P10: „Suchen“ öffnet das eigene Suchen-Blatt (nur bei neuer Oberfläche), sonst wie bisher `QuickAddView`.
    @State private var showSearch = false
    /// D78: Reiter, mit dem das Suchen-Blatt startet („Gespeichert“ aus der gleichnamigen Zeile).
    @State private var searchTab: NewSearchTab = .all
    /// GP-0371: „Oft/Zuletzt“ an einem Tag mit Tagessumme oder „nichts gegessen“ fragt nach wie jeder andere Weg.
    @State private var conflict: BookingConflict?
    @State private var waiting: Meal?
    @State private var adjustSum: SheetDay?

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let quick: (items: [Z2PlusSheetContent.Quick], isOften: Bool) = quickEntries
        return VStack(alignment: .leading, spacing: style.spacing.m) {
            HStack(alignment: .top, spacing: style.spacing.s) {
                Z2PageTitle(T("np45.sheet.title"))
                Spacer(minLength: 0)
                Button { dismiss() } label: { Z2RoundIcon(symbol: "xmark") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
            }
            Z2EntryDayNote(day: day)
            ScrollView {
                if Z2PlusSheet.isOn() {
                    Z2PlusSheetContent(choices: choices, recentNames: z2RecentNames,
                                       onPick: { pick($0) },
                                       onRecent: { pick(.search) },
                                       quick: quick.items, quickIsOften: quick.isOften, onQuick: { logAgain($0) },
                                       onMore: onMoreWays.map { more in { more(); dismiss() } },
                                       photoAllowed: PremiumGate.estimateStart(core) == .allowed,
                                       showsPremiumMark: PremiumGate.showsMark(
                                        hasAccess: PremiumGate.hasAccess(core),
                                        gate: GateState.current(plan: planStore.plan)))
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
        .padding(.horizontal, style.pageMargin)
        .padding(.top, style.pageMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(style.background.color)
        .presentationDetents([.large])
        .sheet(isPresented: $showBarcode) {
            NewBarcodeFlowView(day: day, onFinished: { dismiss() })
        }
        .sheet(isPresented: $showSearch) {
            NewSearchSheet(onFinished: { dismiss() }, initialTab: searchTab, day: day)
        }
        .sheet(item: $adjustSum) { target in
            DaySummarySheet(day: target.day)
        }
        .bookingConflictDialog($conflict, onBook: { resolution in
            guard let meal = waiting else { return }
            waiting = nil
            bookAgain(meal, resolution: resolution)
        }, onAdjustSum: { day in
            waiting = nil
            adjustSum = SheetDay(day: day)
        })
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

    /// GP-0370 (D4): was um diese Zeit oft gegessen wird (sonst das Letzte), je Zeile ein Plus zum sofortigen Eintragen.
    private var quickEntries: (items: [Z2PlusSheetContent.Quick], isOften: Bool) {
        guard Z2PlusSheet.isOn() else { return ([], false) }
        let picked: Z2OftenNow.Result = Z2OftenNow.pick(names: meals.map(\.name), dates: meals.map(\.date),
                                                        skip: meals.map(\.isDaySummary))
        let showsNumbers: Bool = EntryNumbers.inRows(GateState(status: CareStatus.current(plan: planStore.plan),
                                                               fewNumbersChosen: fewNumbers))
        let items: [Z2PlusSheetContent.Quick] = picked.indices.map { index in
            Z2PlusSheetContent.Quick(id: meals[index].id, name: meals[index].name,
                                     detail: showsNumbers ? meals[index].kcalText : nil, photo: meals[index].photo,
                                     kcal: showsNumbers ? meals[index].kcal : nil)
        }
        return (items, picked.isOften)
    }

    /// Dieselbe Mahlzeit noch einmal, für den gewählten Tag (ohne Wahl: jetzt); „Rückgängig“ steht danach auf „Heute“.
    private func logAgain(_ id: UUID) {
        guard let meal = meals.first(where: { $0.id == id }) else { return }
        let target: BookingDraft = Z2EntryDay.draft(day: day)
        let copy: Meal = meal.repeated(at: target.date)
        guard BookingGuard.shared.claimTap(copy.bookingTapKey) else { return }
        let kind: DayConflict = DayConflict.check(dayMeals: meals.on(target.day))
        guard kind == .none else {
            waiting = copy
            conflict = BookingConflict(kind: kind, day: target.day)
            return
        }
        bookAgain(copy, resolution: .none)
    }

    private func bookAgain(_ copy: Meal, resolution: Booking.Resolution) {
        let target: BookingDraft = Z2EntryDay.draft(day: day)
        guard !Booking.commit([copy], day: target.day, slotID: target.slotID, date: target.date, resolution: resolution,
                              context: context).isEmpty else { return }
        Haptics.success()
        dismiss()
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
