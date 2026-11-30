import SwiftUI

private let accent = Color(red: 1, green: 0.353, blue: 0.122)

/// Startseite der Uhr: oben der Tag (gegessen, Eiweiß), darunter die vier Wege, jeder mit einer Zeile „wozu“.
struct WatchHomeView: View {
    @EnvironmentObject private var store: WatchStore

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if let day = store.today {
                        WatchDayCard(day: day)
                    } else {
                        Text(WT("watch.setup")).font(.footnote).foregroundStyle(.secondary)
                    }
                }
                Section {
                    NavigationLink {
                        WatchQuickKcalView()
                    } label: {
                        WatchRow(title: WT("watch.quick.title"), subtitle: WT("watch.quick.why"), symbol: "plus.circle")
                    }
                    NavigationLink {
                        WatchFavoritesView()
                    } label: {
                        WatchRow(title: WT("watch.favorites.title"), subtitle: WT("watch.favorites.why"), symbol: "star")
                    }
                    NavigationLink {
                        WatchDayListView()
                    } label: {
                        WatchRow(title: WT("watch.day.title"), subtitle: WT("watch.day.why"), symbol: "list.bullet")
                    }
                    NavigationLink {
                        WatchWeightView()
                    } label: {
                        WatchRow(title: WT("watch.weight.title"), subtitle: WT("watch.weight.why"), symbol: "scalemass")
                    }
                }
                if store.waiting > 0 {
                    Section {
                        Label(WT("watch.waiting", store.waiting), systemImage: "iphone")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("GainPlate")
        }
        .onAppear { store.refreshWaiting() }
    }
}

struct WatchRow: View {
    let title: String
    let subtitle: String
    let symbol: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol).foregroundStyle(accent)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.body)
                Text(subtitle).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
            }
        }
    }
}

/// Tageskarte: Gegessenes in kcal (Spanne bei Schätzungen), Eiweiß. Ohne Schutzfall dazu, was noch offen ist.
struct WatchDayCard: View {
    let day: WatchDaySnapshot

    private var energyUnit: String { day.energyUnit }

