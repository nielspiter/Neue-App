import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis: oben das beste Gericht, darunter auf dem Tisch das Foto der Karte und davor die weiße Karte mit
/// drei Gerichten. Ein Knopf bestellt: Er merkt die Wahl und öffnet die Bestellkarte.
struct MenuResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let image: UIImage
    let analysis: MenuAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true`, wenn ein Gericht gewählt wurde.
    let onDone: (Bool) -> Void

    @Environment(\.colorScheme) private var schema

    private enum Ziel: Hashable { case alleGerichte }

    /// Bildschirmfoto „alle Gerichte“ (`-shotAllDishes YES`): Liste gleich offen.
    @State private var path: [Ziel] = UserDefaults.standard.bool(forKey: "shotAllDishes") ? [.alleGerichte] : []
    @State private var visit: Visit?
    @State private var selectedRank = 1
    @State private var orderCard: OrderCard?
    @State private var renaming = false
    @State private var nameDraft = ""
    @State private var restaurantName = ""
    @State private var appeared = false
    @State private var straightPhoto: UIImage?
    @State private var showsPhoto = false
    @State private var profile = DinerProfile(answers: OnboardingStore.load())

    private var photo: UIImage { straightPhoto ?? image }
    private var selected: TopDish? { analysis.top.first { $0.rank == selectedRank } ?? analysis.top.first }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if analysis.isUsable { content } else { problem }
            }
            .seitengrund()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Ziel.self) { _ in
                AllDishesView(analysis: analysis, onRetake: onRetake)
            }
        }
        .tint(Farbe.tinte)
        .onAppear {
            saveVisit()
            // Bildschirmfoto der Bestellkarte (`-shotOrder YES`): bestellt gleich das erste Gericht.
            if UserDefaults.standard.bool(forKey: "shotOrder"), let selected {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { order(selected) }
            }
        }
        .task { straightPhoto = await Fotolage.gerade(image) }
        .fullScreenCover(item: $orderCard) { card in
            WaiterCardView(card: card) { orderCard = nil }
        }
        .sheet(isPresented: $showsPhoto) { KartenfotoView(image: photo) }
        .restaurantUmbenennen($renaming, name: $nameDraft, onSave: rename)
    }

    // MARK: Ergebnis

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                table
                notes
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { orderBar }
        .onAppear {
            withAnimation(wenigBewegung ? Animation.easeOut(duration: 0.2) : Animation.easeOut(duration: 0.5).delay(0.35)) { appeared = true }
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T(selectedRank == 1 ? "result.bestToday" : "result.alternative")).font(.body).foregroundStyle(Farbe.neben)
                Text(selected?.dish ?? "")
                    .schrift(30, .semibold, .title)
                    .foregroundStyle(Farbe.tinte)
                    .lineLimit(3)
                    .minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            SchliessenKnopf { onDone(visit?.chosenRank != nil) }
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 18)
    }

    /// Foto auf dem Tuch, davor die weiße Karte.
    private var table: some View {
        card
            .padding(.horizontal, 22)
            .padding(.vertical, 20)
            .tischkarte()
            .offset(y: appeared || wenigBewegung ? 0 : 260)
            .opacity(appeared ? 1 : 0)
            .padding(.horizontal, 20)
            .padding(.top, 54)
            .padding(.bottom, 18)
            .background(alignment: .topTrailing) {
                Button { showsPhoto = true } label: {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 214, height: 334, alignment: .top)
                        // Dunkel blendet weißes Papier hinter der dunklen Karte.
                        .overlay { Color.black.opacity(schema == .dark ? 0.4 : 0) }
                        .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
                        .contentShape(Rectangle())
                        .background { RoundedRectangle(cornerRadius: 3).fill(.white).shadow(color: Farbe.schatten.opacity(0.28), radius: 13, y: 9) }
                        .rotationEffect(.degrees(4))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("result.photo"))
                .padding(.top, 14)
                // So liegt die Preisspalte ganz unter der Karte.
                .padding(.trailing, 18)
            }
            .background { Tischtuch() }
            .clipped()
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                nameDraft = restaurantName
                renaming = true
            } label: {
                HStack(spacing: 8) {
                    Text(restaurantName.isEmpty ? T("place.unknown") : restaurantName)
                        .font(.title2.weight(.semibold))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Image(systemName: "pencil").font(.subheadline).foregroundStyle(Farbe.neben)
                }
                .foregroundStyle(Farbe.tinte)
                .frame(minHeight: 32)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("result.rename.title"))
            Text(subtitle).font(.subheadline).foregroundStyle(Farbe.neben).padding(.bottom, 8)
            GerichteListe(analysis: analysis, allergies: profile.allergies, selectedRank: $selectedRank)
            if !analysis.avoid.isEmpty {
                Haarlinie().padding(.vertical, 10)
                Text(T("result.avoid")).font(.body.weight(.semibold)).foregroundStyle(Farbe.tinte)
                Text(analysis.avoid.map(\.dish).joined(separator: ", ")).font(.body).foregroundStyle(Farbe.neben)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Haarlinie().padding(.top, 12)
            Button { path.append(.alleGerichte) } label: { Zeile(titel: T("result.all", max(analysis.dishesRead.count, analysis.top.count))) }
                .buttonStyle(.plain)
        }
    }

    private var subtitle: String {
        let count = T("result.count", analysis.top.count, max(analysis.dishesRead.count, analysis.top.count))
        return analysis.restaurant.cuisine.isEmpty ? count : analysis.restaurant.cuisine + ", " + count
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !analysis.allergenNote.isEmpty { Text(analysis.allergenNote) }
            Text(T("result.allergen.ask"))
            if !analysis.tip.isEmpty { Text(analysis.tip) }
            Text(T("result.estimate"))
            if isDemo { DemoPill() }
        }
        .font(.subheadline)
        .foregroundStyle(Farbe.neben)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var orderBar: some View {
        Button {
            if let selected { order(selected) }
        } label: {
            Text(selected?.buttonName.map { T("result.order", $0) } ?? T("result.order.plain"))
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
        }
        .buttonStyle(.primary)
        .accessibilityIdentifier("result.order")
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(Farbe.grund.ignoresSafeArea(edges: .bottom))
    }

    // MARK: Nichts Brauchbares

    private var problem: some View {
        let nothingFits = analysis.hasNoFittingDish
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 12) {
                    Seitentitel(titel: T(nothingFits ? "result.nofit.title" : "result.none.title"))
                    SchliessenKnopf { onDone(false) }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 8)
                Tischtuch()
                    .frame(height: 300)
                    .overlay {
                        Image(uiImage: photo)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 240, maxHeight: 240)
                            .shadow(color: Farbe.schatten.opacity(0.28), radius: 13, y: 9)
                            .accessibilityHidden(true)
                    }
                    .padding(.top, 10)
                VStack(alignment: .leading, spacing: 14) {
                    if nothingFits {
                        Text(T("result.nofit.body"))
                        ForEach(analysis.avoid, id: \.self) { Text($0.dish + ": " + $0.reason).foregroundStyle(Farbe.neben) }
                    } else {
                        Text(analysis.tip.isEmpty ? T("result.none.body") : analysis.tip)
                    }
                    Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
                }
                .font(.body)
                .foregroundStyle(Farbe.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    // MARK: Aktionen

    /// Der Beispielsatz fragt nur nach Nüssen, ein echter nach den eingestellten Allergien.
    private var askedAllergies: [Restriction] { isDemo ? DemoMenu.askedAllergies : profile.allergies }

    private func saveVisit() {
        guard visit == nil, analysis.isUsable else { return }
        let new = Visit(analysis: analysis, goal: profile.goal, photo: ImagePrep.thumbnailJPEG(image), askedAllergies: askedAllergies)
        context.insert(new)
        try? context.save()
        visit = new
        restaurantName = new.restaurantName
        Achievements.evaluate(context: context, badges: badges)
    }

    private func order(_ dish: TopDish) {
        guard let visit else { return }
        if visit.chosenRank == nil { core.notePositiveMoment() }
        visit.choose(dish)
        visit.usedWaiterCard = true
        try? context.save()
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges)
        orderCard = visit.orderCard(for: dish, allergies: profile.allergies)
    }

    private func rename() {
        restaurantName = nameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        visit?.restaurantName = restaurantName
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}

/// Das Foto der Karte groß, zum Nachlesen.
struct KartenfotoView: View {
    @Environment(\.dismiss) private var dismiss
    let image: UIImage

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                SchliessenKnopf { dismiss() }
            }
            .padding(16)
            ScrollView([.vertical, .horizontal]) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .containerRelativeFrame(.horizontal) { breite, _ in breite * 1.5 }
                    .accessibilityLabel(T("result.photo"))
            }
        }
        .seitengrund()
    }
}
