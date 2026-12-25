import SwiftUI
import PhotoCore

/// Paket WW-0070 (nur mit `NewSurface.isOn`): einmalige Einrichtung beim dritten „Weitergeben“ (WW-0163) und im Profil.
/// Ein Bildschirm: Börsen nach Land (vorausgewählt für das eigene), PLZ, Versand, Preisart, „Fertig“ fest unten.
/// Mit passender Vorauswahl genügen 4 Tipper (`BoerseSetup.Step`). Keine Anmeldung, keine Passwörter, nichts wird übertragen.
/// Ohne eigene Animationen (Bewegung nur über `WWMotion`; hier ändert sich nichts animiert).
/// Steht ohne eigenen `NavigationStack`: Das Blatt legt einen darum, im Profil liegt sie im Stapel des Profils.
struct BoerseSetupView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    private let country: BoerseCountry
    /// Aus dem Profil („Postleitzahl und Versand“): die gemeinsame Postleitzahl gleich mit abfragen.
    private let asksZip: Bool
    @State private var setup: BoerseSetup
    @FocusState private var zipFocused: Bool
    /// WW-0097: Preis-Vorliebe (gespeichert sofort, nur lokal).
    @AppStorage(PricePreference.key) private var pricePref = PricePreference.same.rawValue
    /// Nach dem Speichern; `nil` = einfach schließen (Profil).
    var onFinish: (() -> Void)?
    /// „Abbrechen“ im Blatt: nichts wird gespeichert; `nil` = kein solcher Knopf (Profil, dort gilt „Zurück“).
    var onCancel: (() -> Void)?
    /// WW-0277 (Video 10.12., E18): Versandart als Unterpunkt von „Versand“ (nur bei „Mit Versand“); gespeichert mit „Fertig“.
    @State private var shipMode: ShippingChoice

    init(country: BoerseCountry = .current, onFinish: (() -> Void)? = nil, onCancel: (() -> Void)? = nil,
         asksZip: Bool = false) {
        self.country = country
        self.asksZip = asksZip
        self.onFinish = onFinish
        self.onCancel = onCancel
        _setup = State(initialValue: BoerseSetup.load(country: country))
        let stored = ShippingChoice(rawValue: UserDefaults.standard.string(forKey: Selling.shippingKey) ?? "") ?? .unset
        _shipMode = State(initialValue: Video12Shipping.mode(from: stored))
    }

    /// WW-0277: Versandart hier statt als eigene Zeile im Profil (die liegt dann im Archiv).
    private var showsShipMode: Bool { Video12Archive.hides(.profileShipping) }
    /// WW-0277 (Video 10.12., E19): Postleitzahl ab Werk nur auf dem Weg aus dem Profil (PLZ je Börse bleibt).
    private var showsZip: Bool { asksZip || !Video12Archive.hides(.setupOnce) }

    /// Börsen nach Land: das eigene zuerst mit allen, die es dort gibt; die übrigen stehen nur bei ihrem ersten Land.
    static func groups(_ offered: [Boerse], country: BoerseCountry) -> [(country: BoerseCountry, boersen: [Boerse])] {
        let own = offered.filter { $0.countries.contains(country) }
        let rest = offered.filter { !$0.countries.contains(country) }
        var groups: [(country: BoerseCountry, boersen: [Boerse])] = []
        if !own.isEmpty { groups.append((country: country, boersen: own)) }
        for boerse in rest {
            guard let land = boerse.countries.first, !groups.contains(where: { $0.country == land }) else { continue }
            groups.append((country: land, boersen: rest.filter { $0.countries.first == land }))
        }
        return groups
    }

    /// Versand und Versandart in einer Frage.
    private var shipping: ShippingChoice? {
        switch setup.ships {
        case true?: return shipMode
        case false?: return .pickup
        case nil: return nil
        }
    }

    private func choose(_ choice: ShippingChoice) {
        setup.ships = choice != .pickup
        if choice != .pickup { shipMode = choice }
    }

    var body: some View {
        let style = SurfaceStyle.current
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                head.padding(.bottom, 4)
                markets
                if showsZip { zipField }
                section(T("boerse.setup.shipping")) {
                    ChipFlow {
                        ForEach([ShippingChoice.both, .ship, .pickup]) { choice in
                            ChoiceChip(label: choice.title, on: shipping == choice) { choose(choice) }
                        }
                    }
                }
                section(T("price.kind.title")) {
                    SegmentSwitch(options: [(value: false, label: PriceKind.fixed.label), (value: true, label: T("show.price.negotiable"))],
                                  selection: setup.negotiable) { setup.negotiable = $0 }
                }
                prefRow
            }
            .padding(.horizontal, 20)
            .padding(.top, onCancel == nil ? 4 : 16)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollIndicatorsFlash(onAppear: true)
        .scrollDismissesKeyboard(.interactively)
        .background(style.background.color.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomArea {
                Text(T(setup.canFinish ? "setup.privacy" : "boerse.setup.none"))
                    .font(.footnote).foregroundStyle(setup.canFinish ? style.secondaryText.color : style.accentText.color)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 4)
                SurfacePrimaryButton(action: finish) { ButtonText(T("boerse.setup.finish")) }
                    .disabled(!setup.canFinish)
                    .accessibilityIdentifier("finishSetup")
            }
        }
        .modifier(SetupBar(pushed: onCancel == nil))
        .toolbar {
            ToolbarItem(placement: .keyboard) {
                Button(T("common.done")) { zipFocused = false }
            }
        }
    }

    private var head: some View {
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .top, spacing: 12) {
                Text(T("boerse.setup.title")).font(.title.weight(.semibold)).foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 7)
                Spacer(minLength: 0)
                if let onCancel {
                    Button(action: onCancel) { RoundIcon(systemImage: "xmark", onPage: true) }.buttonStyle(.plain)
                        .accessibilityLabel(T("common.cancel"))
                }
            }
            // WW-0249: solange nichts eingerichtet ist, gelten die üblichen Börsen des Landes (nicht doppelt im Blatt beim Weitergeben).
            Text(T(onFinish == nil && !BoerseSetup.isDone() ? "boerse.setup.notYet" : "setup.lead"))
                .font(.body).foregroundStyle(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var markets: some View {
        let groups = Self.groups(Boerse.offered(for: country), country: country)
        if let first = groups.first { land(first.country, first.boersen) }
        if groups.count > 1 {
            // Kleine Gruppen stehen nebeneinander, wenn sie passen.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 28) {
                    ForEach(groups.dropFirst(), id: \.country) { group in
                        section(group.country.name) { HStack(spacing: PhoneSize.isNarrow ? 6 : 8) { chips(group.boersen) } }.fixedSize()
                    }
                }
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(groups.dropFirst(), id: \.country) { group in land(group.country, group.boersen) }
                }
            }
        }
    }

    private func land(_ land: BoerseCountry, _ boersen: [Boerse]) -> some View {
        section(land.name) { ChipFlow { chips(boersen) } }
    }

    private func chips(_ boersen: [Boerse]) -> some View {
        ForEach(boersen) { boerse in
            ChoiceChip(label: boerse.name, on: setup.chosen.contains(boerse.id)) { setup.toggle(boerse.id) }
                .accessibilityIdentifier("setupMarket." + boerse.id.rawValue)
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.body.weight(.semibold)).foregroundStyle(SurfaceStyle.current.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    /// WW-0079: nur, wenn eine gewählte Börse einen Ort braucht, mit kurzem Grund.
    @ViewBuilder
    private var zipField: some View {
        let style = SurfaceStyle.current
        let zipBoersen = BoerseSetup.zipNeededBy(setup.chosen)
        if !zipBoersen.isEmpty {
            section(T("boerse.setup.zip")) {
                TextField(text: Binding(get: { setup.zip }, set: { setup.zip = BoerseSetup.cleanZip($0) }),
                          prompt: Text(T("boerse.setup.zip.placeholder")).foregroundStyle(style.secondaryTextOnTint.color)) { Text(T("boerse.setup.zip")) }
                    .keyboardType(.numberPad)
                    .textContentType(.postalCode)
                    .focused($zipFocused)
                    .font(.body).foregroundStyle(style.primaryText.color)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(style.secondaryButtonFill.color, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                Text(T("boerse.setup.zip.why", zipBoersen.map(\.name).joined(separator: ", ")))
                    .font(.footnote).foregroundStyle(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// WW-0097: Preis-Vorliebe für den vorgewählten Preis, als Menüzeile.
    private var prefRow: some View {
        let style = SurfaceStyle.current
        let chosen = PricePreference(rawValue: pricePref) ?? .same
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
        return Menu {
            Picker(T("pricePref.title"), selection: $pricePref) {
                ForEach(PricePreference.allCases) { Text($0.label).tag($0.rawValue) }
            }
        } label: {
            layout {
                Text(T("pricePref.title")).font(.body).foregroundStyle(style.primaryText.color)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                HStack(spacing: 6) {
                    Text(chosen.label).font(.subheadline)
                    Image(systemName: "chevron.up.chevron.down").font(.caption2.weight(.semibold)).accessibilityHidden(true)
                }
                .foregroundStyle(style.primaryText.color)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("pricePref.title"))
        .accessibilityValue(chosen.label)
    }

    private func finish() {
        Haptics.tick()
        setup.save()
        // WW-0277: Versandart aus dem Unterpunkt (nur mit Versand; „Nur Abholung“ setzt `save` schon).
        if showsShipMode, setup.ships == true {
            UserDefaults.standard.set(shipMode.rawValue, forKey: Selling.shippingKey)
        }
        if let onFinish { onFinish() } else { dismiss() }
    }
}

/// Im Profil die oberste Zeile mit „Zurück“; im Blatt steht das „X“ neben der Überschrift.
private struct SetupBar: ViewModifier {
    let pushed: Bool

    func body(content: Content) -> some View {
        if pushed { content.subpageBar("") } else { content.toolbar(.hidden, for: .navigationBar) }
    }
}
