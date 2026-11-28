import SwiftUI
import SwiftData
import PhotoCore

/// Start "Meine Farben": ohne Farbtyp die Einladung zum Selfie, danach der eigene Typ mit Palette,
/// Farbpass zum Teilen und Fahrplan.
struct PaletteView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @Query(sort: \GarmentCheck.date, order: .reverse) private var checks: [GarmentCheck]
    @AppStorage(LookView.seenKey) private var lookSeen = false
    @State private var shown: ShownColor?
    @State private var showManual = false

    let onFaceScan: () -> Void
    let onGarmentScan: () -> Void
    let onShowLook: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let reading = readings.first {
                        SeasonHeader(type: reading.type, reading: reading)
                        shopCard
                        paletteCard(reading.type)
                        drapeCard(reading)
                        avoidCard(reading.type)
                        passCard(reading.type)
                        SectionHeader(T("palette.path"))
                        RoadmapView(steps: milestones(reading.type))
                        Button(action: onFaceScan) { Label(T("palette.redo"), systemImage: "arrow.triangle.2.circlepath") }
                            .buttonStyle(.secondary)
                    } else {
                        welcome
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.palette"))
            .fullScreenCover(item: $shown) { color in
                ColorShowView(color: color.value) { shown = nil }
            }
            .sheet(isPresented: $showManual) {
                ManualTypePicker { type in
                    context.insert(TypeReading(manual: type))
                    try? context.save()
                    Achievements.evaluate(context: context, badges: badges)
                    showManual = false
                }
            }
        }
    }

    // MARK: Noch kein Farbtyp

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 18) {
            ZStack(alignment: .bottomLeading) {
                SeasonWheel()
                    .frame(height: 220)
                    .frame(maxWidth: .infinity)
            }
            Text(T("welcome.title")).font(theme.heading(.title))
            Text(T("welcome.sub")).font(theme.font(.body)).foregroundStyle(.secondary)
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(1...3, id: \.self) { index in
                        Label(T("welcome.b\(index)"), systemImage: ["sun.max.fill", "face.smiling", "swatchpalette.fill"][index - 1])
                            .font(theme.font(.subheadline))
                    }
                }
            }
            Button(action: onFaceScan) { Label(T("welcome.start"), systemImage: "camera.fill") }
                .buttonStyle(.primary)
            if !core.purchases.hasAccess {
                InfoPill(T("welcome.free", core.gate.freeScansLeft), systemImage: "camera", tint: theme.accent)
            }
            Button(T("welcome.manual")) { showManual = true }
                .font(theme.font(.subheadline, weight: .semibold))
        }
        .padding(.top, 8)
    }

    // MARK: Im Laden

    private var shopCard: some View {
        Button(action: onGarmentScan) {
            Card(padding: 18) {
                HStack(spacing: 14) {
                    Image(systemName: "bag.fill")
                        .font(.title2)
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 48, height: 48)
                        .background(Circle().fill(theme.gradient))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(T("palette.shop.title")).font(theme.font(.headline, weight: .semibold)).foregroundStyle(.primary)
                        Text(T("palette.shop.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "camera.fill").foregroundStyle(theme.accent)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Palette

    private func paletteCard(_ type: SeasonType) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(T("palette.colors")).font(theme.font(.headline, weight: .semibold))
                    Spacer()
                    Text(T("palette.tap")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                    ForEach(Array(type.palette.enumerated()), id: \.offset) { _, color in
                        Button {
                            Haptics.tick()
                            shown = ShownColor(value: color)
                        } label: {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(hex: color))
                                .aspectRatio(1, contentMode: .fit)
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.primary.opacity(0.1)))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(ColorMath.word(color))
                        .accessibilityHint(T("swatch.hint"))
                    }
                }
                Text(type.season.rules).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private func drapeCard(_ reading: TypeReading) -> some View {
        if let data = readings.lazy.compactMap(\.photo).first, let image = UIImage(data: data) {
            DrapeView(image: image, type: reading.type)
        } else {
            Card {
                Label {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("drape.title")).font(theme.font(.headline, weight: .semibold))
                        Text(T("drape.none")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                } icon: {
                    Image(systemName: "person.crop.square.filled.and.at.rectangle").foregroundStyle(theme.accent)
                }
            }
        }
    }

    private func avoidCard(_ type: SeasonType) -> some View {
        Card {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("palette.avoid")).font(theme.font(.headline, weight: .semibold))
                    Text(T("palette.avoid.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                HStack(spacing: 6) {
                    ForEach(Array(type.avoid.enumerated()), id: \.offset) { _, color in
                        SwatchView(color: color, size: 30)
                            .overlay(Rectangle().fill(Color.red.opacity(0.8)).frame(width: 2).rotationEffect(.degrees(45)))
                    }
                }
            }
        }
    }

    private func passCard(_ type: SeasonType) -> some View {
        let image = ShareImage.render(ColorPassCard(type: type), width: 340)
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("palette.pass")).font(theme.font(.headline, weight: .semibold))
                Text(T("palette.pass.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                if let image {
                    ShareLink(item: Image(uiImage: image), preview: SharePreview(type.title, image: Image(uiImage: image))) {
                        Label(T("palette.pass.share"), systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.secondary)
                    .simultaneousGesture(TapGesture().onEnded {
                        UserDefaults.standard.set(true, forKey: Achievements.sharedKey)
                        Achievements.evaluate(context: context, badges: badges)
                    })
                }
            }
        }
    }

    // MARK: Fahrplan

    private func milestones(_ type: SeasonType) -> [RoadmapStep] {
        let shared = UserDefaults.standard.bool(forKey: Achievements.sharedKey)
        let goals: [(String, Bool)] = [
            ("type", !readings.isEmpty),
            ("first", !checks.isEmpty),
            ("look", lookSeen),
            ("pass", shared),
            ("wardrobe", ColorInsights.ownedCount(checks) >= 5)
        ]
        let current = goals.firstIndex { !$0.1 }
        return goals.enumerated().map { index, goal in
            let state: RoadmapStep.Status = goal.1 ? .done : index == current ? .current : .upcoming
            var title: String?
            var action: (() -> Void)?
            if state == .current {
                switch goal.0 {
                case "first", "wardrobe": title = T("scan.button.garment"); action = onGarmentScan
                case "look": title = T("path.look.go"); action = onShowLook
                default: break
                }
            }
            return RoadmapStep(id: goal.0, title: T("path.\(goal.0)"), detail: T("path.\(goal.0).d"),
                               state: state, actionTitle: title, action: action)
        }
    }
}

