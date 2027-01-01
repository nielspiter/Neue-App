import SwiftUI
import SwiftData
import PhotoCore

/// Restaurants: der letzte Besuch als gedeckter Platz, die übrigen als Zeilen mit ihrem Teller.
struct PlacesView: View {
    @Query(sort: \Visit.date, order: .reverse) private var visits: [Visit]
    @State private var profile = DinerProfile(answers: OnboardingStore.load())
    /// Nur Bildschirmfotos (`-startTab places -shotVisit YES`): letzter Besuch gleich offen.
    @State private var shotVisit = false
    @State private var shotShown = false
    let onScan: () -> Void

    private var places: [PlaceSummary] { MenuInsights.places(visits) }
    private var unnamed: [Visit] { visits.filter { MenuInsights.placeKey($0.restaurantName).isEmpty } }

    private func visits(of place: PlaceSummary) -> [Visit] {
        visits.filter { MenuInsights.placeKey($0.restaurantName) == place.key }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if visits.isEmpty { empty } else { list }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .weicheUnterkante()
            .seitengrund()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $shotVisit) {
                if let visit = visits.first { VisitDetailView(visit: visit) }
            }
            .onAppear {
                profile = DinerProfile(answers: OnboardingStore.load())
                guard !shotShown else { return }
                shotShown = true
                shotVisit = UserDefaults.standard.bool(forKey: "shotVisit")
            }
        }
    }

    @ViewBuilder private var empty: some View {
        Seitentitel(titel: T("places.empty.title"), satz: T("places.empty.body"))
        Tischtuch()
            .frame(height: 220)
            .overlay { Teller(durchmesser: 150) { EmptyView() }.accessibilityHidden(true) }
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.vertical, 20)
        Button(T("scan.button"), action: onScan).buttonStyle(.primary)
    }

    @ViewBuilder private var list: some View {
        Seitentitel(titel: T("tab.places"), satz: T("places.legend")).padding(.bottom, 14)
        if let first = places.first {
            NavigationLink { PlaceDetailView(placeKey: first.key) } label: {
                GedeckterPlatz(place: first, visits: visits(of: first), profile: profile)
            }
            .buttonStyle(.plain)
            .padding(.bottom, 12)
        }
        ForEach(places.dropFirst()) { place in
            Haarlinie()
            link(place)
        }
        if !unnamed.isEmpty {
            Haarlinie()
            Text(T("places.unnamed")).font(.title3.weight(.semibold)).foregroundStyle(Farbe.tinte)
                .padding(.top, 18)
                .accessibilityAddTraits(.isHeader)
            ForEach(unnamed) { visit in
                NavigationLink { VisitDetailView(visit: visit) } label: { BesuchZeile(title: visit.displayName, visit: visit) }
                    .buttonStyle(.plain)
                Haarlinie()
            }
        }
        if visits.contains(where: { $0.beispielbild(profile) != nil }) {
            Text(T("bild.hinweis")).font(.footnote).foregroundStyle(Farbe.neben)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
        }
    }

    /// Ein einziger Besuch ohne Wahl öffnet gleich den Besuch („Was hattest du?“), sonst das Restaurant.
    @ViewBuilder private func link(_ place: PlaceSummary) -> some View {
        let all = visits(of: place)
        if let last = all.first {
            NavigationLink {
                if all.count == 1 { VisitDetailView(visit: last) } else { PlaceDetailView(placeKey: place.key) }
            } label: { BesuchZeile(title: place.name, visit: last) }
                .buttonStyle(.plain)
        }
    }
}

/// Das letzte Restaurant: Name, Tag und Gericht, darunter der Platz mit dem Teller von dort. Der Hinweis zum Bild steht unten auf der Seite.
private struct GedeckterPlatz: View {
    @Environment(\.heute) private var heute
    let place: PlaceSummary
    let visits: [Visit]
    let profile: DinerProfile

    /// Das zuletzt dort gewählte Gericht.
    private var gewaehlt: Visit? { visits.first { $0.chosenRank != nil } }

