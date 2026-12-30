import SwiftUI
import PhotoCore

/// Fahrgestellnummer eintippen und auf dem iPhone entschlüsseln.
/// Kein Netz, keine KI, gratis.
struct VinView: View {
    @Environment(GarageStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Aktuelles Auto: Ohne eigene Nummer bekommt es die eingetippte; sonst fragt das Speichern, wem sie gehört.
    let car: Car?
    /// Fertig; mit Auto = Rundgang starten.
    let onDone: (Car?) -> Void

    @State private var text = ""
    @State private var showMore = false
    @State private var isSaving = false
    @State private var askOwner = false
    @State private var walkAfterSave = false
    @State private var showScanner = false
    @FocusState private var focused: Bool

    private var vin: VIN { VIN(text) }
    private var year: Int { Calendar(identifier: .gregorian).component(.year, from: Date()) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    TitleText(text: vin.isWellFormed ? sentence : T("vin.title"), size: 28)
                    HStack(spacing: 4) {
                        numberField
                        if vin.isWellFormed, VinScannerView.isSupported { scanAgain }
                    }
                    .padding(.leading, 14)
                    .padding(.trailing, 4)
                    .frame(minHeight: 52)
                    .background(Lupe.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    if !vin.isWellFormed, VinScannerView.isSupported {
                        Button {
                            focused = false
                            showScanner = true
                        } label: {
                            HStack(spacing: 8) {
                                Glyph(kind: .camera, size: 18)
                                Text(T("vin.scan"))
                            }
                        }
                        .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
                    }
                    if !vin.invalidPositions.isEmpty {
                        FinStrip(vin: vin, large: true, registrationYear: listed?.registrationYear)
                    }
                    status
                    if vin.isWellFormed {
                        comparison
                        hints
                        if typeSize.isAccessibilitySize { actions.padding(.top, 6) }
                    } else {
                        Text(T("vin.where")).lupe(.body).foregroundStyle(Lupe.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(Lupe.margin)
                .padding(.bottom, 12)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if vin.isWellFormed, !typeSize.isAccessibilitySize {
                    actions.lupeBottomBar()
                }
            }
            .lupeScreen()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    SheetCloseButton { dismiss() }
                }
            }
        }
        // Wegwischen verlöre die getippte Nummer; das Kreuz schließt weiter.
        .interactiveDismissDisabled(!text.isEmpty && text != (car?.vin ?? ""))
        .sheet(isPresented: $showScanner) {
            VinScannerView { found in text = found.text }
        }
        .onAppear {
            if let car, !car.vin.isEmpty { text = car.vin } else { focused = true }
        }
    }

    private var numberField: some View {
        TextField("WVWZZZAUZGW123456", text: $text)
            .font(.title3.monospaced())
            .minimumScaleFactor(0.7)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .foregroundStyle(Lupe.fg)
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled()
            .focused($focused)
            .onAppear {
                // Nur für Bildschirmfotos (`-shotOpen vin`): Nummer des Beispiel-Autos zeigen.
                if text.isEmpty, UserDefaults.standard.string(forKey: "shotOpen") == "vin" { text = car?.vin ?? "" }
            }
            .onChange(of: text) { _, new in
                let cleaned = String(VIN.clean(new).prefix(17))
                if cleaned != new { text = cleaned }
            }
            .accessibilityLabel(T("form.vin"))
    }

    /// Ist die Nummer da, reicht zum neuen Scannen das Zeichen im Feld.
    private var scanAgain: some View {
        Button {
            focused = false
            showScanner = true
        } label: {
            Glyph(kind: .camera, size: 20).foregroundStyle(Lupe.fg)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("vin.scan"))
    }

    /// Auto, mit dessen Inserat verglichen wird: nur, wenn die Nummer zu ihm gehören kann (noch keine, dieselbe oder berichtigt).
    private var listed: Car? {
        guard let car else { return nil }
        return car.vin.isEmpty || vin.isLikelyCorrection(of: VIN(car.vin)) ? car : nil
    }

    private var modelYearText: String? { vin.modelYearText(referenceYear: year, registrationYear: listed?.registrationYear) }
    private var modelYear: Int? { vin.modelYear(referenceYear: year, registrationYear: listed?.registrationYear) }

