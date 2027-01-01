import SwiftUI
import PhotoCore

/// Start: EIN Zimmer groß, das zuletzt bearbeitete, mit dem nächsten Schritt an der richtigen Stelle im Foto.
/// Darunter genau dieser Schritt und ein Knopf. Ohne Räume ein klar beschriftetes Beispiel.
struct IdeasView: View {
    let rooms: [SavedRoom]
    let onNew: () -> Void
    let onManual: () -> Void
    let onOpen: (SavedRoom) -> Void
    /// Schritt abhaken oder wieder öffnen.
    let onToggle: (SavedRoom, Int) -> Void
    /// Nach dem Bearbeiten eines Schritts.
    let onChange: () -> Void
    /// Neues Foto vom Stand der Arbeit.
    let onProgressPhoto: (SavedRoom, Data, Bool) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var newPhoto: SavedRoom?
    /// In der Leiste angetippter Schritt; ohne Auswahl der nächste offene.
    @State private var picked: Int?
    @State private var viewing: StepTarget?
    @State private var paying: StepTarget?
    @State private var question: KaufFrage?
    /// Erster Start: der ganze Beispiel-Vorschlag, und ob es danach zur Kamera geht.
    @State private var showsExample = false
    @State private var wantsPhoto = false
    /// Welcher Schritt des Beispielzimmers beim ersten Start gezeigt wird.
    @State private var exampleStep = 2
    /// Neue Gestaltung, Beispielzimmer: Der Preis des gewählten Schritts steht groß im Foto.
    @State private var priceInPhoto: Bool?
    /// Hier passte er einmal nicht ins Foto. Dann bleibt er unter dem Titel, sonst könnte die Seite hin und her springen.
    @State private var priceBelow: Set<String> = []

    /// Zuletzt bearbeiteter offener Raum, sonst der zuletzt fertig gewordene.
    static func current(_ rooms: [SavedRoom]) -> SavedRoom? {
        let open = rooms.filter { !$0.isFinished }
        return (open.isEmpty ? rooms : open).max { $0.lastWorkedAt < $1.lastWorkedAt }
    }

