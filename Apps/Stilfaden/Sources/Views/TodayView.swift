import SwiftUI
import SwiftData
import PhotoCore

/// Start: "Was ziehe ich heute an?" Anlass und Wetter wählen, drei Kombis aus dem eigenen Schrank.
struct TodayView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Query private var garments: [Garment]
    @Query(sort: \Look.date, order: .reverse) private var looks: [Look]
    @Query(sort: \WearEvent.date, order: .reverse) private var events: [WearEvent]
    @AppStorage("stilfaden.occasion") private var occasionRaw = ""
    @AppStorage("stilfaden.weather") private var weatherRaw = Weather.mild.rawValue
    @State private var wornID: String?
    @State private var page = 0
    @State private var showTrip = false
    @State private var showWeek = false
    @State private var planTick = 0
    /// Getauschte Teile je Karte (bis Anlass oder Wetter wechseln).
    @State private var swapped: [Int: OutfitSuggestion] = [:]
    @State private var showBuild = false
    @State private var ownTick = 0
    /// Nach „Trage ich heute“ bleibt die Liste stehen, damit die Karte nicht sofort verschwindet.
    @State private var frozen: [OutfitSuggestion]?

    let onCheckOutfit: () -> Void
    let onAddPiece: () -> Void
    let onOpenCloset: () -> Void
    let onBuyCheck: () -> Void

    private var occasion: Occasion { Occasion(rawValue: occasionRaw) ?? AppRecipe.defaultOccasion(OnboardingStore.load()) }
    private var weather: Weather { Weather(rawValue: weatherRaw) ?? .mild }
    private var suggestions: [OutfitSuggestion] {
        _ = ownTick
        if let frozen { return frozen.enumerated().map { swapped[$0.offset] ?? $0.element } }
        let all = garments.map(\.piece)
        // Eigene Kombis zuerst (höchstens zwei), dann die Vorschläge aus dem Schrank.
        let own = OwnOutfits.all().prefix(2).compactMap { OutfitPlanner.own($0.pieceIDs, from: all, occasion: occasion, weather: weather) }
        let planned = OutfitPlanner.suggest(from: all, occasion: occasion, weather: weather)
            .filter { candidate in !own.contains { Set($0.pieces.map(\.id)) == Set(candidate.pieces.map(\.id)) } }
        let list = Array(own) + planned
        return list.enumerated().map { swapped[$0.offset] ?? $0.element }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    pickers
                    if let plannedToday { plannedCard(plannedToday) }
                    if suggestions.isEmpty { emptyCloset } else { carousel }
                    buyCard
                    if garments.count >= 3 { tripRow }
                    if !looks.isEmpty { recentLooks }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 110)
            }
            .screenBackground()
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                // Nur für automatische Bildschirmfotos (`-shotBuild YES`).
                if UserDefaults.standard.bool(forKey: "shotBuild") { showBuild = true }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)).uppercased())
                .font(theme.font(.caption, weight: .semibold))
                .tracking(1.2)
                .foregroundStyle(theme.accent)
            Text(T("today.title")).font(theme.heading(.largeTitle))
            if !core.purchases.hasAccess {
                Label(T("today.check.free", core.gate.freeScansLeft), systemImage: "camera.aperture")
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            if Wardrobe.wornToday(events) {
                Label(T("today.worn"), systemImage: "checkmark.seal.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.accent)
            }
        }
        .padding(.top, 8)
    }

    private var pickers: some View {
        VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Occasion.allCases) { item in
                        Button {
                            Haptics.tick()
                            occasionRaw = item.rawValue
                            page = 0
                            swapped = [:]
                            frozen = nil
                        } label: {
                            TagLabel(text: item.title, systemImage: item.symbol, selected: item == occasion)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(item == occasion ? .isSelected : [])
                    }
                }
                .padding(.vertical, 2)
            }
            HStack(spacing: 8) {
                ForEach(Weather.allCases) { item in
                    Button {
                        Haptics.tick()
                        weatherRaw = item.rawValue
                        page = 0
                        swapped = [:]
                        frozen = nil
                    } label: {
                        Label(item.title, systemImage: item.symbol)
                            .font(theme.font(.footnote, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .foregroundStyle(item == weather ? theme.accent : .secondary)
                            .background(item == weather ? theme.accentSecondary.opacity(0.22) : Color.secondary.opacity(0.08), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(item == weather ? .isSelected : [])
                }
            }
        }
    }

    private var carousel: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                SectionHeader(T("today.suggestions"))
                Spacer()
                Button { showBuild = true } label: {
                    Label(T("build.open"), systemImage: "square.stack.3d.up")
                        .font(theme.font(.footnote, weight: .semibold))
                }
                .foregroundStyle(theme.accent)
            }
            let list = suggestions
            TabView(selection: $page) {
                ForEach(Array(list.enumerated()), id: \.offset) { index, suggestion in
                    SuggestionCard(
                        suggestion: suggestion, position: index + 1, total: list.count, garments: garments, weather: weather,
                        isWorn: wornID == suggestion.id,
                        swapOptions: { id in
                            OutfitPlanner.swapOptions(in: suggestion, replacing: id, from: garments.map(\.piece), occasion: occasion, weather: weather)
                        },
                        onSwap: { next in
                            Haptics.tick()
                            withAnimation(.snappy) { swapped[index] = next }
                        },
                        onWear: { wear(suggestion) }
                    )
                    .padding(.horizontal, 2)
                    .padding(.bottom, 30)
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .frame(height: 500)
        }
        .sheet(isPresented: $showBuild, onDismiss: { ownTick += 1; swapped = [:]; frozen = nil }) { BuildOutfitView() }
    }

    private var emptyCloset: some View {
        Card(padding: 22) {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: "square.grid.2x2.fill").font(.system(size: 34)).foregroundStyle(theme.accent)
                Text(T("today.empty.title")).font(theme.heading(.title3))
                Text(T("today.empty.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                Button(action: onAddPiece) { Label(T("closet.add"), systemImage: "plus") }
                    .buttonStyle(.primary)
                if !garments.isEmpty {
                    Button(T("today.empty.closet"), action: onOpenCloset).buttonStyle(.secondary)
                }
            }
        }
        .stitched()
    }

    /// Kauf-Check: im Laden ein Teil fotografieren und mit dem eigenen Schrank abgleichen.
    private var buyCard: some View {
        Button(action: onBuyCheck) {
            HStack(spacing: 14) {
                Image(systemName: "bag.badge.questionmark")
                    .font(.title3).foregroundStyle(theme.accent)
                    .frame(width: 52, height: 52)
                    .background(theme.accent.opacity(0.1), in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("today.buy.title")).font(theme.font(.headline, weight: .semibold)).foregroundStyle(.primary)
                    Text(T("today.buy.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
            }
            .padding(16)
            .cardSurface()
        }
        .buttonStyle(.plain)
    }

    /// Gestern für heute vorgemerkte Kombi (falls noch alle Teile im Schrank sind).
    private var plannedToday: [Garment]? {
        _ = planTick
        let ids = PlanStore.ids(for: .now)
        let found = ids.compactMap { id in garments.first { $0.uid == id } }
        return found.isEmpty || found.count != ids.count ? nil : found
    }

    private func plannedCard(_ pieces: [Garment]) -> some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("today.plan.today"), systemImage: "calendar.badge.checkmark")
                    .font(theme.font(.headline, weight: .semibold)).foregroundStyle(theme.accent)
                OutfitPhotoStrip(pieces: pieces, height: 120)
                Text(pieces.map(\.name).joined(separator: " · ")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                HStack {
                    Button {
                        Wardrobe.wear(pieces, occasion: occasion, context: context, badges: badges)
                        core.notePositiveMoment()
                        PlanStore.set([], for: .now)
                        planTick += 1
                    } label: { Label(T("today.wear"), systemImage: "hanger") }
                    .buttonStyle(.primary)
                    Button(T("today.plan.drop")) { withAnimation { PlanStore.set([], for: .now); planTick += 1 } }
                        .buttonStyle(.secondary)
                }
            }
        }
        .stitched(theme.accentSecondary)
    }

    private var tripRow: some View {
        HStack(spacing: 10) {
            Button { showWeek = true } label: {
                Label(T("today.week"), systemImage: "calendar")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .cardSurface()
            }
            Button { showTrip = true } label: {
                Label(T("today.trip"), systemImage: "suitcase.rolling.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .cardSurface()
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(theme.accent)
        .sheet(isPresented: $showTrip) { TripView() }
        .sheet(isPresented: $showWeek, onDismiss: { planTick += 1 }) { WeekPlanView() }
    }

    private var recentLooks: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("today.looks"))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(looks.prefix(10)) { look in
                        NavigationLink { LookDetailView(look: look) } label: { LookTile(look: look) }
                            .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }

    private func wear(_ suggestion: OutfitSuggestion) {
        if frozen == nil { frozen = suggestions }
        let ids = Set(suggestion.pieces.map(\.id))
        let chosen = garments.filter { ids.contains($0.uid) }
        Wardrobe.wear(chosen, occasion: occasion, context: context, badges: badges)
        core.notePositiveMoment()
        withAnimation(.spring) { wornID = suggestion.id }
    }
}

/// Eine vorgeschlagene Kombination: die Teile wie auf einer Kleiderstange.
struct SuggestionCard: View {
    @Environment(\.theme) private var theme
    let suggestion: OutfitSuggestion
    let position: Int
    let total: Int
    let garments: [Garment]
    let weather: Weather
    let isWorn: Bool
    let swapOptions: (UUID) -> [OutfitSuggestion]
    let onSwap: (OutfitSuggestion) -> Void
    let onWear: () -> Void
    @State private var planned = false
    @State private var swapFor: Garment?

    private var collage: CollageExport {
        CollageExport(title: matchText, tiles: pieces.map { .init(name: $0.name, hex: $0.colorHex, category: $0.category, photo: $0.photo) })
    }

    private var pieces: [Garment] {
        suggestion.pieces.compactMap { piece in garments.first { $0.uid == piece.id } }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(matchText)
                    .font(theme.heading(.title3))
                    .foregroundStyle(theme.accent)
                Spacer()
                Menu {
                    Button {
                        PlanStore.set(pieces.map(\.uid), for: PlanStore.tomorrow)
                        Haptics.success()
                        planned = true
                    } label: { Label(T("today.plan.tomorrow"), systemImage: "calendar.badge.plus") }
                    ShareLink(item: collage, preview: SharePreview(matchText)) {
                        Label(T("today.collage"), systemImage: "square.grid.2x2")
                    }
                } label: {
                    Image(systemName: planned ? "calendar.badge.checkmark" : "ellipsis.circle")
                        .font(.title3).foregroundStyle(theme.accent)
                        .padding(.leading, 6)
                }
                .accessibilityLabel(T("today.more"))
            }
            OutfitPhotoStrip(pieces: pieces, height: 118)
            VStack(alignment: .leading, spacing: 4) {
                ForEach(pieces, id: \.uid) { garment in row(garment) }
            }
            ForEach(gaps, id: \.self) { gap in
                Label(gap, systemImage: "circle.dashed")
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
            }
            if !suggestion.reasons.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(suggestion.reasons, id: \.self) { reason in
                        Chip(reasonText(reason), systemImage: reasonSymbol(reason))
                    }
                }
            }
            Spacer(minLength: 0)
            if isWorn {
                Label(T("today.worn.done"), systemImage: "checkmark.circle.fill")
                    .font(theme.font(.headline, weight: .semibold))
                    .foregroundStyle(theme.accent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .transition(.scale.combined(with: .opacity))
            } else {
                Button(action: onWear) { Label(T("today.wear"), systemImage: "hanger") }
                    .buttonStyle(.primary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .cardSurface()
        .stitched()
        .sheet(item: $swapFor) { garment in
            SwapSheet(garment: garment, options: swapOptions(garment.uid), garments: garments) { option in
                onSwap(option)
            }
            .presentationDetents([.medium, .large])
        }
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-shotSwap YES`): Tauschen an der ersten Karte zeigen.
            if position == 1, UserDefaults.standard.bool(forKey: "shotSwap"), swapFor == nil {
                swapFor = pieces.first { $0.category == .bottom } ?? pieces.last
            }
        }
    }

    /// Überschrift ohne Urteil: die Gründe darunter sagen, warum die Kombi passt.
    private var matchText: String {
        suggestion.isOwn ? T("today.own") : T("today.match.position", position, total)
    }

    /// Eine Zeile je Teil; antippen öffnet die Auswahl anderer Teile derselben Art zum Tauschen.
    private func row(_ garment: Garment) -> some View {
        Button {
            Haptics.tick()
            swapFor = garment
        } label: {
            HStack(spacing: 10) {
                Swatch(hex: garment.colorHex, category: garment.category, size: 24)
                Text(garment.name).font(theme.font(.subheadline, weight: .semibold)).lineLimit(1).foregroundStyle(.primary)
                if garment.needsCheck {
                    Label(T("unsure.badge"), systemImage: "questionmark.circle.fill")
                        .font(theme.font(.caption, weight: .semibold)).foregroundStyle(.orange)
                } else if let days = restedDays(garment) {
                    Text(T("today.rested", max(days / 7, 3))).font(theme.font(.caption)).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "arrow.left.arrow.right").font(.caption).foregroundStyle(theme.accent.opacity(0.7))
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("today.swap.hint"))
    }

    private func restedDays(_ garment: Garment) -> Int? { OutfitPlanner.restedDays(garment.piece, now: .now) }

    /// Was im Schrank fehlt, damit die Kombi rund wird (als Lücke, nie als Kauftipp).
    private var gaps: [String] {
        var out: [String] = []
        if !suggestion.pieces.contains(where: { $0.category == .shoes }) { out.append(T("today.gap.shoes")) }
        if weather == .cold && !suggestion.pieces.contains(where: { $0.category == .outerwear }) { out.append(T("today.gap.coat")) }
        return out
    }

    private func reasonText(_ reason: OutfitSuggestion.Reason) -> String {
        switch reason {
        case .colors: return T("reason.colors")
        case .occasion: return T("reason.occasion")
        case .sleeper: return T("reason.sleeper")
        case .rested: return T("reason.rested")
        case .own: return T("reason.own")
        case .weather: return T("reason.weather")
        case .formality: return T("reason.formality")
        case .fresh: return T("reason.fresh")
        case .closest: return T("reason.closest")
        }
    }

    private func reasonSymbol(_ reason: OutfitSuggestion.Reason) -> String {
        switch reason {
        case .colors: return "paintpalette.fill"
        case .occasion: return "checkmark.seal.fill"
        case .sleeper: return "alarm.fill"
        case .rested: return "moon.zzz.fill"
        case .own: return "heart.fill"
        case .weather: return "thermometer.snowflake"
        case .formality: return "briefcase.fill"
        case .fresh: return "sparkles"
        case .closest: return "hand.thumbsup.fill"
        }
    }
}

/// Kachel eines gespeicherten Looks.
struct LookTile: View {
    @Environment(\.theme) private var theme
    let look: Look

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack(alignment: .bottomLeading) {
                Group {
                    if let data = look.photo, let image = UIImage(data: data) {
                        Color.clear.overlay { Image(uiImage: image).resizable().scaledToFill() }.clipped()
                    } else {
                        ZStack {
                            LinearGradient(colors: [theme.accent.opacity(0.85), theme.accentSecondary.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            Image(systemName: look.isPiece ? "tshirt.fill" : "person.crop.rectangle")
                                .font(.system(size: 30)).foregroundStyle(.white.opacity(0.8))
                        }
                    }
                }
                .frame(width: 112, height: 148)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                Image(systemName: look.occasion.symbol)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(theme.accent)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(.regularMaterial, in: Capsule())
                    .padding(8)
            }
            Text(look.date.formatted(.dateTime.day().month(.abbreviated)))
                .font(theme.font(.caption)).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Ein Teil der Kombi tauschen: andere Teile derselben Art aus dem Schrank, beste zuerst, mit Foto.
struct SwapSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let garment: Garment
    let options: [OutfitSuggestion]
    let garments: [Garment]
    let onPick: (OutfitSuggestion) -> Void
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    private func replacement(_ option: OutfitSuggestion) -> Garment? {
        guard let piece = option.pieces.first(where: { $0.category == garment.category && $0.id != garment.uid }) else { return nil }
        return garments.first { $0.uid == piece.id }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(T("today.swap.sub", garment.name)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    if options.isEmpty {
                        Text(T("today.swap.none")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(options) { option in
                            if let other = replacement(option) {
                                Button {
                                    onPick(option)
                                    dismiss()
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        GarmentArt(garment: other)
                                            .frame(height: 130)
                                            .frame(maxWidth: .infinity)
                                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                        Text(other.name).font(theme.font(.footnote, weight: .semibold)).lineLimit(2)
                                            .foregroundStyle(.primary)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle(T("today.swap.title", garment.category.title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
        }
    }
}
