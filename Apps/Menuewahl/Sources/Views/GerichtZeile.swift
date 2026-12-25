import SwiftUI
import PhotoCore

/// Ein vorgeschlagenes Gericht als Zeile der Karte: Kreis, Name, Preis. Ausgewählt zeigt es, warum es passt.
struct GerichtZeile: View {
    let dish: TopDish
    let currency: String
    let selected: Bool
    let onSelect: () -> Void

    @State private var showsMore = false

    var body: some View {
        if selected {
            row
        } else {
            Button(action: onSelect) { row }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
        }
    }

    private var row: some View {
        HStack(alignment: .top, spacing: 12) {
            Wahlkreis(an: selected)
            VStack(alignment: .leading, spacing: 4) {
                Speisezeile(name: dish.showsOriginal ? dish.originalName : dish.dish,
                            wert: MenuInsights.priceText(dish.price, currency: currency), gewicht: .semibold)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                if selected { details } else { short }
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var short: some View {
        Text(dish.showsOriginal ? dish.dish + ", " + MenuInsights.fitWord(dish.fitScore).lowercasedFirst : MenuInsights.fitWord(dish.fitScore))
            .font(.body)
            .foregroundStyle(Farbe.neben)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var firstLine: String {
        guard let tip = dish.orderTips.first else { return dish.summary }
        return dish.summary + " " + T("dish.tip", tip.trimmingCharacters(in: CharacterSet(charactersIn: ". ")))
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(firstLine).font(.body)
            // Was oft drin ist, aber nicht auf der Karte steht, bleibt immer sichtbar.
            if !dish.watchOut.isEmpty { Warnzeile(text: T("dish.watch", dish.watchOut.joined(separator: ", "))) }
            Button { withAnimation(.easeInOut(duration: 0.2)) { showsMore.toggle() } } label: {
                HStack(spacing: 6) {
                    Text(T(showsMore ? "dish.less" : "dish.more")).fontWeight(.semibold)
                    Pfeil(symbol: showsMore ? "chevron.up" : "chevron.down")
                }
                .font(.body)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if showsMore {
                if dish.showsOriginal { Text(dish.dish).font(.body.weight(.semibold)) }
                GerichtDetails(dish: dish, tippsAb: 2)
            }
        }
        .foregroundStyle(Farbe.tinte)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Alles, was hinter „Mehr dazu“ steht: Begründung, Tipps, Kalorien als Spanne, wie sicher die Schätzung ist.
struct GerichtDetails: View {
    let dish: TopDish
    /// Ab so vielen Tipps stehen sie hier; ein einzelner steht in der Liste schon in der ersten Zeile.
    let tippsAb: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !dish.why.isEmpty { Text(dish.why) }
            if !dish.tags.isEmpty { Text(dish.tags.joined(separator: ", ")).foregroundStyle(Farbe.neben) }
            if !dish.orderTips.isEmpty, dish.orderTips.count >= tippsAb {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("dish.tips")).fontWeight(.semibold)
                    ForEach(dish.orderTips, id: \.self) { Text($0) }
                }
            }
            Text(MenuInsights.kcalText(dish))
            certainty
        }
        .font(.body)
        .foregroundStyle(Farbe.tinte)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.bottom, 6)
    }

    /// Wie sicher die Einschätzung ist, mit kurzem Grund (z. B. „Soße unbekannt“).
    private var certainty: some View {
        let level = ["high", "medium", "low"].contains(dish.certainty) ? dish.certainty : "medium"
        return VStack(alignment: .leading, spacing: 2) {
            Text(T("certainty.\(level)")).fontWeight(.semibold)
            if !dish.certaintyReason.isEmpty { Text(dish.certaintyReason).foregroundStyle(Farbe.neben) }
        }
    }
}

/// Die vorgeschlagenen Gerichte einer Karte, eines davon ausgewählt. Mit Allergie steht oben, dass sie überall offen ist.
struct GerichteListe: View {
    let analysis: MenuAnalysis
    let allergies: [Restriction]
    @Binding var selectedRank: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if !allergies.isEmpty {
                Warnzeile(text: T("result.unclear", Restriction.list(allergies))).padding(.bottom, 6)
            }
            ForEach(analysis.top) { dish in
                GerichtZeile(dish: dish, currency: analysis.currency, selected: dish.rank == selectedRank) {
                    guard dish.rank != selectedRank else { return }
                    Haptics.tick()
                    withAnimation(.easeInOut(duration: 0.25)) { selectedRank = dish.rank }
                }
            }
        }
    }
}

