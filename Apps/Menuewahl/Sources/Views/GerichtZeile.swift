import SwiftUI
import PhotoCore

/// Ein vorgeschlagenes Gericht als Zeile der Karte: Kreis, Name, Preis. Ausgewählt zeigt es, warum es passt.
struct GerichtZeile: View {
    let dish: TopDish
    let currency: String
    let selected: Bool
    /// Widerspruch zu den heutigen Angaben (Allergie nach dem Besuch eingestellt); `nil` = nichts gefunden.
    var einwand: String?
    /// Angaben für dieses Gericht. Ist etwas zu fragen, steht „Passt“ nie allein.
    let person: DinerProfile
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
                Speisezeile(name: dish.dish,
                            wert: MenuInsights.priceText(dish.price, currency: currency), gewicht: .semibold)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                if let einwand { Warnzeile(text: einwand) }
                if selected { details } else { short }
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var short: some View {
        VStack(alignment: .leading, spacing: 1) {
            if dish.showsOriginal { Text(dish.originalName) }
            Text(dish.shortReason(person))
        }
        .font(.subheadline)
        .foregroundStyle(Farbe.neben)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var firstLine: String {
        guard let tip = dish.orderTips.first else { return dish.summary(asking: person.mustAsk) }
        return dish.summary(asking: person.mustAsk) + " " + T("dish.tip", tip.trimmingCharacters(in: CharacterSet(charactersIn: ". ")))
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 8) {
            if dish.showsOriginal { Text(dish.originalName).font(.subheadline).foregroundStyle(Farbe.neben) }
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

/// Ruhiger Hinweis unter der einen Warnung, ohne eigenes Warnzeichen. Was außerdem offen ist: Kürzel ohne Legende, Zutaten, die selten auf der Karte stehen, und eine Notiz, die die App nicht ganz versteht.
struct Nachfragehinweise: View {
    let analysis: MenuAnalysis
    /// `nil` = Hinweis zur ganzen Karte.
    let dish: TopDish?
    let profile: DinerProfile

    private var kuerzel: String? {
        guard profile.fragtAmKnopf else { return nil }
        guard let dish else { return analysis.hasUnexplainedCodes ? T("result.codes.some") : nil }
        let offen = analysis.unexplainedCodes(dish)
        return offen.isEmpty ? nil : T("result.codes.unknown", offen.joined(separator: ", "))
    }

    private var saetze: [String] {
        [
            kuerzel.map { $0.hasSuffix(".") ? $0 : $0 + "." },
            profile.diet.map { T($0 == .pork ? "result.pork.hint" : "result.diet.hint") },
            profile.schwanger ? T("result.pregnancy.hint") : nil,
            profile.notiz.isEmpty ? nil : T("result.note.hint"),
            profile.notizZuLang ? T("result.note.long", Notiz.dienstLiest) : nil
        ].compactMap { $0 }
    }

    var body: some View {
        if !saetze.isEmpty {
            Text(saetze.joined(separator: " ")).font(.subheadline).foregroundStyle(Farbe.neben).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Die vorgeschlagenen Gerichte einer Karte, eines davon ausgewählt. Mit Allergie steht oben, dass sie überall offen ist.
struct GerichteListe: View {
    let analysis: MenuAnalysis
    let profile: DinerProfile
    @Binding var selectedRank: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let warnung = analysis.warnung(profile) { Warnzeile(text: warnung).padding(.bottom, 6) }
            Nachfragehinweise(analysis: analysis, dish: nil, profile: profile)
            ForEach(analysis.top) { dish in
                GerichtZeile(dish: dish, currency: analysis.currency, selected: dish.rank == selectedRank,
                             einwand: analysis.objection(to: dish, profile: profile), person: analysis.person(profile, fuer: dish)) {
                    guard dish.rank != selectedRank else { return }
                    Haptics.tick()
                    withAnimation(.easeInOut(duration: 0.25)) { selectedRank = dish.rank }
                }
            }
        }
    }
}

/// Ein Vorschlag unter „Alle Gerichte“: Name von der Karte mit Preis, der eigene Name, und auf Tipp Begründung, Bestell-Tipps und Kalorien.
private struct Vorschlag: View {
    let dish: TopDish
    let currency: String
    let einwand: String?
    /// „Enthält“, „möglich“ oder „unklar“ zur Allergie; `nil` ohne Allergie.
    let allergie: String?

    @State private var showsMore = false

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Speisezeile(name: dish.printedName, wert: MenuInsights.priceText(dish.price, currency: currency), gewicht: .semibold)
            if dish.showsOriginal { Text(dish.dish).foregroundStyle(Farbe.neben) }
            if let einwand { Warnzeile(text: einwand) }
            if let allergie { Allergiezeile(text: allergie) }
            if !dish.watchOut.isEmpty { Warnzeile(text: T("dish.watch", dish.watchOut.joined(separator: ", "))) }
            Button { withAnimation(.easeInOut(duration: 0.2)) { showsMore.toggle() } } label: {
                HStack(spacing: 6) {
                    Text(T(showsMore ? "dish.less" : "dish.more"))
                    Pfeil(symbol: showsMore ? "chevron.up" : "chevron.down")
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T(showsMore ? "dish.less" : "dish.more") + ", " + dish.printedName)
            if showsMore { GerichtDetails(dish: dish, tippsAb: 1) }
        }
    }
}

/// Kurze Zeile zur Allergie unter einem Gericht.
private struct Allergiezeile: View {
    let text: String

    var body: some View {
        Text(text).font(.subheadline).foregroundStyle(Farbe.tinte).fixedSize(horizontal: false, vertical: true)
    }
}

/// Alle gelesenen Gerichte nach Passung, „Lieber nicht“ mit Grund und das Foto. So sieht man, ob richtig gelesen wurde.
struct AllDishesView: View {
    let analysis: MenuAnalysis
    let profile: DinerProfile
    /// Leer = im Verlauf, dort steht das Foto beim Besuch.
    let photos: [UIImage]
    /// `nil` = im Verlauf, dort gibt es kein neues Foto.
    let onRetake: (() -> Void)?

    @State private var showsPhoto = false
    /// Einmal berechnet: Die Wortliste läuft über alle Gerichte der Karte.
    @State private var clashing: Set<String>
    /// Allergie-Zeile je Name der Liste, auch nur einmal berechnet.
    @State private var allergien: [String: String]

    init(analysis: MenuAnalysis, profile: DinerProfile, photos: [UIImage], onRetake: (() -> Void)?) {
        self.analysis = analysis
        self.profile = profile
        self.photos = photos
        self.onRetake = onRetake
        _clashing = State(initialValue: analysis.clashingNames(profile))
        var zeilen: [String: String] = [:]
        for name in analysis.dishesRead + analysis.dishFits.map(\.name) where zeilen[name] == nil {
            zeilen[name] = MenuAnalysis.allergiezeile(analysis.allergiehinweise(name: name, profile: profile), profile: profile)
        }
        _allergien = State(initialValue: zeilen)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Dieselbe Warnung wie im Ergebnis, über allen Gerichten.
                if let warnung = analysis.warnung(profile) {
                    VStack(alignment: .leading, spacing: 8) {
                        Warnzeile(text: warnung)
                        Nachfragehinweise(analysis: analysis, dish: nil, profile: profile)
                    }
                }
                // „Lieber nicht“ steht unten mit Grund, also hier nicht noch einmal.
                let avoided = Set(analysis.avoid.map { $0.dish.lowercased() })
                let groups = analysis.groupedDishes(clashing: clashing).compactMap { entry -> DishGroup? in
                    // Die Vorschläge stehen schon ganz oben.
                    guard entry.group != .top else { return nil }
                    let names = entry.names.filter { !avoided.contains($0.lowercased()) }
                    return names.isEmpty ? nil : DishGroup(group: entry.group, names: names)
                }
                if !analysis.top.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(DishFit.Group.top.title).font(.title3.weight(.semibold)).accessibilityAddTraits(.isHeader)
                        ForEach(analysis.top) { dish in
                            Vorschlag(dish: dish, currency: analysis.currency, einwand: analysis.objection(to: dish, profile: profile),
                                      allergie: allergiezeile(dish))
                        }
                    }
                }
                if analysis.dishFits.isEmpty {
                    lines(uebrige.filter { !clashing.contains($0.lowercased()) })
                    let unpassend = uebrige.filter { clashing.contains($0.lowercased()) }
                    if !unpassend.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(DishFit.Group.clash.title).font(.title3.weight(.semibold)).accessibilityAddTraits(.isHeader)
                            lines(unpassend, leise: true)
                        }
                    }
                } else {
                    ForEach(groups) { entry in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(entry.group.title(asking: profile.mustAsk)).font(.title3.weight(.semibold)).accessibilityAddTraits(.isHeader)
                            lines(entry.names, leise: entry.group == .clash || entry.group == .poor)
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
                                if let zeile = allergiezeile(item) { Allergiezeile(text: zeile) }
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
                if !photos.isEmpty {
                    Button(T("result.photo")) { showsPhoto = true }.buttonStyle(.secondary)
                }
                if let onRetake {
                    VStack(alignment: .leading, spacing: 6) {
                        Button(T("result.read.wrong"), action: onRetake).buttonStyle(.secondary)
                        Text(T("result.read.free")).font(.subheadline).foregroundStyle(Farbe.neben)
                    }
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
            KartenfotoView(images: photos)
        }
        .navigationTitle(T("result.all.title", analysis.dishesRead.count))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    /// Gelesene Gerichte ohne die Vorschläge, wenn der Dienst keine Passung je Gericht nennt.
    private var uebrige: [String] {
        let namen = analysis.top.flatMap { [$0.dish.lowercased(), $0.originalName.lowercased()] }
        return analysis.dishesRead.filter { !namen.contains($0.lowercased()) }
    }

    private func allergiezeile(_ dish: TopDish) -> String? {
        let name = dish.originalName.isEmpty ? dish.dish : dish.originalName
        return MenuAnalysis.allergiezeile(analysis.allergiehinweise(name: name, dish: dish, profile: profile), profile: profile)
    }

    private func allergiezeile(_ item: AvoidDish) -> String? {
        MenuAnalysis.allergiezeile(analysis.allergiehinweise(name: item.karte ?? item.dish, profile: profile), profile: profile)
    }

    private func lines(_ names: [String], leise: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(names, id: \.self) { name in
                VStack(alignment: .leading, spacing: 1) {
                    Text(analysis.listenzeile(name, profile: profile)).foregroundStyle(leise ? Farbe.neben : Farbe.tinte)
                    if let zeile = allergien[name] { Allergiezeile(text: zeile) }
                }
                .accessibilityElement(children: .combine)
            }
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
