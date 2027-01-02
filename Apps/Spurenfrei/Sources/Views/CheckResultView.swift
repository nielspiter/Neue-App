import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis direkt nach dem Foto: Prüfbericht, darunter genau ein klarer nächster Schritt.
struct CheckResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let images: [UIImage]
    let analysis: AllergenAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    let onShowCard: () -> Void
    let onDone: () -> Void

    @State private var check: Check?
    @State private var corrected: AllergenAnalysis?
    @State private var correcting = false
    /// Neue Gestaltung: zweite Ebene mit Zutatenliste, Fundstellen und Hinweisen; „berichtigen“ öffnet sich darüber.
    @State private var showsDetails = false
    @State private var correctingInDetails = false
    @State private var notSaved = false
    /// Ältere Prüfungen desselben Produkts: „Merken“ zeigt und nimmt den Stern der ganzen Zeile in „Produkte“.
    @State private var siblings: [Check] = []

    /// Gelesener Stand: berichtigt, sonst so wie von der KI gelesen. Das Beispiel-Ergebnis (Fassung ohne Dienst-Adresse)
    /// ist als Beispiel vermerkt und zeigt deshalb nie "nichts gefunden" (Lauf 4, N9).
    private var current: AllergenAnalysis {
        var shown = corrected ?? analysis
        if isDemo { shown.isExample = true }
        // Nur für Bildschirmfotos (`-shotNoHit YES`): ein Etikett ohne Milch, Ei und Erdnüsse, damit das Bild
        // „Kein Treffer“ für Mia zeigt (Lauf 9). Im App Store wirkungslos (nur mit `-seedDemo YES`).
        if isDemo && CheckResultView.showsNoHitSample { shown = CheckResultView.noHitSample(from: shown) }
        if isDemo && CheckResultView.showsUnclearSample {
            shown = CheckResultView.noHitSample(from: shown)
            shown.listReadable = .partial
        }
        return shown
    }

    /// Nur für Bildschirmfotos (`-shotUnclear YES`): dasselbe Etikett, nur zum Teil gelesen.
    static var showsUnclearSample: Bool {
        UserDefaults.standard.bool(forKey: "shotUnclear") && UserDefaults.standard.bool(forKey: "seedDemo")
    }

    /// Zeitpunkt, an dem das Ergebnis erschien (bis die Prüfung gespeichert ist).
    @State private var openedAt = Date()

    /// Lauf 9: Bildschirmfoto „Kein Treffer“ (Mia) aus dem Beispiel-Etikett.
    static var showsNoHitSample: Bool {
        UserDefaults.standard.bool(forKey: "shotNoHit") && UserDefaults.standard.bool(forKey: "seedDemo")
    }

    static func noHitSample(from base: AllergenAnalysis) -> AllergenAnalysis {
        var sample = base
        sample.product = ProductInfo(name: DemoProducts.oatCookiesName, brand: DemoProducts.oatCookiesBrand)
        // Für Mia (Milch, Ei, Erdnüsse) kein Treffer; für „Ich“ (Nüsse, Sesam) schon – so zeigt das Bild auch den
        // Querverweis „Für dich: Nicht für dich“.
        // Lauf 17 (R1, Sicherheit): dieselbe Liste wie das Beispielprodukt in „Produkte“ (`DemoProducts`).
        sample.ingredients = DemoProducts.oatCookiesIngredients.map { Ingredient(text: $0, translation: "") }
        sample.tracesStatement = DemoProducts.oatCookiesTraces
        sample.tracesOriginal = DemoProducts.oatCookiesTraces
        sample.tracesEN = nil
        sample.findings = []
        sample.listReadable = .full
        sample.note = ""
        // Das Beispiel zeigt sonst nie „Kein Treffer“ (Lauf 4, N9); dieses Bild soll genau das zeigen. Nur mit
        // `-seedDemo YES -shotNoHit YES`, also nie bei echten Nutzern.
        sample.isExample = nil
        return sample
    }
    @State private var previous: Check?

    /// Lauf 11 (H2): Die frühere Prüfung wird über den gespeicherten Stand gesucht; gezeigt wird aber `current`
    /// (berichtigt oder – nur für Bildschirmfotos – das Beispiel „Hafer-Kekse“). Passt das Produkt nicht, gibt es
    /// keinen Vergleich (vorher: „Anders als bei deiner Prüfung am <heute>“ mit dem Müsli verglichen).
    private var comparablePrevious: Check? {
        CheckResultView.isSameProduct(previous, as: current) ? previous : nil
    }

    static func isSameProduct(_ previous: Check?, as current: AllergenAnalysis) -> Bool {
        guard let previous else { return false }
        return previous.productKey == ShelfInsights.productKey(name: current.product.name, brand: current.product.brand)
    }
    @AppStorage(AllergyProfile.storageKey) private var answersData = Data()
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    private var people: [Person] { Household.people(answersData: answersData, extrasData: extrasData) }
    private var person: Person { ScreenshotSupport.startPerson(Household.active(people, id: activeID)) }
    private var profile: AllergyProfile { person.profile }
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    private var isBold: Bool { LookVariant.isBold(lookRaw, dynamicTypeSize) }
    private var asksForBetterPhoto: Bool {
        guard isBold else { return current.listReadable != .full }
        let verdict: Verdict = AllergenCheck.verdict(for: current, profile: profile)
        return ResultPlate.asksForBetterPhoto(verdict, readable: current.listReadable)
    }

    var body: some View {
        NavigationStack {
            Group {
                if current.isUsable {
                    content
                } else {
                    EmptyStateView(systemImage: current.isWrongSide ? "arrow.uturn.backward.circle" : "text.viewfinder",
                                   title: current.isWrongSide ? T("result.wrongside.title") : T("result.none.title"),
                                   message: current.isWrongSide ? T("result.wrongside.body")
                                       : (analysis.tip.isEmpty ? T("result.none.body") : analysis.tip),
                                   actionTitle: T("result.retake"), action: onRetake)
                }
            }
            .pageGround(isBold)
            .navigationTitle(T("result.title"))
            .navigationBarTitleDisplayMode(.inline)
            // Leiste mit Hintergrund, damit gescrollter Text nicht unter der Uhr durchscheint (Design-Prüfung Lauf 2).
            // Lauf 7 (D46): deckend im Seitengrund statt durchscheinend, sonst schimmert das große Urteil beim
            // Scrollen unscharf hinter "Schließen" und "Prüfbericht" durch.
            // Lauf 24 (AB5): Leiste im Papierton der Seite statt grauem Material; in Ruhe ohne eigene Fläche und ohne
            // Kante (Bild 3-ergebnis: graue Leiste bis y 118 mit sichtbarer Kante), erst beim Scrollen deckend mit Linie.
            .toolbarBackground(isBold ? BoldLook.ground : CheckResultView.headerBackground, for: .navigationBar)
            .toolbarBackground(CheckResultView.headerVisibility, for: .navigationBar)
            // Neue Gestaltung: „Fertig“ steht neben der Personenwahl, darum keine Titelleiste über dem Urteil.
            .toolbar(isBold && current.isUsable ? .hidden : .automatic, for: .navigationBar)
            .toolbar {
                // Lauf 19 (T7): Im Bericht schließt nur „Fertig“ unten (vorher dazu „Schließen“ oben links – doppelt).
                // Ohne Bericht (nichts gelesen) „Schließen“ rechts wie auf allen anderen Blättern.
                if CheckResultView.showsTopClose(usable: current.isUsable) {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("common.close"), action: onDone)
                    }
                }
                // Lauf 23 (Z5): der Stern steht nicht mehr in der Titelleiste (dort bekam er je nach Lage einen runden
                // Grund, der über die Leiste ragte), sondern rechts neben der Personenwahl (`FavoriteButton.inPersonRow`).
            }
        }
        .onAppear(perform: save)
        // Lauf 13 (Z6): Für wen gelesen wurde, steht nur beim Sichern fest (`save`). Vorher überschrieb ein
        // Personenwechsel auf dieser Seite den Vermerk; der Verlauf nannte dann die zuletzt angetippte Person.
        .sheet(isPresented: $correcting) { correction }
        .sheet(isPresented: $showsDetails) {
            ReportDetails { report(.details) }
                .sheet(isPresented: $correctingInDetails) { correction }
        }
        // Liegt im Foto-Ablauf über `RootView`, darum sagt es diese Seite selbst.
        .saveAlert($notSaved)
    }

    /// Der Bericht: `.answer` auf der Seite, `.details` in der zweiten Ebene (nur neue Gestaltung).
    private func report(_ part: CheckReport.Part) -> CheckReport {
        CheckReport(
            analysis: current, profile: profile,
            productName: current.product.name, brand: current.product.brand,
            photos: images,
            // Lauf 11 (H2): nur mit einer früheren Prüfung desselben Produkts vergleichen.
            changes: comparablePrevious.flatMap { $0.analysis }.map { ShelfInsights.changes(from: $0, to: current, custom: profile.custom) },
            previousDate: comparablePrevious?.date,
            personName: person.isMe ? nil : person.name,
            onCorrect: current.kind == .label ? { startCorrection(part) } : nil,
            // Verbesserung 8: Uhrzeit im Kopf und Datum im Stempel = echte Prüfzeit.
            // Lauf 25 (AE3): eine Uhrzeit je Prüfung – vor und nach dem Sichern dieselbe Quelle (`checkTime`).
            // Lauf 27 (AH3): beim Bildschirmfoto „Kein Treffer“ das gespeicherte Datum des Beispielprodukts.
            date: CheckResultView.reportDate(saved: check?.date, storedSample: sampleDate,
                                             opened: CheckResultView.checkTime(openedAt: openedAt,
                                                                               screenshots: ScreenshotSupport.isActive)),
            printSlot: true,
            others: people.filter { $0.id != person.id }.map { CrossCheck.make(person: $0, analysis: current, theme: theme) },
            onSwitchPerson: { id in activeID = id },
            part: part
        )
    }

    /// Ein Blatt kann nur von der Ebene aufgehen, die gerade oben liegt.
    private func startCorrection(_ part: CheckReport.Part) {
        if part == .details { correctingInDetails = true } else { correcting = true }
    }

    private var correction: some View {
        CorrectionView(photo: images.first, analysis: current) { new in
            if let check {
                check.update(new)
                guard context.keep(tells: false) else { return false }
            }
            corrected = new
            return true
        }
    }

    private var content: some View {
        ScrollViewReader { proxy in
        ScrollView {
            VStack(alignment: .leading, spacing: CheckResultView.pageSpacing) {
                if !isBold { PersonRow(people: people, activeID: $activeID, check: check, siblings: siblings) }
                // Lauf 7 (D45): Der Beleg kommt frisch aus dem Drucker; statt des schwarzen, zu breiten Schlitzes
                // ein Innenschatten oben im Papier (`PrintSlotShade`, genau papierbreit).
                report(.answer)
                // Neue Gestaltung: Das Beispiel ist neben dem Produktnamen gekennzeichnet.
                if isDemo && !isBold { DemoPill() }
            }
            // Lauf 28 (AK3/AK4): Unterkante des Inhalts für „Weiterer Inhalt ↓“ in der Leiste.
            .reportsContentEnd(onScreen: isBold)
            .padding(.horizontal, AppLayout.edge)
            .padding(.top, CheckResultView.pageTop)
            // D24: genug Luft über der Knopfleiste, keine angeschnittene Zeile.
            .padding(.bottom, isBold ? 12 : CheckResultView.bottomPadding)
        }
        .onAppear {
            // Nur für Bildschirmfotos: `-shotIngredients YES` zeigt die gelesene Zutatenliste (Beleg für B2.1).
            if UserDefaults.standard.bool(forKey: "shotIngredients") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    if isBold { showsDetails = true } else { proxy.scrollTo(CheckReport.ingredientsID, anchor: .top) }
                }
            }
        }
        // Lauf 24 (AB2, Sicherheit): Hinweis, solange Begründungen unter der Kante liegen.
        // Lauf 25 (AE1): der Hinweis steht in der Fertig-Leiste über dem Knopf, nicht mehr schwebend über dem Text.
        // Lauf 28 (AK3/AK4): auch für anderen Inhalt unter der Leiste (Fußtext, weitere Karten).
        .modifier(ReasonEdgeHint(more: $moreReasons, fade: CheckResultView.fadeHeight, barTop: isBold ? barTop.map { $0 - CheckResultView.barTop } : nil))
        // Lauf 26 (AG3): feine Trennlinie unter der Kopfzeile „Prüfbericht“ – gescrollter Inhalt („ZUTATENLISTE“) klebte
        // ohne Kante am Titel (Bild 3-ergebnis-zutaten y ≈ 118–130). Gleiche Linie wie über der Knopfleiste.
        .safeAreaInset(edge: .top, spacing: 0) {
            if isBold {
                boldTop
            } else {
                Rectangle()
                    .fill(Palette.dots)
                    .frame(height: CheckResultView.headerLine)
                    .accessibilityHidden(true)
            }
        }
        .safeAreaInset(edge: .bottom) { actions(proxy: proxy) }
        }
    }

    /// Lauf 25 (AE1): Begründungen liegen unter der Kante (gemeldet von `ReasonEdgeHint`).
    /// Lauf 28 (AK3/AK4): oder anderer Inhalt.
    @State private var moreReasons: ReasonEdgeHint.More = .nothing
    @State private var barTop: CGFloat?

    /// Fest oben: Personenwahl, „Merken“, „Fertig“ und darunter der Produktname.
    private var boldTop: some View {
        let level: VerdictLevel = AllergenCheck.verdict(for: current, profile: profile).level
        return VStack(alignment: .leading, spacing: 4) {
            PersonRow(people: people, activeID: $activeID, check: check, siblings: siblings, onDone: onDone)
            if ProductLine.isOnTop(level, isSmallPhone: BoldLook.isSmallPhone) {
                ProductLine(name: current.product.name, isDemo: isDemo)
            }
        }
        .padding(.horizontal, AppLayout.edge)
        .padding(.vertical, 2)
        .background(BoldLook.ground)
    }

    /// Ruhige Schutzsätze und die Produktzeile. Gemessen wird ab hier, ohne „Weiterer Inhalt ↓“: Sonst hielte die Taste sich selbst fest.
    private var boldFoot: some View {
        let verdict: Verdict = AllergenCheck.verdict(for: current, profile: profile)
        let words: BoldWords = CheckReport.boldWords(verdict, profile: profile, personName: person.isMe ? nil : person.name, theme: theme)
        return VStack(alignment: .leading, spacing: CheckResultView.barSpacing) {
            SafetyFoot(lines: words.quiet)
            ReportRow(analysis: current, verdict: verdict, productName: current.product.name, isDemo: isDemo,
                      showsName: !ProductLine.isOnTop(verdict.level, isSmallPhone: BoldLook.isSmallPhone)) { showsDetails = true }
        }
        .reportsTop($barTop)
    }

    private func actions(proxy: ScrollViewProxy) -> some View {
        VStack(spacing: CheckResultView.barSpacing) {
            // Lauf 25 (AE1, Sicherheit): „Weitere Begründungen ↓“ in der Leiste selbst, über dem Fertig-Knopf.
            // Lauf 28 (AK3/AK4): „Weiterer Inhalt ↓“, wenn sonst etwas unter der Leiste weitergeht.
            if moreReasons != .nothing { ReasonMoreButton(proxy: proxy, more: moreReasons, isBold: isBold) }
            if isBold {
                boldFoot
            }
            switch current.kind {
            case .dish, .menu:
                Button(action: onShowCard) { Label(T("result.card"), systemImage: "person.text.rectangle.fill") }
                    .mainButtonStyle()
                if !isBold { Button(T("result.done"), action: onDone).buttonStyle(.secondary) }
            default:
                if asksForBetterPhoto {
                    Button(action: onRetake) { Label(T("result.retakeBetter"), systemImage: "camera.fill") }
                        .mainButtonStyle()
                    if !isBold { Button(T("result.done"), action: onDone).buttonStyle(.secondary) }
                } else if isBold {
                    nextProductButton
                } else {
                    // FM2: mit einem Tipp zur Kamera fürs nächste Produkt. Beide Knöpfe nebeneinander, damit die Leiste
                    // keine Begründung mehr verdeckt; bei großer Schrift untereinander.
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 10) {
                            doneButton
                            nextProductButton
                        }
                        VStack(spacing: CheckResultView.barSpacing) {
                            nextProductButton
                            doneButton
                        }
                    }
                }
            }
        }
        .padding(.horizontal, AppLayout.edge)
        .padding(.top, CheckResultView.barTop)
        .padding(.bottom, 8)
        // D24 (Lauf 4): kein grauer Streifen (.bar), sondern derselbe Grund wie die Seite.
        // Lauf 7 (D46): statt der feinen Linie ein 24-pt-Verlauf über dem Knopf, damit der letzte Text nicht hart
        // vom Fertig-Knopf abgeschnitten wirkt.
        // Lauf 19 (T8): kein Verlauf mehr über dem Knopf – darin standen Zeilen der Begründung halb verblasst. Jetzt
        // eine klare Kante (Linie) und ein kleiner Schatten: Was darüber steht, ist ganz lesbar, der Rest liegt sichtbar
        // unter der Leiste und kommt beim Scrollen.
        .background(isBold ? BoldLook.ground : CheckResultView.barBackground)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(isBold ? BoldLook.line : Palette.dots)
                .frame(height: CheckResultView.barLine)
                .accessibilityHidden(true)
        }
        // Lauf 22 (Y4): kurzer Verlauf (12 pt, kürzer als eine Textzeile) über der Linie statt des Schattens. Beim
        // Öffnen stand dort die Begründung „Erdnüsse … Spur“ mit 4 pt Oberlänge hart abgeschnitten (Bild
        // 3-ergebnis-mia, y 783–787). Der Verlauf nimmt nur diesen Rest weg; ganze Zeilen darüber bleiben voll lesbar.
        // Lauf 23 (Z6): eine Zeile hoch (24 pt, `fadeHeight`), damit keine Zeile halb hart unter der Leiste steht.
        // Lauf 27 (AH1, Sicherheit): Verlauf entfernt. Gemessen (Bild 3-ergebnis, Lauf 26): Linie bei y ≈ 752, Verlauf
        // ab 728; die Begründung „Kiwi … enthalten“ (y ≈ 735–748) stand ganz über der Linie, wirkte im Verlauf aber
        // halb verblasst wie gekürzt. Jetzt nur noch die ruhige Linie: Was darüber steht, ist voll lesbar; was weitergeht,
        // sagt „Weitere Begründungen ↓“ in der Leiste.
    }

    private var doneButton: some View {
        Button(T("result.done"), action: onDone).buttonStyle(.secondary)
    }

    /// FM2: öffnet direkt wieder die Kamera (dieselbe Art), ohne Zwischenseite.
    /// Lauf 28 (AK14): Hauptknopf, im Dunkeln kräftiges Petrol mit weißer Schrift (`mainButtonStyle`).
    private var nextProductButton: some View {
        Button(action: onRetake) { Label(T("result.next"), systemImage: "camera.fill") }
            .mainButtonStyle()
    }

    /// Lauf 19 (T7): „Schließen“ oben nur ohne Bericht (dort fehlt „Fertig“); immer rechts wie auf allen Blättern.
    static func showsTopClose(usable: Bool) -> Bool { !usable }
    /// Lauf 19 (T7): Alle „Schließen“-Knöpfe der App stehen rechts (Bericht ohne Inhalt, Stelle im Foto, Suchwörter).
    static let closeOnTrailingSide = true
    /// Lauf 19 (T8): Linie und Schatten statt Verlauf über der Knopfleiste.
    static let barLine: CGFloat = 1
    /// Lauf 22 (Y4): kein Schatten mehr (der kurze Verlauf übernimmt den Übergang).
    static let barShadowOpacity: Double = 0

    /// Grund der Kopf- und der Knopfleiste: derselbe wie die Seite (Lauf 9: Leinen, dunkel #1E1A17). Deckend, damit
    /// zwischen Beleg und Fertig-Knopf kein Text durchscheint (Mangel F3).
    static let barBackground: Color = Palette.linen
    /// Lauf 7 (D46): Höhe des Verlaufs über dem Knopf. Lauf 15 (O8): 32 statt 24.
    /// Lauf 19 (T8): 0 – kein Verlauf mehr (Zeilen darin waren halb verblasst), stattdessen `barLine`.
    /// Lauf 22 (Y4): 12 – kürzer als eine Zeile Fließtext (≈ 20 pt), damit nie eine ganze Zeile halb verblasst; nur der
    /// angeschnittene Rest einer Zeile direkt über der Leiste geht weich aus.
    /// Lauf 23 (Z6): 24 – mindestens eine ganze Zeile (≈ 20 pt). Gemessen (Bilder Lauf 22, 1 pt ≈ 1 px): Linie der
    /// Leiste bei y 786, der 12-pt-Verlauf ab y 774; „Erdnüsse … Spur“ (y 776–790, 3-ergebnis-mia) und „Weitere
    /// Allergene im Produkt (3)“ (y 771–785, 3-ergebnis-zutaten) standen halb darin, halb unter der Leiste und wirkten
    /// hart abgeschnitten. Jetzt läuft jede Zeile, die die Leiste erreicht, ganz im Verlauf aus.
    /// Lauf 27 (AH1): nicht mehr gezeichnet (`barFade` = 0). Bleibt als Kantenzone für den Hinweis: Endet eine
    /// Begründung weniger als eine Zeile über der Linie, zeigt die Leiste „Weitere Begründungen ↓“ (`ReasonEdgeHint`).
    static let fadeHeight: CGFloat = 24
    /// Lauf 27 (AH1, Sicherheit): Höhe des sichtbaren Verlaufs über der Fertig-Leiste – keiner, nur die Linie.
    static let barFade: CGFloat = 0
    /// Lauf 27 (AH1/AH2): freier Raum am Listenende zwischen letzter Zeile und Linie (ohne Verlauf ganz sichtbar).
    static var endGap: CGFloat { bottomPadding - barFade }
    /// Lauf 22 (Y4): Zeilenhöhe der Begründung (Fließtext), gegen die der Verlauf gemessen wird (getestet).
    static let bodyLineHeight: CGFloat = 20
    /// D24: Abstand unter dem letzten Inhalt (vorher 24). Lauf 15 (O8): 64 statt 40 – die letzte Zeile wurde vom
    /// Fertig-Knopf abgeschnitten; jetzt liegt sie auch am Ende über dem Verlauf frei.
    static let bottomPadding: CGFloat = 64
    /// Lauf 23 (Z6): Am Listenende liegt zwischen letzter Zeile und Verlauf mindestens eine ganze Zeile frei
    /// (64 − 24 = 40 pt ≥ 20 pt): die letzte Zeile ist nie halb abgeschnitten (getestet).
    static var endGapAboveFade: CGFloat { bottomPadding - fadeHeight }
    /// Lauf 15 (O8): Kopfleiste beim Scrollen mit Material (vorher deckendes Leinen, der Kopf wirkte wie
    /// abgeschnitten). Sehr dicht, damit das große Urteil nicht unscharf durchschimmert (D46).
    /// Lauf 24 (AB5): ersetzt durch `headerBackground` (Papierton); bleibt nur als Wert.
    static let headerMaterial: Material = .ultraThickMaterial
    /// Lauf 24 (AB5): Grund der Kopfleiste = Grund der Seite (Leinen/Papierton, dunkel #1E1A17), deckend beim Scrollen.
    static let headerBackground: Color = Palette.linen
    /// Lauf 24 (AB5): automatisch – in Ruhe keine Fläche und keine Kante, beim Scrollen Papierton mit Trennlinie.
    /// Lauf 26 (AG3): immer deckend im Leinen-Ton (nichts schimmert durch), darunter die eigene feine Linie
    /// (`headerLine`) – beim Scrollen zum Ziel blieb die automatische Kante aus.
    static let headerVisibility: Visibility = .visible
    /// Lauf 26 (AG3): Trennlinie unter der Kopfzeile, so stark wie die Linie über der Knopfleiste.
    static let headerLine: CGFloat = barLine
    /// Lauf 26 (AG2): Abstände der Seite und der Leiste verdichtet (vorher 18/8 und 12/10).
    static let pageSpacing: CGFloat = 12
    static let pageTop: CGFloat = 4
    static let barTop: CGFloat = 8
    static let barSpacing: CGFloat = 6

    private func save() {
        // Das Beispiel-Ergebnis wird nie als echte Prüfung gespeichert, außer für die Bildschirmfotos (Lauf 4, N9).
        guard check == nil, analysis.isUsable, CheckResultView.savesResult(isDemo: isDemo) else { return }
        guard let new = CheckResultView.checkToSave(existing: check, analysis: analysis,
                                                    photo: images.first.flatMap { CheckPhoto.storedJPEG($0) },
                                                    readFor: person,
                                                    date: CheckResultView.checkTime(openedAt: openedAt,
                                                                                    screenshots: ScreenshotSupport.isActive))
        else { return }
        // Lauf 13 (Z3): Packungsfarbe der Vorschau einmal beim Sichern (aus dem gespeicherten 1600-px-Foto).
        new.packColorRGB = PackColor.rgb(photoData: new.photo)
        context.insert(new)
        // Nicht gesichert: Der Bericht bleibt lesbar, aber die Prüfung steht nicht in „Produkte“. Das sagt die Seite.
        guard context.keep(tells: false) else {
            notSaved = true
            return
        }
        check = new
        let all = (try? context.fetch(FetchDescriptor<Check>())) ?? []
        previous = ShelfInsights.previous(of: new, in: all)
        siblings = ShelfGroup.others(of: new, in: all)
        if CheckResultView.showsNoHitSample {
            let key = ShelfInsights.productKey(name: current.product.name, brand: current.product.brand)
            sampleDate = all.filter { $0 !== new && $0.productKey == key }.map(\.date).max()
        }
        if AllergenCheck.verdict(for: current, profile: profile).level == .nothingFound { core.notePositiveMoment() }
        Achievements.evaluate(checks: all, badges: badges)
    }

    /// Lauf 13 (Z6): Der Vermerk „für wen gelesen“ wird nur beim Sichern gesetzt, ein Personenwechsel danach ändert
    /// ihn nicht mehr. Lauf 14: als eigene Funktion (vorher nur eine Konstante, deren Test nichts prüfte). Gibt es
    /// schon eine gesicherte Prüfung, entsteht keine neue und der Vermerk der gesicherten bleibt.
    /// Lauf 25 (AE3): `date` = Zeit der Prüfung, wie sie der Bericht schon vor dem Sichern zeigt (nil = jetzt).
    static func checkToSave(existing: Check?, analysis: AllergenAnalysis, photo: Data?, readFor person: Person,
                            date: Date? = nil) -> Check? {
        guard existing == nil else { return nil }
        let new = Check(analysis: analysis, photo: photo)
        if let date { new.date = date }
        new.noteReadFor(person)
        return new
    }

    /// Lauf 25 (AE3): eine Uhrzeit je Prüfung. Der Bericht zeigt vor dem Sichern und danach dieselbe Zeit (Erscheinen
    /// des Ergebnisses), gespeichert wird genau sie. Für die Bildschirmfotos fest 9:41 (wie die Uhr in der Statusleiste),
    /// damit alle Bilder derselben Beispielprüfung dieselbe Uhrzeit zeigen (vorher 10:39, 10:40, 10:42).
    static func checkTime(openedAt: Date, screenshots: Bool, calendar: Calendar = TextLanguage.calendar) -> Date {
        guard screenshots else { return openedAt }
        return calendar.date(bySettingHour: screenshotHour, minute: screenshotMinute, second: 0, of: openedAt) ?? openedAt
    }
    static let screenshotHour = 9
    static let screenshotMinute = 41

    /// Lauf 27 (AH3, Sicherheit/Vertrauen): gespeichertes Datum des gezeigten Produkts (nur Bildschirmfoto „Kein
    /// Treffer“: das Beispiel „Hafer-Kekse“ ist schon in „Produkte“ gespeichert).
    @State private var sampleDate: Date?

    /// Lauf 27 (AH3): Datum im Bericht aus derselben Quelle wie die Zeile in „Produkte“. Zeigt der Bericht ein schon
    /// gespeichertes Produkt (nur Bildschirmfoto), gilt dessen Datum; sonst die gesicherte Prüfung, vorher die Prüfzeit.
    /// Vorher: Liste „Geprüft am 27. Dez.“, Bericht „29.12. · 9:41“ für dieselben Hafer-Kekse.
    static func reportDate(saved: Date?, storedSample: Date?, opened: Date) -> Date {
        storedSample ?? saved ?? opened
    }

    /// Lauf 25 (AE3): Uhrzeit der Beispielprüfungen (nur Bildschirmfotos) eine Minute vor der festen Prüfzeit, damit die
    /// Reihenfolge bleibt (die Prüfung im Bericht ist die neueste, `ShelfInsights.previous` findet die frühere).
    static func seedTime(now: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        checkTime(openedAt: now, screenshots: true, calendar: calendar).addingTimeInterval(-60)
    }

    /// Wird das Ergebnis gespeichert? Echte Auswertungen immer, das Beispiel nur für die Bildschirmfotos.
    static func savesResult(isDemo: Bool, screenshots: Bool) -> Bool {
        !isDemo || screenshots
    }

    /// Ohne Standardwert: Swift wertet Standardwerte außerhalb des Hauptthreads aus.
    @MainActor
    static func savesResult(isDemo: Bool) -> Bool {
        savesResult(isDemo: isDemo, screenshots: ScreenshotSupport.isActive)
    }
}

/// Foto einer gespeicherten Prüfung (Lauf 6, M9): lange Kante 1600 px statt der 640-px-Vorschau, damit "Stelle im
/// Foto" im Verlauf die Zutatenliste noch lesbar zeigt. Bleibt nur auf dem iPhone (SwiftData, außerhalb gespeichert).
enum CheckPhoto {
    static let maxSide: CGFloat = 1600
    static let quality: CGFloat = 0.75

    static func storedJPEG(_ image: UIImage) -> Data? {
        ImagePrep.resized(image, maxSide: maxSide).jpegData(compressionQuality: quality)
    }
}
