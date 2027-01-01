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
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Wächst wie ein großer Titel des Systems.
    @ScaledMetric(relativeTo: .largeTitle) private var titelmass: CGFloat = 1
    @State private var profile = DinerProfile(answers: OnboardingStore.load())
    /// Geöffnete Karte aus „Noch nichts gewählt“. Sie hängt am Stapel, nicht an der Zeile: Die verschwindet, sobald gewählt ist.
    @State private var opened: OpenedVisit?
    let onScan: () -> Void
    /// Karte als PDF aus „Dateien“ öffnen.
    let onPDF: () -> Void
    let onShowProfile: () -> Void

    private struct OpenedVisit: Hashable {
        let visit: Visit
        let rank: Int
    }

    private var hunger: Hunger { Hunger(rawValue: hungerRaw) ?? .normal }
    private var isLarge: Bool { schriftgrad.isAccessibilitySize }

    /// Letzte Karte der letzten Stunden, bei der noch nichts gewählt wurde.
    private var openDecision: Visit? { OffeneKarte.offen(visits.first, now: CoreClock.now) }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        NavigationStack {
            Group {
                if isBold {
                    boldPage
                } else if isLarge {
                    largePage
                } else {
                    page
                }
            }
            .seitengrund()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $opened) { VisitDetailView(visit: $0.visit, startRank: $0.rank) }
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
                    .padding(.bottom, vorgaben.isEmpty ? 8 : 0)
                limits
                    .padding(.horizontal, 24)
                    .padding(.bottom, isSmall ? 10 : 14)
                table
                scanButton(T("scan.button"))
                    .padding(.horizontal, 24)
                    .padding(.top, luft ? 20 : (isSmall ? 12 : 16))
                rows.padding(.horizontal, 24).padding(.vertical, luft ? 10 : 4)
            }
        }
    }

    /// Kleines iPhone: Das Tuch ist flacher, damit der Hauptknopf unter Vorgaben und Allergiesatz ganz im Bild bleibt.
    private var isSmall: Bool { UIScreen.main.bounds.height < 750 }

    /// „ohne Nüsse, lieber ohne Pilze“: was die Auswahl bestimmt, steht vor den Tellern.
    private var vorgaben: String { profile.limitText }

    private var limits: some View {
        VStack(alignment: .leading, spacing: 2) {
            if !vorgaben.isEmpty {
                Button(action: onShowProfile) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(vorgaben.uppercasedFirst)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Text(T("table.edit")).fixedSize()
                    }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Farbe.tinte)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("table.limits")
            }
            Allergiesatz()
        }
    }

    // MARK: Neue Gestaltung

    @ViewBuilder private var boldPage: some View {
        if isLarge {
            gedeckLargePage
        } else if let openDecision, let analysis = openDecision.analysis {
            openPage(openDecision, analysis)
        } else {
            gedeckPage
        }
    }

    private func gedeckTitel(breite: CGFloat) -> some View {
        let titel: String = T("table.scan.title")
        let wunsch: CGFloat = (isSmall ? 28 : 34) * titelmass
        let groesse: CGFloat = Zeilenmass.groesse([titel], wunsch: wunsch, breite: breite * 0.94, kleinste: wunsch * 0.7)
        return Text(titel)
            .font(.system(size: groesse, weight: .semibold))
            .tracking(-0.015 * groesse)
            .foregroundStyle(Farbe.tinte)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }

    /// Auf einen Blick: Titel, Vorgaben, Allergiesatz, Frage mit drei Antworten, das Gedeck, Knopf, zwei Zeilen. Der letzte Besuch steht unter „Restaurants“.
    private var gedeckPage: some View {
        GeometryReader { geo in
            ScrollView {
                Gedeckseite(ausschnitt: geo.size.height) {
                    gedeckKopf(breite: geo.size.width - 48)
                        .padding(.horizontal, 24)
                        .padding(.top, isSmall ? 12 : 6)
                        .padding(.bottom, isSmall ? 10 : 14)
                    Gedeck(hunger: hunger, onChoose: choose)
                    scanButton(T("scan.button"))
                        .padding(.horizontal, 24)
                        .padding(.top, isSmall ? 14 : 18)
                    if isSmall {
                        kurzeZeilen.padding(.horizontal, 24).padding(.top, 8)
                    } else {
                        pdfZeile.padding(.horizontal, 24)
                        if !core.purchases.hasAccess {
                            gratisZeile
                                .overlay(alignment: .top) { Haarlinie() }
                                .padding(.horizontal, 24)
                        }
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private func gedeckKopf(breite: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            gedeckTitel(breite: breite).padding(.bottom, isSmall ? 6 : 10)
            Button(action: onShowProfile) {
                ViewThatFits(in: .horizontal) {
                    vorgabenzeile(.body, einzeilig: true)
                    vorgabenzeile(.subheadline, einzeilig: true)
                    vorgabenzeile(.body, einzeilig: false)
                }
                .foregroundStyle(Farbe.tinte)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(Farbe.flaeche, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // Das Ziel steht nicht in der Zeile, wird aber vorgelesen; geändert wird beides auf derselben Seite.
            .accessibilityLabel(zielUndVorgaben + ", " + T("table.edit"))
            .accessibilityIdentifier("table.limits")
            .padding(.bottom, isSmall ? 6 : 10)
            // Wenn es geht in einer Zeile, sonst ganz und umbrochen, nie gekürzt.
            ViewThatFits(in: .horizontal) {
                allergiezeile(.body)
                allergiezeile(.subheadline)
                Warnzeile(text: T("profile.ask"))
            }
            Text(T("hunger.frage"))
                .font((isSmall ? Font.body : Font.title3).weight(.semibold))
                .foregroundStyle(Farbe.tinte)
                .padding(.top, isSmall ? 12 : 20)
                .padding(.bottom, isSmall ? 6 : 10)
                .accessibilityAddTraits(.isHeader)
            Hungerwahl(hunger: hunger, breite: breite, onChoose: choose)
        }
    }

    /// Was wegbleiben soll und dicht daneben „Ändern“. Nie gekürzt: Passt es nicht in eine Zeile, bricht es um.
    private func vorgabenzeile(_ stil: Font.TextStyle, einzeilig: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(vorgabenText)
                .fontWeight(.semibold)
                .multilineTextAlignment(.leading)
                .lineLimit(einzeilig ? 1 : nil)
                .fixedSize(horizontal: einzeilig, vertical: true)
            Spacer(minLength: 0)
            Text(T("table.edit")).underline().fixedSize()
        }
        .font(.system(stil))
    }

    private func allergiezeile(_ stil: Font.TextStyle) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Image(systemName: "exclamationmark.triangle").accessibilityHidden(true)
            Text(T("profile.ask")).lineLimit(1)
        }
        .font(.system(stil, weight: .semibold))
        .foregroundStyle(Farbe.tinte)
        .accessibilityElement(children: .combine)
    }

    /// Ohne Einschränkung steht das Ziel da. „Ändern“ führt immer zu Ziel und Allergien.
    private var vorgabenText: String { vorgaben.isEmpty ? profile.goal.title : vorgaben.uppercasedFirst }

    /// Ziel und Einschränkungen zusammen: in größter Schrift als Zeile, sonst zum Vorlesen.
    private var zielUndVorgaben: String {
        vorgaben.isEmpty ? profile.goal.title : profile.goal.title + ", " + vorgaben
    }

    private var gratisUebrig: Int { ScreenshotSupport.freeLeft ?? core.gate.freeScansLeft }

    private var pdfZeile: some View {
        Button(action: onPDF) { Zeile(titel: T("table.pdf")) }
            .buttonStyle(.plain)
            .accessibilityIdentifier("table.pdf")
    }

    private var gratisZeile: some View {
        Button { core.isPaywallPresented = true } label: { Zeile(titel: MenuInsights.freeText(gratisUebrig)) }
            .buttonStyle(.plain)
            .accessibilityIdentifier("table.free")
    }

    /// Kleines iPhone: PDF und Gratis-Karten als zwei kurze Knöpfe nebeneinander; passt das nicht, untereinander.
    @ViewBuilder private var kurzeZeilen: some View {
        if core.purchases.hasAccess {
            pdfZeile
        } else {
            ViewThatFits(in: .horizontal) {
                kurzeKnoepfe(.body)
                kurzeKnoepfe(.subheadline)
                VStack(spacing: 0) {
                    pdfZeile
                    Haarlinie()
                    gratisZeile
                }
            }
        }
    }

    private func kurzeKnoepfe(_ stil: Font.TextStyle) -> some View {
        HStack(spacing: 0) {
            kurzerKnopf(T("table.pdf.short"), T("table.pdf"), id: "table.pdf", stil: stil, action: onPDF)
            Spacer(minLength: 8)
            kurzerKnopf(MenuInsights.freeTextShort(gratisUebrig), MenuInsights.freeText(gratisUebrig), id: "table.free", stil: stil) {
                core.isPaywallPresented = true
            }
        }
    }

    private func kurzerKnopf(_ text: String, _ vorgelesen: String, id: String, stil: Font.TextStyle,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(text)
                    .font(.system(stil, weight: .medium))
                    .foregroundStyle(Farbe.tinte)
                    .lineLimit(1)
                    .fixedSize()
                Pfeil()
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .background(Farbe.flaeche, in: Capsule())
            .overlay { Capsule().strokeBorder(Farbe.ring, lineWidth: 1) }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(vorgelesen)
        .accessibilityIdentifier(id)
    }

    /// Größte Schrift: die drei Stufen als Liste, dann der Allergiesatz in voller Größe, danach erst Vorgaben und Zeilen.
    private var gedeckLargePage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Seitentitel(titel: T("table.scan.title"))
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                // Auf dem kleinen iPhone geht die Wahl vor dem Bild.
                if !isSmall { GedeckKlein(hunger: hunger) }
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("hunger.frage")).font(.body.weight(.semibold)).padding(.vertical, 8)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Hunger.allCases) { stufe in
                        Haarlinie()
                        hungerRow(stufe, wort: stufe.tellerwort)
                    }
                    Haarlinie()
                    allergieGross.padding(.vertical, 20)
                    grosseZeilen.dynamicTypeSize(...DynamicTypeSize.accessibility2)
                }
                .foregroundStyle(Farbe.tinte)
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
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

    /// Das Zeichen steht im Text, damit jede Zeile die ganze Breite hat und kein Wort bricht.
    private var allergieGross: some View {
        (Text(Image(systemName: "exclamationmark.triangle")) + Text(verbatim: " " + T("profile.ask")))
            .font(.body.weight(.semibold))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(T("profile.ask"))
    }

    private var grosseZeilen: some View {
        VStack(spacing: 0) {
            Haarlinie()
            Button(action: onShowProfile) { Zeile(titel: zielUndVorgaben, wert: T("table.edit"), wertIstAktion: true, pfeil: false) }
                .accessibilityIdentifier("table.limits")
            Haarlinie()
            pdfZeile
            if let openDecision {
                Haarlinie()
                NavigationLink { VisitDetailView(visit: openDecision) } label: { Zeile(titel: T("table.open.title", openDecision.displayName)) }
            }
            if !core.purchases.hasAccess {
                Haarlinie()
                gratisZeile
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Karte fotografiert, noch nichts gewählt (neue Gestaltung)

    private func openPage(_ visit: Visit, _ analysis: MenuAnalysis) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                OffeneKarte(visit: visit, analysis: analysis, profile: profile, onScan: onScan) {
                    opened = OpenedVisit(visit: visit, rank: $0)
                }
                VStack(spacing: 0) {
                    hungerMenu
                    Haarlinie()
                    pdfZeile
                    Haarlinie()
                    Button(action: onShowProfile) { Zeile(titel: profile.summary, wert: T("table.edit"), wertIstAktion: true, pfeil: false) }
                        .buttonStyle(.plain)
                    if !core.purchases.hasAccess {
                        Haarlinie()
                        gratisZeile
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 4)
            }
        }
    }

    /// Ohne die Teller bleibt der Hunger für die nächste Karte hier einstellbar.
    private var hungerMenu: some View {
        Menu {
            Picker(T("table.hunger"), selection: $hungerRaw) {
                ForEach(Hunger.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            Zeile(titel: T("table.hunger.a11y", hunger.title), wert: T("table.edit"), wertIstAktion: true, pfeil: false)
        }
        .accessibilityIdentifier("table.hunger")
    }

    // MARK: Teller nebeneinander (bisherige Gestaltung)

    private var table: some View {
        GeometryReader { geo in
            let wahl = Tellerplatz(hunger, in: geo.size)
            ZStack {
                Tischtuch()
                Besteck(durchmesser: wahl.durchmesser)
                    .position(wahl.mitte)
                ForEach(Hunger.allCases) { stufe in
                    let ort = Tellerplatz(stufe, in: geo.size)
                    plate(stufe, durchmesser: ort.durchmesser)
                        .position(ort.mitte)
                }
            }
        }
        .frame(height: (isSmall ? 276 : 352) + (luft ? 16 : 0))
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

    // MARK: Größte Schrift (bisherige Gestaltung): ein Teller, darunter die Wahl als Liste, der Knopf steht fest unten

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
                        hungerRow(stufe, wort: stufe.shortTitle)
                    }
                    rows.padding(.top, 24)
                    Allergiesatz().padding(.vertical, 12)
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

    private func hungerRow(_ stufe: Hunger, wort: String) -> some View {
        Button { choose(stufe) } label: {
            HStack {
                Text(wort).fontWeight(stufe == hunger ? .semibold : .regular)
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
                // Bei üblicher Schrift stehen die Vorgaben schon über den Tellern.
                Zeile(titel: isLarge ? profile.summary : profile.goal.title, wert: T("table.edit"), wertIstAktion: true, pfeil: false)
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

/// Platz eines Tellers auf dem Tuch: der Reihe nach klein, normal, groß. Klein und normal stehen oben, der große in der Mitte darunter;
/// links und rechts bleibt überall Platz für das Besteck. Reine Rechnung (getestet).
struct Tellerplatz: Equatable {
    let mitte: CGPoint
    let durchmesser: CGFloat

    init(_ hunger: Hunger, in flaeche: CGSize) {
        let faktor: CGFloat = min(flaeche.height / 288, 1.2)
        let normal: CGFloat = 112 * faktor
        let oben: CGFloat = 14 * faktor + normal / 2
        switch hunger {
        case .light:
            durchmesser = 88 * faktor
            mitte = CGPoint(x: durchmesser * 0.633 + 18, y: oben)
        case .normal:
            durchmesser = normal
            mitte = CGPoint(x: flaeche.width - normal * 0.58 - 20, y: oben)
        case .big:
            durchmesser = 150 * faktor
            mitte = CGPoint(x: flaeche.width / 2, y: flaeche.height - 14 * faktor - durchmesser / 2)
        }
    }
}
