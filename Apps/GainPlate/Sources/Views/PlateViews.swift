import SwiftUI
import SwiftData
import PhotoCore

extension PlateItem {
    /// „≈ 560–940 kcal · 38–66 g E“ bei einer Schätzung, sonst „250 kcal · E 20 · F 8 · K 25“.
    var valuesText: String {
        if isEstimate {
            let k = kcalSpan
            let p = proteinSpan
            return T("lib7.approx", "\(T("kcal.span", k.low.whole, k.high.whole)) · \(T("protein.span", p.low.whole, p.high.whole)) \(T("macro.proteinShort"))")
        }
        let n = nutrients
        return T("log.macros", n.kcal.whole, n.protein.whole, n.fat.whole, n.carbs.whole)
    }
}

/// Leiste unten im Blatt „Eintragen“: Teller an oder aus; an zeigt sie, was gesammelt ist, und öffnet die Prüfung.
struct PlateBar: View {
    @Environment(\.theme) private var theme
    @Binding var collecting: Bool
    let items: [PlateItem]
    let onReview: () -> Void

    private var summary: String {
        let t = Plate.totals(items)
        if Plate.hasEstimates(items) {
            let k = Plate.kcalSpan(items)
            return T("lib7.plate.summary.span", "\(items.count)", k.low.whole, k.high.whole)
        }
        return T("lib7.plate.summary", "\(items.count)", t.kcal.whole)
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "square.stack.3d.up")
                .font(.body.weight(.semibold))
                .foregroundStyle(collecting ? theme.accent : .secondary)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("lib7.plate.title")).font(.subheadline.weight(.semibold))
                Text(collecting ? (items.isEmpty ? T("lib7.plate.emptyHint") : summary) : T("lib7.plate.purpose"))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if collecting && !items.isEmpty {
                Button(T("lib7.plate.review"), action: onReview)
                    .buttonStyle(.borderedProminent)
                    .tint(theme.accent)
                    .font(.subheadline.weight(.semibold))
            } else {
                Toggle(T("lib7.plate.title"), isOn: $collecting)
                    .labelsHidden()
                    .tint(theme.accent)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.bar)
        .overlay(alignment: .top) { Divider() }
    }
}