/// Alle gelesenen Gerichte nach Passung, „Lieber nicht“ mit Grund und das Foto. So sieht man, ob richtig gelesen wurde.
struct AllDishesView: View {
    let analysis: MenuAnalysis
    /// `nil` = im Verlauf, dort steht das Foto beim Besuch.
    let photo: UIImage?
    /// `nil` = im Verlauf, dort gibt es kein neues Foto.
    let onRetake: (() -> Void)?

    @State private var showsPhoto = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // „Lieber nicht“ steht unten mit Grund, also hier nicht noch einmal.
                let avoided = Set(analysis.avoid.map { $0.dish.lowercased() })
                let groups = analysis.groupedDishes().compactMap { entry -> DishGroup? in
                    let names = entry.names.filter { !avoided.contains($0.lowercased()) || entry.group == .top }
                    return names.isEmpty ? nil : DishGroup(group: entry.group, names: names)
                }
                if analysis.dishFits.isEmpty {
                    lines(analysis.dishesRead)
                } else {
                    ForEach(groups) { entry in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(entry.group.title).font(.title3.weight(.semibold)).accessibilityAddTraits(.isHeader)
                            if entry.group == .top {
                                vorschlaege(entry.names)
                            } else {
                                lines(entry.names, leise: entry.group == .clash || entry.group == .poor)
                            }
                        }
                    }
                }
                if !analysis.avoid.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("result.avoid")).font(.title3.weight(.semibold)).accessibilityAddTraits(.isHeader)
                        ForEach(analysis.avoid, id: \.self) { item in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.dish).fontWeight(.semibold)
                                Text(item.reason).foregroundStyle(Farbe.neben)
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    if !analysis.allergenNote.isEmpty { Text(analysis.allergenNote) }
                    Text(T("result.allergen.ask"))
                    if !analysis.tip.isEmpty { Text(analysis.tip) }
                }
                .foregroundStyle(Farbe.neben)
                if photo != nil {
                    Button(T("result.photo")) { showsPhoto = true }.buttonStyle(.secondary)
                }
                if let onRetake {
                    Button(T("result.read.wrong"), action: onRetake).buttonStyle(.secondary)
                }
            }
            .font(.body)
            .foregroundStyle(Farbe.tinte)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .seitengrund()
        .sheet(isPresented: $showsPhoto) {
            if let photo { KartenfotoView(image: photo) }
        }
        .navigationTitle(T("result.all.title", analysis.dishesRead.count))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    /// Die Vorschläge: Name von der Karte mit Preis, darunter der Name in der eigenen Sprache.
    private func vorschlaege(_ names: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(names, id: \.self) { name in
                if let dish = vorschlag(name) {
                    VStack(alignment: .leading, spacing: 2) {
                        Speisezeile(name: dish.printedName, wert: MenuInsights.priceText(dish.price, currency: analysis.currency), gewicht: .semibold)
                        if dish.showsOriginal { Text(dish.dish).foregroundStyle(Farbe.neben) }
                    }
                    .accessibilityElement(children: .combine)
                } else {
                    Text(name)
                }
            }
        }
    }

    private func vorschlag(_ name: String) -> TopDish? {
        analysis.top.first { $0.dish.caseInsensitiveCompare(name) == .orderedSame || $0.originalName.caseInsensitiveCompare(name) == .orderedSame }
    }

    private func lines(_ names: [String], leise: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(names, id: \.self) { Text($0).foregroundStyle(leise ? Farbe.neben : Farbe.tinte) }
        }
    }
}

extension View {
    /// Fenster „Wie heißt das Restaurant?“.
    func restaurantUmbenennen(_ isPresented: Binding<Bool>, name: Binding<String>, onSave: @escaping () -> Void) -> some View {
        alert(T("result.rename.title"), isPresented: isPresented) {
            TextField(T("result.rename.placeholder"), text: name)
            Button(T("common.save"), action: onSave)
            Button(T("common.cancel"), role: .cancel) {}
        }
    }
}