    private var when: String {
        let day = MenuInsights.dayText(place.lastVisit, now: max(heute ?? .distantPast, CoreClock.now))
        return visits.count > 1 ? T("places.when", day, visits.count) : day
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(place.name).font(.title3.weight(.semibold)).foregroundStyle(Farbe.tinte)
                    Text(when).font(.body).foregroundStyle(Farbe.neben)
                    if let gewaehlt {
                        Text(gewaehlt.plateName).font(.body).foregroundStyle(Farbe.tinte)
                    } else {
                        Text(T("visit.notChosen")).underline().foregroundStyle(Farbe.tinte)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Pfeil()
            }
            if let gewaehlt { platz(gewaehlt) }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Das Tuch reicht wie auf den anderen Seiten von Rand zu Rand.
    private func platz(_ visit: Visit) -> some View {
        Tischtuch()
            .frame(height: Tischmass.hoehe)
            .overlay {
                ZStack {
                    Besteck(durchmesser: 168)
                    Speiseteller(bild: visit.beispielbild(profile), durchmesser: 168, worte: [visit.plateName])
                }
            }
            .clipped()
            .padding(.horizontal, -24)
            .accessibilityHidden(true)
    }
}

/// Zeile für einen Besuch: Teller, Name und Tag, darunter das Gericht.
struct BesuchZeile: View {
    @Environment(\.heute) private var heute
    @Environment(\.dynamicTypeSize) private var schriftgrad
    @State private var profile = DinerProfile(answers: OnboardingStore.load())
    let title: String
    let visit: Visit

    private var dish: String {
        guard visit.chosenRank != nil else { return T("visit.notChosen") }
        let name = visit.plateName
        return visit.tasteRaw == "liked" ? T("visit.liked", name) : name
    }

    var body: some View {
        HStack(spacing: 14) {
            if !schriftgrad.isAccessibilitySize { Speiseteller(bild: visit.beispielbild(profile), durchmesser: 56) }
            VStack(alignment: .leading, spacing: 2) {
                if schriftgrad.isAccessibilitySize {
                    name
                    day
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        name
                        Spacer(minLength: 0)
                        day.fixedSize()
                    }
                }
                Text(dish)
                    .underline(visit.chosenRank == nil)
                    .foregroundStyle(visit.chosenRank == nil ? Farbe.tinte : Farbe.neben)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Pfeil()
        }
        .font(.body)
        .multilineTextAlignment(.leading)
        .padding(.vertical, 10)
        .frame(minHeight: 78)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var name: some View { Text(title).fontWeight(.semibold).foregroundStyle(Farbe.tinte) }
    private var day: some View { Text(MenuInsights.dayText(visit.date, now: max(heute ?? .distantPast, CoreClock.now))).font(.subheadline).foregroundStyle(Farbe.neben) }
}

/// Ein Restaurant: Lieblingsgericht, Zahlen und alle Besuche.
struct PlaceDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Visit.date, order: .reverse) private var allVisits: [Visit]
    let placeKey: String

    private var visits: [Visit] { allVisits.filter { MenuInsights.placeKey($0.restaurantName) == placeKey } }
    private var showsPictures: Bool {
        let profile = DinerProfile(answers: OnboardingStore.load())
        return visits.contains { $0.beispielbild(profile) != nil }
    }

