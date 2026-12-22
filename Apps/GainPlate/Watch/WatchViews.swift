import SwiftUI

/// Kobalt (dunkler Grund der Uhr) wie in der App, GP-0370.
private let accent = Color(red: 0.541, green: 0.635, blue: 1)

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
                    // Paket P7: Essen per Sprache (diktieren, das iPhone schätzt).
                    NavigationLink {
                        WatchVoiceView()
                    } label: {
                        WatchRow(title: WT("p7.watch.voice.title"), subtitle: WT("p7.watch.voice.why"), symbol: "mic")
                    }
                    // GP-0166: kcal-Schnellwert und Gewicht nur ohne Schutz (fehlender Stand = Schutz).
                    if showsNumberEntry {
                        NavigationLink {
                            WatchQuickKcalView()
                        } label: {
                            WatchRow(title: WT("watch.quick.title"), subtitle: WT("watch.quick.why"), symbol: "plus.circle")
                        }
                    }
                    // GP-0164: Favoriten nur mit Namen; im Schutzfall und zahlenarm vorerst ausgeblendet.
                    if store.today?.showsFavorites ?? false {
                        NavigationLink {
                            WatchFavoritesView()
                        } label: {
                            WatchRow(title: WT("watch.favorites.title"), subtitle: WT("watch.favorites.why"), symbol: "star")
                        }
                    }
                    NavigationLink {
                        WatchDayListView()
                    } label: {
                        WatchRow(title: WT("watch.day.title"), subtitle: WT("watch.day.why"), symbol: "list.bullet")
                    }
                    if showsNumberEntry {
                        NavigationLink {
                            WatchWeightView()
                        } label: {
                            WatchRow(title: WT("watch.weight.title"), subtitle: WT("watch.weight.why"), symbol: "scalemass")
                        }
                    }
                }
                // Paket P7: Wasser, nur wenn auf dem iPhone eingeschaltet (nie im Schutzfall).
                if store.today?.waterOn == true {
                    Section {
                        WatchWaterRow(showsCount: store.today?.showsGlassCount ?? false)
                    }
                }
                if store.waiting > 0 {
                    Section {
                        Label(WT("watch.waiting", store.waiting), systemImage: "iphone")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Kalorama")
        }
        .onAppear { store.refreshWaiting() }
    }

    private var showsNumberEntry: Bool { store.today?.showsNumberEntry ?? false }
}

/// GP-0166: Statt einer Zahleneingabe im Schutzfall (falls die Seite noch offen war, als der Schutz kam).
struct WatchGuardedNote: View {
    var body: some View {
        Text(WT("prot4.watch.calm"))
            .font(.footnote).foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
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
        if !day.showsDayNumbers {
            // GP-0166: zahlenarm, Schutzfall oder `calm` (Schutzprüfung der App): Mahlzeiten statt Zahlen.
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
    var hint: String = WT("watch.sent.hint")

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill").font(.title).foregroundStyle(accent)
            Text(WT("watch.sent")).font(.headline)
            Text(hint).font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
    }
}

// MARK: - Paket P7: Essen per Sprache und Wasser

/// Essen per Sprache: Die Uhr nimmt die Beschreibung auf (Diktat der Uhr, über das Eingabefeld), schickt nur den Text
/// ans eigene iPhone, und GainPlate auf dem iPhone schätzt ihn wie eine getippte Beschreibung. Die Uhr selbst sendet
/// nichts ins Netz.
struct WatchVoiceView: View {
    @EnvironmentObject private var store: WatchStore
    @State private var text = ""
    @State private var sent = false
    @State private var notReady = false

    private var canSend: Bool { !WatchEntry.cleanedText(text).isEmpty }

