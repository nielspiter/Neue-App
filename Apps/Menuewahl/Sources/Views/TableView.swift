import SwiftUI
import SwiftData
import PhotoCore

/// Hauptseite „Am Tisch“: Teller nach Hunger wählen, Speisekarte fotografieren.
struct TableView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var schriftgrad
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung
    @Query(sort: \Visit.date, order: .reverse) private var visits: [Visit]
    @AppStorage(Hunger.storageKey) private var hungerRaw = Hunger.normal.rawValue
    @State private var profile = DinerProfile(answers: OnboardingStore.load())
    let onScan: () -> Void
    /// Karte als PDF aus „Dateien“ öffnen.
    let onPDF: () -> Void
    let onShowProfile: () -> Void

    private var hunger: Hunger { Hunger(rawValue: hungerRaw) ?? .normal }
    private var isLarge: Bool { schriftgrad.isAccessibilitySize }

    /// Letzte Karte der letzten Stunden, bei der noch nichts gewählt wurde.
    private var openDecision: Visit? {
        guard let last = visits.first, last.chosenRank == nil, last.analysis?.isUsable == true,
              last.date > CoreClock.now.addingTimeInterval(-6 * 3600) else { return nil }
        return last
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLarge { largePage } else { page }
            }
            .seitengrund()
            .toolbar(.hidden, for: .navigationBar)
            .onAppear { profile = DinerProfile(answers: OnboardingStore.load()) }
        }
    }

    // MARK: Übliche Schrift

    /// Vor dem ersten Restaurant fehlt eine Zeile: Der Platz wird Luft um Tuch, Knopf und Zeilen.
    private var luft: Bool { visits.isEmpty }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Seitentitel(titel: T("table.scan.title"), satz: T("table.scan.sub"))
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                table
                scanButton(T("scan.button"))
                    .padding(.horizontal, 24)
                    .padding(.top, luft ? 20 : 16)
                rows.padding(.horizontal, 24).padding(.vertical, luft ? 10 : 4)
            }
        }
    }

    /// Mitte und Größe je Teller auf 393 pt Breite.
    private func platz(_ hunger: Hunger) -> (x: CGFloat, y: CGFloat, d: CGFloat) {
        switch hunger {
        case .light: return (84, 80, 104)
        case .normal: return (120, 268, 140)
        case .big: return (284, 112, 160)
        }
    }

    private var table: some View {
        GeometryReader { geo in
            let faktor = geo.size.width / 393
            let wahl = platz(hunger)
            let versatz: CGFloat = luft ? 8 : 0
            ZStack {
                Tischtuch()
                Besteck(durchmesser: wahl.d)
                    .position(x: wahl.x * faktor, y: wahl.y + versatz)
                ForEach(Hunger.allCases) { stufe in
                    let ort = platz(stufe)
                    plate(stufe, durchmesser: ort.d)
                        .position(x: ort.x * faktor, y: ort.y + versatz)
                }
            }
        }
        .frame(height: luft ? 368 : 352)
        .clipped()
    }

    private func plate(_ stufe: Hunger, durchmesser: CGFloat) -> some View {
        Button { choose(stufe) } label: {
            Teller(durchmesser: durchmesser, gewaehlt: stufe == hunger) {
                Text(stufe.title)
                    .font(.body.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("table.hunger.a11y", stufe.title))
        .accessibilityAddTraits(stufe == hunger ? .isSelected : [])
    }

    private func choose(_ stufe: Hunger) {
        guard stufe != hunger else { return }
        Haptics.tick()
        withAnimation(wenigBewegung ? nil : Animation.easeInOut(duration: 0.35)) { hungerRaw = stufe.rawValue }
    }

    // MARK: Größte Schrift: ein Teller, darunter die Wahl als Liste, der Knopf steht fest unten

    private var largePage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Titel und Teller bleiben so klein, dass alle drei Stufen ohne Rollen zu sehen sind.
                Seitentitel(titel: T("table.scan.title"))
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                Tischtuch()
                    .frame(height: 168)
                    .overlay {
                        Teller(durchmesser: 132, gewaehlt: true) {
                            Text(hunger.shortTitle)
                                .font(.system(size: 28, weight: .semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.5)
                        }
                    }
                    .clipped()
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("table.hunger")).font(.body.weight(.semibold)).padding(.vertical, 8)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Hunger.allCases) { stufe in
                        Haarlinie()
                        hungerRow(stufe)
                    }
                    rows.padding(.top, 24)
                }
                .foregroundStyle(Farbe.tinte)
                .padding(.horizontal, 20)
            }
        }
        // Bildschirmfoto der unteren Hälfte (`-shotEnd YES`).
        .defaultScrollAnchor(UserDefaults.standard.bool(forKey: "shotEnd") ? .bottom : .top)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            scanButton(T("scan.button.short"))
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Farbe.grund)
                .weicheOberkante()
        }
    }

    private func hungerRow(_ stufe: Hunger) -> some View {
        Button { choose(stufe) } label: {
            HStack {
                Text(stufe.shortTitle).fontWeight(stufe == hunger ? .semibold : .regular)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Spacer(minLength: 8)
                if stufe == hunger { Image(systemName: "checkmark").fontWeight(.semibold).accessibilityHidden(true) }
            }
            .font(.body)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(stufe == hunger ? .isSelected : [])
    }

    // MARK: Knopf und Zeilen

    private func scanButton(_ title: String) -> some View {
        Button {
            Haptics.tap()
            onScan()
        } label: {
            HStack(spacing: 10) {
                // In größter Schrift fest, sonst stößt die Kamera an den runden Rand des Knopfs.
                Image(systemName: "camera")
                    .font(isLarge ? .system(size: 32, weight: .semibold) : nil)
                    .accessibilityHidden(true)
                Text(title).lineLimit(1).minimumScaleFactor(0.5)
            }
            .padding(.horizontal, isLarge ? 14 : 0)
        }
        .buttonStyle(.primary)
        .accessibilityLabel(T("scan.button"))
        .accessibilityIdentifier("table.scan")
    }

    @ViewBuilder private var rows: some View {
        VStack(spacing: 0) {
            Button(action: onPDF) { Zeile(titel: T("table.pdf")) }
                .accessibilityIdentifier("table.pdf")
            Haarlinie()
            Button(action: onShowProfile) {
                Zeile(titel: profile.summary, wert: T("table.edit"), wertIstAktion: true, pfeil: false)
            }
            if let openDecision {
                Haarlinie()
                NavigationLink { VisitDetailView(visit: openDecision) } label: { Zeile(titel: T("table.open.title", openDecision.displayName)) }
            } else if let last = visits.first {
                Haarlinie()
                NavigationLink { VisitDetailView(visit: last) } label: { Zeile(titel: T("table.last", last.displayName)) }
            }
            if !core.purchases.hasAccess {
                Haarlinie()
                Button { core.isPaywallPresented = true } label: { Zeile(titel: MenuInsights.freeText(core.gate.freeScansLeft)) }
            }
        }
        .buttonStyle(.plain)
    }
}