    /// Welcher Schritt unter dem Foto steht.
    static func focus(_ room: SavedRoom, picked: Int?) -> Int? {
        let count = room.proposal?.changes.count ?? 0
        if let picked, (0..<count).contains(picked) { return picked }
        return room.nextIndex
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    /// iPhone SE in der neuen Gestaltung: etwas enger, damit alles ohne Rollen zu sehen ist.
    private var isTight: Bool { isBold && !isLarge && UIScreen.main.bounds.height < 700 }

    /// Steht der Preis schon im Foto, fehlt er unter dem Titel.
    private func hidesPrice(_ key: String) -> Bool { isBold && priceInPhoto == true && !priceBelow.contains(key) }

    var body: some View {
        NavigationStack {
            Group {
                if let room = Self.current(rooms) {
                    if room.isFinished { finished(room) } else { working(room) }
                } else {
                    firstStart
                }
            }
            .onChange(of: Self.current(rooms)?.id) { _, _ in picked = nil }
            .toolbar(.hidden, for: .navigationBar)
            .grundrissScreen()
        }
        .sheet(item: $newPhoto) { room in
            StandFotoSheet(room: room) { data, keepsSpots in onProgressPhoto(room, data, keepsSpots) }
        }
        .sheet(item: $viewing) { target in SchrittBlatt(target: target, onChange: onChange) }
        .sheet(item: $paying) { target in
            BezahltBlatt(target: target) { if let index = target.index { toggle(target.room, index) } }
        }
        .kaufRueckfrage($question) {
            onChange()
            picked = nil
        }
        .fullScreenCover(isPresented: $showsExample, onDismiss: startAfterExample) { example }
        .task { await openForShot() }
    }

    // MARK: Raum in Arbeit

    @ViewBuilder private func working(_ room: SavedRoom) -> some View {
        if isBold { workingBold(room) } else { workingClassic(room) }
    }

    private func workingClassic(_ room: SavedRoom) -> some View {
        let focus = Self.focus(room, picked: picked)
        return FotoSeite(height: isLarge ? .fills(least: 276, most: 340) : .fills(least: 230, most: 560)) { height in
            RoomHero(room: room, selected: focus, marks: .selected, height: height, isUnderClock: true)
                .overlay(alignment: .topLeading) { roomPill(room) }
        } content: {
            VStack(alignment: .leading, spacing: 0) {
                Budgetstrecke(changes: room.proposal?.changes ?? [], budget: room.budget, done: room.done, selected: focus, onSelect: pick)
                VStack(alignment: .leading, spacing: 0) {
                    if room.stepCount > 0 { BudgetZeile(stand: room.budgetStand, isShort: isLarge) }
                    step(room, focus).padding(.top, isLarge ? 16 : 24)
                    more(room, focus).padding(.top, 14)
                    SchrittZurueck(room: room, onChange: onChange)
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, 10)
            }
            .padding(.bottom, 4)
        }
        .festerFuss { action(room, focus) }
    }

    /// Name des Raums als Pille auf dem Foto; öffnet den Raum.
    private func roomPill(_ room: SavedRoom) -> some View {
        FotoPille(title: room.name, hint: T("ideas.open"), id: "ideas.active") { onOpen(room) }
    }

    private func pick(_ index: Int) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) { picked = index }
    }

    // MARK: Raum in Arbeit, neue Gestaltung

    /// Das ganze Zimmer mit einer Stelle. Davon getrennt die Schrittleiste, darunter, wie viele Schritte erledigt sind,
    /// Name des gewählten, sein Preis und was am Ende bleibt in einem Kasten, ein Knopf.
    private func workingBold(_ room: SavedRoom) -> some View {
        let focus: Int? = Self.focus(room, picked: picked)
        let changes: [InteriorProposal.Change] = room.proposal?.changes ?? []
        // Auf kleinen iPhones wird zuerst das Foto kürzer, damit keine Zeile halb hinter dem Knopf verschwindet.
        let least: CGFloat = isTight ? 236 : 320
        // Das neue Foto vom Stand beginnt am Schild im alten Foto; in sehr großer Schrift ist es eine eigene Zeile. Beides steht auch im Raum.
        let onPhoto: (() -> Void)? = canAddProgress(room) && !isLarge ? { newPhoto = room } : nil
        return FotoSeite(height: isLarge ? .fills(least: 320, most: 390) : .fills(least: least, most: 620)) { height in
            RaumMitLot(room: room, selected: focus, height: height, onSelect: pick, onOpen: { onOpen(room) }, onPhoto: onPhoto)
        } content: {
            VStack(alignment: .leading, spacing: 0) {
                if !changes.isEmpty {
                    // „2 von 5 erledigt“; VoiceOver liest es an der Leiste.
                    Text(T("plan.progress", room.done.count, changes.count)).font(Grundriss.body).foregroundStyle(Grundriss.ink)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, isTight ? 6 : 12)
                        .accessibilityHidden(true)
                }
                stepBold(room, changes, focus)
                if room.stepCount > 0 { money(room, changes, focus) }
                if isLarge, canAddProgress(room) {
                    Hairline().padding(.top, 14)
                    progressRow(room)
                }
                SchrittZurueck(room: room, onChange: onChange)
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.top, isTight ? 10 : 14)
            .padding(.bottom, 4)
        }
        .festerFuss { action(room, focus) }
    }

    /// Antippen öffnet Maße, Suchwörter, Beispielstück und Sicherheitshinweise.
    @ViewBuilder
    private func stepBold(_ room: SavedRoom, _ changes: [InteriorProposal.Change], _ focus: Int?) -> some View {
        if let focus, changes.indices.contains(focus) {
            let change = changes[focus]
            Button { viewing = StepTarget(room: room, index: focus) } label: {
                SchrittName(title: change.title, hasArrow: true, isTight: isTight)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(change.title)
            .accessibilityHint(change.isPurchase ? T("step.view") : T("step.view.free"))
            .accessibilityIdentifier("ideas.view")
        } else if changes.isEmpty {
            SchrittName(title: T("ideas.next.first"), isTight: isTight)
        } else {
            SchrittName(title: T("plan.after.next"), isTight: isTight)
            Text(T("room.after.d")).font(Grundriss.body).foregroundStyle(Grundriss.mute)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
        }
    }

    /// Was dieser Schritt kostet und was am Ende bleibt, in einem Kasten.
    private func money(_ room: SavedRoom, _ changes: [InteriorProposal.Change], _ focus: Int?) -> some View {
        let stand: BudgetStand = room.budgetStand
        let step: GeldAngabe? = focus.flatMap { changes.indices.contains($0) ? GeldAngabe(step: changes[$0]) : nil }
        return GeldKasten(step: step, rest: GeldAngabe(rest: stand), over: GeldAngabe.overLine(stand)) { onOpen(room) }
            .padding(.top, isTight ? 8 : 12)
    }

    // MARK: Raum in Arbeit, bisherige Gestaltung

    private func step(_ room: SavedRoom, _ focus: Int?) -> some View {
        let changes = room.proposal?.changes ?? []
        return HStack(alignment: .top, spacing: 12) {
            stepText(changes, focus)
            // Was gesucht wird, gleich neben dem Namen.
            if !isLarge, let focus, changes.indices.contains(focus),
               let piece = Musterstueck.passend(zu: changes[focus], room: room.proposal?.room.kind) {
                MusterKarte(piece: piece)
            }
        }
    }

    private func stepText(_ changes: [InteriorProposal.Change], _ focus: Int?) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if let focus, changes.indices.contains(focus) {
                let change = changes[focus]
                Text(change.title).font(isLarge ? Grundriss.heading : Grundriss.name).tracking(-0.4)
                Text(change.paid.map { T("step.paid.v", $0.euro) } ?? change.priceText).font(Grundriss.body)
                    .foregroundStyle(Grundriss.mute)
            } else if changes.isEmpty {
                Text(T("ideas.next.first")).font(Grundriss.name)
            } else {
                Text(T("plan.after.next")).font(Grundriss.name)
                Text(T("room.after.d")).font(Grundriss.body).foregroundStyle(Grundriss.mute)
            }
        }
        .minimumScaleFactor(0.8)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Einzelheiten des Schritts und, wenn schon etwas erledigt ist, ein Foto vom heutigen Stand.
    @ViewBuilder private func more(_ room: SavedRoom, _ focus: Int?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let focus, let change = room.proposal?.changes[focus] {
                Hairline()
                Button { viewing = StepTarget(room: room, index: focus) } label: {
                    AngabeZeile(title: isLarge ? T("step.view.short") : (change.isPurchase ? T("step.view") : T("step.view.free")))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ideas.view")
            }
            if canAddProgress(room) {
                Hairline()
                progressRow(room)
            }
        }
    }

    // MARK: Beide Gestaltungen

    /// Es ist schon etwas erledigt, aber noch das alte Foto zu sehen.
    private func canAddProgress(_ room: SavedRoom) -> Bool { room.photo != nil && room.currentPhoto == nil && !room.done.isEmpty }

    private func progressRow(_ room: SavedRoom) -> some View {
        Button { newPhoto = room } label: { AngabeZeile(title: T("photo.progress")) }.buttonStyle(.plain)
    }

    @ViewBuilder
    private func action(_ room: SavedRoom, _ focus: Int?) -> some View {
        if let focus {
            if room.done.contains(focus) {
                Button(T("plan.undo")) { reopen(room, focus) }.buttonStyle(.grundrissQuiet)
            } else {
                Button(isLarge ? T("plan.tick") : T("plan.done")) { check(room, focus) }
                    .buttonStyle(.grundrissDone)
                    .accessibilityLabel(T("plan.done"))
                    .accessibilityIdentifier("ideas.done")
            }
        } else {
            Button(room.stepCount == 0 ? T("step.add") : T("after.make")) { onOpen(room) }.buttonStyle(.grundriss)
        }
    }

    /// Kostet der Schritt etwas und fehlt der Preis, fragt die App erst danach.
    private func check(_ room: SavedRoom, _ index: Int) {
        if room.asksForPrice(index) { paying = StepTarget(room: room, index: index) } else { toggle(room, index) }
    }

    /// Bei etwas Gekauftem fragen, ob der Kauf bestehen bleibt.
    private func reopen(_ room: SavedRoom, _ index: Int) {
        if room.asksBeforeReopening(index) { question = KaufFrage(room: room, index: index, isReopening: true) } else { toggle(room, index) }
    }

    private func toggle(_ room: SavedRoom, _ index: Int) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) {
            onToggle(room, index)
            picked = nil
        }
    }

    // MARK: Fertiger Raum

    private func finished(_ room: SavedRoom) -> some View {
        FotoSeite(height: isLarge ? .fixed(300) : .fills(least: 260, most: 640)) { height in
            GeschafftBild(room: room, height: height - (isLarge ? 48 : 36), isUnderClock: true)
        } content: {
            VStack(alignment: .leading, spacing: 8) {
                GeschafftText(room: room) { onOpen(room) }
                SchrittZurueck(room: room, onChange: onChange)
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.top, 24)
            .padding(.bottom, 28)
        }
        .festerFuss { VorherNachherTeilen(room: room) }
    }

    // MARK: Erststart

    private var firstStart: some View {
        let key: String = "\(exampleStep)|\(typeSize)"
        return FotoSeite(height: isLarge ? .fixed(300) : .fills(least: 230, most: isBold ? 442 : 520)) { height in
            BeispielZimmer(height: height, selected: $exampleStep, isBold: isBold) { showsExample = true }
        } content: {
            VStack(alignment: .leading, spacing: 8) {
                exampleLine(hidesPrice: hidesPrice(key)).padding(.bottom, 14)
                GrundrissTitle(title: T("ideas.first.title"))
                Text(T("ideas.first.d")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                Button(T("manual.open"), action: onManual)
                    .buttonStyle(GrundrissLinkButtonStyle(alignment: .leading))
                    .accessibilityIdentifier("manual.open")
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.top, 10)
        }
        .onPreferenceChange(PreisImFoto.self) { priceInPhoto = $0 }
        .onChange(of: priceInPhoto) { _, now in if now == false { priceBelow.insert(key) } }
        .festerFuss {
            Button(action: onNew) { Label(T("ideas.first.photo"), systemImage: "camera") }
                .buttonStyle(.grundriss)
                .accessibilityIdentifier("tool.room")
        }
    }

    /// Name und Preis des Schritts, den das Beispielzimmer gerade zeigt.
    @ViewBuilder private func exampleLine(hidesPrice: Bool) -> some View {
        let changes = DemoProposal.proposal?.changes ?? []
        if changes.indices.contains(exampleStep) {
            AdaptiveRow(alignment: .firstTextBaseline, spacing: 12) {
                Text(changes[exampleStep].title).font(isLarge ? Grundriss.smallStrong : Grundriss.noteStrong).foregroundStyle(Grundriss.ink)
                    .lineLimit(isLarge ? 3 : 1).minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityLabel(hidesPrice ? changes[exampleStep].title + ", " + changes[exampleStep].priceText : changes[exampleStep].title)
                if !hidesPrice {
                    Text(changes[exampleStep].priceText).font(isLarge ? Grundriss.small : Grundriss.note).foregroundStyle(Grundriss.mute).lineLimit(1).fixedSize()
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    /// Der Beispiel-Vorschlag, wie er nach dem ersten Foto aussieht; hier ändert sich das Zimmer mit jedem Schritt.
    @ViewBuilder private var example: some View {
        if let proposal = DemoProposal.proposal {
            ProposalView(photo: Beispielraum.image(after: 0) ?? UIImage(), proposal: proposal, isDemo: true,
                         request: ScanRequest(style: .japandi, budget: BeispielZimmer.budget),
                         onRetake: {}, onClose: { showsExample = false }, onSave: { _, _, _ in false },
                         onFirstPhoto: {
                             wantsPhoto = true
                             showsExample = false
                         })
        }
    }

    /// Erst wenn das Beispiel ganz geschlossen ist, kann sich die Auswahl vor der Kamera öffnen.
    private func startAfterExample() {
        guard wantsPhoto else { return }
        wantsPhoto = false
        onNew()
    }

    /// Nur für Bildschirmfotos (`-shotStart ansehen|bezahlt|beispiel`): öffnet das Blatt zum nächsten Schritt oder das Beispiel.
    private func openForShot() async {
        guard let shot = UserDefaults.standard.string(forKey: "shotStart") else { return }
        try? await Task.sleep(for: .milliseconds(1200))
        // Ohne Bewegung und erst danach sichtbar: Sonst zeigt das Foto das Blatt halb hochgeschoben über der Leiste.
        defer { Bildlauf.isReady() }
        var quiet = Transaction()
        quiet.disablesAnimations = true
        withTransaction(quiet) {
            if shot == "beispiel" { showsExample = true }
            guard let room = Self.current(rooms), let index = room.nextIndex else { return }
            switch shot {
            case "ansehen": viewing = StepTarget(room: room, index: index)
            case "bezahlt": paying = StepTarget(room: room, index: index)
            default: break
            }
        }
    }
}

/// Setzt einen Knopf, der auf dem Foto liegt, direkt unter die Uhrzeile.
struct UnterUhr: ViewModifier {
    var gap: CGFloat = 3
    @Environment(\.uhrHoehe) private var clock

    /// Neue Gestaltung: Auf iPhones ohne Aussparung reicht die Uhrzeile bis an ihre Unterkante, dort braucht ein Knopf mehr Abstand.
    static func roomy(_ clock: CGFloat) -> CGFloat { clock > 0 && clock < 30 ? 10 : 3 }

    func body(content: Content) -> some View { content.padding(.top, clock + gap) }
}

/// Beispielzimmer für den ersten Start, immer als Beispiel beschriftet: Ein Feld der Strecke antippen zeigt das Zimmer nach diesem
/// Schritt, darunter steht, was er kostet. Das Schild oben öffnet den ganzen Beispiel-Vorschlag.
struct BeispielZimmer: View {
    var height: CGFloat = 270
    @Binding var selected: Int
    /// Neue Gestaltung: alle Schritte mit Preis im Foto.
    var isBold = false
    let onOpen: () -> Void
    static let budget = 800
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.uhrHoehe) private var clock

    var body: some View {
        let changes = DemoProposal.proposal?.changes ?? []
        // Das Bild zeigt den angetippten Schritt schon fertig: Er ist abgehakt wie die davor, offen ist erst der nächste.
        let shown = Set(0...max(selected, 0))
        if let image = Beispielraum.image(after: selected + 1), changes.indices.contains(selected) {
            VStack(spacing: 0) {
                RaumFoto(image: image, changes: changes, done: shown, selected: selected, marks: isBold ? .prices : .selected,
                         height: height - (isBold ? 42 : 36), isUnderClock: true, keepsFree: Beispielraum.keepsFree(after: selected + 1),
                         furniture: isBold ? Beispielraum.furniture(after: selected + 1) : [],
                         onSelect: isBold ? choose : nil)
                    .overlay(alignment: .topLeading) { sign }
                Budgetstrecke(changes: changes, budget: Self.budget, done: shown, selected: selected, isTall: isBold) { choose($0) }
            }
        }
    }

    private func choose(_ index: Int) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) { selected = index }
    }

    /// Wie der Name des Raums auf Start, hier mit „Beispiel“.
    private var sign: some View {
        FotoPille(title: T("ideas.example.label"), hint: T("example.open"), id: "ideas.example", gap: isBold ? UnterUhr.roomy(clock) : 3, action: onOpen)
    }
}

/// Weiße Pille auf dem Foto, unter der Uhr: Name des Raums mit Pfeil, öffnet ihn.
struct FotoPille: View {
    let title: String
    let hint: String
    let id: String
    /// Abstand zur Uhrzeile.
    var gap: CGFloat = 3
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title).font(Grundriss.strong).lineLimit(1).minimumScaleFactor(0.6)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(Color(hex: Grundriss.inkHex))
            .padding(.horizontal, 16)
            .frame(minHeight: PremiumMetrics.tapTarget)
            .background(Capsule().fill(Color.white).shadow(color: .black.opacity(0.16), radius: 6, y: 1))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, Grundriss.gutter)
        .modifier(UnterUhr(gap: gap))
        .accessibilityHint(hint)
        .accessibilityIdentifier(id)
    }
}

