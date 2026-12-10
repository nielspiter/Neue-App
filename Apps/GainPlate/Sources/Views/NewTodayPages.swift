import SwiftUI
import PhotoCore

/// Wisch-Karten unter der Wochenleiste (D22): 1 Kalorien + Makros, 2 Ballaststoffe/Zucker/Natrium,
/// 3 Wasser. Punkte darunter zeigen die Seite. Karte 3 nur, wenn der Schutz Wasser zeigt.
/// GP-0116: In Stufe 2 mit Apple Health stehen auf Karte 3 oben „Schritte“ und „Verbrannt“ (`Z2ActivityCards`), Wasser darunter.
struct NewTodayPages<First: View>: View {
    let meals: [Meal]
    let showsWater: Bool
    let isToday: Bool
    let day: Date
    /// GP-0049: Richtwerte unter den Ringen nur, wenn der Schutz Nährwert-Ziele zeigt (sonst nur die Zahl).
    var showsTargets: Bool = true
    @ViewBuilder let first: () -> First
    @State private var page = 0
    @State private var glasses = 0
    /// GP-0059 (D229): Blatt „Wasser eintragen“, nur Stufe 2.
    @State private var showsWaterSheet = false
    @AppStorage(EverydaySettings.glassMlKey) private var glassMl = EverydaySettings.glassMl
    // GP-0116: Schutz-Zustand für die Karten „Schritte“ und „Verbrannt“ (wie auf `NewTodayView`).
    @Environment(PlanStore.self) private var planStore
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @AppStorage(HealthSettings.readSteps) private var readSteps = false
    @AppStorage(HealthSettings.readActiveEnergy) private var readEnergy = false
    private var activityGate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }
    private var showsActivity: Bool {
        Z2Activity.showsCards(active: Z2Activity.isActive(), healthAvailable: HealthBridge.isAvailable, gate: activityGate)
    }
    /// GP-0355f (Nachtrag 11): Karten „Schritte“ und „Verbrannt“ ab Werk im Archiv (`Z2Archive.Item.healthBurned`). Nur die
    /// Anzeige: das Lesen aus Apple Health (`.task` unten, an `showsActivity`) bleibt unverändert.
    @AppStorage(Z2Archive.Item.healthBurned.key) private var archiveHealthBurned = false
    private var showsActivityCards: Bool { showsActivity && archiveHealthBurned }
    private var showsThird: Bool { showsWater || showsActivityCards }

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var count: Int { showsThird ? 3 : 2 }
    /// D113: Höhe wächst mit der Schriftgröße, damit Texte in den Karten nicht abgeschnitten werden (Fotolauf n18).
    @ScaledMetric(relativeTo: .body) private var pageHeight: CGFloat = 400
    @Environment(\.dynamicTypeSize) private var typeSize
    /// GP-0080 (D250): Stufe 2 bei größter Schrift: alle Karten untereinander statt Wischen in fester Höhe (nichts wird abgeschnitten).
    private var xxl: Bool { Z2XxlLayout.stacked(for: typeSize, stage2: SurfaceStyle.isStage2()) }

    var body: some View {
        VStack(spacing: style.spacing.s) {
            if let variant = Z2TileVariant.current() {
                // GP-0189 (F7): vorgebaute Kachel-Variante, nur wenn Niels eine gewählt hat.
                variantBody(variant)
            } else if xxl {
                first()
                microPage
                if showsThird { thirdPage }
            } else if Z2TodayOneCard.isOn() {
                // GP-0039: eine Karte mit „Mehr Nährwerte“ (nur Stufe 2 und Startargument -todayOneCard YES).
                Z2TodayOneCardLayout(showsWater: showsThird, first: first, micro: { microPage }, water: { thirdPage })
            } else {
                TabView(selection: $page) {
                    first().frame(maxHeight: .infinity, alignment: .top).tag(0)
                    microPage.frame(maxHeight: .infinity, alignment: .top).tag(1)
                    if showsThird { thirdPage.frame(maxHeight: .infinity, alignment: .top).tag(2) }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: pageHeight)
                HStack(spacing: 6) {
                    ForEach(0..<count, id: \.self) { index in
                        Circle()
                            .fill(index == page ? style.primaryText.color : style.cardBorder.color)
                            .frame(width: 7, height: 7)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("ns.pages.a11y", Z2TodayRobust.clampedPage(page, count: count) + 1, count))
            }
        }
        // GP-0213: fällt die dritte Seite weg, bleibt die Auswahl auf einer vorhandenen Seite.
        .onChange(of: showsThird) { _, _ in page = Z2TodayRobust.clampedPage(page, count: count) }
        // D113: über „Bedienungshilfen 1“ werden große Zahl und Ring nicht weiter vergrößert (wie die Wochenleiste).
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .onAppear {
            glasses = EverydayLog.standard.glasses(on: day)
            if showsWater && isToday && Z2WaterSheet.opensAtStart() { showsWaterSheet = true }
        }
        .sheet(isPresented: $showsWaterSheet, onDismiss: { glasses = EverydayLog.standard.glasses(on: day) }) {
            Z2WaterSheetView(day: day)
        }
        .onChange(of: day) { _, new in glasses = EverydayLog.standard.glasses(on: new) }
        // GP-0116: Werte aus Apple Health lesen, auch ohne Wischen (das Tagesziel braucht sie schon auf Karte 1).
        .task(id: "\(HealthMerge.dayKey(day))|\(readSteps)|\(readEnergy)|\(scenePhase == .active)|\(showsActivity)") {
            guard showsActivity, scenePhase == .active else { return }
            await Z2ActivityStore.shared.load(day: day)
        }
    }

    // MARK: GP-0189 Kachel-Varianten (F7)

    @ViewBuilder
    private func variantBody(_ variant: Z2TileVariant) -> some View {
        if variant.swipes && !xxl {
            TabView(selection: $page) {
                first().frame(maxHeight: .infinity, alignment: .top).tag(0)
                microPage.frame(maxHeight: .infinity, alignment: .top).tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: pageHeight)
            HStack(spacing: 6) {
                ForEach(0..<2, id: \.self) { index in
                    Circle()
                        .fill(index == page ? style.primaryText.color : style.cardBorder.color)
                        .frame(width: 7, height: 7)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("ns.pages.a11y", page + 1, 2))
        } else {
            first()
            if variant.swipes { microPage }
            if variant.showsMicroLine { microLine }
            if variant.showsWaterRow(waterShown: showsWater) { waterRow }
        }
    }

    /// B: Ballaststoffe und Zucker in einer dünnen Zeile.
    private var microLine: some View {
        let values = Z2TileVariant.slimMicros(NewTodayMicros.make(meals: meals))
        return Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
            Text(values.first.map(Z2TileVariant.microText) ?? "")
        } trailing: {
            Text(values.dropFirst().first.map(Z2TileVariant.microText) ?? "")
        }
        .font(.subheadline).monospacedDigit()
        .foregroundColor(style.secondaryText.color)
        .padding(.horizontal, style.spacing.xs)
        .accessibilityElement(children: .combine)
    }

    /// A und B: Wasser als schmale Zeile; Antippen öffnet das Wasser-Blatt (oder zählt ein Glas, wo es das Blatt nicht gibt).
    private var waterRow: some View {
        Button {
            if Z2WaterSheet.isOn() { showsWaterSheet = true } else if isToday { change(1) }
        } label: {
            Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
                Label(T("alltag.water.title"), systemImage: "drop")
            } trailing: {
                Text(T("alltag.water.glasses", glasses)).monospacedDigit()
            }
            .font(.subheadline)
            .foregroundColor(style.secondaryText.color)
            .frame(minHeight: 44)
            .padding(.horizontal, style.spacing.xs)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("gp189.water.row", glasses))
        .accessibilityHint(Z2WaterSheet.isOn() ? T("gp189.water.row.hint") : "")
    }

    // MARK: Karte 3 (GP-0116: Bewegung oben, Wasser darunter)

    @ViewBuilder
    private var thirdPage: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            if showsActivityCards {
                Z2ActivityCards(day: day, isToday: isToday, showsBurned: Z2Activity.showsBurned(activityGate))
            }
            if showsWater { waterPage }
        }
    }

    // MARK: Karte 2

    private var microPage: some View {
        let micros = NewTodayMicros.make(meals: meals)
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            if Z2MicroRings.isOn() {
                // GP-0049 (D219): drei kleine Ringe statt reiner Zahlen, nur in Stufe 2.
                Z2XxlStack(alignment: .top, spacing: style.spacing.s) {
                    // GP-0179: ohne Natrium (Masterplan Nr. 1, E12).
                    ForEach(Z2MicroRings.todayRings(from: micros, showsTargets: showsTargets), id: \.key) { ring in
                        Z2MicroRingView(ring: ring, style: style)
                    }
                }
            } else {
                HStack(spacing: style.spacing.s) {
                    ForEach(micros.values, id: \.key) { value in
                        VStack(alignment: .leading, spacing: style.spacing.xs) {
                            Text(NewTodayMicros.text(value))
                                .font(.title3.weight(.semibold)).monospacedDigit()
                                .lineLimit(1).minimumScaleFactor(0.7)
                                .foregroundColor(style.primaryText.color)
                            Text(T(value.titleKey))
                                .font(.caption).lineLimit(1).minimumScaleFactor(0.7)
                                .foregroundColor(style.secondaryText.color)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .surfaceCard()
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            Text(Z2MicroRings.isOn() && showsTargets ? T("ns.micro.note") + " " + T("ns.micro.ring.note") : T("ns.micro.note"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, style.spacing.xs)
        }
    }

    // MARK: Karte 3

    private var waterPage: some View {
        let ml: Int = EverydayRules.milliliters(glasses: glasses, glassMl: glassMl)
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            VStack(alignment: .leading, spacing: style.spacing.s) {
                Z2TwoPart(alignment: .firstTextBaseline, minGap: 0) {
                    Label(T("alltag.water.title"), systemImage: "drop")
                        .font(.headline)
                        .foregroundColor(style.primaryText.color)
                } trailing: {
                    Text("\(ml) ml")
                        .font(.title2.weight(.bold)).monospacedDigit()
                        .foregroundColor(style.primaryText.color)
                }
                Text(T("alltag.water.glasses", glasses))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            }
            .modifier(Z2VoiceSummary(label: Z2Voice.isOn() ? T("s2.voice.water.summary", ml, glasses) : nil))
            if isToday {
                Z2XxlStack(spacing: style.spacing.s) {
                    // Schnellknöpfe wie im Leitbild (D24): Glas, Flasche, große Flasche, in Gläsern gezählt.
                    ForEach(NewWaterAmounts.quickGlasses, id: \.self) { count in
                        let ml: Int = NewWaterAmounts.milliliters(glasses: count, glassMl: glassMl)
                        Button {
                            change(count)
                        } label: {
                            Text("+\(ml) ml").font(.subheadline.weight(.semibold))
                                .z2NumberLine(minScale: 0.7).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(SurfacePrimaryButtonStyle())
                        .accessibilityLabel(T("ns.water.add.a11y", ml))
                        .accessibilityHint(Z2Voice.isOn() ? T("s2.voice.water.add.hint") : "")
                    }
                    Button {
                        change(-1)
                    } label: {
                        Image(systemName: "minus").frame(width: 24)
                    }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
                    .disabled(glasses == 0)
                    .accessibilityLabel(T("alltag.water.remove"))
                    .accessibilityHint(Z2Voice.isOn() ? T("s2.voice.water.remove.hint") : "")
                }
                if Z2WaterSheet.isOn() {
                    Button {
                        showsWaterSheet = true
                    } label: {
                        Label(T("z2.water.sheet.open"), systemImage: "drop.circle")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
                    .accessibilityHint(T("z2.water.sheet.open.hint"))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func change(_ delta: Int) {
        EverydayLog.standard.addGlass(delta, on: .now)
        glasses = EverydayLog.standard.glasses(on: .now)
        Haptics.success()
    }
}

/// Schnellknöpfe für Wasser (D24, D189). Gespeichert wird in ganzen Gläsern (`EverydayLog`). Die Knöpfe stehen deshalb
/// für 1, 2 und 3 Gläser, und der Text zeigt genau die Menge, die damit gebucht wird (Glasgröße mal Gläser).
enum NewWaterAmounts {
    static let quickGlasses: [Int] = [1, 2, 3]

    /// Menge in ml, die der Knopf für `glasses` Gläser druckt und bucht.
    static func milliliters(glasses: Int, glassMl: Int) -> Int {
        EverydayRules.milliliters(glasses: glasses, glassMl: glassMl)
    }

    /// Die Wasser-Karte erscheint nur, wenn der Schutz Wasser zeigt UND der Nutzer „Wasser erfassen“ eingeschaltet hat.
    static func showsCard(protectionShows: Bool, waterOn: Bool) -> Bool { protectionShows && waterOn }
}
