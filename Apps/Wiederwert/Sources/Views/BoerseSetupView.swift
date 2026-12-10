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
    @State private var setup: BoerseSetup
    @FocusState private var zipFocused: Bool
    /// WW-0097: Preis-Vorliebe (gespeichert sofort, nur lokal).
    @AppStorage(PricePreference.key) private var pricePref = PricePreference.same.rawValue
    /// Nach dem Speichern; `nil` = einfach schließen (Profil).
    var onFinish: (() -> Void)?
    /// „Abbrechen“ im Blatt: nichts wird gespeichert; `nil` = kein solcher Knopf (Profil, dort gilt „Zurück“).
    var onCancel: (() -> Void)?

    init(country: BoerseCountry = .current, onFinish: (() -> Void)? = nil, onCancel: (() -> Void)? = nil) {
        self.country = country
        self.onFinish = onFinish
        self.onCancel = onCancel
        _setup = State(initialValue: BoerseSetup.load(country: country))
    }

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
                Text(T("boerse.setup.lead", country.name))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 0) {
                    ForEach(Boerse.offered(for: country)) { boerse in
                        boerseRow(boerse, style: style)
                    }
                }
                .surfaceCard()
                if !setup.canFinish {
                    Text(T("boerse.setup.none"))
                        .textRole(.note)
                        .foregroundColor(style.secondaryText.color)
                }
                VStack(alignment: .leading, spacing: style.spacing.cozy) {
                    Text(T("boerse.setup.once"))
                        .textRole(.bodyStrong)
                        .foregroundColor(style.primaryText.color)
                        .accessibilityAddTraits(.isHeader)
                    // WW-0079: nur, wenn eine gewählte Börse einen Ort braucht, mit kurzem Grund.
                    let zipBoersen = BoerseSetup.zipNeededBy(setup.chosen)
                    if !zipBoersen.isEmpty {
                        TextField(T("boerse.setup.zip.placeholder"), text: Binding(
                            get: { setup.zip },
                            set: { setup.zip = BoerseSetup.cleanZip($0) }))
                            .keyboardType(.numberPad)
                            .textContentType(.postalCode)
                            .focused($zipFocused)
                            .textRole(.body)
                            .padding(style.spacing.s)
                            .overlay(RoundedRectangle(cornerRadius: style.thumbnailRadius, style: .continuous)
                                .stroke(style.cardBorder.color, lineWidth: 1))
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
                    Text(T("boerse.setup.price"))
                        .textRole(.note)
                        .foregroundColor(style.secondaryText.color)
                    Picker(T("boerse.setup.price"), selection: $setup.negotiable) {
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
                    .adaptiveSegments()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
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
                    Button(T("common.cancel")) { onCancel() }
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
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func finish() {
        Haptics.tick()
        setup.save()
        if let onFinish { onFinish() } else { dismiss() }
    }
}