    var body: some View {
        Group {
            if sent {
                WatchSentView(hint: WT("p7.watch.voice.sent"))
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(WT("p7.watch.voice.hint")).font(.caption2).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        TextField(WT("p7.watch.voice.placeholder"), text: $text)
                            .onChange(of: text) { _, new in
                                if new.count > WatchEntry.maxTextLength { text = String(new.prefix(WatchEntry.maxTextLength)) }
                                notReady = false
                            }
                        if canSend {
                            Text(text).font(.footnote).lineLimit(5)
                        }
                        Button(WT("p7.watch.voice.send")) {
                            guard let entry = WatchEntry.voice(text) else { return }
                            if store.send(entry) { sent = true } else { notReady = true }
                        }
                        .tint(accent)
                        .disabled(!canSend)
                        if notReady {
                            Text(WT("p7.watch.notReady")).font(.caption2).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Text(WT("p7.watch.voice.privacy")).font(.caption2).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .navigationTitle(WT("p7.watch.voice.title"))
    }
}

/// Wasser: heute in Gläsern und „+1 Glas“. Ohne Ziel und ohne Aufforderung, wie auf dem iPhone.
/// GP-0164: Zahlenarm nur „+1 Glas“, ohne „Heute 3 Gläser“.
struct WatchWaterRow: View {
    @EnvironmentObject private var store: WatchStore
    var showsCount: Bool = true
    @State private var taps = 0

    var body: some View {
        Button {
            if store.addGlass() { taps += 1 }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "drop.fill").foregroundStyle(accent)
                VStack(alignment: .leading, spacing: 1) {
                    Text(WT("p7.watch.water.add")).font(.body)
                    if showsCount {
                        Text(WT("p7.watch.water.today", store.shownGlasses))
                            .font(.caption2).foregroundStyle(.secondary).monospacedDigit()
                    }
                }
            }
        }
        .sensoryFeedback(.success, trigger: taps)
        .accessibilityHint(showsCount ? WT("p7.watch.water.today", store.shownGlasses) : "")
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
            } else if !(store.today?.showsNumberEntry ?? false) {
                WatchGuardedNote()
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
            } else if !(store.today?.showsNumberEntry ?? false) {
                WatchGuardedNote()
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
            // GP-0166: Im Schutzfall keine Zahl vorschlagen (die Seite zeigt dann ohnehin keine Eingabe).
            guard value == 0, store.today?.showsNumberEntry ?? false else { return }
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
            // GP-0164: Im Schutzfall und zahlenarm keine Namen, also keine Favoriten (auch wenn ein älteres iPhone sie schickt).
            let favorites = (store.today?.showsFavorites ?? false) ? (store.today?.favorites ?? []) : []
            if favorites.isEmpty {
                Text(WT("watch.favorites.empty")).font(.footnote).foregroundStyle(.secondary)
            }
            ForEach(favorites) { favorite in
                NavigationLink {
                    WatchPortionView(title: favorite.name, kind: .favorite, refID: favorite.id, favorite: favorite)
                } label: {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(favorite.name).lineLimit(2)
                        if !(store.today?.isGuarded ?? true) {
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
                    WatchPortionView(title: mealTitle(meal), kind: .repeatMeal, refID: meal.id, favorite: nil)
                } label: {
                    if showsNames {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(meal.name).lineLimit(2)
                            Text(mealLine(meal))
                                .font(.caption2).foregroundStyle(.secondary)
                        }
                    } else {
                        Text(mealTitle(meal)).lineLimit(2)
                    }
                }
            }
        }
        .navigationTitle(WT("watch.day.title"))
    }

    /// GP-0164: Im Schutzfall und zahlenarm ohne Mahlzeitnamen (vorerst, wie bei den Widgets); „Nochmal“ bleibt.
    private var showsNames: Bool { store.today?.showsMealNames ?? false }

    /// Name der Mahlzeit, ohne Namen „Mahlzeit um 12:30“.
    private func mealTitle(_ meal: WatchMeal) -> String {
        guard showsNames else { return WT("gp164.watch.meal.at", meal.date.formatted(date: .omitted, time: .shortened)) }
        return meal.name
    }

    /// Uhrzeit, ohne Schutz-Einschränkung dazu die kcal.
    private func mealLine(_ meal: WatchMeal) -> String {
        let time: String = meal.date.formatted(date: .omitted, time: .shortened)
        if store.today?.isGuarded ?? true { return time }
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
                        if let favorite, !(store.today?.isGuarded ?? true) {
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