    /// Ergebnis als Satz: „Ein Golf VII aus Wolfsburg, Modelljahr 2016.“
    private var sentence: String {
        let name = vin.modelName ?? vin.manufacturer?.brand ?? T("vin.unknownMake")
        switch (vin.plantName, modelYearText) {
        case (let plant?, let y?): return T("vin.sentence.full", name, plant, y)
        case (nil, let y?): return T("vin.sentence.year", name, y)
        case (let plant?, nil): return T("vin.sentence.plant", name, plant)
        case (nil, nil): return T("vin.sentence.name", name)
        }
    }

    @ViewBuilder
    private var status: some View {
        if !vin.invalidPositions.isEmpty {
            Text(T("vin.invalid", vin.invalidPositions.map { String($0) }.joined(separator: ", ")))
                .lupe(.bodyStrong).foregroundStyle(Lupe.warn)
                .fixedSize(horizontal: false, vertical: true)
        } else if !vin.isComplete {
            Text(T("vin.count", vin.text.count)).lupe(.body).foregroundStyle(Lupe.mute)
        } else {
            switch vin.checkResult {
            case .valid:
                label(.check, T("vin.check.valid"), accent: false)
            case .invalid(let expected):
                label(.close, T("vin.check.invalid", String(expected)), accent: true)
            case .notUsed:
                label(.dash, T("vin.check.notUsed"), accent: false)
            case .incomplete:
                EmptyView()
            }
        }
    }

    private func label(_ glyph: GlyphKind, _ text: String, accent: Bool) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Glyph(kind: glyph, size: 18).foregroundStyle(accent ? Lupe.warn : Lupe.fg)
            Text(text).lupe(.body).foregroundStyle(accent ? Lupe.warn : Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Abgleich mit dem Inserat

    private struct Row: Identifiable {
        let id: String
        let field: String
        let decoded: String
        let listing: String
        let match: ListingMatch
    }

    private var rows: [Row] {
        let listingMake = listed?.listingMake ?? ""
        let listingModel = listed?.listingModel ?? ""
        let regYear = listed?.registrationYear
        return [
            Row(id: "make", field: T("vin.row.make"), decoded: vin.manufacturer?.brand ?? "–", listing: listingMake,
                match: ListingMatch.make(vin.manufacturer?.brand, listing: listingMake)),
            Row(id: "model", field: T("vin.row.model"), decoded: vin.modelName.map { "\($0) (\(vin.modelCode ?? ""))" } ?? "–",
                listing: listingModel, match: ListingMatch.model(vin.model, listing: listingModel)),
            Row(id: "year", field: T("vin.row.year"), decoded: modelYearText ?? "–",
                listing: listed?.firstRegistration ?? "", match: ListingMatch.year(modelYear, registrationYear: regYear)),
        ]
    }

    /// Was im Inserat steht; ohne belegte Aussage ausdrücklich „nicht abgeglichen“.
    private func note(_ row: Row) -> String {
        // Steht gar nichts vom Inserat da, sagt das der eine Satz unter der Liste.
        if row.listing.isEmpty { return listed?.listingMake.isEmpty ?? true ? "" : T("vin.notInListing") }
        return T(row.match == .unknown ? "vin.notCompared" : "vin.listing", row.listing)
    }

    private var comparison: some View {
        let all = rows
        let known = all.filter { $0.match != .unknown }
        let matching = known.filter { $0.match == .match }
        return VStack(alignment: .leading, spacing: 0) {
            LupeStack(spacing: 4) {
                Text(T("vin.compare")).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                LupeSpacer()
                if !known.isEmpty {
                    Text(T("vin.compare.count", matching.count, known.count)).lupe(.noteStrong).foregroundStyle(Lupe.fg)
                }
            }
            .padding(.bottom, 6)
            ForEach(all) { row in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Group {
                        switch row.match {
                        case .match: Glyph(kind: .check, size: 16)
                        case .mismatch: Glyph(kind: .close, size: 16).foregroundStyle(Lupe.warn)
                        case .unknown: Glyph(kind: .dash, size: 16).foregroundStyle(Lupe.mute)
                        }
                    }
                    .frame(width: 18)
                    LupeStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(row.field).lupe(.body).foregroundStyle(Lupe.mute).frame(minWidth: 100, alignment: .leading)
                        Text(row.decoded).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                        LupeSpacer()
                        Text(note(row))
                            .lupe(.note).foregroundStyle(row.match == .mismatch ? Lupe.warn : Lupe.mute)
                            .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                    }
                }
                .padding(.vertical, 9)
                .accessibilityElement(children: .combine)
                LupeRule()
            }
            if vin.manufacturer != nil, modelYearText == nil {
                // Viele Marken nutzen Stelle 10 in Europa anders: lieber keine Aussage als ein falsches Jahr.
                Text(T("vin.year.notUsed")).lupe(.note).foregroundStyle(Lupe.mute).padding(.top, 8)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if listed == nil || (listed?.listingMake.isEmpty ?? true) {
                Text(T("vin.compare.hint")).lupe(.note).foregroundStyle(Lupe.mute).padding(.top, 6)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Hinweise und Knöpfe

    private var hints: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("vin.counter.title")).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                    .accessibilityAddTraits(.isHeader)
                Text(T("vin.counter.text")).lupe(.body).foregroundStyle(Lupe.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 8)
            .padding(.bottom, 12)
            LupeRule()
            moreRow
            if showMore { more }
            LupeRule()
            LinkRow(title: T(RecallLink.titleKey)) { openURL(RecallLink.url) }
        }
    }

