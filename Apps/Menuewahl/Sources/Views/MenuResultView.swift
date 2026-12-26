import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis: das beste Gericht auf einem großen Teller, die übrigen Vorschläge als kurze Zeilen darunter.
/// Tippt man eine an, kommt sie auf den Teller. Ein Knopf zeigt den Satz: Er merkt die Wahl und öffnet die Bestellkarte.
/// „Lieber nicht“, das Foto und die ganze Karte liegen eine Seite tiefer.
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

    @Environment(\.dynamicTypeSize) private var schriftgrad
    @ScaledMetric(relativeTo: .title) private var titelGroesse: CGFloat = 30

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
    @State private var showsMore = false
    @State private var profile = DinerProfile(answers: OnboardingStore.load())

    private var photo: UIImage { straightPhoto ?? image }
    private var isLarge: Bool { schriftgrad.isAccessibilitySize }
    private var rand: CGFloat { isLarge ? 20 : 24 }
    private var selected: TopDish? { analysis.top.first { $0.rank == selectedRank } ?? analysis.top.first }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if analysis.isUsable { content } else { problem }
            }
            .seitengrund()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Ziel.self) { _ in
                AllDishesView(analysis: analysis, photo: photo, onRetake: onRetake)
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
        .restaurantUmbenennen($renaming, name: $nameDraft, onSave: rename)
    }

    // MARK: Ergebnis

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                if let selected {
                    table(selected)
                    reason(selected)
                }
                rows
                notes
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { orderBar }
        .onAppear {
            withAnimation(wenigBewegung ? Animation.easeOut(duration: 0.2) : Animation.easeOut(duration: 0.5).delay(0.35)) { appeared = true }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    if !isLarge {
                        Text(T(selectedRank == 1 ? "result.bestToday" : "result.alternative")).font(.body).foregroundStyle(Farbe.neben)
                    }
                    title(selected?.dish ?? "")
                    // In größter Schrift stünde der Preis sonst erst unter dem Teller.
                    if isLarge, let selected, let preis = MenuInsights.priceText(selected.price, currency: analysis.currency) {
                        Text(preis).font(.body.weight(.medium)).monospacedDigit().foregroundStyle(Farbe.tinte)
                            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                SchliessenKnopf { onDone(visit?.chosenRank != nil) }
            }
            // Allergien stehen über allen Gerichten, im selben Satz wie das Lob.
            if let selected, !profile.allergies.isEmpty {
                Warnzeile(text: selected.verdict(asking: profile.allergies))
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
        }
        .padding(.horizontal, rand)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }

    /// Titel neben dem Schließen-Knopf; bei größter Schrift so klein, dass kein Wort bricht und der Teller im Bild bleibt.
    private func title(_ text: String) -> some View {
        let breite = UIScreen.main.bounds.width - 2 * rand - 56
        let groesse = Tellertext.passend(text, groesse: min(titelGroesse, 44) * (text.count > 48 ? 0.8 : 1), breite: breite)
        return Text(text)
            .font(.system(size: groesse, weight: .semibold))
            .tracking(-0.012 * groesse)
            .foregroundStyle(Farbe.tinte)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// Der Teller mit einem Beispielbild zur Art des Gerichts; ohne passendes Bild mit den Zutaten aus dem Namen.
    private func table(_ dish: TopDish) -> some View {
        let durchmesser: CGFloat = isLarge ? 200 : 236
        let bild = dish.beispielbild(profile)
        return Tischtuch()
            .frame(height: durchmesser + 28)
            .overlay {
                ZStack {
                    Besteck(durchmesser: durchmesser)
                    Speiseteller(bild: bild, durchmesser: durchmesser, worte: dish.lesbareZutaten)
                }
                .offset(y: appeared || wenigBewegung ? 0 : 24)
                .opacity(appeared ? 1 : 0)
            }
            .overlay(alignment: .bottom) { if bild != nil { Bildschild().padding(.bottom, 8) } }
            .clipped()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(bild.map { T("bild.a11y", $0.zutaten) } ?? dish.lesbareZutaten.joined(separator: ", "))
    }

    /// Name wie gedruckt und Preis, darunter die Eigenschaften; der Rest einen Tipp tiefer. Was oft drin ist, aber nicht auf der Karte steht, bleibt sichtbar.
    private func reason(_ dish: TopDish) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Button { withAnimation(.easeInOut(duration: 0.2)) { showsMore.toggle() } } label: {
                printedLine(dish)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T(showsMore ? "dish.less" : "dish.more"))
            if showsMore { GerichtDetails(dish: dish, tippsAb: 1) }
            if !dish.watchOut.isEmpty {
                Warnzeile(text: T("dish.watch", dish.watchOut.joined(separator: ", "))).padding(.bottom, 12)
            }
        }
        .padding(.horizontal, rand)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    private func printedLine(_ dish: TopDish) -> some View {
        let price = isLarge ? nil : MenuInsights.priceText(dish.price, currency: analysis.currency)
        // Das Lob steht mit der Allergie schon oben, sonst gehört es hierher.
        let satz = profile.allergies.isEmpty ? dish.summary : dish.traits
        return VStack(alignment: .leading, spacing: 2) {
            // Der Pfeil steht in der zweiten Zeile, damit alle Preise der Seite in einer Spalte stehen.
            Speisezeile(name: dish.showsOriginal ? dish.originalName : satz, wert: price)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(dish.showsOriginal ? satz : T(showsMore ? "dish.less" : "dish.more")).font(.body).foregroundStyle(Farbe.neben)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Pfeil(symbol: showsMore ? "chevron.up" : "chevron.down")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Nur Alternativen haben ein Bild: Dann steht der Hinweis bei ihnen, sonst trägt ihn der große Teller.
    private var hintsAtOthers: Bool {
        guard let selected, selected.beispielbild(profile) == nil else { return false }
        return analysis.top.contains { $0.beispielbild(profile) != nil }
    }

    private var hasPictures: Bool { analysis.top.contains { $0.beispielbild(profile) != nil } }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(analysis.top.filter { $0.rank != selected?.rank }) { dish in
                Haarlinie()
                otherDish(dish)
            }
            if hintsAtOthers {
                Text(T("bild.hinweis")).font(.footnote).foregroundStyle(Farbe.neben)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 10)
            }
            Haarlinie()
            Button { path.append(.alleGerichte) } label: { Zeile(titel: T("result.all", max(analysis.dishesRead.count, analysis.top.count))) }
            // Kein Strich davor: Er läge direkt über dem der Knopfleiste. Der Abstand trennt genug.
            Spacer().frame(height: 24)
            Button {
                nameDraft = restaurantName
                renaming = true
            } label: {
                Zeile(titel: restaurantName.isEmpty ? T("place.unknown") : restaurantName, wert: T("table.edit"), wertIstAktion: true, pfeil: false)
            }
            .accessibilityHint(T("result.rename.title"))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, rand)
    }

    private func otherDish(_ dish: TopDish) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.easeInOut(duration: 0.25)) {
                selectedRank = dish.rank
                showsMore = false
            }
        } label: {
            HStack(spacing: 12) {
                if !isLarge { Speiseteller(bild: dish.beispielbild(profile), durchmesser: 52) }
                VStack(alignment: .leading, spacing: 1) {
                    Speisezeile(name: dish.buttonName ?? dish.dish, wert: MenuInsights.priceText(dish.price, currency: analysis.currency))
                    Group {
                        if dish.showsOriginal { Text(dish.originalName) }
                        Text(dish.shortReason)
                    }
                    .font(.subheadline)
                    .foregroundStyle(Farbe.neben)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("result.allergen.ask"))
            if hasPictures, !hintsAtOthers { Text(T("bild.hinweis")) }
            Text(T("result.estimate"))
            if isDemo { DemoPill() }
        }
        .font(.subheadline)
        .foregroundStyle(Farbe.neben)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, rand)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var orderBar: some View {
        Button {
            if let selected { order(selected) }
        } label: {
            Text(T(isLarge ? "result.sentence.short" : "result.sentence"))
                .lineLimit(isLarge ? 1 : 2)
                .minimumScaleFactor(0.5)
                .multilineTextAlignment(.center)
        }
        .buttonStyle(.primary)
        .accessibilityLabel(T("result.sentence"))
        .accessibilityIdentifier("result.order")
        .padding(.horizontal, rand)
        .padding(.vertical, 12)
        .background(Farbe.grund.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Haarlinie() }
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