/// Kopf mit Farbtyp: Verlauf aus der eigenen Palette, Name groß, Sicherheit und zweitbester Typ.
struct SeasonHeader: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    let type: SeasonType
    let reading: TypeReading

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                LinearGradient(colors: type.bannerColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    .frame(height: 150)
                HStack(spacing: 6) {
                    Image(systemName: type.season.symbol)
                    Text(type.season.title)
                }
                .font(theme.font(.subheadline, weight: .semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(14)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(T("palette.you.are")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                Text(type.title).font(theme.heading(.largeTitle))
                Text(type.short).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    if reading.isManual {
                        InfoPill(T("palette.manual"), systemImage: "hand.point.up.left.fill", tint: .secondary)
                    } else if reading.isOverridden {
                        InfoPill(T("palette.overridden"), systemImage: "hand.point.up.left.fill", tint: .secondary)
                    } else {
                        InfoPill(T("palette.confidence", ColorInsights.confidenceWord(reading.confidence)),
                                 systemImage: "scope", tint: theme.accent)
                    }
                    InfoPill(reading.date.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar", tint: .secondary)
                }
            }
            .padding(18)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous).strokeBorder(Color.secondary.opacity(0.22)))
    }
}

/// Vier Jahreszeiten als Farbkreis (Startbild ohne Farbtyp).
struct SeasonWheel: View {
    @State private var spin = false

    var body: some View {
        ZStack {
            ForEach(Array(Season.allCases.enumerated()), id: \.offset) { index, season in
                let type = SeasonType.allCases.first { $0.season == season } ?? .lightSpring
                Circle()
                    .trim(from: Double(index) / 4 + 0.01, to: Double(index + 1) / 4 - 0.01)
                    .stroke(AngularGradient(gradient: Gradient(colors: type.bannerColors), center: .center), style: StrokeStyle(lineWidth: 34, lineCap: .round))
                    .frame(width: 180, height: 180)
            }
            Image(systemName: "paintpalette.fill")
                .font(.system(size: 54))
                .foregroundStyle(AppRecipe.theme.gradient)
        }
        .rotationEffect(.degrees(spin ? 8 : -8))
        .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true), value: spin)
        .onAppear { spin = true }
        .accessibilityHidden(true)
    }
}

/// Wer seinen Typ schon kennt, kann ihn ohne Foto wählen.
struct ManualTypePicker: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let onPick: (SeasonType) -> Void

    var body: some View {
        NavigationStack {
            List {
                ForEach(Season.allCases) { season in
                    Section(season.title) {
                        ForEach(SeasonType.allCases.filter { $0.season == season }) { type in
                            Button { onPick(type) } label: {
                                HStack(spacing: 12) {
                                    HStack(spacing: -6) {
                                        ForEach(Array(type.palette.prefix(4).enumerated()), id: \.offset) { _, color in
                                            Circle().fill(Color(hex: color)).frame(width: 22, height: 22)
                                                .overlay(Circle().stroke(Color.cardBackground, lineWidth: 2))
                                        }
                                    }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(type.title).font(theme.font(.headline, weight: .semibold)).foregroundStyle(.primary)
                                        Text(type.short).font(theme.font(.footnote)).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(T("manual.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
    }
}
