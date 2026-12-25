import SwiftUI
import SwiftData
import PhotoCore

/// Start "Typ": ohne Farbtyp die Einladung zum Selfie, danach groß der eigene Typ mit Sicherheit,
/// Nachbartyp und genau einem nächsten Schritt.
struct TypeView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @State private var showManual = false

    let onScan: () -> Void
    let onShowDrape: () -> Void
    let onShowPalette: () -> Void

    private var hasPhoto: Bool { readings.contains { $0.photo != nil } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let reading = readings.first {
                        SeasonHeader(type: reading.type, reading: reading, certainty: ColorInsights.currentCertainty(readings))
                        nextStep(reading.type)
                        paletteTeaser(reading.type)
                        if let other = ColorInsights.latestAnalysis(readings)?.runnerUpType, other != reading.type {
                            neighbourCard(other)
                        }
                        Label(T("honest.note"), systemImage: "info.circle")
                            .font(theme.font(.footnote))
                            .foregroundStyle(.secondary)
                    } else {
                        welcome
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.type"))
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
            SeasonWheel()
                .frame(height: 220)
                .frame(maxWidth: .infinity)
            Text(T("welcome.title")).font(theme.heading(.title))
            Text(T("welcome.sub")).font(theme.font(.body)).foregroundStyle(.secondary)
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("welcome.b1"), systemImage: "sun.max.fill").font(theme.font(.subheadline))
                    Label(T("welcome.b2"), systemImage: "face.smiling").font(theme.font(.subheadline))
                    Label(T("welcome.b3"), systemImage: "swatchpalette.fill").font(theme.font(.subheadline))
                }
            }
            Button(action: onScan) { Label(T("welcome.start"), systemImage: "camera.fill") }
                .buttonStyle(.secondary)
            if !core.purchases.hasAccess {
                InfoPill(T("welcome.free", core.gate.freeScansLeft), systemImage: "camera", tint: theme.accent)
            }
            Label(T("privacy.selfie"), systemImage: "lock.fill")
                .font(theme.font(.caption))
                .foregroundStyle(.secondary)
            Button(T("welcome.manual")) { showManual = true }
                .font(theme.font(.subheadline, weight: .semibold))
        }
        .padding(.top, 8)
    }

    // MARK: Mit Farbtyp

    private func nextStep(_ type: SeasonType) -> some View {
        let step = ColorInsights.nextStep(confirmations: ColorInsights.confirmations(readings, for: type), hasPhoto: hasPhoto)
        return Card(padding: 18) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("next.label")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary).textCase(.uppercase)
                Text(step.title).font(theme.font(.headline, weight: .semibold))
                Text(step.detail).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                switch step {
                case .confirm:
                    Button(action: onScan) { Label(T("next.confirm.go"), systemImage: "camera.fill") }
                        .buttonStyle(.secondary)
                    Button(T("next.remind")) { Task { await ConfirmReminder.schedule() } }
                        .font(theme.font(.subheadline, weight: .semibold))
                case .drape:
                    Button(action: onShowDrape) { Label(T("next.drape.go"), systemImage: "person.crop.square") }
                        .buttonStyle(.primary)
                case .colors:
                    Button(action: onShowPalette) { Label(T("next.colors.go"), systemImage: "swatchpalette") }
                        .buttonStyle(.primary)
                }
            }
        }
    }

    private func paletteTeaser(_ type: SeasonType) -> some View {
        Button(action: onShowPalette) {
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(T("type.palette")).font(theme.font(.headline, weight: .semibold)).foregroundStyle(.primary)
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.secondary)
                    }
                    HStack(spacing: 6) {
                        ForEach(Array(type.palette.prefix(8).enumerated()), id: \.offset) { _, color in
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color(hex: color))
                                .frame(height: 34)
                        }
                    }
                    Text(type.season.rules).font(theme.font(.footnote)).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("type.palette.hint"))
    }

    private func neighbourCard(_ other: SeasonType) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: -6) {
                    ForEach(Array(other.palette.prefix(4).enumerated()), id: \.offset) { _, color in
                        Circle().fill(Color(hex: color)).frame(width: 24, height: 24)
                            .overlay(Circle().stroke(Color.cardBackground, lineWidth: 2))
                    }
                }
                Text(T("reading.neighbour", other.title)).font(theme.font(.subheadline, weight: .semibold))
                if let difference = ColorInsights.latestAnalysis(readings)?.runnerUpDifference, !difference.isEmpty {
                    Text(difference).font(theme.font(.footnote))
                }
                Button(T("reading.neighbour.drape"), action: onShowDrape)
                    .font(theme.font(.footnote, weight: .semibold))
            }
        }
    }
}

/// Kopf mit Farbtyp: Verlauf aus der eigenen Palette, Name groß, Sicherheit und zweitbester Typ.
struct SeasonHeader: View {
    @Environment(\.theme) private var theme
    let type: SeasonType
    let reading: TypeReading
    let certainty: Certainty?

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
                    } else {
                        if reading.differs {
                            InfoPill(T("palette.locked"), systemImage: "lock.fill", tint: .secondary)
                        }
                        if let certainty {
                            InfoPill(T("certainty.label", certainty.title), systemImage: "scope", tint: theme.accent)
                        }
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
