import SwiftUI
import PhotoCore

/// Paket WW-0070 (nur mit `NewSurface.isOn`): einmalige Einrichtung beim dritten „Weitergeben“ (WW-0163) und im Profil.
/// Ein Bildschirm: Börsen (vorausgewählt nach Land), PLZ, Versand ja/nein, VB ja/nein, „Fertig“.
/// Mit passender Vorauswahl genügen 4 Tipper (`BoerseSetup.Step`). Keine Anmeldung, keine Passwörter, nichts wird übertragen.
/// Ohne eigene Animationen (Bewegung nur über `WWMotion`; hier ändert sich nichts animiert).
/// Steht ohne eigenen `NavigationStack`: Das Blatt legt einen darum, im Profil liegt sie im Stapel des Profils.
struct BoerseSetupView: View {
    @Environment(\.dismiss) private var dismiss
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

    /// WW-0277: Unterpunkt „Versandart“ in der neuen Oberfläche (die eigene Zeile im Profil liegt dann im Archiv).
    private var showsShipMode: Bool { Video12Archive.hides(.profileShipping) }
    /// WW-0277 (Video 10.12., E19): „Einmal fragen statt jedes Mal“ mit Postleitzahl im Archiv (PLZ je Börse bleibt).
    private var showsOnceBlock: Bool { asksZip || !Video12Archive.hides(.setupOnce) }

    var body: some View {
        let style = SurfaceStyle.current
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                Text(T("boerse.setup.title"))
                    .textRole(.title)
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                // WW-0249: Erklärung, die vorher als zweizeiliger Zweittext an der Profil-Zeile stand.
                if onFinish == nil, !BoerseSetup.isDone() {  // im Einrichtungsblatt beim Weitergeben nicht doppelt
                    Text(T("boerse.setup.notYet"))
                        .textRole(.note)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Mit dem Fenster der Börse (Test-Fassungen) meldet man sich auch in der App an; der bisherige Satz wäre falsch.
                Text(T(MarketWindow.available ? "boerse.setup.lead.window" : "boerse.setup.lead", country.name))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 0) {
                    ForEach(Boerse.offered(for: country)) { boerse in
                        boerseRow(boerse, style: style)
                        RowLine()
                    }
                }
                if !setup.canFinish {
                    Text(T("boerse.setup.none"))
                        .textRole(.note)
                        .foregroundColor(style.secondaryText.color)
                }
                VStack(alignment: .leading, spacing: style.spacing.cozy) {
                    if showsOnceBlock, !asksZip {
                        Text(T("boerse.setup.once"))
                            .textRole(.bodyStrong)
                            .foregroundColor(style.primaryText.color)
                            .accessibilityAddTraits(.isHeader)
                    }
                    // WW-0079: nur, wenn eine gewählte Börse einen Ort braucht, mit kurzem Grund.
                    let zipBoersen = BoerseSetup.zipNeededBy(setup.chosen)
                    if !zipBoersen.isEmpty, showsOnceBlock {
                        TextField(T("boerse.setup.zip.placeholder"), text: Binding(
                            get: { setup.zip },
                            set: { setup.zip = BoerseSetup.cleanZip($0) }))
                            .keyboardType(.numberPad)
                            .textContentType(.postalCode)
                            .focused($zipFocused)
                            .textRole(.body)
                            .padding(style.spacing.s)
                            .frame(minHeight: 52)
                            .background(style.secondaryButtonFill.color, in: RoundedRectangle(cornerRadius: style.thumbnailRadius, style: .continuous))
                            .accessibilityLabel(T("boerse.setup.zip"))
                        Text(T("boerse.setup.zip.why", zipBoersen.map(\.name).joined(separator: ", ")))
                            .textRole(.note)
                            .foregroundColor(style.secondaryText.color)
                    }
                    Text(T("boerse.setup.shipping"))
                        .textRole(.note)
                        .foregroundColor(style.secondaryText.color)
                    Picker(T("boerse.setup.shipping"), selection: $setup.ships) {
                        Text(T("boerse.setup.ship.yes")).tag(Bool?.some(true))
                        Text(T("boerse.setup.ship.no")).tag(Bool?.some(false))
                    }
                    .adaptiveSegments()
                    // WW-0277 (Video 10.12., E18): Versandart nur, wenn Versand gewählt ist.
                    if showsShipMode, setup.ships == true {
                        Text(T("ww277.shipMode"))
                            .textRole(.note)
                            .foregroundColor(style.secondaryText.color)
                        Picker(T("ww277.shipMode"), selection: $shipMode) {
                            ForEach(Video12Shipping.modes) { Text($0.title).tag($0) }
                        }
                        .adaptiveSegments()
                    }
                    // WW-0277: In der neuen Oberfläche heißt die Frage „Festpreis oder VB“ (Voreinstellung für neue Inserate).
                    Text(NewSurface.isOn ? T("ww277.priceKind") : T("boerse.setup.price"))
                        .textRole(.note)
                        .foregroundColor(style.secondaryText.color)
                    Picker(NewSurface.isOn ? T("ww277.priceKind") : T("boerse.setup.price"), selection: $setup.negotiable) {
                        Text(T("boerse.setup.vb.yes")).tag(Bool?.some(true))
                        Text(T("boerse.setup.vb.no")).tag(Bool?.some(false))
                    }
                    .adaptiveSegments()
                    // WW-0097: Preis-Vorliebe für den vorgewählten Preis.
                    Text(T("pricePref.title"))
                        .textRole(.note)
                        .foregroundColor(style.secondaryText.color)
                    Picker(T("pricePref.title"), selection: $pricePref) {
                        ForEach(PricePreference.allCases) { Text($0.label).tag($0.rawValue) }
                    }
                    // Als Menü: „Mitte der Orientierung“ passt nicht in ein Drittel der Breite.
                    .adaptiveSegments(menuOnSurface: true)
                    .barInk()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, style.spacing.s)
                Text(T("boerse.setup.privacy"))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                SurfacePrimaryButton(action: finish) {
                    Text(T("boerse.setup.finish"))
                }
                .disabled(!setup.canFinish)
            }
            .padding(.horizontal, style.spacing.m)
            .padding(.vertical, style.spacing.l)
        }
        .background(style.background.color.ignoresSafeArea())
        .navigationTitle(T("profile.boersen"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let onCancel {
                ToolbarItem(placement: .cancellationAction) {
                    Group {
                        Button(T("common.cancel")) { onCancel() }
                    }
                    .barInk()
                }
            }
            ToolbarItem(placement: .keyboard) {
                Button(T("common.done")) { zipFocused = false }
            }
        }
    }

    private func boerseRow(_ boerse: Boerse, style: SurfaceStyle) -> some View {
        let on = setup.chosen.contains(boerse.id)
        return Button {
            setup.toggle(boerse.id)
        } label: {
            HStack(spacing: style.spacing.cozy) {
                Image(systemName: on ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(on ? style.accent.color : style.secondaryText.color)
                    .accessibilityHidden(true)
                Text(boerse.name)
                    .textRole(.body)
                    .foregroundColor(style.primaryText.color)
                Spacer(minLength: 0)
                Text(boerse.countries.map { $0.rawValue.uppercased() }.joined(separator: " · "))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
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