/// Teller prüfen: Mengen ändern, Gerichte in Zutaten aufteilen, Summe aller Teile; dann einzeln oder als eine Mahlzeit
/// eintragen, oder als eigenes Gericht merken.
struct PlateSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.theme) private var theme
    @Environment(BookingDraft.self) private var booking: BookingDraft?
    @Binding var items: [PlateItem]
    let onLogSeparately: () -> Void
    let onLogTogether: (String) -> Void
    let onStop: () -> Void

    @State private var name = ""

    private var totals: Nutrients { Plate.totals(items) }
    private var estimate: Bool { Plate.hasEstimates(items) }

    var body: some View {
        NavigationStack {
            Form {
                if booking != nil {
                    // Tag und Platz gelten für den ganzen Teller (V1, Zeile 56).
                    Section { BookingHeader() }
                }
                Section {
                    if items.isEmpty {
                        Text(T("lib7.plate.emptyHint")).foregroundStyle(.secondary)
                    }
                    ForEach($items) { $item in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(item.name).lineLimit(2)
                            Text(item.valuesText).font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                            HStack(spacing: 10) {
                                Stepper(value: $item.factor, in: 0.25...5, step: 0.25) {
                                    Text(T("lib7.plate.factor", item.factor.formatted(.number.precision(.fractionLength(0...2)))))
                                        .font(.subheadline.monospacedDigit())
                                }
                            }
                            if item.canSplit {
                                Button {
                                    split(item)
                                } label: {
                                    Label(T("lib7.plate.split"), systemImage: "square.split.2x1")
                                        .font(.footnote)
                                }
                                .buttonStyle(.borderless)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .onDelete { items.remove(atOffsets: $0) }
                } header: {
                    Text(T("lib7.plate.parts"))
                } footer: {
                    Text(T("lib7.plate.parts.footer"))
                }
                if !items.isEmpty {
                    Section {
                        if estimate {
                            let k = Plate.kcalSpan(items)
                            let p = Plate.proteinSpan(items)
                            LabeledContent(T("macro.kcal"), value: T("lib7.approx", T("kcal.span", k.low.whole, k.high.whole)))
                            LabeledContent(T("macro.protein"), value: T("lib7.approx", T("protein.span", p.low.whole, p.high.whole)))
                            LabeledContent(T("macro.carbs"), value: T("lib7.approx", "\(totals.carbs.whole) g"))
                            LabeledContent(T("macro.fat"), value: T("lib7.approx", "\(totals.fat.whole) g"))
                        } else {
                            LabeledContent(T("macro.kcal"), value: "\(totals.kcal.whole) kcal")
                            LabeledContent(T("macro.protein"), value: "\(totals.protein.whole) g")
                            LabeledContent(T("macro.carbs"), value: "\(totals.carbs.whole) g")
                            LabeledContent(T("macro.fat"), value: "\(totals.fat.whole) g")
                        }
                    } header: {
                        Text(T("lib7.plate.total"))
                    } footer: {
                        if estimate { Text(T("lib7.plate.total.estimate")) }
                    }
                    .monospacedDigit()
                    Section {
                        Button {
                            onLogSeparately()
                        } label: {
                            Label(T("lib7.plate.logSeparately", "\(items.count)"), systemImage: "list.bullet")
                                .frame(maxWidth: .infinity, minHeight: 40)
                                .font(.body.weight(.semibold))
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(theme.accent)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 4, trailing: 16))
                        TextField(T("lib7.plate.mealName"), text: $name)
                        Button {
                            onLogTogether(mealName)
                        } label: {
                            Label(T("lib7.plate.logTogether"), systemImage: "fork.knife")
                        }
                    } header: {
                        Text(T("lib7.plate.howTo"))
                    } footer: {
                        Text(T("lib7.plate.howTo.footer"))
                    }
                    Section {
                        // „Als Gericht merken“ öffnet den Gericht-Editor mit den Teilen; bucht nichts (V1).
                        NavigationLink {
                            OwnDishEditor(prefill: Plate.dishItems(items), prefillName: mealName)
                        } label: {
                            Label(T("lib7.plate.saveDish"), systemImage: "book.closed")
                        }
                        .disabled(estimate)
                    } footer: {
                        Text(estimate ? T("lib7.plate.saveDish.estimate") : T("lib7.plate.saveDish.footer"))
                    }
                }
            }
            .navigationTitle(T("lib7.plate.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("lib7.plate.back")) { dismiss() } }
                ToolbarItem(placement: .destructiveAction) {
                    Button(T("lib7.plate.clear"), role: .destructive) {
                        items.removeAll()
                        onStop()
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.large])
    }

    private var mealName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? T("lib7.plate.defaultName") : trimmed
    }

    fileprivate func split(_ item: PlateItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        withAnimation {
            items.replaceSubrange(index...index, with: item.split())
        }
        Haptics.tick()
    }
}

extension ScreenshotSupport {
    /// `-shotPlate YES`: im Blatt „Eintragen“ liegt der Teller mit drei Einträgen offen.
    static var showsPlate: Bool { UserDefaults.standard.bool(forKey: "shotPlate") }
    /// `-editDish YES`: in der Bibliothek ist das erste Gericht zum Bearbeiten offen.
    static var editsDish: Bool { UserDefaults.standard.bool(forKey: "editDish") }

    /// Beispiel-Lebensmittel für die Bibliothek (nur Bildschirmfotos), eines davon als Favorit.
    static func seedOwnFoods(context: ModelContext) {
        let bar = OwnFood(name: T("lib7.shot.bar"), per100: Nutrients(kcal: 410, protein: 30, carbs: 38, fat: 14),
                          servingGrams: 60, servingName: T("lib7.shot.bar.serving"), source: "label")
        let granola = OwnFood(name: T("lib7.shot.granola"), per100: Nutrients(kcal: 452, protein: 10, carbs: 58, fat: 19))
        context.insert(bar)
        context.insert(granola)
        context.insert(FavoriteMeal(from: bar.meal(grams: bar.defaultGrams)))
    }
}