    var body: some View {
        let place = MenuInsights.places(visits).first
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Seitentitel(titel: place?.name ?? T("place.unknown"), satz: place?.cuisine.isEmpty == false ? place?.cuisine : nil)
                    .padding(.bottom, 18)
                if let favourite = place?.favourite { favouritePlate(favourite).padding(.bottom, 18) }
                VStack(spacing: 10) {
                    Speisezeile(name: T("place.stat.visits"), wert: "\(visits.count)")
                    if let fit = MenuInsights.averageFit(visits) {
                        Speisezeile(name: T("place.stat.fit"), wert: MenuInsights.fitWord(fit).lowercasedFirst)
                    }
                }
                .foregroundStyle(Farbe.tinte)
                .padding(.bottom, 18)
                ForEach(visits) { visit in
                    Haarlinie()
                    NavigationLink { VisitDetailView(visit: visit) } label: {
                        BesuchZeile(title: visit.date.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguageChoice.locale, calendar: TextLanguage.calendar)), visit: visit)
                    }
                    .buttonStyle(.plain)
                }
                if showsPictures {
                    Text(T("bild.hinweis")).font(.footnote).foregroundStyle(Farbe.neben)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .seitengrund()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        // Letzter Besuch gelöscht oder umbenannt: Dieses Restaurant gibt es nicht mehr.
        .onChange(of: visits.isEmpty) { _, isEmpty in if isEmpty { dismiss() } }
    }

    /// Das Gericht, das man hier am häufigsten nimmt, auf seinem Teller.
    private func favouritePlate(_ dish: String) -> some View {
        let profile = DinerProfile(answers: OnboardingStore.load())
        let bild = visits.first { $0.chosenDish == dish }?.beispielbild(profile)
        return VStack(alignment: .leading, spacing: 14) {
            Speiseteller(bild: bild, durchmesser: 176, worte: [dish])
                .frame(maxWidth: .infinity)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("place.favourite")).font(.subheadline).foregroundStyle(Farbe.neben)
                Text(dish).font(.body.weight(.semibold)).foregroundStyle(Farbe.tinte).fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Ein Besuch: die Vorschläge von damals, nachträglich wählen oder die Bestellkarte zeigen.
struct VisitDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    let visit: Visit
    /// Gericht, das beim Öffnen ausgewählt ist, solange noch nichts gewählt wurde.
    var startRank = 1

    @State private var selectedRank = 1
    /// Nur beim ersten Öffnen vorwählen: Zurück von „Alle Gerichte“ bleibt das selbst angetippte Gericht stehen.
    @State private var vorgewaehlt = false
    @State private var orderCard: OrderCard?
    @State private var confirmDelete = false
    @State private var renaming = false
    @State private var nameDraft = ""
    @State private var showsPhoto = false
    @State private var profile = DinerProfile(answers: OnboardingStore.load())

    @State private var otherShown = false
    @State private var otherDraft = ""
    /// Sichern hat nicht geklappt: als Fenster, auf der Bestellkarte als Zeile.
    @State private var saveFailed = false
    @State private var kartenNotizFehlt = false

    private var photos: [UIImage] { visit.photos.compactMap(UIImage.init(data:)) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Button {
                    nameDraft = visit.restaurantName
                    renaming = true
                } label: { Seitentitel(titel: visit.displayName, satz: visit.date.formatted(Date.FormatStyle(date: .complete, time: .shortened, locale: AppLanguageChoice.locale, calendar: TextLanguage.calendar))) }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("result.rename.title"))
                if let analysis = visit.analysis, !analysis.top.isEmpty { choice(analysis) }
                if !visit.chosenDish.isEmpty { taste }
                if visit.photo != nil {
                    Button(T("result.photo")) { showsPhoto = true }.buttonStyle(.secondary)
                }
                Text(T("result.estimate")).font(.subheadline).foregroundStyle(Farbe.neben)
                Button(T("visit.delete"), role: .destructive) { confirmDelete = true }
                    .font(.body)
                    .frame(minHeight: 44)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .seitengrund()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .onAppear {
            if !vorgewaehlt {
                vorgewaehlt = true
                selectedRank = max(visit.chosenRank ?? startRank, 1)
            }
            profile = DinerProfile(answers: OnboardingStore.load())
        }
        .fullScreenCover(item: $orderCard) { card in
            WaiterCardView(card: card, gemerkt: !kartenNotizFehlt) { orderCard = nil }
        }
        .sheet(isPresented: $showsPhoto) {
            KartenfotoView(images: photos)
        }
        .restaurantUmbenennen($renaming, name: $nameDraft) {
            visit.umbenennen(nameDraft)
            save()
        }
        .alert(T("visit.other"), isPresented: $otherShown) {
            TextField(T("visit.other.placeholder"), text: $otherDraft)
            Button(T("common.save")) {
                let name = otherDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !name.isEmpty else { return }
                visit.chooseOther(String(name.prefix(80)))
                save()
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .confirmationDialog(T("visit.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("visit.delete"), role: .destructive, action: delete)
        }
        .saveAlert($saveFailed)
    }

    private func choice(_ analysis: MenuAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            GerichteListe(analysis: analysis, profile: visit.person(profile), selectedRank: $selectedRank)
            if let dish = analysis.top.first(where: { $0.rank == selectedRank }) {
                if visit.chosenRank == dish.rank {
                    Label(T("dish.chosen"), systemImage: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Farbe.tinte)
                    Button(T("result.sentence")) { showWaiter(dish) }.buttonStyle(.primary)
                } else {
                    Button(T("dish.choose")) { choose(dish) }.buttonStyle(.primary)
                    Button(T("result.sentence")) { showWaiter(dish) }.buttonStyle(.secondary)
                }
            }
            // Der Satz allein ist noch keine Wahl für immer: zurücknehmen oder etwas anderes eintragen.
            VStack(alignment: .leading, spacing: 0) {
                if visit.chosenRank == 0 { Speisezeile(name: visit.chosenDish, wert: T("dish.chosen")).padding(.vertical, 10) }
                Button {
                    otherDraft = visit.chosenRank == 0 ? visit.chosenDish : ""
                    otherShown = true
                } label: { Zeile(titel: T("visit.other"), pfeil: false) }
                if visit.chosenRank != nil {
                    Haarlinie()
                    Button {
                        visit.clearChoice()
                        save()
                    } label: { Zeile(titel: T("visit.undo"), pfeil: false) }
                }
            }
            .buttonStyle(.plain)
            if !analysis.dishesRead.isEmpty {
                NavigationLink { AllDishesView(analysis: analysis, profile: visit.person(profile), photos: [], onRetake: nil) } label: { Zeile(titel: T("result.all", analysis.dishesRead.count)) }
                    .buttonStyle(.plain)
            }
        }
    }

    // MARK: Hat es geschmeckt? Fließt in die nächste Empfehlung.

    private var taste: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("taste.question", visit.plateName)).font(.title3.weight(.semibold)).foregroundStyle(Farbe.tinte)
            ForEach(["liked", "disliked"], id: \.self) { tasteRow($0) }
            Text(T("taste.footer")).font(.subheadline).foregroundStyle(Farbe.neben)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func tasteRow(_ value: String) -> some View {
        let isOn = visit.tasteRaw == value
        return Button {
            Haptics.tick()
            visit.tasteRaw = isOn ? "" : value
            if !context.keep() { saveFailed = true }
        } label: {
            HStack(spacing: 12) {
                Wahlkreis(an: isOn)
                Text(T(value == "liked" ? "taste.liked" : "taste.disliked")).font(.body).foregroundStyle(Farbe.tinte)
                Spacer(minLength: 0)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    // MARK: Aktionen

    private func choose(_ dish: TopDish) {
        if visit.chosenRank != dish.rank { visit.tasteRaw = "" }
        visit.choose(dish)
        Haptics.success()
        save()
    }

    private func showWaiter(_ dish: TopDish) {
        visit.usedWaiterCard = true
        if visit.chosenRank == nil { visit.choose(dish) }
        // Die Karte muss in jedem Fall aufgehen (Nachfrage zur Allergie); ein Fenster darunter wäre nicht zu sehen.
        kartenNotizFehlt = !context.keep()
        Achievements.evaluate(context: context, badges: badges)
        orderCard = visit.orderCard(for: dish, profile: profile)
    }

    private func save() {
        if !context.keep() { saveFailed = true }
        Achievements.evaluate(context: context, badges: badges)
    }

    private func delete() {
        // Erst zurück, dann löschen: so zeigt keine Ansicht mehr den gelöschten Besuch.
        let doomed = visit
        dismiss()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            context.remove { $0.delete(doomed) }
        }
    }
}
