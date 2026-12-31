import SwiftUI
import UIKit
import PhotoCore

/// „Kein Netz“ in der neuen Gestaltung (`LookVariant.bold`), liegt über der Fehlerseite des Kerns: das eigene Foto, darunter im Wasser vier
/// Arten zum Antippen. Ein Tipp führt zum Eintrag von Hand mit genau diesem Foto; die Regeln rechnet das iPhone.
struct BoldOffline: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(WaterView.waterKey) private var defaultWater = ""
    @AppStorage(ClubRules.storageKey) private var clubRaw = ""
    let scan: OfflineScan
    let onPick: (FishSpecies) -> Void
    let onRetry: () -> Void
    let onClose: () -> Void

    @State private var now = FangClock.now
    @State private var picking = false
    /// In der Artenliste gewählt. Weiter geht es erst, wenn das Blatt zu ist: Zwei Blätter gleichzeitig gehen verloren.
    @State private var picked: FishSpecies?

    private var large: Bool { typeSize.isAccessibilitySize }
    private var screen: CGFloat { FangScreen.bounds.height }
    private var isSmall: Bool { screen < 700 }

    private var rules: OfflineRules {
        let profile = AnglerProfile(answers: OnboardingStore.load())
        let moment: CatchMoment? = CatchMoment.known(scan.origin, now: now, shot: scan.shot)
        // Das zuletzt benutzte Gewässer passt nur zu einem Fang von eben.
        let water: String = moment?.isHere == true ? defaultWater : ""
        let clubs = ClubRules.all(clubRaw)
        return OfflineRules(species: OfflineRules.choices(profile.targets), region: profile.region, date: moment?.date, now: now,
                            water: water) { clubs[$0.rawValue] }
    }

    var body: some View {
        let rules = self.rules
        GeometryReader { geo in
            VStack(spacing: 0) {
                photo(top: geo.safeAreaInsets.top)
                ScrollView {
                    VStack(spacing: 0) {
                        head(rules)
                        water(rules)
                        if large { buttons.padding(.bottom, 16).background(BoldWater.deep) }
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                // Über den Anfang hinaus kommt heller Grund, darunter tiefes Wasser.
                .background {
                    VStack(spacing: 0) {
                        FangStyle.paper
                        BoldWater.deep
                    }
                }
                if !large { bar }
            }
        }
        .background(BoldWater.deep.ignoresSafeArea())
        .keepsFresh($now)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .onAppear(perform: announce)
        .sheet(isPresented: $picking, onDismiss: usePicked) {
            SpeciesPicker(selection: Binding(get: { picked ?? .other }, set: { picked = $0 }),
                          targets: AnglerProfile(answers: OnboardingStore.load()).targets)
        }
    }

    private func usePicked() {
        guard let chosen = picked else { return }
        picked = nil
        onPick(chosen)
    }

    private func announce() {
        guard UIAccessibility.isVoiceOverRunning else { return }
        let text = T("offline.title")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            UIAccessibility.post(notification: .screenChanged, argument: text)
        }
    }

    // MARK: Foto

    /// Das eigene Foto bis hinter die Uhr, es rollt nicht mit: So läuft nie Text unter der Uhr oder dem Kreuz durch.
    private func photo(top: CGFloat) -> some View {
        let height = max(OfflineLayout.photo(screen: screen, large: large) - top, 60)
        return Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background {
                Color.clear
                    .overlay { Image(uiImage: scan.image).resizable().scaledToFill() }
                    .clipped()
                    .overlay(alignment: .top) {
                        // Grund für die Uhr: hell bei dunkler Schrift, nachts umgekehrt.
                        LinearGradient(colors: [FangStyle.paper.opacity(0.8), FangStyle.paper.opacity(0)], startPoint: .top, endPoint: .bottom)
                            .frame(height: top + 24)
                    }
                    .ignoresSafeArea(edges: .top)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .overlay(alignment: .topTrailing) {
                FangCircleButton(symbol: "xmark", label: T("common.close"), action: onClose)
                    .padding(.trailing, 16)
                    .padding(.top, 4)
            }
    }

    // MARK: Worte

    private func head(_ rules: OfflineRules) -> some View {
        VStack(alignment: .leading, spacing: isSmall ? 2 : 5) {
            Text(T("offline.title"))
                .font(FangStyle.font(isSmall ? 22 : 25, .semibold))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T(rules.hasRules ? "offline.sub" : "offline.sub.none"))
                .font(FangStyle.font(isSmall ? 15 : 17))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, isSmall ? 12 : 18)
        .padding(.bottom, isSmall ? 14 : 22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FangStyle.paper)
    }

    // MARK: Wasser

    private func water(_ rules: OfflineRules) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(rules.rows) { row in
                Button {
                    Haptics.tap()
                    onPick(row.species)
                } label: {
                    rowLabel(row)
                }
                .buttonStyle(.plain)
                Rectangle().fill(Color.white.opacity(0.22)).frame(height: 1).padding(.horizontal, FangStyle.gutter)
            }
            // Dass der Versuch nichts kostet, steht wie auf der Seite des Kerns dabei.
            Text((rules.lines + [T("offline.notCounted")]).joined(separator: " "))
                .font(FangStyle.font(isSmall ? 14 : 15))
                .foregroundStyle(Color.white)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, isSmall ? 8 : 12)
                .padding(.bottom, 20)
        }
        .padding(.top, isSmall ? 6 : 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            // Hell nur an der Linie: Unter den Worten ist das Wasser dunkel genug für weiße Schrift.
            LinearGradient(colors: [BoldWater.even, BoldWater.deep], startPoint: .top, endPoint: .bottom)
                .overlay(alignment: .top) {
                    LinearGradient(colors: [BoldWater.upper, BoldWater.upper.opacity(0)], startPoint: .top, endPoint: .bottom)
                        .frame(height: 26)
                }
                .accessibilityHidden(true)
        }
        .overlay(alignment: .top) { BoldWaveLine(water: BoldWater.upper).offset(y: -10) }
    }

    @ViewBuilder private func rowLabel(_ row: OfflineRules.Row) -> some View {
        let height = OfflineLayout.row(screen: screen)
        Group {
            if large {
                VStack(alignment: .leading, spacing: 8) {
                    fish(row.species, row: height)
                    HStack(spacing: 8) {
                        words(row)
                        Spacer(minLength: 0)
                        chevron
                    }
                }
                .padding(.vertical, 14)
            } else {
                HStack(spacing: 14) {
                    fish(row.species, row: height).frame(width: height * 1.7)
                    words(row)
                    Spacer(minLength: 0)
                    chevron
                }
                .padding(.vertical, 4)
                .frame(minHeight: height)
            }
        }
        .padding(.horizontal, FangStyle.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color.white)
            .accessibilityHidden(true)
    }

    private func fish(_ species: FishSpecies, row: CGFloat) -> some View {
        let figure = FishFigure.of(species)
        let width = OfflineLayout.fish(ratio: figure.ratio, row: row)
        return Image(figure.assetName)
            .resizable()
            .interpolation(.high)
            .frame(width: width, height: width * figure.ratio)
            .shadow(color: Color.black.opacity(0.35), radius: 4, y: 4)
            .accessibilityHidden(true)
    }

    private func words(_ row: OfflineRules.Row) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(row.species.title)
                .font(FangStyle.font(isSmall ? 18 : 20, .semibold))
                .wholeWords(row.species.title)
            ForEach(row.facts, id: \.self) { fact in
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    if row.isClosed {
                        Image(systemName: "exclamationmark.octagon.fill").font(.system(size: 14, weight: .semibold)).accessibilityHidden(true)
                    }
                    Text(fact).fixedSize(horizontal: false, vertical: true)
                }
                .font(FangStyle.font(15, row.isClosed ? .bold : .regular))
            }
        }
        .foregroundStyle(Color.white)
        .multilineTextAlignment(.leading)
    }

    // MARK: Knöpfe

    private var buttons: some View {
        FangStack(spacing: 10) {
            Button(T("offline.other")) { picking = true }
                .buttonStyle(BoldWaterButtonStyle())
            Button(T("offline.retry")) {
                Haptics.tap()
                onRetry()
            }
            .buttonStyle(BoldWaterOutlineStyle())
        }
        .padding(.horizontal, FangStyle.gutter)
        .frame(maxWidth: .infinity)
    }

    private var bar: some View {
        buttons
            .padding(.top, 8)
            .padding(.bottom, 10)
            .background(BoldWater.deep.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) {
                LinearGradient(colors: [BoldWater.deep.opacity(0), BoldWater.deep], startPoint: .top, endPoint: .bottom)
                    .frame(height: 18)
                    .offset(y: -18)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}

/// Zweiter Knopf auf dem Wasser: weißer Umriss.
struct BoldWaterOutlineStyle: ButtonStyle {
    @Environment(\.dynamicTypeSize) private var typeSize

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(FangStyle.font(17, .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(Color.white)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 76 : 56)
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.75), lineWidth: 1.5))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Capsule())
    }
}