/// Kleines Blatt: Foto vom heutigen Stand, das alte Foto liegt in der Kamera durchscheinend darüber.
struct StandFotoSheet: View {
    let room: SavedRoom
    /// Foto und ob die Nummern der Schritte darauf stehen bleiben.
    let onPhoto: (Data, Bool) -> Void
    @Environment(\.dismiss) private var dismiss
    /// Aufgenommen, aber noch offen, ob es denselben Ausschnitt zeigt.
    @State private var taken: Data?

    private var hasSpots: Bool { room.proposal?.changes.contains { $0.spot?.isVisible ?? false } ?? false }

    var body: some View {
        VStack(spacing: 0) {
            Kopfleiste(leading: .init(title: T("common.cancel")) { dismiss() }).padding(.top, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    GrundrissTitle(title: T("photo.progress"), font: Grundriss.page)
                    if let taken {
                        question(taken)
                    } else {
                        Text(T("photo.progress.d")).font(Grundriss.body).foregroundStyle(Grundriss.mute)
                            .fixedSize(horizontal: false, vertical: true)
                        PhotoButtons(ghost: room.workImage) { data in
                            if hasSpots { taken = data } else { finish(data, keepsSpots: true) }
                        }
                    }
                }
                .padding(Grundriss.gutter)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .grundrissScreen()
        .presentationDetents(taken == nil ? [.medium, .large] : [.large])
        .interactiveDismissDisabled(taken != nil)
    }

    /// Die Nummern hängen an Stellen im Foto: Bei anderem Ausschnitt säßen sie falsch.
    private func question(_ data: Data) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            if let image = PhotoCache.image(data, key: "\(room.id)-taken") {
                Color.clear.frame(height: 220).frame(maxWidth: .infinity)
                    .overlay { Image(uiImage: image).resizable().scaledToFill() }
                    .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
                    .accessibilityLabel(T("photo.progress"))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(T("spot.keep.q")).font(Grundriss.heading).accessibilityAddTraits(.isHeader)
                Text(T("spot.keep.d")).font(Grundriss.body).foregroundStyle(Grundriss.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            Button(T("spot.keep.yes")) { finish(data, keepsSpots: true) }
                .buttonStyle(.grundriss)
                .accessibilityIdentifier("spot.keep.yes")
            Button(T("spot.keep.no")) { finish(data, keepsSpots: false) }
                .buttonStyle(.grundrissQuiet)
                .accessibilityIdentifier("spot.keep.no")
        }
    }

    private func finish(_ data: Data, keepsSpots: Bool) {
        onPhoto(data, keepsSpots)
        dismiss()
    }
}