    var body: some View {
        if day.numberFree {
            // Zahlenarm oder Schutzfall (Schutzprüfung der App): Mahlzeiten statt Zahlen.
            VStack(alignment: .leading, spacing: 3) {
                Text(WT("prot4.watch.meals", day.meals.count))
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                Text(WT("prot4.watch.calm")).font(.caption2).foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
        } else {
            numbers
        }
    }

    private var numbers: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(WatchFormat.eaten(day))
                .font(.system(.title2, design: .rounded).weight(.bold))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(WT("watch.eaten", energyUnit)).font(.caption2).foregroundStyle(.secondary)
            if !day.calm, day.kcalTarget > 0 {
                Text(day.reached ? WT("watch.reached") : WT("watch.remaining", WatchFormat.remaining(day), energyUnit))
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(day.reached ? accent : .primary)
            }
            Divider().padding(.vertical, 2)
            Text(WT("watch.protein", WatchFormat.protein(day)))
                .font(.footnote)
            if !day.calm, day.proteinTarget > 0 {
                Text(WT("watch.protein.target", WatchFormat.whole(day.proteinTarget)))
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Bestätigung nach dem Senden: ehrlich, dass das iPhone den Eintrag übernimmt.
struct WatchSentView: View {
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill").font(.title).foregroundStyle(accent)
            Text(WT("watch.sent")).font(.headline)
            Text(WT("watch.sent.hint")).font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
    }
}

/// Schnellwert: eigene kcal-Zahl mit der Krone (Schritt 10) oder ±50.
struct WatchQuickKcalView: View {
    @EnvironmentObject private var store: WatchStore
    @State private var value: Double = 400
    @State private var sent = false

    private var unit: String { store.today?.energyUnit ?? "kcal" }

    var body: some View {
        Group {
            if sent {
                WatchSentView()
            } else {
                VStack(spacing: 6) {
                    Text(WatchFormat.whole(value))
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .focusable()
                        .digitalCrownRotation($value, from: 0, through: 9000, by: 10, sensitivity: .medium,
                                              isContinuous: false, isHapticFeedbackEnabled: true)
                    Text(unit).font(.caption).foregroundStyle(.secondary)
                    HStack {
                        Button { value = max(value - 50, 0) } label: { Image(systemName: "minus") }
                        Button { value = min(value + 50, 9000) } label: { Image(systemName: "plus") }
                    }
                    Button(WT("watch.add")) {
                        store.send(WatchEntry(kind: .quickKcal, value: WatchFormat.kcal(fromDisplay: value, unit: unit).rounded()))
                        sent = true
                    }
                    .tint(accent)
                    .disabled(value <= 0)
                }
            }
        }
        .navigationTitle(WT("watch.quick.title"))
    }
}

/// Gewicht eintragen: Krone in Schritten von 0,1 (kg oder lb wie im Profil).
struct WatchWeightView: View {
    @EnvironmentObject private var store: WatchStore
    @State private var value: Double = 0
    @State private var sent = false

    private var unit: String { store.today?.massUnit ?? "kg" }

    var body: some View {
        Group {
            if sent {
                WatchSentView()
            } else {
                VStack(spacing: 6) {
                    Text(value.formatted(.number.precision(.fractionLength(1))))
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .focusable()
                        .digitalCrownRotation($value, from: 20, through: 700, by: 0.1, sensitivity: .low,
                                              isContinuous: false, isHapticFeedbackEnabled: true)
                    Text(unit).font(.caption).foregroundStyle(.secondary)
                    Button(WT("watch.add")) {
                        store.send(WatchEntry(kind: .weight, value: WatchFormat.kg(fromDisplay: value, unit: unit)))
                        sent = true
                    }
                    .tint(accent)
                }
            }
        }
        .navigationTitle(WT("watch.weight.title"))
        .onAppear {
            guard value == 0 else { return }
            let kg = store.today?.lastWeightKg ?? 70
            value = unit == "lb" ? (kg * WatchFormat.poundsPerKg * 10).rounded() / 10 : (kg * 10).rounded() / 10
        }
    }
}

/// Favoriten: gemerkte Portionen vom iPhone. Im Schutzfall nur die Namen (wie „Oft gegessen“ auf dem iPhone).
struct WatchFavoritesView: View {
    @EnvironmentObject private var store: WatchStore

    var body: some View {
        List {
            let favorites = store.today?.favorites ?? []
            if favorites.isEmpty {
                Text(WT("watch.favorites.empty")).font(.footnote).foregroundStyle(.secondary)
            }
            ForEach(favorites) { favorite in
                NavigationLink {
                    WatchPortionView(title: favorite.name, kind: .favorite, refID: favorite.id, favorite: favorite)
                } label: {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(favorite.name).lineLimit(2)
                        if !(store.today?.calm ?? true) && !(store.today?.numberFree ?? false) {
                            Text(WatchFormat.favorite(favorite, factor: 1, unit: store.today?.energyUnit ?? "kcal") + " "
                                 + (store.today?.energyUnit ?? "kcal"))
                                .font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(WT("watch.favorites.title"))
    }
}

/// Tagesverlauf: heutige Einträge mit Uhrzeit; ein Tipp trägt dieselbe Mahlzeit noch einmal ein (Portion wählbar).
struct WatchDayListView: View {
    @EnvironmentObject private var store: WatchStore

    var body: some View {
        List {
            let meals = store.today?.meals ?? []
            if meals.isEmpty {
                Text(WT("watch.day.empty")).font(.footnote).foregroundStyle(.secondary)
            }
            ForEach(meals.reversed()) { meal in
                NavigationLink {
                    WatchPortionView(title: meal.name, kind: .repeatMeal, refID: meal.id, favorite: nil)
                } label: {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(meal.name).lineLimit(2)
                        Text(mealLine(meal))
                            .font(.caption2).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle(WT("watch.day.title"))
    }

    /// Uhrzeit, ohne Schutz-Einschränkung dazu die kcal.
    private func mealLine(_ meal: WatchMeal) -> String {
        let time: String = meal.date.formatted(date: .omitted, time: .shortened)
        if store.today?.numberFree ?? false { return time }
        let unit: String = store.today?.energyUnit ?? "kcal"
        return time + " · " + WatchFormat.meal(meal, unit: unit) + " " + unit
    }
}

/// Portion wählen (½, 1, 1½, 2) und eintragen: für Favoriten und für „Nochmal“ im Tagesverlauf.
struct WatchPortionView: View {
    @EnvironmentObject private var store: WatchStore
    let title: String
    let kind: WatchEntry.Kind
    let refID: String
    let favorite: WatchFavorite?
    @State private var factor: Double = 1
    @State private var sent = false

    private let factors: [Double] = [0.5, 1, 1.5, 2]

    var body: some View {
        Group {
            if sent {
                WatchSentView()
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(title).font(.headline).lineLimit(3)
                        Text(kind == .repeatMeal ? WT("watch.portion.repeat") : WT("watch.portion.favorite"))
                            .font(.caption2).foregroundStyle(.secondary)
                        Picker(WT("watch.portion"), selection: $factor) {
                            ForEach(factors, id: \.self) { f in
                                Text(WT("watch.portion.factor", f.formatted(.number.precision(.fractionLength(0...1))))).tag(f)
                            }
                        }
                        .frame(height: 50)
                        if let favorite, !(store.today?.calm ?? true) && !(store.today?.numberFree ?? false) {
                            let unit = store.today?.energyUnit ?? "kcal"
                            Text(WatchFormat.favorite(favorite, factor: factor, unit: unit) + " " + unit)
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                        Button(WT("watch.add")) {
                            store.send(WatchEntry(kind: kind, refID: refID, factor: factor))
                            sent = true
                        }
                        .tint(accent)
                    }
                }
            }
        }
    }
}
