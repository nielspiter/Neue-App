import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis: das beste Gericht auf einem großen Teller, die übrigen Vorschläge als kurze Zeilen darunter.
/// Tippt man eine an, kommt sie auf den Teller. Ein Knopf zeigt den Satz: Er merkt die Wahl und öffnet die Bestellkarte.
/// Begründung und Bestell-Tipps, „Lieber nicht“, das Foto und die ganze Karte liegen eine Seite tiefer.
struct MenuResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    /// Alle Seiten der Karte, die erste zuerst.
    let images: [UIImage]
    let analysis: MenuAnalysis
    let isDemo: Bool
    /// Besuch derselben Karte, den dieses Ergebnis ersetzt.
    var replaces: Visit?
    /// Karte neu fotografieren; mit dem gespeicherten Besuch, falls es einen gibt.
    let onRetake: (Visit?) -> Void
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
    /// Sichern hat nicht geklappt: als Fenster, auf der Bestellkarte als Zeile.
    @State private var saveFailed = false
    @State private var kartenNotizFehlt = false
    @State private var nameDraft = ""
    @State private var restaurantName = ""
    @State private var appeared = false
    @State private var straightPhotos: [UIImage]?
    /// Das gespeicherte Profil; `profile` ist es zusammen mit der Notiz an der Kamera.
    @State private var eigenes = DinerProfile(answers: OnboardingStore.load())
    /// „Ins Profil übernehmen“ wurde getippt.
    @State private var uebernommen = false
    /// Einmal gelesen und gemerkt, weil jede Zeile danach fragt.
    @State private var gemerkt: DinerProfile?
    private var profile: DinerProfile { gemerkt ?? gelesen }
    private var gelesen: DinerProfile { eigenes.fuer(analysis, damals: eigenes.allergies) }

    private var photos: [UIImage] { straightPhotos ?? images }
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
                AllDishesView(analysis: analysis, profile: profile, photos: photos, onRetake: { onRetake(visit) })
            }
        }
        .tint(Farbe.tinte)
        .onAppear {
            gemerkt = gelesen
            saveVisit()
            // Bildschirmfoto der Bestellkarte (`-shotOrder YES`): bestellt gleich das erste Gericht.
            if UserDefaults.standard.bool(forKey: "shotOrder"), let selected {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { order(selected) }
            }
        }
        .task {
            var gerade: [UIImage] = []
            for image in images { gerade.append(await Fotolage.gerade(image) ?? image) }
            straightPhotos = gerade
        }
        .fullScreenCover(item: $orderCard) { card in
            WaiterCardView(card: card, gemerkt: !kartenNotizFehlt) { orderCard = nil }
        }
        .restaurantUmbenennen($renaming, name: $nameDraft, onSave: rename)
        .saveAlert($saveFailed)
    }

    // MARK: Ergebnis

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                if let selected {
                    table(selected)
                    underPlate(selected)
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
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    if !isLarge {
                        Text(T(selectedRank == 1 ? "result.bestToday" : "result.alternative")).font(.body).foregroundStyle(Farbe.neben)
                    }
                    title(selected?.dish ?? "")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                SchliessenKnopf { onDone(visit?.chosenRank != nil) }
            }
            if let selected {
                Group {
                    printedLine(selected)
                    // Schutzregel im Leitbild: Allergien stehen über allen Gerichten, im selben Satz wie das Lob, und noch einmal über dem Knopf.
                    let person = analysis.person(profile, fuer: selected)
                    if !person.mustAsk {
                        praise(selected)
                    } else {
                        // „Passt super, laut Karte vegan möglich, bestell es so“; ist noch mehr offen, geht das vor.
                        Warnzeile(text: person.moeglich != nil && !person.fragtAmKnopf ? selected.shortReason(person) : selected.verdict(asking: person.zuFragen, and: person.weiteresZuFragen))
                    }
                    if let angebot = person.moeglich, person.fragtAmKnopf {
                        Text(T("result.card.possible", angebot.short).uppercasedFirst).font(.subheadline).foregroundStyle(Farbe.neben)
                    }
                    if let angabe = person.lautKarte {
                        Text(T("result.card.says", angabe.short).uppercasedFirst).font(.subheadline).foregroundStyle(Farbe.neben)
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
        }
        .padding(.horizontal, rand)
        .padding(.top, 8)
        .padding(.bottom, 14)
    }

    /// Lob und Eigenschaften in einer Zeile, wenn keine Allergie angegeben ist.
    private func praise(_ dish: TopDish) -> some View {
        Text(dish.praise)
            .font(.body.weight(.semibold))
            .foregroundStyle(Farbe.tinte)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Direkt unter dem Titel: der Name, wie er auf der Karte steht, und der Preis.
    @ViewBuilder private func printedLine(_ dish: TopDish) -> some View {
        let preis = MenuInsights.priceText(dish.price, currency: analysis.currency)
        if dish.showsOriginal {
            Speisezeile(name: dish.originalName, wert: preis)
        } else if let preis {
            Text(preis).font(.body.weight(.medium)).monospacedDigit().foregroundStyle(Farbe.tinte)
        }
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

    /// Auf kleinen iPhones wird der große Teller kleiner, damit alle drei Vorschläge mit Preis und Grund ohne Rollen zu sehen sind.
    /// Steht eine Nachfrage darüber (mehr Text), gilt das auch auf mittleren iPhones.
    static func tellerDurchmesser(hoehe: CGFloat, fragt: Bool, gross: Bool) -> CGFloat {
        if gross { return 232 }
        if hoehe < 750 || (fragt && hoehe < 860) { return 132 }
        return 200
    }

    /// Der Teller mit einem Beispielbild zur Art des Gerichts; ohne passendes Bild mit den Zutaten aus dem Namen.
    private func table(_ dish: TopDish) -> some View {
        // Klein genug, dass darunter auch der Weg zu allen Gerichten ganz zu sehen ist.
        let fragt = analysis.person(profile, fuer: dish).mustAsk
        let durchmesser = Self.tellerDurchmesser(hoehe: UIScreen.main.bounds.height, fragt: fragt, gross: isLarge)
        let bild = dish.beispielbild(profile)
        return Tischtuch()
            .frame(height: durchmesser + 20)
            .overlay {
                ZStack {
                    Besteck(durchmesser: durchmesser)
                    Speiseteller(bild: bild, durchmesser: durchmesser, worte: dish.lesbareZutaten)
                }
                .offset(y: appeared || wenigBewegung ? 0 : 24)
                .opacity(appeared ? 1 : 0)
            }
            .clipped()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(bild.map { T("bild.a11y", $0.zutaten) } ?? dish.lesbareZutaten.joined(separator: ", "))
    }

    /// Unter dem Tuch: Das Schild steht neben dem Essen, nie darauf. Was oft drin ist, aber nicht auf der Karte steht, bleibt sichtbar.
    private func underPlate(_ dish: TopDish) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if dish.beispielbild(profile) != nil {
                Text(T("bild.schild")).font(.footnote).foregroundStyle(Farbe.neben)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .accessibilityHidden(true)
            }
            let person = analysis.person(profile, fuer: dish)
            if !dish.watchOut.isEmpty {
                let oftDrin = T("dish.watch", dish.watchOut.joined(separator: ", "))
                // Steht oben schon eine Warnung, kommt hier keine zweite dazu.
                if person.mustAsk { Text(oftDrin).font(.body).foregroundStyle(Farbe.tinte).fixedSize(horizontal: false, vertical: true) } else { Warnzeile(text: oftDrin) }
            }
            Nachfragehinweise(analysis: analysis, dish: dish, profile: person)
            ausDerNotiz
        }
        .padding(.horizontal, rand)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    /// Was die Notiz nennt, gilt nur für diesen Besuch. Ins Profil kommt es auf Knopfdruck, nie von selbst.
    @ViewBuilder private var ausDerNotiz: some View {
        if let neu = eigenes.neu(aus: profile) {
            Text(T("note.only", neu.allergyText)).font(.subheadline).foregroundStyle(Farbe.neben)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("note.adopt")) {
                var antworten = OnboardingStore.load()
                eigenes = DinerProfile(answers: antworten).uebernommen(neu)
                eigenes.apply(to: &antworten)
                OnboardingStore.save(antworten)
                gemerkt = gelesen
                uebernommen = true
                Haptics.success()
            }
            .buttonStyle(.secondary)
            .accessibilityIdentifier("result.note.adopt")
        } else if uebernommen {
            Label(T("note.adopted"), systemImage: "checkmark").font(.subheadline.weight(.semibold)).foregroundStyle(Farbe.tinte)
        }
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
            }
        } label: {
            HStack(spacing: 12) {
                if !isLarge { Speiseteller(bild: dish.beispielbild(profile), durchmesser: 52) }
                VStack(alignment: .leading, spacing: 1) {
                    Speisezeile(name: dish.buttonName ?? dish.dish, wert: MenuInsights.priceText(dish.price, currency: analysis.currency))
                    Group {
                        if dish.showsOriginal { Text(dish.originalName) }
                        Text(dish.shortReason(analysis.person(profile, fuer: dish)))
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

    /// Die Nachfrage zur Allergie (nicht zur Ernährung) steht fest über dem Knopf, auch wenn man rollt.
    private var orderBar: some View {
        VStack(alignment: .leading, spacing: 10) {
            if profile.fragtAmKnopf {
                Warnzeile(text: T("result.ask", profile.allergyText))
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            orderButton
        }
        .padding(.horizontal, rand)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Farbe.grund.ignoresSafeArea(edges: .bottom))
        .weicheOberkante()
    }

    private var orderButton: some View {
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
                        Image(uiImage: photos[0])
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 240, maxHeight: 240)
                            .shadow(color: Farbe.schatten.opacity(0.28), radius: 13, y: 9)
                            .accessibilityHidden(true)
                    }
                    .padding(.top, 10)
                VStack(alignment: .leading, spacing: 14) {
                    if nothingFits {
                        Text(T("result.nofit.body") + " " + T("result.nofit.free"))
                        ForEach(analysis.avoid, id: \.self) { Text($0.dish + ": " + $0.reason).foregroundStyle(Farbe.neben) }
                    } else {
                        Text(analysis.tip.isEmpty ? T("result.none.body") : analysis.tip)
                    }
                    Button(T("result.none.retake")) { onRetake(nil) }.buttonStyle(.primary)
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
    private var askedAllergies: [Restriction] { isDemo ? DemoMenu.askedAllergies : eigenes.allergies }

    private func saveVisit() {
        guard visit == nil, analysis.isUsable else { return }
        let new = Visit(analysis: analysis.fuerVerlauf, goal: profile.goal, photo: ImagePrep.thumbnailJPEG(images[0]), askedAllergies: askedAllergies,
                        morePhotos: images.dropFirst().compactMap { ImagePrep.thumbnailJPEG($0) })
        // Dieselbe Karte noch einmal fotografiert: kein doppelter Besuch, eigener Name und Wahl bleiben.
        if let replaces {
            new.ersetzt(replaces)
            context.delete(replaces)
        }
        context.insert(new)
        if !context.keep() { saveFailed = true }
        visit = new
        restaurantName = new.restaurantName
        Achievements.evaluate(context: context, badges: badges)
    }

    private func order(_ dish: TopDish) {
        guard let visit else { return }
        if visit.chosenRank == nil { core.notePositiveMoment() }
        visit.choose(dish)
        visit.usedWaiterCard = true
        // Die Karte geht in jedem Fall auf (Nachfrage zur Allergie); ein Fenster darunter wäre nicht zu sehen.
        kartenNotizFehlt = !context.keep()
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges)
        orderCard = visit.orderCard(for: dish, profile: eigenes)
    }

    private func rename() {
        visit?.umbenennen(nameDraft)
        restaurantName = visit?.restaurantName ?? ""
        if !context.keep() { saveFailed = true }
        Achievements.evaluate(context: context, badges: badges)
    }
}

/// Die Fotos der Karte groß, zum Nachlesen; mehrere Seiten stehen untereinander.
struct KartenfotoView: View {
    @Environment(\.dismiss) private var dismiss
    let images: [UIImage]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                SchliessenKnopf { dismiss() }
            }
            .padding(16)
            ScrollView([.vertical, .horizontal]) {
                VStack(spacing: 12) {
                    ForEach(images.indices, id: \.self) { seite in
                        Image(uiImage: images[seite])
                            .resizable()
                            .scaledToFit()
                            .containerRelativeFrame(.horizontal) { breite, _ in breite * 1.5 }
                            .accessibilityLabel(T("result.photo") + (images.count > 1 ? " \(seite + 1)" : ""))
                    }
                }
            }
        }
        .seitengrund()
    }
}