    private var moreRow: some View {
        Button {
            Haptics.tick()
            showMore.toggle()
        } label: {
            HStack(spacing: 10) {
                Text(T("vin.more.title")).font(.body).foregroundStyle(Lupe.fg)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Glyph(kind: .chevron, size: 12).foregroundStyle(Lupe.mute)
                    .rotationEffect(.degrees(showMore ? -90 : 90))
            }
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T(showMore ? "a11y.collapse" : "a11y.expand"))
    }

    /// Einen Tipp tiefer: was jede Stelle bedeutet, was bei Abweichung zu tun ist und was die App nicht weiß.
    private var more: some View {
        VStack(alignment: .leading, spacing: 12) {
            FinStrip(vin: vin, large: true, registrationYear: listed?.registrationYear)
            FinLegend(vin: vin, registrationYear: listed?.registrationYear)
            Text(T("vin.counter.more")).lupe(.body).foregroundStyle(Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("vin.noHistory")).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.bottom, 16)
    }

    private var actions: some View {
        VStack(spacing: 10) {
            Button { save(walk: true) } label: {
                HStack(spacing: 8) {
                    Glyph(kind: .walk, size: 20)
                    Text(T("vin.startWalk"))
                }
            }
            .buttonStyle(LupeButtonStyle(kind: .accent))
            .disabled(isSaving)
            Button { save(walk: false) } label: { Text(T("vin.saveOnly")) }
                .buttonStyle(.plain)
                .font(Lupe.font(.bodyStrong)).foregroundStyle(Lupe.fg)
                .frame(minHeight: 44)
                .disabled(isSaving)
        }
        .confirmationDialog(T("vin.other.title"), isPresented: $askOwner, titleVisibility: .visible) {
            Button(T("vin.other.fix", car?.displayName ?? "")) { save(for: car, walk: walkAfterSave) }
            Button(T("vin.other.new")) { save(for: nil, walk: walkAfterSave) }
        }
    }

    /// Trägt das Auto schon eine andere Nummer, entscheidet der Nutzer: berichtigen oder ein neues Auto.
    private func save(walk: Bool) {
        guard !isSaving, vin.isComplete else { return }
        if let car, !car.vin.isEmpty, VIN(car.vin) != vin {
            walkAfterSave = walk
            askOwner = true
        } else {
            save(for: car, walk: walk)
        }
    }

    private func save(for owner: Car?, walk: Bool) {
        guard !isSaving else { return }
        isSaving = true
        let saved = store.saveVin(vin, for: owner)
        Haptics.success()
        onDone(walk ? saved : nil)
    }
}

/// Amtliche Rückruf-Suche als Link (nichts wird abgefragt): KBA in Deutschland, NHTSA in den USA, sonst EU Safety Gate.
enum RecallLink {
    static var region: String { Locale.current.region?.identifier ?? "DE" }

    static var url: URL {
        switch region {
        case "DE", "AT", "CH": return URL(string: "https://www.kba.de/DE/Themen/Marktueberwachung/Rueckrufe/rueckrufe_node.html")!
        case "US": return URL(string: "https://www.nhtsa.gov/recalls")!
        default: return URL(string: "https://ec.europa.eu/safety-gate-alerts/screen/search")!
        }
    }

    static var titleKey: String {
        switch region {
        case "DE", "AT", "CH": return "vin.recall.kba"
        case "US": return "vin.recall.nhtsa"
        default: return "vin.recall.eu"
        }
    }
}
